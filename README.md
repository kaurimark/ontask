# OnTask

A macOS menu bar timer that asks one question every 45 to 60 minutes: **"Is this the task on the list?"**

It interrupts hyperfocus on the wrong task. If the answer is no, switch back. No blame.

## Use

| Key | Action |
| --- | --- |
| `⌃⌘T` | Open the picker (again: close it) |
| `↩` | Start with the shown minutes (default is preselected) |
| digits | Type other minutes |
| `←` `→` | Presets: 25, 45, 50, 60 |
| `↑` `↓` | ±5 minutes |
| `S` | Stop the running session |
| `esc` | Close |

So: `⌃⌘T` `↩` starts the default session. `⌃⌘T` `S` stops it.

At the end: an optional ding (system "Glass" sound) and the question panel. The panel does not take focus, so typing in another app cannot restart it. Press `⌃⌘T` or click it to answer.

The menu bar shows minutes left. Click it for today's count, the last 7 days, and settings (default minutes, ding, open at login).

A session counts when it runs to the end. A stopped session does not count.

## Build

Needs Xcode 26.

```sh
scripts/build.sh install
```

## Files

- `Sources/OnTask/App.swift`: app entry, menu bar label, hotkey setup.
- `Sources/OnTask/Model.swift`: timer, settings, history.
- `Sources/OnTask/HotKey.swift`: global hotkey (Carbon, no permissions).
- `Sources/OnTask/Panel.swift`: floating picker window and its keys.
- `Sources/OnTask/PickerView.swift`: picker UI, glass helper.
- `Sources/OnTask/MenuView.swift`: menu bar dropdown.
- `Sources/OnTask/Allo.swift`: the Allo font and its roundness setting.
- `Resources/`: font file and its license, copied into the app.

## Notes

- `⌃⌘T` is also Finder's "Add to Sidebar". OnTask's global hotkey wins over it.
- The ding is the macOS system sound. TomatoBar's sounds are not reused: TomatoBar's code is MIT, but its sounds are licensed separately from a third party.
- The font is [Allo](https://allo.joshpuckett.me/) by Josh Puckett, variable, semi-round (roundness 60). License: SIL Open Font License 1.1, in `Resources/OFL.txt`. The menu bar label keeps the system font.
