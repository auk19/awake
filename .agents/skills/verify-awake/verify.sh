#!/bin/sh
# Check that Awake is installed and set up correctly, then print the live sleep, lid and display state.
# Exits non-zero if a setup check fails; the state lines are informational.
# Usage:  verify.sh            setup checks + state
#         verify.sh --state    state only (fast, for readings during a session)
set -eu
cd "$(dirname "$0")/../../.."

fail=0
check() {
    if eval "$2" >/dev/null 2>&1; then echo "ok    $1"; else echo "FAIL  $1"; fail=1; fi
}

if [ "${1:-}" != "--state" ]; then
check "tests pass" "scripts/test.sh"
check "app installed" "test -x \"$HOME/Applications/Awake.app/Contents/MacOS/Awake\""
check "app running" "pgrep -x Awake"
check "watchdog loaded" "launchctl print gui/$(id -u)/com.anujketkar.awake.watchdog"
check "watchdog script current" \
    "cmp scripts/watchdog.sh \"$HOME/Library/Application Support/Awake/watchdog.sh\""
check "sudo allows disablesleep 0" "sudo -n -l /usr/bin/pmset -a disablesleep 0"
check "sudo allows disablesleep 1" "sudo -n -l /usr/bin/pmset -a disablesleep 1"
# `sudo -l <cmd>` also says yes for admins' password-protected (ALL) ALL, so check the NOPASSWD lines themselves.
check "password-free pmset is only those two" \
    "test \"\$(sudo -n -l | grep NOPASSWD | grep pmset | sed 's/^ *//')\" = \
'(root) NOPASSWD: /usr/bin/pmset -a disablesleep 0, /usr/bin/pmset -a disablesleep 1'"
echo
fi

echo "--- state at $(date '+%H:%M:%S')"
/usr/bin/pmset -g | grep SleepDisabled || echo " SleepDisabled (not listed)"
ioreg -r -k AppleClamshellState -d 1 | grep '"AppleClamshellState"' || echo " no lid"

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
cat > "$TMP/display.swift" <<'EOF'
import CoreGraphics
var ids = [CGDirectDisplayID](repeating: 0, count: 16)
var count: UInt32 = 0
CGGetOnlineDisplayList(16, &ids, &count)
for id in ids.prefix(Int(count)) {
    print(" display \(id) builtin=\(CGDisplayIsBuiltin(id) != 0) asleep=\(CGDisplayIsAsleep(id) != 0)")
}
EOF
(cd "$TMP" && swift display.swift 2>/dev/null) || echo " display state unavailable"
/usr/bin/pmset -g log | grep -E "Display is turned (on|off)|Entering Sleep" | tail -4 | cut -c1-110

exit "$fail"
