#!/bin/sh
# Remove Awake, its watchdog and settings. Restores normal sleep first.
set -eu

LABEL=com.anujketkar.awake.watchdog

/usr/bin/sudo -n /usr/bin/pmset -a disablesleep 0 2>/dev/null || true
pkill -x Awake 2>/dev/null || true
launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
rm -f "$HOME/Library/LaunchAgents/$LABEL.plist"
rm -rf "$HOME/Library/Application Support/Awake" "$HOME/Applications/Awake.app"
defaults delete com.anujketkar.awake 2>/dev/null || true

echo "Removed Awake. To also remove the password-free pmset rule:"
echo "  sudo $(cd "$(dirname "$0")" && pwd)/setup-sudoers.sh --remove"
