# §50 — mod v47: the altar gap pinned to its low end, and the Kafra walk on the altar ring

Built + installed `43bd37070c0c0441…` (patch_0.3.7.6.pck) on official 0.3.7.6, 2026-12-19.
The asks: "make the spawn period of the altar use the minimum number — as far as I remember it is 65-80, then I want 65, but do not go under the lowest value" and "make the Kafra walk-offer appear near my unit, like `MOD_ALTAR_DIST`, so I do not have to walk far".

## §50.1 The shipped mechanics (verified on the pristine 0.3.7.6 decompile)

**The altar gap is two tables, not one** — and the "65-80" the ask remembers is the rarer of the two.

- `ALTAR_EVERY = [60.0, 90.0]` s — a normal battle (pristine `game_data.gd:13911`).
- `TEMPLE_ALTAR_EVERY = [65.0, 80.0]` s — ONLY while the Temple "constancy" blessing is active
  (`temple.gd:412` `altar_every(t)` returns it when `constancy(t)`, the shipped `ALTAR_EVERY` otherwise);
  it is also the pair the temple window prints as its own text (`temple_window.gd:308, :924`).

Both tables reach one roll site, `altars.gd _next_wait()` — `randf_range(every[0], every[1])` — and that one
function arms BOTH the re-spawn gap (`altars.gd:245`) and the FIRST altar timer of every battle
(`reset()` at `:70`), so a change there is the whole cadence. The karma pair (Baldur/Hel) has its own timer
(`karma.gd:166`) and its own knob already at the low end (`MOD_KARMA_ALTAR_EVERY_MAX`, §46) — untouched here.

**The Kafra walk** (`kafra_walk.gd _spawn()`) picks its ground with `map.find_point_around(from, near, far)`
(`ro_map.gd:1023`, a point between the two radii, `INF` if none) on a 3-rung search whose `near` shrinks
`×1.0 / ×0.6 / ×0.3` inside the same far bound. The ring it asks for is `KAFRA_WALK.dist = [18, 26]` tiles
for every Kafra after the first, and `start_dist = [6, 10]` for the run's first visit. At
`Player.move_speed = 4.0` u/s the shipped 18-26 is a 4.5-6.5 s walk; the altar ring `MOD_ALTAR_DIST = [7, 10]`
(§39) is 1.75-2.5 s.

## §50.2 The knobs — two consts, two insertions, zero rewritten shipped lines

- `MOD_ALTAR_EVERY_MIN: = true` (group B, `game_data.gd:385`). At the roll site (`altars.gd:88-91`) an
  inserted early `return float(every[0])` takes the LOW end of whichever table is live: **60 s normal,
  65 s with constancy** — exactly the ask's "65" for the table it remembered, and never under a shipped
  lower bound, because the knob selects a bound instead of naming a number (a dev retune of either table
  is followed automatically). Effect: mean gap 75 → 60 s = **+25 % altars per battle**, first altar ≈ 1:00
  instead of ≈ 1:15. `false` = the uniform roll back verbatim.
- `MOD_KAFRA_DIST: = [7.0, 10.0]` (group F, `game_data.gd:489`). In `_spawn()` (`kafra_walk.gd:462-464`) one
  inserted line replaces the ring for every Kafra AFTER the first — the first visit already ships at 6-10,
  closer than the knob, so it is deliberately left alone. The shipped search below is untouched: with the
  knob the rungs are 7-10 → 4.2-10 → 2.1-10 tiles, so a hero backed into a corner still gets a reachable
  Kafra the shipped way, just from a tighter ask. Empty list = shipped 18-26 back verbatim.

Not touched: the offer whitelist `MOD_KAFRA_KEEP` (§34), the Kafra lifetime/reach/`every` cadence, the
karma coin and its 150 s gap, the altar bucket odds and the bad-offer cap, the first-altar RULE itself
(same timer, smaller number).

## §50.3 Verification and retune

`./build.sh --deep --install` clean — `altars`, `kafra_walk`, `player`, `enemy` round-trip every source line
into the bytecode (the four "inspect" advisories are the pre-existing re-wraps listed before v47);
`mk_probe.py 0.3.7.6` still cuts the altar group (the new const rides inside the cut, referenced by nothing
the sims call). To feel it in-game: altars land at ~1:00, 2:00, 3:00 … (or 1:05, 2:10, 3:15 with
constancy), and the second and later Kafra walks stand within one screen — probe token
`altar_every=min kafra_dist=[7,10]` in `MOD_TAG` (`mod-v47 on 0.3.7.6`).

Retune: slower altars → `MOD_ALTAR_EVERY_MIN = false`; nearer/farther Kafra → the two numbers of
`MOD_KAFRA_DIST` (keep `near ≥ ~4` so she still reads as a place, not an item; the `MOD_ALTAR_MIN = 4.0`
standoff reasoning of §39.2 applies unchanged). `MOD_TAG` was two bumps stale ("mod-v44 on 0.3.7.3" while
v45/v46 had retuned the buckets); it now reads v47 on the real base.
