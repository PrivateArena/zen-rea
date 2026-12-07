# §27 · §29 — official updates 0.2.12→0.3.0 and 0.3.0→0.3.4(.1) as executed, incl. mod v21/v23/v24 ports

> Part of `../PATCH_SYSTEM.md` (the index of findings). `§N` references elsewhere in the repo — in
> `*.sh` comments, `effective_*/**/*.gd` mod comments, `mod-*.patch`, `lint-allow.txt`, `PLAN.md` —
> address these sections by number and resolve through that index.
> Sections in this file: §27 update 0.3.0, §29 update 0.3.4.

## 27. Update 0.2.12 -> 0.3.0 (2026-12-05): the patch pack grew fat, the altars moved into a Temple

**The layer.** `state.json` = base `0.1.273` / bridge `0.2.11` (unchanged, same 228 MB, same sha
`20821a7255f19078…`) / patch `0.3.0`. What is new is the *shape* of the patch pack:

| | `patch_0.2.12.pck` | `patch_0.3.0.pck` |
| --- | --- | --- |
| size | 174 KB | **196 597 496 B (187 MiB)** |
| members | 1 | 3 194 (`1116 .ctex`, `1309 .import`, `341 .json`, `171 .sample`, `19 .scn`, `17 .gat`) |
| `.gdc` | 0 | **152** (the bridge ships 142 — the patch now re-ships *more* scripts than the bridge) |
| format | `GDPC` v4, `pack_flags=2` | identical, plaintext, sha256 `46a83085fdac4135…` |

So "patch pack = small hotfix, bridge = the scripts" (§21) is **no longer a safe assumption**: a patch is now a
content drop *and* a script layer. The pipeline needed no change for it — `kind=patch` always goes to `orig/`
regardless of `KEEP_MAX`, only the *bridge* is hash-recorded — but `layer_src_dir`/`layer_raw_dir` disambiguation
and the mount-order assembly are what made it correct: `effective_0.3.0` = `25_scripts` <- `scripts_full_0.2.11`
<- `scripts_full_0.3.0` = **225 `.gd`** (was 180). Ingest: 152/152 decompiled, 0 failures, rev 101, tag
`v0.3.0-decompiled`; members seen by the game 9 965 -> 13 010 (+3 045, nothing removed).

**Dev churn where our knobs live** (`layer_diff`): `main.gd` 5 370 lines, `game_data.gd` 4 331, `player.gd` 2 750,
`altars.gd` 242, `equipment.gd` 188, `morroc_event.gd` 168, `tower_run.gd` 152, `enemy.gd` 104, `hell_late.gd` 78,
`potential.gd` 34, `tower_events.gd` 7; `karma.gd` and `tower_traps.gd` untouched. 45 new scripts (Temple,
boss_rush, horde_arcade, einherjar, druid, sniper, metronome, temple/town/chat UI, and ~20 `*_test.gd`).
**Every const the mod reads has the same value in both layers** — the three conflicts were *structure*, not numbers.

### 27.1 The three conflicts

1. **`game_data.gd` hunk 5 (pure insertion, false alarm).** The hunk's trailing context line was
   `const CARD_LUK_BONUS: = 0.02`; the dev changed that value to `0.008`, so the context no longer matched and
   `patch --merge` bracketed an empty region. Resolution: keep our `MOD_MVP_CARD_MULT` + `MOD_MORROC_SPAWN`
   block, delete the stale `0.02` context line, leave the dev's `0.008` as the only row.
2. **`altars.gd` hunk 1 — the mechanism moved, not the line.** The dev deleted the inline weighted roll from
   `spawn()` entirely. Altar selection is now `Temple.draw(_tier, _prayers, _drawn, skip, build_fit())` in the
   new `core/temple.gd`, and `patch` re-flowed our two lines into the *new* function `build_fit()` because the
   tail context (`var total: = 0.0` …) still matched there — a wrong place that would have double-declared
   `total` and influenced nothing. `audit 2` flagged exactly this (`MOVED … (was spawn())`).
   The new pipeline (all in `Temple`): `gods(t)` = the `ALTARS` without `npc`/`karma` and with the new
   `temple:` tier gate, `weight()` = **`w` × `fit` (0.45–1.9 by build) × `ALTAR_REPEAT_K`^n × `ALTAR_LAST_K` ×
   prayer (`TEMPLE_PREFER/FAVOR/DEFY_W`)**, `draw()` = the same prefix-sum roll plus a `TEMPLE_PITY` 4-draw pity
   once `TEMPLE_CONSTANCY` (tier 2) is reached. **Re-pointed the knob at `weight()`'s base `w`** — one line, and
   `draw()` reads it twice (total + countdown), so the override is exact. `lint-allow.txt`: the two
   `spawn()` rows are now `SUPERSEDED`, one row added for `temple.gd`.
3. **`hell_late.gd` `shadow_down()` — the dev centralised the drop term.** Our hunk's
   `var drop: = 1.0 + p.effects.drop_find` became `var drop: = world.drop_rate(p)`, which is
   `(1 + drop_find + ein_drop) × featured_mult() × horde_loot_k()` (`main.gd:283`). Kept the dev's line and left
   `drop *= MOD_MVP_CARD_MULT` after it, so the knob is one multiply on a bigger number. Side effect worth
   knowing: a **featured double-drop event or a horde run now also multiplies the MVP-card roll** (it did not in
   0.2.12), so during those windows the 0.684 becomes ≥0.9 and saturates at 1.0.

### 27.2 Verified: the shipped logic our knobs ride is still the shipped logic

`World._kill` keeps the order the v17 note describes (`main.gd:15026` base chance → `:15035` the boss/MVP
overwrite → `:15052` the hell stage-pool swap → `:15060` **our `is_mvp_card(card)` gate** → roll); the pool-swap
condition only gained `not morroc.is_boss(e)`. Both star-crumb sites, both Morroc read sites
(`morroc_event.gd:251/297`), all three power-drop sites (`_drop_specials` + `_break_prop` via
`GameData.mod_power_pick()/mod_power_chance()`), the karma 75/25 (`karma.gd:167`) and the `_roll_rarity` blend are
in place. `audit 2` on the resolved tree: **61 sites in the same function as in `effective_0.2.12`, 4 "moved"**,
and all four are one rename — `Player.take_damage` → `_take_damage`.

**New content deliberately NOT touched:** `core/horde_arcade.gd:_mvp_card()` awards a *already-owned* MVP card as
an arcade treasure (`A.treasure_mvp`) — a mode reward, not a kill roll, exactly like the boss-rush and temple
rewards; the Temple itself (donate materials → tiers → prayers), `boss_rush`, `einherjar`, `druid`, `sniper`,
`metronome`, `pacts2`, `odin_eyes`, `rule_stats`, `native`, `town_edit`, `chat_room`, `build_manager`,
`pot_transfer_panel`.

### 27.3 Altar odds under the new Temple (numbers moved, direction did not)

Tier-0 pool is now **10 ids** — `freyr` and `ullr` joined ungated, `eir`/`skadi` need temple tier 3 and `vidarr`
tier 5 (`TEMPLE_UNLOCKS`). They were left at their shipped `w = 1.0`, i.e. between our boosted 6.0 and our
suppressed 0.8, so that new content can appear during the play-test. `Temple.draw()` with the real consts,
200 k-equivalent analytic shares:

| pool | useful (odin/thor/loki/ygg/emperium) | weak (freyja/niflheim/valkyrie) | new (freyr/ullr) |
| --- | --- | --- | --- |
| shipped weights, fit = 1 | 46.2 % | — | 6.4 % |
| **MOD_ALTAR_W, fit = 1** | **86.0 %** | 7.6 % | 6.4 % |
| **MOD_ALTAR_W, best case fit** (boosted 1.9, rest 0.45) | **96.3 %** | 2.0 % | 1.7 % |

(v11 measured 96.8 % for the same knob — the drop is the two new gods taking 6.4 %, not a lost knob.) Emperium
alone: 19.1 % of altar spawns (was 20.4 % with an 8-id pool); its `w = 6.0` still rides through `weight()`.
The `fit` term is build-aware, so a summoner/build that matches `freyr` will see him more often than the
table's fit = 1 row suggests; `ALTAR_REPEAT_K 0.6^n` and `ALTAR_LAST_K 0.2` only space out consecutive draws.

### 27.4 mod v21 = v20 ported to 0.3.0 (built, NOT installed)

Pack `out/patch_0.3.0.pck`, **196 663 268 B, sha256 `a77cf1472c01f7ef…`**, built on `orig/patch_0.3.0.pck`
(`46a83085…`): 13 files, 587 insertions / 34 deletions, 2 added members (`karma.gdc`, `tower_traps.gdc`),
11 shadowed patch members. `build.sh --deep`: lint clean, every member hash verified, shadow audit clean,
3 advisory decompiler re-wraps (the v13 gacha line, the two `horde_*_k` lines, the `MOD_EMP_PRIZES` line).
`MOD_TAG` -> `mod-v21 on 0.3.0 …`, and the tag string now finally reports the two knobs that had drifted out of
it while being retuned by hand: `crumb=1.25` (was `2.5`) and `choice_w @luk42 -> [0.01,20,47.5,32.5]`
(was `[0.01,5,47.5,47.5]`).

**Play-test debt is now four releases deep** — v21 carries the untested v18 (Morroc), v19+v21 (rarity ramp at the
user's retuned top row), v20 (power mix) and the 0.3.0 port itself, plus the hand-retuned `MOD_CRUMB_MULT 1.25`.
Probes to read afterwards: `mod_probe_power.txt`, `mod_probe_choices.txt` (now prints the *blended* weights, so it
should read `weights=[0.01, 20.0, 47.495, 32.495]` at max luck), `mod_probe_cards.txt`, `mod_probe_events.txt`,
`mod_probe_wheel.txt`, `mod_probe_potential.txt`, `mod_probe_traps.txt`, `mod_probe_player.txt`,
`mod_probe_enemy.txt` (the mount proof). The altar mix has no probe - `Temple.draw()` is one roll per spawn and
there is nothing to count per run; judge it by what you walk up to. New things a run will exercise that the mod has no knob for:
Temple (donate/prayer/constancy pity), boss rush, horde arcade, Einherjar hall, druid, sniper, metronome.

## 29. Update 0.3.0 → 0.3.4 (2026-12-07): the fat patch folded back into a bridge, and mod v23 is a delta port

### 29.1 The layer the game mounts now

| Pack | Bytes | Members | `.gdc` | Pristine copy |
| --- | --- | --- | --- | --- |
| `MidgardSurvivors.pck` (base 0.1.273) | 557 MB | 14 383 | 131 | the target dir (read-only) |
| `bridge_0.1.273_to_0.3.1.pck` | 401 804 496 | 13 057 | 197 | **not in `orig/`** — 383 MiB > `KEEP_MAX` (64 MiB), sha256 `31d457ee25c44d53…` in `work/logs/layer-hashes-0.3.4.txt` |
| `patch_0.3.4.pck` | 20 649 696 | 80 | 57 | `orig/patch_0.3.4.pck`, sha256 `85a1f7de4b10389d…` |

§27's headline finding — "since 0.3.0 a patch is a full content drop" — is **superseded after one release**:
the devs moved the 0.3.0 content into a new bridge (0.2.11 → 0.3.1, 228 MB → 383 MiB, 142 → 197 scripts) and
went back to a real delta patch (3 194 members → 80, 187 MiB → 20 MB). Mount order unchanged: base ← bridge ←
patch, and the patch now shadows 50 of the bridge's 197 scripts and adds 7.

* Members the game sees (bridge ∪ patch, the pipeline's metric): 13 010 → 13 075 (**+65, −0**). Script union
  (base+bridge+patch): 226 → 237 paths, none dropped, 11 new — all of them the new **horde** mode
  (`horde_cards/_descent/_rift_fx` + 8 `*_test.gd`).
  Text: 161 identical, 64 rewritten, 0 deleted. `effective_0.3.4` = 236 `.gd`.
* Nothing of ours became unreachable: every knob file still ships, 12 of 15 from `patch_0.3.4` and 3
  (`temple`, `tower_events`, `tower_traps`) from the bridge only — which is why the built pack has **83**
  members: the 80 plus those 3 as new members. A patch pack may add members, so the bridge-owned knobs are
  fine, but they are the ones `play.sh --layer` will attribute to `bridge_0.1.273_to_0.3.1.pck`.
* The updater deleted `bridge_0.1.273_to_0.2.11.pck` and `patch_0.3.0.pck` from `user://patches` when it
  replaced them (§10 behaviour). `orig/patch_0.3.0.pck` is now the only pristine copy of that build, and the
  0.2.11 bridge survives only as its listing + decompile.
* Consequence of `KEEP_MAX`: the bridge has no byte copy we control, so its `official` verdict in
  `play.sh --status` rests on the **recorded** sha256 (`official_sha()` reads `work/logs/layer-hashes-*.txt`,
  `play.sh:80-83`), which `layer_sync.sh` hashed off the live file — one step weaker than a patch pack, whose
  reference is `orig/`. In practice it stays true because `build.sh --install` only ever replaces
  `patch_<ver>.pck`; but `layer_sync.sh --force` on this version would re-hash whatever is in `user://patches`
  and call it official, so the durable artefact for bridge *content* is the tag `v0.3.4-decompiled`, not a pack.

### 29.2 The port: 13 of 15 patched scripts moved, 2 conflicts

`layer_diff.sh` reported drift in 13 of the 15 files and **no balance const changed value**, so v23 is a pure
re-application — no retune. `patch --merge` took everything except two hunks:

1. **`Save.refine_wings()` (`save.gd:1677`).** The dev added a second gate and a declaration in front of it:
   `var cls := it.get("cls","")` and `… or str(own_wings(cls).get("uid","")) != uid or wing_feathers(cls) <= 0`
   — i.e. from 0.3.1 only the pair the class *ranks first* may be purified (`own_wings` score: `hel` 1000,
   `refine×4`, worn +1). Our knob sits **above** both lines and only re-labels the payment pool, so the
   resolution is: keep the dev's two lines verbatim, move our `MOD_WINGS_TRANSFER` block above them, and let
   the block's `it["cls"] = pool` feed `var cls`. Two consequences: our diff in that function is pure
   insertion again (no `lint-allow` row), and the dev's anti-spare-pair gate stays in force — but it is
   satisfied by the modded flow, because `wings_give()` erases `cls` from the siblings (including a
   Hell-won pair) when the class adopts a new pair, so the worn pair *is* `own_wings(cls)`.
2. **`World._drop_specials()` (`main.gd:17515`).** The dev deleted the `* drop` term from the non-elite
   power-drop roll: `…(POWER_DROPS[id].chance) * special_mult)` — `drop_rate()` no longer lifts it. Our knob
   had re-wrapped that exact line, hence the conflict. The knob follows the developer:
   `if randf() < any.call(GameData.mod_power_chance() * special_mult):`. `MOD_POWER_W`/`MOD_POWER_RATE` are
   now the only modded influence on that path, and the `* drop` form of the removed line keeps its row in
   `lint-allow.txt` next to the new one so the 0.2.7/0.3.0 trees still lint.

`MOD_TAG` (`player.gd:37`, `enemy.gd:283`) → `mod-v23 on 0.3.4 …`, and the MVP-card probe line in `_take_card`
now says `mod-v23`.

### 29.3 How the port was proved

* `mod_apply.sh --check`: 0 conflict markers, **74 knob sites in the same function as in `effective_0.3.0`**,
  0 moved, lint gaps 0. The only two `new?` rows are the version strings themselves.
* Symbol census: 39 distinct `MOD_*` names, and the occurrence count of **every one** is identical in the
  v22 and v23 trees — so no knob was orphaned by a merge or by the manual resolutions.
* `wings_test/run.sh`: 34 assertions, 0 failures, run against the 0.3.4 text. `gen.sh` no longer defaults to
  a hardcoded layer (it read the *live* version from `state.json` — and had been testing 0.3.0 while the
  0.3.4 `refine_wings` gained the `own_wings` gate) and the cut now starts at `func own_wings` when present.
* `build.sh --deep`: 15 scripts compiled, base `orig/patch_0.3.4.pck`, 83 members, all 15 shas verified in the
  rebuilt pack, every override shadows base/bridge/patch, `out/patch_0.3.4.pck` = 20 693 124 B,
  sha256 `019ceaad7ecb5676…`. **Not installed** — v23 still carries five releases of unplayed change (§PLAN 1).

### 29.4 New shipped content the knobs do not reach (candidates, not bugs)

* `horde_cards.gd` carries its **own** tier-weight table, `WEIGHTS = {normal 1.0, boss 0.35, mvp 0.12}`, read by
  `roll(cards)` → a second gacha-style draw that `MOD_CHOICE_W*` / the gacha odds knob do not see. If horde cards
  feel wrong, this is the file; the pattern is the same one as `Temple.weight()` (§27.3): re-read the shipped
  table through a `MOD_*` map instead of rewriting the roll.
* `_drop_specials()` now sets `bloody = 0.0` when `horde` is true (branches suppressed during a horde window).
  The power-drop roll has no horde gate, which is what the shipped elite branch does too — left alone.
* New horde scaling math in `main.gd` (`horde_dmg_k` / `horde_hp_k` probe lines) is untouched.

### 29.5 Same day: 0.3.4 → **0.3.4.1** (hotfix delta) and mod v24 (`498561a08e2836ec…`)

The dev shipped a third pack 26 minutes later. `state.json` → `{"base":"0.1.273","bridge":{"…0.3.1…"},"file":
"patch_0.3.4.1.pck","version":"0.3.4.1"}` — **4-component version**, which the pipeline handles unchanged: every
order test is `vcmp()` = `sort -V` (`layer_env.sh:238`), so `0.3.4 < 0.3.4.1` and `layer_prev 0.3.4.1` = `0.3.4`.
The bridge is untouched, so `layer_sync.sh` re-hashes it, finds `raw_bridge_0.3.1`/`scripts_bridge_0.3.1` already
there and **reuses** the 197-script decompile; only the new patch pack is extracted (60 `.gdc`) and decompiled
(0 failures). Members seen by the game: 13 075 → 13 075 (**+0, −0**).

| | 0.3.4 | 0.3.4.1 |
| --- | --- | --- |
| patch pack | 20 649 696 B, 80 members, 57 `.gdc`, sha `85a1f7de…` | 20 677 632 B, 83 members, 60 `.gdc`, sha `2cf04d3f…` |
| our build | 83 members | **86** members (83 + the same 3 bridge-owned knobs), sha `498561a0…` |

**What the dev changed** (9 scripts, 3 of them ours, **no balance const the mod reads**):

1. **Horde dynamic difficulty got a second governor.** `HORDE_RETUNE_UP` 10.0 → **3.0** (the per-window HP
   multiplier ceiling) and two new consts `HORDE_RETUNE_KILLS_UP 0.6` / `HORDE_RETUNE_KILLS_DOWN 0.3`;
   `World._horde_tune()` now tracks `kills` as well as damage and clamps the wanted multiplier *down* when
   kills-per-second fall below `0.6 × HORDE_KILLS_S` (and to `× HORDE_RETUNE_DOWN` below `0.3 ×`). The fast-track
   also requires `kps >= HORDE_KILLS_S` now. Untouched by us — no knob there, but it changes how a horde run
   *feels* next to the v18–v23 numbers, so it is play-test context, not a gap.
2. **Loot-roll auto-pass gained «Pasar + únicos»** (`pass_all`). Not new files: `core/loot_roll.gd`,
   `ui/loot_panel.gd`, `ui/loot_roll_show.gd` already ship in the 0.3.1 bridge, and the hotfix **re-ships them in
   the patch** (that is the +3 members: `AUTO_MODES` + `pass_all`, a new `LootRoll.passing()`, the tooltip that
   stops promising a unique-choice window, a smaller die `DIE 64 → 42` and a queue filter that now only shows
   rolls *you* wanted). They read nothing we mod — no `GACHA`, no `POWER_DROPS`, no `card_tier()`, no
   `drop_rate()`. Layer note: 60 patch scripts = **53 shadowing the bridge + 7 patch-only**, the same 7 as
   0.3.4 (`cepheus2/finale_over/guard/hordearena…` tests, `pacts3_test`, `potauto_test`, `stuck_test`,
   `ui/lucile_wheel.gd`).

**Our port (v23 → v24) is a version string only.** `patch --merge` said *applied clean* — the dev's three files
missed every choke point (in the v24 tree: `game_data.gd` dev insert at 12369 vs our knobs at 10359 / 12150 /
13765 ff.; `menus.gd` dev insert at 16802 vs ours at 22516 / 29361 / 29403; `main.gd` dev insert in
`_horde_tune()` vs ours in `_kill` / `_drop_specials` / `_take_card`) — so
`mod_apply.sh --check` reports 0 conflicts, **76 knob sites in the same function as `effective_0.3.4`**, 0 moved,
0 lint gaps, and the census of the 39 `MOD_*` symbols is identical. `MOD_TAG` → `mod-v24 on 0.3.4.1`
(`player.gd:37`, `enemy.gd:283`), MVP probe line → `mod-v24`; `build.sh --deep`: 15 `.gdc` verified, 86 members,
lint clean. `wings_test/run.sh` (now reading `state.json`) 34 assertions, 0 failures on this tree.

Two hygiene notes: `patch` leaves `*.gd.orig` next to a file even when the hunks merge — `.gitignore` already
excludes them (`*.gd.orig`, `*.rej`), and `layer_sync.sh` strips `.gdc/.uid/.remap` but not those, so
`find effective_<ver> -name '*.orig' -delete` before committing; and a stale `MOD_` grep will match the dev's own
`_MOD_ROWS` in `menus.gd`, which is why the census compares *counts across layers*, not presence alone.


---

