---
title: "Inspect and drive the running window"
description: "The ui commands have the running Transcriber draw its own window into a PNG, print its accessibility tree and focus, press keys, click and open a sidebar destination, for an agent that checks the real app. Off unless UI inspection is on."
trigger_phrases:
  - "inspect the running transcriber window"
  - "transcriber-cli ui"
  - "screenshot transcriber without screen recording"
  - "check focus in transcriber from the command line"
version: 1.0.0.0
---

# Inspect and drive the running window (transcriber-cli ui)

## 1. OVERVIEW

The ui commands have the running Transcriber draw its own window into a PNG, print its accessibility tree and focus, press keys, click and open a sidebar destination, for an agent that checks the real app. Off unless UI inspection is on.

An agent uses them to check a layout, a selection or a focus change in the installed app without macOS computer-use tools. The app does the drawing and the input itself, so no helper process needs Screen Recording or Accessibility and macOS shows no window picker for an unknown app.

---

## 2. HOW IT WORKS

`transcriber-cli ui` has seven commands: `snapshot --out <path.png>`, `tree`, `focus`, `key <combo>`, `click (--id <identifier> | --label <text> | --point x,y)`, `navigate <screen>` and `windows`. `snapshot`, `tree`, `focus`, `key` and `click` take `--window main|search|settings|key|front|#<number>`: `main` is the dashboard window, `search` the sheet on it, `settings` the Settings window while it is open, `key` the key window, `front` the frontmost visible window and `#<number>` a window number from `windows`. `snapshot` and `tree` default to `main`, the others to `key`. Every command takes `--json` for the JSON envelope instead of text, `--timeout <seconds>` (5 by default, at most 120) and `--app <bundle-id>` to ask one Transcriber, such as a dev lane, when more than one runs.

The command makes a folder only the user can read, named `transcriber-ui-` and a random id in the temporary folder, posts one request as the distributed notice `com.transcriber.uiInspection.request` for immediate delivery, the channel the dictionary and speaker commands already use, and waits for `reply.json` in that folder. The reply never travels in the notice, because every process of the user can read notices and a tree can name a meeting. The app writes the reply beside its final name and renames it without replacing a reply already there, so the first app to answer wins, and it drops a request whose reply path is not `reply.json` in a real `transcriber-ui-` folder. The command deletes the folder when it returns. No port is opened.

The app reads its switch once at launch: the environment variable `TRANSCRIBER_UI_INSPECTION=1` or the default `TranscriberUIInspection` set with `defaults write com.transcriber.app TranscriberUIInspection -bool true`. While it is off the app touches no window and, after half a second, answers `ui_inspection_disabled`, so a second Transcriber that has it on answers first. An app whose bundle id is not the `--app` value ignores the request.

`snapshot` draws the window's frame view, title bar and traffic lights included, with `cacheDisplay` at the window's backing scale and writes a PNG only to the path given. The path must end in `.png` and its folder must exist. The file is created readable by the user alone, an existing file or a link at the path is refused unless `--force` is given, and `--force` renames a private file over the path instead of writing through a link. It prints the path, the pixel size, the size in points with the scale, the window number and the window frame in screen points. It prints a warning on standard error first, because the picture can show real meetings. `tree` prints one line per accessibility element: role and subrole, label or title, value, `#identifier`, the frame in points from the window's top-left corner, which is the snapshot's corner, and the words `focused`, `selected` and `disabled`. A cell reports the identifier and label of its control. `focus` prints the window, whether it is key and whether the app is active, the AppKit responder, whether it is a field editor, whether AppKit draws a focus ring and the deepest focused element. AppKit draws a ring only for a responder whose ring type is not none and whose ring mask has an area, so a SwiftUI focus effect does not show there and a snapshot settles what the views draw. A snapshot can differ from the screen where a view draws with behind-window vibrancy or a Metal or video layer.

`key` posts a key down and a key up with the US key code, the characters and the modifiers of a combo such as `cmd+k`, `shift+cmd+f`, `esc` or `return`. `click --id` or `--label` finds the first element in the tree with that identifier, label or title and runs its press action, and an element without one gets a click at its center. `click --point` posts a left click at the point. `key`, `click` and `focus` default to the key window and fall back to the main window while Transcriber is inactive and has none. `key` and a mouse click bring Transcriber to the front, wait a quarter of a second and send nothing, failing with `ui_failed`, when the window is still not key, and otherwise reply a quarter of a second after the input, so a `focus` that follows reads the result. A press by identifier or label replies first and runs the press right after, so a press that opens an alert cannot make the command time out. `navigate` opens a sidebar destination as its row does: `time-turner`, `dictations`, `vidshots`, `insights`, `meetings`, `chat`, `people`, `dictionary`, `models`, `shortcuts`, `settings` or `about`. `models`, `shortcuts`, `settings` and `about` open the Settings window on their tab, Settings on the last one. `timeline` opens Meetings, where the activity feed lives.

A refused call exits 4 with `invalid_input`, an unknown window or element 3 with `not_found`, no answer within the timeout 9 with `app_unavailable`, an app with inspection off 10 with `ui_inspection_disabled` and any other failure 11 with `ui_failed`, each with the failure envelope.

---

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `transcriber-native/sources/transcriber-cli/ui-command.swift` | Handler | line 14: UICommand declares the seven commands and their spec entries |
| `transcriber-native/sources/transcriber-cli/ui-command.swift` | Shared | line 74: send makes the private reply folder, posts the request and waits for the reply |
| `transcriber-native/sources/transcriber-cli/ui-command.swift` | Shared | line 45: exitCode maps each failure code to its exit status |
| `transcriber-native/sources/transcriber-cli/ui-command.swift` | Handler | line 175: UISnapshotCommand checks the output path and prints the privacy warning |
| `transcriber-native/sources/transcriber-cli/ui-command.swift` | Handler | line 269: UIClickCommand takes exactly one of the identifier, the label and the point |
| `transcriber-native/sources/transcriber-core/ui-inspection.swift` | Shared | line 25: isEnabled reads the environment variable and the default |
| `transcriber-native/sources/transcriber-core/ui-inspection.swift` | Shared | line 35: isAcceptableReplyPath admits only reply.json in a real transcriber-ui folder |
| `transcriber-native/sources/transcriber-core/ui-inspection.swift` | Shared | line 249: textLines prints one indented line per element |
| `transcriber-native/sources/transcriber-core/ui-inspection.swift` | Shared | line 397: UIKeyCombo parses a combo into modifiers, a key code and characters |
| `transcriber-native/sources/transcriber-native-app/ui-inspection-server.swift` | Handler | line 57: start begins listening at launch with the switch read once |
| `transcriber-native/sources/transcriber-native-app/ui-inspection-server.swift` | Handler | line 85: handle answers each request, or ignores it for another bundle id |
| `transcriber-native/sources/transcriber-native-app/ui-inspection-server.swift` | Shared | line 211: write puts the reply in place without replacing one already there |
| `transcriber-native/sources/transcriber-native-app/ui-inspection-server.swift` | Shared | line 292: snapshot draws the frame view into a PNG readable by the user alone |
| `transcriber-native/sources/transcriber-native-app/ui-inspection-server.swift` | Shared | line 409: focus reads the responder, the ring and the focused element |
| `transcriber-native/sources/transcriber-native-app/ui-inspection-server.swift` | Shared | line 479: clickTarget chooses an element's press or a mouse click at a point |
| `transcriber-native/sources/transcriber-native-app/app-delegate.swift` | Handler | line 55: UIInspectionServer starts listening once the controller has started |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `transcriber-native/tests/transcriber-tests/ui-inspection-tests.swift` | Automated test | `UIInspectionTests` checks the switch, the reply path rule, the notice payload, an app that is off, the bundle id filter, the first reply winning, the tree with its frames, a snapshot with its size and its refusals, focus on a field editor without a ring, the key and mouse events, the tree and focus encoding, the combo, point, window and screen parsing, each command's request and refusals, the client's reply, refusal and timeout, and the spec entries |

---

## 4. SOURCE METADATA

- Group: Command line
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `command-line/ui-inspection.md`
- Origin: fork-added (cli-ui-inspection)

Related references:
- [spec.md](spec.md) - Show the command spec
