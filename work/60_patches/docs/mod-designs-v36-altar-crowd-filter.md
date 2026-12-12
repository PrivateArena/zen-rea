# §42 — mod v36 — Crowd-capped altar filter: spawn altars stop rolling while the map is full (built + installed `06cc0ea2230ad4d1…`)

Player report: "after taking 3 Thor altars the monster spawn amount seems to be capped, taking more doesn't
seem to increase more, so the amount of money and exp won't increase." The observation is right, and the
diminishing returns are real — but they live in the spawn director, not in the altars: the altar `spawn`
mods stack additively with no clamp, while the director's crowd cap silently drops the excess rate. v36
turns that observation into a filter — once the crowd is at `MOD_ALTAR_SPAWN_CROWD_AT` of the cap, every
spawn-increasing altar drops out of the roll and the slot goes to a reward altar instead.

## 42.1 The dead zone: why spawn altars stop paying at the cap

The altar side is linear. `thor` carries `spawn: 0.4` (`game_data.gd:12093-12098`), `freyr` `spawn: 0.3`
(`12114-12116`), `eir` `spawn: 0.3` at temple tier ≥ 3 (`12133-12137`). `Altars.mod("spawn")` is a plain
sum (`altars.gd:85`) consumed unclamped at the director rate (`main.gd:6663`, `× (1.0 + altars.mod("spawn"))`),
so three Thor altars = rate ×2.2. Nothing on the altar side diminishes.

The director side caps. `spawn_enemy()` enforces a hard crowd cap (`main.gd:7218`): `MAX_ENEMIES_DESKTOP = 120`
solo, `MAX_ENEMIES_COOP = 150` (`game_data.gd:14330,14022`), lowered to `CROWD_CAP_TOWER` 120/160 in tower
(`14345`) and `HORDE_CAP` 100/120 in horde (`12440`). At the cap every non-boss spawn is **dropped**
(`return null`). Before the hard cap, a soft fuse throttles: from `CROWD_FUSE_AT = 25%` of cap (`14336`,
`main.gd:7225-7229`) each plain spawn attempt must pay `_crowd_debt >= need` with
`need = min(CROWD_FUSE(4) + CROWD_FUSE_STEP(3) × (alive − soft)/(cap × 0.1), CROWD_FUSE_MAX(30))` —
1-in-4 at 30 alive, ramping to 1-in-30 near the cap. At 102 alive (0.85 × 120) the throttle is already
1-in-22.

Throughput is therefore `min(altar-boosted rate, cap/fuse-limited throughput given kill speed)`. Once the
map sits at the cap — which is where 3 stacked Thor altars put it in mid/late game — the extra rate mints
**zero** additional mobs, hence zero additional XP/zeny. The spawn side of thor/freyr/eir is dead weight
there; their *good* sides (thor +30% skill dmg, freyr +40% summon/homunc dmg) are what still pays.

## 42.2 The knob — one const, one insertion, one new function

`MOD_ALTAR_SPAWN_CROWD_AT = 0.85` (`game_data.gd:12202`, next to `MOD_ALTAR_W` so the odds probe extracts
it): the fraction of the live crowd cap at which the filter arms. 0.85 × 120 = 102 alive solo; 1.0 would
filter only at the hard cap, 0.5 roughly at the fuse start.

The insertion rides the shipped `skip` list inside `Altars.spawn()` (`altars.gd:501-509`): when
`_crowd_near_cap()`, every altar id whose `mods` carry a positive `"spawn"` key is appended to `skip`
before `Temple.draw()` runs. `Temple.draw()` already honours `skip` (`temple.gd:402` filter), and the
filter runs *before* the pity/fav narrowing (`temple.gd:403-409`), so a skipped altar cannot sneak back in
through constancy. `_crowd_near_cap()` (`altars.gd:570-581`) mirrors `spawn_enemy()`'s cap math exactly —
solo/coop base, tower/horde overrides.

Properties worth naming:

- **Data-driven** — no id list; any altar with a positive `spawn` mod is covered (thor/freyr/eir today,
  whatever the devs add later).
- **Dynamic** — evaluated per roll: when the crowd thins (kills outrun spawns), spawn altars are rollable
  again. Nothing is permanently disabled.
- **Bypassed by force** — karma's baldur/hel coin flip (`karma.gd:167`), net and debug spawns never
  consult the roll, same as every other roll-site knob (the `MOD_ALTAR_W` comment at `game_data.gd:12138`).
- **Zero rewritten shipped lines** — the `skip` build and the `Temple.draw()` call are untouched; no new
  `lint-allow.txt` rows.

MOD_TAG (`player.gd:37`): prefix `mod-v32` → `mod-v36`, token `altar_crowd=0.85` appended.

## 42.3 Measured, not guessed: the filtered roll replayed

Tooling in `work/logs/altar_odds/` (git-ignored, regenerable): `mk_probe.py 0.3.4.1` re-extracts
`ALTARS … MOD_KARMA_BALDUR` verbatim from the live tree (121 lines, now including
`MOD_ALTAR_SPAWN_CROWD_AT`), and the new `sim_crowd.gd` replays the base `Temple.draw()` roll — tier-0/3
pools, `MOD_ALTAR_W` weights, no prayers/recent/fit, the same base `sim.gd` measures — 200k picks per
scenario. Output kept as `odds_0.3.4.1_v36.txt`.

| tier | pool | filtered when capped | free% → capped% (examples) |
| --- | --- | --- | --- |
| 0 | 10 ids | thor, freyr | odin 19.14 → 24.53, loki 19.07 → 24.60, emperium 19.09 → 24.66, yggdrasil 9.57 → 12.32 |
| 3 | 12 ids (+eir, skadi) | thor, freyr, eir | odin 18.06 → 24.29, loki 18.13 → 23.76, eir 3.05 → 0.00 |

Spawn altars land at exactly 0% when the filter arms, the pool never empties (8-9 ids remain), and the
reward share of every remaining altar scales ×1/(1 − spawn share) ≈ ×1.29 at tier 0. Note the tier-0 pool
is **10 ids, not the 8 the `MOD_ALTAR_W` comment claims** — see §42.4.

## 42.4 Not done, on purpose

- **No `MOD_ALTAR_W` retune.** `freyr` and `ullr` carry no `temple`/`npc`/`karma` flag, so they have been
  rollable at default `w = 1.0` since they entered the table — the "8 ids / 29.4 total / 20.4% each"
  comment (and the 0.2.7-era odds files) predate them. The real tier-0 total is 31.4, so odin/thor/loki/
  emperium roll at ≈19.1%, not 20.4%. That is a balance decision for a play-test verdict, not a bug fix,
  so the comment stays and the drift is recorded here.
- **`hell_late.calm()` / `no_spawn` not covered.** Spawn mods are also dead while spawns are paused, but
  calm is a temporary late event and outside the report; the cap is the signal v36 keys on.
- **Waiting altars are not recalled.** An altar already on the ground when the crowd caps stays prritable;
  only future rolls are filtered.
- **No dedicated probe.** The effect is the *absence* of thor/freyr/eir offers while capped — visible in
  play, awkward to probe without instrumenting the roll itself.

## 42.5 Verification

- `python3 mk_probe.py 0.3.4.1 && godot --headless --path . -s res://sim_crowd.gd` (from
  `work/logs/altar_odds/`): filter holds at both tiers — spawn altars 0% when capped, pool ≥ 8 ids.
- `./build.sh --deep --install`: compiles; the audit's "lines to inspect" are all pre-existing knobs
  (§30 horde, §33 death anim, §34 emperium prizes) — nothing new from this change; pack 20,760,964 B,
  sha `06cc0ea2230ad4d1…`, installed into `user://patches/`.
- `./play.sh --status`: `patch_0.3.4.1.pck  19 MB  MODIFIED_our_edit  06cc0ea2230ad4d1…`.
- Play-test (human): stack Thor altars until the crowd pins, then watch which altars the director offers —
  at ≥ 102/120 alive no thor/freyr/eir should appear until the crowd thins below it.

## 42.6 Play-test verdict: the crowd arm never opened — v38 adds a taken-stack arm (built + installed `08977d7acb7ea163…`)

The 2026-12-12 play-test on the v37 build (`051416d9…`, the filter re-applied on official 0.3.6.1) reported the filter "didn't work": after 3+ spawn altars, thor/freyr/eir kept appearing in the rolls.
The code was not missing: the installed pack's sha matched `out/`, the probes proved it was the build that ran (last activity 11:29 vs pack 10:45), and decompiling the shipped `altars.gdc` back out of the pack shows `_crowd_near_cap()` and the `MOD_ALTAR_SPAWN_CROWD_AT` gate verbatim.
The gate simply never opened — its only arm keys on the live crowd (≥ 0.85 × cap = 102/120 solo), and the director's fuse makes that state rare for any build that can kill: from 30 alive every plain spawn attempt must pay 1-in-(4 + 3·⌊(alive−30)/12⌋), i.e. 1-in-22 at 102 and 1-in-25 at the cap, so the crowd equilibrates where spawn throughput meets kill rate — far under 102 for a competent build — and even a momentary pin re-arms thor the instant the crowd thins.
§42.1's premise ("the crowd sits at the cap") came from the original report's build; the filter keyed on the wrong signal for the general case: what the player stacked is the **taken spawn total**, not the current alive count.
v38 adds the second arm: `MOD_ALTAR_SPAWN_STACK_AT = 0.9` (`game_data.gd`, next to `MOD_ALTAR_SPAWN_CROWD_AT`) — when `altars.mod("spawn")` (the sum `take()` accumulates; thor 0.4 / freyr 0.3 / eir 0.3, so three stacks = 0.9–1.2, two = 0.6–0.8) reaches 0.9, the same skip-list filter arms regardless of crowd.
Sticky by design: past three stacks the marginal spawn rate mints no extra mobs in the fuse/cap zone (§42.1), so the slot belongs to a reward altar for the rest of the run; the crowd arm stays for the "map full without stacks" case (horde, events).
One line changed at the roll site (`if _crowd_near_cap() or mod("spawn") >= GameData.MOD_ALTAR_SPAWN_STACK_AT:`), zero rewritten shipped lines, zero new lint-allow rows; MOD_TAG `mod-v37` → `mod-v38` + token `altar_stack=0.9`.
Pack 23,004,868 B, sha `08977d7acb7ea163…`, installed; audit clean (altars/player/game_data: every source line present in the bytecode).
Play-test (human): take three spawn altars, then watch the offers — no thor/freyr/eir for the rest of the run, and the reward-altar share rises by the ×1.29 of §42.3 from the third stack on.

### 42.6.1 Simulated verification (headless) — and the float boundary it caught

The §42.3 tooling was extended for v38: `mk_probe.py 0.3.6.1` re-extracts the table (126 lines, both filter consts), and the new `sim_stack.gd` replays (A) the threshold boundary over taken-stack combos, (B) the tier-0/3 rolls free vs armed (200k each), and (C) 20 000 runs of 40 min, offer every U(60,90)s (`ALTAR_EVERY`), tier-0 pool, player takes everything — v36-effective (no stack arm) vs v38. Output kept as `odds_0.3.6.1_v38.txt`; exit 0, ALL CHECKS PASS.
The sim caught a real bug in v38 as first written: `0.3+0.3+0.3 = 0.8999999999999998 < 0.9`, so **freyr×3 / eir×3 never armed** (the run replay even showed a 4th spawn take slipping through; thor combos were fine at 1.1–1.2). Fixed with a 1e-6 slack at the roll site — one line, still zero rewritten shipped lines.
Measured: the armed roll drops thor/freyr/eir to 0.00% at both tiers (pool 10→8 / 12→9, never empty; reward share ×1.285 / ×1.321 ≈ §42.3's ×1.29). Run replay: arms in 98.3% of runs, p50 at the 3rd spawn take (15.0 min); spawn takes per run 7.04 → 2.98 (max 3); spawn offers after arming: **0**. The 1.7% never-armed runs are the binomial tail offered <3 spawn altars in 40 min — nothing to filter, not a failure.
Rebuilt + installed with the fix: pack sha `8774ce8b92d9d45b…` (CHANGELOG 2026-12-12, "mod v38 fix").
