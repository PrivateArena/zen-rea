# §5 · §8 · §31 — our workspace: directory inventory, git rules, where user:// lives and how saves are backed up

> Part of `../PATCH_SYSTEM.md` (the index of findings). `§N` references elsewhere in the repo — in
> `*.sh` comments, `effective_*/**/*.gd` mod comments, `mod-*.patch`, `lint-allow.txt`, `PLAN.md` —
> address these sections by number and resolve through that index.
> Sections in this file: §5 directory inventory, §8 version control, §31 save location.

## 5. Artifacts in this directory

| Path | Contents |
| --- | --- |
| `raw_0.2.3/`, `raw_0.2.0/` | raw `.gdc` members of the two packs (`--extract --include='*.gdc'`) |
| `base_remaps/` | the 134 `.gd.remap` files extracted from the retail PCK (needed to name the originals) |
| `merged_probe.pck`, `build_0.2.0(.pck)` | bridge/patch packs with the base remaps grafted on (`--pck-patch`) so `--recover` can decompile them |
| `scripts_full_0.2.3/` (58 `.gd`), `scripts_full_0.2.0/` (117 `.gd`) | per-layer decompiles |
| **`effective_0.2.3/`** | **167 `.gd` = base(0.1.273) ← bridge ← patch, the tree the shipped game really executes. Read this one — and edit THIS one: it is git-tracked, so `git diff v0.2.3-decompiled -- work/60_patches/effective_0.2.3` after an edit is the whole mod.** |
| `build/`, `out/` | generated: `build/*.gdc` (GDRE compile of the edited scripts) → `out/patch_0.2.3.pck` (shippable pack). Ignored by git, rebuild with the block below |
| `probe_fidelity/` | `game_data.gdc` recompiled from its own decompile (194 B / 0.05 % smaller than the shipped one → GDRE round-trip is *not* byte-provable, which is why we prefer editing small scripts) |

Recipe that produced them (GDRE only decompiles a `.gdc` when a matching `.remap` sits beside it,
hence the graft step; the 33+9 scripts that are *new* in the patches were finished one-by-one with
`--decompile=<file.gdc> --bytecode=4.5.0-stable`):

```sh
. /media/jang/home/PortableApp/re/activate.sh
G=/media/jang/home/PortableApp/re/bin; W=/media/jang/free/MidgardSurvivors/zen-rea/work
P="/home/jang/.local/share/godot/app_userdata/Midgard Survivors"
"$G/gdre_tools" --extract="$P/patches/patch_0.2.3.pck" --include='*.gdc' --output=$W/60_patches/raw_0.2.3
"$G/gdre_tools" --extract="$PCK" --include='*.remap'  --output=$W/60_patches/base_remaps      # PCK = retail pack
"$G/gdre_tools" --pck-patch="$P/patches/patch_0.2.3.pck" --patch-file=<remap>=res://<path>.gd.remap … \
                --output=$W/60_patches/merged_probe.pck
"$G/gdre_tools" --recover=$W/60_patches/merged_probe.pck --scripts-only --output=$W/60_patches/scripts_full_0.2.3
```

## 8. Version control of this work

One repo at the project root, default-deny `.gitignore` (text only: 177 files / 5.6 MB → GitHub).
`effective_0.2.3/` is committed and tagged **`v0.2.3-decompiled`**, so the pristine live build is the
baseline and every balance edit is a reviewable `git diff` that also drives the build list above.
`work/40_mod/.git` was deleted 2026-11-19 (813 MB of objects for a 2.0 GB duplicate of
`30_recovered/`, path+size identical and a 60-file md5 sample with zero mismatches).

## 31. Where user:// lives, the rename-vs-symlink hazard, and the save backup (2026-12-08)

Measured layout of `~/.local/share/godot/app_userdata/Midgard Survivors/` before the change (520 MB):

| entry | size | what it is |
| --- | --- | --- |
| `patches/` | 403 MB | the mount layer (§22) — read **lazily during play**, so it belongs on fast media |
| `shader_cache/` | **107 MB** | compiled **GLES3** shader cache (the game runs the GL compatibility driver), 151 files, touched most runs |
| `profile.json` / `.bak.json` | 1 MB each | the save (§30: 1 MB because `storage` holds 397/501 warehouse items) |
| `profile.builds` | 4.9 MB | `build_card.gd:508` = `Save.PATH.get_basename() + ".builds"`, the exported-build store |
| `save_snapshots/` | 9.5 MB | the dev's own 10-deep rotation (`SNAP_EVERY_MS = 20 min`, `SNAPS_KEPT = 10`) |
| `notes_cache.json` | 1.8 MB | notes/leaderboard cache |
| `native/` 1.6 MB, `logs/` 300 KB, `mod_probe_*.txt` ×9, `language.txt`, `server_flags.json`, `memlog*.csv` | ~2 MB | GDExtension extract, engine log + `MODPROBE` tee (§20), our probes, settings |

So the actual **data** is 19 MB and the rest is caches and packs.

### 31.1 Why you may not symlink a save file — three `rename()`s eat the link

The obvious "move the save to the HDD" recipe (move each file, `ln -s` it back) **undoes itself on the
first save**, because POSIX `rename()` replaces the final symlink component instead of following it:

| site | operation | effect on a symlinked `profile.json` |
| --- | --- | --- |
| `save.gd:843` | `rename(PATH → BACKUP_PATH)` | the **link** is moved to `profile.bak.json`; the HDD copy is now the "backup" |
| `save.gd:845` | `rename(TMP_PATH → PATH)` | a **regular file** `profile.json` appears on the SSD; the relocated copy is frozen, silently |
| `main.gd:3402` | `rename(user://memlog.csv → user://memlog_prev.csv)` | same trick on the memlog pair |

And the two biggest writers are not even in a hand-picked list: `profile.tmp` (the 1 MB write itself,
`save.gd:837`) and `profile.run` (the 15 s autosave, `run_save.gd` `path()` = `Save.PATH.get_basename() +
".run"`). Also `updater.gd` deletes and re-creates packs and `state.json` (`FileAccess.open(STATE, WRITE)`
at `:340`/`:456`, `remove_absolute` for replaced packs), so nothing inside `patches/` may be a link either.

**Therefore: relocate the DIRECTORY, and put back DIRECTORY links.** A rename is then always between two
paths inside a real directory, which is exactly what the game does today.

### 31.2 The layout in use

`work/60_patches/savedir.sh out` moved the 19 MB of data to `<repo>/saves/godot/app_userdata/<app>/` (the
HDD — `df` puts `/media/jang/free` on `/dev/sdb3` against `/` on `/dev/nvme1n1p4`, two different disks indeed) and left **directory** links for the
caches and the mount layer:

```
<repo>/saves/godot/app_userdata/Midgard Survivors/
    profile.json  profile.bak.json  profile.builds  save_snapshots/  notes_cache.json
    server_flags.json  language.txt  memlog*.csv  mod_probe_*.txt        <- the HDD, 19 MB
    patches -> ~/.local/share/godot/app_userdata/Midgard Survivors/patches        <- NVMe, 403 MB
    shader_cache|vulkan|native|logs -> the same                            <- NVMe, 109 MB
```

`layer_env.sh` gained the resolution (so `play.sh`, `build.sh`, `update.sh`, `mod_apply.sh`, `--probe`,
`--layer` all follow it without a flag):

```sh
SAVES_DIR="${SAVES_DIR:-$ROOT/saves}"
if [ -z "${XDG_DATA_HOME:-}" ] && [ -d "$SAVES_DIR/godot/app_userdata/$APP" ]; then
  export XDG_DATA_HOME="$SAVES_DIR"
fi
USER_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/godot/app_userdata/$APP"
```

An explicit `XDG_DATA_HOME` always wins (so `play.sh --isolate`, which sets its own sandbox, is unaffected),
and if the relocated directory is absent nothing changes at all. `play.sh` gained `--saves[=DIR]` /
`--no-saves`; because every path is derived at *source* time those two are read in a pre-pass before
`layer_env.sh` is sourced. Undo the whole thing with `savedir.sh back`.

### 31.3 The backup: before the launch, not after

`play.sh` now archives the user dir **pre-launch** and again after a **clean exit** (`--no-backup`,
`--backups=N` default 14, `--backup-dir=DIR` default `<repo>/saves/backup`). Pre-launch is not a style
choice: `flush()` writes `profile.tmp` and renames it over `profile.json`, so a copy taken while the game
runs can catch the pair mid-swap. Pre-launch nothing holds the files, so the archive is consistent; the
post-exit copy gives the freshest state; a crash leaves the pre-launch one. Excluded: `patches`,
`shader_cache`, `vulkan`, `native`, `logs`, `*.tmp` — 18 MB per archive, ~250 MB at the default rotation.

Honest limits, so nobody over-trusts it: the archives live on the **same spindle** as the relocated saves,
so they guard a bad update, a bad mod, a bad `rm` — not a dead HDD (point `--backup-dir` at another disk
for that); and the game's own `.bak` + `save_snapshots/` were never protection against anything except a
corrupted write, since they sit next to the file they can replace.

Why an HDD at all, after §30 cut the run's writes from 42 GB to ~1 GB: the remaining ~0.5 MB/s is
irrelevant to wear (≈ 184 TB of play per 300 TBW is ~163 000 hours). The relocation is about keeping the
15 MB of hand-made progress off a disk that gets re-partitioned, not about endurance. If the GL shader
cache or a 30 s spin-up ever costs noticeable startup time, that is the knob to revisit: `shader_cache`
is a *cache*, so deleting it is free (the game recompiles) — unlike everything else here.

