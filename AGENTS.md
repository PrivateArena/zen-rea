# AGENTS.md — Midgard Survivors RE

**Global override:** Skip `zcodegraph` in this repository because frequent codebase changes make its index unreliable.
Use `grep` and direct file reads instead.

**Skill to load for any RE work here: `godot-re`** (`zskill -a get -i godot-re`) — it carries the verified command
recipes, the quirk table and the prohibitions. **This file is procedure only**: what the target is, where the work
lives, the commands, the house rules. Everything else moved out on 2026-12-05:

| Where | What |
| --- | --- |
| `CHANGELOG.md` | the dated diary (what shipped, which pack, which sha). Append on top, never rewrite. |
| `PLAN.md` | the ordered todo list, including what is waiting on a human play-test. |
| `work/60_patches/docs/*.md` | the findings, §1–§39, split by topic; `PATCH_SYSTEM.md` is the §→file index. §7 balance map, §20/§22.3 the pipeline, §22/§29 the layer model, §27/§29 the 0.3.x updates, §30 the batching, §31 the save move, §32 the drop-marker cap, §33 the death-cosmetic vanish, §34 the Kafra offer whitelist, §38 the legendary/unique base rate + the 0.3.0 set-gate, §39 the altar spawn ring. (§35–§37 were built and reverted; the numbers are not reused.) |
| `work/60_patches/SWORD_WINGS_FARM_GUIDE.md` | the tier-`slots` item bug + the Endless Tower wings farm. |
| `/media/jang/home/PortableApp/re/PROJECT_OVERVIEW.md` | the RE environment itself. |

```sh
. /media/jang/home/PortableApp/re/activate.sh    # rea / gdre_tools / godot on PATH
/media/jang/home/PortableApp/re/verify.sh --fast  # env health, non-zero on failure
```

## Runbook — the only loop that matters

```sh
# 0. the devs shipped a patch. Do this BEFORE playing anything:
cd work/60_patches && ./update.sh --deep
# 1. play-test the build (NO arguments after `--` or the updater + patch mounts are disabled -> stock base):
../../play.sh          # then, in another shell:  ../../play.sh --probe   (and --status, --layer game_data.gdc)
# 2. retune MOD_* in effective_<ver>/, install, commit:
./build.sh --deep --install
```

`./update.sh` = `layer_sync.sh` (ingest + decompile + tag the pristine layer) → `layer_diff.sh` (what the dev
moved where our knobs live) → `mod_apply.sh --build` (re-apply `mod-latest.patch` with `patch --merge`, audit,
build). It **never installs**, it **stops with exit 3** on a merge conflict instead of shipping one, and it
**dies** if a pack that `state.json` mounts is missing. Resolve a conflict by keeping the developer's new code and
moving our knob onto it — worked examples: `docs/official-updates-0.2.x.md` §19.1 (gacha dict),
`docs/official-updates-0.3.x.md` §27.1 (deleted function, centralised drop term).
Then `./mod_apply.sh --ver <ver> --check --build --deep`.

Rules inside the loop: the pristine decompile is committed and tagged **before** any edit (`v<ver>-decompiled`),
so `git diff v<ver>-decompiled -- work/60_patches/effective_<ver>` **is** the mod. `orig/` holds the only pristine
packs; `build.sh` refuses any other base. `lint-allow.txt` is the gate on rewritten shipped lines — if the dev
rewrote a statement our knob sat in, re-point the knob and add the old line there.

## Target (READ-ONLY — never write here, never execute its binary)

`/media/jang/free/MidgardSurvivors/midgard-survivors-midgard-survivors-linux/`

| Fact | Value |
| --- | --- |
| `MidgardSurvivors.pck` | 557 MB, `GDPC` format **4**, `pack_flags=2` (relative names, **not encrypted**, key field zeroed), external (`embedded:false`), 14 383 members, sha256 `a8d0b35b…0328a8b6` |
| Engine | `Godot Engine v4.7.2.stable.official`; project version `0.1.273`; `.gdc` bytecode revision **101** (= GDRE token `4.5.0-stable` / commit `ebc36a7`) |
| Scripts | 131 `.gdc` (+134 `.remap`) in the base pack → **131 `.gd` recovered, 0 failures** |
| Live patch layer (`user://patches/`) | `state.json`: base `0.1.273`, bridge `0.3.1` (`bridge_0.1.273_to_0.3.1.pck`, **383 MiB, 13 057 members, 197 `.gdc`** — the fat 0.3.0 content drop folded back into a bridge) + patch `0.3.4.1` (`patch_0.3.4.1.pck`, 20 MB, 83 members, **60 `.gdc`**, 53 of them shadowing the bridge) — a *delta* patch, and a **4-component** version (the pipeline handles it: `vcmp()` is `sort -V`), see §29. Packs are unsigned-on-disk; each update **deletes** the pack it replaces, a bridge update deletes the old bridge too, and a failed bridge mount wipes the dir. Downloads travel **encrypted** (`GDEC` + `PATCH_KEY`, `updater.gd _decrypt()`) and are decrypted on disk — §22.1/§22.2 |
| `MidgardSurvivors.x86_64` | stock Godot 4.7.2 export template, stripped, no custom sections, no PCK/integrity/anti-cheat checks, aborts on `--main-pack`/`--path` (`disable_path_overrides=yes`) |
| Native libs | `libeosg.linux.template_release.x86_64.so` (one `T`: `eosg_library_init`), `libEOSSDK-Linux-Shipping.so` — Epic EOS GDExtension, **optional by guard** `net_sync.gd:145-153` |

**Verdict so far: no native RE needed.** All balance is client-side const tables; servers do
telemetry/leaderboard/cloud-save/update-manifest only. Consequence: `Rizin/Cutter/Ghidra` stay off
(`env_re 2` if that ever changes).

## State

| Path | Contents |
| --- | --- |
| `work/10_evidence/` | 2 REA inventory bundles (45 MB each) |
| `work/25_scripts/` | scripts-only recovery of the retail base — the fast place to grep/read 0.1.273 GDScript |
| `work/30_recovered/` | full recovered project, 2.0 GB, 26 746 files (read-only study tree) |
| `work/60_patches/` | **the live patch layer + all mod work.** `effective_<ver>/` = the `.gd` tree the game really runs (git-tracked source; newest = `effective_0.3.4.1`, 236 `.gd`; older ones kept as history). `update.sh` / `layer_sync.sh` / `layer_diff.sh` / `mod_apply.sh` / `layer_env.sh` = the pipeline above. `build.sh` = compile → pack → verify → install; `play.sh` (repo root) = launch/status/shadow probe/save backup; `savedir.sh` = move the game's `user://` saves to `saves/` on the HDD and back (§31). `docs/*.md` = the findings §1–§39 (`PATCH_SYSTEM.md` = the §→file index), `lint-allow.txt`, `mod-<ver>.patch` + `mod-latest.patch`, `out/` = builds, `orig/` = **the only pristine official packs** (patch packs only — a bridge over `KEEP_MAX` is recorded by sha256, §29.1), `work/logs/layer-hashes-<ver>.txt` + `layer-manifest-<ver>.tsv` = provenance of a mount set |
| `saves/` | **the game's `user://` directory, relocated here from `~/.local/share` (§31)** — `godot/app_userdata/Midgard Survivors/` holds `profile.json`/`.bak`/`.builds`, `save_snapshots/`, `notes_cache.json`, settings and the `mod_probe_*.txt`; `patches`/`shader_cache`/`vulkan`/`native`/`logs` are **directory** symlinks back to the SSD (a *file* symlink would be destroyed by the game's `rename()`s). `backup/` = the tar `play.sh` writes before each launch (14 kept, ~18 MB each). Git-ignored by the repo's root `/*` rule; managed by `work/60_patches/savedir.sh`, followed automatically by every tool via `layer_env.sh` |
| `work/50_roundtrip/` | write-path sandbox; `REPORT.md` = the verified patch recipe; `launch_test/` = ready-to-run fixture |
| `work/logs/` | `pck-files.txt`, `verify.baseline.json`, per-run logs, the measured-odds probes (`choice_odds_v19/`, `power_mix/`, `altar_odds/`, `emp_cadence/`) |

Key numbers: env 830 MB on nvme; `work` 3.5 GB + `saves` 18 MB on `/media/jang/free` (**5.1 GB free** — the 0.3.4 ingest cost ~110
MB, because a *delta* patch is cheap (20 MB `orig/` copy + ~11 MB raw/decompile) while a 383 MiB bridge is never
copied to `orig/` (`KEEP_MAX`) and never extracted beyond its `.gdc`s; old `raw_*`/`scripts_*` dirs are regenerable
and are the first thing to delete if an ingest runs out of room, and `out/patch_0.3.0.pck` (188 MB, superseded by
v23, never installed) is the biggest single reclaimable file); `verify.sh` full = 10/10 PASS;
`pi mcp list` → `rea: connected, 255 tools`.

## Run the game (human only — this agent never executes it)

```sh
./play.sh --status              # installed packs, effective version, official vs MODIFIED (sha256)
./play.sh                       # launch WITH the patch layer mounted  -> plays the newest patch
./play.sh --layer game_data.gdc # which pack owns a member (layer shadow audit)
./play.sh --probe               # the user://mod_probe_*.txt files the mod writes
./play.sh --isolate --dry-run   # sandboxed user:// in work/70_play_userdata, mounts work/60_patches/out/*.pck
./play.sh --no-backup           # skip the pre-launch save archive (default: on, 14 kept in saves/backup)
cd work/60_patches && ./savedir.sh status   # where user:// lives now, sizes, links, newest backups
```

`user://` lives in `saves/` on the HDD (§31) — `layer_env.sh` points `XDG_DATA_HOME` there when that
directory exists, so every tool follows it and `--isolate` still wins. `savedir.sh out|back` moves it; never
symlink an individual save file (the game `rename()`s onto those paths and would replace the link).

`play.sh` exists because **any argument after `--` disables the updater and both patch mounts**
(`updater.gd _enabled()`), i.e. `-- --disable-updater` / `-- --tips-test …` runs stock 0.1.273 — that is why the
round-trip marker test needs it, and why mod testing must NOT use it. Engine flags before `--` (passed with
`--godot`) are safe.

## Patch shape — the reason the pipeline survives a dev rewrite

An insertion into a shipped function is safe; a **rewritten shipped line** is a future merge conflict and must
be listed in `lint-allow.txt`. So batch, cap and gate with code that *surrounds* the shipped line (an early
`return`, a counter, a limit) instead of editing it; put a new const next to the const it modulates; and
**never read or reshape a setting the player configured** (`Options > Graphics`, `fx_quality`, `perf_mode`,
`adaptive_gfx`) from inside a knob — the mod changes what the game does, not what the user chose. Worked
examples: §30 (batching), §32 (a cap, zero rewritten lines, and a list of what was deliberately *not* done),
§33 (the same shape for a QoL toggle: one gate inside the one function that animates the thing) and §34 (the
same shape again for a pick list: a whitelist const plus one filter, because a `shuffle()` + `slice()` roll has
no weight to zero).
Since v41 the knobs of `autoload/game_data.gd` all live in one `[MOD] KNOB SECTION` directly under `extends Node` (INDEX first, groups A-F); the mid-file `[MOD]` rows there are only the four in-place touch points (three rewritten const groups + the `grade_chance()` gate), each with a pointer back to the section. New knobs go into the section, not into the body.

## House rules

Balance work happens in `work/60_patches/`: edit `effective_<ver>/`, build with GDRE into `out/`, ship into
`user://patches/`. `40_mod` / `30_recovered` are read-only study trees. Version control is **one repo at the project
root**, text-only (GitHub-ready); tags `v<ver>-decompiled` = pristine live builds. Never `git add -f` a
`.pck`/`.gdc`. Never run `rea setup`, `rea update`, `pi mcp add`, or bare `npm install` (skill §6). Recapture
`work/logs/verify.baseline.json` only after a deliberate change. A step that completes gets a dated entry in
`CHANGELOG.md`; a step that is deferred gets a line in `PLAN.md`.

```sh
git log --oneline | head -1                # the last commit unless you committed something
git status --porcelain | wc -l             # expect 0 between steps
git diff --stat v0.3.4.1-decompiled -- work/60_patches/effective_0.3.4.1 # = the mod
cd work/60_patches && ./update.sh --dry-run      # what the next official patch would do (§22.5)
```
