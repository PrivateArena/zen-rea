# §30 · §32 — mod designs v25–v26 — client performance: horde card pickups and drop-marker glow

> Part of `../PATCH_SYSTEM.md` (the index of findings). `§N` references elsewhere in the repo — in
> `*.sh` comments, `effective_*/**/*.gd` mod comments, `mod-*.patch`, `lint-allow.txt`, `PLAN.md` —
> address these sections by number and resolve through that index.
> Sections in this file: §30 mod v25 pickups, §32 mod v26 glow.

## 30. mod v25 — horde card pickups: the merge pile is the amplifier, the save write is the cost (built `9b1ae93a706f5b57…`, not installed)

**Report (2026-12-08, human play-test of v24 on the live 0.3.4.1 layer):** horde mode hitches when monsters die and
drop cards, worst when the player walks over the drops - "they get merged into eternal and this causes lag".
Offered hypotheses: the merge is too aggressive, or the maths is inefficient.

**Verdict [VERIFIED: every line on the path read, plus the live probe from the run that lagged]: the maths is
fine, the merge is innocent, the cost is per-copy work - and the biggest single item is our own probe scan on
top of the shipped `Save.flush()` per copy.**

### 30.1 The load, measured from the player's own run

`user://mod_probe_cards.txt` written by v24 during the reported run:

```
run: hell=0  danger=10  time=1804 s  mvps_killed=0  level=964
cards this run: mvp=15  other=40357  total=40372
```

`run_cards` gets one row per **copy**, so that horde run collected **40 372 card copies in 30 minutes (~22/s)**.
Why horde specifically: the card roll happens once per *packed* monster (`_drop_specials`, `main.gd:15485`,
`for i in fused:`), `drop_rate()` carries `horde_loot_k(horde_level())` (`main.gd:288`), and `CARD_DROP_CHANCE`
0.00038 × ~11 kills/s is still small - it is the fused re-roll times the horde loot term that turns a normal
run's dozen cards into tens of thousands. And `profile.json` on disk is **1 017 436 bytes**.

### 30.2 What one copy used to cost

`World._collect` (`main.gd:18938`, `"card"` branch at `:19051`) delivered a pile with
`for i in value: _take_card(...)`, and `_take_card` was the whole body. Per copy:

| per copy | site | cost |
| --- | --- | --- |
| `Save.add_card` → `flush()` | `save.gd:1449` → `:830` | **`JSON.stringify` of the whole 1 MB profile + `open_encrypted_with_pass` + write + two renames**, every single copy. ~40 000 of these per horde run = tens of GB of encrypt-and-write, ~22 times a second, every second |
| `_probe_cards` (our v17 tap, §23) | the v17 site, now `_probe_cards` `main.gd:5431` | rewrites `mod_probe_cards.txt` **and re-scans all of `run_cards`** to recount MVP cards. At 40 k rows that is ~8 × 10⁸ dict reads per run, each scan growing linearly through the run - the "it gets worse the longer I play" half of the report |
| `Player.recompute()` | `player.gd:2829` → `:2960` | the ~250-line full stat / set / card / pet / dish / title rebuild (`equipment.effects()`, `equipment.mods()`, `active_sets()`, `Save.tower_top()`) |
| `emote(player, "idea")` | `main.gd:17641` | a `RoVisual` node |
| `card_label` → `number()` | `main.gd:5485` | a damage-number popup through `_prune_numbers()` |
| party members | `give_card` | `h.add_card()` → **another `recompute()` per hero per copy** |

`Player.add_card` also runs `_auto_socket_card` → `socket()` → `card_bag.has()`/`erase()`, which scan
`equipment.card_bag` - an array that in a horde run grows to roughly the copy count once the ~10 item sockets
are full. That one is *not* fixed here (it needs a data-structure decision, see PLAN); it is O(bag) only while
a socket is still free, so it is a tail cost, not the head one.

### 30.3 What the merge does, and why loosening it would have made it worse

`PICKUP_CAP {"card": 12}` (`game_data.gd:13341`) + `_merge_pickups` (`main.gd:18864`) every
`PICKUP_MERGE_EVERY = 0.5` s collapses a card rain into ≤12 nodes, summing `value`. It does not *cost* the frame
it runs in - it decides how big one **collect** is. Merging later or less would mean more nodes alive (each with
a beam, a glowing ground mark and two tweens), more `_merge_slide` tweens, and the same copies split over more
frames - the total work is unchanged and the node churn grows. The merge is what keeps the pile from being 400
Sprite3Ds; it is not the problem.

**The maths is not the problem either.** `HordeCards.tick(self)` runs every frame (`horde_cards.gd:65` ←
`_run_director`, `main.gd:6713`) but early-outs on `if n <= have: return` *before* building any array;
`progress()` → `Save.eternal_free()` → `eternal_used()` scans `Save.storage()` but only for ids that just became
fresh; and `EternalList.show_won` is keyed on `str(won)` so it rebuilds only when the pool changed and only while
the header is hovered. Nothing on the horde card *arithmetic* is quadratic.

### 30.4 The fix

1. **Batch the collect** - `_take_card(id, at)` keeps its signature (callers: `net_sync.gd:2631`,
   `horde_arcade.gd:518`, `debug_menu`) and dispatches to `_take_cards(id, n, at)` (`main.gd:5384`):
   `Player.add_cards(id, n)` (`player.gd:2840`, n socket attempts, **one** `recompute()`),
   `Save.add_cards(id, n)` (`save.gd:1469`, one `cards_found += n`, one dirty flag), one `_probe_cards`, one
   `_card_taken(...)` (`main.gd:5454`) - the shipped reveal/log/label block, same text, with the label reading
   `Carta: X  x12`. `give_card(h, id, n)` → `give_cards` for the party's share.
   The batch path is used for **n = 1 as well**, because the n = 1 case is what runs 40 000 times a run.
   `run_cards` still carries one row per copy, so the run summary and the probe count exactly what §23 tuned
   against; the "new card" reveal still fires, once, for the first copy of a pile.
2. **No per-copy save write** - `Save.add_cards()` marks the profile dirty and does **not** `flush()`.
   `Save._process()` writes the flag within `DEBOUNCE` (2 s) and `_notification()` flushes on close / pause /
   focus-out / exit; `add_zeny()` (`save.gd:1026`) already uses exactly this pattern for the hottest counter in
   the game. Worst case is the last 2 s of cards, i.e. the shipped exposure for zeny, ore and xp. This is the
   single biggest win: ~40 000 encrypted 1 MB writes per horde run → ≤0.5/s.
3. **A counter instead of a scan** - `run_mvp_cards` (`main.gd:5361`, reset with `run_cards` in `start_run`) is
   incremented per copy, so `_probe_cards` never re-reads the list. The file write is throttled to
   `GameData.MOD_PROBE_MS = 1000` ms unless the card is a new find.
4. **Merge the drop into the pile that is already lying there** - `_card_stack_into(at, id)`
   (`main.gd:18561`), first thing in `_drop_item`: when more than `PICKUP_CAP.card` copies of one id are lying
   around, a new copy of that id landing within one `PICKUP_MERGE_CELL` (2.5 m) of one of them just increments
   that pile's `value`. No `Sprite3D`, no beam, no glow, no tweens, and the 0.5 s merge pass has nothing left to
   do for cards. **The cap is the gate on purpose**: `_merge_pickups` early-outs at `lying.size() <= cap`
   (`main.gd:18905`), so *below* the cap the shipped game leaves every copy where it fell - stacking there would
   relocate a copy up to 2.5 m from where it dropped, possibly out of the 0.6 auto-collect reach of a player who
   is running away from the pile, for two sprites 1 m apart that would both have been collected. The target
   filter mirrors the merge pass exactly (`not pull`, `not hop_t`) so we only ever do what the pass would.
5. **Growth diagnostics in the probe** - a new line, `growth: player.cards=… equipment.card_bag=… horde_won=…
   ids`, so the next play-test says whether §30.2's `card_bag` tail matters and how the 40 k splits.

### 30.5 Verification — a tap, not a flag: the developer's `*-test` suite cannot run on our layer

The first version of this fix added a `--hordefps-test cards <n>` bench. **It would never have measured
anything**: `Updater._enabled()` (`updater.gd:130`) returns false for *any* user argument that starts with
`--` (except `--update-url` / `--lang`), and the updater is what mounts `user://patches/*`. So an in-game test
flag runs the **stock 0.1.273** `debug_menu.gd`, never ours - `play.sh` shouts exactly this warning before it
launches. That is why `AGENTS.md` forbids arguments after `--` for mod work, and it is worth writing down in
full: **no `*-test` / `*-tour` / `*-shot` in the retail build can ever exercise a modded script.** (The
standalone `wings_test/` harness works because it is a generated Godot *project*, not the game: `godot
--headless --path wings_test`, where `OS.has_feature("editor")` is what selects `profile_dev`.)

The measurement is therefore a **runtime tap**, like every other `mod_probe_*.txt`: `_take_cards` counts
events/copies/microseconds and `_card_stack_into` counts joined drops, all reset per run, flushed by the same
throttled probe. After one ordinary horde run with the mod mounted (`./play.sh` → `./play.sh --probe`):

```
cards this run: mvp=15  other=40357  total=40372
growth: player.cards=40372  equipment.card_bag=40361  horde_won=63 ids
cardlag: events=5210  copies=40372  flushes_not_done=35162  drops_stacked=33400  collect=612 ms  collect_worst=4.10 ms
```

* `flushes_not_done = copies - events` is the work removed: on the v24 numbers above, **35 162 encrypted writes
  of a 1 MB profile** that the run no longer does, plus the same number of `recompute()` calls, probe scans,
  emote nodes and popups.
* `drops_stacked` counts cards that joined a lying pile instead of spawning a node + beam + glow + two tweens.
* `collect_worst` is the worst single frame cost we still pay, in ms. If a lag spike survives this fix and
  `collect_worst` stayed small, the spike is somewhere else (first suspects: PLAN §2 items 3 and 4).
* `equipment.card_bag` is the size of the array that `socket()` linearly scans while a socket is still free.

`collect_*` deliberately brackets everything a pickup event costs, throttled probe write included; the event
and copy counters are bumped *before* the work so the `cardlag:` line written during event *k* already reports
*k*. The two metas are still there for a hand-check by someone who can rebuild with them flipped
(`GameData.set_meta("card_batch_off", true)` in `World._ready()` for a debug build); they are not reachable
from the CLI, which is the whole point of this subsection.

### 30.6 Knobs, gates, caveats

`MOD_CARD_BATCH` / `MOD_CARD_STACK` / `MOD_PROBE_MS` (`game_data.gd:13359-13361`); each feature is gated on its
const **and** the absence of its meta, so the const is the permanent switch and the meta the A/B. `MOD_TAG` →
`mod-v25 on 0.3.4.1 … card_batch=1 card_stack=1 probe_ms=1000`; probe version string → `mod-v25`. Seven shipped
lines are rewritten → seven `lint-allow.txt` rows (the mod-v25 block). `build.sh`: lint clean, 16 scripts
compiled, 86 members, every override shadows a mounted pack, `mod_apply.sh --check`: 0 conflicts / 0 moved /
0 lint gaps.

1. `_fuseloot_test` / `_hordefps_test` and friends count *pickups* per kill, and a stacked drop is one pickup
   for two cards - but they are unreachable with the mod mounted (§30.5), so they only ever measure the
   shipped behaviour. If a future release finds a way to run them on our layer, remember this.
2. `mod_probe_cards.txt` is now a throttled snapshot (≤1 write/s unless a new card), so `play.sh --probe` can be
   up to a second behind. The four original lines are unchanged except the version tag and the new
   `probe_throttle_ms=` field; the `growth:` line is new.
3. `give_card` / `card_label` gained an optional `n` defaulted to 1, so every other caller is bit-for-bit the
   old behaviour. `give_cards()` sends **n** separate `net.send_got(h, "card", id)` messages on purpose:
   `net_sync._on_got("card")` (`net_sync.gd:2630`) is not cosmetic, it calls `World._take_card` - collapsing it
   would hand a co-op peer 1 copy where the hero it watches got n, and a client on the official layer would
   choke on a `[id, n]` payload. A recorded replay still writes `["cn", at, card_id]` without the count
   (`card_label`), so a recorded pile replays as one label - cosmetic, replay-only.
4. Card pickups are no longer durable inside the last 2 s (was: inside the last copy). Nothing else about the
   save changed.

## 32. mod v26 — drop-marker glow: a cap, two knobs, zero rewritten lines (built `f5e27bdfa399df37…`, not installed)

**Report (after v25 was installed and played):** horde is "10× better", but with ~100 mobs on screen the
frame rate still sits at 12-25 and the glow discs under the drops are the suspect.

**What one marker actually is.** `World._drop_marker` (`main.gd:17279`) is called for every dropped
`card` / `tame` / `branch` / `power` (`_drop_item`, `:18641`), every `ore` (`:17522`), every `chest`
(`:17427`) and every coop pickup (`:3820`). It draws two things:

| part | code | gate today |
| --- | --- | --- |
| the beam (a 6-10 m tall quad for chests, 3-4 m for items) | `Vfx.beam` | `beam_height > 0`, `own_fx_alpha > 0.01` and **capped at `DROP_BEAMS_MAX = 8`** |
| the ground glow | `Vfx.ground_glow` → `_flat` (`vfx.gd:2062`) = a **new `Sprite3D`** with a 128×128 radial texture, `shaded = false`, alpha-blended | **none** — one per drop, forever, plus `create_tween().set_loops()` touching `modulate:a` twice a second, per second, per glow |

So unlike the rest of the game's ground effects (`Vfx._flat_add` / `Vfx.glow`, which go through the
MultiMesh batchers with `FLAT_MAX` / `GLOW_MAX` and a native `FxBatch` backend), the *marker* glow is an
unbatched node per item. With `PICKUP_CAP` keeping ~12 cards + 15 ore + 8 branches alive and chests
**uncapped**, a horde screen holds a few dozen extra Sprite3Ds, extra tween objects and extra draw calls
until the pile is collected.

**The fix, deliberately the smallest shape** (house rule added to `AGENTS.md`: no rewritten shipped line
where an insertion does the job, and nothing that reads or reshapes a setting the player configured):

* `MOD_DROP_GLOW: = true` (`game_data.gd:6619`) — `false` removes drop glows entirely. Item sprite + beam
  still mark the drop.
* `MOD_DROP_GLOW_MAX: = 8` — the same trick the beam already uses: while 8 glows are alive, no more are
  created. Which 8 is drop order, so a late chest may have no disc; its sprite and (if under the beam cap)
  its beam are still there.
* `main.gd`: `var _drop_glows` (a pruned reference list, exactly like `_drop_beams`) and, inside
  `_drop_marker`, three inserted lines above the shipped ones. **The shipped glow/tween lines are byte
  identical and untouched**, so `patch --merge` on a future dev layer sees an insertion, and there are
  **zero new `lint-allow.txt` rows**.
* New `markers:` line in `mod_probe_cards.txt` (`_probe_cards`, our function), sampled at the throttled
  1/s cadence: `glows=8/8 beams=5 draw_calls=… fps=… pickups=… enemies=…`.

**Not done, on purpose:** no `Vfx._skip()` / `Vfx.quality` coupling (that would make your own
Options > Graphics behave differently because of us), no new `memlog.csv` columns (two rewritten shipped
lines for instrumentation the probe can carry instead), no change to `perf_mode` / `adaptive_gfx`. Two
shipped switches do exist and need no code from us — `Options > Gráficos > Gráficos adaptativos`
(`adaptive_gfx_default()` is **false on desktop**, `game_data.gd:14242`, so it is off unless you turn it
on) and `Modo rendimiento` (`World.set_perf_mode`, `main.gd:21248`, which you already configured).

**Is it really the glows? [HYPOTHESIS, one run from being settled]** — 30-40 glows are ~1 % of the screen
area at that zoom, so this is *node + draw-call + tween* overhead, not fill-rate, and it is one contributor
next to 100 mobs, their shadows and the damage numbers. The `markers:` line answers it: play, and compare
`fps` with `draw_calls` at `glows=8/8` against the same moment with `MOD_DROP_GLOW` flipped to `false`
(`./build.sh --install`, ~30 s). If the frame rate moves with the knob, keep it off; if `draw_calls` stays
high with `glows=0`, the cost is elsewhere and PLAN §2's other suspects are next.
