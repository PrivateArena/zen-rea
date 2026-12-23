# CHANGELOG — Midgard Survivors RE

What happened, in order, newest first. This is the **diary**: findings get written up in
`work/60_patches/docs/*.md` (numbered §, index in `work/60_patches/PATCH_SYSTEM.md`) or
`work/60_patches/SWORD_WINGS_FARM_GUIDE.md`, decisions and
procedure live in `AGENTS.md`, unfinished work in `PLAN.md`. An entry here says *that* it happened and points at
the section that explains *how*.

Every entry names the pack it produced (or "installed") so a sha256 from `./play.sh --status` can be traced back.
Never delete an entry; append above.

---
**2026-12-23** — **Morroc timing: `MOD_MORROC_FIXED_AT_FROM` (built `e26fd1f3bcced2cb…`, NOT installed)** — the normal spawn's random `randf_range()` was 300–360 s (`MORROC.from` 300 + `window` 60), not 4–6 min.
The new knob pins it to the shipped lowest time, 300 s = 5:00, while `MOD_MORROC_SPAWN = 2.86` keeps the normal chance roll always passing.
The original random line remains for `false`; Endless and the Infinite finale are unchanged.
`./build.sh` passed compile, lint, member and shadow audits. Play-test owed (PLAN §1).

---
**2026-12-19** — **mod v47: `MOD_ALTAR_EVERY_MIN` + `MOD_KAFRA_DIST` — the altar gap pinned to its low end, the Kafra walk on the altar ring (built + installed `43bd37070c0c0441…`)** — the asks: "make the spawn period of the altar use the minimum number — I remember 65-80, I want 65, do not go under the lowest value" and "make the Kafra blessing stand near my unit like `MOD_ALTAR_DIST`". Findings (§50, pristine 0.3.7.6): the gap is TWO tables behind ONE roll site — `ALTAR_EVERY 60-90` s default, `TEMPLE_ALTAR_EVERY 65-80` s only under the Temple constancy blessing (`temple.gd:412`; the 65-80 is what the temple window quotes) — and `altars.gd _next_wait()` also arms the FIRST altar timer (`:70`). The knob `MOD_ALTAR_EVERY_MIN = true` (group B) early-returns the live table's LOW end: 60 s normal / 65 s constancy — never under a shipped bound, a dev retune is followed; mean 75 → 60 s = +25 % altars. The Kafra walk stands on `KAFRA_WALK.dist 18-26` tiles after its first visit (`start_dist 6-10`); `MOD_KAFRA_DIST = [7,10]` (group F) replaces that ask in `_spawn()` for every Kafra AFTER the first (the first already ships closer), the shipped 3-rung search tightens 7 → 4.2 → 2.1 inside the same far bound. Two insertions, six inserted lines, **zero rewritten shipped lines, zero lint-allow rows**. `MOD_TAG` (stale `mod-v44 on 0.3.7.3` since the v45/v46 retunes) bumped in player.gd + enemy.gd to `mod-v47 on 0.3.7.6` + tokens `altar_every=min kafra_dist=[7,10]`. `./build.sh --deep --install` clean; `mk_probe.py 0.3.7.6` unaffected. Play-test owed (PLAN §1).

---
**2026-12-14** — **mod v44: `MOD_OATH_NULL` — the Kyrie Eleison + Open Wounds oaths pay their points but throw nothing (built + installed `486782200a63606d…`)** — the ask: "nullify the annoying oaths — Kyrie (mobs get a shield) and Open Wounds (healing reduced/limited) — even with them checked; no battle effect, keep the bonus". Findings (§47.1, pristine 0.3.7.3): each effect has exactly ONE roll site — the kyrie barrier is the `randf() < oath_value(...)` branch in `Oaths.on_spawn` (`oaths.gd:48-57`, and `kyrie_soak` is dead if `e.kyrie` never > 0), and both wounds halves sit in `World._hell_setup` (`main.gd:22406` heal_mult term + `:22413` `WOUNDS_CAP` branch); every reward (zeny/materials/XP/star crumbs/on-hit/score/Hel Tower) keys off `oath_points()`, which reads the sworn dict, not the effect — so nullifying cannot shrink the payout. The knob: group H `MOD_OATH_NULL = ["kyrie", "wounds"]` + `mod_oath_null()` (`game_data.gd:503`), zeroing the rank in front of the shipped `if` at three insertion points (5 lines, **zero rewritten shipped lines, zero lint-allow rows**); the shipped Hell heal penalty (`HELL_HEAL`/`HELL_HEAL_CAP`) and the player's own Kyrie Eleison skill stay. `MOD_TAG` → `mod-v44 on 0.3.7.3` + token `oath_null=[kyrie,wounds]`. `./build.sh --deep --install` clean (oaths + main round-trip every line). Play-test owed (PLAN §1).

---
**2026-12-14** — **mod v43: `MOD_KARMA_ALTAR_EVERY_MAX` — karma altars always come at the low beat (built + installed `27277ca0b4814fc6…`)** — the ask: check the Hel/Baldur spawn mechanic, then make it "always roll the lowest 150 s". Findings first (§46.1, all verified on the pristine 0.3.7.3 decompile): the pair is a **timer, not a roll** — `karma.gd tick` re-arms a countdown of `randf_range(150,210)` s, no probability gate, no karma-value dependence, no `ALTAR_MAX`, no `Temple.draw()` (forced id, and `temple.gd:247` filters every `"karma"` id out of the pool), first spawn ≈ t=180 s not 90 (counter init 90 + arm at 90), Hel-vs-Baldur a pure coin. The knob: `MOD_KARMA_ALTAR_EVERY_MAX = 150.0` (group B, under `MOD_KARMA_BALDUR`) as a **ceiling on the rolled gap** — `minf(shipped_hi, knob)` inside the one rewritten shipped line, so 150 pins every gap to the low bound (11 vs ~9.5 per 30 min, +16 %; first spawn unchanged) and any value ≥ 210 restores stock through the same line. Not touched: first-spawn timing, the demon timer, the de-dup, the coin, the ring. `MOD_TAG` finally bumped `mod-v40 → mod-v43 on 0.3.7.3` in both files + token `karma_altar=150`; lint-allow +1 row. `./build.sh --deep --install` clean ("karma: every source line present in the bytecode"). Play-test owed (PLAN §1).

---
**2026-12-13** — **mod v42: `MOD_FOCUS_AT_PLAYER` — the rhythm focus circle rides on the character (built + installed `3a62b073ffc76832…`)** — the ask: the Clown/Gypsy ("Gypsy/Bard") rhythm disc lands 3-5 m away every beat and a 1.7 m grading circle at 4+ m/s is the only thing standing between the player and the 2.20x (8 × `RHYTHM_DMG 0.15`, `player.gd:3910`) — so put it under the feet. Shape (§45, KNOB SECTION group G): one const + two insertions, **zero rewritten shipped lines** — `Encore.place_focus()` heads with `p.focus_at = p.position` when the knob is on (the shipped 6-try `find_point_around` stays untouched below the `return`), and `metronome_hud._process()` re-anchors each frame while a disc exists — the HUD already copies `focus_at` into the root position every frame, and it is the ONLY per-frame path for the local player on host and client (`encore.tick` needs a second hero, `main.gd:6410`; beats are 0.5 s apart). The shipped `in_focus()` grades, so the check is unmodified — it just now measures ≈ 0. Cadence, the `FOCUS_RUN 4`/`FOCUS_REST 2` rest beats, tap mode and the remote-hero scope are untouched; `false` = shipped behaviour byte-for-byte. `MOD_TAG` gains the `focus_circle=on_me` token. `./build.sh --deep` clean (encore + metronome_hud round-trip fully), installed on 0.3.7.3; play-test owed with the v39/v40 rows (PLAN §1).

---
**2026-12-13** — **mod v41: every `game_data.gd` knob consolidated into one `[MOD] KNOB SECTION` at the top of the file (built `8e9cd018186796b1…`, NOT installed — zero value changes, so the owed v40 play-test verdict still stands)** — the ask: stop grepping 18 345 lines to see what the mod does. All 12 scattered `[MOD]` blocks (drop rates, altar ring + buckets + scripted opening + crowd filter + karma coin, grade boost, drop-glow/card-pickup cost, wings, Kafra) now form one contiguous 449-line section under `extends Node`, led by an INDEX mapping every knob to what it modulates and where its roll site lives; the block comments moved verbatim (two mk_probe wording fixes), so no rationale was lost. Rebuild method: a diff-driven Python lift takes every moved/rewritten line verbatim from the modded file onto the pristine base (the `scripts_full_0.3.6.1` copy — byte-identical to `v0.3.6.1-decompiled`), and an inverse check proves the shipped body is byte-identical to pristine except the intended edits. The four touch points that cannot move stayed in the body, each now carrying a one-line pointer back to the section: the three in-place rewrites (`GACHA.odds`, `UNIQUE_*`/`KARMA_UNIQUE_CHANCE` ×`MOD_UNIQUE_MULT`, `LEGENDARY_*` ×`MOD_LEGEND_MULT` — six lines, all already listed in `lint-allow.txt`) and the one inline gate (`grade_chance()`). Net diff vs the baseline: **5 hunks (was 13), +461/−6**. Tooling: `work/logs/altar_odds/mk_probe.py` now cuts two regions — shipped `ALTAR_EVERY..TEMPLE_FAVOR_REPEAT_K` + the `[MOD]` altar group `MOD_ALTAR_DIST..MOD_KARMA_BALDUR`, shipped first so `ALTARS` precedes the helpers — MUST list unchanged; the re-extracted `altars_data.gd` (377 lines) is `godot --check-only` clean. Forward references (helpers at the top reading `ALTARS`/`POWER_DROPS` defined below) verified on both parsers: Godot 4.7.2 `--check-only` and the GDRE compile. `./build.sh --deep` passes (18 scripts compiled, lint, member + shadow audit, deep round-trip with only the pre-existing advisory rewrap) and re-exported `mod-latest.patch` (2 232 lines). No knob value changed → `MOD_TAG` stays `mod-v40`; install it with the next `--install` after the owed v40 play-test (PLAN §1).

---
**2026-12-12** — **mod v40: `MOD_ALTAR_SCRIPTED` — write the altar opening yourself, then back to the buckets (built + installed `3f5db3e4903de289…`)** — the ask: odds cannot promise an opening, so the player asked for an order — "every game Thor first, then 3 Emperiums, then 2 Thors, then back to random" (simulate an ideal altar-luck run).
`MOD_ALTAR_SCRIPTED` (`game_data.gd:12702`, shipped with exactly that `thor,emperium×3,thor×2` array) — slot k = the (k+1)-th OFFER of the battle; `[]` = off; past the array the v39 game resumes unchanged. The helper `mod_altar_scripted(index)` (`:12724`) is called at the roll site with `_drawn.size()`, four inserted lines between the shipped `Temple.draw()` and the shipped `if pick == ""` return (`altars.gd:548-550`, **zero rewritten shipped lines, zero lint rows**): the random pick still rolls and is discarded, the scripted pick flows through the shipped append + `prayer()` lines, so the repeat decay, the bad cap and the once-skip all count scripted offers and the player's PREFER/AVOID still decides the good/bad side.
The script OUTRANKS the skip lists and the temple tier gate (the array IS the wish) — but not the prayer, not karma's baldur/hel coin, not net/debug forced spawns (they never pass the roll site; coop clients replay the host's scripted order). A typo'd id degrades only its own slot to random and `mod_altar_problems()` names it in `mod_probe_altar_odds.txt` at every battle start. Tooling: `sim_tier.gd` part **G** reads the live array back through the extracted helper (`odds_0.3.6.1_v40.txt`, ALL PASS exit 0), `mk_probe.py` MUST now covers the const + helper. MOD_TAG → `mod-v40 on 0.3.6.1` + token `altar_script=[thor,emp,emp,emp,thor,thor]`. Full write-up **§44**.

---
**2026-12-12** — **mod v39: altar odds become three name-lists — assign the altar, not the number (built + installed `e8285c5a564a74d7…`)** — the retune the player asked for: `MOD_ALTAR_W` still listed eight ids while `Temple.gods()` rolls **thirteen** (0.3.0 added `freyr`/`ullr` ungated, `eir`/`skadi` at temple 3, `vidarr` at 5 — never listed, riding their shipped `w` between our 6.0 and our 0.8 for five versions, §42.4), and the ask was a knob that is *assigned* rather than computed: "good" more likely, "mid" less, "bad" at most once a battle, and "be careful with the pity system that might still make bad show up often".
`MOD_ALTAR_TIER` (`game_data.gd:12659`) = `{"good": [odin, thor, loki, emperium, ullr, freyr, vidarr], "mid": [yggdrasil], "bad": [freyja, niflheim, valkyrie, eir, skadi]}` + `MOD_ALTAR_TIER_W` (`:12674`) = `{good 12, mid 3, bad 0.05}` — one number per bucket, equal inside a bucket, an unlisted id keeps the dev's `w`, bucket names free-form (a fourth bucket is one line in each const). `mod_altar_weight()` (`:12707`) is now the single definition of the base weight, called from the one edited roll-site line `temple.gd:402`; `mod_altar_problems()` (`:12728`) prints unplaced/duplicated ids so the *next* dev patch cannot go unnoticed, and `Altars.reset()` (`altars.gd:71-81`) writes the whole per-tier table to `user://mod_probe_altar_odds.txt`.
The pity suspicion was right, and it is `ALTAR_REPEAT_K` (`temple.gd:404`, 0.6 per prior appearance over an untrimmed `_drawn`): decayed good altars hand the late battle to the never-drawn ones, so 0.3-weight bad altars went from 1.96% of the first roll to 3.54% of all rolls and 82% of battles (up to 6 bad altars in one). No weight fixes a *relative* effect, so the tail is a cap instead: `MOD_ALTAR_BAD_MAX = 1` (`:12684`) appends the guarded bucket to the shipped `skip` list after one offer (`altars.gd:521-541`, zero rewritten shipped lines) — the weight then only decides how soon, not whether twice (`MOD_ALTAR_BAD_TIER` names the bucket; the cap only ever *removes* ids, so a god the player marked PREFER is never argued with — the pity still forces it while the bucket is still in the pool).
Measured (`work/logs/altar_odds/sim_tier.gd`, new: 5 000 × 30-min battle replays, `odds_0.3.6.1_v39.txt`, ALL PASS, exit 0): good 15.97% of the first roll → 19.1% of offers, mid (yggdrasil) 3.99 → 10.1, bad 0.07 → 0.29 each; **one bad altar in 20.5% / 27.1% / 16.7% of battles at temple tier 0/3/5, never a second**; pool never empties with both filter arms on (5-6 ids always left). Part F sweeps the guarded weight (0.3 → 82% of battles, 0.1 → 47%, 0.05 → 27%, 0.02 → 11%, 0.006 → 4%) so a retune is measurable before it is built. Baldur is not in the pool (karma coin), so its nerf is `MOD_KARMA_BALDUR` **0.75 → 0.5** (`:12790`, ~4.5 vs ~4.5 per battle; both gods' `dmg` now share the `risk_dmg` multiplier where Hel's route pays 0.5/stack against Valhalla's 0.2). Tooling: `mk_probe.py` now cuts `ALTAR_EVERY … TEMPLE_FAVOR_REPEAT_K` so the sims call the game's own helpers (`probe_util.gd`), and it fails loudly if the cut stops short. MOD_TAG → `mod-v39 on 0.3.6.1`, tokens `altar_bucket=[good12,mid3,bad0.05] altar_bad_max=1 karma_baldur=0.5`. Full write-up **§43**.

---
**2026-12-12** — **mod v38 fix: float boundary in the stack arm — freyr/eir ×3 now arms the filter; verified by headless sim (built + installed `8774ce8b92d9d45b…`)** — extended the §42.3 odds tooling to v38 (`work/logs/altar_odds/sim_stack.gd`, data re-extracted by `mk_probe.py 0.3.6.1`): 200k-roll replays per tier + 20 000 × 40-min run replays (offer every U(60,90)s, tier-0 pool, player takes everything).
The sim caught a real bug in v38 as first written: three 0.3 stacks accumulate as `0.8999999999999998`, so the bare `>= MOD_ALTAR_SPAWN_STACK_AT` never armed for **freyr×3 / eir×3** (thor combos fine at 1.1–1.2; one run replayed a 4th spawn take) — now compared with a 1e-6 slack, one line at the roll site (**§42.6.1**).
Measured (`odds_0.3.6.1_v38.txt`, ALL CHECKS PASS, exit 0): armed roll = thor/freyr/eir **0.00%** at tier 0 and 3, pool 10→8 / 12→9 (never empty), reward share ×1.285 / ×1.321; filter arms in 98.3% of runs (p50 = 3rd spawn take, 15.0 min); spawn takes per run 7.04 (v36-effective) → 2.98 (v38, max 3); spawn offers after arming **0**. The 1.7% unarmed runs are offered <3 spawn altars — nothing to filter.

---
**2026-12-12** — **mod v38: altar filter's taken-stack arm — spawn altars stop rolling after 3 stacks even when the crowd is thin (built + installed `08977d7acb7ea163…`)** — play-test verdict on v36/v37: the crowd-capped filter never fired in a real run — after 3+ spawn altars thor/freyr/eir kept rolling.
Investigation: the installed pack (`051416d9…`) *did* carry the filter (decompiled the shipped `altars.gdc` out of the pck: `_crowd_near_cap` + the gate present; probes proved it was the running build) — its only arm keys on live crowd ≥ 102/120, and the director's fuse (1-in-4..25 plain-spawn throttle from 30 alive) pins any killing build far below that, so the gate never opened (**§42.6**).
Fix: `MOD_ALTAR_SPAWN_STACK_AT = 0.9` (`game_data.gd`, next to `MOD_ALTAR_SPAWN_CROWD_AT`) — the taken spawn total `altars.mod("spawn")` (thor 0.4 / freyr 0.3 / eir 0.3; three stacks = 0.9–1.2) arms the same skip-list filter regardless of crowd; sticky, the crowd arm stays for horde/events. One roll-site line, zero rewritten shipped lines, zero new lint rows; MOD_TAG `mod-v37`→`mod-v38` + token `altar_stack=0.9`. Full write-up **§42.6**.

---
**2026-12-12** — **mod v37: re-applied on official 0.3.6.1 (built + installed `051416d933c107ff…`)** — the dev's delta patch (`patch_0.3.6.1.pck`, 22 MB, **216 members, 135 `.gdc`**, same bridge 0.3.1; `orig/` sha `2600ca3fe56e69cc…`) moved **14 of our 18 patched scripts**. The big rewrites: `enemy.gd` 1 234 lines — Enemy's hot fields moved into a shared native-backed **mob store** (static `_store` + per-instance index `_ms`, the node is now a thin accessor shell), `menus.gd` 1 990, `player.gd` 1 752, `main.gd` 1 052, `game_data.gd` 1 076.
New dev mechanics that touch us: the tower/boss scaling cut (`BUILD_CUT_HP 0.1` / `BUILD_CUT_DMG 0.5` in `tower_run`/`boss_rush`/`world_boss`, and `BUILD_CUT_AT 30` — `run_save.gd` **discards tower/horde run saves written by older builds**, the dev's own reset, not ours); the mark-based altar repeat decay in `Temple.weight()` (PREFER/FAVOR/DEFY + a kind bonus); `HORDE_CAP 100→90` / `HORDE_CAP_COOP 120→110` — the §42 crowd filter reads them dynamically, so it follows the dev's values with no retune. Every other const the mod reads is unchanged; `altars`/`potential`/`tower_events`/`tower_traps` were not touched by the dev.
`patch --merge` conflicted **3 times**, all resolved by keeping the dev's code and moving the knob onto it (worked examples §19.1/§27.1): (a) `Temple.weight()` — the dev's new `mark` line stays, `MOD_ALTAR_W` rides the base `w` as before; (b) `tower_run.scale_enemy()` — the dev's `BUILD_CUT_DMG` term stays, our floor cap `fg` rides the exponent; (c) `enemy.gd` ×2 — the MOD const block re-lands at its class-level slot after the store refactor (`NO_RANGED`/`_ranged` moved mid-file, store-backed, dropped from the hunk), and the `_exit_tree` corpse decrement stays while the dev's 3-arg `untrack(…, not is_queued_for_deletion())` keeps its new position below the store cleanup. MOD_TAG `mod-v36`/`mod-v32` → **`mod-v37 on 0.3.6.1`** (both probe files).
Proof: audit conflicts 0 / moved 0 / lint gaps 0 (95 knob sites in the same function as v36); `wings_test/run.sh` 0 failures on the 0.3.6.1 text; 18 scripts compiled onto `orig/patch_0.3.6.1.pck`, **216→218 members** (`tower_events`/`tower_traps` land as new members — the 0.3.6.1 patch no longer shadows them, `temple` it does), shadow audit clean; `lint-allow.txt`: the tower damage row SUPERSEDED (dev added `BUILD_CUT_DMG`) + the 0.3.6.1 row added, two old MOD_TAG rows recorded. Play-test list: PLAN.md §1.

---
**2026-12-12** — **mod v36: crowd-capped altar filter — spawn altars stop rolling while the map is full (built + installed `06cc0ea2230ad4d1…`)** — player report: after 3 Thor altars the crowd sat at the cap and further spawn-increasing altars added no mobs, hence no XP/zeny — the director already drops the excess: hard cap `MAX_ENEMIES` 120 solo / 150 coop (`main.gd` crowd cap) + a fuse throttling plain spawns 1-in-4..30 from 25% of cap.
`MOD_ALTAR_SPAWN_CROWD_AT = 0.85` (`game_data.gd`, next to `MOD_ALTAR_W`): at ≥85% of the live cap (102/120 solo), `Altars.spawn()` pulls every positive-"spawn" altar — thor 0.4 / freyr 0.3 / eir 0.3 at tier ≥3 — from the `Temple.draw()` pool through the shipped `skip` list (pity included); data-driven, dynamic (rollable again when the crowd thins), forced spawns bypass. Zero rewritten shipped lines, zero new lint-allow rows; MOD_TAG `mod-v32`→`mod-v36` + token `altar_crowd=0.85`. Measured on a 200k-roll replay of the tier-0/3 pools (`work/logs/altar_odds/sim_crowd.gd`): spawn altars 0% when capped, remaining shares ×1.29 (odin 19.1→24.5%). Also recorded: freyr/ullr have been rollable at default w=1.0 since before the "8 ids" comment — the real tier-0 total is 31.4, not 29.4 (§42.4, no retune). Full write-up **§42**.

---
**2026-12-11** — **mod v35: star potential — junk-line suppression replaces the stats boost (built + installed `5232ea94915e9069…`)** — the devs capped every stat-% source at `STAT_PCT_CAP = 0.60` (official patch 0.3.4; `stat_pct_soft`, read in player.gd's stat calc, game_data.gd:6886), so the old `MOD_POT_KEY_W {"stats": 12.0}` boost chased a line that no longer scales.
`MOD_POT_JUNK = [def, heal, broken, stagger, hp, haste, mech]` at `MOD_POT_JUNK_W = 0.2` now pushes the seven dead kinds **down**: every useful kind 5.0 % → 6.9 % per line, the junk total 35 % → 9.7 % (3.6× rarer); junk still rolls (locks/transfers/collections untouched, nothing excluded).
Probe swaps `stats_lines`/`stats_w` for `junk_lines`/`junk_w`; MOD_TAG token `stats_w=12` → `pot_junk=[def,heal,broken,stagger,hp,haste,mech]@0.2`. Zero rewritten shipped lines, zero new lint-allow rows. Full write-up **§41**.

---
**2026-12-11** — **mod v34: the quiet stagger break — burst, stars, flash and hit-stop are off (built + installed `c1db2e3ea580e72f…`)** — player report: every boss/mini-boss break shows a light burst and ~0.5 s of lag, "pretty much every single time", CPU not the bottleneck, flashes bad for focus.
The break FX package in `stagger.gd break_fx()` is pure presentation — ray flash + 2 ground rings + burst sprite at `MVP_FX_PRIORITY`, the looping 63-frame "stun" stars RoEffect (per-frame meshes baked on demand, trimmed after 60 s idle), a full-screen hud flash and a 0.12 s `time_scale=0.05` hit-stop — and its recurring allocations (star re-bakes after the idle trim, priority-13 flats re-created after each run's `clear_flats()`) sit exactly on the 7.5 s break cadence (`STUN 2.5 + LOCK 5.0`).
`MOD_STAGGER_QUIET` gates one early return into a new `_quiet_break()` that keeps only the informational feedback: boss tint flash, `guard_block` + `stun` sounds, camera shake, ¡ATURDIDO! alert. Zero rewritten shipped lines, zero new lint-allow rows; A/B via `GameData.set_meta("stagger_fx_on", true)`; probe tag `stagger_quiet=1`.
**Note:** this install also carries the lean revert of §35–§37 below, which was built-but-not-installed until now. Full write-up **§40**.

---
**2026-12-11** — **revert: the v29 Tide-unstick (§35) + the v30 ranged push-in (§36) are out of the tree (built `f226fa25d8d0ff4b…`, NOT installed)** — the play-test verdict on the installed v33 pack came back "doesn't fix enemy unable to kill issue", so the three commits that carried the two knobs (97f4911, 13fcbf3, ba89162) are reverted to keep the patch lean.
Gone: `MOD_TIDE_UNSTUCK` / `MOD_TIDE_SHIELD`, the `tide_due` release in `Enemy.tick`, the `_tide()` stamp in `horde_arcade.gd`, `MOD_RANGED_PUSH` and the hold-line push in `enemy.gd` — the shipped Tide shield and the shipped ranged stand-off behave exactly as they did before v29.
Docs §35/§36 deleted with them; v31/§37 had already been reverted, so §35–§37 are permanent gaps (the house rule never renumbers) and the §37 pointers inside the §38/§39 text dangle by design.
Everything after them — the drop-rate + Morroc retune, §38, §39 — is untouched; the next `./build.sh --deep --install` is what puts the lean pack into `user://patches/`.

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

