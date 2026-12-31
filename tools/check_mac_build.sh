#!/usr/bin/env bash
set -euo pipefail

ARCHIVE=$1
WORK_DIR=$(mktemp -d)
trap 'rm -rf "$WORK_DIR"' EXIT

ditto -x -k "$ARCHIVE" "$WORK_DIR"
APP=$(find "$WORK_DIR" -maxdepth 1 -name '*.app')
GAME=$(find "$APP/Contents/MacOS" -type f)

codesign --verify --deep --strict --verbose=2 "$APP"
lipo "$GAME" -verify_arch x86_64 arm64

exit_code=0
"$GAME" --headless --fixed-fps 60 --quit-after 600 >"$WORK_DIR/game.log" 2>&1 || exit_code=$?
cat "$WORK_DIR/game.log"
if [ "$exit_code" -ne 0 ] || grep -q 'ERROR' "$WORK_DIR/game.log"; then
	echo "The Mac build does not start cleanly (exit $exit_code)" >&2
	exit 1
fi
echo "The Mac build starts"
