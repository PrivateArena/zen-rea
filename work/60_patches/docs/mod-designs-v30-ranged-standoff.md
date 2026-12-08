# §36 — mod v30 — the shooters that never arrive: the ranged stand-off, and why the ring was brown (built `7aeed0798a9aae36…`, not installed)

> Part of `../PATCH_SYSTEM.md` (the index of findings). `§N` references elsewhere in the repo — in
> `*.sh` comments, `effective_*/**/*.gd` mod comments, `mod-*.patch`, `lint-allow.txt`, `PLAN.md` —
> address these sections by number and resolve through that index.
> Sections in this file: §36 mod v30 ranged stand-off.
> Line numbers are in `../effective_0.3.4.1/` **as it stands after this mod**; `pristine :N` =
> `v0.3.4.1-decompiled`.

## 36. mod v30 — a shooter stands on its hold line until you dodge (built `7aeed0798a9aae36…`, not installed)

**Report (the player's words):** after installing v29, "I'm still seeing the brown mobs that doesn't try to come
to me", and "Lex Aeterna is a proc skill of my unit … even if I remove the gear that procs it, still same issue".
Screenshots: a horde run under the `Treasure!` order, a loose ring of mobs standing still at 3-8 m, rendered brown
/ dusty pink-brown, a few bright-red mobs active at the player, one or two pale-cyan mobs at the screen edge.

**Not a status effect, not the Tide, not `lex_aeterna`/`coma`.** Two unrelated things were being seen at once: a
shipped *AI stand-off* (the stillness) and the *bottom of the enrage colour ramp* (the brown).

### 36.1 The stand-off: `move = Vector3.ZERO` on the hold line

`Enemy.tick()`, modded `enemy.gd:947-948`, pristine `:890-891` (inside `if not controlled:`):

```gdscript
var rng: Dictionary = _ranged
if not rng.is_empty() and dist < float(rng.range) * 0.7 and shots_missed < GameData.RANGED_MISS_WALK:
	move = Vector3.ZERO
```

`RANGED_MISS_WALK = 2` (`game_data.gd:2736`). **23 species** ship a `ranged` block; the line they stop on is
0.7 × their own range:

| hold line | species |
| --- | --- |
| 5.25 m (`range` 7.5) | `orc_archer`, `skel_archer`, `dark_priest` |
| 5.60 m (`range` 8.0) | `elder_willow`, `necromancer`, `marduk`, `dimik_1`, `cruiser`, `observation`, `kavac`, `rawrel`, `imp`, `isilla`, `seeker`, `live_peach_tree`, `gazeti` |
| 6.30 m (`range` 9.0) | `shecil`, `katrinn`, `kasa`, `beholder`, `alicel`, `wicked_nymph`, `antique_firelock` |

The release is the trap. `shots_missed` is bumped **only when a shot misses you**, and a single hit resets it:

```gdscript
main.gd:10943   func _shot_landed(e, landed) -> void:
main.gd:10946       e.shots_missed = 0 if landed else e.shots_missed + 1     # reset at spawn: enemy.gd:352
```

So a shooter walks in, stops at 5.25-6.30 m, fires every `every` = 2.4-3.6 s (`enemy.gd:994` ff.), and:

* you **take** the shot → counter back to 0 → it holds again;
* you **dodge** two shots in a row → counter 2 → it commits and comes to melee.

A player who tanks (which is what a Bubble Gum / Berserk build at difficulty 60 does) never produces the two
misses, so the ring is permanent for the life of the mob — and the supply is not small: **13 of the 23 ranged
species sit on an always-on spawn row** (`"from": …, "to": 9999.0`, e.g. `live_peach_tree` `game_data.gd:14834`,
`observation` `:14716`, `seeker` `:14774`, `orc_archer` `:14411`, `skel_archer` `:14429`, `dark_priest` `:14511`)
and the director fires rings of them (`{"at": 345.0, "type": "ring", "mob": "live_peach_tree", "count": 24}`,
`game_data.gd:14843`; 105 ring rows in the table overall) at a ~15 m radius, so the arena fills with parked
shooters. They are never "stuck": `move` is zeroed *deliberately*, and the crowd-separation back-cut is skipped
precisely because `move == Vector3.ZERO` (`:953-959`), which is why the ring is a loose scatter and not a tidy
circle.

### 36.2 The colour: brown is a *young* mob, red is an *old* one — nothing to do with the ring

`Enemy._update_tint()` (`enemy.gd:659-684`) gives a mob at most **one** tint number and the order is
`status > burn > poison > bleed > rage`, and the rage number is `8.0 + rage_look` where

```gdscript
rage_past() = rage_t - GameData.HORDE_AGE_FROM                       # HORDE_AGE_FROM 10.0
k           = floorf(minf(1.0, rage_past / HORDE_AGE_TINT) * 20) / 20  # HORDE_AGE_TINT 30.0
```

and `rage_t` only grows **inside `HORDE_AGE_NEAR` = 14 m** and never while `horde_calm` (`enemy.gd:723-727`).
The shader's enrage mix (`mob_renderer.gd:17`) is

```glsl
col = mix(col, col * vec3(1.3, 0.42, 0.36) + vec3(0.2, 0, 0) * (0.4 + 0.6 * throb), 0.2 + 0.6 * k)
```

— note the weight **starts at 0.2**, i.e. a mob with `k = 0` gets no red at all and a mob at `k = 0.3` is only
38 % mixed. Age timeline for a mob that stays within 14 m:

| near-player seconds | `rage_past` | k | mix weight | reads as |
| --- | --- | --- | --- | --- |
| 0-10 | < 0 | — | 0 (no branch) | the species' own palette — tan / pink / grey |
| ~15 | 5 | 0.15 | 0.29 | dusty pink-brown |
| ~20 | 10 | 0.33 | 0.40 | **brown-pink, "not red"** |
| ~25 | 15 | 0.50 | 0.50 | brick |
| ~35 | 25 | 0.83 | 0.70 | red |
| 40 | 30 | 1.00 | 0.80 | **the bright Furia red** |

That is the whole observation: **the ring mobs are brown because they are young** — they stop 5.6 m out and die
there (or stay alive, still young), so they never accumulate the 25-40 s inside 14 m that the red needs. The red
mobs are the melee ones that reached you and lived. The pale-cyan mobs are simply pale-blue species — `gazeti`
(`"color": Color(0.6, 0.8, 1.0)`, `game_data.gd:4224`, an 8 m `arrow` shooter), `observation`/`seeker`,
`iceicle` — *not* `freeze`: freeze also zeroes
`visual.speed_scale` (`enemy.gd:681`) and would hold the sprite in a mid-walk pose, and it paints with
`mix(col, vec3(0.55,0.85,1.0) …, 0.8)`, which is unmistakably icy rather than the soft cyan in the screenshot.

Two supporting negatives, checked because the player suspected them:

* `def.color` is **not** applied to a batched sprite — it is the *missing-art placeholder* only
  (`enemy.gd:381-383` → `ro_visual.gd:131,143-146`); the `MobAnim` atlas is built from the RO art
  (`mob_renderer.gd:236-268` → `ro_sprite.gd:199-220`). So all hue statements above are about the shader mix, and
  two same-species mobs look identical unless `tint` / `look` / `grow` / `flash` differ. Corollary worth knowing:
  the affix tints (`SPECIAL_KINDS.tint`) and the warchief crown tint are set `if visual is RoVisual`
  (`enemy.gd:472-476, 552-556`) → **invisible on batched horde mobs**, which get only the ground glow + title.
* `lex_aeterna` (`main.gd:7996-8001, 8396-8402`) and the Lich `coma` (`main.gd:8003-8016`, `uniques.gd:5029`) are
  damage multipliers plus a Vfx ring; the "Lex Aeterna!" word is the proc label from `_lex_spent` → `side_word`
  (`main.gd:13535`), throttled to one per `SIDE_WORD_GAP` 0.2 s. Neither writes `move`, `hold`, `status` or
  `speed_scale` — which is exactly why removing the gear changed nothing.

### 36.3 The knob — one bool, one inserted branch, zero rewritten lines

| knob | default | effect |
| --- | --- | --- |
| `MOD_RANGED_PUSH` | `true` | a shooter standing on its hold line is handed the `RANGED_MISS_WALK` "dodged shots" it was waiting for, so it finishes the approach into melee |
| | `false` | the shipped stand-off, frame for frame (or `./build.sh --restore`) |

Declared in `game_data.gd:2746`, directly under the `RANGED_MISS_WALK` it substitutes for. The gate is the two
inserted lines at `enemy.gd:945-946`, sitting between the shipped `var rng` and the shipped hold test, repeating
its own predicate:

```gdscript
if GameData.MOD_RANGED_PUSH and not rng.is_empty() and dist < float(rng.range) * 0.7:
	shots_missed = GameData.RANGED_MISS_WALK
```

Why a **bool and not a distance**: the stand-off is *sticky*. `move` is zeroed the instant the mob crosses its
line, so it can never walk into a trigger placed inside that line — a `MOD_RANGED_PUSH = 3.0` metre knob would
sit unreachable at 3 m while the mob parks at 5.6 m. Any threshold at or beyond `0.7 × range` cancels the hold
outright, and any below it does nothing, so the honest knob is a switch.

What the change does **not** touch, deliberately (the player asked for the CC mechanics to stay, they are gameplay
in survival-style modes): `RANGED_MISS_WALK` itself, the dodge bookkeeping in `_shot_landed`, the shot cadence and
damage, `status` (freeze / stone / stun / sleep), `snare`, `_rooted`, and the `MobTraits.ROOT` species (`hydra`,
`iceicle`) that are designed never to walk at all — those stay parked by `enemy.gd:963-964` and keep their
teleport-to-band behaviour (`mob_traits.gd:664-688`). Only the *voluntary* stop is lifted.

### 36.4 Verification

- `./build.sh --deep` on 0.3.4.1: lint clean (pure insertion, no new `lint-allow.txt` rows), every override
  shadows a mounted member, pack `out/patch_0.3.4.1.pck` sha `7aeed0798a9aae36…` (20 765 252 B), exported to
  `mod-latest.patch` + `mod-0.3.4.1.patch` (1730 lines). The deep round-trip flagged only the four pre-existing
  re-wrap notices, and `enemy: every source line present in the bytecode`.
- Cost: one boolean + at most two float comparisons per *ranged* mob per frame, inside a block that already reads
  `rng` and `dist`.
- **30-second human test (this is also the diagnosis).** Before or after installing: back off until you are
  ~9 m from a brown stander and stop — the hold only applies while `dist < 0.7 × range`, so it should start walking
  at you. If it stays parked while you are 9 m away, that mob is not in the stand-off: it is a `ROOT` species
  (`_rooted`), and this knob will not move it. Second half: dodge two shots from one mob — shipped, that alone
  releases it; let one hit you and it goes back to holding (`main.gd:10946`).
- Play-test (PLAN §1): with `MOD_RANGED_PUSH = true` the 5.25-6.30 m ring should be gone (shooters close to melee);
  with `false` it comes straight back. Watch for the trade-off: the shooters are now in *your* range **and** in
  melee range of you, so a tanky build will take more contact damage from mobs it previously out-walked.
