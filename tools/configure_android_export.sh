#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

SETTINGS_DIR="$HOME/.config/godot"
KEY_FOLDER="$HOME/survivor-key"
KEYSTORE="$KEY_FOLDER/survivor.keystore"
KEY_ALIAS=survivor

if [ -n "${ANDROID_KEYSTORE_BASE64:-}" ]; then
	umask 077
	mkdir -p "$KEY_FOLDER"
	base64 --decode <<<"$ANDROID_KEYSTORE_BASE64" >"$KEYSTORE"
	KEY_PASSWORD=$ANDROID_KEYSTORE_PASSWORD
elif [[ "$GITHUB_REF" == refs/tags/* ]]; then
	echo "::error::A release needs the permanent signing key. Run tools/setup_android_signing.sh once."
	exit 1
else
	echo "::warning::No permanent signing key, this build cannot update an installed game. Run tools/setup_android_signing.sh once."
	tools/create_android_keystore.sh "$KEY_FOLDER" "Project Survivor Test"
	KEY_PASSWORD=$(cat "$KEY_FOLDER/password.txt")
fi
echo "::add-mask::$KEY_PASSWORD"
KEY_PASSWORD="$KEY_PASSWORD" "$JAVA_HOME/bin/keytool" -list -keystore "$KEYSTORE" \
	-alias "$KEY_ALIAS" -storepass:env KEY_PASSWORD

mkdir -p "$SETTINGS_DIR"
cat >"$SETTINGS_DIR/editor_settings-4.7.tres" <<SETTINGS
[gd_resource type="EditorSettings" format=3]

[resource]
export/android/java_sdk_path = "$JAVA_HOME"
export/android/android_sdk_path = "$ANDROID_HOME"
SETTINGS

{
	echo "GODOT_ANDROID_KEYSTORE_RELEASE_PATH=$KEYSTORE"
	echo "GODOT_ANDROID_KEYSTORE_RELEASE_USER=$KEY_ALIAS"
	echo "GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=$KEY_PASSWORD"
} >>"$GITHUB_ENV"
