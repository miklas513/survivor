#!/usr/bin/env bash
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

STRINGS='"([^"\\]|\\.)*"'

found=$(git ls-files '*.gd' | while read -r file; do
	sed -E "s/$STRINGS//g" "$file" | grep -n '#' | sed "s|^|$file:|"
done)

if [ -n "$found" ]; then
	echo "Comments are not allowed, use names that explain the code:"
	echo "$found"
	exit 1
fi
echo "No comments found"
