#!/usr/bin/env bash
set -euo pipefail

FOLDER=$1
OWNER=$2
KEY_ALIAS=survivor
VALID_DAYS=10000

if [ -e "$FOLDER" ]; then
	echo "$FOLDER already exists, a key is never replaced" >&2
	exit 1
fi

umask 077
UNFINISHED="$FOLDER.unfinished"
rm -rf "$UNFINISHED"
mkdir -p "$UNFINISHED"
trap 'rm -rf "$UNFINISHED"' EXIT

(
	cd "$UNFINISHED"
	KEY_PASSWORD=$(openssl rand -hex 24 | tr -d '\r\n')
	export KEY_PASSWORD
	MSYS_NO_PATHCONV=1 openssl req -x509 -newkey rsa:4096 -sha256 -days "$VALID_DAYS" -subj "/CN=$OWNER" \
		-passout env:KEY_PASSWORD -keyout key.pem -out certificate.pem 2>/dev/null
	openssl pkcs12 -export -name "$KEY_ALIAS" -inkey key.pem -in certificate.pem \
		-passin env:KEY_PASSWORD -passout env:KEY_PASSWORD -out survivor.keystore
	printf '%s' "$KEY_PASSWORD" >password.txt
	rm key.pem certificate.pem
)
mv "$UNFINISHED" "$FOLDER"
