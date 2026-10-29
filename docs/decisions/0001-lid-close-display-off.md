# 0001: Turn the display off when the lid closes, and leave locking to macOS

## Context
With `pmset -a disablesleep 1`, closing the lid no longer sleeps the Mac, and it no longer turns the built-in
display off either. The display stays lit, using battery, until the display-sleep idle timer runs out; anything
holding a display-sleep assertion (audio playback, for one) keeps it lit indefinitely. Measured on 2026-10-28:
lid closed, `CGDisplayIsAsleep` false; after `pmset displaysleepnow`, true, with the session still reachable over
Remote Control.

## Options
1. Leave it to the idle timer. No code, but the screen can stay on for the whole session.
2. Run `pmset displaysleepnow` when the lid closes during a session, and let the user's "require password after
   display is turned off" setting decide when the screen locks.
3. As 2, but also lock the screen immediately. macOS has no supported public command for that; it would mean a
   private API or scripting the lock shortcut.

## Decision
Option 2. Awake checks the lid on its existing 10-second tick and runs `pmset displaysleepnow` (no root, so the
sudoers rule is unchanged) on the edge where the display becomes unseen: the lid closes with no external
display, or the last external display is unplugged while the lid is already closed. It does nothing when no
session is running, or while an external display is connected (clamshell use with a monitor).

The screen locks on the user's own delay, the same as a normal lid close that sleeps the Mac. The owner chose
this over locking immediately.

## Consequences
- The display goes off up to ~10 seconds after it becomes unseen (lid close, or unplugging the last monitor).
- With a lock delay set (5 minutes on the owner's Mac), someone who opens the lid within that delay gets an
  unlocked Mac. This is the "Mac left unlocked" failure mode in REVIEW.md, accepted here because it matches
  macOS's own lid-close behaviour.
- Waking the display with the lid shut (e.g. a Bluetooth keyboard) is not undone, because only the edge counts.
- Sidecar, AirPlay and virtual displays count as external, so with one connected the built-in stays on.
