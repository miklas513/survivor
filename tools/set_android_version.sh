#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION_CODE=$1
REF=$2

sed -i "s|^version/code=.*|version/code=$VERSION_CODE|" export_presets.cfg
if [[ "$REF" == refs/tags/* ]]; then
	VERSION_NAME=${REF#refs/tags/v}
	if ! [[ "$VERSION_NAME" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
		echo "Release tags must look like v1.2.3, got: $REF" >&2
		exit 1
	fi
	sed -i "s|^version/name=.*|version/name=\"$VERSION_NAME\"|" export_presets.cfg
fi
grep '^version/' export_presets.cfg
