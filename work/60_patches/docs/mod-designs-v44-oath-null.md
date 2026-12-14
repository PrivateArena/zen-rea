# §47 — mod v44 — MOD_OATH_NULL: kyrie + open-wounds oaths pay their points but throw nothing (built + installed `486782200a63606d…`)

> The ask (2026-12-14): "the game has these annoying Oaths — Kyrie Eleison (giving mobs a shield, making them harder to kill) and Open Wounds (reducing and limiting healing). Nullify them: even with me checking those oaths, they won't work in battle but should still grant me the bonus."

## 47.1 The shipped mechanics (verified on the pristine 0.3.7.3 decompile)

**Kyrie Eleison (`kyrie`, 1/2/3 pts).** The whole effect is one roll in `Oaths.on_spawn` (`core/oaths.gd:48-57`):
`var kr: = w.oath("kyrie")`, then a gated branch — non-boss, non-prop, non-elite, non-dummy, non-runner, `randf() < oath_value("kyrie", kr, 0.0)` (0.35/0.65/1.0 = one-in-three / two-in-three / every mob) — sets
`e.kyrie = e.max_hp * OATH_KYRIE` (30%) and `set_kyrie(true)`. Damage then drowns in `kyrie_soak()`
(`oaths.gd:191`): the hit that empties the barrier is *fully absorbed* ("the hit that breaks it does no damage").
If `e.kyrie` never becomes > 0 the soak path is dead code — there is no second spawn site. (`horde_arcade.gd:575`
also sets kyrie, but that is the arcade mode's own gimmick enemy, not the oath; `net_mob`'s `x == "kyrie"` arm
only *replays* a host-side kyrie>0 mob over the net, which this knob prevents at the source.)

**Open Wounds (`wounds`, 1/3 pts).** Both halves sit in `World._hell_setup` (`core/main.gd:22404-22416`), which
re-runs at every hell transition:

- `player.heal_mult = (HELL_HEAL if h >= 2 else 1.0) * oath_value("wounds", …)` → the ×0.8/×0.65 on every heal
  (potions via `Skills.heal_amount` consumers, regen `player.gd:4088`, lifesteal/`heal()` `player.gd:10965`);
- `var wr: = oath("wounds")` → the `WOUNDS_CAP [0.12, 0.10]` heal-per-second cap on top of (or instead of) the
  shipped `HELL_HEAL_CAP`.

Note the shipped *Hell* penalties (`HELL_HEAL 0.75`, `HELL_HEAL_CAP 0.25`) are **not** this oath — they stay.

**What the oath still pays** (untouched, because it reads the sworn dict, never the effect): the rank stays
selectable in the menu, and every reward term keys off `oath_points()` — zeny `oath_zeny()` (×`OATH_ZENY`,
`main.gd:307`), materials (`main.gd:311`), hell XP (`main.gd:323`), star crumbs (`main.gd:367`), the on-hit
reward (`main.gd:11823`), `Oaths.score_mult()`, Hel Tower crumbs, and the leaderboard's oath column. Nullifying
an effect therefore cannot shrink the payout — that is exactly the ask.

## 47.2 The knob — one const + helper, five inserted lines, zero rewritten shipped lines

KNOB SECTION group **H** (`game_data.gd:503`):

```gdscript
const MOD_OATH_NULL: = ["kyrie", "wounds"]
static func mod_oath_null(id: String) -> bool:
	return MOD_OATH_NULL.has(id)
```

Roll sites, each a pure insertion *before* the shipped `if` (the shipped condition then simply never passes,
so the shipped bodies read verbatim):

- `core/oaths.gd:49-51` — after `var kr:`: `if GameData.mod_oath_null("kyrie"): kr = 0` (the shield roll, and
  with it `kyrie_soak`, is unreachable).
- `core/main.gd:22407-22409` — after the `heal_mult` line: re-write the value WITHOUT the wounds term
  (`HELL_HEAL if h >= 2 else 1.0`), so the shipped Hell penalty survives untouched.
- `core/main.gd:22414-22416` — after `var wr:`: `wr = 0`, so the `WOUNDS_CAP` branch never runs.

An id not in the list (or an empty list) = that oath exactly as shipped byte-for-byte; other oaths (tough,
hunt, lex, curse, elite, unlucky, hellfire, mvp_fury) are untouched, and the *friendly* Kyrie Eleison skill
(`SKILLS.kyrie_eleison`, `player.gd:6302`) is a different function on a different side.

## 47.3 Verification and retune

- lint clean (no shipped line removed, zero new `lint-allow.txt` rows — the v43→v44 `MOD_TAG` rewrite is the
  mod's own line, invisible to the base diff); the two `MOD_TAG`s carry the new token `oath_null=[kyrie,wounds]`.
- `./build.sh --deep` round-trip: `oaths`, `main`, `player`, `enemy` all report *every source line present in
  the bytecode*; `game_data`'s single inspect line is the pre-existing `GACHA.odds` rewrap.
- To nullify another oath, the shape is "read its rank once, zero it in front of the shipped `if`" — the ids
  worth knowing about are all in `GameData.OATHS`; `tough`/`unlucky`/`curse`/`lex` effects sit in on_spawn /
  player.gd and would need their own one-insertion site each.
- Play-test (owed, PLAN §1): swear Kyrie Eleison + Open Wounds at any rank, then — no "Kyrie" numbers on mobs,
  no barrier tint, heals at 100% (Character sheet "Curación recibida" = 100% even in Hell ≥ 2, where it shows
  75%); the run's zeny/score lines still show "Juramento <pts>".
