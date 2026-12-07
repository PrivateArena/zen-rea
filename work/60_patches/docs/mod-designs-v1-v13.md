# §9–§21 — mod designs v1–v13: tower caps, mechanics cap, level-up rarity, tower wheel, star potential, refining, altar odds, gacha odds

> Part of `../PATCH_SYSTEM.md` (the index of findings). `§N` references elsewhere in the repo — in
> `*.sh` comments, `effective_*/**/*.gd` mod comments, `mod-*.patch`, `lint-allow.txt`, `PLAN.md` —
> address these sections by number and resolve through that index.
> Sections in this file: §9 mod v1 tower, §11 mod v2 mechanics, §12 mod v4 rarity, §13 mod v5 wheel, §15 mod v8 star, §16 mod v9 refining, §17 mod v10 stats, §18 mod v11 altar, §21 mod v13 gacha.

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

