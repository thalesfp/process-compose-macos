#!/bin/bash
# Usage: notarize.sh <app or dmg>
# Needs NOTARY_KEY_PATH, NOTARY_KEY_ID and NOTARY_ISSUER_ID.
set -euo pipefail

target=$1
upload=$target
credentials=(--key "$NOTARY_KEY_PATH" --key-id "$NOTARY_KEY_ID" --issuer "$NOTARY_ISSUER_ID")
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

if [ -d "$target" ]; then
	upload="$work/$(basename "$target").zip"
	ditto -c -k --keepParent "$target" "$upload"
fi

xcrun notarytool submit "$upload" "${credentials[@]}" --wait --timeout 30m --output-format plist > "$work/result.plist" || true
id=$(plutil -extract id raw "$work/result.plist")
status=$(plutil -extract status raw "$work/result.plist")

if [ "$status" != "Accepted" ]; then
	echo "error: notarization of $target ended with status $status" >&2
	xcrun notarytool log "$id" "${credentials[@]}" >&2
	exit 1
fi

xcrun stapler staple "$target"
