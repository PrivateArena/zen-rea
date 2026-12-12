# §44 — mod v40 — MOD_ALTAR_SCRIPTED: the altar opening you write down (built + installed `3f5db3e4903de289…`)

Player ask: *"MOD_ALTAR_SCRIPTED = [...] so every game has Thor first, then 3 Emperiums, then 2 Thors, then
back to random"* — a way to script the first N altars of a battle so an ideal-luck opening can be played for
real instead of hoped for.
The v39 buckets decide the *odds* of a random roll; this decides the *order* of the first offers, which odds
can never do (12 vs 0.05 still cannot promise the first altar is Thor).

## 44.1 The knob — one array, one helper, one insertion

| piece | site | what it is |
| --- | --- | --- |
| `MOD_ALTAR_SCRIPTED` | `game_data.gd:12702` | the order. Slot k of the array is the (k+1)-th OFFER of the battle. `[]` = off; past the end of the array the v39 bucket game resumes. Shipped with the player's example `["thor", "emperium", "emperium", "emperium", "thor", "thor"]` |
| `mod_altar_scripted(index)` | `game_data.gd:12724` | the id for that offer, `""` when the offer rolls at random (past the array, or a slot whose id is not an altar). Shared with the sims the same way as the v39 helpers — `mk_probe.py` cuts it verbatim and its MUST list now fails the probe if it is missing |
| roll-site insertion | `altars.gd:548-550` | four lines inserted **between** the shipped `pick = Temple.draw(...)` and the shipped `if pick == "": return` — zero rewritten shipped lines, so no `lint-allow.txt` row and no future merge-conflict seed (§43.2 used the same spot for the same reason) |

The index is `_drawn.size()` at the roll site. That is the whole per-battle lifecycle: `_drawn` is cleared by
`Altars.reset()` (`altars.gd:69`), counts OFFERS not takes (appended at offer time, temple.gd decay reads the
same list), and is fed by the scripted picks through the *shipped* append line — so the repeat decay
(`ALTAR_REPEAT_K`), the bad-bucket cap (`MOD_ALTAR_BAD_MAX`) and the once-skip all count a scripted altar
exactly as if it had been rolled.
A Thor you were scripted into still costs you the next Thor's full weight, and a scripted bad altar still
burns the one bad offer of the battle.

## 44.2 Deliberate semantics

- **The random draw still runs** under a scripted offer and is discarded: rng consumption, `build_fit()`, the
  skip build and the empty-pool path are untouched, so behaviour *after* the array is statistically the v39
  game. If the pool went empty but the script names an id, the scripted altar still spawns — the array outranks
  the skip lists (crowd filter, spawn-stack, once-taken, bad cap), because the array IS the wish.
- **A typo is not a wish**: an id that is not in `ALTARS` degrades that single slot back to the random roll,
  and `mod_altar_problems()` (`game_data.gd:12772-12775`) names it (`MOD_ALTAR_SCRIPTED[i] "…" is not an
  altar id -> offer N rolls at random`) in `user://mod_probe_altar_odds.txt` at every battle start — the same
  drift guard v39 built for the buckets.
- **Prayers stay the player's**: the scripted pick flows through the shipped `pray = prayer(pick)` line, so an
  altar you marked PREFER still lands on its good side and one you marked AVOID still bites — the mod changes
  the order, never what you chose (AGENTS patch-shape rule).
- **Forced spawns are never scripted**: karma's baldur/hel coin (`karma.gd:168`), debug-menu spawns and coop
  clients replaying the host's roll all pass `force` and never enter the roll block. In coop the HOST scripts
  and the order propagates as forced spawns — one authority, no divergence.
- **A draw that finds no free spot still burns its slot** (`_drawn.append` precedes the `_free_spot` return,
  shipped behaviour since the base game); with the script the visible effect is that the next offer comes from
  the next array slot. Rare (the spot search has four fallback rungs) and honest: the slot was "offered".

## 44.3 Verification

- `work/logs/altar_odds/sim_tier.gd` part **G** (new): reads the live array back through the extracted
  `mod_altar_scripted()` — `1:thor 2:emperium 3:emperium 4:emperium 5:thor 6:thor`, "offer 7 onward: random",
  negative index and past-the-end both `""`. `python3 mk_probe.py 0.3.6.1` + headless run: **ALL PASS, exit 0**
  (`odds_0.3.6.1_v40.txt`).
- `mk_probe.py` MUST now includes `const MOD_ALTAR_SCRIPTED:` + `func mod_altar_scripted`, so the probe copy
  cannot silently stop covering it.
- build.sh --deep: every new source line present in the compiled bytecode; pack `3f5db3e4903de289…` installed
  (`./play.sh --status` → MODIFIED_our_edit).
- Open play-test debt (`PLAN.md`): first battle must open Thor, Emperium, Emperium, Emperium, Thor, Thor,
  then random; a `WARNING` line in `./play.sh --probe` output names any bad array slot.

## 44.4 How to retune

Edit the array in `game_data.gd:12702` (ids are the same strings the bucket tables use), then
`cd work/60_patches && ./build.sh --install`. `[]` turns the knob off. Note the script outranks the temple
TIER gate too (`Temple.gods()` never runs for a scripted slot): scripting `eir` at temple 0 really shows her —
useful for a wish-fulfilment opening, one less reason to grind the Temple first.
The list may be longer than one battle's offer count (~23 offers at 60-90 s over 30 min): the tail is simply
never reached, and the next battle starts again from slot 1.
