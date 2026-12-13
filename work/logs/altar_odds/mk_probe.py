#!/usr/bin/env python3
"""Extract the altar tables verbatim from the live build source into a standalone probe script.

game_data.gd cannot be load()ed on its own (it references the Save/World autoloads from const
expressions), so the odds probe needs the altar region in isolation. Since v41 the mod's altar knobs no
longer sit inside the shipped altar region - they live in the [MOD] KNOB SECTION at the top of
game_data.gd - so the cut is two verbatim pieces, shipped first: ALTAR_EVERY up to (not including)
TEMPLE_FAVOR_REPEAT_K (the cadence, ALTARS, the shipped ALTAR_REPEAT_K / ALTAR_LAST_K / TEMPLE_*_REPEAT_K
the roll multiplies by), then the [MOD] altar group from MOD_ALTAR_DIST to MOD_KARMA_BALDUR inclusive
(the bucket tables, the mod_altar_* helpers, the spawn filters, the karma coin). Shipped first so ALTARS
is defined before the helpers that read it. The karma timer consts (KARMA_ALTAR_FROM / _EVERY) live far
below the altar region, so EXTRA appends them line by line. Cut verbatim - never retyped - so the probe
always measures the table the pack is built from, and so the sims call the SAME weight function the game
calls instead of a copy of it.

    python3 mk_probe.py && godot --headless --path . -s res://sim.gd
"""
import io, os, sys

# which build layer to measure (default: the live one, see user://patches/state.json)
VER = sys.argv[1] if len(sys.argv) > 1 else "0.2.7"
SRC = os.path.join(os.path.dirname(__file__), "..", "..", "60_patches",
                    "effective_" + VER, "scripts", "autoload", "game_data.gd")
START, END = "const ALTAR_EVERY", "const TEMPLE_FAVOR_REPEAT_K"
# v41: the mod's altar knobs live in the [MOD] KNOB SECTION at the top of the file now, so they
# are cut as their own region and appended after the shipped one (ALTARS must precede the helpers).
MSTART, MEND = "const MOD_ALTAR_DIST", "const MOD_KARMA_BALDUR"
# consts outside the region, appended as whole lines - same verbatim rule, no retyped numbers
EXTRA = ["const KARMA_ALTAR_FROM", "const KARMA_ALTAR_EVERY"]
# every one of these must be inside the cut, or a sim is measuring something the game does not run
MUST = ["const ALTAR_EVERY", "const MOD_ALTAR_TIER:", "const MOD_ALTAR_TIER_W:", "func mod_altar_weight",
        "func mod_altar_pool", "const MOD_ALTAR_BAD_MAX:", "const MOD_KARMA_BALDUR", "const ALTAR_REPEAT_K",
        "const ALTAR_LAST_K", "const MOD_ALTAR_SPAWN_STACK_AT", "const MOD_ALTAR_SCRIPTED:",
        "func mod_altar_scripted"] + EXTRA

src = io.open(SRC, encoding="utf-8").read()
lines = src.splitlines()

def region(a_pref, b_pref, include_b, label):
    """the first line starting with a_pref .. the first LATER line starting with b_pref (that
    line included only when include_b); fails loudly, same rule as the MUST list below."""
    try:
        i = next(k for k, l in enumerate(lines) if l.startswith(a_pref))
        j = next(k for k, l in enumerate(lines) if k > i and l.startswith(b_pref))
    except StopIteration:
        sys.exit("probe source moved: no %s region %r .. %r in %s" % (label, a_pref, b_pref, SRC))
    return lines[i:j + 1 if include_b else j]

# shipped altar region first, then the [MOD] altar group (MEND inclusive)
block = "\n".join(region(START, END, False, "shipped altar")
                  + region(MSTART, MEND, True, "[MOD] altar group"))
for name in EXTRA:
    line = [l for l in lines if l.startswith(name)]
    if not line:
        sys.exit("probe source moved: no line starts with %r in %s" % (name, SRC))
    block += "\n" + line[0]
missing = [m for m in MUST if m not in block]
if missing:
    sys.exit("probe source moved: the cut stops short of %s" % ", ".join(missing))
if block.count("func ") < 3:
    sys.exit("probe source moved: the cut holds no mod_altar_* helpers to call")

out = os.path.join(os.path.dirname(__file__), "altars_data.gd")
with io.open(out, "w", encoding="utf-8") as fh:
    fh.write("# [PROBE] extracted verbatim from %s by mk_probe.py - do not edit\n" % os.path.relpath(SRC))
    fh.write("extends RefCounted\n" + block + "\n")
print("wrote %s (%d lines from %s)" % (out, block.count("\n") + 1, SRC))
