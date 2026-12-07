#!/usr/bin/env bash
# gen.sh — cut the modded wings block out of the live save.gd and paste it into the harness.
# The harness therefore tests the SHIPPED-AND-MODDED source text, not a re-typed copy of it: if the
# dev moves those functions at the next update, gen.sh fails loudly instead of testing stale code.
set -euo pipefail
W="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# The tree to read: MOD_VER wins, otherwise the live version from user://patches/state.json - a hardcoded
# default silently tests a superseded layer (it did, on the 0.3.4 port: refine_wings() gained a shipped
# own_wings() gate that only the new layer has). layer_env.sh reuses the name W, so keep ours around it.
T="$W"
. "$T/../layer_env.sh" 2>/dev/null || true
VER="${MOD_VER:-$(layer_ver 2>/dev/null || true)}"
[ -n "$VER" ] || VER=0.3.0
SG="$T/../effective_$VER/scripts/autoload/save.gd"
[ -f "$SG" ] || { echo "gen.sh: no $SG (set MOD_VER=x.y.z)"; exit 1; }
# own_wings() is the head of the block from 0.3.4 (refine_wings() calls it); in older layers it lives
# elsewhere and the cut starts at wings_of_class as before.
awk '/^func own_wings|^static func wings_of_class/{on=1} /^func _restore_lost_wings/{on=0} on' "$SG" > /tmp/b1
awk '/^func wing_feathers\(/{on=1} /^func _tower\(/{on=0} on' "$SG" > /tmp/b2
[ -s /tmp/b1 ] && [ "$(grep -c '^func wings_give' /tmp/b1)" = 1 ] || { echo "gen.sh: block 1 (wings_of_class..wings_give) not found in $SG"; exit 1; }
[ "$(grep -c '^func refine_wings' /tmp/b2)" = 1 ] || { echo "gen.sh: block 2 (refine_wings) not found in $SG"; exit 1; }
python3 - "$T" <<'PY'
import sys
w = sys.argv[1]
t = open(w + "/wings_test.template.gd").read()
for tag, f in (("@@SAVE_BLOCK_1@@", "/tmp/b1"), ("@@SAVE_BLOCK_2@@", "/tmp/b2")):
    body = open(f).read().rstrip("\n")
    assert tag in t, tag
    t = t.replace(tag, body)
open(w + "/wings_test.gd", "w").write(t)
PY
echo "  generated $T/wings_test.gd ($(wc -l < "$T/wings_test.gd") lines from $(basename "$SG"))"
