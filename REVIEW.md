# Review guide
Report Important findings first, with file:line evidence. Tag each Important / Nit / Pre-existing. Max 3 nits. Start with a count, and say plainly if there's nothing to fix.

## What failure looks like here
- **Mac stuck unable to sleep:** any exit path (timer, guard, quit, crash, relaunch) leaves `pmset disablesleep` at 1.
- **Sudo rule widened:** the sudoers rule, or any `sudo` call, allows more than the two exact `pmset -a disablesleep 0|1` commands.
- **Mac left unlocked:** "Screen off now" turns the display off without locking.
- **Guard silently off:** the heat or battery guard stops being checked during a session (timer not firing, wrong comparison).

## Skip
- generated files, lockfiles, vendored code
- `.build/`, `build/`
