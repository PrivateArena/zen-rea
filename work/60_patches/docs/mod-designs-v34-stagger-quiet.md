# §40 — mod v34 — the quiet stagger break: no burst, no stars, no flash, no hitstop (built + installed `c1db2e3ea580e72f…`)

**Report (2026-12-11, human play-test):** every boss/mini-boss break shows a light burst and the game lags ~0.5 s — "pretty much every single time", CPU is not the bottleneck, and the flashes are "bad for focus".
Verdict asked for: remove the whole presentation package to make the break cheap.

## 40.1 What a break actually runs [VERIFIED — every line on the path read]

The gauge fills per hit in `stagger.gd add()`; at full it calls `set_status("stun")`, `raid.interrupt()` / `brain.interrupt()` (both trivial) and then `_show()` → **`break_fx()`** (stagger.gd:520 pre-mod).
Everything in `break_fx()` is presentation, and the cost profile of each piece is different:

| piece | code | cost profile |
| --- | --- | --- |
| ray flash (boss only) | `Vfx.ray_flash` vfx.gd:1410 | ~50 fresh nodes + 2 fresh `StandardMaterial3D` per break; meshes/textures cached |
| ground rings ×2 + burst | `Vfx.ring`/`Vfx.burst` vfx.gd:832/880 | native FxBatch flats keyed `kind*1000 + 13` (`MVP_FX_PRIORITY`); `_flat_mmi` is cleared at every run transition (main.gd:1784/1927), so the first break of each run re-creates the MultiMesh instances and re-registers them with the native batch |
| stun stars | `RoEffect.spawn(fx_root, "stun", …)` ro_effect.gd:66 | a 60 fps / 63-frame / 4-layer effect (assets/ro/effects/stun.json); per-frame meshes baked on demand into `d._bake`, and `RoEffect.trim_bakes` evicts them after **60 s idle** (ro_effect.gd:337) — the next break re-bakes |
| screen flash | `hud.flash` | ColorRect tween, trivial on its own |
| hit-stop | `Engine.time_scale = 0.05` for 0.12 s real (stagger.gd:570) | by design, restored by an `ignore_time_scale` timer |
| sounds / shake / alert | `play_sound("guard_block")` + `("stun")`, `shake`, `alerts.big` | trivial; WAVs 33/40 KB, cached in `RoAssets._sounds` |

The rest of the path is simulation or debounced, not break-frame work: `set_status` → `_update_tint` (one variable), `Save.bump("stagger_breaks")` → `mark_dirty` → `flush()` 2 s later (save.gd:830), gauge/StatusMarks rows LRU-cached.

**Steady state with warm caches is cheap** — the recurring cost is re-warming: the stars' bake (60 s idle trim) and the priority-13 flats (per-run `clear_flats()`) both sit exactly on the break cadence (`STUN 2.5 + LOCK 5.0 = 7.5 s`, stagger.gd:12-14).
The player's own logs corroborate real stalls at that cadence: the HITCH watchdog (main.gd:5973, frames > 150 ms) logged 200–580 ms stalls every ~6.7–14.9 s through the 2026-12-11 boss session (`saves/…/logs/godot.log`, 6639 lines), and `mod_probe_fps.txt` shows the big stalls (0.95–13.4 s) carrying a **+600 render objects / +12–14 k primitives** burst signature inside the stall window.
The renderer is OpenGL **Compatibility** (Mesa/radeonsi — godot.log header), so the RoEffect screen-texture shader is *not* compiled on this machine (`_add_material` falls back to `StandardMaterial3D`, ro_effect.gd:129) — shader compilation is ruled out as the per-break cost here. [HYPOTHESIS — the exact recurring line is not pinned; removing the package removes the cost source either way.]

## 40.2 The change

`MOD_STAGGER_QUIET: = true` — a const next to the consts it modulates, in `stagger.gd` itself (the §33/§39 shape).
One gate at the top of `break_fx()` calls the new `_quiet_break()` and returns; the shipped body below it is byte-identical, so **zero rewritten shipped lines and zero new `lint-allow.txt` rows**.

Removed by the gate: `Vfx.ray_flash`, both `Vfx.ring`s, `Vfx.burst`, the `RoEffect` stun stars, `hud.flash`, and the `time_scale = 0.05` hit-stop.
Kept (the feedback that carries information): the boss's own tint flash (`e.visual.flash()`), the `guard_block` + `stun` sounds, the camera shake (0.15 non-boss / 0.55 boss) and the ¡ATURDIDO! alert — the gameplay signal to dump damage into the break window.
Guest/net replay goes through the same gate (`net_set` → `break_fx(…, true)`): guests lose stars/flash/hit-stop too and keep the shipped "no local sound" behaviour.
A/B back to the shipped FX: `GameData.set_meta("stagger_fx_on", true)` in a debug build; the const is the permanent switch. Probe tag: `stagger_quiet=1` appended to `MOD_TAG` (enemy.gd).

## 40.3 Not done, on purpose

- The raid-mechanic stun stars (`mvp_raid.gd:3378 spawn_fx("stun", …)`) — a different event (raid mechanic), not the stagger break.
- `_forge_break` (smith-only) and `_thor` (thor_bolt-only) FX — different triggers; the user's report is the plain break.
- Non-boss status FX (`apply_status` → `spawn_fx(STATUS_FX[…])`) — mobs, not bosses.
- Camera shake — kept: one variable, no nodes, and it is the impact feedback; trivial to gate too if it still reads as intrusive.
- No measurement tap added: with the package gone there is no per-break allocation left to time; the HITCH watchdog and the `MOD_TAG` line are the verification.

## 40.4 Verification

- Build: `./build.sh --deep --install` — lint clean, `stagger: every source line present in the bytecode`, pack `c1db2e3ea580e72f667f409f…` (20 760 452 B) installed into `user://patches/patch_0.3.4.1.pck`.
  This install also carries the lean revert of §35–§37 that was built-but-not-installed on 2026-12-11 (CHANGELOG, top entry).
- Play-test (human): `./play.sh` (no arguments after `--`), break a boss and a mini-boss.
  Expected: no burst/rays/stars/screen-flash/hit-stop; sound + shake + alert remain; the break still stuns and the gauge still resets.
- Confirm the mod layer is live: the `MODPROBE enemy.gd mounted` line in the next `godot.log` ends `… altar_dist=[7,10]min=4.0 stagger_quiet=1`.
- Hitch comparison: `HITCH` lines in `saves/…/logs/godot.log` around break cadence should drop or vanish.
  If a 200–580 ms stall survives a *quiet* break, the cost is below the GDScript line (native FxBatch / radeonsi driver) and the next step is the §30.5-style tap on the remaining break path.
