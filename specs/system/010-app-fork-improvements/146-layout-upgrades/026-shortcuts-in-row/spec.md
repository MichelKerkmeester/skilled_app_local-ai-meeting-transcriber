---
title: "Feature Specification: Change shortcuts in their own row"
description: "Each shortcut row shows its keys with edit and clear, records new keys in place and can be filtered by changed or free."
trigger_phrases:
  - "shortcuts in row"
  - "phase 26 shortcuts in row"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Change shortcuts in their own row

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, approved layout |
| **Status** | In Progress |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 26 of 33 |
| **Predecessor** | 025-models-compare |
| **Successor** | 027-first-start-checklist |
| **Handoff Criteria** | Each of the four global shortcuts is recorded, cleared, added and reset from its row |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 26** of the Build the approved page layouts specification.

**Scope Boundary**: The Shortcuts section of Settings. Which keys the app may change stays as today.

**Dependencies**:
- Phase `001-shared-page-parts`
- Phase `023-settings-grouped-cards` for the section list around the page

**Deliverables**:
- Two line rows with keys in straight columns
- Edit, Clear and Add shortcut in the row
- Filters All, Changed and Free and "Reset all" in the page bar
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

Round 1: "B" for the shortcuts drawing, with no note. Round 4, for all pages: "Improve design make more consistent and balanced, details etc Check sk code frontend and apply good design principles". Approved without a note in round 5.

### Problem Statement
The table has an action column, one key cap, a scope column and an availability column with a switch. Recording starts by pressing the cap, Clear is only offered in the page bar during a recording and Reset all is only in Command-K. There is no way to list what was changed or what has no key.

### Purpose
A person changes, clears or restores a key where they read it and sees at once when it clashes.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Run from the repository root.

```text
$ grep -n 'case dictation, computerUse, quil, meetingRecording' app/native/sources/native-app/shortcut-assignment.swift
9:    case dictation, computerUse, quil, meetingRecording

$ grep -c '            row(\.' app/native/sources/native-app/shortcuts-table-layout.swift
35

$ grep -n 'private func resetAll\|private func clearShortcut' -A4 app/native/sources/native-app/shortcuts-view.swift
967:    private func clearShortcut(_ target: ShortcutAssignment) {
968-        stopRecording()
969-        setEnabled(target, false)
970-    }
971-
--
1083:    private func clearShortcutMessage(for target: ShortcutAssignment) {
1084-        setShortcutMessage(nil, for: target)
1085-    }
1086-
1087-    /// A message belongs to one shortcut. Clearing one clears them all, since a new recording
--
1114:    private func resetAll() {
1115-        activationDelayResetRevision += 1
1116-        controller.resetShortcutDefaults()
1117-        messages = [:]
1118-    }

$ grep -n 'Pause recording' app/native/sources/native-app/shortcuts-table-layout.swift || echo 'no match'
no match
```

Four shortcuts can be changed. 35 screen keys are written as fixed rows, and the menu bar adds its own. Clearing a global shortcut turns it off and keeps its stored key. The app has no "Pause recording" shortcut.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Draw each row with a title, one line of help, keys in three columns, an edit button and a clear button
- Record in the row with "Press new keys…" and Cancel with Escape
- Offer "Add shortcut" on a global shortcut that is off
- Show a clash under its row with the replace action
- Add the filters All, Changed and Free and "Reset all" in the page bar
- Keep the groups, the options rows, the search and the settings matches

### Out of Scope
- Making menu keys and screen keys changeable, which needs its own phase
- New shortcuts such as "Pause recording"
- Changing any default key

### What changes for the person
- The scope column goes. The scope is said in the line of help.
- The on and off switch of a row goes. The clear button turns a shortcut off and "Add shortcut" turns it on. Turn on and Turn off stay in Command-K and the row menu.
- The availability column goes. "Fixed" stands on a fixed row. A blocked reason and "Review access" stand in the line of help.
- Rows are two lines high, so fewer rows fit on the screen.
- Keys are drawn as one cap per key instead of one cap with all keys.
- Column headings go.
- Reset all asks before it resets.

### The page, as drawn

The head holds "Shortcuts", the search field "Search by action or key…" and the filters "All", "Changed" and "Free". "Reset all" stands in the page bar beside Actions. Rows stand in groups with a heading. A row is the title over one line of help, then the keys right aligned in three columns so that the same modifier stands under itself, then "Edit" with a pencil and "Clear" with a cross, each with the action name in its label. The row that records keeps its height and shows the field "Press new keys…" with a caret and "Cancel" with "Esc". A shortcut with no key shows "+ Add shortcut" where the keys stand.

The drawing gives edit and clear buttons to actions that are fixed in the app today, such as "Mark this moment" and "Copy notes". Those rows show their keys and "Fixed" with no buttons. The drawn example actions and keys are samples. The real titles and keys come from the app. "Pause recording" gets no row until it has an action.

"Reset all" asks first, in a dialog that says it restores shortcuts, delays and options, with "Cancel" and "Reset all".

| Filter | Lists |
|---|---|
| All | Every row |
| Changed | Global shortcuts whose key or on state differs from the default |
| Free | Global shortcuts that are off and so hold no key |

### Help lines

One line per row. The operator reads them in the pictures. A row added later gets its line with it.

| Row | Help line |
|---|---|
| Start or stop meeting recording | Start or stop recording from any app. |
| Dictation | Speak and insert text where you type. |
| Quill | Rewrite the text you selected. |
| Computer Use | Say a task for the computer to carry out. |
| Mark this moment | Bookmark this point in the meeting. |
| Switch Live meeting or In person, meeting page | Change how this meeting is captured. |
| Ask about meetings | Ask a question about your meetings. |
| Find in chat | Search the open chat. |
| Choose the chat model | Pick the model that answers. |
| Show chat settings | Open the settings of the chat. |
| New meeting | Create a meeting. |
| Join next meeting | Join the next meeting on your calendar. |
| Switch Live meeting or In person, meetings list | Change how the next recording is captured. |
| Rename | Rename the selected meeting. |
| Move to folder | Move the selected meeting. |
| Delete | Delete the selected meeting. |
| Show person card | See who a person is. |
| Show notes | Go to the notes of this meeting. |
| Show transcript | Go to the transcript of this meeting. |
| Copy notes | Copy the meeting notes. |
| Edit transcript | Correct the words of the transcript. |
| Regenerate summary | Write the summary again. |
| Change template | Pick another summary template. |
| Export | Save this meeting as a file. |
| Edit people | Change who was in the meeting. |
| Resume recording | Continue the same recording. |
| Play or pause recording | Listen to the saved audio. |
| Run the selected action | Do what the selected item offers first. |
| Open actions | List the actions for the selection. |
| Select the previous item | Move up in a list. |
| Select the next item | Move down in a list. |
| Close a panel or clear the search | Step back. |
| Paste to front app | Paste the selection into the app in front. |
| Show details | Open the details of the selection. |
| Edit the selected name or email | Correct a person. |
| Play a voice sample | Hear the voice of a person. |
| Show a person's meetings | Open the list under a person. |
| Hide a person's meetings | Close the list under a person. |
| Merge with another person | Join two entries of one person. |
| Settings | Open the settings. |
| Hide, followed by the app name | Hide the app. |
| Hide others | Hide every other app. |
| Quit, followed by the app name | Close the app. |
| Undo | Take back the last change. |
| Redo | Do that change again. |
| Cut | Remove the selection and keep a copy. |
| Copy | Copy the selection. |
| Paste | Insert what you copied. |
| Select all | Select everything in the field. |
| Find | Go to the search field. |
| Each numbered sidebar page | Go to that page. |
| Show or hide sidebar | Make more or less room for the page. |
| Zoom in | Make everything larger. |
| Zoom out | Make everything smaller. |
| Actual size | Return to 100 percent. |
| Stop recording | End the meeting recording. |
| Discard the recording, under its menu title | Stop without keeping the meeting. |
| Minimize | Put the window in the Dock. |
| Close window | Close the front window. |

### Decisions of the planner

- Only the four global shortcuts can be changed. All other rows show their keys without edit buttons. Reason: menu and screen keys are fixed in the code.
- "Pause recording" gets no row until it has an action. Reason: a key that does nothing would mislead.
- Clear and "Add shortcut" replace the row switch. Reason: they turn a shortcut off and on in the place where its keys stand.
- "Reset all" asks first. Reason: one press would drop every own key.
- The planner writes the help lines and the operator reads them in the pictures. Reason: they are easier to judge in place.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/shortcuts-view.swift` | Modify | Rows, capture in place, filters, reset all |
| `app/native/sources/native-app/shortcuts-table-layout.swift` | Modify | Help lines, filters, key caps per column, width classes |
| `app/native/sources/native-app/settings-page.swift` | Modify | Search placeholder and Reset all in the bar |
| `app/native/sources/native-app/design-system/atoms/key-cap.swift` | Modify | Fixed width cap for the columns |
| `app/native/tests/transcriber-tests/shortcuts-rows-tests.swift` | Create | Filters, row actions, clash |
| `app/native/tests/transcriber-tests/shortcuts-table-tests.swift` | Modify | Follows the new rows |
| `app/native/tests/transcriber-tests/settings-state-shots.swift` | Modify | Pictures |
| `app/design-system/README.md` | Modify | Shortcut row |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/shortcuts-view.swift
app/native/sources/native-app/shortcuts-table-layout.swift
app/native/sources/native-app/shortcut-assignment.swift
app/native/sources/native-app/hotkey-shortcut-recorder.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement | Check that can be run |
|---|---|---|
| REQ-001 | Each of the four global shortcuts is recorded in its row by the edit button, Return or a click on its keys. Escape or Cancel keeps the old key. The row keeps its height. | `swift test --package-path app/native --filter ShortcutsRows` prints `issues 0` |
| REQ-002 | A clash with another shortcut, a menu key, a screen key or Spotlight shows its sentence under the row, with "Replace shortcut" where a fixed key competes. A count chip beside the filters jumps to each clash. A chord the policy refuses says why in the row. | `--filter ShortcutsRows` and `--filter ShortcutsTable` print `issues 0` |
| REQ-003 | Clear turns the shortcut off and keeps its stored key. "Add shortcut" records a key and turns it on, asking for a missing permission first. | `--filter ShortcutsRows` prints `issues 0` |
| REQ-004 | "Reset all", in the page bar and in Command-K, asks first. On confirm it restores what it restores today, shortcuts, delays and options. Cancel changes nothing. It is disabled when everything is at its default. | `--filter ShortcutsRows` compares the config after it with the present reset and prints `issues 0` |
| REQ-005 | Fixed rows show their keys and "Fixed" and have no edit and no clear button. | `--filter ShortcutsRows` prints `issues 0` |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Check that can be run |
|---|---|---|
| REQ-006 | Filters All, Changed and Free list the rows of the table in scope and work together with the search. An empty result says so and offers "Show all". | `--filter ShortcutsRows` prints `issues 0` |
| REQ-007 | Rows keep the app groups and order, the page number note, the options rows and the settings matches. A long title wraps and a long key name such as "Right Option" stands in one wide cap. | `--filter ShortcutsTable` prints `issues 0` |
| REQ-008 | The page follows the window width. Lengths are rem tokens, size ladder steps or named constants of their component. Page lengths use `TranscriberFluidLength`. It holds from the smallest window to 1920 points at 100, 150 and 200 percent. Below the compact breakpoint of 560 points the keys and buttons move under the text. Below 760 points the filters move under the search field. | `swift test --package-path app/native --filter Shortcuts` sweeps window widths and prints `issues 0`. `python3 scripts/checks/convention_check.py app` prints `violations=0` |
| REQ-009 | Every control can be reached and used from the keyboard. Up and Down move through rows, Return records, Delete clears during a recording, Escape cancels, Tab reaches both row buttons and Command-K keeps every action. | `swift test --package-path app/native --filter Shortcuts` prints `issues 0`, then the operator tries it |
| REQ-010 | VoiceOver reads every control with its name, value and state. Keys are read as names, such as "Shift Command R". A fixed row says fixed and a recording row says it waits for keys. | Accessibility expectations in `app/native/tests/transcriber-tests/shortcuts-rows-tests.swift` print `issues 0`, then one pass with VoiceOver |
| REQ-011 | With Reduce Motion on, the caret does not blink and a jump to a clash does not scroll with animation. | `app/native/tests/transcriber-tests/shortcuts-rows-tests.swift` checks the reduced motion path and prints `issues 0` |
| REQ-012 | No search, scroll or resize step is slower than before this phase. | `swift test --package-path app/native --filter PerformanceBudgetTests` and `--filter WindowResize` print `issues 0`, with numbers before and after |
| REQ-013 | The picture run holds these states: all rows, recording, a clash, an off shortcut with Add shortcut, the Changed filter, an empty Free filter and the narrow window. | The screenshot reference run writes one picture per state from `app/native/tests/transcriber-tests/settings-state-shots.swift` |
| REQ-014 | Documents and the changelog say what was built and nothing more: `app/design-system/README.md`, `app/feature-catalog/app-shell/shortcuts-screen.md`, its playbook file and `app/changelog/`. | `python3 scripts/checks/convention_check.py app`, `check_catalog_anchors.py` and `check_playbook_scenarios.py` print no violation and the changelog shape check passes |
| REQ-015 | Blocks the phase: the built page matches its approved drawings `shortcuts-1` in `../mockups/approved/`. Each state is drawn from the app at the size of the drawing with the same invented content, laid beside the drawing and judged by a reviewer who did not build it. A difference is repaired and drawn again, or accepted with a reason and its source. The operator sees the pairs and answers. | `python3 ../scripts/drawing-check.py check 026` prints `RESULT: PASSED` |
| REQ-016 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: A person changes a key without leaving its row.
- **SC-002**: Every row of the present table is still on the page.
- **SC-003**: Reset all gives the same result as before.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | The row switch goes and a person does not find how to turn a shortcut off | Medium | Clear says in its help that it turns the shortcut off |
| Risk | A recording takes every key and traps the keyboard | High | Keep the present recorder, which ends on Escape, window change and app change |
| Risk | Two line rows make typing in search slower | Medium | Measure search and scroll before and after |
| Dependency | Phase 001 | Medium | Build after it |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: A keystroke in the search builds no more rows than today.

### Security

- **NFR-S01**: Pressed keys are never logged.

### Reliability

- **NFR-R01**: A save that fails leaves the old key and says why in the row.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- A shortcut is being saved, so other rows cannot record.
- A recording starts while the dictation key is held.
- A keyboard layout with no label for a key.
- A bare modifier as the key.
- A search that matches nothing while a filter is chosen.
- A permission taken away while the page is open.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 16/25 | One page and its layout logic |
| Risk | 15/25 | Global keys and permissions |
| Research | 5/20 | Help lines for every row |
| **Total** | **36/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

None. Each question is settled under Decisions of the planner.
<!-- /ANCHOR:questions -->

---
