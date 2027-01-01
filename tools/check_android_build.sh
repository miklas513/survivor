#!/usr/bin/env bash
set -euo pipefail

APK=$1
VERSION_CODE=$2
BUILD_TOOLS=$(find "$ANDROID_HOME/build-tools" -mindepth 1 -maxdepth 1 | sort -V | tail -1)

badging=$("$BUILD_TOOLS/aapt2" dump badging "$APK")
grep '^package:' <<<"$badging"
if ! grep -q "versionCode='$VERSION_CODE'" <<<"$badging"; then
	echo "The build does not have version code $VERSION_CODE" >&2
	exit 1
fi

key=$("$JAVA_HOME/bin/keytool" -exportcert -keystore "$GODOT_ANDROID_KEYSTORE_RELEASE_PATH" \
	-alias "$GODOT_ANDROID_KEYSTORE_RELEASE_USER" \
	-storepass:env GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD | sha256sum | cut -d' ' -f1)
signature=$("$BUILD_TOOLS/apksigner" verify --print-certs "$APK")
if ! grep -q "$key" <<<"$signature"; then
	echo "The build is not signed with the expected key $key" >&2
	echo "$signature" >&2
	exit 1
fi
echo "Signed with key $key"
