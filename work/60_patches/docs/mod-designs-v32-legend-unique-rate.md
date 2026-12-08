# §38 — mod v32 — the legendary base rate, the 0.3.0 set-gate that ate a third of them, and the Unique coin faucet

> Part of `../PATCH_SYSTEM.md` (the index of findings). `§N` references elsewhere in the repo — in
> `*.sh` comments, `effective_*/**/*.gd` mod comments, `mod-*.patch`, `lint-allow.txt`, `PLAN.md` —
> address these sections by number and resolve through that index.
> Sections in this file: §38 mod v32 legendary + unique base rate.
> Line numbers are in `../effective_0.3.4.1/` **as it stands after this mod**; `pristine :N` =
> `v0.3.4.1-decompiled`.

## 38. mod v32 — ×4 on the base legendary rate and ×4 on the Unique rate (installed `b354ca450df12af9…`)

**Report (the player's words):** "recently I feel like the game reduced the drop rate of legendary gears …
back then there were runs that I got 50-100+ legendary, now it feels a bit off", then a measured pair of
numbers — a 40:06 Mjolnir Dead Pit · Hell 15 · Hard · Frenzy ×2 · Stalker clear carrying **Legendary (21)**,
against about **7 pieces per 10 min** now.
Then the mechanism the player himself put his finger on: "before, picking up Altar of Loki +2% legendary,
now it's +0.5%, and they added many other altars, so the chance of getting Loki is lower, thus we couldn't
stack it".
The ask that shipped: **"only increase the base rate of legendary and unique gears, leave the altar alone to
keep changes minimal"** — because uniques sell for `LEGEND_COINS.unique` = 3 coins (§38.5) and Altair's Star
Smith level 5 costs 3000 of them.

### 38.1 What the developer did *not* change: the rate consts

Checked in every pristine layer we hold a tag for, `git show v<ver>-decompiled:…/autoload/game_data.gd`:

| const | 0.2.3 | 0.2.12 | 0.3.0 | 0.3.4 | 0.3.4.1 |
| --- | --- | --- | --- | --- | --- |
| `LEGENDARY_CHANCE` | 0.0075 | 0.0075 | 0.0075 | 0.0075 | 0.0075 |
| `ELITE_LEGENDARY_CHANCE` | 0.0008 | 0.0008 | 0.0008 | 0.0008 | 0.0008 |
| `LEGENDARY_MIN_TIME` | 200.0 | 200.0 | 200.0 | 200.0 | 200.0 |
| `LEGENDARY_WEAPON_SHARE` | 0.3 | 0.3 | 0.3 | 0.3 | 0.3 |
| `LEGENDARY_REDIRECT` | — | — | **0.3 (new)** | 0.3 | 0.3 |
| `HELL_LEGEND_EACH` / `HELL_LEGEND_STEP` | 0.0008 / 0.0008 | same | same | same | same |
| `ALTARS.loki.mods.legend` | 0.005 | 0.005 | 0.005 | 0.005 | 0.005 |

So no headliner was retuned.
Two real changes moved the outcome anyway, and both arrived in **0.3.0**.

### 38.2 The shipped nerf: the set-gate in `roll_item()` (0.3.0)

`Equipment.roll_item()` decides the legendary, then picks it.
The pick is split in two pools (`equipment.gd:849`, pristine `:835`):

```gdscript
var from_own: = not (weapons.is_empty() and shields.is_empty()) and (others.is_empty() or randf() < GameData.LEGENDARY_WEAPON_SHARE)
```

`LEGENDARY_WEAPON_SHARE = 0.3` → **30 %** of legendary wins come from the own-class pool (weapons + your
class's `lg_skill` gear), **70 %** from the general pool `others` (helm/armor/shield/boots/accessory).
Then, new in 0.3.0 (`equipment.gd:861`, pristine `:847`, no equivalent in 0.2.12):

```gdscript
if not from_own and not map_sets.is_empty() and lset != "" and not map_sets.has(lset) and chest_legend <= 0.0 and randf() >= legend_redirect:
	lid = ""
```

Read it as a coin flip that is weighted against you: a general-pool legendary whose set is **not** whitelisted
for the current map is **discarded** with probability `1 - LEGENDARY_REDIRECT` = **0.7**, and only with
probability 0.3 is it rerouted to a set that *is* on the map.
`Equipment.map_sets` is filled at `main.gd:2103` (pristine `:2086`) from `GameData.stage_sets(stage_id)` on any
ordinary map
(empty only in training / festival / Endless Tower / a stage-vs-map mismatch), and `STAGE_SETS` whitelists
**1-2 sets out of 15** per stage.

The size of that hole, counted out of the live tables (not simulated — a text pass over `ITEMS` / `SETS` /
`STAGE_SETS`):

| quantity | value |
| --- | --- |
| `legendary: true` items in `ITEMS` | 281 (77 soul / 58 own-pool / **86 general pool**) |
| `SETS` entries | 25, of which **15** carry a `"more"` list — `legend_set_of()` (`game_data.gd:17073-17079`) only maps *those* |
| general-pool legendaries that are set pieces | **60 / 86 = 69.8 %** |
| … whose set is off-map on a typical stage (`STAGE_SETS` lists 1-2 of 15) | **56 / 86 = 65.1 %** (60.5 % on the six two-set maps: `turtle`, `orc_dun`, `mjolnir`, `clock_tower`, `nameless`, `abbey`, `thor`) |

Chain it: 65.1 % of general-pool wins are off-map × 70 % discarded = **45.6 % of general-pool wins lost**, ×
70 % of wins that come from the general pool = **≈ 32 % of every legendary a normal map produces is thrown
away before it hits the floor.**
That is the regression, and it is worth ~1/3 of the legendary count on exactly the maps the player farms.
The tail is worse than the arithmetic, because the 30 % "redirect" branch can land on an empty `here` filter and
return `""` too.

**Deliberately not changed by v32** (§38.6): the player asked for a base-rate change, not a mechanics change.
If a later verdict wants the old behaviour back, the one-line version is `LEGENDARY_REDIRECT: = 0.3` → `1.0`,
which stops the discard *and* always reroutes to an in-map set piece; at 32 % of yield that is worth more than
a third of the ×4.

### 38.3 The player's own diagnosis, checked: the Loki stack, not the Loki value

`ALTARS.loki.mods.legend` has been **0.005 (+0.5 %) since 0.2.3** (§38.1 table) — the altar was never worth +2 %.
The HUD number the player was reading is `legend_bonus`, printed by `hud.gd:3072` as
`"Cartas x%s · Legendarios +%s%%"`, and `legend_bonus` is *additive*:
`danger_legend(danger) + FEATURED_LEGEND (0.002)` at `main.gd:2097`, **plus 0.005 per Loki taken**
(`altars.gd:596`, `p.equipment.legend_bonus += float(pm.legend)`).

| source | value |
| --- | --- |
| one Altar of Loki | +0.50 % |
| `ALTAR_MAX: = 5` Loki altars in one run (the ceiling) | +2.50 % — the "+2 %" remembered |
| `danger_legend(d)` at danger 12 / Hell 8 | +1.08 % (`0.0004·11 + 0.0008·8 + 0.0008·late_hell`) |

So "+2 %" was a *stack*, and stacking is what 0.3.0 made hard: the same release moved altar selection into
`Temple.draw()` / `Temple.weight()` (`docs/official-updates-0.3.x.md` §27.3) and gave it two decay terms — `ALTAR_REPEAT_K = 0.6` per copy
already drawn and `ALTAR_LAST_K = 0.2` if it was the previous altar — while the pool grew the four
tier-gated altars `eir` / `ullr` / `vidarr` / `skadi` (no `MOD_ALTAR_W` row, so each rides the shipped `w`
of 1.0 against our Loki at 6.0).
A Loki-heavy run therefore needs luck twice over: the draw has to offer it and the decay has to not punish
taking it.
Correct mechanism, right conclusion — the compensation is the base rate, which is what v32 does.

### 38.4 The knob: two consts, five rewritten lines, zero call sites

Both knobs scale the **shipped const in place** rather than multiplying at the roll site, for one reason: the
Bestiary odds panel reads `UNIQUE_MVP_CHANCE` / `KARMA_UNIQUE_CHANCE` / `UNIQUE_BOSS_CHANCE` directly
(`bestiary.gd:987 / :989 / :1055`), so a multiplier applied inside `roll_item()`/`_roll_unique()` would make the
game print a number it no longer uses.
Same rule `MOD_REFINE_MULT` followed (§25 in `docs/balance-map.md`): the mod changes what the game does,
and every percentage shown stays true.

| const (`game_data.gd`) | shipped | mod-v32 | read by |
| --- | --- | --- | --- |
| `MOD_LEGEND_MULT` | — | **4.0** | the two rows below |
| `LEGENDARY_CHANCE` | 0.0075 | `0.0075 * MOD_LEGEND_MULT` = **0.03** | `equipment.gd:812` (`bonus > 0`: every kill/chest item roll) |
| `ELITE_LEGENDARY_CHANCE` | 0.0008 | `0.0008 * MOD_LEGEND_MULT` = **0.0032** | `equipment.gd:812`, the `bonus == 0` elite branch |
| `MOD_UNIQUE_MULT` | — | **4.0** | the three rows below |
| `UNIQUE_MVP_CHANCE` | 0.017 | **0.068** | `main.gd:15578` (MVP kill) + `bestiary.gd:987/989` |
| `UNIQUE_BOSS_CHANCE` | 0.0012 | **0.0048** | `main.gd:5587` (party Treasure Box), `main.gd:19052` (single-player box) + `bestiary.gd:1055` |
| `KARMA_UNIQUE_CHANCE` | 0.017 | **0.068** | `karma.gd:355` (Baldur/Hel route MVP) + `bestiary.gd:989` |

Five lint-allow rows (the `lint-allow.txt` tail) are the only shipped statements whose text changes;
`build.sh` still refuses any other disappeared line.
Note `MOD_LEGEND_MULT` multiplies only the *base*: `legend_bonus` — Loki, `danger_legend`, the Hell ramp,
`FEATURED_LEGEND`, the altar and card bonuses — is untouched, which is exactly the "leave the altar alone"
instruction.
`chest_legend` (a guaranteed legendary) and `chest_extra` are additive terms on the same line, so a Treasure Box
still lands its guaranteed legendary (1.0 + the new 0.03 → `randf() <` anything above 1.0 is always true).

### 38.5 Why uniques are the right second knob: the coin arithmetic

`Equipment.legend_coins()` (`equipment.gd:1332-1337`) pays `LEGEND_COINS = {"legendary": 1, "unique": 3}` —
a Unique is worth **three** legendaries in Altair coins, and uniques are *not* autosold
(`autosell_owned` gate excludes them, `equipment.gd:1242`) but are also capped at one worn
(`LOADOUT_MAX_UNIQUE: = 1`), so a second Unique is worth nothing but coins.
Two things follow for the 3000-coin level-5 goal:

- ×4 legendaries = ×4 coins per 10 min from selling (`main.gd:20850` → `equipment.gd:1344`).
- ×4 uniques = ×4 the 3-coin drops, and uniques come from MVP / Treasure Box / karma route kills, i.e. they
  scale with how often you clear, not with how many corpses you make — the two knobs are complementary.
  A single MVP Unique at Hell 15 is 3 coins; the ×4 makes it 6.8 % per kill instead of 1.7 %, roughly one
  every 15 MVPs rather than every 59.

`LEGEND_COINS` itself, `UNIQUE_SELL` (the zeny figure, unrelated to coins) and `UNIQUE_OWNED_MULT` /
`UNIQUE_HELL_MULT` (the ×0.2 owned penalty and the Hell multiplier that ride *on top* of these chances at
`main.gd:5638` / `15642` / `karma.gd:360`) were left exactly as shipped.

### 38.6 Deliberately not touched

| thing | why not |
| --- | --- |
| `ALTARS.loki.mods.legend` and `MOD_ALTAR_W` | the player's instruction: altars stay as shipped; the base rate is the compensation |
| `LEGENDARY_REDIRECT` (the −32 % gate) | a mechanics change, not a rate change; §38.2 says the one-line version if a verdict ever wants it |
| `LEGENDARY_MIN_TIME = 200.0` | the 3:20 lockout is untouched, so a 10-min run earns legendaries in only its last 6:40 — the biggest single reason a short run will not feel the ×4 (§38.8); a `MOD_LEGEND_MIN_TIME: = 0.0` knob is queued in PLAN §1.5, not shipped |
| `UNIQUE_OWNED_MULT`, `UNIQUE_HELL_MULT`, `unique_mult()` | multipliers that stay on top of the new base, so deep-Hell farming keeps its edge |
| `LEGEND_COINS`, `UNIQUE_SELL` | the price of a coin is not the rate of dropping one |
| `legend_bonus` display (`hud.gd:3072`) | still reports the bonus alone; the §38.8 check is arithmetic at a fixed map/Hell/time, not that line — deliberately, or the HUD would start contradicting the Altar of Loki text it sits next to |

### 38.7 Verification

- `./build.sh --deep --install` — its internal lint gate (`build.sh:80-103`, there is no separate `lint.sh`) passed:
  every source line that disappeared from a patched file is either back in the patched source or listed in
  `lint-allow.txt`, and the five §38.4 rows are the whole rewrite for this release. v32's own diff is **1 file,
  +27 / −8 lines** (`game_data.gd` only); the whole mod stack against `v0.3.4.1-decompiled` is 17 files,
  +1042 / −56.
- `./mod_apply.sh --ver 0.3.4.1 --check` — no conflict markers, no `.orig`, all 25 `MOD_` consts in place.
- The `--deep` round-trip — compiled, packed (`b354ca450df12af9…`), installed, then decompiled back out of
  the built `.gdc`: **all five const lines came back verbatim**, e.g. `verify/rt/game_data/game_data.gd:11073`
  reads `const LEGENDARY_CHANCE: = 0.0075 * MOD_LEGEND_MULT`.
  Worth recording: GDScript stores a const *expression*, it does not fold it at compile time — which is why the
  knob stays retunable from the `.gd` alone and why the round-trip is the proof and not a mystery.
- The arithmetic, evaluated under headless Godot (three consts + a `print`, no game code): `legend=0.03
  elite=0.0032 mvp=0.068 boss=0.0048` — exactly §38.4's table, so a normal item roll now wins 3.00 % where it
  won 0.75 %, and an MVP 6.8 % where it won 1.7 %.
- What the ×4 does **not** survive: the §38.2 set-gate still discards ≈32 % of the new wins on a normal map, so
  the realised gain is 4× the *drop roll*, not 4× the *floor*. Expected feel at the player's own baselines:
  the 7-per-10-min number should land near **28**, and the 21-per-40-min screenshot near **84** — i.e. past the
  remembered 50-100 band; `MOD_LEGEND_MULT: = 2.5` puts a 40-min run back inside it.
- Play-test (open): count `Legendary (N)` on the MVP-defeated screen at the same map/danger as the screenshot,
  then apply the three discriminators in §38.8.

### 38.8 Where the ×4 does and does not reach — for the next retune

Read this before concluding the knob missed. `legend_chance` (`equipment.gd:812`) is one expression, and the
multiplier is on its **base term only**:

| branch | value shipped | value now | when it runs |
| --- | --- | --- | --- |
| `bonus > 0` | `0.0075 + legend_bonus + chest_legend + chest_extra` | `0.03 + legend_bonus + …` | every ordinary kill and every chest roll (`main.gd:5571`, `player.gd:8894`) |
| `bonus == 0` (elite) | `0.0008 + 0.2 × legend_bonus` | `0.0032 + 0.2 × legend_bonus` | elite kills |
| `bonus < 0` | `0.0` | `0.0` | the "plain" chest copies — a plain roll can never win a legendary and still cannot |
| `can_legend` gate | `run_time >= 200.0` unless `chest_legend >= 1.0` | unchanged | **no legendary before 3:20**, so a short run cannot feel the ×4 at all |
| `legend_bonus` | Loki 0.005/stack, `danger_legend`, Hell ramp, `FEATURED_LEGEND`, card/altar bonuses | unchanged | additive on top — and left alone on purpose (§38.3, §38.6) |

If the count moves less than 4×, the candidates are exactly three: **the run was short** (the 200 s gate eats a
third of a 10-min run), **the map's `STAGE_SETS` swallowed the wins** (§38.2 — 10 of the 25 sets are whitelisted
nowhere and the gate voids an off-map set piece 70 % of the time), or the bonus term dominated the base to begin
with at that danger (at danger 12 / Hell 8, `legend_bonus` alone is ≈1.08 %, more than the shipped base 0.75 % —
a bonus-heavy build gains proportionally less from a base multiplier, which is the argument for putting the next
points on `LEGENDARY_REDIRECT` instead).
