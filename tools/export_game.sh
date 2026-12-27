#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

PRESET=$1
OUTPUT=$2
LOG=$(mktemp)

mkdir -p "$(dirname "$OUTPUT")"
"${GODOT:-godot}" --headless --path . --import
"${GODOT:-godot}" --headless --path . --export-release "$PRESET" "$OUTPUT" 2>&1 | tee "$LOG"

if grep -q 'ERROR' "$LOG" || [ ! -s "$OUTPUT" ]; then
	echo "Export of $PRESET failed" >&2
	exit 1
fi
