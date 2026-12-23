#!/bin/bash
# Usage: make-dmg.sh <app> <dmg>
set -euo pipefail

app=$1
dmg=$2
staging=$(mktemp -d)
trap 'rm -rf "$staging"' EXIT

ditto "$app" "$staging/$(basename "$app")"
ln -s /Applications "$staging/Applications"

rm -f "$dmg"
hdiutil create -quiet -volname "$(basename "$app" .app)" -srcfolder "$staging" -format UDZO "$dmg"
echo "built $dmg"
