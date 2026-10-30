# Awake
macOS menu-bar app that keeps the Mac awake (even lid closed) for a set time, with heat and battery guards.

## Commands
- install (build + copy to ~/Applications + watchdog): `scripts/install.sh`
- one-time privilege setup (human runs it): `sudo scripts/setup-sudoers.sh`
- build: `swift build` (app bundle: `scripts/build.sh` → `build/Awake.app`)
- test: `scripts/test.sh` (wraps `swift test`; adds framework paths when only Command Line Tools are installed)
- format: `swift format --in-place --recursive Sources Tests Package.swift`
- lint (swift-format + SwiftLint): `scripts/lint.sh` (needs `brew install swiftlint`)
- run locally: `scripts/build.sh && open build/Awake.app`
- git hooks (once per clone): `scripts/install-hooks.sh`

## Architecture
- `Sources/Awake/Awake.swift`: SwiftUI `MenuBarExtra` UI only; no logic.
- `AwakeController.swift`: all state and rules (timer, heat/battery guards, notifications). `@MainActor`.
- `SleepControl.swift`: the only code that runs `sudo`/`pmset`. Only `pmset -a disablesleep 0|1` is allowed password-free.
- `Battery.swift`: IOKit power-source reading.
- `Lid.swift`: lid and external-display state; `LidWatcher` decides when a lid close should turn the display off.
- `scripts/`: packaging, sudoers setup, LaunchAgent watchdog that restores sleep if the app dies.
- Decisions: `docs/decisions/`.

## Conventions
- Every way a session ends must restore sleep (`disablesleep 0`): timer, guards, quit, next launch, watchdog.
- Never widen the sudoers rule beyond the two exact `pmset disablesleep` commands.
- Shell scripts are POSIX `sh`, `set -eu`.

## Non-goals
- App Store / notarized distribution, Intel Macs, exact temperature readings (private SMC APIs).

## Workflow
- Use the feature-loop skill for features. Evidence before claims: show real command output.
- Before a PR: full test suite, the verification skill (.agents/skills/verify-*), and a fresh-context review. Max 2 review rounds, then rethink the approach.
- When reviewing, follow REVIEW.md.
- Fix repeated mistakes with a test, type or lint rule first; prose last.
- Never commit secrets. .env holds sandbox keys only.
- Don't edit CI, CODEOWNERS, REVIEW.md or AGENTS.md to make a check pass.
