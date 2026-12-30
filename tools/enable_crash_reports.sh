#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

ADDRESS=$1
BUILD_NUMBER=$2

if [ -z "$ADDRESS" ]; then
	echo "::warning::This build sends no crash reports. Set the repository variable SENTRY_DSN to the address of a Sentry project."
	exit 0
fi
if ! [[ "$ADDRESS" =~ ^https?://[A-Za-z0-9]+@[A-Za-z0-9.:-]+/[0-9]+$ ]]; then
	echo "::error::SENTRY_DSN is not a Sentry address like https://key@host/123"
	exit 1
fi

sed -i "s|^options/dsn=.*|options/dsn=\"$ADDRESS\"\noptions/release=\"survivor@$BUILD_NUMBER\"|" project.godot
grep -q "^options/dsn=\"$ADDRESS\"" project.godot
echo "Crash reports are on for build $BUILD_NUMBER"
