---
title: "Skilled Transcriber app: App shell, settings"
description: "Feature catalog for the app shell category of the app skill."
version: 1.3.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "settings page and panes"
  - "settings panes"
  - "settings screen"
  - "open settings"
  - "settings page"
  - "shortcuts screen"
  - "change shortcut"
  - "dictation shortcut"
  - "hotkey settings"
  - "shortcut conflict"
---

# Skilled Transcriber app: App shell, settings

[All features](feature-catalog.md) · [Settings page and panes](#settings-page-and-panes) · [Shortcuts screen](#shortcuts-screen)

---

## Settings page and panes

Change how Skilled Transcriber works on the Settings page. Open it with Command-comma, the "Settings…" item of the app menu or the menu bar menu, the Settings row at the foot of the sidebar, or a link from another screen, such as "Connect a provider…" in Chat's model picker.

**Example:** `transcriber-cli ui navigate settings`

### How it works

#### The page and its sections

- Settings, Models, Shortcuts and About are one regular page in the main window with its own section navigation, a search over every setting and shortcut, section back and forward history and deep links that land on the right section.
- An upstream feature that the fork features `speaker-identification` and `settings-modal` changed.
- The page fills the main window's content area beside the sidebar.
- The Settings row behaves like any other destination and is selected while the page is open.
- The page draws its eleven sections, "General", "Meetings", "Dictation", "Models", "Shortcuts", "Notifications", "Calendar", "Privacy", "Appearance", "Experimental" and "About" (`SettingsTab`), in one of two ways chosen from the main window's width (`SettingsPageMetrics.usesList`).
- From a 1024 point window, compared in logical points so a zoom step can cross it, they form a 180 point side list of rows beside the open section, with the search field over the rows (`SettingsSectionsList`).
- Below 1024 points they form one pop-up menu over the page that shows the open section and, while searching, each section's hit count.
- The open section sits on the selected fill in the list, and VoiceOver reads each section's name and place.
- The page reopens on the section it last showed, kept in UserDefaults under `settings.window.tab.v1`, and a missing or unknown value opens "General".
- `SettingsSectionHistory` keeps the back and forward stacks behind the computed `appState.selectedSettingsTab`, so every section move, deep link and search hit is a history step.
- The mouse back and forward buttons and the trackpad swipe on the page call `settingsPageBack` and `settingsPageForward`, and at the ends of the sections they step the app-wide page history.
- Past a 1920 window the section list and its page stand centred as one group.
- The side list has a draggable trailing edge between 180 and 320 points.
- A pull previews the list and the form beside it and the release stores the width in unzoomed points.
- A double click forgets the stored width and 180 points returns.
- The grouped wide page measures the list at the chosen width.

#### The header

- The first row is the Settings header (`TranscriberActionBar`): the gear and "Settings / <section>" on the left, then Find with Command-F, Ask with Command-J and Actions with Command-K on the right.
- Find is a quiet action like Ask and Actions, and Find focuses the page's search.
- Actions opens the shared action panel under the button with a filter field, Find in settings, Zoom In, Zoom Out and Actual Size with their keys, and the eleven sections with the open one checked.
- It is the only Actions button on the screen and the only owner of Command-K (`SettingsPanelLogic`).
- Models and Shortcuts list their own commands first in the same panel (`settingsSectionActions`), and keep their direct actions, such as Record shortcut or Set active, on their own bar.
- Ask stands in this header alone. The button and Command-J open the separate chat window with its history sidebar from every section.

#### Keys and focus

- One part of the page takes the list keys at a time (`SettingsKeyOwner`): the open panel, else a running search, else the open section.
- Opening the panel closes Jump to section on Meetings.
- Command-F, the header's Find and the panel's Find in settings share one route (`settingsSearchFocusRequest`) that closes the open panel or Jump to section and puts the caret in the page's search.
- The panel gives the caret back as it closes: to the page's search while a search runs, else to the field that held it (`SettingsCaretKeeper`), such as a field of the open section or an empty settings search.
- Shortcuts gives it to the page's search when no field held it, and a recording the panel started keeps the caret out of every field.
- The main window's key monitor sends Command-F to the page's search while Settings is open, and Shift-Command-F still opens the global search, so the sidebar's Search row and the icon rail's tooltip show no key there.

#### The search

- Under the header the search field stands at the top of the section list in its bordered search chrome.
- Below the list width it stands over the page instead and takes the width and the edges of the column under it. Its face starts on the page bar inset, with the section menu and the page title.
- The field searches the settings index and the Shortcuts table at once (`SettingsWindowSearch`), and Escape clears a query in the field.
- `SettingsSearchIndex` holds every heading with every visible row under it, and each row carries its label, its gray description and the id of the `TranscriberSetting` definition its control draws.
- A row matches when every typed word is in its label, its description, its definition's own label, its section heading or its page, so "floating" finds "Keep visible when idle" through the definition label "Always show floating indicator".
- While a search runs, each section row in the list shows how many hits it holds as a small count, and a section with none dims.
- The page gives way to the matching settings under their headings, each group flat with its live controls and the typed words tinted, then the matching shortcuts with their keys.
- Up and Down move the selected result through every hit in display order (`SettingsResultTarget`), and Return or the Go to setting hint opens it.
- Models and Shortcuts filter their own rows from this field and list the other matches after them.
- A counted section in the navigation moves the selection to that section's first hit and keeps the query, and from Models or Shortcuts, where the section's own rows show, it also opens that section.
- Back to results under the search field restores the last query after a hit opened its section.
- A setting opens its section scrolled to its heading once the loaded form holds its anchors, so an anchor that arrives while the loading placeholder stands still reaches its heading.
- A shortcut opens the Shortcuts section filtered to the query with its row selected.
- With nothing found the page shows "No settings found", "Try another word or clear your search." and a Clear search button.
- A query prints a named header with the query in quotes and its record count, such as `“micro” 1 result`.
- The header also prints the Go to setting hint with its Return cap while a hit can open and the Clear hint with its Escape cap. It shows quieter unused space instead of an unrelated tab.
- The results show one source group heading with its tab path and count for every matching group.
- The first hit draws the same definition and control as its tab: a blocked permission names the actual missing grant with one Review access action, and a model row shows its readable value with View local models.
- Shortcut results carry scope, On or Off availability, key cap and parent group, and matching includes the parent group name.
- The shortcut search uses the shared search highlight, and the header total and source group headings count result records (`7 results`, `path · N`).
- The Shortcuts table highlights matching row titles, and its action bar reads `N of M shortcuts` while filtered.
- Settings rows, search hits and shortcut rows draw the setting control's label reason and inline Review access recovery slots from the same canonical definition.
- The shared `TranscriberSettingControl` reads `TranscriberSettingAvailability` for the reason and recovery action in the label column.

#### Opening the page from elsewhere

- Every caller opens the page through one route, `openSettings(_:anchor:source:)` on the controller.
- It selects the section, the pane or the Models category the caller names, the heading to scroll to and the main window's Settings page, and records the move in the section history.
- Chat's "Connect a provider…" opens the "Meetings" section at "Summaries", with Chat named as the source, and the meeting page's "Configure … in Settings…" does the same.
- The iCloud button opens "General" at "Sync and storage", and App formatting opens "Dictation" at "App formatting".
- A permission request opens "Privacy" at the permissions section, and "Choose Model…" opens "Models" on Cleanup.
- The View menu, a saved state and `transcriber-cli ui navigate` still name `settings`, `models`, `shortcuts` and `about`, and each opens the Settings page on its section, Settings on the last one.
- Command-comma keeps opening the page on its last section.

#### The sidebar row

- The sidebar keeps the main pages and draws the Settings row at the foot of the column behind a hairline.
- The row is selected while the Settings page is open and shows Command-comma under the pointer.
- An available app update shows a text-only Update capsule and a downloaded app update shows Ready.
- Otherwise a pending cleanup-model update shows Update, with the app update winning when both exist.
- The badge opens the page on "About" or on "Models" at Cleanup, and the section navigation marks the same section with a dot.

#### Panes

- Each Settings pane opens with the section's name in a page bar over its hairline, above a stack of `settingsSection` groups drawn as the flat form (`SettingsGroupStyle.form`).
- A gray capital heading in the row name style stands over rows 46 points high, or 60 with a description, with a 14 point semibold label left and the control right, and a hairline between rows and under the group.
- The pane title row and the groups share one centred column, 784 points wide, with hairlines 10 points in from its edges and text and controls 20 points in.
- Shortcuts heads its areas and Options with the same heading and space in its 13 point row name style.
- Groups are named after the moment a setting applies.
- "General" holds "When the app starts" with "Launch at login" and "Open dashboard on launch", and "Sync and storage" with iCloud sync and storage usage.
- "Meetings" holds "Recording" first, then "Before a meeting", "During a meeting", "After a meeting" and "Summaries".
- "Dictation" holds "Speech recognition", "Mistral", "While you speak" and "When you stop".
- "Notifications" holds "When a meeting starts", and "Calendar" holds "Upcoming meetings" and "Your calendars".
- "Privacy" holds "Permissions" and "Your history" with the two clear history rows.
- "Appearance" and "Experimental" keep their groups, with Computer Use rows under its own switch.
- Until the first model availability scan lands, a pane keeps its title and shows a flat loading placeholder of heading and row bars (`SettingsFormSkeleton`) instead of rows whose availability is not known yet, and VoiceOver hears "Loading settings".
- Bounded controls stack under their labels when the form column is narrower than 540 points.
- A row that counts only while a switch or choice is on stands indented under that row, stays visible and disabled while it is off, and its name says which switch it depends on.
- The menus of one group share one width fitted to the longest name in the group, between 160 and 240 points, while text fields keep the 275 point column.
- A menu row reserves that group width, so its label uses the room up to the menu.
- "Recording" holds "Stop recording automatically" with "Stop when the call ends." and "Keep meeting audio" with "Save audio on this Mac for playback on the meeting page.", followed by auto-record and capture mode.
- "Delete audio after" stands indented under "Keep meeting audio" and stays usable while that row reads Never.
- It offers Off, 30 days, 90 days, 180 days and 1 year and starts at Off.
- Turning it on or shortening it first shows a dialog with the meetings, recordings, space and oldest date it will remove.
- The dialog says the audio cannot be played, transcribed again, split, repaired or used for a voice sample afterwards.
- Its box for older meetings whose transcripts the app cannot check for gaps starts unticked, and Cancel changes nothing.
- Choosing a longer time moves a confirmed time with it, because it can only keep more audio.
- Turning the clean up off while a run deletes stops the run before the next recording goes.
- Lengthening the time during a run holds back recordings from the next file on.
- Only one clean up run goes at a time, and a confirmation made during a run waits for it and then runs with the recordings its dialog counted.
- Below the row one line gives the last clean up with its date, count, size and failures.
- The clean up runs at launch and once a day while the app runs.
- "After a meeting" holds "Write a summary automatically" with "Use the folder's template when the recording ends. A short part is still sent to name a new meeting.", and the switch starts on.
- "Default template" stands indented under it and rests while it is off.
- "Before a meeting" holds "Show a full-screen notice" with "Reminder time" under it.
- "During a meeting" also holds "Remember voices", "Name speakers automatically" and "Show live speaker names", after "Identify in-room speakers".
- The Summaries group places the summary provider, an amber warning notice naming the provider and the data that may leave this Mac (transcripts, notes and participant names) and the screen context state above the provider credentials, and the notice updates live when the provider or context changes.
- The Meetings title stays "Meetings" whatever group shows and carries a Jump to section trigger that opens a TranscriberActionPanel section list with the last chosen section checked, moves focus to the chosen heading and restores trigger focus on Escape.
- The mic bleed threshold reads as a percent with one explanation nested under its filter, and muted apps sit under a Muted apps disclosure with its count and positive selection wording.
- The "Models" tab draws the Models list with its own "Search models…" field and category chip, and the "Shortcuts" and "About" sections draw their screens unchanged.

#### Status lines and warnings

- A status line under a Settings menu ends on the control's right edge, the word and then its button.
- A warning stands in the page's fixed head, and a found history row carries Clear… with the same question as the form.

### Limits

- The clean up deletes only meeting audio and its waveform files inside the recordings folder.
- The clean up never touches Dictation sound, which keeps its own setting and folder.
- When the library cannot be read the dialog says so and shows no confirm button, and a confirmation that cannot count stores nothing.
- The Ask button and Command-J rest while a shortcut is recorded, and Command-K stays with the recorder while a shortcut is recording.
- Find, Actions and a click in a search field end a running shortcut recording, which would otherwise keep every key (`cancelShortcutCapture`).

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/settings-page.swift` | Code | line 613: SettingsPageView draws the Settings header, the section list or the section menu, the search field, the open section and the search results |
| `native/sources/native-app/settings-page.swift` | Code | line 151: SettingsPageMetrics holds the side list width, the 784 point form column and the 1024 point threshold |
| `native/sources/native-app/settings-page.swift` | Code | line 573: SettingsResultTarget orders every search hit for Up, Down and Return |
| `native/sources/native-app/settings-page.swift` | Code | line 17: SettingsTab lists the eleven sections and maps a destination and a moved main window page to its section |
| `native/sources/native-app/settings-page.swift` | Code | line 381: SettingsSectionHistory keeps the section back and forward stacks |
| `native/sources/native-app/settings-page.swift` | Code | line 429: SettingsWindowSearch searches the settings index and the Shortcuts table and counts hits per section |
| `native/sources/native-app/settings-page.swift` | Code | line 1258: SettingsSectionsList draws the shared section list under a header, which the page fills with its search field |
| `native/sources/native-app/controller.swift` | Code | line 7914: openSettings is the one route into the Settings page for every caller, and settingsPageBack and settingsPageForward step its section history |
| `native/sources/native-app/settings-section-list.swift` | Code | line 482: open selects the section, pane, Models category and heading of a destination and asks the Settings page to come forward |
| `native/sources/native-app/settings-view.swift` | Code | line 138: SettingsView draws the selected pane content in the flat form and the speaker rows of the "During a meeting" group |
| `native/sources/native-app/settings-definitions.swift` | Code | line 90: add defines `speaker_voice_memory` with the label "Remember voices", plus `speaker_auto_naming` and `speaker_live_names` after it |
| `native/sources/native-app/design-system/organisms/setting-row.swift` | Code | Draws a settings row and group in the flat form or the card style |
| `native/sources/native-app/design-system/organisms/sidebar-view.swift` | Code | line 2117: settingsFootItem draws the Settings row at the foot of the sidebar with its selected state and update badge |
| `native/sources/native-app/app-state.swift` | Code | Declares `SettingsPane`, `selectedSettingsPane`, `selectedSettingsTab`, `settingsSectionHistory` and the Settings page presenter |
| `native/tests/transcriber-tests/settings-window-tests.swift` | Test | Suites "Settings page tabs", "Settings page routing" and "Settings page search": section order, destination and moved page mapping, the last section store, deep links that open the page on their section, section history, the update badge route, the page section navigation, the 1024 point threshold, the result order and the results header copy |
| `native/tests/transcriber-tests/computer-use-settings-tests.swift` | Test | Checks that Settings opens without changing the main page and that a permissions request returns to the privacy pane |
| `native/tests/transcriber-tests/settings-section-list-tests.swift` | Test | Checks the row-level search matches by label, description and definition label, the page hit counts, that every indexed setting id names a definition, opening a result in the window, that the index names every heading and row label, and the form row height |
| `native/tests/transcriber-tests/settings-grouped-cards-tests.swift` | Test | Checks that regrouping keeps every setting definition id, that the index names each row in its new pane, that old names still find their rows, that one menu width per card stays between 160 and 240 points, and that dependent rows stay indented and disabled under their switch |
| `manual-testing-playbook/app-shell/settings-window.md` | Playbook | Tries the page, the section list, the search, the back and forward history and the deep links |

Origin: fork-changed (settings-modal)

### Related

- [Launch at login](features--app-shell-preferences.md#launch-at-login) - The login item switch under When the app starts in the General pane
- [Menu bar menu](features--app-shell-menu-bar.md#menu-bar-menu) - The menu that opens Settings
- [Sidebar navigation](features--app-shell-sidebar.md#sidebar-navigation) - The Settings row at the foot of the sidebar
- [Shortcuts screen](#shortcuts-screen) - The Shortcuts tab
- [About screen](features--app-shell-about.md#about-screen) - The About tab
- [Models page](features--transcription-models-models-page.md#models-page) - The Models tab
- [Voice memory](features--meeting-recording-speakers.md#voice-memory) - The "Remember voices" setting that keeps the voice samples

---

## Shortcuts screen

Use the Shortcuts screen to read every shortcut of the app and to change the key of a global shortcut. It is the "Shortcuts" tab of the Settings page, and the Settings page search lists matching shortcuts too. A feature tour step can scroll the screen to the recording mode control or to the computer use shortcut.

### How it works

#### The table

- The screen lists every shortcut of the app grouped by prominent area headings in two-line rows with one line of help under each title.
- The four global shortcuts record a new key, clear to off and add a key in their own row.
- One conflict starts Replace shortcut, and several conflicts are visited in table order.
- The search field at the top of the section list reads "Search settings…" on this page, as on every other section, and over the page below the list width it reads "Search by action or key…".
- It filters the rows by action name, area, scope or key, so "meeting" also finds every row under Meeting page.
- A key can be typed as glyphs ("⌘J"), and modifier names with one key ("command j") find exactly the rows on that chord.
- The head over the rows holds the page title, the conflict count and the filters All, Changed and Free, which narrow the rows together with the search.
- Changed lists the global shortcuts whose key or on state differs from the default.
- Free lists the global shortcuts that are off.
- An empty filter says so and offers Show all.
- Rows stand by area in the order Recording, Dictation, Computer Use, Chat, Meetings, Meeting page, Lists, People, Navigation, Editing and App and window, and keep that order under every filter.
- With words in the field the matching rows stay the page's own, and the matching settings follow them in the same list, which the arrow keys walk on into from the last row that can change.
- When no row matches and a setting does, the settings results take the rows' place.
- The action bar counts the listed rows, such as "3 of 66 shortcuts" while the field or a filter narrows them.
- Under the compact breakpoint a row sets its keys and buttons under its text.
- Area headings and Options use the prominent shared heading form, with 14 point semibold primary ink and a hairline above every section but the first.
- A hairline stands between two rows of a group and none after the last row of a group.
- The title, the group names and the row titles start on the page bar inset, and the table stands in the form column that caps every other section.

#### Recording a key

- The three global shortcuts (meeting recording, dictation and the computer use command) show their keys as one cap per key in three straight columns, with an Edit button and a Clear button beside them.
- A click on the keys, on Edit, or Return on the selected row hands the next key press to `HotkeyShortcutRecorder`.
- The row then shows the field "Press new keys…" with a caret and the modifiers held so far, and a Cancel button with its Esc cap.
- The row keeps its height, and the action bar reads "Recording: press the new keys" with Clear.
- A click on Actions or Find, or in a search field, ends the recording, so what is typed next goes there.
- Escape or Cancel keeps the saved key.
- Delete pressed alone while recording clears the shortcut.
- An off global shortcut shows Add shortcut where its keys stand.
- Add shortcut asks for a missing permission first, then records, and turns the shortcut on with the key it saves.
- A captured key gives way to a spinner and "Saving…" in the row until `applySetting` verifies the stored value.
- A bare modifier such as Right Option stands in one wide cap.
- A chord with more parts than columns joins its leading modifiers into one cap, so its last modifier and its key keep their columns.

#### Fixed rows

- Every other row is a key the app answers that cannot be changed, marked "Fixed".
- They are the key equivalents of the menu bar, read from the app's own main menu and named in sentence case like every other row ("Zoom in", "Close window", while the menu bar keeps "Zoom In"), and the keys the list screens and the meeting page answer themselves.
- The page is therefore a complete reference of the app's shortcuts.
- A fixed row is read, not chosen: a click selects nothing, hover draws no plate, the pointer stays an arrow, Return shows no toast, and the arrow keys walk over it to the rows that can change.
- VoiceOver still reads the row with its title, help, keys and Fixed word, and its key label ends ", fixed".
- The selection stands only on the rows that can change, so `ShortcutsTableLogic.selectableRowIDs` lists them and the moves stay inside that list.

#### Conflicts

- When the keys of a global shortcut that is on are already taken, a sentence under its row names the clash, such as "⌘J is fixed for “Ask about meetings” in Chat."
- A count chip beside the filters shows "1 conflict" or "2 conflicts".
- With one conflict, a press shows that row and starts Replace shortcut at once, even when the row was already selected and in view.
- Escape cancels the capture and keeps the old keys.
- With several conflicts, each press selects the next conflicted row in table order and wraps after the last, without starting a capture.
- `ShortcutConflictLogic` checks, in order, the other global shortcuts that are on, the menu bar, the list keys and the shortcuts other apps commonly use, such as Command-Space for Spotlight.
- On a fresh default configuration, the exact shipped meeting-recording key is exempt only from the common-key warning.
- Other global, menu and list conflicts still apply, and custom chords undergo the common-key check normally.
- `ShortcutConflictLogic.nextConflict` owns the visiting order.

#### The action panel

- Command-K, or Actions in the Settings header, opens the Settings page's one action panel with the selected row's commands first: "Record new shortcut", "Reset to default", "Turn off" or "Turn on", "Review access" when permissions are missing, "Ask about meetings" (Command-J), "Recording mode" with a page of its two choices ("Hold to talk" and "Press to toggle", the current one checked), "Turn on hands-free mode" or "Turn off hands-free mode".
- "Show first conflict" follows while a key is taken and selects the first conflicted row without starting a capture, and "Reset all to defaults" comes last.
- The page's own commands, Find in settings, zoom and the sections, follow in the same panel.
- "Reset to default" saves the shipped key through the same verified setter as a recording.

#### Options

- An "Options" section of its own under the table holds the "Recording mode" menu for the `dictation_activation` setting, the "Hands-free mode" switch, an "Activation delay" field in milliseconds for each hold shortcut that is on and "Reset all shortcuts to defaults" with its Reset button.
- Reset all stands in the page bar beside Actions, in Command-K and in Options, and asks first from every place.
- Its dialog says it restores shortcuts, delays and options.
- Confirming it calls the same `resetShortcutDefaults` as before, and Cancel changes nothing.
- It rests while everything is at its default.

### Limits

- A global shortcut cannot be left without a key, so the Clear button turns a shortcut off and keeps its stored key.
- The Settings header's Actions button names no key while a recording runs.
- "Recording mode" is unavailable while push to talk is off, as its Options menu is, and "Press to toggle" first records a modifier and a key when the dictation shortcut has none.
- A global shortcut with a missing permission names the access it needs in its line of help, in warning ink, with its Review access button beside it.
- A row shows a message from `PushToTalkEnablementPolicy` or `ShortcutFeatureEnablementPolicy` under it while its feature is on and the permissions it needs are missing.
- When a search or a filter hides the target row, the conflict chip rests and the row is shown when a press from Command-K asks for it.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/shortcuts-view.swift` | Code | line 16: ShortcutsView declares the table, the record and save path, the Options group and the action panel |
| `native/sources/native-app/shortcuts-table-layout.swift` | Code | `ShortcutsTableLogic` builds the rows from the global shortcuts, the main menu and the list keys. `ShortcutConflictLogic` writes the conflict note and `nextConflict` visits each conflict in table order |
| `native/sources/native-app/shortcuts-table-layout.swift` | Code | line 833: ShortcutsTableWidthDecisions holds the compact class and the whole-point width the table decides from its page, so a resize step inside the class and one whole point writes nothing and builds no row again |
| `native/sources/native-app/hotkey-shortcut-recorder.swift` | Code | `HotkeyShortcutRecorder` captures the key press, reports the held modifiers and a rejected chord, clears on Delete and releases the capture |
| `native/sources/native-app/shortcut-assignment.swift` | Code | `ShortcutAssignment` names each target with its setting id and its stored key |
| `native/sources/native-app/controller.swift` | Code | `applySetting` verifies and stores a captured shortcut. `resetShortcutDefaults` restores the defaults |
| `native/tests/transcriber-tests/hotkey-shortcut-recorder-tests.swift` | Test | Checks that the recorder takes a chord, rejects a bare modifier and cancels without saving |
| `native/tests/transcriber-tests/shortcuts-table-tests.swift` | Test | Checks the complete row set, the search, the selection kept when the screen clears a search, the selectable rows that skip the fixed ones, the conflict notes, the next conflict and its wrap, a single capture from an already selected row, the conflict-free default keys, Delete to clear and the live held modifiers, and that the width decisions hold over 96 steps inside one class and one whole point |
| `native/tests/transcriber-tests/shortcuts-rows-tests.swift` | Test | Checks the help lines word for word, the All, Changed and Free filters with the search, the key columns, Clear keeping its key, the permission asked first by Add shortcut, the arrows walking over the fixed rows while a fixed row reads as fixed and never takes the selection, a fixed row answering no click and no toast, Reset all disabled at the defaults and restored to the values the present reset restores, the widths from the smallest page to 1920 points, the hairline between rows of a group and the title and row edges of the form column by their frames |
| `manual-testing-playbook/app-shell/shortcuts-screen.md` | Playbook | Tries the rows, the recording, the cancel path, the conflicts and the search |

Origin: upstream

### Related

- [Settings page and panes](#settings-page-and-panes) - The other place where settings controls live
- [Permissions settings](features--app-shell-preferences.md#permissions-settings) - The access these switches report as missing
