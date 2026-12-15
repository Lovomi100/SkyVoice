#!/bin/bash
set -eu
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
app="$tmp/SkyVoice.app"
mkdir -p "$app/Contents/MacOS"
cp -X Info.plist "$app/Contents/"
swiftc -target arm64-apple-macosx26.0 -swift-version 5 -O -module-cache-path "$tmp/cache" main.swift -o "$app/Contents/MacOS/SkyVoice"
codesign -fs - "$app"
codesign --verify --strict "$app"
ditto -c -k --norsrc --noextattr --keepParent "$app" SkyVoice-1.1-macOS-arm64.zip
