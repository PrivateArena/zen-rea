# mod-v19 — level-up rarity ramp: measured odds (2026-11-29)

```sh
python3 mk_probe.py            # -> weights.gd  (verbatim cut from effective_0.2.12)
godot --headless --path . -s res://sim.gd | tee odds_0.2.12_v19.txt
```

`mk_probe.py` lifts `GameData.CHOICE_RARITY` out of `autoload/game_data.gd` and the whole prologue of
`Player._roll_rarity` (`core/player.gd`) out of the live layer into `weights.gd`, changing only

* `GameData.` -> the extracted const,
* `eff_stat("luk")` -> the parameter `luk_eff` (so the caller supplies the luck),

plus `mk_tier()`, which is the shipped prefix-sum roll (`randf() * total`, first tier that wins) copied from
the lines below the one we replaced. `sim.gd` then rolls 200 000 offers per luck value. If the mod's consts or
the function move, the script exits with `probe source moved: ...` rather than measuring a stale transcription.

## What it proves

1. **The target cell is exact.** At `eff_stat("luk") >= MOD_CHOICE_LUK_MAX 42` the profile is
   `MOD_CHOICE_W_MAX = [0.01, 5.0, 47.495, 47.495]` -> Común 0.0100 %, Rara 5.00 %, Épica 47.495 %,
   Legendaria 47.495 %; measured agrees to sampling noise. The rows sum to 100 and the roll is `w/sum(w)`, so
   the const *is* the percentage table.
2. **The ramp is linear in luck and dominates the superseded v18 curve** (printed side by side, `w_v18()` is
   `MOD_CHOICE_W` pushed through the shipped shift, i.e. the four `lint-allow.txt` rows): v18 legend
   6.00 -> 10.40 % max, v19 6.00 -> 47.50 %, and v19 is never lower on Épica + Legendaria at any luck.
3. **42 in `eff_stat` units = a real LUK 74**, because `_capped()` (`player.gd:1487`) is
   `min(v, MAX_STAT 10) + 0.5 * (v - 10)`; the table keyed on the raw stat is printed for that reason
   (LUK 131 -> eff_stat 70.5 -> ramp 1.00, i.e. any late-game build is at the target).
4. **The probe format string runs.** `probe_check()` executes the rewritten `user://mod_probe_choices.txt` line
   with the real placeholders before shipping — mod-v2 put a literal `%.1f` in the game log by skipping this.

Full write-up: `work/60_patches/PATCH_SYSTEM.md` §25 (and the superseded §12 for what v4..v18 did).
