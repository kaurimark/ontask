# AGENTS.md

OnTask: a personal macOS menu bar check-in timer. One person uses it. Read [README.md](README.md) first.

## Principles

- Keep it small. Question each feature. Delete before you add. No dependencies unless the system cannot do it.
- Simple over clever. Plain SwiftUI and AppKit. One file per concern.
- Edge cases are part of the design: sleep, quit during a session, midnight, hotkey taken, panel shown while the user types.
- Design: black, white, gray. Liquid Glass (`glassEffect`) on macOS 26, material before. No color accents.
- Keyboard first. Every action in the picker has a key.

## Build and check

```sh
scripts/build.sh            # build build/OnTask.app
scripts/build.sh install    # copy to /Applications and start
```

- Requires Xcode 26 (macOS 26 SDK). Runs on macOS 14 and later.
- No tests yet. After a change, build, install, and check by hand: `⌃⌘T`, `↩`, `S`, `esc`, and a 1-minute session that ends.
- Data lives in `UserDefaults` (`com.kaurimark.ontask`). Do not change the `history` key format (`yyyy-MM-dd` -> count) without a migration.

## Shipping

- Push and open a PR without asking. Merge when it builds and the hand check passes.
- Ask first before: signing with a paid Developer ID, notarizing, a release, any spend of money.

## Access

- Secrets, sign-ups, and account settings need the human. Hand them off as one paste-ready prompt.

## Writing

- Short sentences. One idea each. Active voice. Simple words.
