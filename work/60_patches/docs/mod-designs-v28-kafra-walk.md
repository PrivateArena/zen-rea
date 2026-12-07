# §34 — mod v28 — the Kafra walk always offers the four blessings worth taking (built `ec19f182a6245ca1…`, not installed)

> Part of `../PATCH_SYSTEM.md` (the index of findings). `§N` references elsewhere in the repo — in
> `*.sh` comments, `effective_*/**/*.gd` mod comments, `mod-*.patch`, `lint-allow.txt`, `PLAN.md` —
> address these sections by number and resolve through that index.
> Sections in this file: §34 mod v28 Kafra walk offer.

## 34. mod v28 — a fixed four-card Kafra offer (built `ec19f182a6245ca1…`, not installed)

**Report (the player's words):** the Kafra walk shows up "every few minutes offering blessings"; set the other
blessings to 0 % and keep only **sweep, star, emperium, ymir** — "only these four blessings will always show up, the
rest won't as they are not useful".

### 34.1 What ships: cadence, pool, and how many cards

A walk is owned by `core/kafra_walk.gd` and gated on the Sage upgrade `kafra_walk` (`game_data.gd:8740`, `max 5`,
9000 Zeny): `on_here()` (`kafra_walk.gd:98`) requires `level() > 0`, so an unbought upgrade means no Kafra at all.
The numbers are one dict, `GameData.KAFRA_WALK` (`game_data.gd:14136`): every 240 s, `every_lv3` 180 s, `every_lv5`
150 s, a `start` of 6 s for the first walk at level 5, `life` 40 s on the field, `options` 3.

The card row is built by `offer()` (`kafra_walk.gd:186`, called once per spawn from `_spawn()` `:357`) and nowhere
else — `ui/menus.gd:21108 show_kafra_walk()` just renders whatever array it is handed, so the size of that array *is*
the number of cards, and its width comes from `opts.size()`:

```gdscript
	var n: = mini(4, int(GameData.KAFRA_WALK.options) + (1 if level() >= 2 else 0))
	var pool: Array = (GameData.KAFRA_WALK.pool as Array).filter( func(id): … four shipped gates … )
	pool.shuffle()
	if first:
		pool.erase("star")
		pool.push_front("star")
	return ["emperium"] + pool.slice(0, n - 1)
```

Three facts fall out of those five lines:

| fact | consequence |
| --- | --- |
| `"emperium"` is *prepended*, not drawn | it is never in `KAFRA_WALK.pool`, so it is card 1 of every offer at every level — it costs one of the `n` slots |
| the rest is `shuffle()` + `slice(0, n-1)` | the roll is **uniform over the eligible pool**, there is no weight table to zero out |
| `n` = 3 at Sage level 1, 4 at level ≥ 2, hard-capped by `mini(4, …)` | four cards is already shipped, so the UI needs no change — and at level 1 the walk *cannot* show four |

`KAFRA_WALK.pool` (`game_data.gd:14137`) is `["mvp_half", "valk_half", "ymir", "sweep", "golden", "star"]` and the
four shipped gates inside the filter drop an id when its effect is already pending or impossible:

| id | shipped gate | meaning |
| --- | --- | --- |
| `mvp_half` | `mvp_hp <= 0.0` | offered only while no MVP HP cut is pending (`boss_hp_cut()` `:466` consumes it) |
| `valk_half` | karma active **and** `valk_hp <= 0.0` | the Valkyria counterpart, only in a run with a karma route |
| `ymir` | `not ymir_for.has("mvp")` **and** `world.raid.supports(stage.mvp)` | only on a stage whose MVP the raid layer can hand the Heart to |
| `golden` | no live `world.runner` | a Poring Dorado is not already on the field |
| `sweep`, `star` | none | unconditional |

So the eligible pool is 4–6 ids and, at level ≥2 with all six eligible, each pool blessing has 3/6 = 50 % of
appearing; at level 1, 2/6 = 33 %. `sweep` and `star` are the two ids that are eligible in *every* walk, and the
slice is what still hides one of them.

### 34.2 The knob

One const, in the file it modulates, directly under `KAFRA_WALK_OPTS` (`game_data.gd:14145`):

```gdscript
const MOD_KAFRA_KEEP: = ["emperium", "ymir", "sweep", "star"]
```

`MOD_KAFRA_KEEP` is a whitelist, not a weight map — §34.1 shows there is nothing to weight.
The gate is two lines inserted between the shipped `pool` definition and the shipped `pool.shuffle()`
(`kafra_walk.gd:201`, after the `return true)` that closes the shipped filter):

```gdscript
	if GameData.MOD_KAFRA_KEEP.size():
		pool = pool.filter( func(id): return GameData.MOD_KAFRA_KEEP.has(id))
		n = pool.size() + 1
```

`n = pool.size() + 1` is the "always show up" half: after the filter `pool` holds exactly the keepers that the
*shipped* gates still allow, `+1` pays for the prepended `emperium`, and `slice(0, n-1)` therefore cannot cut a
keeper. It degrades instead of lying — on a stage where `ymir` is gated out the row is three cards, not four cards
of which one is a duplicate.
It also beats the shipped `mini(4, …)` in the useful direction only: `pool` after the filter is at most 3 ids here
(`emperium` is not one of them), so the row is never wider than the four the shipped UI already draws.

`MOD_KAFRA_KEEP = []` (or `./build.sh --restore`) gives the shipped roll back verbatim; both shipped statements are
untouched, so `patch --merge` sees a plain insertion and v28 adds **zero `lint-allow.txt` rows** — the §32/§33 shape
again, one new const plus one new branch.

### 34.3 The three that go, and what does *not* go with them

| dropped | why it is dead weight | what still happens anyway |
| --- | --- | --- |
| `mvp_half` | sets `mvp_hp` to 0.5 (0.4 from Sage level 4, `KAFRA_WALK.strong`) for **the next one MVP** (`pick()` `:246`) and is gated off whenever a cut is pending or no MVP is coming | the gate itself (`mvp_hp` stays 0.0, so `boss_hp_cut()` `:466` returns 1.0) already means "no effect if no MVP" — a full card slot spent on a maybe |
| `valk_half` | same shape for the Valkyria, and needs a karma route to exist at all | same |
| `golden` | spawns one Poring Dorado (`world.spawn_runner()` `:261`) for a Zeny race that the player has to chase | **Golden Porings are not removed from the game**: `main.gd:20507-20511` spawns them on `RUNNER.check`/`RUNNER.chance` independently, the debug menu still has the button (`debug_menu.gd:1245`), and a still-live runner still refreshes its life through the shipped branch in `pick()` `:259` |

Nothing is deleted from `KAFRA_WALK_OPTS` or `KAFRA_WALK.pool`. `mvp_raid.gd:1153` reads
`KAFRA_WALK_OPTS["valk_half" | "mvp_half"]` to print its own boss-HUD text and `debug_menu.gd:17914` iterates the
whole dict, so a shrunk dict would crash those paths for a cosmetic gain; they stay authoritative data, the mod only
stops offering the cards.

### 34.4 Deliberately not touched

* `KAFRA_WALK.every` / `every_lv3` / `every_lv5` / `start` — the cadence was not part of the ask, and "every few minutes" is the shipped 4/3/2.5 min.
* `KAFRA_WALK.strong` (level-4 buffed values) and `emp_mult` / `ymir` / `star_*` — the strength of the four keepers is untouched; v28 changes *which* cards, not what they do.
* `SAGE_UPGRADES.kafra_walk` cost and levels — the mod does not sell back the +1-option level, it just makes that level meaningless.
* `first`'s star-priority (`kafra_walk.gd:209-211`) — it runs after the gate and only reorders the row; with all keepers present it is a free cosmetic.
* any player-owned setting, per the standing rule (`AGENTS.md` "Patch shape").

### 34.5 Verification

No probe this time, deliberately: the shipped code path writes `kafra.opts` once per spawn and the result is the whole visible UI, so the test is *look at the Kafra*, not *read a file*. Adding a `mod_probe_kafra.txt` would mean a second rewritten-adjacent site for a boolean answer.

* `./build.sh --deep` — clean; `kafra_walk: every source line present in the bytecode`, and the four flagged
  `game_data` / `enemy` / `main` / `tower_events` lines are the pre-existing ones from §25–§33, none new.
* The built pack itself was re-extracted and decompiled: `scripts/autoload/game_data.gdc` → `game_data.gd:14160`
  `const MOD_KAFRA_KEEP: = ["emperium", "ymir", "sweep", "star"]`, and `scripts/core/kafra_walk.gdc` → the three-line
  gate at `:205-207` verbatim. Bytecode is serializer-obfuscated (skill §3), so this round-trip, not `grep`, is the proof.
* `work/60_patches/wings_test/run.sh` on the v28 layer: `0 failure(s)` — the untouched wings knobs still hold.
* `git diff v0.3.4.1-decompiled -- work/60_patches/effective_0.3.4.1/scripts/core/kafra_walk.gd | grep -c '^-[^-]'`
  → `0` — no shipped line removed, so no `lint-allow.txt` row (PLAY: keep that invariant if the dev rewrites `offer()`).
* Play-test rows: `PLAN.md` §1 (four cards every walk, `mvp_half`/`valk_half`/`golden` never, `ymir` missing on a
  stage whose MVP is not raid-supported).
