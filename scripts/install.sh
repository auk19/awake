#!/bin/sh
# Build Awake, install it to ~/Applications, set up the crash watchdog and launch it.
set -eu
cd "$(dirname "$0")/.."

LABEL=com.anujketkar.awake.watchdog
SUPPORT="$HOME/Library/Application Support/Awake"
AGENT="$HOME/Library/LaunchAgents/$LABEL.plist"

scripts/build.sh

pkill -x Awake 2>/dev/null || true
mkdir -p "$HOME/Applications"
rm -rf "$HOME/Applications/Awake.app"
cp -R build/Awake.app "$HOME/Applications/Awake.app"

mkdir -p "$SUPPORT" "$HOME/Library/LaunchAgents"
cp scripts/watchdog.sh "$SUPPORT/watchdog.sh"
chmod 755 "$SUPPORT/watchdog.sh"

cat > "$AGENT" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>$LABEL</string>
    <key>ProgramArguments</key>
    <array>
        <string>/bin/sh</string>
        <string>$SUPPORT/watchdog.sh</string>
    </array>
    <key>StartInterval</key>
    <integer>60</integer>
    <key>RunAtLoad</key>
    <true/>
</dict>
</plist>
PLIST

launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$AGENT"

open "$HOME/Applications/Awake.app"
echo "Installed Awake to ~/Applications and started the watchdog."

if [ ! -f /etc/sudoers.d/awake ]; then
    echo "Next: run the one-time setup:  sudo scripts/setup-sudoers.sh"
fi
