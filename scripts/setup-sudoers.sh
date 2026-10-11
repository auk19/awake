#!/bin/sh
# One-time setup: let your user run exactly these two commands without a password:
#   /usr/bin/pmset -a disablesleep 1
#   /usr/bin/pmset -a disablesleep 0
# Awake needs this so the heat, battery and timer guards can restore sleep while you're away.
#
# Usage:  sudo scripts/setup-sudoers.sh            install the rule
#         sudo scripts/setup-sudoers.sh --remove   remove it
set -eu

RULE_FILE=/etc/sudoers.d/awake

if [ "$(id -u)" -ne 0 ]; then
    echo "Run this with sudo: sudo $0 $*" >&2
    exit 1
fi

if [ "${1:-}" = "--remove" ]; then
    rm -f "$RULE_FILE"
    echo "Removed $RULE_FILE"
    exit 0
fi

USER_NAME="${SUDO_USER:-}"
if [ -z "$USER_NAME" ] || [ "$USER_NAME" = "root" ]; then
    echo "Run this through sudo from your own account, not as root directly." >&2
    exit 1
fi

TMP=$(mktemp)
trap 'rm -f "$TMP"' EXIT
printf '%s ALL=(root) NOPASSWD: /usr/bin/pmset -a disablesleep 0, /usr/bin/pmset -a disablesleep 1\n' "$USER_NAME" > "$TMP"

# Never install a rule visudo doesn't accept; a broken sudoers file can lock you out of sudo.
visudo -cf "$TMP"
install -m 0440 -o root -g wheel "$TMP" "$RULE_FILE"

echo "Installed $RULE_FILE for $USER_NAME"
