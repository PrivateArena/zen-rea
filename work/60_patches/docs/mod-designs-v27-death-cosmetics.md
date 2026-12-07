# §33 — mod v27 — death cosmetics: the corpse is nobody's business, so let it go (built `2663a435e47e73ae…`, not installed)

> Part of `../PATCH_SYSTEM.md` (the index of findings). `§N` references elsewhere in the repo — in
> `*.sh` comments, `effective_*/**/*.gd` mod comments, `mod-*.patch`, `lint-allow.txt`, `PLAN.md` —
> address these sections by number and resolve through that index.
> Sections in this file: §33 mod v27 death cosmetics.

## 33. mod v27 — instant vanish on kill (built `2663a435e47e73ae…`, not installed)

**Report (the player's words):** the death animation "blocks the eyes" — a killed monster lies on the field
for about a second, covering the mob behind it — and it "probably costs some performance". Asked for a
boolean toggle, so that switching it back is painless.

### 33.1 The shipped death sequence, and who owns the body

`Enemy.die()` (`enemy.gd:1210` modded, `:1167` in `v0.3.4.1-decompiled`) is the only place a monster's
death is animated. Its whole body, after the state flags, is:

| step | shipped line | cost |
| --- | --- | --- |
| `visual.play(RoVisual.MOB_DEAD, false, true)` | `enemy.gd:1232` | `frame_count(DEAD) × frame_delay` seconds. Both come from the mob's `.act` metadata (`ro_sprite.gd:50/:55`, delay in RO ticks of 25 ms), so it is data-driven: a typical 6-frame death at delay 4 is ≈ 0.6 s. [HYPOTHESIS — the per-mob numbers were not parsed] |
| `visual.finished → _fade_out` | `enemy.gd:1230` | a `create_tween()` per corpse: 0.3 s of `modulate:a` (an own `Sprite3D`) or `alpha` (a batched `MobAnim`), then `queue_free` |

Between the two the body is in the scene and **owned by nobody**. Every caller releases it *before* calling
`die()`:

| caller | what it does first |
| --- | --- |
| `World._kill` (`main.gd:15193`), all six early-return branches and the normal path (`:15367`) | `enemies.erase(e)`, `mob_grid.gone(e)`, `_clear_marks(e)`, `_grid_fresh = false` |
| `World._break_prop` (`main.gd:17877`) | same, then `Vfx.burst` + the chest sound |
| the pet "capture" roll (`main.gd:18089`) | same |
| `NetSync` peer kill (`net_sync.gd:3222`) | `world.enemies.erase(e)` |

Consequence: a corpse runs no AI (nothing iterates it any more — `enemies` and the mob grid gave it up),
takes no damage (`if e.dead: return` at `main.gd:7576` and the dozen `not e.dead` filters), and is kept
alive only so that `MobRenderer.update()` (`mob_renderer.gd:392`) keeps calling `MobAnim.write()` on it
(`mob_anim.gd:121`) and the MultiMesh keeps one instance for it — or, for a prop / elite-look / boss mob
that got its own `RoVisual` (`enemy.gd:370`), one `Node3D` + up to five `Sprite3D`s stay in the tree. All of
that for the length of the animation, per kill.

**"Blocks the eyes" is the same object, seen from the camera.** The batch is a set of alpha-blended billboards
sorted by distance (`RoSprite.dirs`/`RoVisual.view_yaw`); a corpse standing nearer the camera than the living
mob behind it is simply drawn over it, for a second, and the fade makes it semi-transparent rather than absent.
In a horde screen where kills come in bursts the overlap is continuous.

### 33.2 The fix — two consts, one inserted branch, zero rewritten lines

Both knobs live in `enemy.gd` next to `MOD_TIME_SCALE_CAP` (`:280`), because that is the file the knob
modulates — one patched script, not two:

| knob | default | effect |
| --- | --- | --- |
| `MOD_NO_DEATH_ANIM` | `true` | a killed monster is `queue_free()`d inside `die()` and the shipped animation lines are never reached |
| `MOD_NO_DEATH_ANIM_BOSS` | `false` | `is_boss` (`enemy.gd:386` for anything whose monster table row has a `boss` key, `:403` for the MVP dummy — so stage bosses, MVPs and world bosses) keeps its death animation. One body, and it is the run's punctuation mark |

The insertion sits **after** the shipped state reset (`dead = true`, `status = ""`, `_update_tint()`) and
**before** `visual.play(MOB_DEAD…)`, so nothing that the developer wrote is edited and `patch --merge` sees a
plain insertion on any future layer — **zero new `lint-allow.txt` rows**, same shape as §32. `false` (or
`./build.sh --restore`) gives back the shipped game verbatim.

Freeing there is not a new behaviour, it is the shipped one: `World.banish_enemy()` (`main.gd:7103`) already
does `enemies.erase` + `mob_grid.gone` + `e.queue_free()` with no animation at all, for every banish in the
game. The mod only routes a normal kill through that same shape.

### 33.3 Why an earlier free cannot break the kill

* `queue_free()` is **deferred to the end of the frame**. `World._kill` keeps reading `e.id`, `e.position`,
  `e.xp`, `e.kin` and passes `e` to `_drop_loot()` for ~260 lines after `die()` (`main.gd:15367-15628`) —
  all of it still sees a live object in the same call.
* Nothing in the kill path `await`s across the free. The only deferred work in `_kill` is
  `create_timer(…).timeout.connect(…)`, and each of those binds a **value** (`.bind(e.position)`,
  `:15593/:15597`) or a `World` method, never the enemy.
* Deferred work that stores an *id* is guarded. All 40 `instance_from_id()` sites were scanned for a
  validity test in the four lines after the call; 33 have one. The seven without were read individually and
  are safe the same way: `main.gd:10915` hands the value to `_shot_landed()`, which returns on
  `not is_instance_valid(e) or not (e is Enemy)` (`:10944`); `main.gd:13441` is tested two lines further
  down (`if hero != null`); `player.gd:1950` and `legends.gd:184` gate on `is Enemy` / `is Player`, which a
  freed id fails; `menus.gd:8834-36` are UI containers, not enemies. The MVP-shadow reaper at
  `main.gd:15258` checks validity four seconds after the fact.
* `MobRenderer` bookkeeping runs on the free: `Enemy._exit_tree` (`enemy.gd:1244`) still calls
  `_renderer.untrack(…)` in both modes, so the `MobAnim` leaves `kind.mobs` and the batch's
  `visible_instance_count` shrinks on the next `update()`.
* `NetSync`: a mob that is already gone when the next news tick runs is reported as `"g"` instead of `"d"`
  (`net_sync.gd:1955`), and the peer handles the two identically except for the animation
  (`"d" → e.die()`, `"g" → e.queue_free()`, `net_sync.gd:3215-3225`). So in coop a peer also stops showing
  corpses for kills the host made — the same effect the knob asks for, not a desync. A peer running the
  unpatched layer simply removes the mob without the animation.

### 33.4 The counter, because "probably costs some performance" deserves a number

`mod_corpses` (live) / `mod_corpses_peak` are static counters incremented in `die()` **on both sides of the
knob** and decremented in `_exit_tree`, so they measure what the toggle removes rather than what it leaves.
They land in the probe that already exists — `mod_probe_enemy.txt` (`Enemy.setup()`, rewritten on spawn #1
and every 512 spawns, `play.sh --probe`) — as a new `corpses=N peak=N` line. Read it once with the knob
`false`: `peak` × the per-mob `write()` + MultiMesh instance is the tail this mod deletes, and the frame-rate
difference between the two settings is the verdict. This closes the kind of question §32 left as
[HYPOTHESIS]: here the object counted is exactly the object removed.

### 33.5 Deliberately not touched

| left alone | why |
| --- | --- |
| `PC_DEAD` / the player's death | it is the run's ending, not clutter, and the knob is scoped to `Enemy.die()` by construction |
| Doram summons (`summons.gd`) | they animate through their own `RoVisual` and `_wither()`, never through `Enemy.die()` |
| `Vfx.blood_spray` and its ground stain (`vfx.gd:1722`, fades in 1.2 s) | that is the *hit* feedback the player asked to keep, and `druid.gd` reads the blood it implies |
| the death **sound** (`play_mob_sound(e.id, "die")`, `main.gd:15368`) | audio is not what blocks the eyes |
| `fx_quality` / `perf_mode` / `adaptive_gfx` | house rule (AGENTS.md "Patch shape"): the mod must not read or reshape a setting the player configured |
| props (`_break_prop`) | they vanish with the main knob on purpose: `Vfx.burst` + the chest sound still fire at the same instant, so a crate now shatters instead of dying like a monster |

### 33.6 Verification

`./build.sh --deep`: lint clean (no removed line), 15 scripts compiled, 20 727 172 B pack
`2663a435e47e73ae…`, member hashes OK, no lost member, shadow audit OK. The deep round-trip flags one line
for inspection and it is the decompiler's own spacing (`if MOD_NO_DEATH_ANIM and ( not is_boss or …):` —
verified byte-for-byte against the source logic, `verify/rt/enemy/enemy.gd:1227`), same class of artifact as
§32's known `1e-30` literals. Play-test debt: **PLAN §1** (v27 = v26 + this).
