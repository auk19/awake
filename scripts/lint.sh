#!/bin/sh
# Format check (swift-format) and lint, including complexity limits (SwiftLint).
set -eu
cd "$(dirname "$0")/.."
swift format lint --strict --recursive Sources Tests Package.swift

# Without Xcode, SwiftLint can't find SourceKit unless pointed at the Command Line Tools.
CLT=/Library/Developer/CommandLineTools
if [ "$(xcode-select -p 2>/dev/null)" = "$CLT" ]; then
    export TOOLCHAIN_DIR="$CLT"
fi
swiftlint lint --strict --quiet
