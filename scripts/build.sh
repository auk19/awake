#!/bin/sh
# Compile Awake and package it as build/Awake.app (ad-hoc signed, for this Mac only).
set -eu
cd "$(dirname "$0")/.."

swift build -c release

APP=build/Awake.app
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
cp .build/release/Awake "$APP/Contents/MacOS/Awake"
cp Resources/Info.plist "$APP/Contents/Info.plist"
codesign --force --sign - "$APP"

echo "Built $APP"
