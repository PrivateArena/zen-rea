# §37 — mod v31 — the branch cadence knob: MOD_BLOODY_MULT / MOD_DEAD_MULT (built `b2d2bc6fd87f4289…`, not installed)

> Part of `../PATCH_SYSTEM.md` (the index of findings). `§N` references elsewhere in the repo — in
> `*.sh` comments, `effective_*/**/*.gd` mod comments, `mod-*.patch`, `lint-allow.txt`, `PLAN.md` —
> address these sections by number and resolve through that index.
> Sections in this file: §37 mod v31 branch cadence.
> Line numbers are in `../effective_0.3.4.1/` **as it stands after this mod**; `pristine :N` =
> `v0.3.4.1-decompiled`.

## 37. mod v31 — branches twice as often, so the melee bodies have something to hit

**Ask (the player's words):** "ideally I want about 75 %-100 % increase so that uptime is higher and melee units
can have something to attack". The prior study (`.scratch/OLD_SESSION_STUDY_bloody_and_dead_branch.md`, numbers
reproduced in `../../logs/branches/branch_rates.txt`) ended with "tell me the multiplier and I'll implement it",
and read ×2 as "a boss fight every other wave". ×2 = +100 % is the top of the asked-for range, so that is the
default; `MOD_BLOODY_MULT`/`MOD_DEAD_MULT` are one line each to retune, and `1.0` is the shipped game.

### 37.1 What ships: three roll sites, one `elif` chain, and a fuse that dilutes them

The two branch chances are plain consts (`game_data.gd:2771-2774`, unchanged) and three call sites read them:

| site | shipped term | fires | modded |
| --- | --- | --- | --- |
| `main.gd:17624` (`_drop_specials`) | `ELITE_BLOODY_CHANCE` 0.12 / `BLOODY_BRANCH_CHANCE` 0.0003 | Bloody Branch on a kill (elite / normal) | `* MOD_BLOODY_MULT` |
| `main.gd:17631` (same roll, the `elif`) | `DEAD_BRANCH_CHANCE` 0.0025 | Dead Branch on a kill, **only when Bloody missed** | `* MOD_DEAD_MULT` |
| `main.gd:17937` (`_break_prop`) | `PROPS[].branch` — wood 0.03, steel 0.06 (`game_data.gd:14256`) | Dead Branch off a box (a box never drops Bloody) | `* MOD_DEAD_MULT` |

Three multipliers ride on top of the const, and none of them is touched here: `special_mult` (1.0 in real play —
only `--lucky` sets 60), `drop` (`drop = 1 + drop_find`, worth +5-25 % for kafra `mats`, `lucky`, `mvp_pride`), and
the crowd fuse `any.call(p) = 1 - (1-p)^rolls`, whose exponent is `1 + 0.05·(f-1)` for a blob of *f* monsters
(`CROWD_FUSE_LOOT` `game_data.gd:14361`, used at `main.gd:17583`). The fuse is why the shipped cadence is bad: a fused 25-monster blob
is **2.2 rolls, not 25 kills**, so branch frequency tracks *entities you kill*, and the printed const overstates
the per-monster rate ~10× at a full screen.

Because the knob sits **inside** `any.call(...)` — i.e. on the const, before the fuse — doubling the chance also
doubles the fused blob's chance, and the scaling stays linear for these tiny *p*. It is the right side of the
fuse: a knob applied after the fuse would be diluted again by the same blob.

### 37.2 The knob — two consts, three rewritten lines, one probe

`game_data.gd:2787-2788`, directly under the consts they modulate:

```gdscript
const MOD_BLOODY_MULT: = 2.0
const MOD_DEAD_MULT: = 2.0
```

Multipliers rather than new absolute chances on purpose: when the developer retunes `BLOODY_BRANCH_CHANCE`
in a future patch, `layer_diff.sh` sees the const move and our rate moves with it by the same factor, instead of
silently overwriting his number (§19.1/§27.1 shape). The three rewritten shipped statements are listed in
`lint-allow.txt` (mod-v31 section); `build.sh --deep` passes with them.

Cadence, from the measured model in the study (spawn director demand × the probe-verified ~30 entities/s clear
at hell 15, ×2 = the new default):

| state | Dead Branch | Bloody Branch |
| --- | --- | --- |
| tier 1, t=2 m, danger 1 | 96 s → **48 s** | 13 min → **6.5 min** |
| tier 1, t=10 m | 33 s → **16 s** | 4.6 min → **2.3 min** |
| tier 6, t=15 m, danger 12 | 13 s → **6.5 s** | 1.8 min → **54 s** |
| tier 16, t=20 m, hell 15 | 10 s → **5 s** | 83 s → **41 s** |
| tier 23, t=40 m, hell 15 | 8 s → **4 s** | 66 s → **33 s** |
| prop boxes | wood 1/35 → **1/17.5**, steel 1/20 → **1/10** (after the 0.95 / 0.82 power gate) | — |
| elite kill | — | 1/8.3 → **1/4.2** |

The first row is the honest limitation: a flat multiplier cannot fix the empty first minutes, because the whole
rate is driven by spawn volume (`demand = (1+t/170) × danger_rate × Σ(batch/every)`). Branches stay rare until the
crowd arrives. A *floor* (guarantee one branch by clock X s even at low volume) is a different knob and was not
asked for; §37.5 has the shape if it is wanted later.

### 37.3 Why the two knobs cost different things

**Dead Branch is self-limiting and that is what the ask needs.** Its handler (`main.gd:17832` ff.) walks
`DEAD_BRANCH_COUNT = 12` species from the stage's own spawn list through `spawn_enemy(mob, at, true)`. Those are
*plain* mobs, so they hit the crowd gate: `if not is_boss and enemies.size() >= cap + spawn_room: return null`
(`main.gd:7218`, `cap` = `MAX_ENEMIES` 120 desktop, `HORDE_CAP` 100 in a horde order, `CROWD_CAP_TOWER` on the
Tower; `spawn_room` is declared and never assigned, so it is always 0). On a full screen a Dead Branch therefore
spawns **nothing** — the ×2 cannot over-stock the arena, it only converts the empty-and-starving moments into
12 bodies around the player, which is exactly the melee-uptime case. The extras are `e.summoned = true`, and
`_drop_specials` returns at its first line for a summoned mob, so they **cannot roll more branches** — no feedback
loop. They carry `xp × (2 + time/BRANCH_XP_EVERY)`, so a livelier Dead Branch rate is also measurably more XP.

**Bloody Branch is not free.** All three `BLOODY_BOSSES` (`angeling` 2 200 HP, `vagabond_wolf` 3 000,
`bloody_knight` 5 000, before tier scaling) ship `"boss": "summoner"`, so `is_boss` is true: they bypass the crowd
cap and always spawn, and they keep summoning their own adds (`wolf` / `poring` / `raydric`) — more for the melee
bodies to eat, but also more bodies to path. The cost is the slot: `use_branch` does `if boss == null: boss = b`
(`main.gd:17819`) and both `runner` (Golden Poring, `main.gd:20544`) and Antonio (`main.gd:20558`) return before
their timer while `boss != null`. The slot is released when the boss dies (`main.gd:15567`), so the price of ×2 is
roughly "the Golden Poring / Antonio roll is frozen about twice as much of the run" — nothing else about them
changes, and on a stage whose own boss is alive the slot was already taken, so ×2 costs nothing there.
`if horde: bloody = 0.0` (`main.gd:17627`) still zeroes the roll inside a horde order and is deliberately not
scaled — a 0 × 2 is still 0.

**The `elif` coupling is negligible but real:** the Dead Branch only rolls when the Bloody one missed, so
raising Bloody to 0.0006 removes 0.06 % of the Dead rolls. At `MOD_BLOODY_MULT` up to ~10 that is still under 1 %.

### 37.4 Deliberately not touched

`DEAD_BRANCH_COUNT` (12 per use), the `BLOODY_BOSSES` pool, `BRANCH_BOSS_WARN` (the 1.2 s telegraph, `game_data.gd:6654` — a shorter
warning is a fairness change, not a rate change), `BRANCH_XP_EVERY` (`:6649`), `PICKUP_CAP.branch = 8` (a *merge* cap at
`main.gd:18712`, not a spawn refusal — 8 lying branches collapse into one pile; unreachable at these rates),
`special_mult`, `drop`, the fuse term, and `MOD_DROP_GLOW_MAX` (§32) which is what makes the 9th simultaneous
branch marker lose its glow. No setting the player owns is read or written.

### 37.5 Verification

- `./build.sh --deep`: lint clean (the three rewritten lines are the only removals, all three in
  `lint-allow.txt`), every override shadows a mounted member, pack `20 766 724 B`, sha `b2d2bc6fd87f4289…`;
  `main` / `game_data` deep audit lists only the pre-existing float re-wraps, so every new line reached the
  bytecode. **Not installed** (v30 still owes its play-test).
- New probe, printed on every branch *pick* and written to `user://mod_probe_branch.txt`
  (`./play.sh --probe`; `main.gd:17756` ff.):
  `bloody=3 mean_gap= 41.2s last_gap= 28.9s per_hour= 88.2 clock= 980s | dead=… [mult bloody=2.00 dead=2.00]`.
  Mean gap is an EMA (α=0.25) so the number at minute 20 describes minute 20, not the whole run; a rewound clock
  (new run) zeroes that kind's series. Read it against the §37.2 table: `mean_gap` for `bloody` at hell 15 should
  land near 40 s, not 80 s.
- Counting is at *use*, not at drop: a branch you never walk to is not uptime. `smoke_stats["bloody"]/["dead"]`
  (`main.gd:555`) remains the shipped counter and is bumped by the same call.
- In-game discriminator for the box term: a wood box run should read roughly **1 branch in 18 boxes** instead of
  1 in 35 — count on a Mining/box-heavy map, or simply notice the Dead Branch announcements during the first
  two minutes when boxes dominate.
- If ×2 is too loud, the ladder is `1.75` (the low end of the ask, "75 %") → `1.5` → `1.0` (shipped); if it is
  still too quiet, ×4 was read as "a boss fight about every other minute anywhere in the run".
