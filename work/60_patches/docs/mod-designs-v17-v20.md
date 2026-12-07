# §23–§26 — mod designs v17–v20: MVP cards, Morroc spawn, luck ramp, power drops

> Part of `../PATCH_SYSTEM.md` (the index of findings). `§N` references elsewhere in the repo — in
> `*.sh` comments, `effective_*/**/*.gd` mod comments, `mod-*.patch`, `lint-allow.txt`, `PLAN.md` —
> address these sections by number and resolve through that index.
> Sections in this file: §23 mod v17 mvp, §24 mod v18 morroc, §25 mod v19 luck, §26 mod v20 drops.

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

