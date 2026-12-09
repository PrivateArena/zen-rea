# §39 — mod v33 — altars land next to you instead of across the map (built + installed `83fae819950bb7a5…`)

> Part of `../PATCH_SYSTEM.md` (the index of findings). `§N` references elsewhere in the repo — in
> `*.sh` comments, `effective_*/**/*.gd` mod comments, `mod-*.patch`, `lint-allow.txt`, `PLAN.md` —
> address these sections by number and resolve through that index.
> Sections in this file: §39 altar spawn distance.
> Line numbers are in `../effective_0.3.4.1/` **as it stands after this mod**; `pristine :N` =
> `v0.3.4.1-decompiled`.

## 39. mod v33 — the altar ring 25-30 tiles → 7-10 tiles (built + installed `83fae819950bb7a5…`)

**Report (the player's words):** "currently altar spaw is about 1/2 of screen away from me … sometimes it spawns
behind a wall or totally on the other side of the map … reduce the distance so it's very very close to me but not
under my unit foot, a bit far away to prevent mis picking wrong altar (3 s to choose, which is enough to avoid no
running through it isn't an issue)".

**The complaint is exact and the cause is one const.** `Altars._free_spot()` asked `find_point_around()` for a
point in the ring `ALTAR_DIST = [25.0, 30.0]` (`game_data.gd:12067`, `altars.gd` `:250/:253` pristine,
`:285/:290` here), and that ring is off-screen at every zoom a normal field run uses.

### 39.1 The shipped distance in units the player actually feels

One tile is one world unit (`ro_map.gd:793 cell_center` maps a tile to a 1×1 cell), the hero walks
`Player.move_speed = 4.0` u/s (`player.gd:539`, before AGI/mods), and the camera is a **30 ° cone**
(`camera.fov = 30.0`, `main.gd:1566`) on a boom of `_cam_distance` 9-70 units (`ZOOM_NEAR/ZOOM_TILT/ZOOM_FAR`,
`main.gd:6343-6345`), pitch `pitch_at()` 9→52 ° (`:6431`).

| what 25-30 tiles means | number |
| --- | --- |
| walking time at base speed | **6.25-7.5 s** (longer while fighting through the horde) |
| bearings from which the altar is on screen, default field zoom (cam 42) | **13 %** at 25 tiles, **2 %** at 30 |
| same, zoomed to cam 24 or closer | **0 %** — it is not off-screen "half-way", it is off-screen *everywhere* |
| rune disc diameter (`ALTAR_RADIUS * 2.4`) | 4.32 tiles — at 7-10 tiles there is still ~3 tiles of clear floor between the disc edge and the hero |

(The visible-bearing column is a frustum model: `fov 30 °`, 16:9, `cam_offset()`/`place_camera()` geometry from
`main.gd:6487`, ground plane through the hero. Radius → share of the 360 bearings from which that radius is
inside the frame: cam 24 → 7 tiles 91 %, 10 tiles 74 %, 25 tiles 0 %; cam 30 → 7 tiles 100 %, 10 tiles 82 %;
cam 42 → 7 and 10 tiles 100 %, 14 tiles 82 %, 20 tiles 38 %.)

### 39.2 Why "very close" does not mean "on me": the channel maths

The pick is a **stand-in channel**, not a button: `ALTAR_RADIUS 1.8` (`game_data.gd:12070`) fills
`ALTAR_CHANNEL 2.0` s of standing inside the ring, and `ALTAR_GRACE 1.0` + `ALTAR_DRAIN 1.0` hold the fill for a
second after leaving and then bleed it at 1 unit/s (`altars.gd:154-159` and `_fill_step`, `:191-197`).

* **Running through it cannot take it** — the player's own reasoning, confirmed: the ring is 3.6 tiles across, so a
  straight crossing at 4 u/s is inside for **0.9 s**, and after the 1 s grace the 2 s of fill drains before it can
  reach 2.0. It takes a deliberate ~2 s stop. That is the "3 s to choose" the player counted, and it is why the
  near bound did not need to grow to protect a walk-through.
* **Two altars can never share a footstep** — `ALTAR_MIN_GAP 4.6` is the hard separation and 4.6 > 2 × 1.8, so the
  channel rings of two waiting altars never overlap. This is what protects against the *mis-pick*: shrinking the
  spawn ring did not shrink the separation.
* **The floor is `MOD_ALTAR_MIN 4.0`**, not smaller: below ~5 tiles the disc reads as "under me", the card label
  (`a.near`, which ramps up inside 9 tiles) is already lit, and the hero would have to step *off* an altar to avoid
  taking it.

### 39.3 The knob — three consts, two rewritten lines, one new function

| const | default | effect |
| --- | --- | --- |
| `MOD_ALTAR_DIST` | `[7.0, 10.0]` | the ring a random altar is dropped in, tiles from the hero — **1.75-2.5 s** of walking, on screen at every normal zoom |
| `MOD_ALTAR_WIDE` | `18.0` | rung 2: the same ring widened outward when 7-10 is entirely wall where the hero stands |
| `MOD_ALTAR_MIN` | `4.0` | the standoff floor: the last-resort searches may come this close, never closer while a legal tile exists (§39.2) |

Declared in `game_data.gd:12068-12081`, directly under the `ALTAR_DIST` they replace. `ALTAR_DIST` itself is
**left at the shipped `[25.0, 30.0]`** and still read twice: as the outer bound of the last fallback band and as
the radius of the shipped 8-direction projection, which is kept **line for line** as rung 5.

`_free_spot()` is now a ladder, one rung wider at a time (`altars.gd:271`):

| rung | search | when it answers |
| --- | --- | --- |
| 1 | ring 7-10, walkable + reachable + detour filter | an open field (measured: 100 % of the samples, §39.4) |
| 2 | ring 7-18 | the 10-tile arc is wall |
| 3 | band 4-30 | only a corridor is reachable |
| 4 | 8 rays at 7 tiles, snapped to the nearest walkable tile, **closest wins**, snapped-inside-4.0 held back | the sampling finds nothing but a ray does |
| 5 | the shipped projection: 8 rays at 25 tiles, first hit wins, no floor | sealed room / dead end — the shipped behaviour, untouched |

Two shipped lines changed, both in `_free_spot()`: the two `_free_spot_try()` calls that named `ALTAR_DIST`. Both
rows are in `lint-allow.txt`; the argument lists are the only thing that moved (a const pair has no expression to
preserve). `_free_spot_aim()` (new, `:315`) is the projection with two changes: **closest of the 8 wins instead of
the first**, and a snapped point inside the standoff is returned only if nothing else was found — so a hero who
already stands beside an altar does not get a second one dropped at his feet while a legal tile is a few steps
away. The shipped fallbacks in `horde_descent.gd:365` (an altar being re-dropped when a Descent floor changes) and
`karma.gd:167` (Baldur/Hel) go through the same ladder and got closer with it.

New probe `user://mod_probe_altar.txt` (`_probe_spot()`, `:349`): `placements=… none=…
rung[7-10,7-18,4-30,aim7,aim25]=[a,b,c,d,e] dist=… worst_walk/straight=…`, throttled to `MOD_PROBE_MS` like the
other probes. `none` is the count of spawns the **shipped** code would also have lost (it returns the same
`Vector3.INF` and `spawn()` then aborts, `altars.gd:514`).

### 39.4 Measured, not guessed: the shipped search replayed on the real stage grids

The whole placement path (`find_point_around` 40 random samples, `_free_spot_try` 24 candidates with
`can_reach` + `walk_steps ≤ straight × ALTAR_WALK_MULT + ALTAR_WALK_SLACK`, the `ALTAR_APART 9.0` / `ALTAR_MIN_GAP
4.6` gap rule, the 8-ray projection) was reimplemented in Python against the **real walk grids** — the 20 stage
maps that ship as `assets/ro/maps/<map>.gat` and are named by a `STAGES` row (glast_01, prontera, pay_dun04,
orcsdun01, tha_t03, prt_fild08, niflheim, comodo … — 19 of the 28 stage rows have a real grid; the tower and
Endless floors are generated), hero standing on uniformly-random walkable tiles, the reach BFS at the
game's own `span 40`. Script: `/tmp/altsim/sim.py` (475 positions, one + two extra spawns each).

| | found | distance (tiles) | walk/straight | gap to an already-waiting altar |
| --- | --- | --- | --- | --- |
| shipped 25-30 | 475/475 | min 24.8 · p50 27.2 · max 30.0 | p50 1.3 · max 1.8 | p50 28.2 · min 4.8 · 0 % under 4.6 |
| **v33 7-10** | 475/475, **rung 1 in 475/475** | min 7.0 · p50 8.4 · max 10.0 | p50 1.3 · max 2.4 | p50 12.2 · p10 9.1 · min 5.0 · **0 % under 4.6** |

Readings: the tight ring is *not* harder to satisfy than the far one (no fallback rung was needed in 475 tries on
20 maps, and no position lost its altar), the detour ratio is the same at the median, and `ALTAR_APART 9.0` stays
meaningful inside a 7-10 ring — 8.6 % of second/third placements settle for the 4.6-9 band instead of the
preferred 9 (shipped: 2.9 %), which is exactly the trade for "the altar is next to you". Nothing above 4.6 can
happen.

### 39.5 Deliberately not touched

* `ALTAR_RADIUS 1.8`, `ALTAR_CHANNEL 2.0`, `ALTAR_GRACE`, `ALTAR_DRAIN` — the pick itself is the developer's,
  only its location moved. The 2 s + 1 s grace is what makes a run-through safe (§39.2).
* `ALTAR_MAX 5`, `ALTAR_EVERY [60,90]`, `ALTAR_LIFE 120` — cadence and lifetime untouched: the altar is not more
  frequent, nearer.
* `ALTAR_APART 9.0` / `ALTAR_MIN_GAP 4.6` (`altars.gd:259/262`) — the anti-mis-pick rule, left exactly as shipped.
* `ALTAR_WALK_MULT 1.42` / `ALTAR_WALK_SLACK 10.0` — the "no altar behind a wall" filter, unchanged; at 8 tiles the
  fixed slack now dominates, so the detour it allows (21 steps for a straight 8) is *relatively* more generous,
  which is what keeps rung 1 succeeding in corners.
* `debug_menu.gd:3173` still probes the *shipped* ring (`ALTAR_DIST`) — that is the developer's own A/B harness,
  and §39.4's numbers are the same comparison done offline; leave it alone so the pristine line keeps linting.
* Where the developer places an altar by hand with an explicit position (`spawn(force, where)`, e.g. a scripted
  Temple/portal drop) — those calls carry their own coordinates and are not ours to move.

### 39.6 Verification

- `./build.sh --deep` on 0.3.4.1: **lint clean** (2 rewritten rows, every other line either new or still present),
  `altars: every source line present in the bytecode`, pack `out/patch_0.3.4.1.pck` sha `83fae819950bb7a5…`
  (20 767 716 B), exported to `mod-latest.patch` + `mod-0.3.4.1.patch` (1950 lines), **installed**
  (`./play.sh --status` → `MODIFIED_our_edit 83fae819950bb7a5…`). The four pre-existing `to inspect` re-wrap
  notices are unchanged.
- Cost: one extra `_free_spot_try` on a miss (24 samples of 40 walkability tests, all cached per frame), one
  `walk_steps` read per placement (already computed by the search that just ran), one small file write per second
  of play at most.
- **Play-test (PLAN §1)**: an altar should appear within a ~2 s walk and stay in frame; if it lands behind a wall
  or out of frame, read `mod_probe_altar.txt` first — `rung=[475,0,0,0,0] dist=7.0..10.0` means the new ring is
  doing its job and the *feeling* is the wrong call, while a non-zero tail in 2-5 or a growing `none=` says the
  ring is too tight for that stage and `MOD_ALTAR_DIST` goes up. Then the retune is one const: `[6,9]` tighter,
  `[9,13]` looser. Undo in full with `./build.sh --restore`.
