# §43 — mod v39 — Altar odds as three buckets: assign the list, not the numbers (built + installed `e8285c5a564a74d7…`)

Player report: the altar knob was still the v11 map of eight ids while the dev's pool had grown to thirteen,
and the ask was to place the missing five, then to redesign the knob so that retuning is *"assign values I
want… split by tier: good, mid, bad"* without touching a percentage, with bad *"pretty much very hard to see,
once per battle"*, and with a warning that *"the pity system might still make bad show up often"*. All three
are addressed here: `MOD_ALTAR_W` is gone, replaced by `MOD_ALTAR_TIER` (three name lists) plus one weight per
bucket, one per-battle cap on the bad bucket, and a probe that prints what the lists mean.

## 43.1 The stale map, and why a map of numbers goes stale

`Temple.gods()` (`temple.gd:218-228`) returns every id in `ALTARS` that has no `npc`/`karma` flag and whose
`temple` gate the player's Temple tier satisfies: **13 ids** in 0.3.6.1 (10 from tier 0, `eir`/`skadi` from
temple 3, `vidarr` from temple 5). `MOD_ALTAR_W` named eight, so `freyr`, `ullr`, `eir`, `vidarr` and `skadi`
rode their shipped `w` (1.0, 1.0, 1.0, 1.0, 0.6) between our boosted 6.0 and our suppressed 0.8 — the drift
§42.4 recorded as "the real tier-0 total is 31.4, not 29.4" while the const comment above the map went on
claiming "8 ids / 20.4% each" for five versions.

A map of id → number fails this way by construction: **adding content does not touch it.** A list of names per
bucket fails the other way — you have to name the new id, but until you do, it rolls at the dev's own weight
and the mod says so out loud. `mod_altar_problems()` (`game_data.gd:12728`) now reports, once per battle in
`user://mod_probe_altar_odds.txt`, every rollable id that is in no bucket, every id in two buckets, every name
that is not an altar, and every bucket with no weight. Next time the dev ships a god, the first play-test
probe names it.

## 43.2 The knob — two consts, one cap, and the helpers the game and the probe share

| knob | site | what it is |
| --- | --- | --- |
| `MOD_ALTAR_TIER` | `game_data.gd:12659` | `{"good": [...], "mid": [...], "bad": [...]}` — every rollable id in one list. **This is the file you edit.** |
| `MOD_ALTAR_TIER_W` | `game_data.gd:12674` | `{"good": 12.0, "mid": 3.0, "bad": 0.05}` — the weight of *one* altar of that bucket |
| `MOD_ALTAR_BAD_MAX` | `game_data.gd:12684` | how many offers of the guarded bucket per battle (1), 0 = never |
| `MOD_ALTAR_BAD_TIER` | `game_data.gd:12686` | which bucket that cap guards (any name from `MOD_ALTAR_TIER`) |
| `MOD_KARMA_BALDUR` | `game_data.gd:12790` | the separate karma coin, 0.75 → **0.5** (§43.5) |

Reading rules, all three consequences of "the roll divides by whatever the pool adds up to"
(`Temple.draw()`, `temple.gd:422-440`): ids inside a bucket are equal; a bucket with more ids in it takes a
bigger share in total (`count × weight`); an id in **no** bucket keeps `ALTARS[id]["w"]`.
Bucket names are free-form — a fourth bucket ("awful", for one altar that should be rarer than the rest) is one
line in `MOD_ALTAR_TIER` and one in `MOD_ALTAR_TIER_W`, no code change. A bucket with no weight falls back to
the shipped `w` rather than to `0.0`, so a typo degrades to "unchanged", never to "an altar vanished".

Code shape, per the house rule that a mod must surround a shipped line instead of rewriting it:

- `GameData.mod_altar_weight(id)` (`game_data.gd:12707`) is the single definition of the base weight. It is a
  plain method (not `static`) and touches nothing outside its own region of `game_data.gd` on purpose:
  `mk_probe.py` cuts the region `const ALTAR_EVERY … const TEMPLE_FAVOR_REPEAT_K` verbatim into
  `altars_data.gd`, so the headless sims call **the game's own** weight and pool functions instead of a copy
  that can drift. `probe_util.gd:weights()` is the one place a sim converts it to `{id: weight}`.
- one edited line at the roll site: `Temple.weight()` `temple.gd:402`
  `var w := float(GameData.mod_altar_weight(id)) * float(fit.get(id, 1.0))` — still removing the same shipped
  base-weight line that v21-v38 removed, so `lint-allow.txt` needed no new entry (only its prose changed).
  Everything the dev multiplies on top is untouched: `fit` 0.45-1.9, the mark-based repeat K, `ALTAR_LAST_K`,
  `kind_w`.
- insertion, not rewrite, for the cap: `altars.gd:521-541` appends the capped bucket's ids to the shipped
  `skip` list that `spawn()` already builds for `once`-flagged altars and for the v36/v38 spawn filter, before
  the untouched `Temple.draw()` call.
- insertion for the probe: `altars.gd:71-81` (`reset()`) writes `GameData.mod_altar_odds()` to
  `user://mod_probe_altar_odds.txt`, which `./play.sh --probe` already globs.

## 43.3 Why a weight alone cannot deliver "rare": the decay is the pity the player meant

`Temple.weight()` multiplies a weight by `ALTAR_REPEAT_K` (0.6, `game_data.gd:12831`) **per time that id has
already been drawn**, over `_drawn` (`altars.gd:33`), which is appended at every offer and cleared only in
`reset()` (`altars.gd:69`). Nothing ever trims it, so over a 30-min battle (23.5 offers at
`ALTAR_EVERY = [60, 90]`) the good altars are repeatedly knocked down 40% while an altar that has never come
up keeps its full weight. The distribution flattens toward equal weights, and a small bucket grows relative to
the big one: measured at temple tier 3 with `bad = 0.3`, the bucket is 1.96% of the *first* roll and 3.54% of
*all* rolls, and 82% of battles saw at least one bad altar — with runs reaching 6.

That is the effect the player suspected, and no weight fixes it, because it is *relative*: halving the bad
weight halves it at the start and leaves the end of the battle nearly as flat. So the knob is two-part:

- **`MOD_ALTAR_BAD_MAX = 1`** — a hard per-battle cap on offers of the guarded bucket. Whatever the weight,
  a second bad altar cannot appear in the same battle. It counts offers, not takes: an altar you walked past
  still consumed the slot.
- **the weight** — which now only decides *how soon*, i.e. what fraction of battles see that one at all.

The player's own prayer is never edited by the mod, deliberately: the constancy pity (`temple.gd:427-431`,
`TEMPLE_PITY = 4`) narrows the pool to the god marked PREFER, so a bad god you marked yourself can still be
forced while its bucket is in the roll; the cap only ever *removes* ids, and a `skip`ped id can never be
resurrected by the pity (verified in v36, §42.2).

## 43.4 The numbers (`work/logs/altar_odds/sim_tier.gd`, 5000 battles of 30 min per column)

Weights read as "share of the first roll" vs "share of every offer in the battle" (`real%`), and the cap
effect on the guarded bucket:

| temple tier | ids | good (12) | mid (3) | bad (0.05) | bad battles, cap 0 | bad battles, cap 1 |
| --- | --- | --- | --- | --- | --- | --- |
| 0-2 | 10 | 15.97 → 19.08 | 3.99 → 10.12 | 0.07 → 0.29 | 20.2%, max 3 | **20.5%, max 1** |
| 3-4 | 12 | 15.95 → 19.04 | 3.99 → 9.91 | 0.07 → 0.27 | 25.6%, max 4 | **27.1%, max 1** |
| 5-6 | 13 | 13.75 → 15.86 | 3.44 → 7.59 | 0.06 → 0.17 | 18.1%, max 3 | **16.7%, max 1** |

Bucket totals at temple tier 3: good 95.68% raw → 88.93% realised, mid 3.99 → 9.91, bad 0.33 → 1.15. Two
dev mechanisms are visible in the per-id table and were left alone: `thor`/`freyr` fall from 15.95 to ~6.3
because the v38 taken-stack arm pulls them out after the third spawn stack, and `eir` sits below its bucket
because `skadi`'s shipped `once` flag and that filter both apply to it.

`thor`/`freyr` at ~6% is the intended reading of "spawn altars are dead weight at the cap" (§42) — a bucket
assignment does not fight the filter, it feeds it.

Part F of the sim sweeps the guarded weight so "what does my number do" stays a measurement
(temple tier 3, cap 1): `0.3 → 82%` of battles, `0.1 → 47%`, `0.05 → 27%`, `0.02 → 11%`, `0.006 → 4%`.
The 0.05 default is "roughly every fourth battle, exactly once, never a second time".

## 43.5 Baldur: the karma coin is not in this pool (0.75 → 0.5)

`baldur`/`hel` have a `karma` flag, so `gods()` never returns them and no bucket can touch them: they come from
the karma timer as a forced `spawn()` (`karma.gd:163-168`), one coin per altar, ~9.0 per 30-min battle
(sim_tier part E), bypassing `Temple.draw()`, the pity, `fit` and every skip list. v11 set the coin to 0.75
when Baldur's full heal plus +10% max HP was the better half. It is not any more, and the reason is arithmetic
rather than taste: both gods' `dmg` mod lands in the *same* `risk_dmg` multiplier as the route bonus
(`karma.gd:318` → `player.gd:3179`), where the Hel route pays `HEL_PACT_DMG` 0.5 per stack against Valhalla's
`VALHALLA_DMG` 0.2 — so Hel's −15% max HP buys ~2.5× the damage of Baldur's +5%. The play-test verdict agreed.
**`MOD_KARMA_BALDUR` 0.75 → 0.5** ⇒ ~4.5 Baldur / 4.5 Hel per battle instead of 6.8 / 2.3.

## 43.6 How to retune (the loop the knob exists for)

```sh
cd work/60_patches
$EDITOR effective_0.3.6.1/scripts/autoload/game_data.gd     # MOD_ALTAR_TIER at :12659, weights at :12674
cd ../logs/altar_odds && python3 mk_probe.py 0.3.6.1 \
  && /media/jang/home/PortableApp/re/bin/godot --headless --path . -s res://sim_tier.gd   # what it pays: parts A/B/F
cd ../../60_patches && ./build.sh --deep --install          # then ./play.sh, then ./play.sh --probe
```

`user://mod_probe_altar_odds.txt` after the first battle of a run holds the same table the sim's part A
prints, including the §43.1 warnings, so an edit is checkable from the game itself without arithmetic.
`sim_tier.gd` exits non-zero if the cap leaks, if a filter empties the pool, or if the probe cut is missing a
const it needs.

## 43.7 Not done, and known limits

- **`vidarr` is in `good` because the instruction was "split them equally except eir/skadi/baldur".** It pays
  only defence (reflect 50%, +6 armour) for the same `enemy_dmg: 0.2` that puts `freyja` in `bad`, so it is the
  one assignment worth a second look; moving the string to `"mid"` is a one-line edit and the sim prints the
  result.
- The sims replay the roll, not the battle: no `fit` (it is 0.45-1.9 by build, `altars.gd:415-490`), no
  prayer marks, no pity. `fit` cannot cross a bucket boundary at these numbers: the worst good altar is
  `12 × 0.45 = 5.4`, the best bad one `0.05 × 1.9 = 0.095`, and the only `mid` member (`yggdrasil`) carries no
  `ALTAR_ROLE` at all, so its fit is always exactly 1.0.
- The cap counts offers from `_drawn`, which `reset()` clears per battle; forced spawns (karma, net, debug,
  `training_set_gods`) never enter `_drawn`, so a debug-forced bad altar neither counts against the cap nor is
  stopped by it.
- Endless/horde/tower change nothing here: the cadence consts are the only roll-rate input and no mode
  overrides them (`ALTAR_EVERY`/`TEMPLE_ALTAR_EVERY`/`ALTAR_MAX`/`ALTAR_LIFE` have exactly the consumers
  listed in §42.1, re-checked against 0.3.6.1 for this section). Tower rolls one altar per floor and disables the karma
  timer, so there `bad` is bounded by the same cap and Baldur/Hel do not appear at all.
- `docs/mod-designs-v36-altar-crowd-filter.md` §42.4's "**No `MOD_ALTAR_W` retune**" decision is superseded by
  this section; the text stays as the record of why the drift was measured instead of fixed at the time.
