# AGENTS.md — Midgard Survivors RE

**Skill to load for any RE work here: `godot-re`** (`zskill -a get -i godot-re`) — it carries the
verified command recipes, the quirk table and the prohibitions. This file carries only *this
project's* state. Env docs: `/media/jang/home/PortableApp/re/PROJECT_OVERVIEW.md`.
Architecture + as-built deltas: `ARCHITECTURE_PLAN_portable-rea-re-env.md` (§11 = what actually happened).

```sh
. /media/jang/home/PortableApp/re/activate.sh    # rea / gdre_tools / godot on PATH
/media/jang/home/PortableApp/re/verify.sh --fast  # env health, non-zero on failure
```

## Target (READ-ONLY — never write here, never execute its binary)

`/media/jang/free/MidgardSurvivors/midgard-survivors-midgard-survivors-linux/`

| Fact | Value |
| --- | --- |
| `MidgardSurvivors.pck` | 557 MB, `GDPC` format **4**, `pack_flags=2` (relative names, **not encrypted**, key field zeroed), external (`embedded:false`), 14,383 members, sha256 `a8d0b35b…0328a8b6` |
| Engine | `Godot Engine v4.7.2.stable.official`; project version `0.1.273`; `.gdc` bytecode revision **101** (= GDRE token `4.5.0-stable` / commit `ebc36a7`) |
| Scripts | 131 `.gdc` (+134 `.remap`) → **131 `.gd` recovered, 0 failures** |
| `MidgardSurvivors.x86_64` | stock Godot 4.7.2 export template, stripped, no custom sections, no PCK/integrity/anti-cheat checks, aborts on `--main-pack`/`--path` (`disable_path_overrides=yes`) |
| Live patch layer (`user://patches/`) | `state.json`: base `0.1.273`, **bridge `0.2.11`** (`bridge_0.1.273_to_0.2.11.pck`, 228 MB, 9 966 members, **142 `.gdc`** — the scripts live HERE now), patch `0.2.12` (`patch_0.2.12.pck`, 174 KB, **1 member, 0 scripts**). Packs are unsigned-on-disk; each update **deletes** the pack it replaces, a bridge update deletes the old bridge too, and a failed bridge mount wipes the dir. Downloads travel **encrypted** (`GDEC` + `PATCH_KEY`, `updater.gd _decrypt()`) and are decrypted on disk — §22.1/§22.2 |
| Native libs | `libeosg.linux.template_release.x86_64.so` (one `T`: `eosg_library_init`), `libEOSSDK-Linux-Shipping.so` — Epic EOS GDExtension, **optional by guard** `net_sync.gd:145-153` |

**Verdict so far: no native RE needed.** All balance is client-side const tables; servers do
telemetry/leaderboard/cloud-save/update-manifest only. Consequence: `Rizin/Cutter/Ghidra` stay off
(`env_re 2` if that ever changes).

## State

| Path | Contents |
| --- | --- |
| `work/10_evidence/` | 2 REA inventory bundles (45 MB each) |
| `work/25_scripts/` | scripts-only recovery — the fast place to grep/read GDScript |
| `work/30_recovered/` | full recovered project, 2.0 GB, 26,746 files (the only copy since `40_mod` was deleted 2026-11-19) |
| `work/60_patches/` | **the live patch layer + all mod work.** `PATCH_SYSTEM.md` = findings (§7 balance map, §10 update behaviour, §14 + §19 = migrations, §20 = the scripted pipeline, **§22 = the 0.2.11 bridge split + the manifest rework + mod v16**, **§23 = the card economy + mod v17 MVP odds**, §24 = Morroc spawn, **§25 = the level-up rarity ramp + mod v19, **§26 = the power-drop mix + mod v20**). `SWORD_WINGS_FARM_GUIDE.md` = the tier-`slots` item bug (`ITEM_TIERS[slots]` multiplies every base mod) + the Endless Tower run-clock/chest farming recipe; §11 = the scripted Naght Sieger wings award, the "Mítico" grade and the Emperium altar as a third mint source, §12 = mod v15. `effective_0.2.12/` = **the 180 `.gd` tree the game really runs** (git-tracked source; `effective_0.2.7/`, `effective_0.2.3/`, `effective_0.2.4/` kept as history). `update.sh` = one command after an official patch (`layer_sync.sh` ingest+tag → `layer_diff.sh` report → `mod_apply.sh` re-apply+audit), `build.sh` = compile→pack→verify→install (version **and pack name** from `state.json` via `layer_env.sh`), `lint-allow.txt` = intentionally-replaced shipped lines, `mod-latest.patch` / `mod-0.2.12.patch`, `orig/` = **the only pristine pack backups** (`patch_0.2.3/0.2.4/0.2.5/0.2.7/0.2.12.pck`; the 228 MB bridge is *not* copied — its sha256+size go to the tracked `work/logs/layer-hashes-<ver>.txt`, and `work/logs/layer-manifest-<ver>.tsv` records the mount set) |
| `work/50_roundtrip/` | write-path sandbox; `REPORT.md` = the verified patch recipe; `launch_test/` = ready-to-run fixture |
| `work/logs/` | `pck-files.txt`, `verify.baseline.json`, per-run logs |
| `PROJECT_OVERVIEW.md` (env) · `work/README.md` (dir map) | boot reading |

Key numbers: env 830 MB on nvme; work 2.8 GB on `/media/jang/free` (6.2 GB free after deleting
`40_mod`); `verify.sh` full = 10/10 PASS;
`pi mcp list` → `rea: connected, 255 tools`.

## Next step (in order)

0. **On any official update**: `cd work/60_patches && ./update.sh --deep` (§20 + **§22.5 playbook**) — it ingests
   every pack `state.json` mounts, reports what moved, re-applies the mod and builds; it **stops with exit 3**
   on a conflict instead of shipping one, and **dies** if a mounted pack is missing. Install only after a
   play-test: `./update.sh --skip-sync --install`.

1. **Play-test mod v20 on 0.2.12** *(human — `./play.sh`, no args after `--`; **v17 is what is installed**,
   v20 = v19 + the power-drop mix is built and waiting on this test; v20 also carries the never-play-tested
   v16 port + v18 Morroc knob)*: first the **power-drop mix** (§26) — `user://mod_probe_power.txt` should read
   ≈ 49 % Bubble Gum / 49 % Berserk Potion / 1 % Frozen Rose / 1 % Token of Siegfried; retune the mix at
   `MOD_POWER_W` (`game_data.gd:10604`) or the overall cadence at `MOD_POWER_RATE` (1.0 = one power drop per
   606 kills, as shipped). Then the **level-up rarity ramp** (§25) — at eff_stat(luk) ≥ 42
   (a real LUK 74, so any late-game build) an offer should be **Épica or Legendaria 95 % of the time,
   Legendaria ≈ 1 in 2.1**, Común essentially never (0.01 %) and Rara 1 in 20; `user://mod_probe_choices.txt`
   prints the live blended `weights=[…]` + `luk=`). Watch the side effect: every Legendaria also gives
   **+1 to all stats**, so expect ~240 all-stat points per run (v18: ~50) — if that is too much, move the
   last two rows of `MOD_CHOICE_W_MAX` (`player.gd:28`) to re-split the 94.99 %, then `./build.sh --deep --install`.
   Then the **Satan Morroc rate** (§24) — the omen + boss should now
   appear in ≈7 runs out of 10 on an eligible map (Geffen-region and up, danger ≥ 5; never in Endless Tower,
   one per run) somewhere around 5:00–6:00, and `+5 niveles` on every hero at the kill. Retune
   `MOD_MORROC_SPAWN` at `game_data.gd:10563` (1.43 → 50 %, 2.86 → always), then
   `./build.sh --deep --install`. Then the v17 **MVP-card
   rate** — `user://mod_probe_cards.txt` prints `cards this run: mvp=<n> other=<n>` off the real pickup
   list; 7 → ~17 expected at `MOD_MVP_CARD_MULT 2.4` (`game_data.gd:10553`; retune there, then `./build.sh --deep --install`).
   Then the 0.2.12-specific things: the altar mix (Emperium ≈1 spawn in 5, its
   guard fight → MVP Treasure Box + 1 level), Star Crumb rate with the fused `_hits()` roll + Golden Poring
   source (the devs rewrote that roll in 0.2.4), legendary frequency (**1 in 2 offers** at the top of the
   v19 ramp, §25; was ≈1 in 10), `×1.5` XP against the
   new curve, and the new content the mod deliberately does **not** touch (`rebel`/`thief_arts`/`job_board`/
   `kafra_walk`/`build_card`, world bosses, combos). `./play.sh --probe` (probe files in `user://`), retune the
   `MOD_*` constants → `./build.sh --deep --install`.
2. **Runtime acceptance test of the base-pack write path** *(still pending, needs a human)*:
   `work/50_roundtrip/launch_test/MidgardSurvivorsRT/` → `./MidgardSurvivorsRT.x86_64 -- --disable-updater`.
   Look for ` [RT-TEST]` in a bottom-centre loading tip (`menus.gd:3614`, ~1 tip in 16).
   Deterministic capture: `-- --tips-test /tmp/rt_shots --last`. See `launch_test/RUN.txt`.
3. ~~**Define the change**~~ — **done 2026-11-19**: the balance lives in the patch layer
   (`patch_0.2.3.pck` replaces `game_data.gd` + 57 gameplay scripts, so base-pack edits cannot change
   it). Map = `PATCH_SYSTEM.md` §7, applied mod = §9. Line numbers there, not the 0.1.273 ones above.
4. **Project-setting edits have no GDRE path** (`--pck-version` max = format 2, and
   `project.binary`/ECFG can't be regenerated). If needed, test `godot --headless --export-pack`
   against `30_recovered` (requires authoring `export_presets.cfg` + an import pass; budget disk).
5. Still unproven: `--pck-patch` member-by-member byte equality for the other 14 382 files of the
   base pack; `--embed`, `--key`. **Proven 2026-11-19 for the patch pack**: `decompile(compile(src))`
   differs from `src` only by stripped comments, and `--pck-patch` carried all 120 untouched members
   (`decompile`-level fidelity of GDRE output vs the devs' own bytes remains untested — see §5
   `probe_fidelity/`, 194 B size delta on `game_data.gdc`).

## Run the game (human only — this agent never executes it)

```sh
./play.sh --status              # installed packs, effective version, official vs MODIFIED (sha256)
./play.sh                       # launch WITH the patch layer mounted  -> plays the newest patch
./play.sh --layer game_data.gdc # which pack owns a member (layer shadow audit)
./play.sh --isolate --dry-run   # sandboxed user:// in work/70_play_userdata, mounts work/60_patches/out/*.pck
```

`play.sh` exists because **any argument after `--` disables the updater and both patch mounts**
(`updater.gd _enabled()`), i.e. `-- --disable-updater` / `-- --tips-test …` runs stock 0.1.273 — that
is why the round-trip marker test needs it, and why mod testing must NOT use it. Engine flags before
`--` (passed with `--godot`) are safe.

## House rules

Balance work happens in `work/60_patches/`: edit `effective_<ver>/`, build with GDRE into `out/`, ship
into `user://patches/`. `40_mod` / `30_recovered` are read-only study trees. Version control is **one
repo at the project root**, text-only (GitHub-ready); tags `v<ver>-decompiled` = pristine live builds,
therefore `git diff v0.2.12-decompiled` **is** the mod. Never `git add -f` a `.pck`/`.gdc`. Never run
`rea setup`, `rea update`, `pi mcp add`, or bare `npm install` (skill §6). Recapture
`work/logs/verify.baseline.json` only after a deliberate change. Add a dated entry below whenever a
step completes.

```sh
git log --oneline | head -1                # the v17 commit unless you committed something
git status --porcelain | wc -l             # expect 0 between steps
git diff --stat v0.2.12-decompiled -- work/60_patches/effective_0.2.12   # = the mod
cd work/60_patches && ./update.sh --dry-run      # what the next official patch would do (§22.5)
```

## Log

**2026-11-29 (latest)** — **mod v20: the power-drop mix (built `e92d36207f20de85…`, NOT installed pending the
play-test)** — player: Frozen Rose and Token of Siegfried are negative-value drops (the freeze walks the crowd in
slower = fewer kills; 2.5 s immunity swallows the on-hit procs a tank build stands still to proc). Both to **1 % of
the power drops you pick up**, Bubble Gum + Berserk Potion to 49 % each. Full write-up **§26**. `chance` in
`POWER_DROPS` is a *per-kill* probability, not a share, and only **one** of the three spawn sites reads it: an
elite kill (`main.gd:14642`) and a broken prop (`:14867`) pick the id with `keys().pick_random()` = 25 % each, so
editing the const alone would have left half the drops wrong, and setting it to `0.01` would have made Frozen Rose
28× *more* frequent. All three sites now go through one weighted picker `mod_power_pick()`, with the mix in
`MOD_POWER_W` (percent of drops, sums to 100) and frequency kept separate in `MOD_POWER_RATE` (1.0 = shipped). The
four independent rolls + `break` became one roll over `mod_power_chance()` = `1 - Π(1-chance)` — provably the same
event even through the fused-crowd `any()` (`P(none) = Π(1-any(p)) = (Π(1-p))^fused`), measured identical to 9
decimals at fused 1/2/8/30 in `work/logs/power_mix/` (verbatim extraction, 1 M draws: picker = 48.99/1.00/49.01/1.00
against 49/1/49/1). Per kill: bubble_gum ×1.35, berserk_potion ×2.31, the other two ×0.047 (21× rarer); 1 power drop
per 606 kills, so ~0.17 Frozen Rose per 100k kills instead of 3.5. New probe `user://mod_probe_power.txt` from the
single choke point `_drop_power()`. 6 `lint-allow.txt` rows (the removed `for id` loop + the two `pick_random()`
calls); `mod_apply.sh --check` 0/0/0 with 50 old sites, `build.sh --deep` clean (`main: every source line present in
the bytecode`), shadow audit clean. Untouched: the `chance` values themselves, `POWER_ELITE_CHANCE`, `PROPS[].power`,
`special_mult`, durations/mods/radius, `LEGEND_POWERS`/`SKILL_POWERS`, `debug_menu`.

**2026-11-29** — **mod v19: the level-up rarity ramp (built `f3968144486ad448…`, NOT installed pending
the play-test)** — player: v4's `[52,27,15,6]` is still too mild; want Común 0.01 % and Rara 5 % *once luck has
climbed to 42*, the rest to Épica + Legendaria. Full write-up **§25**. The shipped luck term could never do
it: `minf(w[0] - 20.0, CHOICE_LUK_SHIFT 1.2 * eff_stat("luk"))` floors Común at 20.0 weight (16.8 %), rescales
the other rows by the literal `30.0` so the **total weight is not preserved**, and with our weights saturates at
luck 26.7. So those 4 shipped lines are replaced (new `lint-allow.txt` rows, left in the source as a comment)
and luck now ramps the **profile**: `lerpf(MOD_CHOICE_W, MOD_CHOICE_W_MAX, clampf(luk/42, 0, 1))` with
`MOD_CHOICE_W_MAX = [0.01, 5.0, 47.495, 47.495]` — read straight as percentages, they sum to 100 and the roll is
`w/Σw`; even Epic:Legendary split per the ask, retune by moving the last two rows. `42.0` is in `eff_stat`
units = the shipped ceiling `(70-20)/1.2 = 41.7` = a **real LUK 74** (`_capped` charges `OVERSTAT_EFF 0.5` past
`MAX_STAT 10`). Measured with the real function body + the shipped prefix-sum roll, 200 k rolls per luck
(`work/logs/choice_odds_v19/`, verbatim extraction by `mk_probe.py`): target cell exact — 0.0100 / 5.00 /
47.495 / 47.495, i.e. **1 Legendaria every 2.11 offers** and v19 ≥ v18 on the top two tiers at every luck.
Probe `mod_probe_choices.txt` now prints the *blended* weights + the luck (`weights=[0.01, 5.0, 47.495, 47.495]
luk=70.5`), because `MOD_CHOICE_W` alone no longer describes an offer. Flagged for the play-test: every
Legendaria also carries the shipped `all_stats: 1` (`player.gd:6342`), so ~240 all-stat points per run instead
of ~50 — that is the dominant power effect. `mod_apply.sh --check` 0/0/0, 50 old sites (the 51st was the probe
line, which no longer mentions `MOD_CHOICE_W`) + 4 `new?` sites all in `_roll_rarity()`; `build.sh --deep`
clean, `player: every source line present in the bytecode`; shadow audit clean.

**2026-11-27** — **mod v18: Satan Morroc spawn chance (built `e76c6c75432c6870…`, NOT installed pending the
play-test)** — player asked how the +5-levels MVP is rolled. Full path written up as **§24**: it is
`MorrocEvent`, not `game_data` spawn tables — one fixed `randf() < MORROC.chance 0.35` per run
(`morroc_event.gd:235`, called from `start_run`), then a 300–360 s window, a **hard deadline** at stage-MVP
minus 120 s, a 5 s retry against `_can_start()` (raid/boss/**elite**/golden poring/quest/downed) and an
open-arena search (radius 15, fallback 10). Not hell-scaled, not pity-driven, sticky across save/resume.
Measured the arena term off the shipped `.gat` grids: 98 % on open fields but 46 % in Mjolnir Dead Pit /
61 % Cursed Abbey ⇒ **16–35 % per run**, and **0 %** in any region whose `min_danger < 5` (Prontera, Payon,
Alberta and — ironically — **Morroc**: Pyramid/Ant Hell) at default difficulty. One knob
`MOD_MORROC_SPAWN 2.0` at the only two read sites (`:235` normal, `:281` endless re-roll) ⇒ 35 → 70 % per
run, endless 1/500 s → 1/410 s. 2 line rewrites (+2 `lint-allow.txt` rows), const is pure insertion,
`mod_apply.sh --check` 0/0/0 with 51 old sites + 2 new ones in the right functions, `build.sh --deep` clean.
Deliberately untouched: the `danger ≥ 5` gate, the one-per-run limit, the arena radius (smaller arena = a
worse fight).

**2026-11-26** — **mod v17: MVP-card-only odds (built + installed `77100149e20fbc9f…`)** —
play-test report: ~7 MVP cards per run at Hell 15 / Oath 40, wanted ≥ double, nothing else touched. One
knob `MOD_MVP_CARD_MULT 2.4` (§23). Three findings: a boss MVP card is **not** difficulty-scaled
(`main.gd:12843` computes `× danger_cards()`, `:12852` overwrites the whole value with `MVP_CARD_CHANCE`, so
Hell 1 and Hell 15 are both 28.5 %); in hell the kill's card is re-rolled out of a stage pool that excludes
MVP mobs (`_stage_cards:5663`), so the gate is the **final card id** (`is_mvp_card`, 26 ids) and not the mob
kind, otherwise the boost would land on stage cards; and neither pity path can hand out an MVP card
(`BOSS_CARD_PITY` skips MVPs, `MVP_SUMMON_CARD_PITY` arms only for the raid *adds* — measured 0 MVP cards in
all 25 `RAIDS` pools), so `_fight_card` and both pities stay as shipped. Applied at the only two sites that
use `MVP_CARD_CHANCE`: `main.gd:12894` and `hell_late.gd:342` → per MVP kill 0.285 → 0.684, per shadow
0.071 → 0.171, i.e. expected 7 → 16.8/run (a hair less in practice: pride ×2 / Bubble Gum ×2 then saturate at
1.0, which makes those kills guaranteed cards). New probe `user://mod_probe_cards.txt` counts real pickups per
run off `run_cards`. Pure insertion at all three sites (`lint-allow.txt` unchanged), format strings exercised
under headless 4.7.2 (`work/logs/mvp_cards/`), `mod_apply.sh --check` = 0/0/0 with 51 old knob sites intact,
`build.sh --deep` clean. v17 also carries the never-play-tested v16 port — the play-test covers both.

**2026-11-25 (latest)** — **Official update 0.2.7 -> 0.2.12 handled: the layer model changed, the pipeline was
rebuilt around it, mod re-applied as v16 (built `55ab9e01a28f29c0…`, NOT installed pending play-test)** —
the update is **bridge `0.2.11` (228 MB, 9 966 members, 142 `.gdc` = every script) + patch `0.2.12` (174 KB,
1 `.ctex` member, 0 scripts)**, and `state.json` grew a nested `bridge` key. Full write-up **§22**.
Pipeline (`1bce631`, `82e1a02` + review fixes): `layer_env.sh` now derives a **layer manifest** from
state.json (`layer_state` via jq with an awk fallback, `layer_manifest`, `layer_listings`, kind-aware
`layer_src_dir`/`layer_raw_dir`, `vcmp`, fixed `layer_ver`/`layer_prev`); `layer_sync.sh` ingests **every**
mounted pack in mount order, dies on a partial mount set, keeps the patch pack in `orig/` always (it is
`build.sh`'s base) but records the bridge by sha256 only, and writes the tracked provenance pair
`work/logs/layer-manifest-<ver>.tsv` + `layer-hashes-<ver>.txt`; `build.sh` gained a **shadow audit** (every
shipped `.gdc` must shadow a member of base/bridge/patch — fail closed); `play.sh` reads the same manifest
(no more hardcoded bridge name/sha/listing). Ingest: 142/142 decompiled, 0 failures -> `effective_0.2.12`
(180 `.gd`), tag `v0.2.12-decompiled`. Dev churn 0.2.7 -> 0.2.12: 65 scripts changed (`game_data` 1 381,
`main` 1 564, `player` 681 lines), 5 new (`rebel`/`thief_arts`/`job_board`/`kafra_walk`/`build_card`), 0 gone,
every const the mod reads unchanged. `mod-latest.patch` merged with **1 conflict** — 0.2.11 turned
`GACHA.dupe_coins` into a per-rarity refund dict (+ `gacha_refund()`), so the gacha-odds hunk lost its context
line: kept the dev's dict, moved only the odds. v16 = pure port: **51/51 knob sites in the same function, the
set of added code lines identical to v15 (276)**, `MOD_TAG` -> `mod-v16 on 0.2.12`. Also **v15 play-test
data is in**: `gap=8.9 floors`, emperium 39/69 events (56.5 %) and 688 mechanics hits / 102 capped / worst
0.50 x max_hp — the v15 cadence hook and the cap both behave exactly as designed.

**2026-11-23** — **mod v15: Emperium in both places (built `e9e9d9c422cd1297…`, installed and play-tested — see the 2026-11-25 entry)** —
three player findings verified in code and written up as guide §11: (a) the floor-100 Naght Sieger **does** hand out Sword Wings —
not from the 5-roll `treasure` chest (that one still cannot) but from the scripted `_award_tower_wings` 1.6 s later
(`main.gd:12147-12151`, `:12243-12265`), `slots 0` = **+30 %**, once per class forever (`_wings_due` `:12234`); (b) wings are shown as
**"Mítico"** — a UI grade above Único/Legendario keyed on the `wings` flag (`menus.gd:10134-10142`), there is no `mythic` data field, and the real reason
autosell misses it is auto-equip before the sell gate: a second tier-3 pair with the wings slot filled **is** sold by "Moradas" (`equipment.gd:1169`, `:1281-1283`)
— so unchecking it is mandatory for the farm; (c) the Emperium **altar** (`ALTARS["emperium"]`, `game_data.gd:8814`) is the channel-on-it Emperium
(2 s hold, `EMPERIUM_GUARDS` 5 elites) and its "Treasure Box del MVP" is a 3-roll **bonus-2** chest (`altars.gd:796`), i.e. a normal-pool
mint of the +60 % pair. Two balance changes: `MOD_ALTAR_W` emperium **0.8 → 6.0** (3.3 % → 20.4 % of altar spawns, reward pool 91.9 %,
measured 200 k rolls `work/logs/altar_odds/odds_0.2.7_v15.txt`) and new **`MOD_EMP_EVERY 9`** — a hard ceiling on the tower trial spacing,
because weights alone are capped by the `floor % 10 == 5` gate + pick()'s no-repeat rule (v14 = 24.4 floors). Hook in `tower_run.gd:576` asks
`emp_due(floor)` on **every** floor; MVP floors are dodged by firing one floor **early** (firing late locks the phase → flat 10.00). Measured 2 M floors of the
real gate + real pick() (`work/logs/emp_cadence/`, now git-tracked): **shipped 59.9 → v14 24.4 → v15 8.89 floors/trial** (median 9, worst 9), and the other
five events recover (1.18 → 1.75 per 100 floors). Probe line gained `gap=<x> floors`. `MOD_TAG` v14 → v15; 3 `lint-allow.txt` rows (2 rewritten shipped
lines in `tower_run.gd` + the superseded tag string). `./mod_apply.sh --check --build --deep` = exit 0, 0/0/0.

**2026-11-23** — **mod v14: Emperium event odds (built `6122aba72cdd3933…`, superseded by v15)** —
player hit a bug-made `slots=3` Sword Wings (+60% = `ITEM_TIERS[slots].mult` × base mods); full forensic write-up
in `work/60_patches/SWORD_WINGS_FARM_GUIDE.md` (§1-9: the `roll_item` bug, why auto-sell missed it, the run-clock
math, tower chest sources, per-class odds, the idle-the-clock farm). §10 = this release: 4 new knobs in
`core/tower_events.gd` — `MOD_EVENT_W {emperium:9}` (pick() → `_event_pick`: 20% → 69.2% per event floor,
16.7% → 40.9% long run = one per ~24 floors), `MOD_EMP_GROW 1.4` + `MOD_EMP_TIME 15` (check gate was
0.7/1.19/2.02/3.44/**5.85**× own avg DPS in 10 s → now 0.47/0.65/0.91/1.28/**1.79**×) and `MOD_EMP_PRIZES
[5,7,9,12,16]` → P(wings)/chest 5.4% → 25.5%. One shipped line rewritten (`return str(pool.pick_random())`),
2 `lint-allow.txt` rows, `MOD_TAG` v13 → v14 in `player.gd:29` + `enemy.gd:218`. Probe `user://mod_probe_events.txt`.
`./mod_apply.sh --check --build --deep` = exit 0, 0/0/0.

**2026-11-22 ** — **Documented the "+60 % Sword Wings" case → `work/60_patches/SWORD_WINGS_FARM_GUIDE.md`.**
Player-reported 2×-mods wings (dmg/hp 0.3→0.6, aspd/haste 0.2→0.4, move 0.1→0.2) is *not* a second item:
there is exactly one `slot: wings` def (`sword_wings`, `game_data.gd:7258`) and `_base_mods`
multiplies every mod by `ITEM_TIERS[it.slots].mult` (`equipment.gd:596`, mults 1.0/1.3/1.6/**2.0**).
Root cause = loot-pool bug, live and unfixed 0.1.273→0.2.7: `roll_item`'s pool filter excludes only
`legendary`/`face`/`rank > max_rank` (not `wings`/`bound`) and `if bonus > 0: n = maxi(n,
CHEST_MIN_SLOTS=3)` makes the chest-bonus param double as the tier index (`equipment.gd:712-761`), plus it
attaches a purple `trait` that `can_trait()` would refuse — the fingerprint on the tooltip. Gate:
`max_rank = 1 + int(run_time/180) + bonus >= 99` ⇒ **17 100–17 640 game-seconds in ONE run** (clock is
per-run, `time = 0.0` in `start_run` `main.gd:1374`; tower entry calls `start_run` ⇒ **unbankable outside
the climb**, tower runs are never save/resumed `run_save.gd:66-69`), and only `bonus >= 1/2/3` chests can
carry it — the Naght Sieger `treasure` chest cannot (forced legendary branch → `make(pick, 0)`). It survived
the player's *autosell_purple* only because `receive()` equips before the sell gate (`equipment.gd:1151-1169`).
Guide contains the idle-the-clock exploit (no idle timer/AFK kick/difficulty ramp; menus + window-minimise DO
stop it; ×2 = 2 h 25 m real), per-class odds (1.5–2.5 %/roll), and a v13 knob sketch (lower `rank 99→6` +
`MOD_ITEM_W` appended at `equipment.gd:726`). **No code or pack changed.**

**2026-11-21** — **Update pipeline scripted (§20)**: `work/60_patches/{update,layer_sync,layer_diff,mod_apply}.sh`
+ `layer_env.sh`, git-tracked. `./update.sh --deep` now does ingest→report→re-apply→build; guards for GDEC
(encrypted) packs, unknown bytecode rev, re-ingest, already-modded tree; `mod_apply.sh` audits that every
`MOD_` knob landed in the same function as in the previous layer (exit 3 = hand resolution needed). Verified
by re-applying onto a scratch copy of `v0.2.7-decompiled`: 0 conflicts / 0 moved sites / 0 lint gaps, tree
byte-identical to the one the installed pack came from. Trees also cleaned of stray `.gdc`/`.gd.uid`.

**2026-11-21** — **Official update 0.2.4 → 0.2.7 handled (mod reinstalled as v12, pack
`c632e8c42475eca2…`)** — second live run of the §10/§14 recipe, full write-up §19. Updater deleted our
modded pack again; decompiled 101/101 scripts of `patch_0.2.7.pck` (rev 101, unchanged) →
`effective_0.2.7/` (175 `.gd`, 4 new: `wb_portal`/`world_boss`/`world_chat`/`harmony_view`), tagged
`v0.2.7-decompiled`; `mod-latest.patch` applied with **1 conflict** — the dev rewrote the Star Crumb roll to
`_hits(star_crumb_chance(e) * drop, fused)` (fused crowds roll per monster) and added a 4th crumb source
`GOLD_PORING_CRUMB 0.05`, so `MOD_CRUMB_MULT` now sits at both sites. `--deep` round-trip: every source line
present in the bytecode, all 11. Also found: `orig/patch_0.2.5.pck` is an **encrypted download** (`GDEC`,
`updater.gd _decrypt`/`PATCH_KEY`), not a format change — copy packs from `user://patches` only after a mount.
Dev nerfed `KARMA_UNIQUE_CHANCE 0.06 → 0.017`; new content = world bosses (`WB_*` + 6 chest grades),
combo system, 3 maps (§19.3).

**2026-11-21** — **mod v11: altar odds** (built `f1fc44fa1aedba9b…`, superseded by the 0.2.7 port). Random altars are
one weighted roll in `core/altars.gd spawn():240-252` over the 8 ids without `npc`/`karma`; Baldur/Hel are a
separate 50/50 karma spawn (`karma.gd:167`), so they needed their own knob. `MOD_ALTAR_W` (override map read
at the two `get("w", 1.0)` lines) 6.0 for odin/thor/loki/yggdrasil (24.2 % each) vs 0.2 for
freyja/niflheim/valkyrie/emperium (0.8 % each) → useful altars 45.2 % → 96.8 % of spawns; Baldur : Hel
50/50 → 75/25. Measured 200 k rolls of the real loop + real consts (`work/logs/altar_odds/`), documented
§18. game_data.gd is pure insertion; 3 rewritten lines in `lint-allow.txt`; MOD_TAG → v11.

**2026-11-20 (latest)** — **mod v8** (pack `41fa493c…`): Star Potential. `MOD_CRUMB_MULT 2.5` at the single
crumb roll site (`main.gd:11685`, MVP/Hel/hell scale together, Hell-10 gate kept) and the tier odds
`MOD_POT_UP [0.30,0.18]` / `MOD_POT_SAME 0.7` / `MOD_POT_PERFECT 0.3` in `Potential.roll`
(`core/potential.gd:124`). Measured with the real `roll()` under Godot: rerolls Raro→Legendario
35.7 → 10.1, 3-of-3 legendary lines 4.2 % → 47.9 %, so a 3-lock grind costs ~101 crumbs instead of ~357
under the **shipped** prices (1/4/7/10 per roll) — reroll *prices* deliberately left alone (maintenance;
v7 had changed them, reverted). Mod is now 7 files, +214/−10, 10 replaced shipped lines in `lint-allow.txt`.

**2026-11-20 (latest)** — **Official update 0.2.3 → 0.2.4 handled; mod reinstalled as v6**
(pack `bfc81d3a…`, 168 members). The updater deleted our modded `patch_0.2.3.pck` *and* wiped
`patches2/`, so pristine packs now live only in `work/60_patches/orig/`. Decompiled the new layer
(87 scripts, `--decompile --bytecode=4.5.0-stable`, 0 failures) → `effective_0.2.4/` (171 `.gd`, 4 new:
`souls`/`soul_icon`/`perf_watch`/`bestiary`), tagged `v0.2.4-decompiled`; `mod-latest.patch` re-applied
with **0 conflicts** (dev rewrote `player.gd` 291 lines, `tower_run.gd` 51, `tower_events.gd` 4;
`enemy.gd`/`tower_traps.gd` untouched; 104 of 167 scripts unchanged). Added **`MOD_XP_MULT = 1.5`**
after proving XP is untouched by our nerfs: run XP enters only via `Player.add_xp`, per-kill XP =
`def.xp × norm.z × danger_xp(danger)` (`main.gd:5449`) with no HP/time term, and the summary's
`Class EXP` is `roundi(xp_gained)` — the 443-vs-401 comparison was pure curve concavity (both runs
≈14.6k XP/s; our rate for their 1725 s ⇒ level 402). `build.sh`/`play.sh` now derive the version from
`state.json` (`MOD_VER` overrides). New in 0.2.4 for later: `soul` equip slot, `MOB_HIT_*`/`HIT_RESIST_VIT`,
`FOCUS_*`, `HARMONY_*`, `GRADE_PITY`, gacha `epic_pity`, `OATH_CURSE_MAX` raised to `[0.4, 0.6]`,
`CROWD_FUSE_MAX = 30`.

**2026-11-20** — mod v2-v5 (all on 0.2.3, all installed then superseded by the update): global
**Mechanics damage cap** in `Player.take_damage` (`MOD_MECH_PCT_CAP 0.15` — the "Mechanics" row is every
`pierce && from == null` hit, incl. hell rain/meteors, several of which bypass `hell_hazard`); probes
rewritten to print real values (v2 shipped a literal `%.1f` because the placeholder sat inside a `const`
string — the values are now built at the print site and every format string was exercised under headless
Godot first); **level-up rarity** `MOD_CHOICE_W=[52,27,15,6]` (Legendaria 0.97 % → 6.00 % at luck 0,
2.56 % → 10.24 % at the luck ceiling — measured by replaying the extracted `_roll_rarity` 200 k× per row);
**tower wheel** re-weighted (`MOD_WHEEL_W`: each curse 8.4 % → 0.39 %, `super` 3.15 % → 28.0 %; per event
any-curse 80.7 % → 6.1 %, any-super 12.0 % → 73.2 %). Tooling: `--deep` round-trip check, `lint-allow.txt`
gate (caught a truncated-match edit), combined flags, `build.sh` version-parameterised.

**2026-11-19 (latest)** — **mod v1 built + installed** into `user://patches/patch_0.2.3.pck`
(sha `954f68c592f08da0…`, official `680b5dfd…` kept pristine in `work/60_patches/orig/`):
`MOD_TOWER_FLOOR_CAP 90` (tower HP ≤ ×189 instead of ×5.4e6 at floor 267), `MOD_TIME_SCALE_CAP 3`
(excess round-clock factor divided out, danger/hell kept), hazards capped to 10 % max HP / 4 s / 2
concurrent. Added `work/60_patches/build.sh` (git-diff-driven compile → pack → member-hash verify →
install/restore) and `mod-v1.patch`. Deleted `work/40_mod` (2.0 GB duplicate, 6.2 GB free now).
Documented update behaviour: every official update path deletes our pack — re-apply with
`patch -p4 --merge`, which was tested to stay silent over developer drift and to conflict loudly.

**2026-11-19 (later)** — Repo/launcher restructure: deleted `work/40_mod/.git` (813 MB; its content
is byte-identical to `30_recovered`, 60-file md5 sample, so the git history tracked a 2 GB duplicate).
`git init` at the **project root** with a default-deny `.gitignore`: 177 files / 5.6 MB tracked
(notes + `play.sh` + the decompiled 0.2.3 source), commit `eff3d98`, tag `v0.2.3-decompiled`.
Added `play.sh` (launch with patches / status / sha256 verify / layer-shadow query / isolated
`user://` sandbox).

**2026-11-19** — Reverse-engineered the live patch layer (`work/60_patches/PATCH_SYSTEM.md`).
`bridge_0.1.273_to_0.2.0.pck` (8 452 members) + `patch_0.2.3.pck` (123 members, incl.
`game_data.gdc`) are **plaintext GDPC v4**, mounted base→bridge→patch (`load_resource_pack` = last
mounted wins, proven in `work/logs/packorder/`); **no hash check on the on-disk packs** — only on
downloads (`updater.gd:378`). 58 + 117 pack scripts decompiled → `effective_0.2.3/`. No pck/asset
anti-tamper (only a runtime HP seal for trainers). Recommended route: **patch the patch**.
Verified too: `--pck-patch` can ADD members that no layer ships (probe `res://brand_new.txt`), which
is how a `tower_traps.gdc` override reaches the top layer.

**After any delegated task that touches `work/`:**

```sh
git log --oneline | head -1                    # unchanged unless the child committed (they must not)
git status --porcelain | wc -l                 # expect 0
git diff --stat v0.2.12-decompiled -- work/60_patches/effective_0.2.12 | tail -1   # the mod, +/- only
```
