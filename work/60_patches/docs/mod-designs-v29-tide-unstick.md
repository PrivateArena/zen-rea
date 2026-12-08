# §35 — mod v29 — the Tide wave's Kyrie shield: how long it lasts, and who decides (built `ba22e63652a3da36…`, not installed)

> Part of `../PATCH_SYSTEM.md` (the index of findings). `§N` references elsewhere in the repo — in
> `*.sh` comments, `effective_*/**/*.gd` mod comments, `mod-*.patch`, `lint-allow.txt`, `PLAN.md` —
> address these sections by number and resolve through that index.
> Sections in this file: §35 mod v29 Tide un-stick.
> Line numbers are in `../effective_0.3.4.1/` **as it stands after this mod**; where a shipped line's position in
> the pristine baseline matters it is given separately as `pristine :N` = `v0.3.4.1-decompiled`.

## 35. mod v29 — the wave's Kyrie shield gets a duration knob, defaulted to one frame (built `ba22e63652a3da36…`, not installed)

**Report (the player's words):** in a horde run, during `¡Marea!`/Tide, "mobs being somewhat banished with
brown/pink brown color (not red) and not being able to hit, they will stay there instead of marching towards me,
wasting a lot of time and kill". Asked what status effect is applied to the mobs.

**Answer: none that anyone applied.** The invulnerability ships *with* the Tide order; the standing still is a
control status, and the two are coupled by a statement-order accident in `Enemy.tick()`.

### 35.1 What the Tide ships: an infinite damage pool, released only by the march

`World.horde_arcade._tide()` (`horde_arcade.gd:548`, pristine and modded alike) builds the wave:

| shipped line | what it does |
| --- | --- |
| `:549` `var run: = float(A.tide_length) / float(A.tide_speed)` | the length of the crossing in seconds — `34 / 13` = **2.615 s** |
| `:562` `var n: = maxi(2, roundi(width / float(A.tide_gap)))` | `12…15 / 0.9` → **13–17 mobs**, spread along the band |
| `:567` `w.spawn_enemy(str(ids.pick_random()) …, at, true)` | the species pool is built at `:557-561` out of the mobs **currently alive**, filtered only by `not is_boss and prop == "" and special == ""` |
| `:575-576` `e.kyrie = 1e+30` + `e.set_kyrie(true)` | the shield: `1e+30` hit points of soak, i.e. unbreakable |

Every hit on such a mob dies at `World.damage_enemy()` — `main.gd:8026` modded, `:7898` in `v0.3.4.1-decompiled`:

```gdscript
if e.kyrie > 0.0:
	oath_run.kyrie_soak(self, e, amount)
	return
```

`kyrie_soak` (`oaths.gd:191`) subtracts the damage from the pool, prints the pale-blue word **"Kyrie"** above the
mob (throttled to one per 0.3 s) and returns. So: no HP loss, no death, no damage number — and the `return` also
skips the crit/`sleep_hits` bookkeeping further down (`main.gd:8043-8046`). Layered/AoE hits are separately
collapsed for these mobs by `_can_layer()` (`main.gd:9863`, `e.kyrie > 0.0` → `false`).

The **only** place that ever turns the shield off is the march branch of `Enemy.tick()` — `enemy.gd:825-834`,
pristine `:774-783`:

```gdscript
if tide_t > 0.0:
	tide_t -= delta
	if tide_t <= 0.0 and kyrie > 0.0:
		kyrie = 0.0
		set_kyrie(false)
	position = world.map.step(position, tide_dir * tide_speed * delta)
	visual.face(tide_dir)
	visual.play(RoVisual.MOB_WALK)
	return
```

That branch is by design not a chase: a wave mob walks **along the band, never at the player**, and that
`return` is its only movement for the length of the crossing.

### 35.2 The fault: two `return`s sit above the release, and one CC cycle is longer than the crossing

```gdscript
enemy.gd:805   if status != "":   … status_time -= delta … return   # freeze / stone / stun / sleep  (pristine :754)
enemy.gd:820   if _static:        return                            # "static": true species        (pristine :769)
enemy.gd:825   if tide_t > 0.0:   tide_t -= delta ; release         # ← both the release and the movement
```

A wave mob that is under a control status, or whose randomly picked species is a `static: true` def
(`bomb_poring`, `marine_sphere`, `peco_egg`, `thief_bug_egg`, `mob_tomb`, `orc_shaman` — all
`speed 0.0, static true`, `game_data.gd:3903-3915`; they pass the `:558` filter because they are neither boss,
prop nor `special`), never reaches the branch. So `tide_t` stops counting and **the shield is never released**:
the mob stands exactly where the status caught it and eats every hit for the rest of the run.
`_end_order()` (`horde_arcade.gd:775`) then does `_tide_mobs.clear()` and orphans it — nothing else in the code
base ever writes `e.kyrie` for a wave mob.

It is not a one-off stall either. `tide_t` needs `run` = 2.6 s of *uninterrupted* walking, and the CC economy
does not hand it out:

| term | value | where |
| --- | --- | --- |
| a status lasts | `minf(duration × longer, STATUS_MAX_TIME × longer)`, `STATUS_MAX_TIME` = **4.0 s**, `longer` = 1 + `status_time` effect | `main.gd:10977-10978`, `game_data.gd:6546` |
| immunity after it ends | `STATUS_RESIST_TIME` = **3.0 s** | `enemy.gd:651`, `game_data.gd:6632` |
| what the march needs | **2.6 s** clean | `A.tide_length / A.tide_speed` |

One CC therefore costs the whole crossing, and after 3 s of resist the next hit re-applies it (`apply_status()`
at `main.gd:10951` gates on `e.status`/`e.status_cd`/`cc_scale()` — **never on `e.kyrie`**, and the skills'
`try_status()` runs outside `damage_enemy`, so the shield does not protect against being frozen again). A build
with any freeze/stun/sleep procs keeps a wave mob permanently in the stalled state while its own damage keeps
bouncing off. That is the "wasting a lot of time and kill": the mob blocks ground, cannot be culled, and must be
walked away from.

### 35.3 Why the colour reads brown/pink-brown, and never the Furia red

`set_kyrie(true)` → `_show_look()` → `visual.look = (_look_k + 4) * 2.0` (`enemy.gd:554`) → the `kyrie` decode in
the batch shader (`mob_renderer.gd:17`, `kyrie = step(3.5, look)`), which runs **after** the status/DoT branch:

```glsl
col = mix(col, vec3(0.86, 0.94, 1.0) * (l3 * 0.9 + 0.35), 0.38 + 0.14 * pulse)
```

A desaturating pale wash: on a pink/tan RO sprite (`col ≈ (0.9, 0.5, 0.5)`, `l3 ≈ 0.5`) that lands near
`(0.80, 0.61, 0.64)` — washed-out rose-tan. `stun` carries **no** status tint at all (`_update_tint()`,
`enemy.gd:659-680`, only maps freeze/stone/sleep/poison/burn/bleed), so on a stunned wave mob the kyrie wash is
the whole look; `freeze`/`stone` additionally zero `visual.speed_scale`, so the sprite holds a frame mid-walk.

And it can never be the enrage red the player was comparing against: `_update_tint()` ranks `status > burn >
poison > bleed > rage`, and a wave mob is a **fresh spawn** — `rage_past() < 0` until `HORDE_AGE_TINT` (30 s,
`game_data.gd:12489`) of standing near the player. The red blobs in the same screen are the old, killable mobs.

### 35.4 The fix — two consts, two insertions, zero rewritten lines

| knob | default | effect |
| --- | --- | --- |
| `MOD_TIDE_UNSTUCK` | `true` | every wave mob is given a release deadline; at the deadline the shield drops even if the crossing never finished |
| `MOD_TIDE_SHIELD` | `0.01` | **game-seconds from the spawn** that the shield stays up. Not a bonus on top of the crossing — an absolute window |

Both live in `game_data.gd:12511-12512`, under the `HORDE_AGE_*` block, because they are read from two files
(`horde_arcade.gd` stamps the deadline, `enemy.gd` pays it) — §33's "same file as the knob" rule does not reach a
two-file knob, and `GameData` is where the other 20 cross-file `MOD_*` consts live. The `A` dict itself is shipped
code and was not touched.

`0.01` is what the player asked for ("is it possible to make it last like 0.01 s?") and **it is the floor**: the
release lives in `Enemy.tick()`, so it fires on the mob's first tick after the spawn = one frame, 16.7 ms at
60 fps (and horde fast-forward, `pace` > 1, shortens that in real time further). Anything below ≈ 0.01 is the same
code path. The wave is therefore killable from the first hit, and the pale kyrie wash is a one-frame flicker nobody
sees. Reference points on this knob: `0.01` = off in practice · `2.615` = the shipped crossing (`run`) · `8.6`
= crossing + one control-status (what an earlier build of v29 defaulted to) · `1e+30` = the shipped bug.

1. `horde_arcade.gd:577-580` — one inserted branch **after** the shipped `e.set_kyrie(true)`:
   `e.set_meta("tide_due", w.time + GameData.MOD_TIDE_SHIELD)`. `time` (`main.gd:561`) is the run clock the
   engine already compares mob ages against (`world.time >= born`, `enemy.gd:724`), not `clock`; it stops with the
   game and stops in `pace` units, so the deadline is counted in the same seconds the crossing is.
2. `enemy.gd:802-804` — an inserted branch **above** `if status != "":` (`:805`), i.e. above both blocking `return`s:
   `if kyrie > 0.0 and has_meta("tide_due") and world.time >= float(get_meta("tide_due")): kyrie = 0.0 ;
   set_kyrie(false)`. The meta is written only for wave mobs, so the Kyrie oath pool (`oaths.gd:53`,
   `max_hp * OATH_KYRIE` = 0.3) and every other kyrie user are excluded by construction — no magnitude guess,
   no threshold to maintain.

What the player gets, at `0.01`: a wave mob is un-killable for one frame. It still walks the band, still
throws the "Kyrie" floater on that first hit, and is then a normal mob — so the order degrades into "a line of
mobs crosses the arena" instead of "you must step out of the way". The *hazard* is untouched, note
`horde_arcade.gd:588-591`: any wave mob that reaches you within `A.tide_reach` (1.3 m) still takes `A.tide_pct`
(40-55 %) of your HP, shield or no shield — killing the wave early is the intended shortcut past it.
`MOD_TIDE_UNSTUCK = false` (or `./build.sh --restore`) gives back the shipped behaviour line for line,
with **zero new `lint-allow.txt` rows** — the same shape as §32/§33/§34.

### 35.5 Deliberately not touched

- **The `A.tide_*` block.** `A.tide_speed` / `A.tide_length` / `A.tide_warn` / `A.tide_gap` /
  `A.tide_reach` / `A.tide_pct` (`horde_arcade.gd:58-59`) are the developer's difficulty curve. The shield
  window is ours (`MOD_TIDE_SHIELD`), so the crossing duration and the *warning* are untouched — the banner
  still says "get out by the sides", it just no longer has to be obeyed.
- **A finite pool instead of a deadline.** `e.kyrie = e.max_hp * 2` would let a strong build punch through the
  wave, which changes the order's meaning ("get out by the sides") rather than fixing the stall.
- **The `static` species in the wave pool.** They stay eligible: with the deadline they are merely mortal
  statues instead of immortal ones, and filtering them would silently change which mobs a wave is made of.
- **`_can_layer()`'s `e.kyrie > 0.0` term** (`main.gd:9863`) — it is what stops AoE layering on shielded mobs;
  our release makes it moot after the deadline and the term is shipped logic we do not want to own.
- **A `net_mob` dev bug found on the way:** `main.gd:3759-3760` calls `e.set_kyrie(true)` for a `"kyrie"` spawn
  extra without ever setting `e.kyrie`, so those (coop/training) mobs get the pale *look* and no damage pool at
  all. Not horde, not ours, recorded so the next reader does not chase it.
- **The stall itself.** The wave mob still stops while statused — that is the shipped `status` behaviour, shared
  with every other mob. We removed the *consequence* (permanent invulnerability), not the freeze.

### 35.6 Verification

- `./build.sh --deep` on 0.3.4.1: lint clean, every override shadows a mounted member, pack
  `out/patch_0.3.4.1.pck` sha `ba22e63652a3da36…` (20 764 740 B), exported to `mod-latest.patch` +
  `mod-0.3.4.1.patch` (1700 lines). `git diff v0.3.4.1-decompiled -- …/effective_0.3.4.1` is the mod; the deep
  round-trip flagged only the four pre-existing re-wrap notices (`odds`, `MOD_NO_DEATH_ANIM`, the `9.99e-31`
  float in `main`, `MOD_EMP_PRIZES`) and none of the new lines.
- The gate is a `const`, so `false` = shipped code path, and the branch costs one dictionary lookup per wave mob
  per frame at most (`kyrie > 0.0` is evaluated first and is false for every mob in the arena the moment the
  shield is down — at the `0.01` default that is one frame per wave mob, ever).
- Human play-test (PLAN §1): trigger `¡Marea!`, CC a wave mob and shoot it. At the shipped default of `0.01`
  the "Kyrie" floater may appear **once** and damage numbers must start on the very next hit; the mob must still
  walk the band and still hurt you if it touches you. Set `MOD_TIDE_SHIELD = 8.6` to see the middle-ground
  behaviour (dodge the crossing, but a stalled mob cannot mock you forever).
