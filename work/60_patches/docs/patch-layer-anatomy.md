# §1–§4 — what the shipped patch layer is: packs, mount order, integrity, where balance lives

> Part of `../PATCH_SYSTEM.md` (the index of findings). `§N` references elsewhere in the repo — in
> `*.sh` comments, `effective_*/**/*.gd` mod comments, `mod-*.patch`, `lint-allow.txt`, `PLAN.md` —
> address these sections by number and resolve through that index.
> Sections in this file: preamble (subject + method), §1 folder anatomy, §2 mount order, §3 integrity behaviour, §4 balance location.
> The preamble below is the original 2026-11-19 document header kept verbatim; its `user://` path is stale —
> §31 moved the save directory to `<repo>/saves/`.

# Patch system of Midgard Survivors — as reverse-engineered 2026-11-19

Subject: `/home/jang/.local/share/godot/app_userdata/Midgard Survivors/patches/` · driver script
`scripts/autoload/updater.gd` (autoload #1, present in the **base** PCK only).
Everything below was read from decompiled bytecode or measured on this host; nothing was executed
from the game binary.

## 1. What the folder actually is

| File | Bytes | sha256 (short) | Role |
| --- | --- | --- | --- |
| `bridge_0.1.273_to_0.2.0.pck` | 166 723 596 | `b0266960…` | one-shot "bridge": full content delta 0.1.273 → 0.2.0 · **8 452 members** · ships its own `res://project.binary` |
| `patch_0.2.3.pck` | 11 720 768 | `680b5dfd…` | current incremental patch 0.2.0 → 0.2.3 · **123 members** (58 `.gdc`, 25 `.ctex`, 25 `.png.import`, 7 `.po`, 2 `.json`, 3 `.remap`) |
| `state.json` | 150 | — | `{"base":"0.1.273","bridge":{"file":…,"version":"0.2.0"},"file":"patch_0.2.3.pck","version":"0.2.3"}` |

All three packs are **`GDPC` format 4, `pack_flags=2`, unencrypted** (identical 32-byte headers to
the retail PCK). They are decrypted on write: the manifest ships AES-encrypted packs and
`updater.gd:_decrypt()` (`FileAccess.open_encrypted_with_pass`, `PATCH_KEY =
"MgjDAvDBYHMthDcux0-PQvBk7Afl0U-V"`) writes the plaintext pack we see on disk.

`../patches2/` is a byte-identical hand-made duplicate (same sha256 for both packs). Nothing in the
game reads it — the updater only knows `DIR = "user://patches"`. Treat it as the pristine backup.
`../bridge_0.1.273_to_0.2.0.pck.part0` (0 B, in `app_userdata/`, not in `patches/`) is a dead
multi-part download remnant; inert.

## 2. Mount order and who wins

`Updater._init()` (runs before any other autoload, therefore always the **base** copy of the
script — an autoload resolves `res://…` before the packs that would override it are mounted):

```gd
ProjectSettings.load_resource_pack(user://patches/bridge_0.1.273_to_0.2.0.pck)   # first
ProjectSettings.load_resource_pack(user://patches/patch_0.2.3.pck)               # second
```

`load_resource_pack` pushes the pack to the **front** of the search list, so the last one mounted
shadows the earlier ones. Verified empirically on this host with two hand-made packs
(`work/logs/packorder/`, `probe.gd`, Godot 4.7.2 headless):

```
load A(…/A.pck) -> true
load B(…/B.pck) -> true
MARKER res://a.txt = LAYER_B       # later-mounted pack wins
MARKER res://only_b.txt = B_ONLY   # members unique to one layer stay visible
```

**Effective precedence for any file: `patch_0.2.3.pck` > `bridge…pck` > `MidgardSurvivors.pck` (0.1.273).**

Same probe also showed a mounted pack does **not** change running `ProjectSettings`
(`application/config/name|version` and a custom key stayed unchanged) — consistent with the game's
own bookkeeping (`_base` vs `_eff_base`), and it means the `project.binary` inside the bridge pack
never takes effect at runtime. Patches therefore cannot add autoloads or change project settings.

## 3. Integrity, tampering, and re-download behaviour

| Check | Where | Consequence |
| --- | --- | --- |
| sha256 of a **downloaded** pack | `updater.gd:378` `FileAccess.get_sha256(tmp) != patch.sha256` | download-time only, on the temp file, before `_decrypt` |
| hash of the **on-disk** pack at mount | — | **none.** `load_resource_pack` only needs a readable GDPC header → an edited pack is mounted silently |
| `state.base != ProjectSettings version` | `updater.gd:96` | `_clear_patches()` **deletes every file in `patches/`**, runs stock 0.1.273 |
| manifest version newer than local | `updater.gd:_on_manifest` | dialog → download → replaces the pack file and deletes the old one → **our edits are lost** |
| runtime "HP seal" | `player.gd:67-90 _reseal/_check_seal` | detects out-of-game HP writes (trainer) → sets `tampered`, blocks titles/feats + flags leaderboard. **Not** a file check; edited balance code is invisible to it |
| any pck/asset hash, signature, anti-cheat | — | none found across the 167-script effective tree (only `cloud_save.gd` content-hash dirty-flag + AES key derivation, and an RSA pair used for signed kick/dev messages) |

Updater off-switches (all verified in `updater.gd:_enabled()`): any CLI user-arg starting with
`--` except `--update-url`/`--lang` (that is why `-- --disable-updater` works, and also why
`-- --tips-test …` skips patches); a `coop_preview.txt` file next to the executable; macOS; web;
editor. `--update-url <url>` is honoured, so a self-hosted `manifest.json` is a supported channel.

## 4. Where the balance lives (this is the decisive fact)

`patch_0.2.3.pck` **replaces the whole gameplay script layer**:
`scripts/autoload/game_data.gdc` (the const tables: `MONSTERS`/`SKILLS`/`ITEMS`/`STAGES`), plus
`enemy`, `main`, `player`, `tower_run`, `tower_events`, `skills`, `summons`, `equipment`, `uniques`,
`trade`, `titles`, `karma`, `homunculus`, `job_engines`, `leaderboard`, `run_save`, `save`,
`net_sync`, `town`, `menus`, `hud`, … (58 scripts). The bridge replaces 117.

Consequence: **editing `game_data.gd` in the retail 0.1.273 PCK has no effect at all** — the patch
layer shadows it. Files that no patch touches (all `.tscn`/`.tres`, models, most audio, and
`project.binary`) are still served from the base PCK, so *scene* edits must go into the base pack.

Rule of thumb: **write your file into the highest layer that already ships it** — for gameplay
scripts that is `patch_0.2.3.pck`; for files only in the bridge (e.g. `tower_traps.gdc`,
`hel_tower.gd`) also put them in `patch_0.2.3.pck`, which wins by mount order.

