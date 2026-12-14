# §45 — mod v42 — MOD_FOCUS_AT_PLAYER: the rhythm focus circle rides on the character (built + installed `3a62b073ffc76832…`)

Player ask: *"Archer - Gypsy/Bard has a Rhythm system that they step on circles on ground to get Perfect, up to
2.20x, so I want to make it easier by making the circles display right on the position of the character"* — the
focus disc appears 3–5 m from the hero every rhythm bis and the next bis grades on standing in it; the ask is to
put it under the feet instead.

## 45.1 What is shipped (0.3.7.3, focus mode)

The rhythm job is `job2 id "clown"` (`RHYTHM_JOBS`, the male/female names are Clown/Gypsy — the user's
"Gypsy/Bard" is this line; it requires a song book, `p.songs` non-empty). Every rhythm bis the host-side
[`Encore._focus_bis()`](../effective_0.3.7.3/scripts/core/encore.gd) grades the *previous* circle and immediately
places the next one with [`place_focus()`](../effective_0.3.7.3/scripts/core/encore.gd), which searches
`map.find_point_around(p.position, FOCUS_NEAR 3.0, FOCUS_FAR 5.0)` (6 tries, then `random_point_around`).
Grading is [`in_focus()`](../effective_0.3.7.3/scripts/core/encore.gd): flat distance ≤ `FOCUS_RADIUS 1.35 +
FOCUS_EDGE 0.35` = 1.7 m, while the hero runs at `move_speed` 4+ m/s and the disc sits up to 5 m away — the
player has to stop, walk, and arrive, and a mistimed arrival costs the stack. Each kept bis adds one rhythm
stack, worth `RHYTHM_DMG 0.15` each up to `RHYTHM_MAX 8` = **2.20× damage** (`player.gd:3910
_dmg_part("rhythm", ...)`). After `FOCUS_RUN 4` full-rhythm cycles the rhythm goes on `FOCUS_REST 2` beats:
`focus_at = Vector3.INF`, no disc, the two beats miss as shipped. The disc itself is purely HUD:
[`metronome_hud._process()`](../effective_0.3.7.3/scripts/ui/metronome_hud.gd) copies `p.focus_at` into the root
position **every frame**, so anything that moves `focus_at` moves the circle with no VFX code touched.

Two per-frame facts decided the touch points: on the host `Encore.tick()` runs only `if heroes.size() > 1 or
encore.on` (`main.gd:6410`) — a solo Gypsy never gets that call — and `beat()`/`client_beat()` fire once per
`BEAT_TIME 0.5` s; the only guaranteed per-frame path for the local player on host *and* client is the HUD
`_process()` itself.

## 45.2 The knob — one const, two insertions, zero rewritten shipped lines

| piece | site | what it is |
| --- | --- | --- |
| `MOD_FOCUS_AT_PLAYER: = true` | [game_data.gd KNOB SECTION G](../effective_0.3.7.3/scripts/autoload/game_data.gd) | the single switch, in the consolidated section (v41 rule: new knobs go there, not into the body) |
| anchor at placement | `Encore.place_focus()` head | 4 inserted lines: with the knob on, `p.focus_at = p.position` and `return` — the shipped 6-try search stays untouched below |
| anchor every frame | `metronome_hud._process()`, inside the `if focus:` branch | 2 inserted lines before the shipped `if p.focus_at != Vector3.INF:` copy — re-anchor only while a disc exists |

The frame anchor makes the *grading* easier, not the *check*: `_focus_bis` still calls the shipped `in_focus()`,
which now measures distance-to-your-own-position ≈ 0 (worst case the previous frame's lag, ~0.1 m at sprint
speed against a 1.7 m disc), so a standing or moving hero is always on the disc.

## 45.3 Deliberate semantics

- The cadence stays: one rhythm stack per rhythm bis, nothing skips ahead; the knob removes only the positioning
  requirement, so "easier" means *rhythm is free*, not *rhythm is faster*.
- The `FOCUS_RUN`/`FOCUS_REST` rest is untouched: during the rest `focus_at == INF`, both insertions skip, no
  disc is shown and the two beats miss exactly as shipped.
- Tap mode (`rhythm_tap` meta → `focus_mode() == false`) never enters `place_focus`/`_keep_focus`/`_focus_bis`;
  the knob is invisible there.
- Multiplayer: focus is simulated locally per side (host for its own non-remote heroes via `_bis`, client via
  `client_beat` → `_focus_bis` + `_judge` → `send_rhythm`), and the HUD exists only for `p == world.player`, so
  each side's knob acts on exactly the hero its player controls — the same scope the shipped circles have.
- Remote heroes on the host never get circles shipped (`if not world.net.is_remote(p)`), and nothing here
  changes that.
- `false` = the shipped 3–5 m search back verbatim, byte-for-byte.
- `MOD_TAG` in `player.gd`/`enemy.gd` gains the `focus_circle=on_me` token (both consts are mod-inserted, so
  this rewrites no shipped line); the `mod-v40` label stays as v41 left it.

## 45.4 Verification and retune

- `./build.sh --deep`: lint (no shipped line missing), member + shadow audit, deep decompile round-trip —
  `encore` and `metronome_hud` come back "every source line present in the bytecode"; the only "inspect" lines
  are the pre-existing advisory rewraps. `mod-latest.patch` re-exported (2 281 lines).
- Play-test (owed, PLAN §1): on a Clown/Gypsy with a song, the golden note-circle must appear under the feet and
  follow while running; every rhythm bis should show "¡Perfecto!" and the ♪ counter (metronome HUD badge) must
  climb to 8/×2.20 and hold, with the ~2-beat blank rest every 4 cycles still visible.
- Retune: `MOD_FOCUS_AT_PLAYER` in the KNOB SECTION G.
