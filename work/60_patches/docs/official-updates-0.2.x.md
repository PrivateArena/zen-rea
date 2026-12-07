# §14 · §19 · §22 — official updates 0.2.3→0.2.4, 0.2.4→0.2.7, 0.2.7→0.2.12 as executed, incl. the layer-model change and mod v16

> Part of `../PATCH_SYSTEM.md` (the index of findings). `§N` references elsewhere in the repo — in
> `*.sh` comments, `effective_*/**/*.gd` mod comments, `mod-*.patch`, `lint-allow.txt`, `PLAN.md` —
> address these sections by number and resolve through that index.
> Sections in this file: §14 update 0.2.4, §19 update 0.2.7, §22 update 0.2.12.

## 14. Update 0.2.3 -> 0.2.4, as executed (2026-11-20) — §10 recipe is now PROVEN

What the updater did to us: `patch_0.2.3.pck` (our modded copy) was **deleted**, `patch_0.2.4.pck`
(12.7 MB, 167 members vs 123, nothing removed => each patch pack is cumulative over the bridge) written,
`state.json` rewritten, and the unknown directory `patches2/` — where we kept a pristine backup —
**wiped**. Lesson recorded in `play.sh`: pristine packs now live only outside `user://`, in `orig/`.

Migration commands (all of them ran clean; keep this as the runbook):

```sh
cp "$P/patches/patch_0.2.4.pck" orig/                        # pristine copy BEFORE anything else
gdre_tools --extract=orig/patch_0.2.4.pck --include='*.gdc' --output=raw_0.2.4          # 87 scripts
for g in $(find raw_0.2.4 -name '*.gdc'); do                # per-file decompile, no remap grafting
  gdre_tools --decompile="$PWD/$g" --bytecode=4.5.0-stable \
             --output="$PWD/scripts_full_0.2.4/$(dirname ${g#raw_0.2.4/})"; done        # 87/87 ok
rm -rf effective_0.2.4 && mkdir -p effective_0.2.4
cp effective_0.2.3/project.godot effective_0.2.4/
for L in ../25_scripts scripts_full_0.2.0 scripts_full_0.2.4; do
  for sub in scripts addons; do [ -d "$L/$sub" ] && cp -r "$L/$sub/." effective_0.2.4/"$sub"/; done
done                                                        # 171 .gd (4 new) => tag v0.2.4-decompiled
patch -p4 -d effective_0.2.4 --merge --dry-run < mod-latest.patch   # 0 conflicts, then for real
MOD_VER=0.2.4 ./build.sh --deep --install                   # MOD_VER only needed if state.json lags
```

Dev changes vs our tree: 104 of 167 scripts byte-identical, **63 changed, 4 new**
(`core/perf_watch`, `core/souls`, `core/soul_icon`, `ui/bestiary` + `pact_*` skill icons). Of *our* five
patched files: `enemy.gd` and `tower_traps.gd` untouched by the dev, `tower_events.gd` 4 lines,
`tower_run.gd` 51, `player.gd` 291 — and `mod-latest.patch` still applied with **zero conflicts**, which
is the payoff of keeping every mod as a pure insertion at a named choke point.

New 0.2.4 systems worth knowing before we mod further (from `game_data.gd` const diff, 667 changed lines):
souls as a 12th equip slot (`EQUIP_SLOTS` + `"soul"`, `SOUL_POT_REFUND`, `LEGEND_SOUL_PRICE`), hit-steady
`MOB_HIT_*`/`HIT_RESIST_VIT` with `MOB_HIT_TOWER_FLOOR`/`MOB_HIT_ENDLESS_STEP`, `FOCUS_*`, `HARMONY_*`
set bonus, `GRADE_PITY`/`GRADE_CHANCE_MAX`, gacha `epic_pity: 5`, and **`OATH_CURSE_MAX [0.3,0.45] ->
[0.4,0.6]`** (`oaths.gd:209` caps `oath_curse`, which is a max-HP multiplier: `max_hp *= 1 - oath_curse`,
`player.gd:1638`) — i.e. the hell-15-with-oath punishment they mention is *more* HP loss, and our
`MOD_MECH_PCT_CAP` is expressed as a fraction of that reduced pool, so it still means the same thing.
Also new: `CROWD_FUSE_MAX = 30`, which caps the fused-monster XP packing discussed in §14.1.

### 14.1 Mod v6 = v5 + `MOD_XP_MULT = 1.5` (installed, pack sha `bfc81d3a3dcaf9d0…`)

XP analysis (why the other player's 401 @ 28:45 looked "faster" than 443 @ 40:00 — it was not): the curve
`game_data.gd:11431` is `need(L) = int((4+5(L-1)+1.2(L-1)^1.6)(1+(L-1)/40))`, so cumulative XP ~ L^3.5 and
`Class EXP` on the summary is literally `roundi(player.xp_gained)` (`main.gd:16032`). Both runs measured
14.6k-14.7k XP/s; feeding our rate for his 1725 s lands on level 402. Details in §14.1 of the chat record /
`AGENTS.md`. Insertion is one line in the single writer of run XP (`player.gd:5216 add_xp`), before both
`xp_gained` and `xp` are written, so it lifts Base Lv *and* Class Lv:

| `MOD_XP_MULT` | 40-minute total XP | ≈ Base Lv | vs today |
| --- | --- | --- | --- |
| 1.25 | 44.2M | ~472 | +29 |
| **1.50** | 53.0M | **~499** | **+56** |
| 2.00 | 70.7M | ~545 | +102 |

## 19. Update 0.2.4 -> 0.2.7, as executed (2026-11-21) — second live run of the §10/§14 recipe

The updater took 0.2.5 → 0.2.6 → 0.2.7 in between, deleting every pack it replaced: `patches/` now holds
only `bridge_0.1.273_to_0.2.0.pck` (unchanged), `patch_0.2.7.pck` and `state.json`. **Our modded
`patch_0.2.4.pck` is gone**, exactly as §10 predicted; `orig/` was the only pristine copy and it was there.

```sh
cp "$P/patches/patch_0.2.7.pck" orig/                        # sha 0810d151e9c46b52…, 23 MB, 271 members
gdre_tools --extract=orig/patch_0.2.7.pck --include='*.gdc' --output=raw_0.2.7          # 101 scripts
# per-file decompile, bytecode rev read off the header first: 47 44 53 43 65 -> rev 101 -> 4.5.0-stable
for g in $(find raw_0.2.7 -name '*.gdc'); do
  gdre_tools --decompile="$PWD/$g" --bytecode=4.5.0-stable \
             --output="$PWD/scripts_full_0.2.7/$(dirname ${g#raw_0.2.7/})"; done       # 101/101, 0 fail
rm -rf effective_0.2.7 && mkdir -p effective_0.2.7 && cp effective_0.2.4/project.godot effective_0.2.7/
for L in ../25_scripts scripts_full_0.2.0 scripts_full_0.2.4 scripts_full_0.2.7; do     # base<-bridge<-patch
  for sub in scripts addons; do [ -d "$L/$sub" ] && cp -r "$L/$sub/." effective_0.2.7/"$sub"/; done
done                                                                                   # 175 .gd, tag v0.2.7-decompiled
cd effective_0.2.7 && patch -p4 --merge < ../mod-latest.patch   # 10 of 11 files clean, 1 conflict
./build.sh --deep && ./build.sh --install
```

`patch_0.2.7.pck` is a superset of `patch_0.2.4.pck` (0 members dropped, 104 added) → the layer really is
cumulative, so the tree is base ← bridge ← newest patch; the 0.2.4 decompile is only a floor.
Survey, pristine 0.2.4 tree vs pristine 0.2.7 tree: **110 of 175 scripts byte-identical, 61 changed, 4 new**
(`core/wb_portal`, `core/world_boss`, `net/world_chat`, `ui/harmony_view`).

### 19.1 The one conflict, and what it says about the mod

`main.gd` hunk #2 — the Star Crumb roll. The dev rewrote it from a single `randf()` into the fused-crowd
form, so the knob had to move onto the new expression:

```gdscript
var crumbs: = 0 if e.summoned or training else _hits(star_crumb_chance(e) * drop * MOD_CRUMB_MULT, fused)
```
`_hits(p, n)` (`main.gd:13754`) is *n* independent rolls of *p*, one per packed monster under
`CROWD_FUSE_MAX`, so multiplying the probability is the same knob as before and the Hell-10 gate is intact
(`star_crumb_chance()` returns 0 → 0 hits). Same build also added a **fourth crumb source**, `GOLD_PORING_CRUMB
= 0.05` (`main.gd:11995`, new in 0.2.7), which the old comment claimed to already cover — so `MOD_CRUMB_MULT`
is now applied at both roll sites, and the comment says so. World-boss chests hand out crumbs as a fixed
table amount (`GameData.wb_chest_items()`, `game_data.gd:378-386`, `WB_CHESTS`/`chest_wb_*`), which is a
reward rather than a roll: left alone.
Two more lines in `lint-allow.txt`; everything else in the mod is still pure insertion, and `potential.gd`
was not touched by the dev at all (its `.gdc` sha is identical to the 0.2.4 build).

Verification: lint green; `members 271 -> 272` (our added `tower_traps.gdc`), all 11 member shas match the
compiled `.gdc`, no lost member; `--deep` round-trip now reports *every source line present in the bytecode*
for all 11 files; altar odds re-measured off the new tree (`work/logs/altar_odds/odds_0.2.7.txt`): useful
pool 45.2 % → 96.8 %, Baldur/Hel 75/25, unchanged by the update. Built pack **`c632e8c42475eca2…`**
= `MOD_TAG mod-v12 on 0.2.7`, installed, `play.sh --status` → `MODIFIED_our_edit`.

### 19.2 `orig/patch_0.2.5.pck` is not a pack — packs travel encrypted

The symptom that caught it: `./play.sh --layer <member>` printed nothing for `PATCH` on 0.2.5, because
`work/logs/patch-0.2.5-files.txt` is 0 bytes. Regenerate that listing per version with
`gdre_tools --list-files=orig/patch_$VER.pck > work/logs/patch-$VER-files.txt`.
`orig/patch_0.2.5.pck` (copied 2026-11-20 from the live dir) opens in nothing: magic `GDEC`, no `res://`
strings, GDRE reports `Pack version unsupported: 4246140305`. Cause found in this layer: the dev ships the
download **encrypted** and decrypts it on disk — `updater.gd:393` calls `_decrypt()` →
`FileAccess.open_encrypted_with_pass(from, READ, PATCH_KEY)` (key is a const in `updater.gd`), and
`save.gd:207` recognises the same `GDEC` tag for cloud saves. So the 0.2.5 copy was captured *before*
decryption (a downloaded-but-unmounted artifact), not a format change: 0.2.4 and 0.2.7 in `orig/` are plain
`GDPC` v4 and both mount. **Rule for the next update: copy the pack from `user://patches/` only after the
game has mounted it once** (decrypted), and if GDRE refuses to open it, look for a `GDEC` header before
suspecting anti-tamper — `updater.gd` is the authority and it has no hash check on on-disk packs (§3 stands).

### 19.3 New in 0.2.7 (for future balance work)

World bosses (`WB_*`: `WB_TIME 180`, `WB_EVERY 0.65`, `WB_GROWTH 1.5`, `WB_DMG_GROWTH 1.15`, 6 chest grades
`wood…valhalla` granting `star_crumb` 1/2/3/6/11/15 × `WB_CHEST_MULT`), new maps `juperos_02`/`moc_pryd03`/
`prt_are01`, a combo skill system (`COMBO_*`), `PRIDE_*`, `BURN_HEAT_*`, `RAGING_LINE_*`, `PLANT_CHAIN_*`,
`REFLECT_OVER_SOFT`, `STEEL_GUARD_MAX`, `SUMMON_BOSS_DMG`/`SUMMON_LEECH_PER_S`/`SUMMON_OVERFLOW_POW`,
`HELL_HIT_STEP`/`OATH_HIT_STEP` (more monster-side scaling), `ENDOW_*` (element endowment), world chat,
`CROWD_FUSE_LOOT`. Balance nerfs we did not ask for: `KARMA_UNIQUE_CHANCE 0.06 → 0.017` (3.5× rarer unique
on the karma route) plus the new `UNIQUE_OWNED_MULT` when every hero already owns it, and
`ALTAR_MAX` now counts only non-hypnotist waiting altars (`altars.gd:159`), which slightly raises real altar
density — our `MOD_ALTAR_W` makes that more valuable, not more dangerous.

## 22. Update 0.2.7 -> 0.2.12: the layer model changed (2026-11-25) — pipeline rework + mod v16

The biggest official update since we started modding, and the first one that broke a tool assumption. Two
things changed at once: **where the scripts live**, and **what `state.json` says**.

### 22.1 What the update actually is

| Pack | Bytes | sha256 | Members | `.gdc` |
| --- | --- | --- | --- | --- |
| `bridge_0.1.273_to_0.2.11.pck` | 228 779 464 | `20821a7255f19078…` | 9 966 (6 359 assets, 3 407 `.godot`, 191 scripts+sidecars) | **142** |
| `patch_0.2.12.pck` | 174 100 | `4317ffe53015378b…` | **1** (`res://.godot/imported/npc_kafra_goth.png-78dc3c….ctex`) | **0** |

`state.json` gained a nested key:

```json
{ "base": "0.1.273", "bridge": { "file": "bridge_0.1.273_to_0.2.11.pck", "version": "0.2.11" },
  "file": "patch_0.2.12.pck", "version": "0.2.12" }
```

So the layer that used to be "bridge 0.2.0 (8 452 members) + cumulative patch 0.2.7 (271 members)" became
**"one fat bridge that carries the whole game (including every script) + a patch pack that is a
last-mile asset hotfix"**. The 0.2.0 bridge and the 0.2.3/0.2.4/0.2.7 patch packs are gone from disk: the
updater deleted what it replaced, and a *promoted* bridge (22.2) makes the old chain moot.

Consequence for the tooling, which is why this is a section and not a footnote: **"ingest the newest
patch pack" is no longer a definition of the current build**. `layer_sync.sh` could not ingest 0.2.12 at
all (0 `.gdc` -> the bytecode-rev check dies on a missing file) and, worse, its tree assembly globbed
`scripts_full_*`, which now mixes one bridge and three obsolete patch layers. Everything in 22.3 exists to
make the mount set a fact read from the game, not an inference from directory names.

### 22.2 `updater.gd` (0.2.12) — the parts that decide our mod's lifetime

* **Mount** (`_ready():111-136`): `state.base` must equal the installed build or `_clear_patches()` wipes
  the whole `patches/` dir (`_clear_patches:522` = `DirAccess.remove` over every file). Then the bridge is
  mounted; **if mounting the bridge fails, `_clear_patches()` again** — a corrupt bridge takes our pack with
  it. Then the patch pack; a failure there is only a `push_error`.
* **No local integrity check** (unchanged): the packs on disk are never hashed, so a modded pack mounts
  silently. Downloads are encrypted (`GDEC` + `PATCH_KEY`) and hash-checked (`:378`).
* **Deletion matrix** (`_download` finish, `:441-466`) — this is what kills our pack:
  | Update shape | state.json afterwards | files deleted |
  | --- | --- | --- |
  | new patch pack | `{base, bridge?, version, file}` | the old `file` (= our modded pack) |
  | new bridge (`as_bridge`) | `{base, bridge:{new}, version: new}` | the old `file` **and** the old `bridge` |
  | `base` mismatch / bridge mount failure | `{}` | **everything** in `patches/` |
  Either way: **every official update removes our pack**, so the mod has to be re-applied and re-installed
  every time (§20 + 22.5).
* **Bridge promotion** `_adopt_bridge():337` — if the client has a patch pack and *no* bridge, and the
  manifest's `base` catches up to the installed patch version, that patch file is rewritten in state as the
  *bridge*. Harmless for us while a bridge exists (0.2.11+ always leaves one), but a reason not to keep a
  modded pack around as the only artefact of a build.
* **`legacy` table** (`:312`) — a bridge download is only offered when `manifest.legacy[base].version ==
  manifest.base`; otherwise the game shows "new build required" (a reinstall, not a patch). If that ever
  happens, our `orig/` + tagged decompile are the only copy of the layer we modded.

### 22.3 The pipeline rework (commits `1bce631`, `82e1a02`, + the review fixes in this commit)

`layer_env.sh` is now the single authority on the layer model; every other tool asks it instead of guessing:

| Helper | Gives | Replaces |
| --- | --- | --- |
| `layer_state KEY` | jq, with an awk walker fallback (handles the nested `bridge` object and compact JSON) | `sed … \| tail -1` on `version`, which only *accidentally* picked the top-level key |
| `layer_manifest [VER]` | `kind⇥file⇥version` rows in **mount order**, from `state.json` for the live version and from the snapshot written at ingest for older ones | "the newest `patch_*.pck`", `scripts_full_*` globs, hardcoded bridge names |
| `layer_src_dir` / `layer_raw_dir` `KIND VER [PATCHVER]` | decompile dirs; a bridge gets `scripts_bridge_<ver>` unless it is the legacy 0.2.0 layer, and `PATCHVER` keeps a same-version bridge+patch pair from colliding on `scripts_full_<ver>` | one name for both kinds |
| `layer_listing` / `layer_listings` | `work/logs/<kind>-<ver>-files.txt` per pack | `patch-<ver>-files.txt` as "the" listing |
| `layer_ver` / `layer_prev` / `layer_base_ver` / `vcmp` | version arithmetic incl. `0.2.12 > 0.2.7` | lexicographic assumptions |

Behaviour changes that matter at the next update:

* `layer_sync.sh` ingests **every pack in the manifest**, in order, and dies if any of them is missing
  (a partial mount set can no longer be tagged as a pristine baseline — the tag and the tracked manifest
  snapshot would then permanently record a lie).
* `orig/` keeps the **patch pack always** (it is `build.sh`'s base) and anything ≤ `KEEP_MAX` (64 MB);
  the 228 MB bridge is recorded by sha256+size in `work/logs/layer-hashes-<ver>.txt` instead of by copy —
  its durable artefact is the tagged decompile, and the volume has 6 GB free. The recorded hash always comes
  from `orig/` when we have it: after `--install` the *live* pack is our build, and hashing that would make
  `play.sh --status` certify a modded pack as official.
* `work/logs/layer-manifest-<ver>.tsv` + `layer-hashes-<ver>.txt` are **tracked in git**: the updater deletes
  the packs they describe, and the bridge is too big to keep.
* `build.sh` adds a **shadow audit**: every `.gdc` we ship must exist in a mounted lower layer, or it is a
  DEAD override the game will never load. It fails closed (no listings -> no build) and rebuilds a missing
  listing from the pack on disk.
* `play.sh` sources `layer_env.sh` (`LAYER_W` override) — `--status` prints the real mount order and a
  per-pack official/MODIFIED verdict; `--layer` walks every mounted listing; `--isolate` rebuilds its
  sandbox mount set so a deleted pack cannot leave a dangling link. `--help` is now the header block
  (`layer_usage`), because the old `sed -n '2,Np'` ranges were off by one in four of five tools.

### 22.4 The 0.2.12 migration as executed (mod **v16**, pack `55ab9e01a28f29c0…`, not installed)

```sh
. /media/jang/home/PortableApp/re/activate.sh
cd work/60_patches
./layer_sync.sh --jobs 4            # bridge 142/142 decompiled, 0 failures; patch pack: 0 scripts, skipped
./layer_diff.sh --from 0.2.7 --to 0.2.12
./mod_apply.sh --ver 0.2.12         # patch -p4 --merge -> 1 conflict
#   resolve game_data.gd by hand, delete the .gd.orig files
./mod_apply.sh --ver 0.2.12 --check && ./build.sh --deep
```

* `effective_0.2.12` = `25_scripts` (131) ← `scripts_full_0.2.11` (142) = **180 `.gd`**, tag
  `v0.2.12-decompiled`. 5 scripts new since 0.2.7 (`build_card`, `kafra_walk`, `rebel`, `thief_arts`,
  `job_board`), 0 gone; 65 scripts changed (`game_data` 1 381, `main` 1 564, `player` 681 diff lines).
  Members visible to the game: 8 630 -> 9 965.
* **One conflict**: `game_data.gd` hunk 1 (the gacha odds). 0.2.11 turned `"dupe_coins": 1` into a
  per-rarity refund dict `{"common":1,"rare":2,"epic":3,"legendary":5,"unique":5}` + `gacha_refund()`, so the
  hunk's context line no longer exists. Resolution kept **the developer's dict and `gacha_refund()`** and
  moved only the `odds` line — our odds are still the single source both `roll()` and the "Probabilidades"
  list read.
* `player.gd` hunk 2 reported *merged* (overlapping context inside `take_damage`): the mechanics cap and its
  probe are intact; reviewed line by line.
* Proof the port is a port: **all 51 knob sites** are in the same function as in the modded 0.2.7 tree
  (`mod_apply` audit 2), and the multiset of code lines the mod **adds** is identical (276 lines, 0 dropped,
  0 extra). `MOD_TAG` v15 -> `mod-v16 on 0.2.12` (both copies, `player.gd:29`, `enemy.gd:252`).
* Verification: `--deep` round-trip clean (the two flagged lines are the `0.40`/`0.4` float print and a
  trailing comment — known decompiler re-flow), shadow audit clean, 12 members, 11 `.gdc` hashes match.
* Side finding from the v15 play-test that happened just before the update (`user://mod_probe_events.txt`):
  **`gap=8.9 floors`, emperium 39/69 events (56.5 %)** — the `tower_run.gd:579` `emp_due()` hook does land and
  the §19/§21 target of ~9 floors is what the game really produced. The v15 mechanics probe on 0.2.7 logged
  688 hits / 102 capped / worst 0.50 × max_hp, so the cap engages and normal hits stay untouched.

### 22.5 Playbook for the next update (replaces the §10/§14/§19 prose where they differ)

```sh
cd work/60_patches && ./update.sh --deep        # ingest -> report -> re-apply -> build; never installs
```

Then read the report. The shape of the update decides what to expect:

| Update shape (state.json) | What `update.sh` does | What you must check |
| --- | --- | --- |
| new patch pack, same bridge | ingests bridge (already decompiled, reused) + new patch | if the new patch pack ships 0 scripts, the mod is unchanged in content — the knobs still sit in bridge scripts, so the merge is against the *bridge* layer |
| new bridge (+ patch) | ingests both; the old bridge/patch are deleted by the updater and are **not** in the tree | the 38 scripts only the base ships (addons, `flow_field`, `hero_input`, `skins`, `weather`, …) come back from `25_scripts`; `layer_diff` 2/5 "gone" must stay 0 |
| bridge newer than the top-level `version` | prints a NOTE and names the tree after `version` | that is fine: the tree content is the bridge, the tag follows what the game presents |
| `state.json` without a `bridge` key | `layer_bridge_le` reconstructs it from disk/listings | a wrong bridge name means the ingest dies, not silently mis-assembles |

Whatever the shape: `orig/` must end up holding the pristine **patch** pack (the build base) and
`work/logs/layer-manifest-<ver>.tsv` + `layer-hashes-<ver>.txt` must be committed — those two files plus the
tag are all that survives of a build once the updater has deleted the packs.

---

