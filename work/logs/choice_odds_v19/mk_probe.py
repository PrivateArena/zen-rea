#!/usr/bin/env python3
"""Cut the modded weight computation of Player._roll_rarity out of the live layer into weights.gd.

Nothing is retyped: CHOICE_RARITY is lifted verbatim from autoload/game_data.gd and the whole prologue
of `func _roll_rarity` (the MOD_CHOICE_W swap, the luck blend, the shipped roll) is lifted verbatim from
core/player.gd. Only two substitutions make it standalone - `GameData.` -> nothing and
`eff_stat("luk")` -> the parameter `luk_eff`. sim.gd therefore measures the code the pack is built from.

    python3 mk_probe.py [<ver>] && godot --headless --path . -s res://sim.gd | tee odds_<ver>_v19.txt
"""
import io, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
W = os.path.abspath(os.path.join(HERE, "..", "..", "60_patches"))
VER = sys.argv[1] if len(sys.argv) > 1 else None
if VER is None:
    # newest effective_<ver> by VERSION, not by string (sorted() puts 0.2.12 before 0.2.7)
    cands = sorted((tuple(int(x) for x in m.group(1).split(".")), m.group(1))
                   for m in (re.match(r"^effective_(\d+(?:\.\d+)*)$", d) for d in os.listdir(W)) if m)
    if not cands:
        sys.exit("no effective_<ver> tree under %s" % W)
    VER = cands[-1][1]
SRC = os.path.join(W, "effective_" + VER, "scripts")
GD = os.path.join(SRC, "autoload", "game_data.gd")
PL = os.path.join(SRC, "core", "player.gd")

gd = io.open(GD, encoding="utf-8").read()
pl = io.open(PL, encoding="utf-8").read()


def balanced(text, decl):
    """the whole array literal that starts at `decl`, from the first [ to its matching ]"""
    i = text.index(decl)
    j = text.index("[", i)
    d = 0
    for k in range(j, len(text)):
        if text[k] == "[":
            d += 1
        elif text[k] == "]":
            d -= 1
            if d == 0:
                return text[i:k + 1]
    raise SystemExit("%s not balanced" % decl.strip())


out = [
    "# [PROBE] extracted verbatim from effective_%s by mk_probe.py - do not edit by hand" % VER,
    "extends RefCounted",
    "",
    balanced(gd, "const CHOICE_RARITY: ="),
    "",
]

for name in ("MOD_CHOICE_W", "MOD_CHOICE_W_MAX", "MOD_CHOICE_LUK_MAX"):
    m = re.search(r"^const %s: = (\[.*\]|[\d.]+)" % name, pl, re.M)
    if not m:
        sys.exit("probe source moved: cannot find %s in player.gd" % name)
    out.append("const %s: = %s" % (name, m.group(1)))
m = re.search(r"^const CHOICE_LUK_SHIFT: = ([\d.]+)", gd, re.M)
out.append("const CHOICE_LUK_SHIFT: = %s   # shipped; the mod no longer reads it - kept for the report"
           % (m.group(1) if m else "0.0"))
out.append("")

# --- the verbatim prologue of the real function ------------------------------------------------
head = pl.index("func _roll_rarity(")
tail = pl.index("\tvar total: = 0.0", head)
lines = [ln for ln in pl[head:tail].splitlines() if ln.strip() and not ln.strip().startswith("#")]
if not lines[0].startswith("func _roll_rarity("):
    sys.exit("unexpected _roll_rarity head: %r" % lines[0])
# standalone: the offer dict and the luck value come from the caller, GameData is the const above
# (one tab already = function-body depth in the source, so the block drops in as-is)
body = "\n".join(lines[1:]).replace("GameData.", "").replace('eff_stat("luk")', "luk_eff")
out += [
    "# ---- verbatim from core/player.gd: func _roll_rarity (comments stripped; GameData. -> const,",
    "# ---- eff_stat(" + chr(34) + "luk" + chr(34) + ") -> the parameter; `worth` is the shipped 2nd arg) ----",
    "static func mk_w(o: Dictionary, luk_eff: float, worth: = 1):",
    body,
    "\treturn w",
    "",
    "# ---- the shipped roll, same arithmetic as the game (first tier that wins the running prefix) ----",
    "static func mk_tier(w: Array[float], r: float) -> int:",
    "\tvar total: float = 0.0",
    "\tfor x in w:",
    "\t\ttotal += x",
    "\tvar acc: float = r * total",
    "\tfor i in w.size():",
    "\t\tacc -= w[i]",
    "\t\tif acc <= 0.0:",
    "\t\t\treturn i",
    "\treturn w.size() - 1",
    "",
]
io.open(os.path.join(HERE, "weights.gd"), "w", encoding="utf-8").write("\n".join(out) + "\n")
print("wrote weights.gd from effective_%s ; extracted body:" % VER)
print(body)
