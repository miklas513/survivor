#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

KEY_FOLDER="$HOME/survivor-android-key"
KEYSTORE_SECRET=ANDROID_KEYSTORE_BASE64
PASSWORD_SECRET=ANDROID_KEYSTORE_PASSWORD

secrets=$(gh secret list --json name --jq '.[].name')
if grep -qx "$KEYSTORE_SECRET" <<<"$secrets"; then
	echo "GitHub already has a signing key. Replacing it would block updates for every player." >&2
	exit 1
fi

if [ -e "$KEY_FOLDER/survivor.keystore" ]; then
	echo "Using the key that is already in $KEY_FOLDER"
else
	tools/create_android_keystore.sh "$KEY_FOLDER" "Project Survivor"
fi

gh secret set "$PASSWORD_SECRET" <"$KEY_FOLDER/password.txt"
base64 -w 0 "$KEY_FOLDER/survivor.keystore" | gh secret set "$KEYSTORE_SECRET"

echo "Done. GitHub now signs every Android build with this key."
echo "Back up this folder in a safe place and never share it: $KEY_FOLDER"
echo "Without it, no update can ever be installed over an older version."
