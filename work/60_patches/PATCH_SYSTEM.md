# Patch system of Midgard Survivors — as reverse-engineered 2026-11-19

Subject: `/home/jang/.local/share/godot/app_userdata/Midgard Survivors/patches/` · driver script
`scripts/autoload/updater.gd` (autoload #1, present in the **base** PCK only).
Everything below was read from decompiled bytecode or measured on this host; nothing was executed
from the game binary.

## 1. What the folder actually is

| File | Bytes | sha256 (short) | Role |
| --- | --- | --- | --- |
| `bridge_0.1.273_to_0.2.0.pck` | 166 723 596 | `b0266960…` | one-shot "bridge": full content delta 0.1.273 → 0.2.0 · **8 452 members** · ships its own `res://project.binary` |
| `patch_0.2.3.pck` | 11 720 768 | `680b5dfd…` | current incremental patch 0.2.0 → 0.2.3 · **123 members** (58 `.gdc`, 25 `.ctex`, 25 `.png.import`, 7 `.po`, 2 `.json`, 3 `.remap`) |
| `state.json` | 150 | — | `{"base":"0.1.273","bridge":{"file":…,"version":"0.2.0"},"file":"patch_0.2.3.pck","version":"0.2.3"}` |

All three packs are **`GDPC` format 4, `pack_flags=2`, unencrypted** (identical 32-byte headers to
the retail PCK). They are decrypted on write: the manifest ships AES-encrypted packs and
`updater.gd:_decrypt()` (`FileAccess.open_encrypted_with_pass`, `PATCH_KEY =
"MgjDAvDBYHMthDcux0-PQvBk7Afl0U-V"`) writes the plaintext pack we see on disk.

`../patches2/` is a byte-identical hand-made duplicate (same sha256 for both packs). Nothing in the
game reads it — the updater only knows `DIR = "user://patches"`. Treat it as the pristine backup.
`../bridge_0.1.273_to_0.2.0.pck.part0` (0 B, in `app_userdata/`, not in `patches/`) is a dead
multi-part download remnant; inert.

## 2. Mount order and who wins

`Updater._init()` (runs before any other autoload, therefore always the **base** copy of the
script — an autoload resolves `res://…` before the packs that would override it are mounted):

```gd
ProjectSettings.load_resource_pack(user://patches/bridge_0.1.273_to_0.2.0.pck)   # first
ProjectSettings.load_resource_pack(user://patches/patch_0.2.3.pck)               # second
```

`load_resource_pack` pushes the pack to the **front** of the search list, so the last one mounted
shadows the earlier ones. Verified empirically on this host with two hand-made packs
(`work/logs/packorder/`, `probe.gd`, Godot 4.7.2 headless):

```
load A(…/A.pck) -> true
load B(…/B.pck) -> true
MARKER res://a.txt = LAYER_B       # later-mounted pack wins
MARKER res://only_b.txt = B_ONLY   # members unique to one layer stay visible
```

**Effective precedence for any file: `patch_0.2.3.pck` > `bridge…pck` > `MidgardSurvivors.pck` (0.1.273).**

Same probe also showed a mounted pack does **not** change running `ProjectSettings`
(`application/config/name|version` and a custom key stayed unchanged) — consistent with the game's
own bookkeeping (`_base` vs `_eff_base`), and it means the `project.binary` inside the bridge pack
never takes effect at runtime. Patches therefore cannot add autoloads or change project settings.

## 3. Integrity, tampering, and re-download behaviour

| Check | Where | Consequence |
| --- | --- | --- |
| sha256 of a **downloaded** pack | `updater.gd:378` `FileAccess.get_sha256(tmp) != patch.sha256` | download-time only, on the temp file, before `_decrypt` |
| hash of the **on-disk** pack at mount | — | **none.** `load_resource_pack` only needs a readable GDPC header → an edited pack is mounted silently |
| `state.base != ProjectSettings version` | `updater.gd:96` | `_clear_patches()` **deletes every file in `patches/`**, runs stock 0.1.273 |
| manifest version newer than local | `updater.gd:_on_manifest` | dialog → download → replaces the pack file and deletes the old one → **our edits are lost** |
| runtime "HP seal" | `player.gd:67-90 _reseal/_check_seal` | detects out-of-game HP writes (trainer) → sets `tampered`, blocks titles/feats + flags leaderboard. **Not** a file check; edited balance code is invisible to it |
| any pck/asset hash, signature, anti-cheat | — | none found across the 167-script effective tree (only `cloud_save.gd` content-hash dirty-flag + AES key derivation, and an RSA pair used for signed kick/dev messages) |

Updater off-switches (all verified in `updater.gd:_enabled()`): any CLI user-arg starting with
`--` except `--update-url`/`--lang` (that is why `-- --disable-updater` works, and also why
`-- --tips-test …` skips patches); a `coop_preview.txt` file next to the executable; macOS; web;
editor. `--update-url <url>` is honoured, so a self-hosted `manifest.json` is a supported channel.

## 4. Where the balance lives (this is the decisive fact)

`patch_0.2.3.pck` **replaces the whole gameplay script layer**:
`scripts/autoload/game_data.gdc` (the const tables: `MONSTERS`/`SKILLS`/`ITEMS`/`STAGES`), plus
`enemy`, `main`, `player`, `tower_run`, `tower_events`, `skills`, `summons`, `equipment`, `uniques`,
`trade`, `titles`, `karma`, `homunculus`, `job_engines`, `leaderboard`, `run_save`, `save`,
`net_sync`, `town`, `menus`, `hud`, … (58 scripts). The bridge replaces 117.

Consequence: **editing `game_data.gd` in the retail 0.1.273 PCK has no effect at all** — the patch
layer shadows it. Files that no patch touches (all `.tscn`/`.tres`, models, most audio, and
`project.binary`) are still served from the base PCK, so *scene* edits must go into the base pack.

Rule of thumb: **write your file into the highest layer that already ships it** — for gameplay
scripts that is `patch_0.2.3.pck`; for files only in the bridge (e.g. `tower_traps.gdc`,
`hel_tower.gd`) also put them in `patch_0.2.3.pck`, which wins by mount order.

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

## 8. Version control of this work

One repo at the project root, default-deny `.gitignore` (text only: 177 files / 5.6 MB → GitHub).
`effective_0.2.3/` is committed and tagged **`v0.2.3-decompiled`**, so the pristine live build is the
baseline and every balance edit is a reviewable `git diff` that also drives the build list above.
`work/40_mod/.git` was deleted 2026-11-19 (813 MB of objects for a 2.0 GB duplicate of
`30_recovered/`, path+size identical and a 60-file md5 sample with zero mismatches).

## 7. Balance map (v0.2.3, for the nerf work)

Scaling clock inside a round — `main.gd:4936 scale_time()` = raw elapsed seconds in a stage, or
`(eff()-1) * TOWER_FLOOR_TIME(5.0)` / `TOWER_BOSS_FLOOR_TIME(15.0)` on tower floors; consumed at
`main.gd:5429-5440`:

| Knob | v0.2.3 | Note |
| --- | --- | --- |
| `game_data.gd:11355 scale_hp` | `1.0 + t / 150.0` | crowd HP; 5× @10 min, 9× @20 min. Also drives mob damage |
| `game_data.gd:11361 scale_boss_hp` | `1.0 + t / 600.0` | boss/elite HP |
| `game_data.gd:11351 spawn_rate` | `1.0 + t / 170.0` | spawn frequency |
| `enemy.gd:240` | `damage = def.damage * (1.0 + (time_scale - 1.0) * 0.6) * 1.25` | HP curve reused as damage curve |
| `game_data.gd:44 / :60` `TOWER_HP_STEP / TOWER_DMG_STEP` | `1.06` / `1.035` per floor (`tower_run.gd:908-920`), vs player `TOWER_FLOOR_DMG 1.02` (:103) | 4 %-point/floor compounding gap |
| `game_data.gd:119 HEL_TOWER_PACE` | `5.0` | Hel tower evaluates floor `f` as `100 + 5f` (`tower_run.gd:97-100`) — the real high-floor wall |
| `game_data.gd:9791/9797 HELL_HP / HELL_HP_LATE` | `2.0` / `2.15` per hell level, `HELL_HP_SQUEEZE` (:9807) | steepest term in the game; `_LATE` + `SQUEEZE` + `TOWER_PAST_*` are all **new in the patches** |
| `game_data.gd:1613/1614 ENDLESS_MOB_HP_GROWTH / _DMG_` | `1.36` / `1.22` per 40 s endless step | |

Tower hazards ("ground strike / lightning / laser") — `scripts/core/tower_traps.gd` (bridge layer),
scheduled from `tower_run.gd:213`, active `bolts` ≥ floor 5, `beam` ≥ 12, `spikes` ≥ 20, `boulder` ≥ 28
(`game_data.gd:348-353`):

| Hazard | Line |
| --- | --- |
| lightning `Rayo de la torre` | `tower_traps.gd:142` → `world._hell_blast(spots, 1.7, cast, pct, …)` |
| ground strike `Púas de la torre` (10 blasts) | `tower_traps.gd:196` → same |
| laser `Viga arcana` | `tower_traps.gd:180` `h.take_damage(h.max_hp * pct, world, null, true)` |
| boulder `Roca de la torre` | `tower_traps.gd:234` (same shape) |
| safe-circle burst `Estallido de la torre` | `tower_traps.gd:115` (called with `pct * 1.5`) |

`_hell_blast` routes to `Player.hell_hazard` (`main.gd:15406-15407`), which lands at
`player.gd:3412`:

```gd
take_damage(max_hp * pct * (1.0 + GameData.HELL_STILL_STEP * _hazard_stack), world, null, true, true)
```

`pct` is a share of **our own max HP** — `tower_traps.gd:46-50`: `TOWER_TRAP_PCT 0.05` +
`TOWER_TRAP_PCT_STEP 0.0015 × (floor-5)` capped by `TOWER_TRAP_PCT_MAX 0.16`, then
`+ TOWER_PAST_TRAP_PCT_STEP 0.0014` per floor past 100 up to `TOWER_PAST_TRAP_PCT_MAX 0.3`;
`HELL_STILL_STEP 0.5 × HELL_STILL_MAX 4` = ×3.0 for not moving 2.5 m within 25 s ⇒ **0.9 × max_hp in
one hit**, ×(10 spikes / 5 bolts / 2 beams), with `many = 1 + past150 + past250` concurrent hazards
and a cadence that tightens to 2.0 s. Because the call passes `pierce=true, hazard=true` it skips
armour+VIT (`player.gd:3558`), skips grade mitigation (`:3459`), cuts Guard chance ×0.25
(`:3509`, `HELL_BLOCK_MULT`), pierces 60 % of shields (`:3560`, `HELL_SHIELD_PIERCE`), and is
explicitly excluded from the "¡Aguanta!" one-hit death save (`:3600-3604`).

## 9. Mod v1 — installed 2026-11-19 (built pack sha `954f68c592f08da0…`)

Trigger: a real 0.2.3 run died at **Endless Tower floor 267 to `Roca de la torre`** (22 min, Lv 460,
134.9 Qi/s, 4.6 M damage taken). Three scripts edited under `effective_0.2.3/`, nothing else touched
— `game_data.gd`, `main.gd` and `player.gd` stay byte-untouched on purpose (§5 `probe_fidelity/`).

| Knob (file) | Vanilla | Mod v1 | Why |
| --- | --- | --- | --- |
| `MOD_TOWER_FLOOR_CAP` (`core/tower_run.gd:8`) — exponent of `TOWER_HP_STEP` / `TOWER_DMG_STEP` | unbounded: floor 267 → HP ×5.4e6, dmg ×9 414 | `90.0` → past floor ~91 HP ≤ ×189, dmg ≤ ×22 | floors 1-90 stay exactly vanilla; the exponential tail (and Hel `eff() = 100 + 5f`, which is what makes a "floor 20" be evaluated as floor 200) is what is absurd. Speed growth left alone |
| `MOD_TIME_SCALE_CAP` (`core/enemy.gd:212`) — round clock `scale_hp = 1 + t/150` | floor 267 ⇒ `scale_time` 1 330 s ⇒ HP ×9.87, contact dmg ×7.90 | `3.0` ⇒ ×3.00 and ×2.75 | clamped *by dividing the excess time factor out of* `hp_scale`, so the danger/hell/coop/karma multipliers inside it are preserved; the same cap bounds `time_scale`, which feeds `damage` at `enemy.gd:243` |
| `MOD_TRAP_PCT_CAP` (`core/tower_traps.gd`) | hazard = 30 % of *our own* max HP per hit at floor 267; ×3.0 from the stillness stack ⇒ 90 % | `0.1` ⇒ 10 %, worst 30 % | clamped in `tick()` **and** in all five leaf hazards (`_bolts`, `_beams`, `_spikes`, `_boulder`, `_refuge`), so `survive_strike()` cannot bypass it |
| `MOD_TRAP_EVERY_MIN` | cadence tightens to 2.0 s past floor 100 | `4.0` s | half as many hazards |
| `MOD_TRAP_MAX` | `many` = 3 concurrent hazards ≥ floor 250 | `2` | |

Not changed (next levers if high-`danger` stages still feel unfair — all of these live in
`game_data.gd`, so using them means recompiling that 11 762-line file): `HELL_HP 2.0` /
`HELL_HP_LATE 2.15` per hell level, `DANGER_HP_CROWD(_LATE) 1.24/1.34`, `ENDLESS_MOB_HP_GROWTH 1.36`
per 40 s, `spawn_rate 1 + t/170`, `TOWER_CROWD 32`. A cheaper alternative that keeps `game_data.gd`
untouched: cap the *total* multiplier arriving in `Enemy.setup` (a `MOD_HP_SCALE_CAP` alongside
`MOD_TIME_SCALE_CAP`), which trims the hell tail without touching the tables.

Build / ship / undo (one command each, all verified offline — only the game launch is a human step):

```sh
./build.sh                 # compile changed scripts -> out/patch_0.2.3.pck + member-hash verification
./build.sh --install       # + back the official pack up to orig/ and drop it into user://patches
./build.sh --restore       # put the pristine official pack back
./build.sh --diff          # review the source changes (git diff against v0.2.3-decompiled)
```

`build.sh` derives its file list from `git diff v0.2.3-decompiled`, always patches the **official**
pack (`orig/` once it exists, so mods never stack), refuses a modded base pack, and checks that every
other member survived. Verification evidence for v1: `members 123 -> 124` (the added one is
`res://scripts/core/tower_traps.gdc`, which no layer shipped in this pack), 3/3 replaced members
sha256-match `build/*.gdc`, all 120 other members present, and `decompile(compile(source))` differs
from the source only by stripped comments — i.e. the shipped bytecode carries exactly our edit.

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

## 11. Mod v2 — adventure/hell "Mechanics" cap + in-game proof (installed 2026-11-19)

Evidence from a real adventure run (Thor Volcano, Hell 14, Hard, Frenzy, 40:00, Lv 519, ~1 M HP):
damage **taken** 11.4 M of which **"Mechanics" 7.1 M (62 %)**, `Hits 54`, `Max hit 514k`, `Average 131k`.

**Why "Mechanics" is a category at all** — `World.meter_take()` (`core/main.gd:7123`):

```gd
	var key: = "mechanics" if pierce else "shots"
	if from != null and is_instance_valid(from):
		key = from.id if not pierce else "mechanics:" + from.id
```

so the plain *Mecánicas* row = **every `take_damage(…, from = null, pierce = true)`** (`taken_label()`
`core/main.gd:7267`). The `hazard` flag is irrelevant to the category, it only changes in-hit math.
Ten such sites exist; only three of them pass through `Player.hell_hazard()`, so a cap there is not
enough — the choke point has to be `Player.take_damage()` itself:

| pct (share of *our* max HP) | source | route |
| --- | --- | --- |
| 0.15 hell rain (`HELL_RAIN_PCT`, every 9 s × `hell_pace()`) | `main.gd:15365` | `hell_hazard` |
| 0.18 wandering meteors (`HELL_METEOR_PCT`, every 14 s) | `main.gd:15321` | `hell_hazard` |
| 0.12 Surtr heralds (`HELL_HERALD_PCT`, 3 s each) | `main.gd:15205` | `hell_hazard` |
| 0.08 revenge of the fallen (`HELL_REVENGE_PCT`) | `main.gd:11435` | `hell_hazard` |
| 0.1 × ability dmg ⇒ 0.14-0.18 shadow-MVP mechanics (`HELL_SHADOW_PCT`, Ifrit 1.8/1.5/1.5/1.4) | `hell_late.gd:318` | `hell_hazard` |
| 0.08 storm bolts (`STORM_PCT`, 3 bolts / 12 s) | `main.gd:15409` | **direct** |
| ≤0.12 Niflheim fog, **1 Hz** (`HELL_FOG_PCT + RAMP·t` capped by `_MAX`) | `hell_late.gd:477` | **direct** |
| 0.025 pool / **0.30** burst (`MARK_POOL_PCT`, `MARK_PCT`) | `hell_late.gd:1371`, `:1459` | **direct** |
| 0.06 corrupt burst (`KARMA_ROUTES.dark.foe_burst`) | `karma.gd:287` | **direct** |
| tower hazards | `tower_traps.gd` | already capped by mod v1 leaves |

**Their 514 k is exactly the vanilla worst case:** highest `pct` available at Hell 14 is 0.18 (meteor,
or shadow `0.1 × 1.8`), times the stillness stack `1 + HELL_STILL_STEP 0.5 × HELL_STILL_MAX 4 = 3.0`
⇒ **0.54 × 1 M ≈ 540 k**; average 131 k ⇒ typical 0.08-0.18 with a 0-1 stack. No adventure hazard
ramps `pct` with time — only cadence (`hell_pace()`) and the stack. And `plain` at `player.gd:3600`
excludes pierce hits from the "¡Aguanta!" save, so nothing absorbs it: two stacked hits = death.
Worse, `player.gd:3466` multiplies hazard damage by `1 + HEL_PACT_TAKEN 0.2 × karma boons` (unbounded),
which alone can push a hit past 100 % of max HP.

**Fix (4th file: `core/player.gd`).** Ceiling applied after every mitigation and before shields absorb,
keyed on the same predicate the report uses, so it covers all ten sites and any future one:

```gd
	if pierce and from == null and amount < max_hp * MOD_MECH_EXECUTE_OVER:   # 4x: tour/debug executes use 1e9..1e12
		var ceiling: = max_hp * MOD_MECH_PCT_CAP                            # 0.15 -> 54% becomes 15%
		if amount > ceiling: amount = ceiling
```

`MOD_MECH_PCT_CAP = 0.15`, `MOD_MECH_EXECUTE_OVER = 4.0`. Consequences: worst hazard 0.54 → **0.15**
of max HP, so 4 clear hits are needed; `hel_pact` boons still multiply but the ceiling is applied after
mitigation, so a boon-scaled hit is capped too; the game's own debug/tour executions (1e9..1e12) are
untouched; ordinary enemy contact/projectiles (`from != null`) and mob specials are unaffected.
Not changed on purpose: the "¡Aguanta!" save stays excluded for hazards (that is a design decision,
available as an option if 15 % still feels unfair in bursts).

**Runtime proof that the mod is what is running.** Each patched script now reports itself once from
inside the game — `print()` reaches `user://logs/godot.log` (file logging is on by default; the game's
own `HITCH`/`LOAD` lines prove it) and a small file lands in the user dir:

| file | written when |
| --- | --- |
| `user://mod_probe_enemy.txt` | first monster spawn (any mode, seconds after a run starts) — tag + all 4 cap values |
| `user://mod_probe_player.txt` | first mechanics hit that got capped — label, hit before/after, max HP, share |
| `user://mod_probe_traps.txt` | first tower hazard (floor ≥ 5) — floor + clamped pct, proves the added member beats the bridge |

`./play.sh --probe` prints them and compares their timestamps with the installed pack, so
"did the new build actually load?" is a yes/no answer instead of a guess.

**Process lesson, kept as a gate.** The `player.gd` patch was first written with a match string that
covered only `extends Node` of `extends Node3D`, leaving `false3D` behind and silently changing the base
class. GDRE's `--compile` did **not** reject it (no project context = no full analysis); the round-trip
decompile exposed it. `build.sh` now refuses to build unless every source line that disappears is either
re-added verbatim or listed in `lint-allow.txt` (the three lines the mod genuinely rewrites), and
`--deep` decompiles the built `.gdc` and lists source lines it cannot show back.

### v3 (same session): probes that also measure the effect

The v2 probe printed `%.1f` literally (a format placeholder inside a `const` string) and only wrote a
file when a hit was actually capped - absence was therefore ambiguous. v3 (built sha `405d4f477bc5e166…`)
reports values as literals and turns the probes into counters:

* `mod_probe_enemy.txt` — rewritten every 512 spawns: `spawns=`, `clock_capped=n (%)` = how often the
  round-clock cap actually engaged.
* `mod_probe_player.txt` — first mechanics hit and every 8th: `hits`, `capped`, `avoided_total`
  (damage the cap absorbed), `worst_hit` and its share of max HP, `last_label` = the Spanish source
  name (`Meteoros errantes`, `Tormenta`, `La niebla de Niflheim`, …) so we can see *which* mechanic
  dominates instead of the aggregate "Mechanics" row.

Both blocks were executed verbatim under the real Godot 4.7.2 headless (throwaway `/tmp/probefmt`
project, code extracted from the sources with awk) before shipping — the only way to catch
format-arity mistakes, since GDRE compiles them happily and the game would just print garbage.

## 12. Mod v4 — level-up rarity (installed, pack sha `3fa02c7bff41e017…`)

**The roll.** `add_xp` → `leveled_up` (cosmetic only) → `main.gd:4492` opens the panel →
`World.level_choices()` → `Player.offered_choices()` → `build_choices()` → `_choice_pool()` →
`_pick_choices()` (weighted by entry `w`, *no rarity yet*) → then **one independent roll per card** in
`Player._roll_rarity()` (`core/player.gd:5188`), whose only randomness is a single `randf()` over
`GameData.CHOICE_RARITY`:

```gd
	const CHOICE_RARITY: = [                       # game_data.gd:8585
	{"name": "Común",      "steps": 1, "w": 70.0},
	{"name": "Rara",       "steps": 2, "w": 22.0},
	{"name": "Épica",      "steps": 3, "w": 7.0},
	{"name": "Legendaria", "steps": 3, "w": 1.0, "all_stats": 1}]
	const CHOICE_LUK_SHIFT: = 1.2
```

P(tier) = `w/Σw`, and luck moves mass out of Común (`shift = min(w0 - 20, 1.2 * eff_stat("luk"))`), so
at 0 luck a legendary is **1 %** and even at the luck ceiling only **2.7 %**. No pity, no per-run cap,
no per-stage/danger/time ramp — that 1 % is all you ever get.

**SUPERSEDED by §25 (mod v19):** the shipped luck shift quoted below no longer runs, and `MOD_CHOICE_W` is
only the **0-luck** row of the new ramp. Everything in this section is mod v4..v18 behaviour, kept as history.

**The change** is a pure insertion in `_roll_rarity`, so `game_data.gd` stays byte-untouched: the
shipped table is read, then `w` is overwritten with `MOD_CHOICE_W = [52, 27, 15, 6]`; the roll, the
luck shift, `steps` and `all_stats` still come from the shipped rows, and `rarity` still indexes
`CHOICE_RARITY`, so colours/sounds/ribbons/`Legendaria · +3` are the game's own.

Measured with the real Godot 4.7.2 runtime, replaying the extracted function body (200 000 rolls per
cell, vanilla vs mod):

| luck | vanilla | mod v4 |
| --- | --- | --- |
| 0 | 69.9 / 22.1 / 7.0 / **0.97 %** | 52.1 / 26.9 / 15.0 / **6.00 %** |
| 10 | 58.1 / 30.8 / 9.8 / 1.33 % | 37.6 / 35.2 / 19.5 / **7.76 %** |
| 20 | 46.0 / 39.6 / 12.6 / 1.83 % | 24.3 / 42.7 / 23.6 / **9.44 %** |
| ≥ ~27 (ceiling) | 22.4 / 56.8 / 18.3 / 2.56 % | 16.9 / 46.8 / 26.1 / **10.24 %** |

Your last run had LUK 131 ⇒ `eff_stat` = `_capped(base) + _capped(run)` with `MAX_STAT 10` and
`OVERSTAT_EFF 0.5` ⇒ far past the shift ceiling, so expect the bottom row: roughly **1 legendary in 10
offers** (was 1 in 40), epic+legendary ≈ 36 %.

**Side effects to know about**

1. A legendary offer also grants `all_stats: 1` = **+1 to every stat** (`player.gd:5329-5331`), so ~7 %
   of ~500 picks ≈ +35-50 to all six stats per run instead of ~5. That is the game's own reward, not a
   new mechanic — but it is the dominant power effect of this change. If it turns out too strong,
   the honest knob is `MOD_CHOICE_W` (use e.g. `[60, 27, 10, 3]` for half the rate).
2. `steps = 3` on a skill already at `MAX_SKILL_LEVEL 5` is wasted unless `grows_past_cap(id)`, so
   maxed builds will see more dud cards. Fixable later by skipping tiers 2-3 for entries at cap.
3. Scope is exactly the level-up-style flows: level-up, the Sage start box, reroll, banish replacement,
   autopick, and (in co-op) the host's rolls. **Untouched:** gear drops (`LEGENDARY_CHANCE 0.0075`,
   `ELITE_LEGENDARY_CHANCE 0.0008`, `HELL_LEGEND_EACH/_STEP`, `TOWER_FACE_LEGEND*`), gacha
   (`GACHA.odds.legendary 0.01`, pity 12), star smith, tower blessings/wheel, Morroc toys.
4. `ui/guide.gd:77` builds the help text from the shipped table, so the in-game guide will still quote
   the vanilla odds.

**New probe:** `user://mod_probe_choices.txt` (rewritten every 64 rolls) shows the measured
distribution — `rolls=… Epica=… Legendaria=… P(legend)=x.x%` — so the rate is verifiable from your own
run instead of from this table.

## 13. Mod v5 — Tower wheel rebalanced (installed, pack sha `c2900c95fb773704…`)

`GameData.TOWER_WHEEL` (`autoload/game_data.gd:298`) is a 10-slot rim rolled by the single
`TowerEvents._wheel_pick()` (`core/tower_events.gd:483`, one `randf()`), used for every spin
(`TOWER_WHEEL_SPINS = 4` per event, solo: `_wheel_turns()` returns `[]` so the loop runs 4 times), plus
the host-side timeout re-roll in `_tick_wheel`. Shipped weights: 5 buffs `w=12`, 4 curses `w=8`,
`super` `w=3` (Σ 95).

Re-weighted by id inside `_wheel_pick` via the inserted `_wheel_w()` helper (`MOD_WHEEL_W`), so the
table, the `mods`, the `floors` duration of curses and the whole UI stay as shipped. Measured with the
real Godot runtime by replaying the patched `_wheel_pick` (200 000 events × 4 spins, vanilla twin
side by side):

| slot | vanilla | mod v5 |
| --- | --- | --- |
| `super` — ¡GRACIA DE LUCILE! (+50% dmg, +40% hp, +25% aspd, +15% move, permanent) | 3.15 % | **28.04 %** |
| each buff (Furia / Corazón de hierro / Pulso veloz / Suerte / Viento) | 12.6 % | 14.1 % |
| each curse (`curse_dull` -20% dmg, `curse_frail` -20% vida, `curse_heavy` -15% mov, `curse_slow` +25% rec) | 8.4 % | **0.39 %** |
| per event (4 spins): at least one curse | **80.7 %** | **6.1 %** |
| per event: at least one super | 12.0 % | **73.2 %** |

Probe: `user://mod_probe_wheel.txt` (rewritten every 4 spins) → `spins=… super=… (P=x%) fury=… …`.

## 14. Update 0.2.3 -> 0.2.4, as executed (2026-11-20) — §10 recipe is now PROVEN

What the updater did to us: `patch_0.2.3.pck` (our modded copy) was **deleted**, `patch_0.2.4.pck`
(12.7 MB, 167 members vs 123, nothing removed => each patch pack is cumulative over the bridge) written,
`state.json` rewritten, and the unknown directory `patches2/` — where we kept a pristine backup —
**wiped**. Lesson recorded in `play.sh`: pristine packs now live only outside `user://`, in `orig/`.

Migration commands (all of them ran clean; keep this as the runbook):

```sh
cp "$P/patches/patch_0.2.4.pck" orig/                        # pristine copy BEFORE anything else
gdre_tools --extract=orig/patch_0.2.4.pck --include='*.gdc' --output=raw_0.2.4          # 87 scripts
for g in $(find raw_0.2.4 -name '*.gdc'); do                # per-file decompile, no remap grafting
  gdre_tools --decompile="$PWD/$g" --bytecode=4.5.0-stable \
             --output="$PWD/scripts_full_0.2.4/$(dirname ${g#raw_0.2.4/})"; done        # 87/87 ok
rm -rf effective_0.2.4 && mkdir -p effective_0.2.4
cp effective_0.2.3/project.godot effective_0.2.4/
for L in ../25_scripts scripts_full_0.2.0 scripts_full_0.2.4; do
  for sub in scripts addons; do [ -d "$L/$sub" ] && cp -r "$L/$sub/." effective_0.2.4/"$sub"/; done
done                                                        # 171 .gd (4 new) => tag v0.2.4-decompiled
patch -p4 -d effective_0.2.4 --merge --dry-run < mod-latest.patch   # 0 conflicts, then for real
MOD_VER=0.2.4 ./build.sh --deep --install                   # MOD_VER only needed if state.json lags
```

Dev changes vs our tree: 104 of 167 scripts byte-identical, **63 changed, 4 new**
(`core/perf_watch`, `core/souls`, `core/soul_icon`, `ui/bestiary` + `pact_*` skill icons). Of *our* five
patched files: `enemy.gd` and `tower_traps.gd` untouched by the dev, `tower_events.gd` 4 lines,
`tower_run.gd` 51, `player.gd` 291 — and `mod-latest.patch` still applied with **zero conflicts**, which
is the payoff of keeping every mod as a pure insertion at a named choke point.

New 0.2.4 systems worth knowing before we mod further (from `game_data.gd` const diff, 667 changed lines):
souls as a 12th equip slot (`EQUIP_SLOTS` + `"soul"`, `SOUL_POT_REFUND`, `LEGEND_SOUL_PRICE`), hit-steady
`MOB_HIT_*`/`HIT_RESIST_VIT` with `MOB_HIT_TOWER_FLOOR`/`MOB_HIT_ENDLESS_STEP`, `FOCUS_*`, `HARMONY_*`
set bonus, `GRADE_PITY`/`GRADE_CHANCE_MAX`, gacha `epic_pity: 5`, and **`OATH_CURSE_MAX [0.3,0.45] ->
[0.4,0.6]`** (`oaths.gd:209` caps `oath_curse`, which is a max-HP multiplier: `max_hp *= 1 - oath_curse`,
`player.gd:1638`) — i.e. the hell-15-with-oath punishment they mention is *more* HP loss, and our
`MOD_MECH_PCT_CAP` is expressed as a fraction of that reduced pool, so it still means the same thing.
Also new: `CROWD_FUSE_MAX = 30`, which caps the fused-monster XP packing discussed in §14.1.

### 14.1 Mod v6 = v5 + `MOD_XP_MULT = 1.5` (installed, pack sha `bfc81d3a3dcaf9d0…`)

XP analysis (why the other player's 401 @ 28:45 looked "faster" than 443 @ 40:00 — it was not): the curve
`game_data.gd:11431` is `need(L) = int((4+5(L-1)+1.2(L-1)^1.6)(1+(L-1)/40))`, so cumulative XP ~ L^3.5 and
`Class EXP` on the summary is literally `roundi(player.xp_gained)` (`main.gd:16032`). Both runs measured
14.6k-14.7k XP/s; feeding our rate for his 1725 s lands on level 402. Details in §14.1 of the chat record /
`AGENTS.md`. Insertion is one line in the single writer of run XP (`player.gd:5216 add_xp`), before both
`xp_gained` and `xp` are written, so it lifts Base Lv *and* Class Lv:

| `MOD_XP_MULT` | 40-minute total XP | ≈ Base Lv | vs today |
| --- | --- | --- | --- |
| 1.25 | 44.2M | ~472 | +29 |
| **1.50** | 53.0M | **~499** | **+56** |
| 2.00 | 70.7M | ~545 | +102 |

## 15. Mod v8 — Star Potential (installed, pack sha see `./play.sh --status`)

Two independent systems. **(a) Star Crumb drops** — one roll site, `core/main.gd:11685`
`randf() < star_crumb_chance(e) * drop`, fed by `star_crumb_chance()` (`main.gd:265`): MVPs
`STAR_CRUMB_MVP 0.035`, Hel tower its own curve, otherwise `STAR_CRUMB_HELL 7.5e-5 +
STAR_CRUMB_HELL_STEP 4e-5·(hell−10) + STAR_CRUMB_OATH_STEP 1.5e-5·oath points`, and **0 below Hell 10**
(also 0 in festival mode). `MOD_CRUMB_MULT = 2.5` inserted at that single site, so MVP / Hel / hell ladder
scale together (Hell 15 without oaths 0.0275 % → 0.069 % per kill, MVP 3.5 % → 8.75 %) and the Hell-10
gate, which is the developers' farm control, is untouched.

**(b) The tier roll** — `Potential.roll()` (`core/potential.gd:124`), the only roller. Shipped:
`POTENTIAL_UP = [0.10, 0.04]` (a reroll climbs one tier with that probability, so Raro → Legendario needs
*two* successes ⇒ ~36 rolls), `POTENTIAL_SAME = 0.2` (each of lines 2 and 3 keeps the item tier with that
probability, else it drops one — a Legendario item therefore averages 1.4 legendary lines of 3, which is
the "always semi" complaint), `POTENTIAL_PERFECT = 0.2`. Replaced by `MOD_POT_UP [0.30, 0.18]`,
`MOD_POT_SAME 0.7`, `MOD_POT_PERFECT 0.3`.

**Price per reroll is deliberately NOT touched** (`potential.gd:128` still reads
`POTENTIAL_LOCK_COST = 3`, i.e. 1 / 4 / 7 / 10 crumbs per roll for 0 / 1 / 2 / 3 locks). Rationale: the
cost is the one knob that would need a rewritten shipped line *and* a re-think of every downstream price,
so keeping it shipped is the cheaper maintenance choice — the grind gets cheaper anyway because it is shorter.

Measured by executing the **real `roll()`** under Godot 4.7.2 with vanilla vs mod parameters (3 000 items
for the climb, 20 000 rolls at top tier):

| | vanilla | mod v8 |
| --- | --- | --- |
| rerolls Raro → Legendario (fresh item) | 35.7 | **10.1** |
| crumbs per item to reach Legendario — 0 / 1 / 2 / 3 locks (shipped prices) | 36 / 143 / 250 / **357** | 10 / 40 / 70 / **101** |
| legendary lines per roll at Legendario — 1/3 · 2/3 · **3/3** | 64.0 % · 31.8 % · **4.2 %** | 9.2 % · 43.0 % · **47.9 %** |
| mean legendary lines of 3 | 1.40 | **2.40** |
| perfect share of legendary lines | 20.1 % | 29.8 % |

Probe: `user://mod_probe_potential.txt` (every 8th roll) → `rolls=… tier=… legendary_lines=n/3 perfect=…
(up=[30, 18] same=0.70 perfect_p=0.30)`. Revision history: v7 additionally rewrote the lock-cost line;
reverted 2026-11-20 to keep the mod insert-only where it can be.

## 16. Mod v9 — Nakurusa refining and grading (installed, pack sha `d5979566200f1321…`)

Two mechanics, two shared choke points — both are the *displayed* number too, so no UI label can drift.

**Refining.** The chance table is `GameData.REFINE_RATES` (`game_data.gd:8051`), indexed by the item's
**current** `+N`, one row per weapon tier (`_rate_key` = `w1..w4`) plus `armor`; `MAX_REFINE 10`; failure
in the in-run path is `-1` (`equipment.gd:1613`), and `SMITH_REFINE_LUCK = 0.15` (`game_data.gd:2076`) is
*not* a rate — it is the Blacksmith/Whitesmith per-failure pity added on top (`equipment.gd:1604`, cleared
on success). Everything reads one function, `Equipment.refine_chance()` (`equipment.gd:518`): the in-run
smith roll, the Nakurusa roll (through `_ore_chance`, which then adds `ENRICHED_BONUS`/`HD_BONUS`), the
equipment-panel gauge, the refiner's `% de éxito`, and the Automatic material picker. Boosted there:
`MOD_REFINE_MULT 2.0`, `MOD_REFINE_CAP 0.85`, floored with `maxf()` so it can never be worse than shipped.
`REFINE_RATES` itself is untouched on purpose — `Equipment.refine_safe()` derives the "seguro hasta +N"
text, the ×5 protect fee trigger and the break warnings from that table.

**Grading.** One source: `GameData.grade_chance(tier, pity)` (`game_data.gd:5872`) — used by the roll
(`menus.gd:24663`), the `% de éxito` label, the post-failure hint and the hover-card pity delta. Base
`WEAPON_GRADES[].chance` = D .90 C .70 B .50 A .35 S .25 with a soft pity `GRADE_PITY 0.025`/failure,
clamped by `GRADE_CHANCE_MAX 0.75` and `GRADE_PITY_MAX 40` — no hard guarantee anywhere. **Pure insertion**
(one line before the shipped `return`) with `MOD_GRADE_MULT [1.0, 1.15, 1.5, 2.0, 2.6]` (per target tier)
and `MOD_GRADE_CAP 0.85`; the outer `maxf()` re-uses the boosted base as its floor, which is what lets the
boost pass the 0.75 cap. Prices (ore/HD/zeny) and the `GRADE_MIN_REFINE 10` gate are untouched.

Measured in real Godot 4.7.2 with the shipped tables and the patched expressions, vanilla parameters vs
mod parameters through the same code (30 000 grade rolls per tier, 3 000 random walks per refine cell):

| grade | vanilla | mod v9 |
| --- | --- | --- |
| chances D / C / B / A / S | 90 / 70 / 50 / 35 / 25 % | 90 / 80.5 / 75 / 70 / **65 %** |
| rolls per success (pity included) | 1.11 / 1.41 / 1.92 / 2.58 / **3.31** | 1.11 / 1.24 / 1.33 / 1.41 / **1.51** |
| expected cost of an S weapon | 1 324 ori + 6.6 HD + 19.9 M z | **604 ori + 3.0 HD + 9.1 M z** |

| refine, attempts `+0 → +10` (failure −1) | vanilla | mod v9 |
| --- | --- | --- |
| `w1` weapon, no smith pity / with `SMITH_REFINE_LUCK` | 46.0 / 36.3 | **15.1 / 14.3** |
| `w4` weapon or `armor`, no pity / with pity | 2 385.8 / 916.2 | **74.4 / 50.8** |
| key steps w1 +7 +8 +9 +10 | 100 / 60 / 40 / 19 % | 100 / 85 / 80 / **38 %** |
| key steps w4 +5 … +10 | 60 / 40 / 40 / 20 / 9 % | 85 / 80 / 80 / 40 / **18 %** |

The `w4`/`armor` gain is deliberately large: the walk-with-`-1` cost is exponentially sensitive to the last
steps, and 9 % was where the mechanic stopped being fun.

## 17. Mod v10 — the +7 % all-stats line (installed, pack sha `24b725993bc28142…`)

What "a perfect roll" actually is: each of the 3 lines is `{key, tier, perfect}`. `POTENTIAL_LINES`
(`game_data.gd:5755`) holds **18 kinds**, picked by `keys.pick_random()` — and only one of them, `stats`,
is "+N% a todos los atributos", with `vals: [0.02, 0.04, 0.05, 0.07]`. `Potential.value()` (`potential.gd:75`)
takes `vals[tier-1]` and steps one further **only when the line is top tier AND `p` is set**, so +5 % =
legendary-semi and **+7 % = legendary-perfect**, which is also the only difference between the two. So the
"perfect +7 all stats" outcome is three independent gates: item tier 3, the *kind* being `stats` (1/18),
and `POTENTIAL_PERFECT` (0.2). Combined at top tier: 0.53 % per line, and (1/18)³ ≈ 1/5832 for one roll with
all three — a full set is effectively unreachable, exactly the complaint.

Changes in `core/potential.gd`: `MOD_POT_PERFECT 0.8` (was 0.2; still only rolled on a top-tier line, and
Hel Tears keep converting the remaining semi ones), `MOD_POT_SAME 0.85` (was 0.2 → v7 0.7), and
`MOD_POT_KEY_W = {"stats": 12.0}` consumed by the inserted weighted picker `_pot_key()` (1 rewritten line:
`keys.pick_random()` → `_pot_key(keys)`). Every other kind keeps weight 1.0, so damage/proc/boss hunting is
untouched. The +7 value itself is the shipped `vals[3]` — no new numbers, only the gates are widened.

Measured running the real `roll()` under Godot 4.7.2 at Legendario tier (60 000 rolls; 1 500 sessions of the
way it is actually played, i.e. lock a line the moment it comes out +7 %):

| | vanilla | mod v10 |
| --- | --- | --- |
| P(one line = perfect +7 % all stats) | 0.53 % | **29.7 %** |
| P(all 3 lines of a single roll) | never in 60 000 (≤0.002 %) | 2.68 % (≈1 in 37) |
| rolls for a 3-line +7 % set, locking each hit | mean **677** (median 552, p90 1351) | mean **5.8** (median 5, p90 10) |

Add the ~10 rolls it now takes to reach Legendario tier (§15) and a full set costs a few dozen crumbs
instead of several thousand — with `MOD_CRUMB_MULT 2.5` on drops, roughly one Hell-15 run of farming.
Probe extended: `user://mod_probe_potential.txt` now prints `stats_lines=n/3  perfect_stats=n  (… stats_w=12)`.

## 18. Mod v11 — altar odds (built, pack sha `f1fc44fa1aedba9b…`)

One roll site only: `core/altars.gd spawn()` (0.2.4 lines 240-252) draws every *random* altar from
`GameData.ALTARS.keys()` **filtered to the ids that have neither `npc` nor `karma`**, weighted by
`ALTARS[id].get("w", 1.0)`. Shipped: 7 ids at `w` absent→1.0 and `yggdrasil` at 0.3 (total 7.3), and
`hypnotist` carries `w: 0.0` which is dead code because the `npc` filter already drops it.
Consequence worth knowing: **`baldur` and `hel` are not in that pool at all** — they come from the karma
timer (`core/karma.gd:167`, one altar every `KARMA_ALTAR_EVERY = [150, 210]` s from `t = 90`), as a
50/50 `pick_random()`. So "make Baldur more likely" cannot be done in the table; it is its own knob.

Changes: `MOD_ALTAR_W` (new const, `game_data.gd`, before `HYPNO_AT`) is consulted as an override at the
two `get("w", 1.0)` lines, and `MOD_KARMA_BALDUR` replaces the 50/50 pick. 2 rewritten lines in
`altars.gd`, 1 in `karma.gd`, all listed in `lint-allow.txt`; `game_data.gd` stays pure insertion.
`force`-spawned altars (net sync, debug menu) are unaffected — as intended.

Measured by replaying that exact loop with the real consts, 200 k picks each
(`work/logs/altar_odds/`, `python3 mk_probe.py && godot --headless --path . -s res://sim.gd`):

| altar | stock | mod v11 | weight | bad side (shipped) |
| --- | --- | --- | --- | --- |
| odin | 13.7 % | **24.3 %** | 1.0 → 6.0 | Más monstruos feroces (+elite) |
| thor | 13.7 % | **24.1 %** | 1.0 → 6.0 | +40 % de monstruos |
| loki | 13.7 % | **24.4 %** | 1.0 → 6.0 | monstruos +25 % velocidad |
| yggdrasil | 4.1 % | **24.2 %** | 0.3 → 6.0 | — (no downside) |
| freyja | 13.8 % | 0.8 % | 1.0 → 0.2 | monstruos +20 % daño |
| niflheim | 13.8 % | 0.8 % | 1.0 → 0.2 | monstruos +25 % vida |
| valkyrie | 13.5 % | 0.8 % | 1.0 → 0.2 | MVP 60 s antes, +25 % vida |
| emperium | 13.7 % | 0.8 % | 1.0 → 0.2 | guardia de élites |

Useful-pool share 45.2 % → **96.8 %**; karma altars Baldur/Hel 50/50 → **75/25**
(`MOD_KARMA_BALDUR 0.75`; Baldur = +10 % max HP, +5 % dmg, full heal, Valhalla route; Hel = −15 % max HP,
Niflheim route). The nerfed four are the ones whose penalty multiplies with the monster curve instead of
staying flat — and note the *good* side of niflheim/thor is what `MOD_XP_MULT` (§14.1) already covers.
Tuning: the four good weights only need to stay ≫ the four bad ones; at 6.0/0.2 a run with
`ALTAR_MAX = 5` concurrent altars effectively never sees a nerf altar.

## 19. Update 0.2.4 -> 0.2.7, as executed (2026-11-21) — second live run of the §10/§14 recipe

The updater took 0.2.5 → 0.2.6 → 0.2.7 in between, deleting every pack it replaced: `patches/` now holds
only `bridge_0.1.273_to_0.2.0.pck` (unchanged), `patch_0.2.7.pck` and `state.json`. **Our modded
`patch_0.2.4.pck` is gone**, exactly as §10 predicted; `orig/` was the only pristine copy and it was there.

```sh
cp "$P/patches/patch_0.2.7.pck" orig/                        # sha 0810d151e9c46b52…, 23 MB, 271 members
gdre_tools --extract=orig/patch_0.2.7.pck --include='*.gdc' --output=raw_0.2.7          # 101 scripts
# per-file decompile, bytecode rev read off the header first: 47 44 53 43 65 -> rev 101 -> 4.5.0-stable
for g in $(find raw_0.2.7 -name '*.gdc'); do
  gdre_tools --decompile="$PWD/$g" --bytecode=4.5.0-stable \
             --output="$PWD/scripts_full_0.2.7/$(dirname ${g#raw_0.2.7/})"; done       # 101/101, 0 fail
rm -rf effective_0.2.7 && mkdir -p effective_0.2.7 && cp effective_0.2.4/project.godot effective_0.2.7/
for L in ../25_scripts scripts_full_0.2.0 scripts_full_0.2.4 scripts_full_0.2.7; do     # base<-bridge<-patch
  for sub in scripts addons; do [ -d "$L/$sub" ] && cp -r "$L/$sub/." effective_0.2.7/"$sub"/; done
done                                                                                   # 175 .gd, tag v0.2.7-decompiled
cd effective_0.2.7 && patch -p4 --merge < ../mod-latest.patch   # 10 of 11 files clean, 1 conflict
./build.sh --deep && ./build.sh --install
```

`patch_0.2.7.pck` is a superset of `patch_0.2.4.pck` (0 members dropped, 104 added) → the layer really is
cumulative, so the tree is base ← bridge ← newest patch; the 0.2.4 decompile is only a floor.
Survey, pristine 0.2.4 tree vs pristine 0.2.7 tree: **110 of 175 scripts byte-identical, 61 changed, 4 new**
(`core/wb_portal`, `core/world_boss`, `net/world_chat`, `ui/harmony_view`).

### 19.1 The one conflict, and what it says about the mod

`main.gd` hunk #2 — the Star Crumb roll. The dev rewrote it from a single `randf()` into the fused-crowd
form, so the knob had to move onto the new expression:

```gdscript
var crumbs: = 0 if e.summoned or training else _hits(star_crumb_chance(e) * drop * MOD_CRUMB_MULT, fused)
```
`_hits(p, n)` (`main.gd:13754`) is *n* independent rolls of *p*, one per packed monster under
`CROWD_FUSE_MAX`, so multiplying the probability is the same knob as before and the Hell-10 gate is intact
(`star_crumb_chance()` returns 0 → 0 hits). Same build also added a **fourth crumb source**, `GOLD_PORING_CRUMB
= 0.05` (`main.gd:11995`, new in 0.2.7), which the old comment claimed to already cover — so `MOD_CRUMB_MULT`
is now applied at both roll sites, and the comment says so. World-boss chests hand out crumbs as a fixed
table amount (`GameData.wb_chest_items()`, `game_data.gd:378-386`, `WB_CHESTS`/`chest_wb_*`), which is a
reward rather than a roll: left alone.
Two more lines in `lint-allow.txt`; everything else in the mod is still pure insertion, and `potential.gd`
was not touched by the dev at all (its `.gdc` sha is identical to the 0.2.4 build).

Verification: lint green; `members 271 -> 272` (our added `tower_traps.gdc`), all 11 member shas match the
compiled `.gdc`, no lost member; `--deep` round-trip now reports *every source line present in the bytecode*
for all 11 files; altar odds re-measured off the new tree (`work/logs/altar_odds/odds_0.2.7.txt`): useful
pool 45.2 % → 96.8 %, Baldur/Hel 75/25, unchanged by the update. Built pack **`c632e8c42475eca2…`**
= `MOD_TAG mod-v12 on 0.2.7`, installed, `play.sh --status` → `MODIFIED_our_edit`.

### 19.2 `orig/patch_0.2.5.pck` is not a pack — packs travel encrypted

The symptom that caught it: `./play.sh --layer <member>` printed nothing for `PATCH` on 0.2.5, because
`work/logs/patch-0.2.5-files.txt` is 0 bytes. Regenerate that listing per version with
`gdre_tools --list-files=orig/patch_$VER.pck > work/logs/patch-$VER-files.txt`.
`orig/patch_0.2.5.pck` (copied 2026-11-20 from the live dir) opens in nothing: magic `GDEC`, no `res://`
strings, GDRE reports `Pack version unsupported: 4246140305`. Cause found in this layer: the dev ships the
download **encrypted** and decrypts it on disk — `updater.gd:393` calls `_decrypt()` →
`FileAccess.open_encrypted_with_pass(from, READ, PATCH_KEY)` (key is a const in `updater.gd`), and
`save.gd:207` recognises the same `GDEC` tag for cloud saves. So the 0.2.5 copy was captured *before*
decryption (a downloaded-but-unmounted artifact), not a format change: 0.2.4 and 0.2.7 in `orig/` are plain
`GDPC` v4 and both mount. **Rule for the next update: copy the pack from `user://patches/` only after the
game has mounted it once** (decrypted), and if GDRE refuses to open it, look for a `GDEC` header before
suspecting anti-tamper — `updater.gd` is the authority and it has no hash check on on-disk packs (§3 stands).

### 19.3 New in 0.2.7 (for future balance work)

World bosses (`WB_*`: `WB_TIME 180`, `WB_EVERY 0.65`, `WB_GROWTH 1.5`, `WB_DMG_GROWTH 1.15`, 6 chest grades
`wood…valhalla` granting `star_crumb` 1/2/3/6/11/15 × `WB_CHEST_MULT`), new maps `juperos_02`/`moc_pryd03`/
`prt_are01`, a combo skill system (`COMBO_*`), `PRIDE_*`, `BURN_HEAT_*`, `RAGING_LINE_*`, `PLANT_CHAIN_*`,
`REFLECT_OVER_SOFT`, `STEEL_GUARD_MAX`, `SUMMON_BOSS_DMG`/`SUMMON_LEECH_PER_S`/`SUMMON_OVERFLOW_POW`,
`HELL_HIT_STEP`/`OATH_HIT_STEP` (more monster-side scaling), `ENDOW_*` (element endowment), world chat,
`CROWD_FUSE_LOOT`. Balance nerfs we did not ask for: `KARMA_UNIQUE_CHANCE 0.06 → 0.017` (3.5× rarer unique
on the karma route) plus the new `UNIQUE_OWNED_MULT` when every hero already owns it, and
`ALTAR_MAX` now counts only non-hypnotist waiting altars (`altars.gd:159`), which slightly raises real altar
density — our `MOD_ALTAR_W` makes that more valuable, not more dangerous.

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

## 21. Mod v13 — cosmetic gacha odds + softer yggdrasil (built, pack sha `66349701ea251c9e…`)

On top of v12 (the 0.2.7 port). Two tables, one file, no new knobs:

**Gacha** — `GameData.GACHA.odds` (`game_data.gd:1525`) is rewritten in place rather than overridden by a
`MOD_*` const, because `gacha_panel.gd` reads the *same* dict twice — `roll():468` and the "Probabilidades"
list `:386` — so a single edit keeps the advertised odds equal to the real ones. `roll()` walks
unique→common subtracting each weight from `randf()`, therefore **the five values must sum to 1.00**:
above 1 the lower tiers become unreachable, below 1 the remainder leaks into common.

| tier | shipped | mod v13 | 2 M-spin replay (shipped → mod) |
| --- | --- | --- | --- |
| common | 0.69 | **0.40** | 68.98 % → 40.01 % |
| rare | 0.22 | **0.30** | 22.02 % → 29.97 % |
| epic | 0.075 | **0.15** | 7.51 % → 14.99 % |
| legendary | 0.01 | **0.10** | 1.00 % → 10.02 % |
| unique | 0.005 | **0.05** | 0.50 % → 5.02 % |

The whole 29 % cut comes out of common. E[spins] to hit legendary-or-better 66.7 → 6.7, so `pity 12` /
`epic_pity 5` are now mostly vestigial (the hard pity is weaker than the natural rate) — left alone, they
still cover the unlucky tail. `unique` = 6 gacha-eligible outfits (`outfit_santa` is `gacha:false`), so each
individual outfit is ~0.83 %/spin. The shipped odds line is in `lint-allow.txt`; `--deep` flags one line
only because the decompiler prints `0.4` where the source says `0.40`.

**Altars** — `MOD_ALTAR_W`: yggdrasil 6.0 → **3.0** (half the other good altars: it is the only rollable
altar with an empty `"bad"`, so the devs' `w: 0.3` is a deliberate scarcity signal and 3.0 is still 10× it),
odin/thor/loki 6.0 → **7.0 → 6.0** while paying for the bad altars, and the nerfed four 0.2 → **0.8**.
Final table `{odin,thor,loki} 6.0, yggdrasil 3.0, {freyja,niflheim,valkyrie,emperium} 0.8`, total weight 24.2:
**24.8 % / 24.8 % / 24.8 % / 12.4 % / 3.3 % ×4** — bad altars 3.2 % → **13.2 %** of spawns, useful pool 96.8 % → 86.8 %
(stock 45.2 %). At `ALTAR_EVERY [60,90]` a 30-min run offers ~24 altars, so ~3 of them now carry a downside
(v11/v13a: ~1). Measured with the §18 harness, captures `work/logs/altar_odds/odds_0.2.7_v13.txt` (7.0/0.2 step)
and `odds_0.2.7_v13b.txt` (final). Built pack **`66349701ea251c9e…`**, not yet installed.

---

## 22. Update 0.2.7 -> 0.2.12: the layer model changed (2026-11-25) — pipeline rework + mod v16

The biggest official update since we started modding, and the first one that broke a tool assumption. Two
things changed at once: **where the scripts live**, and **what `state.json` says**.

### 22.1 What the update actually is

| Pack | Bytes | sha256 | Members | `.gdc` |
| --- | --- | --- | --- | --- |
| `bridge_0.1.273_to_0.2.11.pck` | 228 779 464 | `20821a7255f19078…` | 9 966 (6 359 assets, 3 407 `.godot`, 191 scripts+sidecars) | **142** |
| `patch_0.2.12.pck` | 174 100 | `4317ffe53015378b…` | **1** (`res://.godot/imported/npc_kafra_goth.png-78dc3c….ctex`) | **0** |

`state.json` gained a nested key:

```json
{ "base": "0.1.273", "bridge": { "file": "bridge_0.1.273_to_0.2.11.pck", "version": "0.2.11" },
  "file": "patch_0.2.12.pck", "version": "0.2.12" }
```

So the layer that used to be "bridge 0.2.0 (8 452 members) + cumulative patch 0.2.7 (271 members)" became
**"one fat bridge that carries the whole game (including every script) + a patch pack that is a
last-mile asset hotfix"**. The 0.2.0 bridge and the 0.2.3/0.2.4/0.2.7 patch packs are gone from disk: the
updater deleted what it replaced, and a *promoted* bridge (22.2) makes the old chain moot.

Consequence for the tooling, which is why this is a section and not a footnote: **"ingest the newest
patch pack" is no longer a definition of the current build**. `layer_sync.sh` could not ingest 0.2.12 at
all (0 `.gdc` -> the bytecode-rev check dies on a missing file) and, worse, its tree assembly globbed
`scripts_full_*`, which now mixes one bridge and three obsolete patch layers. Everything in 22.3 exists to
make the mount set a fact read from the game, not an inference from directory names.

### 22.2 `updater.gd` (0.2.12) — the parts that decide our mod's lifetime

* **Mount** (`_ready():111-136`): `state.base` must equal the installed build or `_clear_patches()` wipes
  the whole `patches/` dir (`_clear_patches:522` = `DirAccess.remove` over every file). Then the bridge is
  mounted; **if mounting the bridge fails, `_clear_patches()` again** — a corrupt bridge takes our pack with
  it. Then the patch pack; a failure there is only a `push_error`.
* **No local integrity check** (unchanged): the packs on disk are never hashed, so a modded pack mounts
  silently. Downloads are encrypted (`GDEC` + `PATCH_KEY`) and hash-checked (`:378`).
* **Deletion matrix** (`_download` finish, `:441-466`) — this is what kills our pack:
  | Update shape | state.json afterwards | files deleted |
  | --- | --- | --- |
  | new patch pack | `{base, bridge?, version, file}` | the old `file` (= our modded pack) |
  | new bridge (`as_bridge`) | `{base, bridge:{new}, version: new}` | the old `file` **and** the old `bridge` |
  | `base` mismatch / bridge mount failure | `{}` | **everything** in `patches/` |
  Either way: **every official update removes our pack**, so the mod has to be re-applied and re-installed
  every time (§20 + 22.5).
* **Bridge promotion** `_adopt_bridge():337` — if the client has a patch pack and *no* bridge, and the
  manifest's `base` catches up to the installed patch version, that patch file is rewritten in state as the
  *bridge*. Harmless for us while a bridge exists (0.2.11+ always leaves one), but a reason not to keep a
  modded pack around as the only artefact of a build.
* **`legacy` table** (`:312`) — a bridge download is only offered when `manifest.legacy[base].version ==
  manifest.base`; otherwise the game shows "new build required" (a reinstall, not a patch). If that ever
  happens, our `orig/` + tagged decompile are the only copy of the layer we modded.

### 22.3 The pipeline rework (commits `1bce631`, `82e1a02`, + the review fixes in this commit)

`layer_env.sh` is now the single authority on the layer model; every other tool asks it instead of guessing:

| Helper | Gives | Replaces |
| --- | --- | --- |
| `layer_state KEY` | jq, with an awk walker fallback (handles the nested `bridge` object and compact JSON) | `sed … \| tail -1` on `version`, which only *accidentally* picked the top-level key |
| `layer_manifest [VER]` | `kind⇥file⇥version` rows in **mount order**, from `state.json` for the live version and from the snapshot written at ingest for older ones | "the newest `patch_*.pck`", `scripts_full_*` globs, hardcoded bridge names |
| `layer_src_dir` / `layer_raw_dir` `KIND VER [PATCHVER]` | decompile dirs; a bridge gets `scripts_bridge_<ver>` unless it is the legacy 0.2.0 layer, and `PATCHVER` keeps a same-version bridge+patch pair from colliding on `scripts_full_<ver>` | one name for both kinds |
| `layer_listing` / `layer_listings` | `work/logs/<kind>-<ver>-files.txt` per pack | `patch-<ver>-files.txt` as "the" listing |
| `layer_ver` / `layer_prev` / `layer_base_ver` / `vcmp` | version arithmetic incl. `0.2.12 > 0.2.7` | lexicographic assumptions |

Behaviour changes that matter at the next update:

* `layer_sync.sh` ingests **every pack in the manifest**, in order, and dies if any of them is missing
  (a partial mount set can no longer be tagged as a pristine baseline — the tag and the tracked manifest
  snapshot would then permanently record a lie).
* `orig/` keeps the **patch pack always** (it is `build.sh`'s base) and anything ≤ `KEEP_MAX` (64 MB);
  the 228 MB bridge is recorded by sha256+size in `work/logs/layer-hashes-<ver>.txt` instead of by copy —
  its durable artefact is the tagged decompile, and the volume has 6 GB free. The recorded hash always comes
  from `orig/` when we have it: after `--install` the *live* pack is our build, and hashing that would make
  `play.sh --status` certify a modded pack as official.
* `work/logs/layer-manifest-<ver>.tsv` + `layer-hashes-<ver>.txt` are **tracked in git**: the updater deletes
  the packs they describe, and the bridge is too big to keep.
* `build.sh` adds a **shadow audit**: every `.gdc` we ship must exist in a mounted lower layer, or it is a
  DEAD override the game will never load. It fails closed (no listings -> no build) and rebuilds a missing
  listing from the pack on disk.
* `play.sh` sources `layer_env.sh` (`LAYER_W` override) — `--status` prints the real mount order and a
  per-pack official/MODIFIED verdict; `--layer` walks every mounted listing; `--isolate` rebuilds its
  sandbox mount set so a deleted pack cannot leave a dangling link. `--help` is now the header block
  (`layer_usage`), because the old `sed -n '2,Np'` ranges were off by one in four of five tools.

### 22.4 The 0.2.12 migration as executed (mod **v16**, pack `55ab9e01a28f29c0…`, not installed)

```sh
. /media/jang/home/PortableApp/re/activate.sh
cd work/60_patches
./layer_sync.sh --jobs 4            # bridge 142/142 decompiled, 0 failures; patch pack: 0 scripts, skipped
./layer_diff.sh --from 0.2.7 --to 0.2.12
./mod_apply.sh --ver 0.2.12         # patch -p4 --merge -> 1 conflict
#   resolve game_data.gd by hand, delete the .gd.orig files
./mod_apply.sh --ver 0.2.12 --check && ./build.sh --deep
```

* `effective_0.2.12` = `25_scripts` (131) ← `scripts_full_0.2.11` (142) = **180 `.gd`**, tag
  `v0.2.12-decompiled`. 5 scripts new since 0.2.7 (`build_card`, `kafra_walk`, `rebel`, `thief_arts`,
  `job_board`), 0 gone; 65 scripts changed (`game_data` 1 381, `main` 1 564, `player` 681 diff lines).
  Members visible to the game: 8 630 -> 9 965.
* **One conflict**: `game_data.gd` hunk 1 (the gacha odds). 0.2.11 turned `"dupe_coins": 1` into a
  per-rarity refund dict `{"common":1,"rare":2,"epic":3,"legendary":5,"unique":5}` + `gacha_refund()`, so the
  hunk's context line no longer exists. Resolution kept **the developer's dict and `gacha_refund()`** and
  moved only the `odds` line — our odds are still the single source both `roll()` and the "Probabilidades"
  list read.
* `player.gd` hunk 2 reported *merged* (overlapping context inside `take_damage`): the mechanics cap and its
  probe are intact; reviewed line by line.
* Proof the port is a port: **all 51 knob sites** are in the same function as in the modded 0.2.7 tree
  (`mod_apply` audit 2), and the multiset of code lines the mod **adds** is identical (276 lines, 0 dropped,
  0 extra). `MOD_TAG` v15 -> `mod-v16 on 0.2.12` (both copies, `player.gd:29`, `enemy.gd:252`).
* Verification: `--deep` round-trip clean (the two flagged lines are the `0.40`/`0.4` float print and a
  trailing comment — known decompiler re-flow), shadow audit clean, 12 members, 11 `.gdc` hashes match.
* Side finding from the v15 play-test that happened just before the update (`user://mod_probe_events.txt`):
  **`gap=8.9 floors`, emperium 39/69 events (56.5 %)** — the `tower_run.gd:579` `emp_due()` hook does land and
  the §19/§21 target of ~9 floors is what the game really produced. The v15 mechanics probe on 0.2.7 logged
  688 hits / 102 capped / worst 0.50 × max_hp, so the cap engages and normal hits stay untouched.

### 22.5 Playbook for the next update (replaces the §10/§14/§19 prose where they differ)

```sh
cd work/60_patches && ./update.sh --deep        # ingest -> report -> re-apply -> build; never installs
```

Then read the report. The shape of the update decides what to expect:

| Update shape (state.json) | What `update.sh` does | What you must check |
| --- | --- | --- |
| new patch pack, same bridge | ingests bridge (already decompiled, reused) + new patch | if the new patch pack ships 0 scripts, the mod is unchanged in content — the knobs still sit in bridge scripts, so the merge is against the *bridge* layer |
| new bridge (+ patch) | ingests both; the old bridge/patch are deleted by the updater and are **not** in the tree | the 38 scripts only the base ships (addons, `flow_field`, `hero_input`, `skins`, `weather`, …) come back from `25_scripts`; `layer_diff` 2/5 "gone" must stay 0 |
| bridge newer than the top-level `version` | prints a NOTE and names the tree after `version` | that is fine: the tree content is the bridge, the tag follows what the game presents |
| `state.json` without a `bridge` key | `layer_bridge_le` reconstructs it from disk/listings | a wrong bridge name means the ingest dies, not silently mis-assembles |

Whatever the shape: `orig/` must end up holding the pristine **patch** pack (the build base) and
`work/logs/layer-manifest-<ver>.tsv` + `layer-hashes-<ver>.txt` must be committed — those two files plus the
tag are all that survives of a build once the updater has deleted the packs.

---

## 23. Mod v17 — MVP cards only (installed, pack sha `77100149e20fbc9f…`)

Player observation: **~7 MVP cards per run** at Hell 15 / Oath 40, wanted ≥ 2× (16–17) *without* touching
any other card ("they are already dropping a lot"). One knob, `GameData.MOD_MVP_CARD_MULT` = 2.4
(`game_data.gd:10553`, right under the const it scales). Line numbers below are the **shipped** ones; our
blocks sit at `main.gd:12890-12894` (kill roll), `hell_late.gd:339-342` (shadow) and `main.gd:4269-4282` (probe).

**The card economy of 0.2.12 in one table.** Four chances, three roll sites, and they are independent:

| site | chance used | what it can produce | v17 |
| --- | --- | --- | --- |
| `main.gd:12843` mob / elite / feroz kill | `CARD_DROP_CHANCE 0.00038` / `ELITE_CARD_CHANCE 0.076` / `FEROCIOUS.card`, × `danger_cards()` | the stage card pool (`_stage_cards`, which skips MVP mobs at `:5663`) | unchanged |
| `main.gd:12852` boss kill | **`MVP_CARD_CHANCE 0.285`** if the def has `mvp: true`, else `BOSS_CARD_CHANCE 0.1425` | the boss's own card, or a stage card after the hell swap | **× mult** |
| `hell_late.gd:339` hell shadow of the stage MVP | **`MVP_CARD_CHANCE 0.285`** × `HELL_SHADOW_CARD 0.25` | the shadow's own card = an MVP card | **× mult** |
| `main.gd:17236` `_fight_card` (raid cleared) | `MVP_FIGHT_CARD_CHANCE 0.3` | a card of the MVP's *add* mobs | unchanged |

Three findings that shaped the patch:

1. **A boss MVP card is not difficulty-scaled.** `:12843` multiplies by `danger_cards(danger)` and `:12852`
   then *replaces* the whole value, so it is 28.5 % at Hell 1 and at Hell 15 alike. The only movers are
   `drop` (`drop_find`: Bubble Gum 2.0) and `PRIDE_CARD` (×2 while the MVP pride is up).
2. **Gate on the card id, not on the monster.** In hell/endless `:12869` re-rolls the card of almost every
   kill out of the stage pool — including an MVP's, unless it is the stage's own MVP, a route/karma MVP
   (`_is_route_mvp`) or a raid boss (`fight_own`). So both new blocks test `GameData.is_mvp_card(card)`
   *after* the swap: 26 ids (30 MVP mobs, `naght_sieger`/`morroc_kid`/`morroc_adult`/`training_dummy_mvp`
   ship no card). Boosting on the mob kind would have quietly doubled a stream of stage cards instead.
3. **The pity paths are not MVP-card sources.** `BOSS_CARD_PITY 5` is explicitly skipped for MVPs
   (`:12878 not e.def.get("mvp")`) and `MVP_SUMMON_CARD_PITY 25` only arms for *summoned non-boss* mobs, i.e.
   the raid adds; `work/logs/mvp_cards/mk.py` walks every `RAIDS[*].abilities[*]` mob list and finds **0**
   MVP cards in those pools, so nothing there needed a knob.

**Effect.** Per MVP kill 0.285 → **0.684**, per shadow 0.0712 → **0.171**; expectation is linear in the
multiplier, so 7 → **16.8** MVP cards per run. Where it saturates: with the MVP pride up the chance is
0.684 × 2 = 1.368 and Bubble Gum gives another ×2, so during those windows an MVP kill is a *guaranteed*
card and the realised gain is a little under 2.4×. Retune by editing the one const
(`game_data.gd:10553`): 2.0 → 14/run, 2.4 → 16.8, 3.0 → 21.

**Probe** — `user://mod_probe_cards.txt`, rewritten on every card pickup by `World._take_card` off
`run_cards` (the per-run pickup list, i.e. exactly what the player counts and what the summary reports):

```
mod-v17 mvp_card_mult=2.40  chance per MVP kill=0.684 (shipped 0.285)
run: hell=15  danger=30  time=2400 s  mvps_killed=26  level=400
cards this run: mvp=1  other=2  total=3
last: baphomet_card  mvp=true  new=true
```

**Checks** — `work/logs/mvp_cards/mk.py` (which ids the gate catches, no raid-pool leak, the four untouched
chances) and `work/logs/mvp_cards/sim.gd` (the four `store_line` format strings executed under headless
Godot 4.7.2 → `probe_format.txt`; the mod-v2 lesson). All three code sites are pure insertion, so
`lint-allow.txt` gained nothing. `mod_apply.sh --check`: 0 conflicts / 0 moved sites / 0 lint gaps, 51 old
knob sites still in their functions; `build.sh --deep`: every new source line found in the bytecode, the two
"inspect" flags are the known re-wrapped ones from §21/§22.

v17 also carries everything from v16 (the untested 0.2.12 port of v15) — the two are not separable at
runtime, so a play-test of v17 is a play-test of v16 as well.

---

## 24. Mod v18 — Satan Morroc spawn chance (built, pack sha `e76c6c75432c6870…`, not installed)

Player observation: Satan Morroc (the MVP that hands **+5 levels to every hero**) shows up "sometimes", and
one appearance decides a run. Question: is the default rate low, and where is the knob? Answer: **35 % per
eligible run, and the 35 % is not the main leak.**

**The whole spawn path** (`MorrocEvent`, `scripts/core/morroc_event.gd`; the config is
`GameData.MORROC` at `game_data.gd:10492`, the reward const is `MORROC_LEVELS = 5` at `:10362`):

```
World.start_run (main.gd:1560) -> MorrocEvent.plan() (morroc_event.gd:217)
  :233  if autopilot or showcase or world.danger < MORROC.min_danger (5) -> return     # GATE
  :235  elif randf() < MORROC.chance (0.35)                                             # THE ONLY ROLL
  :236    latest = world.mvp_at() - mvp_gap(100) - omen(20)                             # hard deadline
  :239    if latest > MORROC.from (300): _planned_at = randf_range(300, min(latest, 360))
World._process (main.gd:4901) -> tick -> _schedule() (:272)
  :285  world.time > deadline            -> _planned_at = INF      # cancelled for the rest of the run
  :290  _can_start() false               -> retry in 5 s          # raid/boss/elite/runner/quest/downed/tower
  :293  _find_arena() empty              -> retry in 5 s          # open disc r>=15, fallback r>=10
  :297  _planned_at = INF                                         # exactly ONE per normal run
  :308  _begin_omen() 20 s -> _spawn_boss() (:641)
```
Fixed probability, not a weighted pool: **no pity, no hell scaling** (`hell_level()` never enters
`chance`; hell/danger only scale its HP/damage at `:660`). `danger >= 5` is satisfied automatically from
the **Geffen region up**, and unreachable at default difficulty in Prontera/Payon/Alberta/**Morroc**
(`REGIONS[*].min_danger`, `game_data.gd:11461`) — the Morroc-region maps Pyramid and Ant Hell are the
ironic exclusions. The outcome is sticky across save/resume (`RunSave` stores it, `run_save.gd:97`, and
refuses to save while the fight is live), so "Continue" does not re-roll.

**Realised probability per run** — `chance × P(arena found before the deadline)`. The arena term was
measured by replaying `_open_radius`/`_find_arena` (`:405`, `:430`: 24 rays, ring fails at >6 blocked,
2 m steps) in Python over the shipped `.gat` grids (`work/30_recovered/assets/ro/maps/*.gat`, GZIP, walk
byte `'1'`, 1 tile = 1 unit), 5 s retries, player drifting 10 u/5 s:

| map | `mvp_at` | slack | 1-shot | with retries | × 0.35 |
| --- | --- | --- | --- | --- | --- |
| prt_fild08 (Prontera Field) | 480 | 30 s | 95 % | 98 % | 34.3 % |
| orcsdun01 (Orc Dungeon) | 580 | 130 | 58 % | 87 % | 30.4 % |
| nameless_n | 620 | 170 | 44 % | 85 % | 29.8 % |
| abbey02 (Cursed Abbey) | 640 | 190 | 26 % | 61 % | 21.4 % |
| mjo_dun01 (Mjolnir Dead Pit) | 575 | 125 | 13 % | 46 % | **16.1 %** |
| jupe_core | 630 | 180 | 38 % | 70 % | 24.4 % |

Two further silent losers: any **elite** event sets `world.boss` too (`main.gd:5759`) and stage elites sit at
290/320/360 s, right inside the window; and an untouched quest NPC blocks `_can_start()` from 60 s onward
(`QUEST_AT`, `game_data.gd:9681`). With the `mvp_early` altar (`-60 s`) on a 480 s stage the deadline lands
*at* 300 s, so `latest > from` is false and the event cannot happen that run at all.

**Endless mode** is a separate roll in `_schedule():281`: `endless_chance 0.3` every `endless_every 150 s`,
spaced by `endless_gap 300 s`, off after `finale_at() - 150` ⇒ ≈ 1 spawn per 500 s. **Endless Tower never
gets it** (`_can_start` returns false when `world.tower != null`). Do not confuse the random spawn with the
Infinite finale boss `morroc_kid`/`morroc_adult` (`MORROC_FINALE`, `game_data.gd:10375`, 2400 s) — the
finale pays chest/zeny/coins but **no levels** (`_finale_won :2077`).

**The knob** — `GameData.MOD_MORROC_SPAWN: = 2.0` (`game_data.gd:10563`), multiplied into the only two
read sites of `chance` / `endless_chance` (`morroc_event.gd:235`, `:281`; verified as the only two). Both
are line rewrites ⇒ 2 new `lint-allow.txt` rows. Everything else stays shipped: gate, window, deadline,
retry, arena, one-per-run. **Effect: 35 % → 70 % of eligible runs** (16–35 % → 32–70 % per map), endless
0.3 → 0.6 per roll ≈ 1 / 410 s. Retune at the const: 1.43 → 50 %, 2.86 → the roll always passes, and above
that only the arena/deadline can still lose the run. Known untouched by design: `MORROC.gems: 14` is
**dead code** (never read anywhere) and the bestiary text (`bestiary.gd:315`) describes only the danger
gate and the 5:00 start, so it still reads correctly.

**Checks** — `mod_apply.sh --check`: 0 conflicts / 0 moved sites / 0 lint gaps, 51 old knob sites still in
their functions + 2 `new?` sites correctly placed in `plan()` / `_schedule()`; `build.sh --deep` clean
(13 files, `morroc_event: every source line present in the bytecode`); no new format strings, the only
textual change outside the knob is the `mod-v17` → `mod-v18` prefix in the cards-probe header
(`main.gd:4278`). v18 = v17 + this knob, so the pending v17 play-test covers both.

## 25. Mod v19 — level-up rarity: the luck ramp replaces the luck shift (built, pack sha `f3968144486ad448…`, not installed)

**Ask.** v4's `[52, 27, 15, 6]` (§12) is still too mild. Push it so that while luck climbs to **42** — the
point where the *shipped* luck term saturates — an offer is **Común 0.01 %**, **Rara 5 %**, and the rest is
split between **Épica** and **Legendaria**.

**Why the shipped mechanism could not express that.** §12 kept the dev's luck term on top of our weights:

```gd
	var shift: = minf(w[0] - 20.0, GameData.CHOICE_LUK_SHIFT * eff_stat("luk"))   # CHOICE_LUK_SHIFT 1.2
	w[0] -= shift
	for i in range(1, w.size()):
		w[i] += shift * w[i] / 30.0
```

Three hard limits: Común can never fall below **20.0 weight** (16.8 % of offers at best), the freed weight is
divided by the literal `30.0` so the **total is not preserved** (that is why Rara overtakes the whole table at
mid luck), and with `MOD_CHOICE_W[0] = 52` the shift saturates at **26.7** luck, not 42. So those four lines
are replaced — the new `lint-allow.txt` rows, kept in the source as a comment block — and luck now ramps the
*profile*:

```gd
	var ramp: = clampf(eff_stat("luk") / MOD_CHOICE_LUK_MAX, 0.0, 1.0)      # 42.0
	w[i] = lerpf(w[i], float(MOD_CHOICE_W_MAX[i]), ramp)                     # [0.01, 5, 47.495, 47.495]
```

`MOD_CHOICE_W_MAX` is read directly as four percentages: they sum to 100 and the roll is `w[i]/Σw`, so no
normalisation hides behind the numbers. `MOD_CHOICE_LUK_MAX 42.0` is in `eff_stat` units and equals the
shipped ceiling `(70 − 20)/1.2 = 41.7` — the luck that used to max out the vanilla shift now completes the
whole ramp. It is **eff_stat 42 = a real LUK 74**, because `_capped()` (`player.gd:1487`) charges only
`OVERSTAT_EFF 0.5` past `MAX_STAT 10`; a LUK 131 build (eff_stat 70.5) is past it. The Epic : Legendary
split is even per the ask; move the last two rows of `MOD_CHOICE_W_MAX` to re-split the 94.99 %
(`[0.01, 5, 66.5, 28.49]` keeps the v4 ratio of 15 : 6 ≈ 2.5 : 1).

**Measured**, `work/logs/choice_odds_v19/` — `mk_probe.py` cuts the real `_roll_rarity` prologue out of
`effective_0.2.12` (only `GameData.` → const and `eff_stat("luk")` → parameter) and replays it plus the
shipped prefix-sum roll 200 000× per luck under headless 4.7.2. Exact and measured agree to sampling noise:

| eff_luk | v18 (shift) Com / Rar / Epi / **Leg** % | v19 (ramp) Com / Rar / Epi / **Leg** % |
| --- | --- | --- |
| 0 | 52.0 / 27.0 / 15.0 / **6.00** | 52.0 / 27.0 / 15.0 / **6.00** |
| 10 | 37.3 / 35.3 / 19.6 / **7.84** | 39.6 / 21.8 / 22.7 / **15.88** |
| 21 | 23.3 / 43.2 / 24.0 / **9.59** | 26.0 / 16.0 / 31.2 / **26.75** |
| 26.7 (v18 ceiling) | 16.8 / 46.8 / 26.0 / **10.40** | 18.9 / 13.0 / 35.7 / **32.38** |
| 42 = the target | 16.8 / 46.8 / 26.0 / **10.40** | **0.0100 / 5.00 / 47.495 / 47.495** |
| 70.5 (LUK 131) | 16.8 / 46.8 / 26.0 / **10.40** | **0.0100 / 5.00 / 47.495 / 47.495** |

At the target the mod is 4.6× v18 on legendary; **Épica + Legendaria = 94.99 % of offers**, i.e. 1 Legendaria
every 2.11 offers. v19 is never worse than v18 on the top two tiers at any luck (Rara drops on purpose — that
mass is what pays for Épica).

**Side effects — read this one.** A Legendaria offer carries the shipped `all_stats: 1`
(`CHOICE_RARITY`, applied at `player.gd:6342-6345`: `+1 × worth` to **every** stat, clamped at
`STAT_HARD_CAP 999`). §12 measured ~500 rarity rolls per run, so a high-luck run now gets **~240 all-stat
points instead of ~50** (v4: ~35). That is the game's own reward, amplified: it is the dominant power effect
of this change, bigger than the extra `steps`. If it overshoots, lower the last row of `MOD_CHOICE_W_MAX`
(the split knob above) rather than `MOD_CHOICE_LUK_MAX`.

Probe `user://mod_probe_choices.txt` now prints the **live blended** weights and the luck that produced them
(`… luk=70.5  weights=[0.01, 5.0, 47.495, 47.495]`) instead of the static base array — `MOD_CHOICE_W` alone no
longer describes an offer. Format string exercised headless first (`odds_0.2.12_v19.txt`).

**Checks** — `mod_apply.sh --check`: 0 conflicts / 0 moved sites / 0 lint gaps; 50 old knob sites still in
their functions (the 51st was the probe line, which no longer mentions `MOD_CHOICE_W`) and 4 `new?` sites,
all in `_roll_rarity()`; `build.sh --deep`: 13 files, `player: every source line present in the bytecode`,
shadow audit clean. Scope is still exactly §12's (level-up, Sage start box, reroll, banish replacement,
autopick, host rolls in co-op) — gear drops, gacha, star smith, tower wheel and Morroc toys untouched, and
`ui/guide.gd:77` still quotes the vanilla odds. v19 = v18 + this, so the pending play-test covers both.

## 26. Mod v20 — power drops: Bubble Gum + Berserk Potion only (built, pack sha `e92d36207f20de85…`, not installed)

**Ask.** Frozen Rose and Token of Siegfried are worse than useless to this build: the freeze walks the crowd
*towards* you slower (fewer kills per second), and 2.5 s of immunity swallows the on-hit / on-damage procs you
are standing in a mob to trigger. Both down to **1 % of the power drops you pick up**, the other two powers up
to a higher share, nothing else touched.

**The shipped mechanism is three sites and two different rules** (`PowerUp`s, not `PowerUp`s — the ids live in
`GameData.POWER_DROPS`, `game_data.gd:10583`):

| site | shipped | drop id chosen by |
| --- | --- | --- |
| `World._drop_specials`, normal kill (`main.gd:14645`) | four independent rolls, `chance` × `special_mult` × `drop`, wrapped in the `any()` fused-crowd correction, first hit `break`s | the four `chance` values ⇒ **36.4 % / 21.2 % / 21.2 % / 21.2 %** |
| elite kill, same func (`:14642`) | `POWER_ELITE_CHANCE 0.15`, then | `POWER_DROPS.keys().pick_random()` ⇒ **25 % each** |
| `_break_prop` (`:14867`) | `PROPS[].power`, then | `pick_random()` ⇒ **25 % each** |

So editing the `chance:` fields alone would have moved **one** of the three paths, and `chance` is a *per-kill*
probability, not a share — setting it to `0.01` would have made Frozen Rose 28× **more** frequent. All three
sites therefore now call one weighted picker, and the knob is expressed in percent of drops:

```gd
const MOD_POWER_W: = {"bubble_gum": 49.0, "berserk_potion": 49.0, "siegfried_token": 1.0, "frozen_rose": 1.0}
const MOD_POWER_RATE: = 1.0          # how OFTEN, separate from WHICH
```

`mod_power_pick()` (`game_data.gd`, verbatim pattern from §18's altar loop) draws the id; `mod_power_chance()`
returns the merged per-kill probability `1 - Π(1 - chance × MOD_POWER_RATE)`, which the kill site feeds through
the shipped `any.call(...)` exactly as the four rolls were. An id missing from `MOD_POWER_W` (a power the devs
add later) keeps weight 1.0 rather than disappearing. The rewritten lines are the six
`lint-allow.txt` rows of this release; the four-roll loop is gone, so `_drop_specials` is now shorter.

**Measured** — `work/logs/power_mix/` (`mk_probe.py` lifts `POWER_DROPS` + both `MOD_` consts + both static
funcs + the shipped `any` lambda verbatim into `powermix.gd`; `sim.gd` runs it under headless 4.7.2, 1 M draws):

| | bubble_gum | siegfried_token | berserk_potion | frozen_rose | any drop / kill |
| --- | --- | --- | --- | --- | --- |
| shipped, normal kill | 36.4 % | 21.2 % | 21.2 % | 21.2 % | 0.16490 % |
| **v20, normal kill** | **49.0 %** | **1.0 %** | **49.0 %** | **1.0 %** | **0.16490 %** |
| shipped, elite / prop | 25 % | 25 % | 25 % | 25 % | per `POWER_ELITE_CHANCE` / `PROPS[].power` |
| **v20, elite / prop** | **49 %** | **1 %** | **49 %** | **1 %** | unchanged |
| change per kill | ×1.35 | **×0.047 (21× rarer)** | ×2.31 | **×0.047 (21× rarer)** | ×1.00 |

The two rules are provably the *same event*, not an approximation: `P(none)` is
`Π(1-any(p_i)) = (Π(1-p_i))^fused = 1-any(1-Π(1-p_i))`, so the merged roll matches the four independent ones to
9 decimals at fused = 1 / 2 / 8 / 30 (0.16490 / 0.32953 / 1.31161 / 4.83052 %) — a fused crowd of 30 is
deliberately tested because that is where a naive merge would drift. 1 M calls of `mod_power_pick()` measure
48.99 / 1.00 / 49.01 / 1.00 % against the 49/1/49/1 weights.

**How often that is in practice.** At `MOD_POWER_RATE 1.0` a power drop appears every **606 kills**, so
≈16.5 per 10 000 kills: 8.1 Bubble Gum, 8.1 Berserk Potion, **0.17 each** of the two now-unwanted ones
(was 3.5 each). Elites fire their own `0.15` roll and props their own `PROPS[].power`, both also on the new
mix. If 1 % of the drops still feels like too many Frozen Roses, drop the knob to 0; if the whole power-drop
*cadence* is too slow, `MOD_POWER_RATE` 2 / 3 / 5 → one every 303 / 202 / 122 kills and the mix stays 49/49/1/1.

**Probe** — `user://mod_probe_power.txt`, written from `_drop_power()` (`main.gd:14693` in the v20 tree), the single choke
point all three spawn sites share, every 16th power drop: `power_drops=N want={…} bubble_gum=12(48.0%) …`.
It counts what **spawned**, not what you collected (walk away from one and it is still counted), which is the
quantity `MOD_POWER_W` controls. Static counters, so they survive restarts within a process but not across.

**Untouched on purpose:** the `chance` values themselves (only the read site changed, so a dev retuning them
still moves our rate), `POWER_ELITE_CHANCE`, `PROPS[].power`, `special_mult`, the loot-`drop` modifier, the
durations / `mods` / `radius` of the four powers, `LEGEND_POWERS` and `SKILL_POWERS` (different tables, reached
by other paths), and `ui/debug_menu.gd:951`, which still lists all four ids for manual spawning.

**Checks** — `mod_apply.sh --check`: 0 conflicts / 0 moved sites / 0 lint gaps, 50 old knob sites still in
their functions; `build.sh --deep`: 13 files, `main: every source line present in the bytecode` and
`game_data:` only the known v13 gacha re-wrap line to inspect, shadow audit clean. New format string
(`"   %-13s %9.5f%%…"`) exercised headless before shipping (§11 lesson); `work/logs/power_mix/` is committed
(the tool — regenerate the numbers with the command in its README). v20 = v19 + this, so the pending v19 play-test covers all three.

---

## 27. Update 0.2.12 -> 0.3.0 (2026-12-05): the patch pack grew fat, the altars moved into a Temple

**The layer.** `state.json` = base `0.1.273` / bridge `0.2.11` (unchanged, same 228 MB, same sha
`20821a7255f19078…`) / patch `0.3.0`. What is new is the *shape* of the patch pack:

| | `patch_0.2.12.pck` | `patch_0.3.0.pck` |
| --- | --- | --- |
| size | 174 KB | **196 597 496 B (187 MiB)** |
| members | 1 | 3 194 (`1116 .ctex`, `1309 .import`, `341 .json`, `171 .sample`, `19 .scn`, `17 .gat`) |
| `.gdc` | 0 | **152** (the bridge ships 142 — the patch now re-ships *more* scripts than the bridge) |
| format | `GDPC` v4, `pack_flags=2` | identical, plaintext, sha256 `46a83085fdac4135…` |

So "patch pack = small hotfix, bridge = the scripts" (§21) is **no longer a safe assumption**: a patch is now a
content drop *and* a script layer. The pipeline needed no change for it — `kind=patch` always goes to `orig/`
regardless of `KEEP_MAX`, only the *bridge* is hash-recorded — but `layer_src_dir`/`layer_raw_dir` disambiguation
and the mount-order assembly are what made it correct: `effective_0.3.0` = `25_scripts` <- `scripts_full_0.2.11`
<- `scripts_full_0.3.0` = **225 `.gd`** (was 180). Ingest: 152/152 decompiled, 0 failures, rev 101, tag
`v0.3.0-decompiled`; members seen by the game 9 965 -> 13 010 (+3 045, nothing removed).

**Dev churn where our knobs live** (`layer_diff`): `main.gd` 5 370 lines, `game_data.gd` 4 331, `player.gd` 2 750,
`altars.gd` 242, `equipment.gd` 188, `morroc_event.gd` 168, `tower_run.gd` 152, `enemy.gd` 104, `hell_late.gd` 78,
`potential.gd` 34, `tower_events.gd` 7; `karma.gd` and `tower_traps.gd` untouched. 45 new scripts (Temple,
boss_rush, horde_arcade, einherjar, druid, sniper, metronome, temple/town/chat UI, and ~20 `*_test.gd`).
**Every const the mod reads has the same value in both layers** — the three conflicts were *structure*, not numbers.

### 27.1 The three conflicts

1. **`game_data.gd` hunk 5 (pure insertion, false alarm).** The hunk's trailing context line was
   `const CARD_LUK_BONUS: = 0.02`; the dev changed that value to `0.008`, so the context no longer matched and
   `patch --merge` bracketed an empty region. Resolution: keep our `MOD_MVP_CARD_MULT` + `MOD_MORROC_SPAWN`
   block, delete the stale `0.02` context line, leave the dev's `0.008` as the only row.
2. **`altars.gd` hunk 1 — the mechanism moved, not the line.** The dev deleted the inline weighted roll from
   `spawn()` entirely. Altar selection is now `Temple.draw(_tier, _prayers, _drawn, skip, build_fit())` in the
   new `core/temple.gd`, and `patch` re-flowed our two lines into the *new* function `build_fit()` because the
   tail context (`var total: = 0.0` …) still matched there — a wrong place that would have double-declared
   `total` and influenced nothing. `audit 2` flagged exactly this (`MOVED … (was spawn())`).
   The new pipeline (all in `Temple`): `gods(t)` = the `ALTARS` without `npc`/`karma` and with the new
   `temple:` tier gate, `weight()` = **`w` × `fit` (0.45–1.9 by build) × `ALTAR_REPEAT_K`^n × `ALTAR_LAST_K` ×
   prayer (`TEMPLE_PREFER/FAVOR/DEFY_W`)**, `draw()` = the same prefix-sum roll plus a `TEMPLE_PITY` 4-draw pity
   once `TEMPLE_CONSTANCY` (tier 2) is reached. **Re-pointed the knob at `weight()`'s base `w`** — one line, and
   `draw()` reads it twice (total + countdown), so the override is exact. `lint-allow.txt`: the two
   `spawn()` rows are now `SUPERSEDED`, one row added for `temple.gd`.
3. **`hell_late.gd` `shadow_down()` — the dev centralised the drop term.** Our hunk's
   `var drop: = 1.0 + p.effects.drop_find` became `var drop: = world.drop_rate(p)`, which is
   `(1 + drop_find + ein_drop) × featured_mult() × horde_loot_k()` (`main.gd:283`). Kept the dev's line and left
   `drop *= MOD_MVP_CARD_MULT` after it, so the knob is one multiply on a bigger number. Side effect worth
   knowing: a **featured double-drop event or a horde run now also multiplies the MVP-card roll** (it did not in
   0.2.12), so during those windows the 0.684 becomes ≥0.9 and saturates at 1.0.

### 27.2 Verified: the shipped logic our knobs ride is still the shipped logic

`World._kill` keeps the order the v17 note describes (`main.gd:15026` base chance → `:15035` the boss/MVP
overwrite → `:15052` the hell stage-pool swap → `:15060` **our `is_mvp_card(card)` gate** → roll); the pool-swap
condition only gained `not morroc.is_boss(e)`. Both star-crumb sites, both Morroc read sites
(`morroc_event.gd:251/297`), all three power-drop sites (`_drop_specials` + `_break_prop` via
`GameData.mod_power_pick()/mod_power_chance()`), the karma 75/25 (`karma.gd:167`) and the `_roll_rarity` blend are
in place. `audit 2` on the resolved tree: **61 sites in the same function as in `effective_0.2.12`, 4 "moved"**,
and all four are one rename — `Player.take_damage` → `_take_damage`.

**New content deliberately NOT touched:** `core/horde_arcade.gd:_mvp_card()` awards a *already-owned* MVP card as
an arcade treasure (`A.treasure_mvp`) — a mode reward, not a kill roll, exactly like the boss-rush and temple
rewards; the Temple itself (donate materials → tiers → prayers), `boss_rush`, `einherjar`, `druid`, `sniper`,
`metronome`, `pacts2`, `odin_eyes`, `rule_stats`, `native`, `town_edit`, `chat_room`, `build_manager`,
`pot_transfer_panel`.

### 27.3 Altar odds under the new Temple (numbers moved, direction did not)

Tier-0 pool is now **10 ids** — `freyr` and `ullr` joined ungated, `eir`/`skadi` need temple tier 3 and `vidarr`
tier 5 (`TEMPLE_UNLOCKS`). They were left at their shipped `w = 1.0`, i.e. between our boosted 6.0 and our
suppressed 0.8, so that new content can appear during the play-test. `Temple.draw()` with the real consts,
200 k-equivalent analytic shares:

| pool | useful (odin/thor/loki/ygg/emperium) | weak (freyja/niflheim/valkyrie) | new (freyr/ullr) |
| --- | --- | --- | --- |
| shipped weights, fit = 1 | 46.2 % | — | 6.4 % |
| **MOD_ALTAR_W, fit = 1** | **86.0 %** | 7.6 % | 6.4 % |
| **MOD_ALTAR_W, best case fit** (boosted 1.9, rest 0.45) | **96.3 %** | 2.0 % | 1.7 % |

(v11 measured 96.8 % for the same knob — the drop is the two new gods taking 6.4 %, not a lost knob.) Emperium
alone: 19.1 % of altar spawns (was 20.4 % with an 8-id pool); its `w = 6.0` still rides through `weight()`.
The `fit` term is build-aware, so a summoner/build that matches `freyr` will see him more often than the
table's fit = 1 row suggests; `ALTAR_REPEAT_K 0.6^n` and `ALTAR_LAST_K 0.2` only space out consecutive draws.

### 27.4 mod v21 = v20 ported to 0.3.0 (built, NOT installed)

Pack `out/patch_0.3.0.pck`, **196 663 268 B, sha256 `a77cf1472c01f7ef…`**, built on `orig/patch_0.3.0.pck`
(`46a83085…`): 13 files, 587 insertions / 34 deletions, 2 added members (`karma.gdc`, `tower_traps.gdc`),
11 shadowed patch members. `build.sh --deep`: lint clean, every member hash verified, shadow audit clean,
3 advisory decompiler re-wraps (the v13 gacha line, the two `horde_*_k` lines, the `MOD_EMP_PRIZES` line).
`MOD_TAG` -> `mod-v21 on 0.3.0 …`, and the tag string now finally reports the two knobs that had drifted out of
it while being retuned by hand: `crumb=1.25` (was `2.5`) and `choice_w @luk42 -> [0.01,20,47.5,32.5]`
(was `[0.01,5,47.5,47.5]`).

**Play-test debt is now four releases deep** — v21 carries the untested v18 (Morroc), v19+v21 (rarity ramp at the
user's retuned top row), v20 (power mix) and the 0.3.0 port itself, plus the hand-retuned `MOD_CRUMB_MULT 1.25`.
Probes to read afterwards: `mod_probe_power.txt`, `mod_probe_choices.txt` (now prints the *blended* weights, so it
should read `weights=[0.01, 20.0, 47.495, 32.495]` at max luck), `mod_probe_cards.txt`, `mod_probe_events.txt`,
`mod_probe_wheel.txt`, `mod_probe_potential.txt`, `mod_probe_traps.txt`, `mod_probe_player.txt`,
`mod_probe_enemy.txt` (the mount proof). The altar mix has no probe - `Temple.draw()` is one roll per spawn and
there is nothing to count per run; judge it by what you walk up to. New things a run will exercise that the mod has no knob for:
Temple (donate/prayer/constancy pity), boss rush, horde arcade, Einherjar hall, druid, sniper, metronome.

## 28. mod v22 — Sword Wings unbound, feathers that follow the class, wings sellable (built `6d29644d70a31438…`)

The 0.3.0 pair of wings is a **per-class artifact**, not a piece of gear. Everything below is the shipped design,
read off `effective_0.3.0` before a line of it was touched:

* **The binding is one string.** A stored pair carries `cls` (set at `main.gd:15256` for the winner, at
  `save.gd:444` for a migration-granted one) and `refine` (the Valkyrie level, `0…WING_REFINE_MAX 10`). One
  function gates every lock: `Save.wings_of_class(it, cid) -> cls == "" or cls == cid` (`save.gd:513`), read by
  `Equipment.can_wear` (`equipment.gd:1007`), `Menus._class_can_use` (`:27586`, greys the Kafra list),
  `Menus._loadout_block` (`:27820`, "Estas alas son de …"), `Save.set_loadout_slot` (`:2987`) and
  `GameData.wings_slot_open` (`game_data.gd:16638`, whether the wings slot exists at all).
* **Feathers are not a currency, they are a derived number.**
  `Save.wing_feathers(cid) = max(0, min(rebirth_lv(cid), REBIRTH_LV_REWARDS) − Σ refine over pairs whose cls == cid)`
  (`save.gd:1409-1427`): one feather per Rebirth of *that* class, spent = whatever level sits on the pairs that
  class claims. Nothing is stored, so **moving `cls`/`refine` between items moves the feathers exactly**.
* **The random assignment was a one-shot migration, not the game.** `_tag_wings()` (`save.gd:451`) and
  `_bind_wings()` (`:473`) ran once on the first 0.3.0 load (`wings_owed_done` / `wings_bound` flags): every pair
  with no `cls` was handed to the highest-Rebirth class that did not own one yet (`_bind_wings` even appends to
  `_tower().wings`). That is the "lame, without any of my interactions" event, and it is why the wrong classes
  hold the good pairs. It also **capped** `refine` to the new owner's Rebirth count (`wings_lowered`).
* **Three separate sell blocks**: `_storage_sell` (`menus.gd:28627`, "cada clase las gana una sola vez"),
  `_store_twins` (`:28585`, the "Vender las N" bulk) and the run-end keep-offer grid (`:27380`, `:27433`). Plus
  the shipped auto-`lock`: `_lock_refined()` (`save.gd:2597`) stamps `lock` on anything at +10, and a locked item
  is unsellable until right-clicked open — a **+10 pair therefore has to be unlocked before it can be sold**.
* **The grant is once per class forever** (`_wings_due` `main.gd:15240` + `Save.tower_wings()`), which is the
  reason selling was forbidden in the first place.

### 28.1 The four knobs (`game_data.gd`, just above `WING_REFINE_MAX`) and what each touches

| Knob | Effect | Sites |
| --- | --- | --- |
| `MOD_WINGS_FREE` | `wings_of_class()` returns true → the pair with the best `slots`/mods is wearable by every class; the wings slot opens for classes that never won one | `save.gd:513` (insertion), hint text `menus.gd:21967` |
| `MOD_WINGS_TRANSFER` | the **class** keeps its feather level: `Save.wings_give(cid,uid)` copies it onto the newly assigned pair and returns the old pair to `+0`/unclaimed | `set_loadout_slot` hook `save.gd:3053`, new `wings_pool/wings_worn_by/wings_level/wings_owned_by/wings_give` `save.gd:518-574`, purify path `menus.gd:22077` |
| `MOD_WINGS_SELL` | wings sell from the Kafra, singly and in the "Vender las N" bulk | `menus.gd:28641`, `:28599`; the run-end grid stays closed on purpose |
| `MOD_WINGS_REAWARD` | a class that owns **no** pair can win one again at the next Naght Sieger — the safety net for a sold or mis-handed pair | `_wings_due` `main.gd:15241` |

Only **three shipped lines are rewritten** (both Kafra sell gates and the Valkyrie hint), all three in
`lint-allow.txt`; everything else is insertion, so the dev's own logic still runs verbatim when a knob is turned
off. Two guards survived on purpose: a pair some class still wears cannot be sold (`menus.gd:28645`) and «Auto»
in the Equipo inicial will not rip a pair off the class that wears it (`_wings_worn_by_other`, `menus.gd:27583`).

### 28.2 The accounting invariant, and how it is proved

Transfer must never mint or destroy a feather. Because `refine` and `cls` travel together and the *old* pair of
the class is zeroed in the same loop, `Σ refine over cls == cid` is unchanged by a swap, and the previous owner of
the incoming pair is refunded its whole level (its `cls` is gone). `wings_test/run.sh` extracts the live
`wings_of_class…wings_give` and `wing_feathers…refine_wings` blocks out of `effective_0.3.0/scripts/autoload/save.gd`
(`gen.sh`, awk on the function names, so a dev rename fails loudly) and runs 30 assertions in headless Godot:
level rides over, pool unchanged, previous owner refunded, cap = the class's own Rebirths, unclaimed-but-worn
pair pays with the wearer (this also closes a shipped hole: `refine_wings` used to ask `wing_feathers("")`, which
is the **global** feather sum, so any untagged pair could be purified on every class's feathers at once).

---

## 29. Update 0.3.0 → 0.3.4 (2026-12-07): the fat patch folded back into a bridge, and mod v23 is a delta port

### 29.1 The layer the game mounts now

| Pack | Bytes | Members | `.gdc` | Pristine copy |
| --- | --- | --- | --- | --- |
| `MidgardSurvivors.pck` (base 0.1.273) | 557 MB | 14 383 | 131 | the target dir (read-only) |
| `bridge_0.1.273_to_0.3.1.pck` | 401 804 496 | 13 057 | 197 | **not in `orig/`** — 383 MiB > `KEEP_MAX` (64 MiB), sha256 `31d457ee25c44d53…` in `work/logs/layer-hashes-0.3.4.txt` |
| `patch_0.3.4.pck` | 20 649 696 | 80 | 57 | `orig/patch_0.3.4.pck`, sha256 `85a1f7de4b10389d…` |

§27's headline finding — "since 0.3.0 a patch is a full content drop" — is **superseded after one release**:
the devs moved the 0.3.0 content into a new bridge (0.2.11 → 0.3.1, 228 MB → 383 MiB, 142 → 197 scripts) and
went back to a real delta patch (3 194 members → 80, 187 MiB → 20 MB). Mount order unchanged: base ← bridge ←
patch, and the patch now shadows 50 of the bridge's 197 scripts and adds 7.

* Members the game sees (bridge ∪ patch, the pipeline's metric): 13 010 → 13 075 (**+65, −0**). Script union
  (base+bridge+patch): 226 → 237 paths, none dropped, 11 new — all of them the new **horde** mode
  (`horde_cards/_descent/_rift_fx` + 8 `*_test.gd`).
  Text: 161 identical, 64 rewritten, 0 deleted. `effective_0.3.4` = 236 `.gd`.
* Nothing of ours became unreachable: every knob file still ships, 12 of 15 from `patch_0.3.4` and 3
  (`temple`, `tower_events`, `tower_traps`) from the bridge only — which is why the built pack has **83**
  members: the 80 plus those 3 as new members. A patch pack may add members, so the bridge-owned knobs are
  fine, but they are the ones `play.sh --layer` will attribute to `bridge_0.1.273_to_0.3.1.pck`.
* The updater deleted `bridge_0.1.273_to_0.2.11.pck` and `patch_0.3.0.pck` from `user://patches` when it
  replaced them (§10 behaviour). `orig/patch_0.3.0.pck` is now the only pristine copy of that build, and the
  0.2.11 bridge survives only as its listing + decompile.
* Consequence of `KEEP_MAX`: the bridge has no byte copy we control, so its `official` verdict in
  `play.sh --status` rests on the **recorded** sha256 (`official_sha()` reads `work/logs/layer-hashes-*.txt`,
  `play.sh:80-83`), which `layer_sync.sh` hashed off the live file — one step weaker than a patch pack, whose
  reference is `orig/`. In practice it stays true because `build.sh --install` only ever replaces
  `patch_<ver>.pck`; but `layer_sync.sh --force` on this version would re-hash whatever is in `user://patches`
  and call it official, so the durable artefact for bridge *content* is the tag `v0.3.4-decompiled`, not a pack.

### 29.2 The port: 13 of 15 patched scripts moved, 2 conflicts

`layer_diff.sh` reported drift in 13 of the 15 files and **no balance const changed value**, so v23 is a pure
re-application — no retune. `patch --merge` took everything except two hunks:

1. **`Save.refine_wings()` (`save.gd:1677`).** The dev added a second gate and a declaration in front of it:
   `var cls := it.get("cls","")` and `… or str(own_wings(cls).get("uid","")) != uid or wing_feathers(cls) <= 0`
   — i.e. from 0.3.1 only the pair the class *ranks first* may be purified (`own_wings` score: `hel` 1000,
   `refine×4`, worn +1). Our knob sits **above** both lines and only re-labels the payment pool, so the
   resolution is: keep the dev's two lines verbatim, move our `MOD_WINGS_TRANSFER` block above them, and let
   the block's `it["cls"] = pool` feed `var cls`. Two consequences: our diff in that function is pure
   insertion again (no `lint-allow` row), and the dev's anti-spare-pair gate stays in force — but it is
   satisfied by the modded flow, because `wings_give()` erases `cls` from the siblings (including a
   Hell-won pair) when the class adopts a new pair, so the worn pair *is* `own_wings(cls)`.
2. **`World._drop_specials()` (`main.gd:17515`).** The dev deleted the `* drop` term from the non-elite
   power-drop roll: `…(POWER_DROPS[id].chance) * special_mult)` — `drop_rate()` no longer lifts it. Our knob
   had re-wrapped that exact line, hence the conflict. The knob follows the developer:
   `if randf() < any.call(GameData.mod_power_chance() * special_mult):`. `MOD_POWER_W`/`MOD_POWER_RATE` are
   now the only modded influence on that path, and the `* drop` form of the removed line keeps its row in
   `lint-allow.txt` next to the new one so the 0.2.7/0.3.0 trees still lint.

`MOD_TAG` (`player.gd:37`, `enemy.gd:283`) → `mod-v23 on 0.3.4 …`, and the MVP-card probe line in `_take_card`
now says `mod-v23`.

### 29.3 How the port was proved

* `mod_apply.sh --check`: 0 conflict markers, **74 knob sites in the same function as in `effective_0.3.0`**,
  0 moved, lint gaps 0. The only two `new?` rows are the version strings themselves.
* Symbol census: 39 distinct `MOD_*` names, and the occurrence count of **every one** is identical in the
  v22 and v23 trees — so no knob was orphaned by a merge or by the manual resolutions.
* `wings_test/run.sh`: 34 assertions, 0 failures, run against the 0.3.4 text. `gen.sh` no longer defaults to
  a hardcoded layer (it read the *live* version from `state.json` — and had been testing 0.3.0 while the
  0.3.4 `refine_wings` gained the `own_wings` gate) and the cut now starts at `func own_wings` when present.
* `build.sh --deep`: 15 scripts compiled, base `orig/patch_0.3.4.pck`, 83 members, all 15 shas verified in the
  rebuilt pack, every override shadows base/bridge/patch, `out/patch_0.3.4.pck` = 20 693 124 B,
  sha256 `019ceaad7ecb5676…`. **Not installed** — v23 still carries five releases of unplayed change (§PLAN 1).

### 29.4 New shipped content the knobs do not reach (candidates, not bugs)

* `horde_cards.gd` carries its **own** tier-weight table, `WEIGHTS = {normal 1.0, boss 0.35, mvp 0.12}`, read by
  `roll(cards)` → a second gacha-style draw that `MOD_CHOICE_W*` / the gacha odds knob do not see. If horde cards
  feel wrong, this is the file; the pattern is the same one as `Temple.weight()` (§27.3): re-read the shipped
  table through a `MOD_*` map instead of rewriting the roll.
* `_drop_specials()` now sets `bloody = 0.0` when `horde` is true (branches suppressed during a horde window).
  The power-drop roll has no horde gate, which is what the shipped elite branch does too — left alone.
* New horde scaling math in `main.gd` (`horde_dmg_k` / `horde_hp_k` probe lines) is untouched.

### 29.5 Same day: 0.3.4 → **0.3.4.1** (hotfix delta) and mod v24 (`498561a08e2836ec…`)

The dev shipped a third pack 26 minutes later. `state.json` → `{"base":"0.1.273","bridge":{"…0.3.1…"},"file":
"patch_0.3.4.1.pck","version":"0.3.4.1"}` — **4-component version**, which the pipeline handles unchanged: every
order test is `vcmp()` = `sort -V` (`layer_env.sh:238`), so `0.3.4 < 0.3.4.1` and `layer_prev 0.3.4.1` = `0.3.4`.
The bridge is untouched, so `layer_sync.sh` re-hashes it, finds `raw_bridge_0.3.1`/`scripts_bridge_0.3.1` already
there and **reuses** the 197-script decompile; only the new patch pack is extracted (60 `.gdc`) and decompiled
(0 failures). Members seen by the game: 13 075 → 13 075 (**+0, −0**).

| | 0.3.4 | 0.3.4.1 |
| --- | --- | --- |
| patch pack | 20 649 696 B, 80 members, 57 `.gdc`, sha `85a1f7de…` | 20 677 632 B, 83 members, 60 `.gdc`, sha `2cf04d3f…` |
| our build | 83 members | **86** members (83 + the same 3 bridge-owned knobs), sha `498561a0…` |

**What the dev changed** (9 scripts, 3 of them ours, **no balance const the mod reads**):

1. **Horde dynamic difficulty got a second governor.** `HORDE_RETUNE_UP` 10.0 → **3.0** (the per-window HP
   multiplier ceiling) and two new consts `HORDE_RETUNE_KILLS_UP 0.6` / `HORDE_RETUNE_KILLS_DOWN 0.3`;
   `World._horde_tune()` now tracks `kills` as well as damage and clamps the wanted multiplier *down* when
   kills-per-second fall below `0.6 × HORDE_KILLS_S` (and to `× HORDE_RETUNE_DOWN` below `0.3 ×`). The fast-track
   also requires `kps >= HORDE_KILLS_S` now. Untouched by us — no knob there, but it changes how a horde run
   *feels* next to the v18–v23 numbers, so it is play-test context, not a gap.
2. **Loot-roll auto-pass gained «Pasar + únicos»** (`pass_all`). Not new files: `core/loot_roll.gd`,
   `ui/loot_panel.gd`, `ui/loot_roll_show.gd` already ship in the 0.3.1 bridge, and the hotfix **re-ships them in
   the patch** (that is the +3 members: `AUTO_MODES` + `pass_all`, a new `LootRoll.passing()`, the tooltip that
   stops promising a unique-choice window, a smaller die `DIE 64 → 42` and a queue filter that now only shows
   rolls *you* wanted). They read nothing we mod — no `GACHA`, no `POWER_DROPS`, no `card_tier()`, no
   `drop_rate()`. Layer note: 60 patch scripts = **53 shadowing the bridge + 7 patch-only**, the same 7 as
   0.3.4 (`cepheus2/finale_over/guard/hordearena…` tests, `pacts3_test`, `potauto_test`, `stuck_test`,
   `ui/lucile_wheel.gd`).

**Our port (v23 → v24) is a version string only.** `patch --merge` said *applied clean* — the dev's three files
missed every choke point (in the v24 tree: `game_data.gd` dev insert at 12369 vs our knobs at 10359 / 12150 /
13765 ff.; `menus.gd` dev insert at 16802 vs ours at 22516 / 29361 / 29403; `main.gd` dev insert in
`_horde_tune()` vs ours in `_kill` / `_drop_specials` / `_take_card`) — so
`mod_apply.sh --check` reports 0 conflicts, **76 knob sites in the same function as `effective_0.3.4`**, 0 moved,
0 lint gaps, and the census of the 39 `MOD_*` symbols is identical. `MOD_TAG` → `mod-v24 on 0.3.4.1`
(`player.gd:37`, `enemy.gd:283`), MVP probe line → `mod-v24`; `build.sh --deep`: 15 `.gdc` verified, 86 members,
lint clean. `wings_test/run.sh` (now reading `state.json`) 34 assertions, 0 failures on this tree.

Two hygiene notes: `patch` leaves `*.gd.orig` next to a file even when the hunks merge — `.gitignore` already
excludes them (`*.gd.orig`, `*.rej`), and `layer_sync.sh` strips `.gdc/.uid/.remap` but not those, so
`find effective_<ver> -name '*.orig' -delete` before committing; and a stale `MOD_` grep will match the dev's own
`_MOD_ROWS` in `menus.gd`, which is why the census compares *counts across layers*, not presence alone.


---

## 30. mod v25 — horde card pickups: the merge pile is the amplifier, the save write is the cost (built `9b1ae93a706f5b57…`, not installed)

**Report (2026-12-08, human play-test of v24 on the live 0.3.4.1 layer):** horde mode hitches when monsters die and
drop cards, worst when the player walks over the drops - "they get merged into eternal and this causes lag".
Offered hypotheses: the merge is too aggressive, or the maths is inefficient.

**Verdict [VERIFIED: every line on the path read, plus the live probe from the run that lagged]: the maths is
fine, the merge is innocent, the cost is per-copy work - and the biggest single item is our own probe scan on
top of the shipped `Save.flush()` per copy.**

### 30.1 The load, measured from the player's own run

`user://mod_probe_cards.txt` written by v24 during the reported run:

```
run: hell=0  danger=10  time=1804 s  mvps_killed=0  level=964
cards this run: mvp=15  other=40357  total=40372
```

`run_cards` gets one row per **copy**, so that horde run collected **40 372 card copies in 30 minutes (~22/s)**.
Why horde specifically: the card roll happens once per *packed* monster (`_drop_specials`, `main.gd:15485`,
`for i in fused:`), `drop_rate()` carries `horde_loot_k(horde_level())` (`main.gd:288`), and `CARD_DROP_CHANCE`
0.00038 × ~11 kills/s is still small - it is the fused re-roll times the horde loot term that turns a normal
run's dozen cards into tens of thousands. And `profile.json` on disk is **1 017 436 bytes**.

### 30.2 What one copy used to cost

`World._collect` (`main.gd:18938`, `"card"` branch at `:19051`) delivered a pile with
`for i in value: _take_card(...)`, and `_take_card` was the whole body. Per copy:

| per copy | site | cost |
| --- | --- | --- |
| `Save.add_card` → `flush()` | `save.gd:1449` → `:830` | **`JSON.stringify` of the whole 1 MB profile + `open_encrypted_with_pass` + write + two renames**, every single copy. ~40 000 of these per horde run = tens of GB of encrypt-and-write, ~22 times a second, every second |
| `_probe_cards` (our v17 tap, §23) | the v17 site, now `_probe_cards` `main.gd:5431` | rewrites `mod_probe_cards.txt` **and re-scans all of `run_cards`** to recount MVP cards. At 40 k rows that is ~8 × 10⁸ dict reads per run, each scan growing linearly through the run - the "it gets worse the longer I play" half of the report |
| `Player.recompute()` | `player.gd:2829` → `:2960` | the ~250-line full stat / set / card / pet / dish / title rebuild (`equipment.effects()`, `equipment.mods()`, `active_sets()`, `Save.tower_top()`) |
| `emote(player, "idea")` | `main.gd:17641` | a `RoVisual` node |
| `card_label` → `number()` | `main.gd:5485` | a damage-number popup through `_prune_numbers()` |
| party members | `give_card` | `h.add_card()` → **another `recompute()` per hero per copy** |

`Player.add_card` also runs `_auto_socket_card` → `socket()` → `card_bag.has()`/`erase()`, which scan
`equipment.card_bag` - an array that in a horde run grows to roughly the copy count once the ~10 item sockets
are full. That one is *not* fixed here (it needs a data-structure decision, see PLAN); it is O(bag) only while
a socket is still free, so it is a tail cost, not the head one.

### 30.3 What the merge does, and why loosening it would have made it worse

`PICKUP_CAP {"card": 12}` (`game_data.gd:13341`) + `_merge_pickups` (`main.gd:18864`) every
`PICKUP_MERGE_EVERY = 0.5` s collapses a card rain into ≤12 nodes, summing `value`. It does not *cost* the frame
it runs in - it decides how big one **collect** is. Merging later or less would mean more nodes alive (each with
a beam, a glowing ground mark and two tweens), more `_merge_slide` tweens, and the same copies split over more
frames - the total work is unchanged and the node churn grows. The merge is what keeps the pile from being 400
Sprite3Ds; it is not the problem.

**The maths is not the problem either.** `HordeCards.tick(self)` runs every frame (`horde_cards.gd:65` ←
`_run_director`, `main.gd:6713`) but early-outs on `if n <= have: return` *before* building any array;
`progress()` → `Save.eternal_free()` → `eternal_used()` scans `Save.storage()` but only for ids that just became
fresh; and `EternalList.show_won` is keyed on `str(won)` so it rebuilds only when the pool changed and only while
the header is hovered. Nothing on the horde card *arithmetic* is quadratic.

### 30.4 The fix

1. **Batch the collect** - `_take_card(id, at)` keeps its signature (callers: `net_sync.gd:2631`,
   `horde_arcade.gd:518`, `debug_menu`) and dispatches to `_take_cards(id, n, at)` (`main.gd:5384`):
   `Player.add_cards(id, n)` (`player.gd:2840`, n socket attempts, **one** `recompute()`),
   `Save.add_cards(id, n)` (`save.gd:1469`, one `cards_found += n`, one dirty flag), one `_probe_cards`, one
   `_card_taken(...)` (`main.gd:5454`) - the shipped reveal/log/label block, same text, with the label reading
   `Carta: X  x12`. `give_card(h, id, n)` → `give_cards` for the party's share.
   The batch path is used for **n = 1 as well**, because the n = 1 case is what runs 40 000 times a run.
   `run_cards` still carries one row per copy, so the run summary and the probe count exactly what §23 tuned
   against; the "new card" reveal still fires, once, for the first copy of a pile.
2. **No per-copy save write** - `Save.add_cards()` marks the profile dirty and does **not** `flush()`.
   `Save._process()` writes the flag within `DEBOUNCE` (2 s) and `_notification()` flushes on close / pause /
   focus-out / exit; `add_zeny()` (`save.gd:1026`) already uses exactly this pattern for the hottest counter in
   the game. Worst case is the last 2 s of cards, i.e. the shipped exposure for zeny, ore and xp. This is the
   single biggest win: ~40 000 encrypted 1 MB writes per horde run → ≤0.5/s.
3. **A counter instead of a scan** - `run_mvp_cards` (`main.gd:5361`, reset with `run_cards` in `start_run`) is
   incremented per copy, so `_probe_cards` never re-reads the list. The file write is throttled to
   `GameData.MOD_PROBE_MS = 1000` ms unless the card is a new find.
4. **Merge the drop into the pile that is already lying there** - `_card_stack_into(at, id)`
   (`main.gd:18561`), first thing in `_drop_item`: when more than `PICKUP_CAP.card` copies of one id are lying
   around, a new copy of that id landing within one `PICKUP_MERGE_CELL` (2.5 m) of one of them just increments
   that pile's `value`. No `Sprite3D`, no beam, no glow, no tweens, and the 0.5 s merge pass has nothing left to
   do for cards. **The cap is the gate on purpose**: `_merge_pickups` early-outs at `lying.size() <= cap`
   (`main.gd:18905`), so *below* the cap the shipped game leaves every copy where it fell - stacking there would
   relocate a copy up to 2.5 m from where it dropped, possibly out of the 0.6 auto-collect reach of a player who
   is running away from the pile, for two sprites 1 m apart that would both have been collected. The target
   filter mirrors the merge pass exactly (`not pull`, `not hop_t`) so we only ever do what the pass would.
5. **Growth diagnostics in the probe** - a new line, `growth: player.cards=… equipment.card_bag=… horde_won=…
   ids`, so the next play-test says whether §30.2's `card_bag` tail matters and how the 40 k splits.

### 30.5 Verification — a tap, not a flag: the developer's `*-test` suite cannot run on our layer

The first version of this fix added a `--hordefps-test cards <n>` bench. **It would never have measured
anything**: `Updater._enabled()` (`updater.gd:130`) returns false for *any* user argument that starts with
`--` (except `--update-url` / `--lang`), and the updater is what mounts `user://patches/*`. So an in-game test
flag runs the **stock 0.1.273** `debug_menu.gd`, never ours - `play.sh` shouts exactly this warning before it
launches. That is why `AGENTS.md` forbids arguments after `--` for mod work, and it is worth writing down in
full: **no `*-test` / `*-tour` / `*-shot` in the retail build can ever exercise a modded script.** (The
standalone `wings_test/` harness works because it is a generated Godot *project*, not the game: `godot
--headless --path wings_test`, where `OS.has_feature("editor")` is what selects `profile_dev`.)

The measurement is therefore a **runtime tap**, like every other `mod_probe_*.txt`: `_take_cards` counts
events/copies/microseconds and `_card_stack_into` counts joined drops, all reset per run, flushed by the same
throttled probe. After one ordinary horde run with the mod mounted (`./play.sh` → `./play.sh --probe`):

```
cards this run: mvp=15  other=40357  total=40372
growth: player.cards=40372  equipment.card_bag=40361  horde_won=63 ids
cardlag: events=5210  copies=40372  flushes_not_done=35162  drops_stacked=33400  collect=612 ms  collect_worst=4.10 ms
```

* `flushes_not_done = copies - events` is the work removed: on the v24 numbers above, **35 162 encrypted writes
  of a 1 MB profile** that the run no longer does, plus the same number of `recompute()` calls, probe scans,
  emote nodes and popups.
* `drops_stacked` counts cards that joined a lying pile instead of spawning a node + beam + glow + two tweens.
* `collect_worst` is the worst single frame cost we still pay, in ms. If a lag spike survives this fix and
  `collect_worst` stayed small, the spike is somewhere else (first suspects: PLAN §2 items 3 and 4).
* `equipment.card_bag` is the size of the array that `socket()` linearly scans while a socket is still free.

`collect_*` deliberately brackets everything a pickup event costs, throttled probe write included; the event
and copy counters are bumped *before* the work so the `cardlag:` line written during event *k* already reports
*k*. The two metas are still there for a hand-check by someone who can rebuild with them flipped
(`GameData.set_meta("card_batch_off", true)` in `World._ready()` for a debug build); they are not reachable
from the CLI, which is the whole point of this subsection.

### 30.6 Knobs, gates, caveats

`MOD_CARD_BATCH` / `MOD_CARD_STACK` / `MOD_PROBE_MS` (`game_data.gd:13359-13361`); each feature is gated on its
const **and** the absence of its meta, so the const is the permanent switch and the meta the A/B. `MOD_TAG` →
`mod-v25 on 0.3.4.1 … card_batch=1 card_stack=1 probe_ms=1000`; probe version string → `mod-v25`. Seven shipped
lines are rewritten → seven `lint-allow.txt` rows (the mod-v25 block). `build.sh`: lint clean, 16 scripts
compiled, 86 members, every override shadows a mounted pack, `mod_apply.sh --check`: 0 conflicts / 0 moved /
0 lint gaps.

1. `_fuseloot_test` / `_hordefps_test` and friends count *pickups* per kill, and a stacked drop is one pickup
   for two cards - but they are unreachable with the mod mounted (§30.5), so they only ever measure the
   shipped behaviour. If a future release finds a way to run them on our layer, remember this.
2. `mod_probe_cards.txt` is now a throttled snapshot (≤1 write/s unless a new card), so `play.sh --probe` can be
   up to a second behind. The four original lines are unchanged except the version tag and the new
   `probe_throttle_ms=` field; the `growth:` line is new.
3. `give_card` / `card_label` gained an optional `n` defaulted to 1, so every other caller is bit-for-bit the
   old behaviour. `give_cards()` sends **n** separate `net.send_got(h, "card", id)` messages on purpose:
   `net_sync._on_got("card")` (`net_sync.gd:2630`) is not cosmetic, it calls `World._take_card` - collapsing it
   would hand a co-op peer 1 copy where the hero it watches got n, and a client on the official layer would
   choke on a `[id, n]` payload. A recorded replay still writes `["cn", at, card_id]` without the count
   (`card_label`), so a recorded pile replays as one label - cosmetic, replay-only.
4. Card pickups are no longer durable inside the last 2 s (was: inside the last copy). Nothing else about the
   save changed.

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

## 32. mod v26 — drop-marker glow: a cap, two knobs, zero rewritten lines (built `f5e27bdfa399df37…`, not installed)

**Report (after v25 was installed and played):** horde is "10× better", but with ~100 mobs on screen the
frame rate still sits at 12-25 and the glow discs under the drops are the suspect.

**What one marker actually is.** `World._drop_marker` (`main.gd:17279`) is called for every dropped
`card` / `tame` / `branch` / `power` (`_drop_item`, `:18641`), every `ore` (`:17522`), every `chest`
(`:17427`) and every coop pickup (`:3820`). It draws two things:

| part | code | gate today |
| --- | --- | --- |
| the beam (a 6-10 m tall quad for chests, 3-4 m for items) | `Vfx.beam` | `beam_height > 0`, `own_fx_alpha > 0.01` and **capped at `DROP_BEAMS_MAX = 8`** |
| the ground glow | `Vfx.ground_glow` → `_flat` (`vfx.gd:2062`) = a **new `Sprite3D`** with a 128×128 radial texture, `shaded = false`, alpha-blended | **none** — one per drop, forever, plus `create_tween().set_loops()` touching `modulate:a` twice a second, per second, per glow |

So unlike the rest of the game's ground effects (`Vfx._flat_add` / `Vfx.glow`, which go through the
MultiMesh batchers with `FLAT_MAX` / `GLOW_MAX` and a native `FxBatch` backend), the *marker* glow is an
unbatched node per item. With `PICKUP_CAP` keeping ~12 cards + 15 ore + 8 branches alive and chests
**uncapped**, a horde screen holds a few dozen extra Sprite3Ds, extra tween objects and extra draw calls
until the pile is collected.

**The fix, deliberately the smallest shape** (house rule added to `AGENTS.md`: no rewritten shipped line
where an insertion does the job, and nothing that reads or reshapes a setting the player configured):

* `MOD_DROP_GLOW: = true` (`game_data.gd:6619`) — `false` removes drop glows entirely. Item sprite + beam
  still mark the drop.
* `MOD_DROP_GLOW_MAX: = 8` — the same trick the beam already uses: while 8 glows are alive, no more are
  created. Which 8 is drop order, so a late chest may have no disc; its sprite and (if under the beam cap)
  its beam are still there.
* `main.gd`: `var _drop_glows` (a pruned reference list, exactly like `_drop_beams`) and, inside
  `_drop_marker`, three inserted lines above the shipped ones. **The shipped glow/tween lines are byte
  identical and untouched**, so `patch --merge` on a future dev layer sees an insertion, and there are
  **zero new `lint-allow.txt` rows**.
* New `markers:` line in `mod_probe_cards.txt` (`_probe_cards`, our function), sampled at the throttled
  1/s cadence: `glows=8/8 beams=5 draw_calls=… fps=… pickups=… enemies=…`.

**Not done, on purpose:** no `Vfx._skip()` / `Vfx.quality` coupling (that would make your own
Options > Graphics behave differently because of us), no new `memlog.csv` columns (two rewritten shipped
lines for instrumentation the probe can carry instead), no change to `perf_mode` / `adaptive_gfx`. Two
shipped switches do exist and need no code from us — `Options > Gráficos > Gráficos adaptativos`
(`adaptive_gfx_default()` is **false on desktop**, `game_data.gd:14242`, so it is off unless you turn it
on) and `Modo rendimiento` (`World.set_perf_mode`, `main.gd:21248`, which you already configured).

**Is it really the glows? [HYPOTHESIS, one run from being settled]** — 30-40 glows are ~1 % of the screen
area at that zoom, so this is *node + draw-call + tween* overhead, not fill-rate, and it is one contributor
next to 100 mobs, their shadows and the damage numbers. The `markers:` line answers it: play, and compare
`fps` with `draw_calls` at `glows=8/8` against the same moment with `MOD_DROP_GLOW` flipped to `false`
(`./build.sh --install`, ~30 s). If the frame rate moves with the knob, keep it off; if `draw_calls` stays
high with `glows=0`, the cost is elsewhere and PLAN §2's other suspects are next.
