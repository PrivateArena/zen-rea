# §28 — mod v22 — Sword Wings: shipped binding rules and our four knobs

> Part of `../PATCH_SYSTEM.md` (the index of findings). `§N` references elsewhere in the repo — in
> `*.sh` comments, `effective_*/**/*.gd` mod comments, `mod-*.patch`, `lint-allow.txt`, `PLAN.md` —
> address these sections by number and resolve through that index.
> Sections in this file: §28 mod v22 wings.

## 28. mod v22 — Sword Wings unbound, feathers that follow the class, wings sellable (built `6d29644d70a31438…`)

The 0.3.0 pair of wings is a **per-class artifact**, not a piece of gear. Everything below is the shipped design,
read off `effective_0.3.0` before a line of it was touched:

* **The binding is one string.** A stored pair carries `cls` (set at `main.gd:15256` for the winner, at
  `save.gd:444` for a migration-granted one) and `refine` (the Valkyrie level, `0…WING_REFINE_MAX 10`). One
  function gates every lock: `Save.wings_of_class(it, cid) -> cls == "" or cls == cid` (`save.gd:513`), read by
  `Equipment.can_wear` (`equipment.gd:1007`), `Menus._class_can_use` (`:27586`, greys the Kafra list),
  `Menus._loadout_block` (`:27820`, "Estas alas son de …"), `Save.set_loadout_slot` (`:2987`) and
  `GameData.wings_slot_open` (`game_data.gd:16638`, whether the wings slot exists at all).
* **Feathers are not a currency, they are a derived number.**
  `Save.wing_feathers(cid) = max(0, min(rebirth_lv(cid), REBIRTH_LV_REWARDS) − Σ refine over pairs whose cls == cid)`
  (`save.gd:1409-1427`): one feather per Rebirth of *that* class, spent = whatever level sits on the pairs that
  class claims. Nothing is stored, so **moving `cls`/`refine` between items moves the feathers exactly**.
* **The random assignment was a one-shot migration, not the game.** `_tag_wings()` (`save.gd:451`) and
  `_bind_wings()` (`:473`) ran once on the first 0.3.0 load (`wings_owed_done` / `wings_bound` flags): every pair
  with no `cls` was handed to the highest-Rebirth class that did not own one yet (`_bind_wings` even appends to
  `_tower().wings`). That is the "lame, without any of my interactions" event, and it is why the wrong classes
  hold the good pairs. It also **capped** `refine` to the new owner's Rebirth count (`wings_lowered`).
* **Three separate sell blocks**: `_storage_sell` (`menus.gd:28627`, "cada clase las gana una sola vez"),
  `_store_twins` (`:28585`, the "Vender las N" bulk) and the run-end keep-offer grid (`:27380`, `:27433`). Plus
  the shipped auto-`lock`: `_lock_refined()` (`save.gd:2597`) stamps `lock` on anything at +10, and a locked item
  is unsellable until right-clicked open — a **+10 pair therefore has to be unlocked before it can be sold**.
* **The grant is once per class forever** (`_wings_due` `main.gd:15240` + `Save.tower_wings()`), which is the
  reason selling was forbidden in the first place.

### 28.1 The four knobs (`game_data.gd`, just above `WING_REFINE_MAX`) and what each touches

| Knob | Effect | Sites |
| --- | --- | --- |
| `MOD_WINGS_FREE` | `wings_of_class()` returns true → the pair with the best `slots`/mods is wearable by every class; the wings slot opens for classes that never won one | `save.gd:513` (insertion), hint text `menus.gd:21967` |
| `MOD_WINGS_TRANSFER` | the **class** keeps its feather level: `Save.wings_give(cid,uid)` copies it onto the newly assigned pair and returns the old pair to `+0`/unclaimed | `set_loadout_slot` hook `save.gd:3053`, new `wings_pool/wings_worn_by/wings_level/wings_owned_by/wings_give` `save.gd:518-574`, purify path `menus.gd:22077` |
| `MOD_WINGS_SELL` | wings sell from the Kafra, singly and in the "Vender las N" bulk | `menus.gd:28641`, `:28599`; the run-end grid stays closed on purpose |
| `MOD_WINGS_REAWARD` | a class that owns **no** pair can win one again at the next Naght Sieger — the safety net for a sold or mis-handed pair | `_wings_due` `main.gd:15241` |

Only **three shipped lines are rewritten** (both Kafra sell gates and the Valkyrie hint), all three in
`lint-allow.txt`; everything else is insertion, so the dev's own logic still runs verbatim when a knob is turned
off. Two guards survived on purpose: a pair some class still wears cannot be sold (`menus.gd:28645`) and «Auto»
in the Equipo inicial will not rip a pair off the class that wears it (`_wings_worn_by_other`, `menus.gd:27583`).

### 28.2 The accounting invariant, and how it is proved

Transfer must never mint or destroy a feather. Because `refine` and `cls` travel together and the *old* pair of
the class is zeroed in the same loop, `Σ refine over cls == cid` is unchanged by a swap, and the previous owner of
the incoming pair is refunded its whole level (its `cls` is gone). `wings_test/run.sh` extracts the live
`wings_of_class…wings_give` and `wing_feathers…refine_wings` blocks out of `effective_0.3.0/scripts/autoload/save.gd`
(`gen.sh`, awk on the function names, so a dev rename fails loudly) and runs 30 assertions in headless Godot:
level rides over, pool unchanged, previous owner refunded, cap = the class's own Rebirths, unclaimed-but-worn
pair pays with the wearer (this also closes a shipped hole: `refine_wings` used to ask `wing_feathers("")`, which
is the **global** feather sum, so any untagged pair could be purified on every class's feathers at once).

---

