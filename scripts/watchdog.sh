#!/bin/sh
# Run every minute by a LaunchAgent. If lid-close sleep is disabled but Awake
# isn't running (crash, force quit), turn normal sleep back on.
if /usr/bin/pmset -g | /usr/bin/grep -Eq '^[[:space:]]*SleepDisabled[[:space:]]+1'; then
    /usr/bin/pgrep -xq Awake || /usr/bin/sudo -n /usr/bin/pmset -a disablesleep 0
fi
