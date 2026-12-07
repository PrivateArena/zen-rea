# §6 · §10 · §20 — our own pipeline: build/install by hand, what an official update does to it, the scripted runbook

> Part of `../PATCH_SYSTEM.md` (the index of findings). `§N` references elsewhere in the repo — in
> `*.sh` comments, `effective_*/**/*.gd` mod comments, `mod-*.patch`, `lint-allow.txt`, `PLAN.md` —
> address these sections by number and resolve through that index.
> Sections in this file: §6 patch the patch, §10 developer update, §20 pipeline scripted.

## 6. Mod pipeline (recommended: patch the patch)

Launcher: **`../../play.sh`** (`--status` shows the effective version and flags a MODIFIED pack by
sha256, `--layer <file>` answers "which pack owns this member", `--isolate` runs against a sandbox
`user://` so real saves are never touched). Note §3: passing anything after `--` turns patch mounting
off, so the mod must be tested without such args.

```sh
# one edited script, e.g. the balance table (edited under effective_0.2.3/, the git-tracked source)
cd $W/60_patches
mkdir -p build out
"$G/gdre_tools" --compile=effective_0.2.3/scripts/autoload/game_data.gd --bytecode=4.5.0-stable --output=build
#   -> build/game_data.gdc (GDSC rev 101)
"$G/gdre_tools" --pck-patch="$P/patches/patch_0.2.3.pck" \
   --patch-file="$PWD/build/game_data.gdc=res://scripts/autoload/game_data.gdc" \
   --output=$W/60_patches/out/patch_0.2.3.pck                          # ~11 MB, preserves format 4
# verify offline, then swap (keep the original in patches2/)
"$G/gdre_tools" --list-files=$W/60_patches/out/patch_0.2.3.pck | tail -2
"$G/gdre_tools" --extract=$W/60_patches/out/patch_0.2.3.pck --include='res://scripts/autoload/game_data.gdc' --output=verify
sha256sum build/game_data.gdc verify/scripts/autoload/game_data.gdc
```

Build the file list from git, so nothing edited can be forgotten:

```sh
cd "$W/.."                              # = zen-rea/, the git repo
ARGS=()
for gd in $(git diff --name-only v0.2.3-decompiled -- work/60_patches/effective_0.2.3 | grep '\.gd$'); do
  res="res://${gd#work/60_patches/effective_0.2.3/}"; res="${res%.gd}.gdc"
  "$G/gdre_tools" --compile="$gd" --bytecode=4.5.0-stable --output="$W/60_patches/build"
  ARGS+=("--patch-file=$W/60_patches/build/$(basename "$res")=$res")
done
"$G/gdre_tools" --pck-patch="$P/patches/patch_0.2.3.pck" "${ARGS[@]}" \
                --output="$W/60_patches/out/patch_0.2.3.pck"
```

* `--pck-patch` never touches the input file, so the live pack stays intact until we move the output
  in place deliberately (`cp out/patch_0.2.3.pck "$P/patches/"`, after backing the original up).
* Rollback: restore the backup (or delete `patches/` → the game runs stock 0.1.273 until the next
  update dialog).
* No GDRE path exists for `project.binary`/ECFG, so **project settings cannot be modded this way**;
  and patches could not change them even for the devs.
* Alternative if we want the official pack to stay byte-identical: edit the **base** pack's
  `updater.gd` to also mount `user://patches/mod.pck` *after* the official ones, then iterate on
  `mod.pck` only. Costs a full writable copy of the game directory (~1 GB, hardlinkable except the
  PCK) and one extra `--pck-patch` of the 557 MB pack. Worth it only if we expect many iterations.

## 10. What happens when the developer ships an update

Nothing of ours survives an official update by design — and nothing breaks either. All three code
paths in `updater.gd` discard the mod, they never merge with it:

| Situation | Code | Effect on the installed mod |
| --- | --- | --- |
| new incremental patch (0.2.4) | `_on_patch()` → writes `patch_0.2.4.pck`, rewrites `state.json`, then `DirAccess.remove_absolute(DIR.path_join(old))` | our `patch_0.2.3.pck` **is deleted**, and the new pack replaces the files we edited → mod gone |
| new base build (`manifest.base` ≠ our `_eff_base`) with a `legacy[0.1.273]` entry | `_adopt_bridge()` / `_download(..., as_bridge = true)` | bridge replaced, old packs deleted → mod gone |
| new base build, no legacy bridge | `_show_new_build()` → itch.io download | new executable + new `MidgardSurvivors.pck`; on first run `state.base != _base` → `_clear_patches()` **wipes the whole `patches/` folder** → mod gone |
| download/manifest unreachable | `_on_manifest()` returns early | **mod stays**: packs on disk are never re-hashed, so we keep playing our build |

So the question is not *whether* we have to re-apply, but how cheaply. The mod is only a 142-line
diff (`mod-latest.patch`, regenerate after any change with
`git diff v0.2.3-decompiled -- effective_0.2.3 > mod-latest.patch`), and a diff can be **3-way merged**
onto the next decompile. Measured on this host with GNU patch 2.8.1 against a tree where a developer
had renamed `TOWER_TRAP_PCT_MAX` and inserted a line inside our target function:

```
patching file scripts/core/enemy.gd                       <- clean
patching file scripts/core/tower_run.gd                   <- clean
patching file scripts/core/tower_traps.gd
Hunk #3 NOT MERGED at 57-61, merged at 63                 <- conflict, exit code 1, <<<<<<< markers
```

i.e. silent where the code still matches, **loud** where it does not — never a half-silent build,
because `build.sh` compiles whatever is in the tree and its member-hash step reports every file.

Runbook after an update:

```sh
# 1. assemble the new tree (PATCH_SYSTEM.md §5, ~3 min): effective_0.2.4/
# 2. merge the mod into it
cd work/60_patches/effective_0.2.4 && patch -p4 --merge < ../mod-latest.patch   # -p4 -> paths relative to this dir
grep -rn '^<<<<<<<' scripts/                                               # resolve any conflict by hand
# 3. rebuild + install (BASE_TAG must point at the new pristine baseline commit)
cd .. && BASE_TAG=v0.2.4-decompiled ./build.sh --install
./play.sh --status                                                         # -> MODIFIED + new sha
```

Prefer `git apply -3` (default `-p 1`) when the new tree lives at the same path inside this repo —
then the pristine blobs from the baseline tag are the merge base.

**Making the mod survive the update itself** (optional, not currently done): the updater mounts only
`state.bridge` + `state.file`, so a third pack can only be mounted by editing `updater.gd` — which
lives in the *base* pack, so it costs a writable copy of the game directory (~634 MB, hardlinkable
except the pack) plus one `--pck-patch` of the 557 MB pack. `mod.pck` must then sit **outside**
`user://patches`, because `_clear_patches()` deletes every file in that folder; `user://mod/mod.pck`
is never touched. That buys "our layer is still mounted after their update", **not** "our layer is
still correct": our members replace whole scripts, so an old mod would *undo* their changes to those
three files until re-merged. The merge step is unavoidable either way, which is why the tracked-diff
workflow above is the primary mechanism and the custom `updater.gd` is only a convenience.

Two traps on the next update, both cheap to check:

* **Bytecode revision.** Our scripts are compiled for revision 101 (`--bytecode=4.5.0-stable`). If a
  future build bumps the export template, the packs' `.gdc` headers change and GDRE will need a new
  token. Read it straight off the new pack before compiling:
  `head -c 8 <extracted>.gdc | od -An -tu1` (bytes 5-8, little-endian) and pick the token from
  `gdre_tools --list-bytecode-versions`; `build.sh` takes it as `BYTECODE=<token> ./build.sh`.
* **`state.json` `version` vs the manifest.** While the manifest keeps offering 0.2.3, nothing is ever
  re-downloaded (`_newer()` is false), so an installed mod is stable. Only a genuinely newer version
  triggers the paths in the table above.

## 20. The update pipeline, scripted (2026-11-21)

> **Superseded in part by §22 (2026-11-25).** The table below still describes the four tools, but the layer
> model in `layer_env.sh` changed: it is a `state.json`-read **manifest** (`layer_manifest`,
> `layer_state`, `layer_listings`, `layer_src_dir`), not "the newest patch pack". Steps, refusals and the
> exit-3 rule are unchanged; `layer_sync.sh` now ingests every pack the manifest names and dies on a partial
> mount set. Read §22.3 for what each tool does now.

Everything §10/§14/§19 did by hand is now four scripts + one shared env file, all in this directory and
all git-tracked. They only touch `work/` and read `user://`/the game dir — the same rules as `play.sh`.

| Script | Does | Refuses / warns |
| --- | --- | --- |
| `layer_env.sh` | sourced config: paths, `layer_ver` (state.json), `layer_tags`/`layer_prev`, `layer_rev` (GDSC header), `layer_magic`, the GDPC/GDEC magics | — |
| `layer_sync.sh` | the 6 ingest steps: copy pack → `orig/`, member listing for `play.sh --layer`, extract `.gdc`, per-file decompile (parallel, `-P3`), assemble `effective_<ver>` from base ← bridge ← older patches ← newest, whitelist the tree in `.gitignore`, commit + tag `v<ver>-decompiled` | `GDEC` pack (encrypted download → §19.2), an existing tag/tree (would double-ingest; `--force` re-does but never moves a tag), a bytecode revision other than 101, a member that vanished vs the previous layer, non-text files in the tree, `.gdc`/`.uid` leftovers (deleted — the tree is source only) |
| `layer_diff.sh` | pristine-vs-pristine report from the two tags: members, same/changed/new/gone scripts, churn **per file our mod edits**, every `GameData.*` const the mod reads, and whether every `lint-allow.txt` target line still exists | prints `MOVED/REWRITTEN` for a shipped line our knob was attached to — that line *is* the future conflict |
| `mod_apply.sh` | `patch -p4 --merge` onto a tree, then three audits: conflict markers, **insertion-site check** (each indented `MOD_` statement's enclosing function vs the previous layer where the same knob was proven), lint pre-flight with the exact `lint-allow.txt` line to append | tree already modded (`--restore` backs the mod up to `work/logs/mod-backup-*.patch` first), exit **3** = needs hand resolution |
| `update.sh` | `layer_sync` → `layer_diff` → `mod_apply --build` in one go; `--dry-run`, `--skip-sync`, `--install` | stops before installing on any conflict |

The workflow for the next official update is therefore:

```sh
. /media/jang/home/PortableApp/re/activate.sh
cd work/60_patches && ./update.sh --deep          # ingest + report + re-apply + build (no install)
# if it stops with exit 3: open the marked file, keep the dev's new code, move the knob onto it, then
./mod_apply.sh --check --build                    # audits + build again
../../play.sh && ../../play.sh --probe            # human: play, then read the probe files
./update.sh --skip-sync --install                 # only after the play-test
```

Self-test on the current state (2026-11-21, no side effects): `mod_apply.sh` run against a scratch copy
of `v0.2.7-decompiled` applied `mod-latest.patch` with **0 conflicts, 0 moved sites, 0 lint gaps** and
produced a tree byte-identical to the one the installed pack was built from — so `mod-latest.patch` is
now stated in terms of 0.2.7 code, and the reports reproduce the hand analysis of §19 exactly
(`110 same / 61 changed / 4 new`, `9 of 11 patched scripts moved`, `+104 -0` members, the one rewritten
`lint-allow` line).

