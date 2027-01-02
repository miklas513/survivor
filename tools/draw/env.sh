#!/usr/bin/env bash
# Source this first in every shell: . tools/draw/env.sh
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -W 2>/dev/null)
NAME=$(basename "$ROOT")
BASE="G:/Coding Projects/star-pirates-work"
export TMP="$BASE/tmp/$NAME" TEMP="$BASE/tmp/$NAME" TMPDIR="$BASE/tmp/$NAME" DRAW_WORK="$BASE/tmp/$NAME/draw" DRAW_JOBS=${DRAW_JOBS:-2} PARALLEL_TESTS=${PARALLEL_TESTS:-3}
export APPDATA="$BASE/appdata/$NAME" DRAW_APPDATA="$BASE/appdata/$NAME" LOOK="$BASE/look/$NAME"
GODOT=$(compgen -G "${LOCALAPPDATA//\\//}/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_*/*console*.exe" | head -1)
export GODOT
mkdir -p "$TMP" "$DRAW_WORK" "$APPDATA" "$LOOK"
