# PLAN — Midgard Survivors RE

The ordered todo list. Completed steps do not belong here — they go to `CHANGELOG.md` (dated entry) and, if they
taught something, to `work/60_patches/PATCH_SYSTEM.md` as a new §. Procedure lives in `AGENTS.md`.

## 1. Play-test mod v22 on 0.3.0 *(human — `./play.sh`, no args after `--`)*

Built (`work/60_patches/out/patch_0.3.0.pck`, sha `6d29644d70a31438…`), **not installed** — the live layer is the
official `0.3.0` right now, so the game plays stock. v22 = v21 + the Sword Wings rework (§28), and v21 is the port
of v20 onto 0.3.0, so this one build carries **five releases of untested change**: v18 (Morroc), v19 (rarity ramp,
then hand-retuned), v20 (power-drop mix), the 0.3.0 port and v22 (wings). Read the probes after one run
(`./play.sh --probe`), then `./build.sh --deep --install`. The wings half has **no probe** — check it in the UI
(Kafra *Equipo inicial*, the Valkyria screen, the warehouse sell) and re-run `wings_test/run.sh` after any edit.

| Check | Expected | Retune at |
| --- | --- | --- |
| **power-drop mix** (§26) | `user://mod_probe_power.txt` ≈ 49 % Bubble Gum / 49 % Berserk Potion / 1 % Frozen Rose / 1 % Token of Siegfried; ~1 power drop per 606 kills | mix `MOD_POWER_W` (`game_data.gd:13487`), cadence `MOD_POWER_RATE` (`:13493`, 1.0 = as shipped) |
| **level-up rarity ramp** (§25, top row since hand-tuned to `[0.01, 20, 47.495, 32.495]`) | `mod_probe_choices.txt` must read `weights=[0.01, 20.0, 47.495, 32.495] luk=…` at the luck ceiling: Común 0.01 %, Rara 20 %, Épica 47.5 %, **Legendaria 32.5 % ≈ 1 offer in 3.1**; Común/Rara still near-shipped at low luck | `MOD_CHOICE_W_MAX` (`player.gd:28`), ramp length `MOD_CHOICE_LUK_MAX` (`:27`, 42 eff_stat = real LUK 74) |
| side effect of the ramp | every Legendaria also gives `all_stats: 1` (`player.gd`), so expect **~240 all-stat points per run** (v18: ~50) — the dominant power effect | split Épica/Legendaria in the last two rows above |
| **Satan Morroc** (§24) | omen + boss in ≈7 of 10 eligible runs (Geffen-region and up, danger ≥ 5, never Endless Tower, one per run) around 5:00–6:00, then `+5 niveles` | `MOD_MORROC_SPAWN` (`game_data.gd:13446`): 1.43 → 50 %, 2.86 → always |
| **MVP cards** (§23) | `mod_probe_cards.txt` counts real pickups: expected ~17/run at `2.4` (was ~7); note the 0.3.0 side effect — during a featured/horde window the roll saturates at 1.0 (§27.1c) | `MOD_MVP_CARD_MULT` (`game_data.gd:13436`) |
| **altar mix** (§27.3) | useful altars 86 % of spawns (Emperium ≈1 in 5); new gods `freyr`/`ullr` appear at their shipped weight on purpose; `eir`/`skadi`/`vidarr` need Temple tier 3/3/5 | `MOD_ALTAR_W` (`game_data.gd:11950`) — read inside `Temple.weight()` since 0.3.0 |
| **Star Crumb** | at `MOD_CRUMB_MULT 1.25` (hand-retuned down from 2.5) crumbs should be ≈+25 % over shipped, incl. the Golden Poring source | `main.gd:298` |
| **Sword Wings (§28, guide §13)** | Thief can equip the `slots 3` / awakened pair of another class; assigning it in the Kafra moves the class's whole `+N` onto it and leaves the old pair `+0 · Sin equipar`; `Plumas de Valkyria` count does not change across the swap; the retired pair sells in the warehouse (a `+10` one needs right-click *Desbloquear* first); the wings hint text under the ladder reads "Cualquier clase puede llevarlas…" | `MOD_WINGS_FREE/_TRANSFER/_SELL/_REAWARD` in `game_data.gd` above `WING_REFINE_MAX` |
| side effect to watch | the shipped `wings_of_class()` is also what gated the **wings slot**: every class now shows a wings slot as soon as one pair exists anywhere, and «Auto» in the Equipo inicial skips pairs another class wears (it will not steal) | guide §13.1 |
| caps still holding | `mod_probe_enemy.txt` clock cap, `mod_probe_traps.txt`, `mod_probe_player.txt` mechanics cap ≤ 15 % max HP | §9/§12 tables in `PATCH_SYSTEM.md` |
| untouched by design | the 0.3.0 additions: Temple (donate/tier/prayer/constancy pity), boss rush, horde arcade (incl. its `_mvp_card()` reward), Einherjar hall, druid, sniper, metronome, `pacts2`, town/chat/`build_manager` UI, and the older `rebel`/`thief_arts`/`job_board`/`kafra_walk`/`build_card`, world bosses, combos | — |

If a probe file is missing, the mod is not mounted (that is what `--status` and `--layer game_data.gdc` are for).

## 2. Runtime acceptance test of the base-pack write path *(still pending, needs a human)*

`work/50_roundtrip/launch_test/MidgardSurvivorsRT/` → `./MidgardSurvivorsRT.x86_64 -- --disable-updater`.
Look for `[RT-TEST]` in a bottom-centre loading tip (`menus.gd:3614`, ~1 tip in 16). Deterministic capture:
`-- --tips-test /tmp/rt_shots --last`. See `launch_test/RUN.txt`.

## 3. Known gaps / never-needed-yet

1. **Project-setting edits have no GDRE path** (`--pck-version` max = format 2, and `project.binary`/ECFG cannot be
   regenerated). If ever needed: `godot --headless --export-pack` against `30_recovered` (needs authored
   `export_presets.cfg` + an import pass; budget disk).
2. **Unproven**: `--pck-patch` member-by-member byte equality for the other base-pack members; `--embed`; `--key`.
   Proven for the patch pack: `decompile(compile(src))` differs from `src` only by stripped comments, and all
   untouched members carry over (§5 `probe_fidelity/`).
3. **Bridge is not archived** — 228 MB on a 5.5 GB-free volume, so `orig/` records sha256 + the tagged decompile
   instead. If the devs ever retire the bridge line and ship a fresh base, our ingest path for it is
   `layer_sync.sh --pack <file>` (kind+version come from the file name).
4. **0.3.0 has balance we have not mapped**: Temple rewards (prayer kinds, `TEMPLE_TIERS` costs up to 25 B zeny +
   10 uniques), boss rush and horde arcade payouts. No knob requested yet — if one is ever wanted, the map starts
   at `GameData.TEMPLE_*` / `core/temple.gd` and `core/horde_arcade.gd`.

## 4. Hygiene (do these continuously, they are the reason the docs stay readable)

* New finding → a § in `PATCH_SYSTEM.md`; new event → a dated line in `CHANGELOG.md`; new intent → a bullet here.
  `AGENTS.md` only ever holds procedure.
* After a delegated task that touches `work/`: `git status --porcelain | wc -l` must be 0 and
  `git diff --stat v<ver>-decompiled -- work/60_patches/effective_<ver> | tail -1` must be the whole mod.
* Between releases: `git log --oneline | head -1` and `./play.sh --status` should agree on what is installed.
