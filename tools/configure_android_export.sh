#!/usr/bin/env bash
set -euo pipefail

SETTINGS_DIR="$HOME/.config/godot"
KEYSTORE="$HOME/survivor-test.keystore"
KEY_ALIAS=survivortest
KEY_PASSWORD=$(openssl rand -hex 16)
echo "::add-mask::$KEY_PASSWORD"

"$JAVA_HOME/bin/keytool" -genkeypair -keyalg RSA -keysize 2048 -validity 10000 \
	-alias "$KEY_ALIAS" -dname "CN=Project Survivor Test" \
	-keystore "$KEYSTORE" -storepass "$KEY_PASSWORD" -keypass "$KEY_PASSWORD"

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
