# 0002: The 10-second tick keeps running while the menu is open and the Mac is idle

## Context
Every rule that can end a session (heat guard, battery guard, session timer) and the lid display-off check run
from one 10-second `Timer`. It was created with `Timer.scheduledTimer`, which only fires in the run loop's default
mode. While the menu-bar menu is open the run loop is in event-tracking mode, so nothing was checked until the
menu closed: REVIEW.md's "Guard silently off". Awake is also an agent app (`LSUIElement`) with no windows, which
macOS may App Nap, stretching the timer once the display is off.

## Decision
Acceptance criteria, confirmed by the owner:
1. The tick fires every ~10 s whether or not the menu is open, so guards, the timer and the lid check keep working.
2. While a session runs, Awake holds a `ProcessInfo` activity (`.userInitiatedAllowingIdleSystemSleep`) so App Nap
   doesn't throttle it. It doesn't keep the display on or block idle sleep; `pmset disablesleep` still owns sleep.
   It is released when the session ends.
3. Every session end path still restores sleep, and the sudoers rule is unchanged.

The timer is scheduled in the run loop's `.common` modes by `Ticker`, the one place that creates it.

## Consequences
- The tick also fires during other run-loop modes (e.g. modal panels), which is what a safety check wants.
- Outside a session Awake can still be App Napped; that only delays noticing heat or battery changes for display.
