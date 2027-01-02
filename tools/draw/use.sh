#!/usr/bin/env bash
# Switches a scene from its 3D model to a drawn one. Usage: use.sh <scene file> <old model name> <new path below assets/drawn without .res>
cd "$(dirname "$0")/../.." || exit 1
sed -i "s#res://assets/models/$2\.res#res://assets/drawn/$3.res#; /^material_override = /d" "$1"
grep -oE '^\[ext_resource type="Material".* id="[^"]*"' "$1" | sed 's/.*id="//; s/"//' | while read -r id; do grep -q "ExtResource(\"$id\")" "$1" || sed -i "/^\[ext_resource type=\"Material\".* id=\"$id\"/d" "$1"; done
grep -n "assets/" "$1"
