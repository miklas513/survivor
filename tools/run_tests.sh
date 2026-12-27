#!/usr/bin/env bash
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

TEST_TIMEOUT_SECONDS=60
IMPORT_TIMEOUT_SECONDS=180
MAX_FRAMES=300
PARALLEL_TESTS=${PARALLEL_TESTS:-4}

find_godot() {
	if [ -n "${GODOT:-}" ]; then
		echo "$GODOT"
	elif command -v godot >/dev/null; then
		command -v godot
	else
		local app_data=${LOCALAPPDATA:-}
		compgen -G "${app_data//\\//}/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_*/*console*.exe" | head -1
	fi
}

run_with_time_limit() {
	local seconds=$1
	shift
	if command -v timeout >/dev/null; then
		timeout "$seconds" "$@"
	else
		"$@"
	fi
}

run_godot() {
	local name=$1 seconds=$2
	shift 2
	mkdir -p "$WORK_DIR/$name"
	APPDATA="$WORK_DIR/$name" HOME="$WORK_DIR/$name" \
		run_with_time_limit "$seconds" "$GODOT_BINARY" --headless --path . "$@" >"$WORK_DIR/$name.log" 2>&1
}

report() {
	local name=$1 exit_code=$2 success_pattern=$3
	local log="$WORK_DIR/$name.log"
	if [ "$exit_code" -eq 0 ] && grep -q "$success_pattern" "$log" && ! grep -qE 'ERROR|FAILED' "$log"; then
		echo "PASS $name"
		return 0
	fi
	echo "FAIL $name (exit $exit_code)"
	grep -E 'ERROR|FAILED' -A2 "$log" | head -8
	return 1
}

run_test_scene() {
	run_godot "$1" "$TEST_TIMEOUT_SECONDS" --fixed-fps 60 --quit-after "$MAX_FRAMES" "res://tests/$1.tscn"
	report "$1" $? 'TEST_.* OK'
}

GODOT_BINARY=$(find_godot)
if [ -z "$GODOT_BINARY" ]; then
	echo "Godot not found. Set GODOT to the path of the Godot executable." >&2
	exit 1
fi

WORK_DIR=$(mktemp -d)
trap 'rm -rf "$WORK_DIR"' EXIT
export GODOT_BINARY WORK_DIR TEST_TIMEOUT_SECONDS MAX_FRAMES
export -f run_with_time_limit run_godot report run_test_scene

run_godot import "$IMPORT_TIMEOUT_SECONDS" --import
report import $? '' || exit 1

run_godot main_scene "$TEST_TIMEOUT_SECONDS" --fixed-fps 60 --quit-after "$MAX_FRAMES"
report main_scene $? '' || exit 1

for scene in tests/*.tscn; do basename "$scene" .tscn; done |
	xargs -P "$PARALLEL_TESTS" -I{} bash -c 'run_test_scene {}'
