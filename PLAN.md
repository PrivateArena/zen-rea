# PLAN — Midgard Survivors RE

The ordered todo list. Completed steps do not belong here — they go to `CHANGELOG.md` (dated entry) and, if they
taught something, to the right `work/60_patches/docs/*.md` file as a new § (+ a row in `PATCH_SYSTEM.md`).
Procedure lives in `AGENTS.md`.

## 1. Play-test mod v47 on 0.3.7.6 *(human — `./play.sh`, no args after `--`)*

**Morroc timing follow-up (`e26fd1f3bcced2cb…`) is NOT installed.** `MOD_MORROC_FIXED_AT_FROM = true` should start the normal Satan Morroc omen/boss at 5:00 instead of a random 5:00–6:00 when eligible; `MOD_MORROC_SPAWN` remains 2.86, and Endless/finale timing is unchanged. Play-test before installing.

**v47 (`43bd37070c0c0441…`) IS installed** on official 0.3.7.6 — everything through v44 plus the v45/v46 bucket retunes rides in it. New in v47 (§50): altars should land on the **flat low end of the shipped range** — every ~60 s (every ~65 s while the Temple "constancy" blessing is on), the first one at ≈ 1:00 instead of ≈ 1:15 — and every Kafra walk-in **after the first** should stand 7-10 tiles from the hero (the first visit still appears at 6-10, as shipped). Probe token: `altar_every=min kafra_dist=[7,10]`.

**v44 (`486782200a63606d…`) was installed** on official 0.3.7.3 — everything below (v43 karma cadence, v42 focus, v39 buckets, v40 script) rides in it. New in v44: `MOD_OATH_NULL` (§47) — swear **Kyrie Eleison** and/or **Heridas abiertas** (Open Wounds) at any rank: mobs should spawn with **no Kyrie barrier** (no "Kyrie" numbers, no blue tint, hits are never absorbed) and healing should be **un-cut by the oath** — the Character sheet's "Curación recibida" reads 100% outside Hell and 75% at Hell ≥ 2 (that 75 % is the shipped Hell penalty, not the oath), and the heal-per-second cap only appears from Hell ≥ 2. The points still pay: the run line "Juramento <pts>", the zeny/materials/XP/score bonuses all count both oaths as sworn.

**v43 (`27277ca0b4814fc6…`) was installed** on official 0.3.7.3 — everything below (v42 focus, v39 buckets, v40 script) rides in it. New in v43: `MOD_KARMA_ALTAR_EVERY_MAX` (§46) — in a normal (non-tower, non-raid) run the Baldur/Hel altar should now appear at ≈ 3:00 and then every **150 s flat** (5:30, 8:00, 10:30 …): 11 per 30 min vs ~9.5 before, the pair still an even coin.

**v42 (`3a62b073ffc76832…`) was installed** on official 0.3.7.3 — everything below (v39 buckets, v40 script, v41 knob-section restructure) rides in it. New in v42: `MOD_FOCUS_AT_PLAYER` (§45) — on a Clown/Gypsy with a song, the focus disc appears under the feet and follows while running; every rhythm bis should flash "¡Perfecto!" and the ♪ badge should climb to 8 / ×2.20 and hold, with the ~2-beat blank rest every 4 full cycles still there (that is shipped, not a bug).

**v41 (`8e9cd018186796b1…`) was installed on 0.3.6.1 and carried through the 0.3.7.2/0.3.7.3 auto-ports**: every `game_data.gd` knob lives in one [MOD] KNOB SECTION at the top of the file — zero value changes, and the `game_data.gd:NNNN` references in this section predate it (knob names unchanged — grep for them).

**v40 (`3f5db3e4903de289…`) IS installed** — v39 + `MOD_ALTAR_SCRIPTED` (§44): the first six offers of every battle are now written down in `game_data.gd:12702` — `thor, emperium, emperium, emperium, thor, thor` — then the roll reverts to the v39 buckets. v39 itself (`e8285c5a564a74d7…`, still everything below the script): `MOD_ALTAR_W` is gone, every rollable altar is now named in one of `MOD_ALTAR_TIER.good/mid/bad` (`game_data.gd:12659`) and takes that bucket's single weight from `MOD_ALTAR_TIER_W` (`:12674`, 12 / 3 / 0.05), with `MOD_ALTAR_BAD_MAX 1` (`:12684`) capping the bad bucket at one offer per battle and `MOD_KARMA_BALDUR` down 0.75 → 0.5 (`:12790`).
Before v38, **v38 (`8774ce8b92d9d45b…`)** added the altar filter's taken-stack arm (§42.6): the v36 play-test verdict was that the crowd-capped filter never fired (the fuse pins any killing build far under 102/120 alive), so `MOD_ALTAR_SPAWN_STACK_AT 0.9` arms the same filter once the taken spawn total reaches three stacks (a 1e-6 slack keeps freyr/eir ×3 = 0.8999… on the right side of the boundary, §42.6.1 — headless-sim verified: spawn takes/run 7.04 → 2.98, 0 spawn offers after arming). v37 itself re-applied mod v36 (§42) on official 0.3.6.1; the port changed no knob. The dev's patch rewrote Enemy onto a native-backed mob store and cut tower/boss scaling (`BUILD_CUT_HP 0.1` / `BUILD_CUT_DMG 0.5`), and `BUILD_CUT_AT 30` makes the game **discard tower/horde run saves written by older builds** — a fresh tower/horde run after this patch is the dev's reset, not the mod's. `HORDE_CAP` dropped 100→90 (coop 120→110); the §42 filter reads it live, so the filter threshold follows automatically.
The table's `game_data.gd`/`player.gd` line numbers are from the 0.3.4.1 era — the knob names are unchanged, grep for them.
v25 (`9b1ae93a706f5b57…`) **was play-tested** ("10× better"); v26 = v25 + the drop-glow cap (§32), v27 = v26 + the death-cosmetic vanish (§33), v28 = v27 + the fixed four-card Kafra offer (§34), v32 = v28 + the retune + the legendary/unique rate (§38), v33 = v32 + the altar ring (§39), v34 = the quiet stagger break (§40, also the lean revert of §35–§37), v35 = the star-potential junk suppression (§41), v36 = the crowd-capped altar filter (§42), v38 = the filter's taken-stack arm (§42.6, the v36 play-test verdict), v39 = the altar buckets (§43), v40 = the scripted altar opening (§44) — v32–v36, v38, v39 and v40 still owe a verdict on the rows below.
If an altar is still "far", read `mod_probe_altar.txt` (§39.3) before touching the const.
Since 2026-12-08 the save lives in `<repo>/saves/…` (HDD) and `play.sh` archives it before every launch
(§31) — the first launch is therefore also the first backup; check `saves/backup/` once. v24 = v23 re-applied onto that
layer, and v23 = v22 onto 0.3.4: `layer_diff` found **no balance const changed** in either port, so nothing was
retuned (analysis: `docs/official-updates-0.3.x.md` §29/§29.5). v25 = v24 + the horde card-pickup fix (§30, PLAN §2);
it still carries **five releases of unplayed balance change**: v18 (Morroc), v19 (rarity ramp, then
hand-retuned), v20 (power-drop mix), v22 (wings) and the v23/v24 ports. Read the probes
after one run (`./play.sh --probe`), then `./build.sh --deep --install`. The wings half has **no probe** — check it
in the UI (Kafra *Equipo inicial*, the Valkyria screen, the warehouse sell) and re-run `wings_test/run.sh` after any
edit (it now reads the layer named by `state.json`, not a hardcoded one).

| Check | Expected | Retune at |
| --- | --- | --- |
| **first backup exists** | after the next launch, `saves/backup/<stamp>-pre.tar` (~18 MB) and, on a clean exit, `-post.tar`; `./work/60_patches/savedir.sh status` lists them (§31) | `--no-backup`, `--backups=N`, `--backup-dir=DIR` |
| **mount first** | `./play.sh --status` says `MODIFIED` for `patch_0.3.6.1.pck` once installed; a probe file missing = the mod is not mounted | `./play.sh --layer game_data.gdc` |
| **power-drop mix** (§26, §29.2) | `user://mod_probe_power.txt` ≈ 49 % Bubble Gum / 49 % Berserk Potion / 1 % Frozen Rose / 1 % Token of Siegfried. **v23 difference:** the dev deleted the `* drop` term from the non-elite roll, so with `MOD_POWER_RATE 1.0` the cadence is now *independent of drop rate* (~1 per 606 kills at 0 drop rate, and the same for drop-rate builds — v22 gave them more) | mix `MOD_POWER_W` (`game_data.gd:13820`), cadence `MOD_POWER_RATE` (`:13826`) |
| **level-up rarity ramp** (§25, hand-tuned to `[0.01, 20, 47.495, 32.495]`) | `mod_probe_choices.txt` must read `weights=[0.01, 20.0, 47.495, 32.495] luk=…` at the luck ceiling: Común 0.01 %, Rara 20 %, Épica 47.5 %, **Legendaria 32.5 % ≈ 1 offer in 3.1**; Común/Rara still near-shipped at low luck | `MOD_CHOICE_W_MAX` (`player.gd:28`), ramp length `MOD_CHOICE_LUK_MAX` (`:27`, 42 eff_stat = real LUK 74) |
| side effect of the ramp | every Legendaria also gives `all_stats: 1` (`player.gd`), so expect **~240 all-stat points per run** (v18: ~50) — the dominant power effect | split Épica/Legendaria in the last two rows above |
| **Satan Morroc** (§24) | omen + boss in ≈7 of 10 eligible runs (Geffen-region and up, danger ≥ 5, never Endless Tower, one per run) around 5:00–6:00, then `+5 niveles` | `MOD_MORROC_SPAWN` (`game_data.gd:13775`): 1.43 → 50 %, 2.86 → always |
| **drop glow (§32, new in v26)** | play-test verdict: "10× better" with v25. v26 caps the drop glows at 8 and can switch them off; `mod_probe_cards.txt` gains `markers: glows=x/8 beams=x draw_calls=x fps=x` — if FPS moves when `MOD_DROP_GLOW` is flipped to `false` (`./build.sh --install`, ~30 s), the discs were a real cost; if `draw_calls` stays high at `glows=0`, it is not them | `MOD_DROP_GLOW` / `MOD_DROP_GLOW_MAX` (`game_data.gd:6619`) |
| **instant vanish (§33, new in v27)** | a killed monster is gone the frame it dies (boss/MVP still animates); loot, XP, the `die` sound and the damage numbers must all still appear, and nothing may leave a frozen sprite on the field. Read `corpses=… peak=…` in `mod_probe_enemy.txt` with `MOD_NO_DEATH_ANIM = false` (that is the number the knob deletes), then with `true` (≈0) and compare FPS in the same horde moment. Verdict wanted on the *look*: if a swarm blinking out feels wrong, `false` is one line and a rebuild | `MOD_NO_DEATH_ANIM` (`enemy.gd:293`) / `MOD_NO_DEATH_ANIM_BOSS` (`:295`) |
| **Kafra offer (§34, new in v28)** | every Kafra walk shows the same row — Emperium + Limpieza Kafra + Poder del Nivel 99 + Corazón de Ymir (Ymir only on a stage whose MVP the raid layer supports, which is the developer's own gate) — and Golpe al MVP / Golpe a la Valkyria / Poring Dorado never appear. At Sage `kafra_walk` **1** the row is now 4 cards, not 3. Golden Porings must still show up on their own timer, and a pending Ymir/Star/Emperium effect must still behave as before | `MOD_KAFRA_KEEP` (`game_data.gd:14160`): add an id back to re-offer it, `[]` for the shipped 50 %-per-blessing lottery |
| **horde card pickups** (§30, new in v25) | a horde run that collected 40 372 copies used to write the whole 1 MB profile to disk once per copy: no hitch storm on pickup, pile labels read `Carta: X  xN`, `mod_probe_cards.txt` shows the new `growth:` line and a `total=` that still matches what you picked up | nothing to retune - if it still hitches, read the new `cardlag:` line first (PLAN §2, and §30.5: a `--…-test` flag never runs our layer) |
| **MVP cards** (§23) | `mod_probe_cards.txt` counts real pickups: expected ~17/run at `2.4` (was ~7); during a featured/horde window the roll still saturates at 1.0 (§27.1c) | `MOD_MVP_CARD_MULT` (`game_data.gd:13765`) |
| **legendary + Unique rate (§38, new in v32)** | **measure at a fixed map/danger/Hell and run length**, then read `Legendary (N)` on the MVP-defeated screen: the base item roll went 0.75 % → **3.00 %** and the elite roll 0.08 % → 0.32 %, so the 7-pieces-per-10-min baseline should land near **28** (and the remembered 21-per-40-min screenshot near 84). Uniques went 1.7 % → **6.8 %** per MVP, 0.12 % → 0.48 % per Treasure Box, same for the karma route MVP, and the Bestiary odds panel shows the new numbers, not the shipped ones. Two things will make it *look* like the knob missed: the first **3:20 of the run cannot produce a legendary at all** (`LEGENDARY_MIN_TIME`, §37.8) and on a normal map the 0.3.0 set-gate still voids **≈32 %** of the wins (§37.2) | `MOD_LEGEND_MULT` / `MOD_UNIQUE_MULT` (`game_data.gd:11062` / `:10441`) — 2.5 puts a 40-min run back at the remembered 50-100 band; nothing else to touch |
| **altar buckets (§43, new in v39)** | first battle after the edit, read `user://mod_probe_altar_odds.txt` (`./play.sh --probe`): it prints the id → bucket → share table for the Temple level you are running, and a `WARNING` line for every rollable id the lists do not place (a dev patch that adds a god, or a typo of yours). Expected: good ≈16% each on the first roll (≈19% over the battle), yggdrasil 4 → 10, a bad altar in ~1 battle in 4 and **never a second one in the same battle**. With the §44 script still in the v40 default the FIRST SIX altars are Thor,Emperium,Emperium,Emperium,Thor,Thor - judge the buckets from the seventh on, or set `MOD_ALTAR_SCRIPTED = []` first | `MOD_ALTAR_TIER` (`game_data.gd:12659`) is the whole knob - move the string, then `cd work/logs/altar_odds && python3 mk_probe.py 0.3.6.1 && godot --headless --path . -s res://sim_tier.gd` (part F sweeps the weight); `MOD_ALTAR_BAD_MAX` (`:12684`) = how many bad altars per battle, 0 = never |
| **scripted altar opening (§44, new in v40)** | the first six altars of every battle, in order: **Thor, Emperium, Emperium, Emperium, Thor, Thor**, then random. A typo'd id degrades only its own slot to random and `mod_probe_altar_odds.txt` gains a `WARNING MOD_ALTAR_SCRIPTED[i]` line; emperium×3 must behave like three rolled emperiums (guards each time, escalating prize); the seventh altar onward is the ordinary v39 game | `MOD_ALTAR_SCRIPTED` (`game_data.gd:12702`): the array IS the order (slot k = offer k+1, per battle); `[]` = off |
| **Baldur vs Hel (§43.5, retuned in v39)** | ~4.5 of each in a 30-min battle (was 6.8/2.3); they come from the karma timer, so they still ignore the buckets, the pity and the filters | `MOD_KARMA_BALDUR` (`game_data.gd:12790`) - a probability, not a weight: 0.75 back = three Baldur per Hel |
| **altar distance (§39, new in v33)** | the rune disc appears within a ~2 s walk **and stays in frame** (7-10 tiles, p50 8.4 measured on the real stage grids) — never under the hero: walking *through* one must still not take it (0.9 s inside a 3.6-tile disc vs a 2 s channel), and two waiting altars must never be standable-at-once (`ALTAR_MIN_GAP 4.6` > 2 × `ALTAR_RADIUS 1.8`). Watch the two failure directions: "I cannot see it" → the probe's `rung[…]=[a,b,c,d,e]` tail (rungs 2-5 = the ring was blocked where the hero stood); "it took the wrong one / it popped on me" → `dist=` below 7.0 | `MOD_ALTAR_DIST` (`game_data.gd:12066`): `[6,9]` tighter, `[9,13]` looser; `MOD_ALTAR_MIN` (`:12071`) is the floor the fallbacks may not cross; `./build.sh --restore` = the shipped 25-30 |
| **altar filter (§42.6, new in v36/v38)** | after taking **three** spawn altars (thor/freyr/eir — taken spawn total ≥ 0.9) no thor/freyr/eir is offered again for the rest of the run, and reward altars pick up the share (×~1.3); with ≤ two stacks they still roll; the crowd arm (≥ 85 % of cap alive) filters even without stacks (horde/events) | `MOD_ALTAR_SPAWN_STACK_AT` (`game_data.gd:12781`): 0.6 = arm at two stacks, 1.2 = three Thor only; `MOD_ALTAR_SPAWN_CROWD_AT 0.85` (`:12776`) is the crowd arm |
| **Star Crumb** | at `MOD_CRUMB_MULT 1.25` crumbs should be ≈+25 % over shipped, incl. the Golden Poring source | `main.gd:303` |
| **Sword Wings** (§28, guide §13) | Thief can equip the `slots 3` / awakened pair of another class; assigning it in the Kafra moves the class's whole `+N` onto it and leaves the old pair `+0 · Sin equipar`; `Plumas de Valkyria` unchanged across the swap; the retired pair sells in the warehouse (a `+10` one needs right-click *Desbloquear* first); the hint under the ladder reads "Cualquier clase puede llevarlas…" | `MOD_WINGS_FREE/_TRANSFER/_SELL/_REAWARD` (`game_data.gd:10359` ff., above `WING_REFINE_MAX`) |
| **NEW in 0.3.4.1 — horde difficulty** (§29.5) | the horde now also throttles on **kills/sec**: a slow-clearing build sees HP growth clamped to ×1 and ×0.5 (below 0.6 / 0.3 × `HORDE_KILLS_S`), and the fast-track needs `kps >= HORDE_KILLS_S`; `HORDE_RETUNE_UP` fell 10 → 3, so a horde run is materially easier to keep under than in v18-v23 notes | nothing modded — if it is still wrong, a `MOD_HORDE_*` knob is a new decision, not a port |
| **NEW in 0.3.4 — the dev's purification gate** (§29.2) | only the pair a class **ranks first** purifies (`own_wings(cid).uid == uid`). After a Kafra swap the class's worn pair must still purify (the swap strips `cls` off the siblings, even off a Hell-won pair); a *spare* pair of the same class must be refused | nothing to retune — if the worn pair is refused, that is a bug in the resolution, re-run `wings_test/run.sh` and re-read §29.2 |
| side effect to watch | the shipped `wings_of_class()` is also what gated the **wings slot**: every class shows a wings slot as soon as one pair exists anywhere, and «Auto» in the Equipo inicial skips pairs another class wears (it will not steal) | guide §13.1 |
| caps still holding | `mod_probe_enemy.txt` clock cap, `mod_probe_traps.txt`, `mod_probe_player.txt` mechanics cap ≤ 15 % max HP | §9/§12 tables in `docs/mod-designs-v1-v13.md` |
| untouched by design | the 0.3.x additions: horde arcade + the 0.3.4 **horde cards/descent/rift FX** (§29.4), Temple (donate/tier/prayer/constancy pity), boss rush, Einherjar hall, druid, sniper, metronome, `pacts2`/`pacts3`, town/chat/`build_manager` UI, the older `rebel`/`thief_arts`/`job_board`/`kafra_walk`/`build_card`, world bosses, combos | — |

If a probe file is missing, the mod is not mounted (that is what `--status` and `--layer game_data.gdc` are for).

## 1.5. Two knobs held back from v32, plus a probe-path bug *(decide after the §38 play-test)*

1. **`MOD_LEGEND_MIN_TIME`** — `LEGENDARY_MIN_TIME: = 200.0` (`game_data.gd:11188`, pristine `:11128`) gates any
   legendary until 3:20 into the run (`equipment.gd:813`, `can_legend`). In a 10-minute farming run that is a third
   of the window thrown away, and it is the single biggest reason the ×4 will feel smaller than 4× on short maps.
   A knob defaulting to `0.0` is one const + the `can_legend` line, same shape as §38.4. Wait for the §38 verdict:
   if the count already lands near 28 per 10 min, the lockout is what is left.
2. **`LEGENDARY_REDIRECT`** — the 0.3.0 set-gate that discards **≈32 %** of legendary drops on any ordinary map
   (§38.2, `equipment.gd:861`). `0.3 → 1.0` is worth 1.47×, i.e. more than a third of the ×4 that just shipped, and
   it fixes the *regression* instead of papering over it. Held back because v32 was scoped to a rate change; if
   the play-test says "better but still not 4×", this is the line to move, not `MOD_LEGEND_MULT`.
3. **`MOD_PROBE_DIR` is not a `user://` path** — every mod probe writes to
   `MOD_PROBE_DIR = "user://"` (`main.gd:150`, `enemy.gd:281`, `player.gd:35`, `tower_traps.gd:7`, `karma.gd:9`,
   `tower_run.gd:4`, `morroc_event.gd:5`) but a relative `FileAccess` path resolves against the **current working
   directory**, and `godot --path X` does not change it. So `play.sh` (cwd = repo root) really wrote
   `./saves/mod_probe_*.txt` — which §31's relocation happens to point at the real `user://` — while
   `play.sh --isolate` wrote `./work/70_play_userdata/mod_probe_*.txt` next to the sandbox instead of inside it, and
   the engine's own `user://` received nothing. `play.sh --probe` never noticed because it globs the relocated user
   dir too. The fix is to open at `OS.get_user_data_dir() + "mod_probe_….txt"` (seven sites, or one shared
   helper) — `godot --path X` does **not** move the project's data dir, so a path baked at pack time would be
   wrong for `--isolate` anyway. Not urgent, but any §30-style
   "read the probe" instruction is reading a file whose location depends on where the game was launched from.

## 2. Horde card-pickup lag — confirm the fix, then the two remaining suspects *(human play-test + maybe a new mod)*

**§30 says the cost was per copy** (`Save.flush()` of a 1 MB profile, `Player.recompute()`, our probe's
re-scan of `run_cards`, one popup each) and v25 makes it per pickup event. Confirm it, then decide whether the
tail is worth another release:

1. **Install v25 and play one ordinary horde run** (no arguments - see §30.5 for why a `--…-test` flag can
   never reach our layer), then `./play.sh --probe` and read the two new lines of `mod_probe_cards.txt`:
   `cardlag: events=… copies=… flushes_not_done=… drops_stacked=… collect=… ms collect_worst=… ms` and
   `growth: player.cards=… equipment.card_bag=…`. `flushes_not_done` is the encrypted 1 MB profile writes the
   run no longer does; `collect_worst` is the worst frame we still pay. `./build.sh --restore` puts the
   official pack back in the mount (`--status` will say OFFICIAL) if a same-length official horde run is wanted
   as the `cards this run:` baseline.
2. **Did the shape change?** Two distinct symptoms to separate out: the stutter that grows with run length
   (that was the probe re-scanning `run_cards` - gone now) and the per-kill hitch (that was the per-copy
   `Save.flush()` and the drop FX - gone now). If one survives while `collect_worst` stays small, it is a
   different cost - go to 3/4.
3. **Suspect: `equipment.card_bag` is an `Array[String]` scanned per socketed copy.** `Player.add_card` →
   `_auto_socket_card` → `socket()` → `card_bag.has(card)` + `card_bag.erase(card)` — two O(bag) walks while any
   item socket is free, and the bag holds every copy that did not fit (~copy count in a horde run). Fix would be
   a count dictionary instead of a list, which touches the card UI and the run save format: **a design decision,
   not a port** - measure first (2), do not pre-optimise.
4. **Suspect: `RunSave.hero_snapshot()` serialises `Array(p.cards)`** - the whole per-copy list (~40 k strings)
   every `RunSave.EVERY = 15` s into `user://profile.run`, encrypted. A fixed 15 s stall that grows with the
   run; the resume file is a list of card ids, which could be `{"id": n}` pairs instead. Same rule as 3: only if
   the bench/play-test says it is visible.

## 3. Runtime acceptance test of the base-pack write path *(still pending, needs a human)*

`work/50_roundtrip/launch_test/MidgardSurvivorsRT/` → `./MidgardSurvivorsRT.x86_64 -- --disable-updater`.
Look for `[RT-TEST]` in a bottom-centre loading tip (`menus.gd:3614`, ~1 tip in 16). Deterministic capture:
`-- --tips-test /tmp/rt_shots --last`. See `launch_test/RUN.txt`.

## 4. Known gaps / never-needed-yet

1. **Project-setting edits have no GDRE path** (`--pck-version` max = format 2, and `project.binary`/ECFG cannot be
   regenerated). If ever needed: `godot --headless --export-pack` against `30_recovered` (needs authored
   `export_presets.cfg` + an import pass; budget disk).
2. **Unproven**: `--pck-patch` member-by-member byte equality for the other base-pack members; `--embed`; `--key`.
   Proven for the patch pack: `decompile(compile(src))` differs from `src` only by stripped comments, and all
   untouched members carry over (§5 `probe_fidelity/`).
3. **Bridge is not archived** — 383 MiB (`bridge_0.1.273_to_0.3.1.pck`) on a ~5 GB-free volume, so `orig/`
   records nothing for it and `play.sh --status` judges it against the **sha256 recorded at ingest** instead of a
   byte copy (§29.1: true today, because only patch packs are ever rebuilt; a `--force` re-ingest would trust
   whatever is in `user://patches`). If the devs ever retire the bridge line and ship a fresh base, our ingest path for it is
   `layer_sync.sh --pack <file>` (kind+version come from the file name).
4. **0.3.0 has balance we have not mapped**: Temple rewards (prayer kinds, `TEMPLE_TIERS` costs up to 25 B zeny +
   10 uniques), boss rush and horde arcade payouts. No knob requested yet — if one is ever wanted, the map starts
   at `GameData.TEMPLE_*` / `core/temple.gd` and `core/horde_arcade.gd`.
5. **0.3.4 horde cards have their own weights**: `core/horde_cards.gd` `WEIGHTS = {normal 1.0, boss 0.35, mvp 0.12}`
   feeds `roll()` and is *not* covered by `MOD_CHOICE_W*` or the gacha odds knob. Same pattern as `Temple.weight()`:
   if they ever need tuning, re-read that table through a `MOD_*` map (§29.4).

## 5. Hygiene (do these continuously, they are the reason the docs stay readable)

* New finding → a § in the right `work/60_patches/docs/*.md` file + a row in `PATCH_SYSTEM.md`; new event → a dated line in `CHANGELOG.md`; new intent → a bullet here.
  `AGENTS.md` only ever holds procedure.
* After a delegated task that touches `work/`: `git status --porcelain | wc -l` must be 0 and
  `git diff --stat v<ver>-decompiled -- work/60_patches/effective_<ver> | tail -1` must be the whole mod.
* Between releases: `git log --oneline | head -1` and `./play.sh --status` should agree on what is installed.
* `work/60_patches/.env_nojq.sh` is an **unreferenced 2026-11-25 copy of `layer_env.sh`** that still resolves
  `PATCHES` to the SSD path. Nothing sources it (verified 2026-12-08). Delete it, or leave it and never
  source it — two sources of truth for the layer path is how §22-era bugs happen.
* Anything that touches the game's `user://`: ask `layer_env.sh` (`$USER_DIR`, `$PATCHES`), never
  `${XDG_DATA_HOME:-$HOME/.local/share}` inline — the save now lives in `<repo>/saves` (§31) and
  `play.sh --isolate` overrides the variable anyway.
