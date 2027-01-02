#!/usr/bin/env bash
# Draws, imports and builds subjects. Usage: make.sh <subject files or "all">
cd "$(dirname "$0")/../.." || exit 1
GODOT_BINARY=${GODOT:-$(compgen -G "${LOCALAPPDATA//\\//}/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_*/*console*.exe" | head -1)}
export APPDATA=${DRAW_APPDATA:-"G:/Coding Projects/star-pirates-work/appdata"}
mkdir -p "$APPDATA"
made=$(tools/draw/draw.sh "$@"); echo "$made"
mapfile -t ids < <(echo "$made" | grep -oE '[a-z]+/[a-z0-9_]+\.json' | sed 's|.*/||; s|\.json||' | sort -u)
timeout 400 "$GODOT_BINARY" --headless --path . --import 2>&1 | grep -E "ERROR|SCRIPT" -A3 | head -20
[ "${#ids[@]}" -gt 0 ] && timeout 100 "$GODOT_BINARY" --headless --path . -s res://tools/build_drawn.gd -- "${ids[@]}" 2>&1 | grep -E "built|ERROR|SCRIPT" -A2
exit 0
