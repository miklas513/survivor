#!/usr/bin/env bash
set -uo pipefail
cd "$(dirname "$0")/../.." || exit 1

SHOTS=${SHOTS:-../shots}
SCULPTED=assets/models/sculpted
MATERIALS=assets/materials
GODOT_BINARY=${GODOT:-$(command -v godot || compgen -G "${LOCALAPPDATA//\\//}/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_*/*console*.exe" | head -1)}
mkdir -p "$SHOTS/appdata" || exit 1
SHOTS=$(cd "$SHOTS" && pwd)
export APPDATA="$SHOTS/appdata"

usage() {
	echo "usage: RENDER=<runner script> $0 mesh|bake|draft|dress|sheets|stone|import|run|line <arguments>"
	exit 1
}

render() {
	local scene=$1 folder=$2 size=$3
	timeout 118 bash "${RENDER:?set RENDER to the script that renders a scene in the sandbox}" "$PWD" "$scene" "$folder" "$size" |
		grep -E "ERROR: [^0-9]|SHADER|SCRIPT|STAT|baked" -A2 | grep -v "run aborted\|run started\|^--"
}

import() {
	timeout 175 "$GODOT_BINARY" --headless --path . --import 2>&1 | grep -E "ERROR|SCRIPT" -A3 | head -20
}

compress_pictures() {
	local settings
	for settings in "$1"/*.webp.import; do
		sed -i 's|compress/mode=.*|compress/mode=2|; s|compress/high_quality=.*|compress/high_quality=true|; s|mipmaps/generate=.*|mipmaps/generate=true|; s|process/fix_alpha_border=.*|process/fix_alpha_border=false|; s|detect_3d/compress_to=.*|detect_3d/compress_to=0|' "$settings"
	done
}

dress() {
	"$GODOT_BINARY" --headless --path . -s res://tools/build_sculptures.gd -- dress "$@" 2>&1 | grep -E "ERROR: [^0-9]|SCRIPT" -A3
}

bake() {
	local quality=$1
	shift
	render "res://tools/sculpt/bake_sculptures.tscn --rendering-method forward_plus -- $quality $*" "$SHOTS/bake" 320x180
	local name
	for name in "$@"; do
		mv "$SHOTS/bake/${name}_color.webp" "$SHOTS/bake/${name}_form.webp" "$SCULPTED/"
	done
	import
	compress_pictures "$SCULPTED"
	import
	dress "$@"
}

bake_sheets() {
	local folder=$MATERIALS/$1
	shift
	mkdir -p "$folder"
	render "res://tools/sculpt/bake_sheets.tscn --rendering-method forward_plus -- $*" "$SHOTS/sheets" 320x180
	local name
	for name in "$@"; do
		mv "$SHOTS/sheets/$name.webp" "$folder/"
	done
	import
	compress_pictures "$folder"
	import
}

[ $# -gt 0 ] || usage
task=$1
shift
case $task in
	mesh) printf '%s\n' "$@" | xargs -P 3 -I{} "$GODOT_BINARY" --headless --path . -s res://tools/build_sculptures.gd -- {} 2>&1 | grep -E "built|ERROR: [^0-9]|SCRIPT" -A2 ;;
	bake) bake "" "$@" ;;
	draft) bake draft "$@" ;;
	dress) dress "$@" ;;
	sheets) bake_sheets "$@" ;;
	stone) "$GODOT_BINARY" --headless --path . -s res://tools/build_stonework.gd -- "$@" 2>&1 | grep -E "built|ERROR: [^0-9]|SCRIPT" -A2 ;;
	import) import ;;
	run)
		folder=$1
		shift
		render "res://tools/capture/capture_run.tscn --fixed-fps 30 -- $*" "$SHOTS/$folder" 1600x720
		;;
	line) render "res://tools/capture/capture_lineup.tscn -- $*" "$SHOTS/line" 1600x720 ;;
	*) usage ;;
esac
