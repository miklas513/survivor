#!/usr/bin/env bash
set -euo pipefail

INSTALL_DIR="$HOME/godot"
RELEASE_URL="https://github.com/godotengine/godot/releases/download/$VERSION-stable"
EDITOR_NAME="Godot_v$VERSION-stable_linux.x86_64"
TEMPLATES_NAME="Godot_v$VERSION-stable_export_templates.tpz"
TEMPLATES_DIR="$HOME/.local/share/godot/export_templates/$VERSION.stable"

download_verified() {
	curl --fail --silent --show-error --location --retry 3 --remote-name "$RELEASE_URL/$1"
	curl --fail --silent --show-error --location --retry 3 "$RELEASE_URL/SHA512-SUMS.txt" |
		grep "  $1\$" | sha512sum --check
}

mkdir -p "$INSTALL_DIR"
cd "$(mktemp -d)"

if [ ! -x "$INSTALL_DIR/godot" ]; then
	download_verified "$EDITOR_NAME.zip"
	unzip -q "$EDITOR_NAME.zip"
	mv "$EDITOR_NAME" "$INSTALL_DIR/godot"
fi

if [ "$WITH_TEMPLATES" = true ]; then
	if [ ! -d "$INSTALL_DIR/templates" ]; then
		download_verified "$TEMPLATES_NAME"
		unzip -q "$TEMPLATES_NAME" 'templates/version.txt' 'templates/linux_release.x86_64' \
			'templates/windows_release_x86_64*' 'templates/android_*.apk' 'templates/android_source.zip' \
			'templates/macos.zip'
		mv templates "$INSTALL_DIR/templates"
	fi
	mkdir -p "$(dirname "$TEMPLATES_DIR")"
	ln -sfn "$INSTALL_DIR/templates" "$TEMPLATES_DIR"
fi

echo "GODOT=$INSTALL_DIR/godot" >>"$GITHUB_ENV"
echo "$INSTALL_DIR" >>"$GITHUB_PATH"
