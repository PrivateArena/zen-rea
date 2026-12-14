# §46 — mod v43 — MOD_KARMA_ALTAR_EVERY_MAX: karma altars always come at the low beat (built + installed `27277ca0b4814fc6…`)

> The 2026-12-14 mechanic question that produced this knob is written up in full in §46.1 (it is the reference
> for "why Hel/Baldur ignore the buckets, the pity and the cap").

## 46.1 The shipped mechanic (verified on the pristine 0.3.7.3 decompile)

Baldur and Hel are NOT part of the Temple pool. `core/karma.gd tick()` runs its own countdown, beside the demon timer:

```gdscript
if world.time >= GameData.KARMA_ALTAR_FROM:                    # 90.0
    _altar_t -= delta * pace
    if _altar_t <= 0.0:
        _altar_t = randf_range(KARMA_ALTAR_EVERY[0], KARMA_ALTAR_EVERY[1])   # [150, 210]
        if not world.altars.waiting.any(func(a): ALTARS[a.id].has("karma")):  # one alive at a time
            world.altars.spawn(["baldur", "hel"].pick_random())
```

Facts that matter for tuning:

- **Periodic, randomised gap, no probability gate.** There is no `randf() < chance` roll on whether an altar appears,
  and no read of `value` — karma sign/magnitude never gates the spawn; it only MOVES after a take (`karma.gd:331`,
  ±`KARMA_ALTAR 15`). Which of the two gods is the only coin in the whole path (pristine `pick_random()`, modded
  `MOD_KARMA_BALDUR`).
- **First spawn ≈ t=180 s, not 90.** `reset()` sets `_altar_t = KARMA_ALTAR_FROM` (`karma.gd:96`) AND the countdown
  only ticks once `world.time >= 90` — two 90 s waits stacked. Mean 180 s per gap thereafter → ~9.5 karma altars per
  30 min battle (matches the v39 comment on `MOD_KARMA_BALDUR`).
- **Bypasses everything in §42–§44.** `spawn(id)` with a forced id takes the `force` branch (`altars.gd:505`) — no
  `Temple.draw()`/`weight()` (the pool filters every `"karma"` id out, `temple.gd:247`), no repeat decay, no bad-cap,
  no scripted order, no crowd/stack filter, no `ALTAR_MAX` (that check sits in the random scheduler only,
  `altars.gd:248`). The field can hold 5 random + 1 karma altars.
- **The two skip paths are effectively unreachable.** The de-dup above cannot fire because `ALTAR_LIFE = 120 s`
  < the 150 s minimum gap (same scaled `delta` on both sides), and `altars.gd:562-564` drops the roll only when
  `_free_spot()` finds no reachable tile at all.
- **Never runs at all** in tower runs, active raids, training, on a net client, or while `frozen`
  (`karma.gd:156`, `main.gd:6360,6533`) — Endless Tower gets zero karma altars regardless of this knob.

## 46.2 The knob — one const, one rewritten shipped line

The ask: spawn them more often, by pinning the roll to its own low bound.

`MOD_KARMA_ALTAR_EVERY_MAX: = 150.0` (KNOB SECTION group B, directly under `MOD_KARMA_BALDUR`) is a **ceiling on the
rolled gap**, not the gap itself:

```gdscript
_altar_t = randf_range(GameData.KARMA_ALTAR_EVERY[0], minf(GameData.KARMA_ALTAR_EVERY[1], GameData.MOD_KARMA_ALTAR_EVERY_MAX))
```

- 150 → `randf_range(150, 150)` — every gap is exactly the shipped low. Gaps 180→150 s mean: **11 karma altars per
  30 min vs ~9.5** (+16 %). The first spawn stays at ≈ t=180 s; the knob is cadence-only.
- Any value ≥ `KARMA_ALTAR_EVERY[1]` (210) restores stock behaviour through the same line.
- The `minf` keeps the dev's shipped range authoritative on the low side: a future patch that widens the ceiling stays
  ignored, one that raises the FLOOR wins until it exceeds the cap (Godot `randf_range` lerp-handles the inversion,
  worst case the gap narrows to the cap).

Deliberately NOT touched: `KARMA_ALTAR_FROM` / the `reset()` init (first-spawn timing), `KARMA_DEMON_EVERY`
(the sibling demon timer has the same shape and its own balance), the de-dup line, `MOD_KARMA_BALDUR`.

One rewritten shipped line — the `randf_range` roll — appended to `lint-allow.txt`. Everything else is insertion
(const + INDEX row) or the routine `MOD_TAG` rewrite (`mod-v40` prefix finally bumped to `mod-v43 on 0.3.7.3`, token
`karma_altar=150`, in both `player.gd:37` and `enemy.gd:288`; the two strings had drifted apart — `enemy` still
carries `stagger_quiet=1` where `player` has `altar_stack=0.9` — untouched here, reconcile on the next tag rewrite).

## 46.3 Verification and retune

`mk_probe.py` still ends its `[MOD]` cut at `MOD_KARMA_BALDUR`, which is correct: the sims replay `Temple.draw()` odds,
and karma altars were never in that pool (§46.1), so the new const is outside every harness by design. Build evidence: `./build.sh` lint + compile clean, `./build.sh --deep`
round-trip reports "karma: every source line present in the bytecode"; installed as `patch_0.3.7.3.pck`
sha `27277ca0b4814fc6…`.

Play-test check: a normal (non-tower) run — karma altars at ≈ 3:00, then 5:30, 8:00, 10:30 … (150 s apart, ±the
time-freeze windows during raids); the probe `MOD_TAG` line must carry `karma_altar=150`.
Retune: edit the const. 180 = pristine mean, 210+ = stock roll, 120 = a further +25 % if this ever feels stingy.
