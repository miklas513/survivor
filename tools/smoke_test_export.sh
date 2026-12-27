#!/usr/bin/env bash
set -uo pipefail

GAME=$1
LOG=$(mktemp)

for scene in main_menu/main_menu game/game; do
	timeout 60 "$GAME" --headless --fixed-fps 60 --quit-after 600 "res://scenes/$scene.tscn" >"$LOG" 2>&1
	exit_code=$?
	cat "$LOG"
	if [ "$exit_code" -ne 0 ] || grep -q 'ERROR' "$LOG"; then
		echo "FAIL $scene (exit $exit_code)"
		exit 1
	fi
	echo "PASS $scene"
done
