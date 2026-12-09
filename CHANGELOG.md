# CHANGELOG — Midgard Survivors RE

What happened, in order, newest first. This is the **diary**: findings get written up in
`work/60_patches/docs/*.md` (numbered §, index in `work/60_patches/PATCH_SYSTEM.md`) or
`work/60_patches/SWORD_WINGS_FARM_GUIDE.md`, decisions and
procedure live in `AGENTS.md`, unfinished work in `PLAN.md`. An entry here says *that* it happened and points at
the section that explains *how*.

Every entry names the pack it produced (or "installed") so a sha256 from `./play.sh --status` can be traced back.
Never delete an entry; append above.

---
**2026-12-09** — **mod v33: altars spawn 7-10 tiles from the hero instead of 25-30 (built + installed `83fae819950bb7a5…`)** —
"about 1/2 of screen away … sometimes it spawns behind a wall or totally on the other side of the map". One
const was doing it: `ALTAR_DIST: = [25.0, 30.0]` (`game_data.gd:12067`), read by `Altars._free_spot()` as the
ring to sample. Full write-up **§39**.

**The shipped ring is not "half the screen", it is off it.** A tile is a world unit (`ro_map.gd:793
cell_center`), the hero walks 4 u/s (`player.gd:539`), so 25-30 tiles is **6.25-7.5 s** of running, and the
camera is a **30 °** cone (`main.gd:1566`) on a 9-70 unit boom: modelling the frustum against the ground plane,
an altar at 25 tiles is on screen in **13 %** of the bearings at the default field zoom (cam 42) and in **0 %**
at cam ≤ 24 — hence "other side of the map". **7-10 tiles** is 100 % of bearings at cam ≥ 30, 91 %/74 % at
cam 24, and 1.75-2.5 s of walking (§39.1).

**Why it is not closer than that, and why a run-through still cannot take an altar** (the player's own
"3 s to choose … no running through it isn't an issue", confirmed by the maths): the pick is a **stand-in**
channel of `ALTAR_CHANNEL 2.0` s inside `ALTAR_RADIUS 1.8` with `ALTAR_GRACE 1.0` before `ALTAR_DRAIN 1.0`
starts bleeding it. Crossing a 3.6-tile disc at 4 u/s is inside for **0.9 s** — it cannot fill. And
`ALTAR_MIN_GAP 4.6` > 2 × 1.8, so two waiting altars never share a footstep: the mis-pick the player asked
about is bounded by the *separation*, which is untouched, not by the spawn radius. Hence `MOD_ALTAR_MIN 4.0`
as the hard floor of the fallback rungs (§39.2).

**Shape: three consts, two rewritten lines, one new function, one new probe.** `MOD_ALTAR_DIST [7,10]`,
`MOD_ALTAR_WIDE 18.0`, `MOD_ALTAR_MIN 4.0` in `game_data.gd:12068-12081`, under the const they replace; the
shipped `ALTAR_DIST` stays at `[25,30]` and is still read as the outer bound of the last band and the radius of
the shipped 8-direction projection, which survives **line for line** as the last rung. `_free_spot()` is now a
ladder (7-10 → 7-18 → 4-30 → projection at 7 → shipped projection at 25), `_free_spot_aim()` takes the
closest of the 8 rays instead of the first and holds back a point the wall-snap dragged inside the standoff.
Only the two `_free_spot_try()` argument lists were rewritten (both in `lint-allow.txt`); the rest of the
function was moved, not edited. New `user://mod_probe_altar.txt`: `rung[…]=[a,b,c,d,e]`, `dist=`, `none=`,
throttled to `MOD_PROBE_MS` (§39.3).

**Verified by replaying the shipped search on the developer's own stage grids**, not by reasoning: the whole
placement path re-implemented in Python over the 19 real `assets/ro/maps/<map>.gat` walk grids that a `STAGES`
row names, 475 random hero positions, with the game's own filters (`find_point_around` 40 samples, 24
candidates, `walk_steps ≤ straight × 1.42 + 10`, `ALTAR_APART 9.0`, `span 40` reach BFS). **Rung 1 answered
475/475** — the tight ring is no harder to satisfy than the far one — distances 7.0-10.0 (p50 8.4), walk/straight
median 1.3 (same as shipped), zero lost altars. Second and third altars keep p50 12.2 / min 5.0 tiles of
separation, **0 % under the 4.6 floor** (§39.4).

Left as shipped: `ALTAR_RADIUS`, `ALTAR_CHANNEL`, `ALTAR_GRACE`, `ALTAR_DRAIN` (the pick itself),
`ALTAR_MAX 5` / `ALTAR_EVERY [60,90]` / `ALTAR_LIFE 120` (cadence — the altar is nearer, not more frequent),
`ALTAR_APART` / `ALTAR_MIN_GAP` (the anti-mis-pick rule), `ALTAR_WALK_MULT` / `ALTAR_WALK_SLACK` (the
no-altar-behind-a-wall filter) and every `spawn(force, where)` call that carries its own coordinates (§39.5).
**Play-test (PLAN §1)**: if an altar still reads as far, the probe answers before the const is touched —
`MOD_ALTAR_DIST` is one line: `[6,9]` tighter, `[9,13]` looser.

---
**2026-12-08** — **mod v31: the base legendary rate ×4 and the Unique rate ×4, and the 0.3.0 set-gate that had
**2026-12-08** — **mod v32: the base legendary rate ×4 and the Unique rate ×4, and the 0.3.0 set-gate that had
been eating a third of them (built + installed `b354ca450df12af9…`)** — the report was a feeling with two numbers
under it: "back then there were runs that I got 50-100+ legendary, now it feels a bit off", a 40:06 Mjolnir Dead
Pit · Hell 15 · Hard · Frenzy ×2 · Stalker clear carrying **Legendary (21)**, against about **7 pieces per 10 min**
now. Full write-up **§38**.

**Nothing in the rate table moved.** `LEGENDARY_CHANCE 0.0075`, `ELITE_LEGENDARY_CHANCE 0.0008`,
`LEGENDARY_MIN_TIME 200.0`, `HELL_LEGEND_* 0.0008` are byte-identical across all five pristine tags we hold
(`git show v0.2.3-decompiled … v0.3.4.1-decompiled`), and so is `ALTARS.loki.mods.legend: 0.005` — Loki has been
worth **+0.5 %** since 0.2.3 (§38.1). What 0.3.0 actually shipped is a *discard*, new in
`equipment.gd:861-867` with no 0.2.12 equivalent: a legendary picked from the general pool whose set is not
whitelisted for the current map (`STAGE_SETS`, 1-2 of the 15 gated sets) is thrown away with probability
`1 - LEGENDARY_REDIRECT` = **0.7**. Counted out of the live tables, not simulated: 60 of the 86 general-pool
legendaries are set pieces and 56 of those 86 are off-map on a typical stage, so 65.1 % × 70 % = **45.6 % of
general-pool wins are voided**, and that pool carries 70 % of all wins (`LEGENDARY_WEAPON_SHARE 0.3`) = **≈32 %
of every legendary a normal map produces never reaches the floor** (§38.2).

**The player's own diagnosis was right about the effect and wrong about the number, and both are recorded.**
"before, picking up Altar of Loki +2 %, now it's +0.5 %" — the HUD figure is `legend_bonus` (`hud.gd:3072`),
which is *additive*: `danger_legend(danger) + FEATURED_LEGEND` at `main.gd:2097` plus **0.005 per Loki taken**
(`altars.gd:596`). A +2 % reading is therefore four to five Loki altars in one run, which `ALTAR_MAX: = 5` still
allows and which the 0.3.0 `Temple.weight()` decays (`ALTAR_REPEAT_K 0.6` per copy already drawn, `ALTAR_LAST_K`
0.2 if it was last, four new tier-gated altars in the pool) now make rare. Stacking died; the value never lived.
The verdict stood anyway: *"only increase the base rate of legendary and unique gears, leave the altar alone to
keep changes minimal"* (§38.3).

**Shape: two consts, five rewritten lines, zero call sites.** `MOD_LEGEND_MULT: = 4.0` and
`MOD_UNIQUE_MULT: = 4.0` (`game_data.gd`, next to the consts they modulate) scale the shipped consts **in
place** — `LEGENDARY_CHANCE 0.0075 → 0.03`, `ELITE_LEGENDARY_CHANCE 0.0008 → 0.0032`, `UNIQUE_MVP_CHANCE 0.017
→ 0.068`, `UNIQUE_BOSS_CHANCE 0.0012 → 0.0048`, `KARMA_UNIQUE_CHANCE 0.017 → 0.068`. Not a multiplier at the roll
site, because the Bestiary odds panel reads those same consts (`bestiary.gd:987/989/1055`) and would print a
number the game no longer uses — the `MOD_REFINE_MULT` rule (§25): every percentage shown stays true.
`legend_bonus` is untouched, so **no altar is buffed here**, exactly as instructed. Verified by headless Godot:
`legend=0.03 elite=0.0032 mvp=0.068 boss=0.0048`; the `--deep` decompile returns all five lines as expressions
(`verify/rt/game_data/game_data.gd:11073`) because GDScript does not fold a const expression.

**Uniques are the coin knob, and that is the stated goal.** `LEGEND_COINS = {"legendary": 1, "unique": 3}`
(`equipment.gd:1332-1337`) — one Unique sold is three Altair coins, `LOADOUT_MAX_UNIQUE: = 1` means the second
one is worth nothing but coins, and Altair's Star Smith level 5 costs 3000 of them, so ×4 uniques ≈ ×4 the
biggest single coin source per MVP clear (§38.5). Left as shipped: the altar table, `LEGENDARY_REDIRECT`,
`LEGENDARY_MIN_TIME`, `UNIQUE_OWNED_MULT` / `UNIQUE_HELL_MULT` (they ride on top), `LEGEND_COINS` (§38.6).

**Play-test must be measured at a fixed map, danger, Hell and time.** `legend_chance` is one expression whose
base is now 4× while its bonus term is not, so a bonus-heavy deep-Hell build gains proportionally less than a
fresh one, and `LEGENDARY_MIN_TIME` still forbids any legendary before 3:20 — a 10-min run spends a third of
itself outside the window (§38.8). Two knobs are queued against the next verdict, not shipped (PLAN §1.5):
`MOD_LEGEND_MIN_TIME` (kill the 200 s lockout — the highest-value change for short farming runs) and the gate
itself, where `LEGENDARY_REDIRECT 0.3 → 1.0` is worth 1.47×, more than a third of the ×4. If 28-per-10-min overshoots, the
fix is one number on `MOD_LEGEND_MULT` (2.5 puts a 40-min run back at the remembered 50-100 band), not a revert.

**Housekeeping found while wiring the probes:** `MOD_PROBE_DIR = "user://"` is a *relative* path to GDScript, so
every probe opened relative to the **current working directory** — `play.sh` (cwd = repo root) wrote
`./saves/mod_probe_*.txt` (followed by `layer_env.sh`, §31) and `play.sh --isolate` wrote
`./work/70_play_userdata/mod_probe_*.txt` instead of the sandboxed `user://` it was built for; the engine's real
`user://` was never the destination. `play.sh --probe` had been finding the files only because it globs the
relocated `user://` too. Not fixed here (a path change is a behaviour change and §30's probe readings were taken
under it), recorded as PLAN §1.5; note that `godot --path X` does **not** move the project's data dir, so the fix
is to read `OS.get_user_data_dir()` at open time, never to bake a path in at pack time.
**2026-12-08** — **mod v31: branch cadence ×2 (built `b2d2bc6fd87f4289…`, NOT installed)** — the ask from the old
study on the two branches (`.scratch/OLD_SESSION_STUDY_bloody_and_dead_branch.md`) came back with a number:
"about 75 %-100 % increase so that uptime is higher and melee units can have something to attack". Shipped at the
top of that range: `MOD_BLOODY_MULT = 2.0` / `MOD_DEAD_MULT = 2.0` (`game_data.gd:2787`), three call sites scaled
in place — the kill roll (`main.gd:17624` + the `elif` at `:17631`, so Bloody and Dead) and the prop-box term
(`:17937`, wood 0.03 → 0.06, steel 0.06 → 0.12; a box never drops Bloody). Multipliers on the shipped consts, not
new absolute chances, so a developer retune of `BLOODY_BRANCH_CHANCE` moves our rate by the same factor instead of
being overwritten. Three rewritten shipped lines → three `lint-allow.txt` rows; the knob is applied **inside**
`any.call()`, i.e. before the crowd-fuse exponent, so a fused blob does not dilute the increase back out.

Two properties worth knowing before the play-test, both from the code, not from the model: the Dead Branch's 12
mobs go through the ordinary crowd gate (`main.gd:7218`, cap 120 / `HORDE_CAP` 100, and `spawn_room` is declared
and never assigned so it is always 0), so on a full screen a Dead Branch still spawns nothing — the knob converts
*empty* moments into targets and cannot over-stock the arena, which is exactly the melee-starvation case. The
Bloody Branch does get the crowd cap waived (`"boss": "summoner"` species), and while it lives it holds the `boss`
slot (`:17819`), which is the same flag that freezes the Golden Poring (`:20544`) and Antonio (`:20558`) timers:
×2 Bloody ≈ twice as much of the run with the runner timer frozen, nothing else about the runner changed. Analysis
and the cadence table: **§37**; new probe `user://mod_probe_branch.txt` (picks, EMA mean gap, picks/hour, both
mults) is read by `./play.sh --probe`; play-test row in `PLAN.md` §1.

---
**2026-12-08** — **mod v30: a shooter on its hold line is handed the dodges it is waiting for (built
`7aeed0798a9aae36…`, NOT installed)** — the report came back from the first play-test of v29: "I'm still seeing
the brown mobs that doesn't try to come to me", and "even if I remove the gear that procs Lex Aeterna, still same
issue". v29 was mounted and working (`play.sh --status` → `MODIFIED_our_edit ba22e63652a3da36…`); this was a
different mechanic, and two separate things were being seen at once.

**The stillness is the shipped ranged stand-off**, `enemy.gd:947-948` (pristine `:890-891`): any of the **23**
species with a `ranged` block has `move = Vector3.ZERO` while `dist < 0.7 × range`, i.e. **5.25 m** (`orc_archer`,
`skel_archer`, `dark_priest`), **5.60 m** (13 species incl. `live_peach_tree`, `observation`, `seeker`, `imp`,
`isilla`, `gazeti`) or **6.30 m** (7 incl. `kasa`, `alicel`, `beholder`, `wicked_nymph`) — the 3-8 m ring in the
screenshot. The release is the trap: `shots_missed` only rises when a shot **misses you** and one hit resets it
(`main.gd:10946`), so a player who tanks instead of dodging never produces the two misses and the shooters stay
parked at the edge of his kill zone for their whole life — while 13 of them sit on always-on spawn rows and the
director fires rings of 24. **The colour is the other half and needed no fix**: the Furia mix weight starts at
`0.2 + 0.6·k` and `rage_t` only accumulates inside `HORDE_AGE_NEAR` 14 m after `HORDE_AGE_FROM` 10 s, so a mob
under ~20 s of near-player time is at most 40 % red — brown-pink. The ring is brown because those mobs die young;
the red mobs are the melee ones that reached you, and the pale-cyan ones are the pale-blue species (`gazeti`,
`Color(0.6, 0.8, 1.0)`), not `freeze` — freeze would also zero `speed_scale` and hold a mid-walk pose. Checked and
cleared: `lex_aeterna` and Lich `coma` are damage amps only (`main.gd:7996-8016`), `def.color` is the
missing-art *placeholder* and never touches a batched sprite (`ro_visual.gd:143`), and charm's element tint is
`RoVisual`-only, so it cannot paint a horde mob at all.

Fix: one bool, two inserted lines, **zero `lint-allow.txt` rows**. `MOD_RANGED_PUSH = true`
(`game_data.gd:2746`, under the `RANGED_MISS_WALK` it substitutes for) plus `enemy.gd:945-946`, which sits
between the shipped `var rng` and the shipped hold test, repeats its predicate and hands the mob
`shots_missed = RANGED_MISS_WALK` — the same counter, the same release, one branch added.
It is a bool, not a distance, because the stand-off is *sticky*: `move` is zeroed the moment the mob crosses its
line, so a trigger placed inside that line (my first proposal, 3.0 m) is unreachable — any threshold at or beyond
`0.7 × range` cancels the hold outright and anything below it does nothing. And it is deliberately narrow, at the
player's request: `RANGED_MISS_WALK`, the dodge bookkeeping, the shot cadence and damage, `status`
(freeze / stone / stun / sleep), `snare`, `_rooted` and the `MobTraits.ROOT` species (`hydra`, `iceicle`, parked
by `enemy.gd:963-964` by design) are all untouched — those are gameplay for survive-and-knockback builds. Only the
voluntary stop is lifted.

`build.sh --deep`: lint clean, every override shadows a mounted member, `enemy: every source line present in the
bytecode`, pack 20 765 252 B. Analysis: **§36**; play-test row + the 30-second in-game discriminator in `PLAN.md`
§1. Trade-off to watch: the shooters now come into *your* melee — a tanky build that used to out-walk them will
take more contact damage.

---
**2026-12-08** — **mod v29: a Tide wave mob is un-killable for one frame (built
`ba22e63652a3da36…`, NOT installed)** — the ask was a diagnosis, not a knob: "mobs being somewhat banished with
brown/pink brown color (not red) and not being able to hit, they will stay there instead of marching towards me,
wasting a lot of time and kill" — which status effect is that?

**None that anyone applied.** The invulnerability ships with the `¡Marea!`/Tide order itself:
`horde_arcade.gd:575` spawns the band with `e.kyrie = 1e+30` — an infinite damage pool — and every hit is thrown
at that pool and dropped (`main.gd:8026`, `kyrie_soak` prints the pale "Kyrie" floater instead of a number). The
*only* line in the whole code base that ever releases it is inside the march branch of `Enemy.tick()`
(`enemy.gd:825-834`), which is also that mob's only movement (it walks along the band, never at the player, for
`run = A.tide_length / A.tide_speed` = 2.6 s). Two `return`s sit above it — `status != ""` (`:805`) and `_static`
(`:820`) — so a wave mob that is frozen / stunned / asleep, or whose randomly picked species is a `static: true`
def (`mob_tomb`, `peco_egg`, `bomb_poring`, …), never reaches the release and keeps the shield for the rest of the
run; `_end_order()` then clears the list and orphans it. The arithmetic guarantees it: a status lasts up to
`STATUS_MAX_TIME` 4.0 s × status-duration and re-arms after only `STATUS_RESIST_TIME` 3.0 s (`apply_status()` never
checks `e.kyrie`), so the wave's own 2.6 s of crossing never fits in a clean window. The colour is the kyrie wash
(`mob_renderer.gd:17`, `mix(col, vec3(0.86,0.94,1.0)·…, 0.38+0.14·pulse)`) over a pink/tan sprite — and it can
never be the Furia red, because a wave mob is a fresh spawn (`HORDE_AGE_TINT` 30 s) and rage ranks *below* every
DoT in `_update_tint()` anyway.

Fix, in the §32/§33/§34 shape: **three inserted blocks, ~28 lines, zero `lint-allow.txt` rows**. Two new consts,
`MOD_TIDE_UNSTUCK = true` and `MOD_TIDE_SHIELD = 0.01` (`game_data.gd:12511-12512`); one insertion in `_tide()`
after the shipped `e.set_kyrie(true)` that stamps `tide_due = w.time + MOD_TIDE_SHIELD` on the mob
(`horde_arcade.gd:577-580`); one insertion in `Enemy.tick()` *above* both blocking `return`s that drops the shield
when that deadline passes (`enemy.gd:802-804`). The gate is a meta only wave mobs carry, so the Kyrie oath pool
(`oaths.gd:53`, `max_hp * OATH_KYRIE`) is excluded by construction, and the `kyrie > 0.0` guard costs one lookup
per frame only for mobs that are already shielded.

The knob is **seconds from the spawn, on `World.time`** — the same clock the crossing consumes, so a pause or a
`freezes_time()` raid stops both together. Default `0.01` because that is what the player asked for ("is it
possible to make it last like 0.01 s?") and it is the floor: the release lives in `Enemy.tick()`, so the shield
dies on the mob's first tick = one frame, 16.7 ms at 60 fps; below that there is nothing left to win. Reference
points on the knob: `0.01` off in practice · `2.615` the shipped crossing (`A.tide_length / A.tide_speed`) ·
`8.6` crossing + one control-status · `1e+30` the shipped bug. What does *not* change: the wave still walks the
band, still turns pale for that frame, and `horde_arcade.gd:588-591` still takes `A.tide_pct` (40-55 %) of your
HP if one reaches you — the order becomes "shoot the wave apart" instead of "step out of the way", which is the
player's call, and `A.tide_*` itself is untouched. `MOD_TIDE_UNSTUCK = false` — or `./build.sh --restore` — gives
back the shipped behaviour line for line.

`build.sh --deep`: lint clean, every override shadows a mounted member, and the deep round-trip flagged only the
four pre-existing re-wrap notices — none of the new lines. (The first build of v29, `6d6e5c2715f31984…`, put the
deadline at `run + MOD_TIDE_GRACE 6.0` — i.e. it kept the crossing un-killable and only fixed the stall. Same
session, never installed, never play-tested; re-based onto the absolute `MOD_TIDE_SHIELD` above when the ask came
down to "how short can it get?", which a grace-after-crossing knob cannot express.) Analysis: **§35**; play-test
row in `PLAN.md` §1; side finding recorded so nobody chases it —
`main.gd:3759-3760` calls `set_kyrie(true)` for a `"kyrie"` net spawn extra without ever setting `e.kyrie`, so
those mobs get the pale *look* and no damage pool.

---
**2026-12-07** — **mod v28: the Kafra walk always offers the four blessings worth taking (built
`ec19f182a6245ca1…`, NOT installed)** — the ask was a pick list: Kafra walks in "every few minutes offering
blessings", and "set the other blessings to 0 %, keep only sweep, star, emperium, ymir … the rest won't as they are
not useful".

`core/kafra_walk.gd offer()` (`:186`) is not a weight table, so there is nothing to zero: it takes the shipped
`KAFRA_WALK.pool` of six ids, runs four *eligibility* gates (a cut already pending, no raid-supported stage MVP for
`ymir`, a runner already alive for `golden`), `shuffle()`s it and slices it, then prepends `"emperium"` — which is
why Emperium is card 1 of every offer and is not in the pool at all. `n` is 3 at Sage `kafra_walk` level 1 and 4 from
level 2 (`KAFRA_WALK.options` + 1, under a `mini(4, …)`), so with all six eligible each pool blessing sits at 3/6 =
50 % per walk, and `sweep`/`star` — the only two unconditional ids — can still be hidden by the slice.

Two insertions, **zero `lint-allow.txt` rows** (the §32/§33 shape): `const MOD_KAFRA_KEEP = ["emperium", "ymir",
"sweep", "star"]` in `game_data.gd:14160`, under the dict it names, and a gate in `offer()` between the shipped pool
and the shipped `shuffle()` — filter the pool through the whitelist, then `n = pool.size() + 1` so the slice cannot
cut a keeper. That is the "always show up" half and it degrades honestly: on a stage whose MVP the raid layer cannot
handle, `ymir` is still gated out by the developer's own check and the row is three cards instead of a padded four.
`MOD_KAFRA_KEEP = []` or `./build.sh --restore` gives the shipped 50 %-per-blessing lottery back.

Nothing was deleted from `KAFRA_WALK_OPTS` or `KAFRA_WALK.pool`: `mvp_raid.gd:1153` reads the `mvp_half` and
`valk_half` entries to print its own boss HUD line and `debug_menu.gd:17914` iterates the whole dict, so shrinking
the data would crash live code to save three unused rows of text. The three dropped blessings only stop being
offered — and Golden Porings in particular are untouched, because `main.gd:20507-20511` spawns them on
`RUNNER.check`/`RUNNER.chance` on its own schedule, the debug menu still has its button, and `pick()` still refreshes
a runner that is already alive. Cadence (`every` 240 s / 180 / 150, `start` 6 s at level 5) and the strength of the
four keepers (`emp_mult`, `ymir`, `star_*`, `strong`) are not part of this mod. No probe: the array `offer()` returns
*is* the visible card row, so the test is looking at the Kafra — see §34.5 for why that beat adding a writer.
Analysis: **§34**; play-test rows in `PLAN.md` §1; `wings_test/run.sh` re-run on the v28 layer → 0 failures, and the
built pack's own `game_data.gdc` / `kafra_walk.gdc` were re-extracted and decompiled back to the const and the gate.

**2026-12-07** — **mod v27: a killed monster vanishes instead of decaying on screen (built
`2663a435e47e73ae…`, NOT installed)** — the player's complaint about the death animation was both aesthetic
and economic: "it blocks the eyes, really annoying, and probably costs some performance". It does both. The
body is owned by *nobody* the moment it dies — every caller of `Enemy.die()` (`enemy.gd:1210`) has already
run `enemies.erase` + `mob_grid.gone` + `_clear_marks` (`World._kill` `main.gd:15193`, `_break_prop` `:17877`,
the pet roll `:18089`, `NetSync` `net_sync.gd:3222`) — and yet it stays in the scene for the length of its
`MOB_DEAD` frames (`ro_sprite.gd:50/:55` read the count and the RO-tick delay out of each mob's `.act` meta)
plus a 0.3 s `create_tween()` alpha fade, still `write()` into the MultiMesh batch every frame
(`mob_renderer.gd:392` → `mob_anim.gd:121`, or a whole `Node3D` plus up to five `Sprite3D`s for a prop /
elite-look / boss mob, `enemy.gd:370`). Alpha-blended billboards sort by distance, so a nearer corpse draws *over* the living mob
behind it — the "blocking", for a second, per kill.

Two consts in `enemy.gd` (the file they modulate, so **one** patched script this time): `MOD_NO_DEATH_ANIM
= true` frees the kill inside `die()` so the shipped animation lines below the gate are never reached, and
`MOD_NO_DEATH_ANIM_BOSS = false` lets a boss/MVP (`is_boss`, `enemy.gd:386/:403`) still play its death — one
body, and it is the run's punctuation mark. The gate is an insertion *after* the shipped state reset, so
`patch --merge` sees a plain insertion and v27 adds **zero `lint-allow.txt` rows** (§32 shape); `false` or
`./build.sh --restore` gives the shipped game back verbatim.

Freeing a dead monster is not new behaviour, only a routed one: shipped `World.banish_enemy()`
(`main.gd:7103`) already frees one with no animation at all. `queue_free()` is deferred to the end of the
frame, so the ~260 lines of `_kill` that still read `e.position` / `e.id` / `e.xp` after `die()` see a live
object, no `await` in the kill path crosses the free, and all 40 `instance_from_id()` sites resolve through a
validity guard (§33.3). Kill feedback that hangs off the *position* — loot, XP, `Vfx.column`, damage numbers,
the `die` sound — is untouched, and the coop peer now gets `"g"` instead of `"d"` (`net_sync.gd:1955`), i.e.
it too stops showing corpses. `mod_probe_enemy.txt` gains `corpses=N peak=N`, counted on **both** sides of the
knob, so the A/B measures what the toggle removes instead of what it leaves — the kind of question §32 had to
leave a [HYPOTHESIS].

Left alone on purpose (§33.5): player death, Doram summons (their own `RoVisual`/`_wither`), `Vfx.blood_spray`
(hit feedback, and the druid reads the blood), the death sound, and every player-owned graphics setting
(`fx_quality`/`perf_mode`/`adaptive_gfx`). Deep round-trip clean — the single flagged line is the
decompiler's own spacing. Analysis: **§33**.

**2026-12-07** — **docs: `PATCH_SYSTEM.md` split by topic into `work/60_patches/docs/*.md` (no pack
change)** — *(dated by the system clock; the two entries below say 2026-12-08, one day ahead of it)* — the single 135 KB findings file crossed a size where reading one finding meant scrolling past
thirty others. §1–§32 moved verbatim (byte-exact extraction, section numbers untouched) into 10 topic files:
`patch-layer-anatomy.md` (§1–§4 + the preamble), `pipeline-runbook.md` (§6/§10/§20), `balance-map.md` (§7),
`workspace-and-saves.md` (§5/§8/§31), `mod-designs-v1-v13.md` / `mod-designs-v17-v20.md` /
`mod-designs-v22-sword-wings.md` / `mod-designs-v25-v26-performance.md`, and `official-updates-0.2.x.md` /
`official-updates-0.3.x.md`. `PATCH_SYSTEM.md` survives as the §→file index (~100 lines, subsection-granular,
plus the supersession/threading notes), so the ~110 existing `PATCH_SYSTEM.md §N` references in `*.sh`
comments, `effective_*/**/*.gd`, `mod-*.patch`, `lint-allow.txt` and the READMEs keep resolving — none of
those files was touched. A verification script re-parsed the original into blocks and asserted every block
occurs byte-identically in its new file and that no line was lost or invented (1814/1814). `.gitignore`
re-includes `docs/*.md`; `AGENTS.md`, `PLAN.md`, `SWORD_WINGS_FARM_GUIDE.md` point at the new homes.

**2026-12-08** — **mod v26: the drop-marker glow gets a cap and a knob (built `f5e27bdfa399df37…`, NOT
installed)** — v25 play-tested: "10× better", but 100 mobs + a pile of drops still sat at 12-25 FPS and the
glow discs under the drops were the suspect. They are real cost: `World._drop_marker` (`main.gd:17279`) draws
a beam **and** a ground glow for every card/ore/branch/power/chest/coop pickup, and while the beam is capped
(`DROP_BEAMS_MAX = 8`) and gated on `own_fx_alpha`, the glow is an **unbatched** `Sprite3D` (a 128×128 radial
texture, `vfx.gd:2062` — unlike `Vfx._flat_add`/`Vfx.glow`, which go through the MultiMesh/`FxBatch`
batchers) plus an endless pulse Tween, one per item, until the pile is collected. Fix = two consts
(`MOD_DROP_GLOW`, `MOD_DROP_GLOW_MAX = 8`) and **three inserted lines** in `_drop_marker`; the shipped
glow/tween lines are untouched, so v26 adds **zero `lint-allow.txt` rows**. A `markers:` line in
`mod_probe_cards.txt` reports `glows/cap beams draw_calls fps pickups enemies` once a second, which is what
settles whether the discs are the cost: compare FPS against the same moment with `MOD_DROP_GLOW = false`.
Deliberately *not* done, at the player's request and now a house rule (**AGENTS.md** "Patch shape"): no
`Vfx._skip()`/`Vfx.quality` coupling (that would make their own Options behave differently because of us),
no new `memlog.csv` columns (two rewritten shipped lines for something the probe can carry), no touch to
`perf_mode`/`adaptive_gfx`. Analysis: **§32**.


**2026-12-08** — **the save moved to the HDD, and `play.sh` now archives it before every launch (no pack
change)** — follow-up to v25: 42 GB of profile writes per horde run was the developer's `Save.flush()` per
card copy (§30), so the 19 MB of hand-made progress now lives in `<repo>/saves/godot/app_userdata/Midgard
Survivors/` on `/dev/sdb3` instead of `~/.local/share` on the nvme. Done by
`work/60_patches/savedir.sh out|back|status`, which moves the data and puts back **directory** links for
`patches` (403 MB the game reads lazily), `shader_cache` (107 MB of compiled GLES3 shaders), `vulkan`,
`native` and `logs`. **Per-file symlinks were the idea and are wrong**: `Save.flush()` renames
`profile.tmp → profile.json` and `profile.json → profile.bak.json` (`save.gd:843/:845`) and
`_start_memlog()` renames `memlog.csv` (`main.gd:3402`) — POSIX `rename()` replaces the final symlink
instead of following it, so one save would have turned every link back into a file on the SSD and left a
frozen copy on the HDD. `layer_env.sh` now exports `XDG_DATA_HOME=<repo>/saves` when that directory exists,
so `play.sh`, `build.sh`, `update.sh`, `mod_apply.sh`, `--probe` and `--layer` all follow it with no flag
(verified: `--status` reads `state.json` through the link, `--probe` reads the probes off the HDD,
`mod_apply.sh --check` still 0/0/0); an explicit `XDG_DATA_HOME` wins, so `--isolate` is unchanged.
`play.sh` gained `--saves[=DIR]` / `--no-saves` (pre-pass, because every path is derived at source time) and
`--no-backup` / `--backups=N` / `--backup-dir=DIR`; the archive is taken **pre-launch** (nothing holds the
files — a copy taken mid-`flush()` can catch the tmp/rename swap) and again after a clean exit, excluding
the caches and the packs: 18 MB, 14 kept. Analysis: **§31**. Note for anyone tempted to reuse it:
`work/60_patches/.env_nojq.sh` is an unreferenced 2026-11-25 copy of `layer_env.sh` and still points at the
SSD path.

**2026-12-08** — **mod v25: horde card pickups - the pile is the amplifier, the save write is the cost (built
`9b1ae93a706f5b57…`, NOT installed; supersedes v24, which *is* installed)** — play-test report: horde hitches on
card drops, worst on pickup, "they get merged into eternal and this causes lag". Read every line on the path and
the v24 probe from the run that lagged: `other=40357` - **40 372 card copies in a 30-minute horde run (~22/s)**,
because `_drop_specials` re-rolls the card once per *packed* monster and `drop_rate()` carries the horde loot
term. Per copy the game did: `Save.flush()` = `JSON.stringify` + AES write of a **1 MB** `profile.json`,
`Player.recompute()` (250 lines), our own v17 probe file rewrite **plus a re-scan of all of `run_cards`** (~8×10⁸
dict reads per run, growing linearly - the "worse the longer I play" half), an emote node and a damage-number
popup; and for a merged pile, all of that in ONE frame. Fix: `_take_cards(id, n, at)` batches the whole pickup
(one recompute, one dirty flag, one probe, one label saying `Carta: X x12`), `Save.add_cards()` **stops
flushing** - it marks dirty like `add_zeny()` does and the existing 2 s debounce / `_notification` flush keeps it
durable (≈40 000 encrypted 1 MB writes per run → ≤0.5/s), `run_mvp_cards` replaces the probe's re-scan, and
`_card_stack_into()` makes a card that lands within `PICKUP_MERGE_CELL` of the same lying card join that pile
instead of spawning a Sprite3D + beam + glow + two tweens that the 0.5 s merge pass would delete anyway. The
merge itself is **not** loosened and `PICKUP_CAP.card` stays 12: merging later/less means more live nodes, more
tweens and the same copies spread thinner - the opposite of a fix. Analysis + the A/B bench
**§30**. Side finding worth remembering: the first draft of this was a `--hordefps-test cards` bench, and it
was deleted - `updater.gd _enabled()` is false for *any* `--` user arg, so **no developer `*-test` flag can ever
run against our mounted layer**; measurement is a runtime tap instead (`cardlag:` + `growth:` lines in
`mod_probe_cards.txt`, read with `./play.sh --probe`). New knobs `MOD_CARD_BATCH` / `MOD_CARD_STACK` /
`MOD_PROBE_MS`; `give_cards()` keeps one `net.send_got` **per copy** on purpose because
`net_sync._on_got("card")` is not cosmetic - it calls `World._take_card`, so a collapsed message would short a
co-op peer; and `_card_stack_into` only engages above `PICKUP_CAP.card`, because below it the shipped merge
pass leaves every copy where it fell and relocating one can put it out of reach. 7 rewritten shipped lines
listed in `lint-allow.txt`. Not touched (next suspects, see PLAN §2): `equipment.card_bag` growth
→ `has()`/`erase()` scans, and `RunSave` serialising the whole per-copy `player.cards` array every 15 s.

**2026-12-07** — **mod v24: re-applied on official 0.3.4.1 (built `498561a08e2836ec…`, NOT installed; supersedes
v23, which was never installed)** — 26 minutes after the 0.3.4 ingest the dev pushed another **delta**
(`patch_0.3.4.1.pck`, 83 members, **60** `.gdc`, same bridge). Two changes, both outside our 15 files: the horde
dynamic-difficulty governor gained a **kills-per-second** term (`HORDE_RETUNE_UP` 10.0 → 3.0, new
`HORDE_RETUNE_KILLS_UP 0.6` / `_DOWN 0.3`, `World._horde_tune()` now clamps HP growth when kills/s < 0.6 ×
`HORDE_KILLS_S`) and the loot-roll auto-pass option gained **«Pasar + únicos»** (`pass_all`) — the hotfix
re-ships three *bridge* scripts (`core/loot_roll.gd`, `ui/loot_panel.gd`, `ui/loot_roll_show.gd`), which is the
+3 members, and also shrinks the loot die and filters the window to rolls you actually wanted. `layer_diff`: +0/−0 members, 9
scripts changed, **no balance const the mod reads moved**. `patch --merge` applied **clean** — no hand resolution
this time; audit: 76 knob sites in the same function as `effective_0.3.4`, 0 moved, 0 lint gaps, 39 `MOD_*`
symbols with identical counts; `wings_test` 34/0. Only `MOD_TAG` changed (`mod-v24 on 0.3.4.1`) →
`out/patch_0.3.4.1.pck`, **86 members** (83 + the 3 bridge-owned knobs). Pipeline note: a **4-component version**
needs no code change — `vcmp()` is `sort -V`, so `0.3.4 < 0.3.4.1` and `layer_prev` still finds 0.3.4, and the
untouched bridge's 197-script decompile was reused, not redone. Analysis: **§29.5**.

**2026-12-07** — **mod v23: the mod re-applied on official 0.3.4 (built `019ceaad7ecb5676…`, NOT installed)** —
the dev folded the fat 0.3.0 content drop back into a **new bridge** (`bridge_0.1.273_to_0.3.1.pck`, 383 MiB,
13 057 members, **197** `.gdc`) and went back to a real delta patch (`patch_0.3.4.pck`, 20 MB, 80 members,
**57** `.gdc`, 50 of them shadowing the bridge) — so §27's "a patch is a full content drop now" lasted one
release. `./layer_sync.sh --ver 0.3.4` ingested both, decompiled 254 scripts with **0 failures**, assembled
`effective_0.3.4` (236 `.gd`, tagged `v0.3.4-decompiled`); the bridge is too big for `orig/` (`KEEP_MAX`) so its
provenance is sha256 `31d457ee25c44d53…`. `layer_diff`: **+65 members, −0**, 11 new scripts (all the horde
mode), 64 rewrites, and **no balance const the mod reads changed value** — 13 of our 15 files moved, so v23 is a
re-application, not a retune. `patch --merge` conflicted twice and both were resolved by keeping the dev's code
and moving the knob onto it: `Save.refine_wings()` gained a shipped "only the pair the class ranks first may be
purified" gate (`own_wings(cid).uid == uid`), which our pool re-label now feeds instead of replacing, and
`World._drop_specials()` lost the `* drop` term on the non-elite power-drop roll, which our single-roll knob now
follows (so `MOD_POWER_RATE` alone sets that cadence; drop-rate builds stop over-rolling it — 0.3.4 line added to
`lint-allow.txt` next to the superseded one). Proof: 74 knob sites in the same function as v22, 0 moved, lint
gaps 0, every one of the 39 `MOD_*` symbols present with the same count as in `effective_0.3.0`, and
`wings_test/run.sh` — which had been testing `effective_0.3.0` because `gen.sh` hardcoded it; it now reads
`state.json` and cuts `own_wings()` in — 34 assertions, 0 failures on the 0.3.4 text. Build: 15 scripts compiled
onto `orig/patch_0.3.4.pck`, **83 members** (the 80 plus the 3 bridge-owned knob scripts `temple`/`tower_events`/
`tower_traps`, which land in our pack as new members). Analysis: **§29**; play-test list rewritten: `PLAN.md` §1.

**2026-12-06** — **mod v22: Sword Wings unbound, feathers follow the class, wings sellable (built `6d29644d70a31438…`,
NOT installed)** — the player's complaint: 0.3.0 bound each `sword_wings` pair to the class that cleared the Tower,
locked the pair to that class, kept the Valkyrie feather level with it, and the one-shot `_bind_wings()` migration
(`save.gd:473`) handed the loose pairs to the highest-Rebirth classes on the first load — Thief and Summoner ended
up on weak wings. Four knobs in `game_data.gd` (`MOD_WINGS_FREE` / `_TRANSFER` / `_SELL` / `_REAWARD`): any class
can wear any pair (`Save.wings_of_class` is the single choke point, `save.gd:513`), the class keeps its `+N` when
the pair changes (`Save.wings_give()`, hooked into `set_loadout_slot` and into the Valkyrie purify path), wings
sell from the Kafra (both shipped blocks lifted; a pair someone still wears and the run-end grid stay protected),
and a class that owns no pair can win one again at the next Naght Sieger. Three shipped lines rewritten (all in
`lint-allow.txt`), everything else insertion; `wings_test/run.sh` extracts the live wings block out of `save.gd`
and runs 30 headless assertions on the transfer accounting — it also closes a shipped hole: `refine_wings()` paid
from `wing_feathers("")` = the global feather sum for any untagged pair. Analysis: **§28**; player rules and the
save-repair steps: `SWORD_WINGS_FARM_GUIDE.md` §13.

**2026-12-05** — **Official update 0.2.12 -> 0.3.0 handled; mod re-applied as v21 (built `a77cf1472c01f7ef…`,
NOT installed pending the play-test)** — the patch pack is **187 MiB / 3 194 members / 152 `.gdc`**: a patch is no
longer a thin hotfix on top of the bridge, it now re-ships *more* scripts than the bridge (142). Full write-up
**§27**. `state.json` keeps the same bridge (`0.2.11`, same sha), so `layer_sync.sh` needed no change and the
kind-aware dir naming did its job: `effective_0.3.0` = 225 `.gd` (was 180), 152/152 decompiled, 0 failures, tag
`v0.3.0-decompiled`. Dev churn where our knobs live: `main` 5 370 / `game_data` 4 331 / `player` 2 750 lines,
45 new scripts, **every const the mod reads unchanged** — the three merge conflicts were all structure:
(a) `CARD_LUK_BONUS 0.02 -> 0.008` broke an insertion's context line;
(b) **the altars' weighted roll was deleted out of `Altars.spawn()` and moved into the new `Temple`**
(`core/temple.gd`): pool now tier-gated (`gods(t)`), weight = `w × fit(0.45–1.9 by build) × repeat-penalty ×
prayer`, plus a 4-draw pity; `patch` had re-flowed our lines into the unrelated new `build_fit()` — removed and
re-pointed `MOD_ALTAR_W` at `Temple.weight()`'s base `w`, which `draw()` reads twice. Two `lint-allow.txt` rows
`SUPERSEDED`, one added. Realised share of "useful" altars 96.8 % -> **86.0 %**, and the whole delta is the two
new ungated gods (`freyr`, `ullr`) taking 6.4 %; left at shipped weights so new content can be play-tested;
(c) `hell_late.shadow_down()` now takes `World.drop_rate(p)` (drop_find + ein_drop × featured × horde) instead of
the inline drop-find term — our `×2.4` rides on top, so during a featured/horde window the MVP roll saturates at
1.0. `audit 2`: 61 sites in the same function as in `effective_0.2.12`, 4 "moved" = one rename
(`take_damage` -> `_take_damage`). `build.sh --deep` clean. `MOD_TAG` now also reports the two hand-retuned knobs
that had drifted out of it: `crumb=1.25`, `choice_w@luk42 -> [0.01,20,47.5,32.5]`. **Play-test debt is four
releases deep**: v21 = v18 + v19 + v20 + this port, none of which has been played.

Also this date: **AGENTS.md split** — the `## Log` diary moved here, the ordered todo list moved to `PLAN.md`, and
AGENTS.md is procedure only (runbook, target facts, state map, house rules).

---
**2026-11-29** — **mod v20: the power-drop mix (built `e92d36207f20de85…`, NOT installed pending the
play-test)** — player: Frozen Rose and Token of Siegfried are negative-value drops (the freeze walks the crowd in
slower = fewer kills; 2.5 s immunity swallows the on-hit procs a tank build stands still to proc). Both to **1 % of
the power drops you pick up**, Bubble Gum + Berserk Potion to 49 % each. Full write-up **§26**. `chance` in
`POWER_DROPS` is a *per-kill* probability, not a share, and only **one** of the three spawn sites reads it: an
elite kill (`main.gd:14642`) and a broken prop (`:14867`) pick the id with `keys().pick_random()` = 25 % each, so
editing the const alone would have left half the drops wrong, and setting it to `0.01` would have made Frozen Rose
28× *more* frequent. All three sites now go through one weighted picker `mod_power_pick()`, with the mix in
`MOD_POWER_W` (percent of drops, sums to 100) and frequency kept separate in `MOD_POWER_RATE` (1.0 = shipped). The
four independent rolls + `break` became one roll over `mod_power_chance()` = `1 - Π(1-chance)` — provably the same
event even through the fused-crowd `any()` (`P(none) = Π(1-any(p)) = (Π(1-p))^fused`), measured identical to 9
decimals at fused 1/2/8/30 in `work/logs/power_mix/` (verbatim extraction, 1 M draws: picker = 48.99/1.00/49.01/1.00
against 49/1/49/1). Per kill: bubble_gum ×1.35, berserk_potion ×2.31, the other two ×0.047 (21× rarer); 1 power drop
per 606 kills, so ~0.17 Frozen Rose per 100k kills instead of 3.5. New probe `user://mod_probe_power.txt` from the
single choke point `_drop_power()`. 6 `lint-allow.txt` rows (the removed `for id` loop + the two `pick_random()`
calls); `mod_apply.sh --check` 0/0/0 with 50 old sites, `build.sh --deep` clean (`main: every source line present in
the bytecode`), shadow audit clean. Untouched: the `chance` values themselves, `POWER_ELITE_CHANCE`, `PROPS[].power`,
`special_mult`, durations/mods/radius, `LEGEND_POWERS`/`SKILL_POWERS`, `debug_menu`.

**2026-11-29** — **mod v19: the level-up rarity ramp (built `f3968144486ad448…`, NOT installed pending
the play-test)** — player: v4's `[52,27,15,6]` is still too mild; want Común 0.01 % and Rara 5 % *once luck has
climbed to 42*, the rest to Épica + Legendaria. Full write-up **§25**. The shipped luck term could never do
it: `minf(w[0] - 20.0, CHOICE_LUK_SHIFT 1.2 * eff_stat("luk"))` floors Común at 20.0 weight (16.8 %), rescales
the other rows by the literal `30.0` so the **total weight is not preserved**, and with our weights saturates at
luck 26.7. So those 4 shipped lines are replaced (new `lint-allow.txt` rows, left in the source as a comment)
and luck now ramps the **profile**: `lerpf(MOD_CHOICE_W, MOD_CHOICE_W_MAX, clampf(luk/42, 0, 1))` with
`MOD_CHOICE_W_MAX = [0.01, 5.0, 47.495, 47.495]` — read straight as percentages, they sum to 100 and the roll is
`w/Σw`; even Epic:Legendary split per the ask, retune by moving the last two rows. `42.0` is in `eff_stat`
units = the shipped ceiling `(70-20)/1.2 = 41.7` = a **real LUK 74** (`_capped` charges `OVERSTAT_EFF 0.5` past
`MAX_STAT 10`). Measured with the real function body + the shipped prefix-sum roll, 200 k rolls per luck
(`work/logs/choice_odds_v19/`, verbatim extraction by `mk_probe.py`): target cell exact — 0.0100 / 5.00 /
47.495 / 47.495, i.e. **1 Legendaria every 2.11 offers** and v19 ≥ v18 on the top two tiers at every luck.
Probe `mod_probe_choices.txt` now prints the *blended* weights + the luck (`weights=[0.01, 5.0, 47.495, 47.495]
luk=70.5`), because `MOD_CHOICE_W` alone no longer describes an offer. Flagged for the play-test: every
Legendaria also carries the shipped `all_stats: 1` (`player.gd:6342`), so ~240 all-stat points per run instead
of ~50 — that is the dominant power effect. `mod_apply.sh --check` 0/0/0, 50 old sites (the 51st was the probe
line, which no longer mentions `MOD_CHOICE_W`) + 4 `new?` sites all in `_roll_rarity()`; `build.sh --deep`
clean, `player: every source line present in the bytecode`; shadow audit clean.

**2026-11-27** — **mod v18: Satan Morroc spawn chance (built `e76c6c75432c6870…`, NOT installed pending the
play-test)** — player asked how the +5-levels MVP is rolled. Full path written up as **§24**: it is
`MorrocEvent`, not `game_data` spawn tables — one fixed `randf() < MORROC.chance 0.35` per run
(`morroc_event.gd:235`, called from `start_run`), then a 300–360 s window, a **hard deadline** at stage-MVP
minus 120 s, a 5 s retry against `_can_start()` (raid/boss/**elite**/golden poring/quest/downed) and an
open-arena search (radius 15, fallback 10). Not hell-scaled, not pity-driven, sticky across save/resume.
Measured the arena term off the shipped `.gat` grids: 98 % on open fields but 46 % in Mjolnir Dead Pit /
61 % Cursed Abbey ⇒ **16–35 % per run**, and **0 %** in any region whose `min_danger < 5` (Prontera, Payon,
Alberta and — ironically — **Morroc**: Pyramid/Ant Hell) at default difficulty. One knob
`MOD_MORROC_SPAWN 2.0` at the only two read sites (`:235` normal, `:281` endless re-roll) ⇒ 35 → 70 % per
run, endless 1/500 s → 1/410 s. 2 line rewrites (+2 `lint-allow.txt` rows), const is pure insertion,
`mod_apply.sh --check` 0/0/0 with 51 old sites + 2 new ones in the right functions, `build.sh --deep` clean.
Deliberately untouched: the `danger ≥ 5` gate, the one-per-run limit, the arena radius (smaller arena = a
worse fight).

**2026-11-26** — **mod v17: MVP-card-only odds (built + installed `77100149e20fbc9f…`)** —
play-test report: ~7 MVP cards per run at Hell 15 / Oath 40, wanted ≥ double, nothing else touched. One
knob `MOD_MVP_CARD_MULT 2.4` (§23). Three findings: a boss MVP card is **not** difficulty-scaled
(`main.gd:12843` computes `× danger_cards()`, `:12852` overwrites the whole value with `MVP_CARD_CHANCE`, so
Hell 1 and Hell 15 are both 28.5 %); in hell the kill's card is re-rolled out of a stage pool that excludes
MVP mobs (`_stage_cards:5663`), so the gate is the **final card id** (`is_mvp_card`, 26 ids) and not the mob
kind, otherwise the boost would land on stage cards; and neither pity path can hand out an MVP card
(`BOSS_CARD_PITY` skips MVPs, `MVP_SUMMON_CARD_PITY` arms only for the raid *adds* — measured 0 MVP cards in
all 25 `RAIDS` pools), so `_fight_card` and both pities stay as shipped. Applied at the only two sites that
use `MVP_CARD_CHANCE`: `main.gd:12894` and `hell_late.gd:342` → per MVP kill 0.285 → 0.684, per shadow
0.071 → 0.171, i.e. expected 7 → 16.8/run (a hair less in practice: pride ×2 / Bubble Gum ×2 then saturate at
1.0, which makes those kills guaranteed cards). New probe `user://mod_probe_cards.txt` counts real pickups per
run off `run_cards`. Pure insertion at all three sites (`lint-allow.txt` unchanged), format strings exercised
under headless 4.7.2 (`work/logs/mvp_cards/`), `mod_apply.sh --check` = 0/0/0 with 51 old knob sites intact,
`build.sh --deep` clean. v17 also carries the never-play-tested v16 port — the play-test covers both.

**2026-11-25** — **Official update 0.2.7 -> 0.2.12 handled: the layer model changed, the pipeline was
rebuilt around it, mod re-applied as v16 (built `55ab9e01a28f29c0…`, NOT installed pending play-test)** —
the update is **bridge `0.2.11` (228 MB, 9 966 members, 142 `.gdc` = every script) + patch `0.2.12` (174 KB,
1 `.ctex` member, 0 scripts)**, and `state.json` grew a nested `bridge` key. Full write-up **§22**.
Pipeline (`1bce631`, `82e1a02` + review fixes): `layer_env.sh` now derives a **layer manifest** from
state.json (`layer_state` via jq with an awk fallback, `layer_manifest`, `layer_listings`, kind-aware
`layer_src_dir`/`layer_raw_dir`, `vcmp`, fixed `layer_ver`/`layer_prev`); `layer_sync.sh` ingests **every**
mounted pack in mount order, dies on a partial mount set, keeps the patch pack in `orig/` always (it is
`build.sh`'s base) but records the bridge by sha256 only, and writes the tracked provenance pair
`work/logs/layer-manifest-<ver>.tsv` + `layer-hashes-<ver>.txt`; `build.sh` gained a **shadow audit** (every
shipped `.gdc` must shadow a member of base/bridge/patch — fail closed); `play.sh` reads the same manifest
(no more hardcoded bridge name/sha/listing). Ingest: 142/142 decompiled, 0 failures -> `effective_0.2.12`
(180 `.gd`), tag `v0.2.12-decompiled`. Dev churn 0.2.7 -> 0.2.12: 65 scripts changed (`game_data` 1 381,
`main` 1 564, `player` 681 lines), 5 new (`rebel`/`thief_arts`/`job_board`/`kafra_walk`/`build_card`), 0 gone,
every const the mod reads unchanged. `mod-latest.patch` merged with **1 conflict** — 0.2.11 turned
`GACHA.dupe_coins` into a per-rarity refund dict (+ `gacha_refund()`), so the gacha-odds hunk lost its context
line: kept the dev's dict, moved only the odds. v16 = pure port: **51/51 knob sites in the same function, the
set of added code lines identical to v15 (276)**, `MOD_TAG` -> `mod-v16 on 0.2.12`. Also **v15 play-test
data is in**: `gap=8.9 floors`, emperium 39/69 events (56.5 %) and 688 mechanics hits / 102 capped / worst
0.50 x max_hp — the v15 cadence hook and the cap both behave exactly as designed.

**2026-11-23** — **mod v15: Emperium in both places (built `e9e9d9c422cd1297…`, installed and play-tested — see the 2026-11-25 entry)** —
three player findings verified in code and written up as guide §11: (a) the floor-100 Naght Sieger **does** hand out Sword Wings —
not from the 5-roll `treasure` chest (that one still cannot) but from the scripted `_award_tower_wings` 1.6 s later
(`main.gd:12147-12151`, `:12243-12265`), `slots 0` = **+30 %**, once per class forever (`_wings_due` `:12234`); (b) wings are shown as
**"Mítico"** — a UI grade above Único/Legendario keyed on the `wings` flag (`menus.gd:10134-10142`), there is no `mythic` data field, and the real reason
autosell misses it is auto-equip before the sell gate: a second tier-3 pair with the wings slot filled **is** sold by "Moradas" (`equipment.gd:1169`, `:1281-1283`)
— so unchecking it is mandatory for the farm; (c) the Emperium **altar** (`ALTARS["emperium"]`, `game_data.gd:8814`) is the channel-on-it Emperium
(2 s hold, `EMPERIUM_GUARDS` 5 elites) and its "Treasure Box del MVP" is a 3-roll **bonus-2** chest (`altars.gd:796`), i.e. a normal-pool
mint of the +60 % pair. Two balance changes: `MOD_ALTAR_W` emperium **0.8 → 6.0** (3.3 % → 20.4 % of altar spawns, reward pool 91.9 %,
measured 200 k rolls `work/logs/altar_odds/odds_0.2.7_v15.txt`) and new **`MOD_EMP_EVERY 9`** — a hard ceiling on the tower trial spacing,
because weights alone are capped by the `floor % 10 == 5` gate + pick()'s no-repeat rule (v14 = 24.4 floors). Hook in `tower_run.gd:576` asks
`emp_due(floor)` on **every** floor; MVP floors are dodged by firing one floor **early** (firing late locks the phase → flat 10.00). Measured 2 M floors of the
real gate + real pick() (`work/logs/emp_cadence/`, now git-tracked): **shipped 59.9 → v14 24.4 → v15 8.89 floors/trial** (median 9, worst 9), and the other
five events recover (1.18 → 1.75 per 100 floors). Probe line gained `gap=<x> floors`. `MOD_TAG` v14 → v15; 3 `lint-allow.txt` rows (2 rewritten shipped
lines in `tower_run.gd` + the superseded tag string). `./mod_apply.sh --check --build --deep` = exit 0, 0/0/0.

**2026-11-23** — **mod v14: Emperium event odds (built `6122aba72cdd3933…`, superseded by v15)** —
player hit a bug-made `slots=3` Sword Wings (+60% = `ITEM_TIERS[slots].mult` × base mods); full forensic write-up
in `work/60_patches/SWORD_WINGS_FARM_GUIDE.md` (§1-9: the `roll_item` bug, why auto-sell missed it, the run-clock
math, tower chest sources, per-class odds, the idle-the-clock farm). §10 = this release: 4 new knobs in
`core/tower_events.gd` — `MOD_EVENT_W {emperium:9}` (pick() → `_event_pick`: 20% → 69.2% per event floor,
16.7% → 40.9% long run = one per ~24 floors), `MOD_EMP_GROW 1.4` + `MOD_EMP_TIME 15` (check gate was
0.7/1.19/2.02/3.44/**5.85**× own avg DPS in 10 s → now 0.47/0.65/0.91/1.28/**1.79**×) and `MOD_EMP_PRIZES
[5,7,9,12,16]` → P(wings)/chest 5.4% → 25.5%. One shipped line rewritten (`return str(pool.pick_random())`),
2 `lint-allow.txt` rows, `MOD_TAG` v13 → v14 in `player.gd:29` + `enemy.gd:218`. Probe `user://mod_probe_events.txt`.
`./mod_apply.sh --check --build --deep` = exit 0, 0/0/0.

**2026-11-22 ** — **Documented the "+60 % Sword Wings" case → `work/60_patches/SWORD_WINGS_FARM_GUIDE.md`.**
Player-reported 2×-mods wings (dmg/hp 0.3→0.6, aspd/haste 0.2→0.4, move 0.1→0.2) is *not* a second item:
there is exactly one `slot: wings` def (`sword_wings`, `game_data.gd:7258`) and `_base_mods`
multiplies every mod by `ITEM_TIERS[it.slots].mult` (`equipment.gd:596`, mults 1.0/1.3/1.6/**2.0**).
Root cause = loot-pool bug, live and unfixed 0.1.273→0.2.7: `roll_item`'s pool filter excludes only
`legendary`/`face`/`rank > max_rank` (not `wings`/`bound`) and `if bonus > 0: n = maxi(n,
CHEST_MIN_SLOTS=3)` makes the chest-bonus param double as the tier index (`equipment.gd:712-761`), plus it
attaches a purple `trait` that `can_trait()` would refuse — the fingerprint on the tooltip. Gate:
`max_rank = 1 + int(run_time/180) + bonus >= 99` ⇒ **17 100–17 640 game-seconds in ONE run** (clock is
per-run, `time = 0.0` in `start_run` `main.gd:1374`; tower entry calls `start_run` ⇒ **unbankable outside
the climb**, tower runs are never save/resumed `run_save.gd:66-69`), and only `bonus >= 1/2/3` chests can
carry it — the Naght Sieger `treasure` chest cannot (forced legendary branch → `make(pick, 0)`). It survived
the player's *autosell_purple* only because `receive()` equips before the sell gate (`equipment.gd:1151-1169`).
Guide contains the idle-the-clock exploit (no idle timer/AFK kick/difficulty ramp; menus + window-minimise DO
stop it; ×2 = 2 h 25 m real), per-class odds (1.5–2.5 %/roll), and a v13 knob sketch (lower `rank 99→6` +
`MOD_ITEM_W` appended at `equipment.gd:726`). **No code or pack changed.**

**2026-11-21** — **Update pipeline scripted (§20)**: `work/60_patches/{update,layer_sync,layer_diff,mod_apply}.sh`
+ `layer_env.sh`, git-tracked. `./update.sh --deep` now does ingest→report→re-apply→build; guards for GDEC
(encrypted) packs, unknown bytecode rev, re-ingest, already-modded tree; `mod_apply.sh` audits that every
`MOD_` knob landed in the same function as in the previous layer (exit 3 = hand resolution needed). Verified
by re-applying onto a scratch copy of `v0.2.7-decompiled`: 0 conflicts / 0 moved sites / 0 lint gaps, tree
byte-identical to the one the installed pack came from. Trees also cleaned of stray `.gdc`/`.gd.uid`.

**2026-11-21** — **Official update 0.2.4 → 0.2.7 handled (mod reinstalled as v12, pack
`c632e8c42475eca2…`)** — second live run of the §10/§14 recipe, full write-up §19. Updater deleted our
modded pack again; decompiled 101/101 scripts of `patch_0.2.7.pck` (rev 101, unchanged) →
`effective_0.2.7/` (175 `.gd`, 4 new: `wb_portal`/`world_boss`/`world_chat`/`harmony_view`), tagged
`v0.2.7-decompiled`; `mod-latest.patch` applied with **1 conflict** — the dev rewrote the Star Crumb roll to
`_hits(star_crumb_chance(e) * drop, fused)` (fused crowds roll per monster) and added a 4th crumb source
`GOLD_PORING_CRUMB 0.05`, so `MOD_CRUMB_MULT` now sits at both sites. `--deep` round-trip: every source line
present in the bytecode, all 11. Also found: `orig/patch_0.2.5.pck` is an **encrypted download** (`GDEC`,
`updater.gd _decrypt`/`PATCH_KEY`), not a format change — copy packs from `user://patches` only after a mount.
Dev nerfed `KARMA_UNIQUE_CHANCE 0.06 → 0.017`; new content = world bosses (`WB_*` + 6 chest grades),
combo system, 3 maps (§19.3).

**2026-11-21** — **mod v11: altar odds** (built `f1fc44fa1aedba9b…`, superseded by the 0.2.7 port). Random altars are
one weighted roll in `core/altars.gd spawn():240-252` over the 8 ids without `npc`/`karma`; Baldur/Hel are a
separate 50/50 karma spawn (`karma.gd:167`), so they needed their own knob. `MOD_ALTAR_W` (override map read
at the two `get("w", 1.0)` lines) 6.0 for odin/thor/loki/yggdrasil (24.2 % each) vs 0.2 for
freyja/niflheim/valkyrie/emperium (0.8 % each) → useful altars 45.2 % → 96.8 % of spawns; Baldur : Hel
50/50 → 75/25. Measured 200 k rolls of the real loop + real consts (`work/logs/altar_odds/`), documented
§18. game_data.gd is pure insertion; 3 rewritten lines in `lint-allow.txt`; MOD_TAG → v11.

**2026-11-20** — **mod v8** (pack `41fa493c…`): Star Potential. `MOD_CRUMB_MULT 2.5` at the single
crumb roll site (`main.gd:11685`, MVP/Hel/hell scale together, Hell-10 gate kept) and the tier odds
`MOD_POT_UP [0.30,0.18]` / `MOD_POT_SAME 0.7` / `MOD_POT_PERFECT 0.3` in `Potential.roll`
(`core/potential.gd:124`). Measured with the real `roll()` under Godot: rerolls Raro→Legendario
35.7 → 10.1, 3-of-3 legendary lines 4.2 % → 47.9 %, so a 3-lock grind costs ~101 crumbs instead of ~357
under the **shipped** prices (1/4/7/10 per roll) — reroll *prices* deliberately left alone (maintenance;
v7 had changed them, reverted). Mod is now 7 files, +214/−10, 10 replaced shipped lines in `lint-allow.txt`.

**2026-11-20** — **Official update 0.2.3 → 0.2.4 handled; mod reinstalled as v6**
(pack `bfc81d3a…`, 168 members). The updater deleted our modded `patch_0.2.3.pck` *and* wiped
`patches2/`, so pristine packs now live only in `work/60_patches/orig/`. Decompiled the new layer
(87 scripts, `--decompile --bytecode=4.5.0-stable`, 0 failures) → `effective_0.2.4/` (171 `.gd`, 4 new:
`souls`/`soul_icon`/`perf_watch`/`bestiary`), tagged `v0.2.4-decompiled`; `mod-latest.patch` re-applied
with **0 conflicts** (dev rewrote `player.gd` 291 lines, `tower_run.gd` 51, `tower_events.gd` 4;
`enemy.gd`/`tower_traps.gd` untouched; 104 of 167 scripts unchanged). Added **`MOD_XP_MULT = 1.5`**
after proving XP is untouched by our nerfs: run XP enters only via `Player.add_xp`, per-kill XP =
`def.xp × norm.z × danger_xp(danger)` (`main.gd:5449`) with no HP/time term, and the summary's
`Class EXP` is `roundi(xp_gained)` — the 443-vs-401 comparison was pure curve concavity (both runs
≈14.6k XP/s; our rate for their 1725 s ⇒ level 402). `build.sh`/`play.sh` now derive the version from
`state.json` (`MOD_VER` overrides). New in 0.2.4 for later: `soul` equip slot, `MOB_HIT_*`/`HIT_RESIST_VIT`,
`FOCUS_*`, `HARMONY_*`, `GRADE_PITY`, gacha `epic_pity`, `OATH_CURSE_MAX` raised to `[0.4, 0.6]`,
`CROWD_FUSE_MAX = 30`.

**2026-11-20** — mod v2-v5 (all on 0.2.3, all installed then superseded by the update): global
**Mechanics damage cap** in `Player.take_damage` (`MOD_MECH_PCT_CAP 0.15` — the "Mechanics" row is every
`pierce && from == null` hit, incl. hell rain/meteors, several of which bypass `hell_hazard`); probes
rewritten to print real values (v2 shipped a literal `%.1f` because the placeholder sat inside a `const`
string — the values are now built at the print site and every format string was exercised under headless
Godot first); **level-up rarity** `MOD_CHOICE_W=[52,27,15,6]` (Legendaria 0.97 % → 6.00 % at luck 0,
2.56 % → 10.24 % at the luck ceiling — measured by replaying the extracted `_roll_rarity` 200 k× per row);
**tower wheel** re-weighted (`MOD_WHEEL_W`: each curse 8.4 % → 0.39 %, `super` 3.15 % → 28.0 %; per event
any-curse 80.7 % → 6.1 %, any-super 12.0 % → 73.2 %). Tooling: `--deep` round-trip check, `lint-allow.txt`
gate (caught a truncated-match edit), combined flags, `build.sh` version-parameterised.

**2026-11-19** — **mod v1 built + installed** into `user://patches/patch_0.2.3.pck`
(sha `954f68c592f08da0…`, official `680b5dfd…` kept pristine in `work/60_patches/orig/`):
`MOD_TOWER_FLOOR_CAP 90` (tower HP ≤ ×189 instead of ×5.4e6 at floor 267), `MOD_TIME_SCALE_CAP 3`
(excess round-clock factor divided out, danger/hell kept), hazards capped to 10 % max HP / 4 s / 2
concurrent. Added `work/60_patches/build.sh` (git-diff-driven compile → pack → member-hash verify →
install/restore) and `mod-v1.patch`. Deleted `work/40_mod` (2.0 GB duplicate, 6.2 GB free now).
Documented update behaviour: every official update path deletes our pack — re-apply with
`patch -p4 --merge`, which was tested to stay silent over developer drift and to conflict loudly.

**2026-11-19 (later)** — Repo/launcher restructure: deleted `work/40_mod/.git` (813 MB; its content
is byte-identical to `30_recovered`, 60-file md5 sample, so the git history tracked a 2 GB duplicate).
`git init` at the **project root** with a default-deny `.gitignore`: 177 files / 5.6 MB tracked
(notes + `play.sh` + the decompiled 0.2.3 source), commit `eff3d98`, tag `v0.2.3-decompiled`.
Added `play.sh` (launch with patches / status / sha256 verify / layer-shadow query / isolated
`user://` sandbox).

**2026-11-19** — Reverse-engineered the live patch layer (`work/60_patches/PATCH_SYSTEM.md`).
`bridge_0.1.273_to_0.2.0.pck` (8 452 members) + `patch_0.2.3.pck` (123 members, incl.
`game_data.gdc`) are **plaintext GDPC v4**, mounted base→bridge→patch (`load_resource_pack` = last
mounted wins, proven in `work/logs/packorder/`); **no hash check on the on-disk packs** — only on
downloads (`updater.gd:378`). 58 + 117 pack scripts decompiled → `effective_0.2.3/`. No pck/asset
anti-tamper (only a runtime HP seal for trainers). Recommended route: **patch the patch**.
Verified too: `--pck-patch` can ADD members that no layer ships (probe `res://brand_new.txt`), which
is how a `tower_traps.gdc` override reaches the top layer.

**After any delegated task that touches `work/`:**

```sh
git log --oneline | head -1                    # unchanged unless the child committed (they must not)
git status --porcelain | wc -l                 # expect 0
git diff --stat v0.2.12-decompiled -- work/60_patches/effective_0.2.12 | tail -1   # the mod, +/- only
```

