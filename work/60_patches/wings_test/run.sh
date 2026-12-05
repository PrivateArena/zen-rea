#!/usr/bin/env bash
# run.sh — regenerate the harness from the live source and run it headless. Exit 0 = all assertions pass.
set -euo pipefail
W="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. /media/jang/home/PortableApp/re/activate.sh >/dev/null 2>&1 || true
"$W/gen.sh"
godot --headless --path "$W" --script res://wings_test.gd
