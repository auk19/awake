---
name: verify-awake
description: Verify Awake end to end on this Mac - setup checks, plus the live sleep, lid and display state during a real session. Use before a PR and whenever a change touches sleep, guards, the lid or the display.
---

# Verify Awake

Unit tests can't close a lid or show whether the screen is lit, so verification is a script plus a short
human-in-the-loop session.

## 1. Install the build under test
`scripts/install.sh` restarts Awake, which restores sleep. If the lid is closed and the user is connected
remotely, that sleeps the Mac and drops them: check `pmset -g | grep SleepDisabled` and the lid first.

## 2. Setup checks
Run `.agents/skills/verify-awake/verify.sh` and include its output. Every line must say `ok`.

## 3. Session checks (the human does the physical steps)
Ask the human to start a session from the menu bar, then run `verify.sh --state` at each point:

| When | Expect |
|---|---|
| Session running, lid open | `SleepDisabled 1`, `AppleClamshellState = No`, built-in `asleep=false` |
| ~15 s after closing the lid (user on Remote Control) | `SleepDisabled 1`, `AppleClamshellState = Yes`, built-in `asleep=true`, a recent "Display is turned off" and no "Entering Sleep" after it |
| After the timer ends or Stop | `SleepDisabled 0` |

To rule out the display-sleep idle timer as the cause of "turned off", check `pmset -g assertions` for a
`PreventUserIdleDisplaySleep` holder (e.g. coreaudiod), or close the lid well inside the `displaysleep` minutes.

With an external display connected, closing the lid must leave the displays on. Unplugging it with the lid
still closed must then turn the built-in off within ~10 s.
