# §41 — mod v35 — Star Potential: junk-line suppression replaces the stats boost (built + installed `5232ea94915e9069…`)

**Report (2026-12-11, human play-test):** the devs nerfed the all-stats bonus — every stat-% source is now capped at 60 % — so the old `[MOD] Star Potential odds` knob (`MOD_POT_KEY_W = {"stats": 12.0}`, which raised the odds of rolling `+X% a todos los atributos` lines) chases a line that no longer scales.
Verdict asked for: stop pushing one kind up; push the dead kinds **down** instead.
Dead list (player verdict): **DEF, Healing, Damage to a stunned boss, Poise faster, Max HP, Cooldown faster** (cooldowns are hard-capped — a 4 s skill never reaches 0.5 s) **, damage from boss mechanic**.

## 41.1 The nerf, verified

- `GameData.STAT_PCT_CAP = 0.6` + `stat_pct_soft(raw) = minf(raw, 0.60)` — game_data.gd:6886-6888.
- Applied to the real stat calc: `stat_pct_raw[s] = mods.get(s + "_pct", 0.0) + mods.get("all_pct", 0.0)` then `stat_pct[s] = stat_pct_soft(raw)` — player.gd:3054-3056.
- The potential `stats` line is `mod: "all_pct"` (game_data.gd:8447), so its value lands **inside** the capped sum; the bonus summary shows the clip (`→ +60 %`, bonus_summary.gd:368-369).
- Timeline: `STAT_PCT_CAP` is absent from effective_0.2.12 and effective_0.3.0, present in effective_0.3.4 — the cap shipped with **official patch 0.3.4** ("recently", as reported). The stats ×12 boost predates it.

Consequence: stacking all-stats lines past the cap adds nothing, so a 12× weight on `stats` spends ~41 % of every roll on the kind with the least marginal value.

## 41.2 The knob (core/potential.gd)

`MOD_POT_KEY_W {"stats": 12.0}` → two consts next to the pick they modulate (the §34/§39 shape):

```gdscript
const MOD_POT_JUNK: = ["def", "heal", "broken", "stagger", "hp", "haste", "mech"]
const MOD_POT_JUNK_W: = 0.2
```

with `_pot_w(k)` (junk → 0.2, everything else → 1.0) read by `_pot_key`. `MOD_POT_UP / MOD_POT_SAME / MOD_POT_PERFECT`, the lock price (`POTENTIAL_LOCK_COST`) and the transfer economy are untouched.

| | shipped | old mod (stats ×12) | v35 (junk ×0.2) |
| --- | --- | --- | --- |
| kinds in `POTENTIAL_LINES` | 20 | 20 | 20 |
| weight total | 20.0 | 29.0 | 13 + 7×0.2 = **14.4** |
| each **useful** kind / line | 5.00 % | 3.45 % (stats 41.4 %) | **6.94 %** (+39 % rel.) |
| each **junk** kind / line | 5.00 % | 5.00 % | **1.39 %** (−72 % rel.) |
| all 7 junk kinds / line | 35.0 % | 35.0 % | **9.7 %** (3.6× rarer) |

Per-kind rationale (player verdict 2026-12-11; the cooldown one is the player's own): `def` defence is near-worthless, `heal` no healing build, `broken` + `stagger` the Aguante stun loop (fill the boss poise, then hit the stunned boss) is too slow to spend a line on, `hp` %HP is dwarfed by gear, `haste` cooldowns are hard-capped, `mech` mechanic-damage reduction is niche comfort. The other 13 kinds (`stats dmg boss skill basic proc dot crit_dmg double summon zeny xp mats`) keep weight 1.0 — no kind is boosted any more.

Junk still **rolls** — nothing is excluded, so locks, transfers and collections behave exactly as shipped; the dead kinds are just ~3.6× rarer. Retune by editing `MOD_POT_JUNK` / `MOD_POT_JUNK_W`, never `_pot_key`.

## 41.3 Probe + tag

- `user://mod_probe_potential.txt` (every 8th roll): `stats_lines/perfect_stats/stats_w` → `junk_lines=%d/3` + `junk_w=%.2f` — counts the rolled lines whose `k` is in `MOD_POT_JUNK`.
- `MOD_TAG` (player.gd + enemy.gd): token `stats_w=12` → `pot_junk=[def,heal,broken,stagger,hp,haste,mech]@0.2`.

## 41.4 Not done, on purpose

- **No replacement boost for any kind** (stats included) — the ask was redistribution, and the 60 % cap kills the value of stacking stats; a new chase target would just re-create the old problem on a different kind.
- **No zero-weight exclusion** — dropping the junk kinds from the pool entirely is a bigger behaviour change than asked for and would silently alter what a locked/transferred line can be.
- **No touch** to `MOD_POT_UP/SAME/PERFECT`, lock cost, transfer cost, or `tear()` (semi→perfect).
- `SWORD_WINGS_FARM_GUIDE.md` §7's "3× +7 % to all stats ARE ours" bullet updated: the boost is gone and the cap caps the payoff regardless; the farm itself (drop/slot knobs) is unaffected.

## 41.5 Verification

- Build: `./build.sh --deep --install` — lint clean, zero rewritten shipped lines and zero new `lint-allow.txt` rows (the edit touches only mod-inserted lines), `potential: every source line present in the bytecode`, pack `5232ea94915e9069…` (20 760 548 B) installed into `user://patches/patch_0.3.4.1.pck`; `mod-latest.patch` + `mod-0.3.4.1.patch` regenerated (1 927 lines).
- Play-test (human): `./play.sh`, reroll star potential on any non-soul gear.
  Expected: `def/heal/broken/stagger/hp/haste/mech` lines become rare (~1 line in 10 carries one), the other 13 kinds share the rest evenly; `./play.sh --probe` shows `junk_lines=…/3` and `junk_w=0.20`.
- Confirm the mod layer is live: the `MODPROBE` line in `godot.log` ends `… pot_junk=[def,heal,broken,stagger,hp,haste,mech]@0.2 …`.
