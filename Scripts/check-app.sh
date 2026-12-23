#!/bin/bash
# Usage: check-app.sh <app>
# Checks that the app is signed, loads only system libraries, and starts.
set -euo pipefail

app=$1
executable="$app/Contents/MacOS/$(plutil -extract CFBundleExecutable raw "$app/Contents/Info.plist")"

codesign --verify --deep --strict "$app"

if otool -L "$executable" | tail -n +2 | grep -vE '^[[:space:]]+(/usr/lib/|/System/)'; then
	echo "error: $executable loads libraries that macOS does not have" >&2
	exit 1
fi

# The temporary home has no saved settings, so the app reads PC_PORT_NUM and does not attach to a running stack.
home=$(mktemp -d)
trap 'rm -rf "$home"' EXIT
CFFIXED_USER_HOME="$home" PC_PORT_NUM=1 "$executable" &
pid=$!
sleep 8

if ! kill "$pid" 2>/dev/null; then
	echo "error: the app quit during startup" >&2
	exit 1
fi
wait "$pid" 2>/dev/null || true

echo "OK: $app starts"
