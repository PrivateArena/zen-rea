# power_mix — mod v20 power-drop mix probe (0.2.12)

`mk_probe.py` lifts the live power-drop code out of `effective_0.2.12` **verbatim** into `powermix.gd`
(the `POWER_DROPS` const, `MOD_POWER_W`, `MOD_POWER_RATE`, `mod_power_chance()`, `mod_power_pick()` —
plus the shipped `any` fused-crowd lambda from `main.gd`, and a transcription of the four-independent-rolls
loop that mod-v20 replaced). `sim.gd` then measures that code under headless Godot 4.7.2.

```sh
. /media/jang/home/PortableApp/re/activate.sh
python3 mk_probe.py && godot --headless --path . -s res://sim.gd | tee mix_0.2.12_v20.txt
```

## What it proves

1. **The rewrite of `_drop_specials` is rate-neutral.** One roll over `mod_power_chance()`
   (`1 - Π(1 - chance)`) followed by a weighted pick is the *same event* as the shipped four independent
   rolls + `break`: identical `any-drop` probability to 9 decimals at fused = 1 / 2 / 8 / 30
   (0.16490 % / 0.32953 % / 1.31161 % / 4.83052 %). It stays exact for a fused crowd because
   `P(none) = Π(1-any(p_i)) = (Π(1-p_i))^fused = 1 - any(1 - Π(1-p_i))`, i.e. merging the four chances
   before applying `any(x) = 1-(1-x)^fused` is the same event, not an approximation.
2. **The picker hits the knob.** 1 M calls of `mod_power_pick()`: 48.99 / 1.00 / 49.01 / 1.00 % for
   bubble_gum / siegfried_token / berserk_potion / frozen_rose against `MOD_POWER_W = {49, 1, 49, 1}`.
3. **What changes relative to shipped.** On a normal kill the shipped mix is
   36.4 / 21.2 / 21.2 / 21.2 % (`bubble_gum` 0.0006 vs 0.00035 each), so the mod is bubble_gum ×1.35,
   berserk_potion ×2.31, and the two unwanted ones ×0.047 (21× rarer). On an elite kill or a broken prop
   the shipped code ignored `chance` (`keys().pick_random()` = 25 % each) — those two sites now read the
   same `MOD_POWER_W`, which is the only way to get frozen_rose/siegfried_token to 1 % of what you pick up,
   since elites and props are a large share of the power drops you actually see.
4. **Rate is a separate knob.** `MOD_POWER_RATE` 1 / 2 / 3 / 5 → 1 power drop per 606 / 303 / 202 / 122 kills;
   at 1.0 you get ≈16.5 power drops per 10 000 kills, of which 0.17 are frozen_rose and 8.1 bubble_gum.

Section 2 of the output (whole-kill Monte Carlo) is noisy on purpose: only ~1 650 of 1 M kills drop
anything, so the ±2.5 % swing in the TOTAL column is sampling, not the math — sections 1 and 2b are exact.
