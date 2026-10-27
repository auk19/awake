#!/bin/sh
# Run the test suite. With only the Command Line Tools installed (no Xcode),
# SwiftPM can't find the Testing framework on its own, so point it there.
set -eu
cd "$(dirname "$0")/.."

CLT=/Library/Developer/CommandLineTools
if [ "$(xcode-select -p 2>/dev/null)" = "$CLT" ]; then
    D="$CLT/Library/Developer"
    set -- -Xswiftc -F -Xswiftc "$D/Frameworks" \
        -Xlinker -F -Xlinker "$D/Frameworks" \
        -Xlinker -rpath -Xlinker "$D/Frameworks" \
        -Xlinker -rpath -Xlinker "$D/usr/lib" "$@"
fi
exec swift test "$@"
