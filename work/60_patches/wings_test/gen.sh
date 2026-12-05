#!/usr/bin/env bash
# gen.sh — cut the modded wings block out of the live save.gd and paste it into the harness.
# The harness therefore tests the SHIPPED-AND-MODDED source text, not a re-typed copy of it: if the
# dev moves those functions at the next update, gen.sh fails loudly instead of testing stale code.
set -euo pipefail
W="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SG="$W/../effective_${MOD_VER:-0.3.0}/scripts/autoload/save.gd"
[ -f "$SG" ] || { echo "gen.sh: no $SG (set MOD_VER=x.y.z)"; exit 1; }
awk '/^static func wings_of_class/{on=1} /^func _restore_lost_wings/{on=0} on' "$SG" > /tmp/b1
awk '/^func wing_feathers\(/{on=1} /^func _tower\(/{on=0} on' "$SG" > /tmp/b2
[ -s /tmp/b1 ] && [ "$(grep -c '^func wings_give' /tmp/b1)" = 1 ] || { echo "gen.sh: block 1 (wings_of_class..wings_give) not found in $SG"; exit 1; }
[ "$(grep -c '^func refine_wings' /tmp/b2)" = 1 ] || { echo "gen.sh: block 2 (refine_wings) not found in $SG"; exit 1; }
python3 - "$W" <<'PY'
import sys
w = sys.argv[1]
t = open(w + "/wings_test.template.gd").read()
for tag, f in (("@@SAVE_BLOCK_1@@", "/tmp/b1"), ("@@SAVE_BLOCK_2@@", "/tmp/b2")):
    body = open(f).read().rstrip("\n")
    assert tag in t, tag
    t = t.replace(tag, body)
open(w + "/wings_test.gd", "w").write(t)
PY
echo "  generated $W/wings_test.gd ($(wc -l < "$W/wings_test.gd") lines from $(basename "$SG"))"
