# Awake

A small macOS menu-bar app that keeps your Mac awake, even with the lid closed, for a set time. It turns sleep back on automatically if the Mac gets too hot or the battery runs low.

Built for keeping Claude Code Remote Control sessions reachable from a phone.

## Features

- **Timer:** stay awake for 30 minutes, 1, 2, 4 or 8 hours, or until you stop it.
- **Heat guard:** reads the macOS thermal state (Cool → Warm → Hot → Critical) and restores sleep when it reaches your limit. Default: Hot ("Serious").
- **Battery guard:** restores sleep when on battery below a set percentage. Default: 20%.
- **Display off with the lid closed:** keeping the Mac awake also keeps the screen lit after you close the lid, so Awake turns the display off when the lid closes (unless an external display is connected). Your screen lock setting still applies.
- **Safe exits:** quitting restores sleep. A watchdog runs every minute and restores sleep if Awake crashes or is force-quit. Launching Awake also restores sleep if a previous run left it off.
- Sends a notification whenever a guard or the timer ends a session.

## Requirements

- macOS 14 or later
- Xcode command-line tools (`swift`)

## Install

```bash
scripts/install.sh
```

This builds the app, copies it to `~/Applications/Awake.app`, installs the watchdog LaunchAgent and opens Awake.

Then run the one-time setup, which asks for your password:

```bash
sudo scripts/setup-sudoers.sh
```

## How it works

Awake uses `pmset -a disablesleep 1`, the same setting as running it by hand, to stop sleep with the lid closed, and `pmset -a disablesleep 0` to restore it.

Changing that setting needs root. The setup script adds `/etc/sudoers.d/awake`, which lets your user run **only** those two exact commands without a password. That way the guards can restore sleep when nobody is there to type a password. Be aware that any program running as you can also use those two commands.

## Safety

- Don't put the Mac in a bag or sleeve while Awake is on. It can't cool properly with the lid closed in a tight space.
- The heat guard uses macOS's coarse thermal levels, not exact temperatures. It's a safety net, not a guarantee.

## Uninstall

```bash
scripts/uninstall.sh
sudo scripts/setup-sudoers.sh --remove
```

## Development

```bash
scripts/install-hooks.sh   # once per clone: pre-commit format + secret check
scripts/build.sh           # builds build/Awake.app
scripts/test.sh            # runs the tests
scripts/lint.sh            # format check
```

See [AGENTS.md](AGENTS.md) for the full command list and conventions.
