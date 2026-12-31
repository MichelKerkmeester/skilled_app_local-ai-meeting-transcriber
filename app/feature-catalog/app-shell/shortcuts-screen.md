---
title: "Shortcuts screen"
description: "The Shortcuts screen lists every shortcut of the app grouped by prominent area headings in two-line rows with one line of help. The four global shortcuts record, clear and add in their own row. One conflict starts Replace shortcut, and several conflicts are visited in table order."
trigger_phrases:
  - "shortcuts screen"
  - "change shortcut"
  - "dictation shortcut"
  - "hotkey settings"
  - "shortcut conflict"
version: 1.1.0.0
---

# Shortcuts screen

## 1. OVERVIEW

The Shortcuts screen lists every shortcut of the app grouped by prominent area headings in two-line rows with one line of help under each title. The four global shortcuts record a new key, clear to off and add a key in their own row. One conflict starts Replace shortcut, and several conflicts are visited in table order.

It is the "Shortcuts" tab of the Settings page, and the Settings page search lists matching shortcuts too. A feature tour step can scroll the screen to the recording mode control or to the computer use shortcut.

---

## 2. HOW IT WORKS

The Settings page search field at the top of its section list reads "Search settings…" on this page, as on every other section, and over the page below the list width it reads "Search by action or key…". It filters the rows by action name, area, scope or key, so "meeting" also finds every row under Meeting page. A key can be typed as glyphs ("⌘J"), and modifier names with one key ("command j") find exactly the rows on that chord. The head over the rows holds the page title, the conflict count and the filters All, Changed and Free, which narrow the rows together with the search. Changed lists the global shortcuts whose key or on state differs from the default. Free lists the global shortcuts that are off. An empty filter says so and offers Show all. Rows stand by area in the order Recording, Dictation, Computer Use, Chat, Meetings, Meeting page, Lists, People, Navigation, Editing and App and window, and keep that order under every filter. With words in the field the matching rows stay the page's own, and the matching settings follow them in the same list, which the arrow keys walk on into from the last row that can change. When no row matches and a setting does, the settings results take the rows' place. The action bar counts the listed rows, such as "3 of 66 shortcuts" while the field or a filter narrows them. Under the compact breakpoint a row sets its keys and buttons under its text.

Area headings and Options use the prominent shared heading form, with 14 point semibold primary ink and a hairline above every section but the first. A hairline stands between two rows of a group and none after the last row of a group. The title, the group names and the row titles start on the page bar inset, and the table stands in the form column that caps every other section.

The three global shortcuts (meeting recording, dictation and the computer use command) show their keys as one cap per key in three straight columns, with an Edit button and a Clear button beside them. A click on the keys, on Edit, or Return on the selected row hands the next key press to `HotkeyShortcutRecorder`. The row then shows the field "Press new keys…" with a caret and the modifiers held so far, and a Cancel button with its Esc cap. The row keeps its height. The action bar reads "Recording: press the new keys" with Clear. The Settings header's Actions button names no key while a recording runs. A click on Actions or Find, or in a search field, ends the recording, so what is typed next goes there. Escape or Cancel keeps the saved key. Delete pressed alone while recording clears the shortcut. The Clear button turns a shortcut off and keeps its stored key, since a global shortcut cannot be left without a key. An off global shortcut shows Add shortcut where its keys stand. Add shortcut asks for a missing permission first, then records, and turns the shortcut on with the key it saves. A captured key gives way to a spinner and "Saving…" in the row until `applySetting` verifies the stored value. A bare modifier such as Right Option stands in one wide cap. A chord with more parts than columns joins its leading modifiers into one cap, so its last modifier and its key keep their columns.

Every other row is a key the app answers that cannot be changed, marked "Fixed": the key equivalents of the menu bar, read from the app's own main menu and named in sentence case like every other row ("Zoom in", "Close window", while the menu bar keeps "Zoom In"), and the keys the list screens and the meeting page answer themselves. The page is therefore a complete reference of the app's shortcuts. A fixed row is read, not chosen: a click selects nothing, hover draws no plate, the pointer stays an arrow, Return shows no toast, and the arrow keys walk over it to the rows that can change. VoiceOver still reads the row with its title, help, keys and Fixed word, and its key label ends ", fixed". The selection stands only on the rows that can change, so `ShortcutsTableLogic.selectableRowIDs` lists them and the moves stay inside that list.

When the keys of a global shortcut that is on are already taken, a sentence under its row names the clash, such as "⌘J is fixed for “Ask about meetings” in Chat." A count chip beside the filters shows "1 conflict" or "2 conflicts". With one conflict, a press shows that row and starts Replace shortcut at once, even when the row was already selected and in view. Escape cancels the capture and keeps the old keys. With several conflicts, each press selects the next conflicted row in table order and wraps after the last, without starting a capture. When a search or a filter hides the target row, the chip rests and the row is shown when a press from Command-K asks for it. `ShortcutConflictLogic` checks, in order, the other global shortcuts that are on, the menu bar, the list keys and the shortcuts other apps commonly use, such as Command-Space for Spotlight. On a fresh default configuration, the exact shipped meeting-recording key is exempt only from the common-key warning. Other global, menu and list conflicts still apply, and custom chords undergo the common-key check normally. `ShortcutConflictLogic.nextConflict` owns the visiting order.

Command-K, or Actions in the Settings header, opens the Settings page's one action panel with the selected row's commands first: "Record new shortcut", "Reset to default", "Turn off" or "Turn on", "Review access" when permissions are missing, "Ask about meetings" (Command-J), "Recording mode" with a page of its two choices ("Hold to talk" and "Press to toggle", the current one checked), "Turn on hands-free mode" or "Turn off hands-free mode". "Show first conflict" follows while a key is taken and selects the first conflicted row without starting a capture, and "Reset all to defaults" comes last. The page's own commands, Find in settings, zoom and the sections, follow in the same panel. "Recording mode" is unavailable while push to talk is off, as its Options menu is, and "Press to toggle" first records a modifier and a key when the dictation shortcut has none. "Reset to default" saves the shipped key through the same verified setter as a recording.

An "Options" section of its own under the table holds the "Recording mode" menu for the `dictation_activation` setting, the "Hands-free mode" switch, an "Activation delay" field in milliseconds for each hold shortcut that is on and "Reset all shortcuts to defaults" with its Reset button. Reset all stands in the page bar beside Actions, in Command-K and in Options, and asks first from every place. Its dialog says it restores shortcuts, delays and options. Confirming it calls the same `resetShortcutDefaults` as before. Cancel changes nothing. It rests while everything is at its default. A global shortcut with a missing permission names the access it needs in its line of help, in warning ink, with its Review access button beside it. A row shows a message from `PushToTalkEnablementPolicy` or `ShortcutFeatureEnablementPolicy` under it while its feature is on and the permissions it needs are missing.

---

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/shortcuts-view.swift` | Handler | line 16: ShortcutsView declares the table, the record and save path, the Options group and the action panel |
| `native/sources/native-app/shortcuts-table-layout.swift` | Shared | `ShortcutsTableLogic` builds the rows from the global shortcuts, the main menu and the list keys. `ShortcutConflictLogic` writes the conflict note and `nextConflict` visits each conflict in table order |
| `native/sources/native-app/shortcuts-table-layout.swift` | Shared | line 833: ShortcutsTableWidthDecisions holds the compact class and the whole-point width the table decides from its page, so a resize step inside the class and one whole point writes nothing and builds no row again |
| `native/sources/native-app/hotkey-shortcut-recorder.swift` | Shared | `HotkeyShortcutRecorder` captures the key press, reports the held modifiers and a rejected chord, clears on Delete and releases the capture |
| `native/sources/native-app/shortcut-assignment.swift` | Shared | `ShortcutAssignment` names each target with its setting id and its stored key |
| `native/sources/native-app/controller.swift` | Handler | `applySetting` verifies and stores a captured shortcut. `resetShortcutDefaults` restores the defaults |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/hotkey-shortcut-recorder-tests.swift` | Automated test | Checks that the recorder takes a chord, rejects a bare modifier and cancels without saving |
| `native/tests/transcriber-tests/shortcuts-table-tests.swift` | Automated test | Checks the complete row set, the search, the selection kept when the screen clears a search, the selectable rows that skip the fixed ones, the conflict notes, the next conflict and its wrap, a single capture from an already selected row, the conflict-free default keys, Delete to clear and the live held modifiers, and that the width decisions hold over 96 steps inside one class and one whole point |
| `native/tests/transcriber-tests/shortcuts-rows-tests.swift` | Automated test | Checks the help lines word for word, the All, Changed and Free filters with the search, the key columns, Clear keeping its key, the permission asked first by Add shortcut, the arrows walking over the fixed rows while a fixed row reads as fixed and never takes the selection, a fixed row answering no click and no toast, Reset all disabled at the defaults and restored to the values the present reset restores, the widths from the smallest page to 1920 points, the hairline between rows of a group and the title and row edges of the form column by their frames |

---

## 4. SOURCE METADATA

- Group: App shell
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `app-shell/shortcuts-screen.md`
- Origin: upstream

Related references:
- [settings-window.md](settings-window.md) - The other place where settings controls live
- [permissions.md](permissions.md) - The access these switches report as missing
