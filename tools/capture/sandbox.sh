#!/usr/bin/env bash
# Renders a scene in the sandbox machine, never on the PC. Usage: sandbox.sh <project> <scene and arguments> <output folder> [size]
set -uo pipefail
PROJECT=$1 SCENE=$2 OUT=$3 SIZE=${4:-1280x720}
export WSL_UTF8=1 MSYS_NO_PATHCONV=1
NAME=game_$(basename "$PROJECT" | tr -c 'a-zA-Z0-9\n' _)
MARK="$PROJECT/.godot/sent_to_sandbox"
vm() { wsl.exe -d survivor-sandbox --cd /home/agent -- "$@"; }
mkdir -p "$OUT" "$PROJECT/.godot"
NEWER=()
if [ -f "$MARK" ] && [ "$(vm bash -c "[ -f $NAME/project.godot ] && echo yes" | tr -d '\r')" = yes ]; then NEWER=(--newer="$(cygpath -u "$MARK")"); fi
touch "$MARK.new"
tar -C "$PROJECT" "${NEWER[@]}" --exclude=./.git --exclude=./.godot --exclude=./out --exclude=./addons/sentry/bin/windows --exclude=./addons/sentry/bin/macos --exclude=./addons/sentry/bin/android -cf - . 2>/dev/null |
	vm bash -c "mkdir -p $NAME/.godot; tar -C $NAME -xf - 2>/dev/null; rm -rf $NAME/out; mkdir -p $NAME/out" && mv "$MARK.new" "$MARK"
vm bash -c "cd $NAME && timeout 240 godot --headless --path . --import 2>&1 | grep -A3 ERROR | head -12
HOME=/home/agent/home_$NAME; mkdir -p \$HOME; export HOME
exec 9>/tmp/render_slot_$(( $(date +%s%N) / 1000 % 2 )); flock -w 400 9
timeout ${LIMIT:-110} xvfb-run -a -s '-screen 0 ${SIZE}x24' godot --path . --resolution $SIZE --audio-driver Dummy $SCENE 2>&1 | grep -vE '^$|XDG_RUNTIME' | head -60"
vm bash -c "cd $NAME/out && tar -cf - ." | tar -C "$OUT" -xf -
ls "$OUT"
