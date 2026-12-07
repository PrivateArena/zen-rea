#!/usr/bin/env bash
# savedir.sh — move the game's user:// *saves and settings* between the SSD and this project's saves/
# directory (the HDD), without ever letting a rename() eat a symlink. Read PATCH_SYSTEM §31 before use.
#
#   ./savedir.sh status              where user:// is right now, and what is in it
#   ./savedir.sh out    [TARGET]     SSD -> <repo>/saves (or TARGET): move the saves + settings, then
#                                    re-create the caches and the pack layer as SYMLINKS on the SSD
#   ./savedir.sh back   [SOURCE]     the reverse
#
# WHY NOT ONE SYMLINK PER FILE (the obvious version of this): the game renames ONTO the exact paths you
# would link — Save.flush() renames profile.tmp onto profile.json and profile.json onto profile.bak.json
# (save.gd:843/:845), and _start_memlog() renames memlog.csv onto memlog_prev.csv (main.gd:3402). POSIX
# rename() replaces the final symlink instead of following it, so after ONE save every link you made is a
# plain file on the SSD and the copy on the HDD is a frozen lie. A DIRECTORY link is safe: the renames
# happen inside it, on both ends.
#
# WHY THE CACHES STAY ON THE SSD: patches/ is the 403 MB mount layer and Godot reads pack members
# lazily while you play; shader_cache/ is 107 MB of compiled GLES3 shaders read at every start;
# native/ is the extracted GDExtension. They are caches, not saves — spinning them up costs startup time
# and buys no wear relief. Data that changes (profile*, save_snapshots, notes, settings) is 15 MB.
#
# Nothing here deletes game data: `out` and `back` MOVE files and refuse on any collision.
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
APP="Midgard Survivors"
SSD_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/godot/app_userdata/$APP"
HD_ROOT_DEFAULT="$ROOT/saves"
HD_ROOT_DEFAULT="${SAVES_DIR:-$HD_ROOT_DEFAULT}"
HD_DIR="$HD_ROOT_DEFAULT/godot/app_userdata/$APP"

# stays on the SSD, reachable through a symlink from the relocated dir
KEEP_ON_SSD=(patches shader_cache vulkan native logs)

die() { echo "savedir.sh: $*" >&2; exit 1; }
hr() { printf '%s\n' "--------------------------------------------------------------------------"; }

check_not_running() {
  local p
  p=$(pgrep -fal 'MidgardSurvivors' 2>/dev/null | head -3)
  [ -z "$p" ] || die "the game is running - close it first:
  $p"
}

# what the rest of the pipeline (play.sh, build.sh, update.sh) resolves user:// to right now
live_dir() {
  bash -c ". '$ROOT/work/60_patches/layer_env.sh' >/dev/null 2>&1; printf '%s\n' \"\$USER_DIR\"" 2>/dev/null
}

link_back() {                       # $1 = src dir, $2 = dst dir, $3 = entry name
  local src="$1" dst="$2" n="$3"
  if [ -L "$dst/$n" ]; then
    echo "  link   $n -> $(readlink "$dst/$n")"
    return 0
  fi
  [ -e "$dst/$n" ] && die "$dst/$n already exists on the target side - resolve it by hand (nothing was deleted)"
  [ -e "$src/$n" ] || return 0
  ln -s "$src/$n" "$dst/$n" && echo "  link   $n -> $src/$n"
}

# move everything except the KEEP_ON_SSD entries, refuse on collisions
move_entries() {
  local src="$1" dst="$2" e n keep moved=0 clash=0
  [ -d "$src" ] || die "no such directory: $src"
  mkdir -p "$dst"
  while IFS= read -r e; do
    n="${e##*/}"
    keep=0
    for k in "${KEEP_ON_SSD[@]}"; do [ "$n" = "$k" ] && keep=1; done
    [ "$keep" = 1 ] && { link_back "$src" "$dst" "$n"; continue; }
    if [ -e "$dst/$n" ] || [ -L "$dst/$n" ]; then
      echo "  CLASH  $n  (present on both sides)"; clash=$((clash + 1)); continue
    fi
    mv -n -- "$e" "$dst/" && moved=$((moved + 1)) && echo "  moved  $n"
  done < <(find "$src" -mindepth 1 -maxdepth 1 | sort)
  [ "$clash" = 0 ] || die "resolve the $clash clash(es) above by hand (keep the newer file), then run again"
  echo "  $moved entr$([ "$moved" = 1 ] && echo y || echo ies) moved: $src -> $dst"
}

do_out() {
  local src="${1:-$SSD_DIR}" dst="$HD_DIR"
  check_not_running
  [ "$src" != "$dst" ] || die "source and target are the same directory ($src) - already relocated?"
  [ -d "$src" ] || die "no game user dir at $src (has the game ever been started?)"
  hr; echo "  relocate the saves -> $dst"
  echo "             caches + packs stay on the SSD: ${KEEP_ON_SSD[*]}"
  mkdir -p "$HD_ROOT_DEFAULT/backup"
  move_entries "$src" "$dst"
  hr; echo "  left in the old dir (the caches, plus anything that clashed):"
  find "$src" -mindepth 1 -maxdepth 1 2>/dev/null | sed 's/^/    /'
  echo "  (an empty old dir would be normal - Godot re-creates it, that costs nothing)"
  hr; echo "  next: ./play.sh --status    # must now show USER DIR = $dst"
}

do_back() {
  local src="${1:-$HD_DIR}" dst="$SSD_DIR" e n k keep clash=0
  check_not_running
  [ -d "$src" ] || die "no relocated dir at $src"
  hr; echo "  move the saves back -> $dst"
  while IFS= read -r e; do
    n="${e##*/}"
    if [ -L "$e" ]; then
      keep=0
      for k in "${KEEP_ON_SSD[@]}"; do [ "$n" = "$k" ] && keep=1; done
      # only ever remove a link we created ourselves, and only if it points at the SSD side
      if [ "$keep" = 1 ] && [ "$(readlink -f "$e")" = "$(readlink -f "$dst/$n" 2>/dev/null || echo -)" ]; then
        rm -- "$e" && echo "  unlink $n"
      else
        echo "  keep   $n ($(readlink "$e"))"
      fi
      continue
    fi
    if [ -e "$dst/$n" ]; then
      echo "  CLASH  $n  (already on the SSD side)"; clash=$((clash + 1)); continue
    fi
    mv -n -- "$e" "$dst/" && echo "  moved  $n"
  done < <(find "$src" -mindepth 1 -maxdepth 1 | sort)
  [ "$clash" = 0 ] || die "resolve the $clash clash(es) above by hand (keep the newer file), then run again"
  hr
  echo "  done. The tools stop looking at $HD_ROOT_DEFAULT once it is empty (layer_env only switches"
  echo "  when the relocated app dir exists), or use ./play.sh --no-saves to override."
}

do_status() {
  local d live e n
  live="$(live_dir)"; d="${live:-}"
  hr
  printf '  pipeline resolves user:// to   %s\n' "${d:-<layer_env failed>}"
  printf '  SSD location                   %s%s\n' "$SSD_DIR" "$([ -d "$SSD_DIR" ] || echo '   (absent)')"
  printf '  HDD location                   %s%s\n' "$HD_DIR" "$([ -d "$HD_DIR" ] || echo '   (absent - not relocated)')"
  for n in "${KEEP_ON_SSD[@]}"; do
    [ -L "$HD_DIR/$n" ] && printf '  symlink in the relocated dir   %s -> %s\n' "$n" "$(readlink "$HD_DIR/$n")"
  done
  [ -n "$d" ] && [ -d "$d" ] || { hr; return 0; }
  hr; echo "  contents of the live dir:"
  while IFS= read -r e; do
    n="${e##*/}"
    if [ -L "$e" ]; then
      printf '    %8s  %s  -> %s\n' "-" "$n" "$(readlink "$e")"
    elif [ -d "$e" ]; then
      printf '    %8s  %s/\n' "$(du -sh "$e" 2>/dev/null | cut -f1)" "$n"
    else
      printf '    %8s  %s\n' "$(du -h "$e" 2>/dev/null | cut -f1)" "$n"
    fi
  done < <(find "$d" -mindepth 1 -maxdepth 1 | sort)
  hr; echo "  newest save archives in $HD_ROOT_DEFAULT/backup:"
  ls -1t "$HD_ROOT_DEFAULT"/backup/*.tar 2>/dev/null | head -3 | while IFS= read -r f; do
      printf '    %8s  %s\n' "$(du -h "$f" | cut -f1)" "${f##*/}"
    done
  [ -n "$(ls -1 "$HD_ROOT_DEFAULT"/backup/*.tar 2>/dev/null)" ] || echo "    (none yet - play.sh takes one before every launch)"
}

case "${1:-status}" in
  status) do_status ;;
  out)    shift; do_out "${1:-}" ;;
  back)   shift; do_back "${1:-}" ;;
  -h|--help|help) sed -n '2,25p' "${BASH_SOURCE[0]}" ;;
  *) die "unknown action '$1' (status | out | back)" ;;
esac
