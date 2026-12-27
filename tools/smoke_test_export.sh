#!/usr/bin/env bash
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

COPY=$(mktemp -d)
trap 'rm -rf "$COPY"' EXIT
GAME="$COPY/build/survivor.x86_64"

for scene in main_menu/main_menu game/game; do
	git archive HEAD | tar --extract --directory "$COPY"
	sed -i "s|^run/main_scene=.*|run/main_scene=\"res://scenes/$scene.tscn\"|" "$COPY/project.godot"
	"$COPY/tools/export_game.sh" Linux "$GAME" >"$COPY/export.log" 2>&1 || {
		cat "$COPY/export.log"
		exit 1
	}

	timeout 60 "$GAME" --headless --fixed-fps 60 --quit-after 600 >"$COPY/game.log" 2>&1
	exit_code=$?
	if [ "$exit_code" -ne 0 ] || grep -q 'ERROR' "$COPY/game.log"; then
		echo "FAIL exported $scene (exit $exit_code)"
		cat "$COPY/game.log"
		exit 1
	fi
	echo "PASS exported $scene"
done
