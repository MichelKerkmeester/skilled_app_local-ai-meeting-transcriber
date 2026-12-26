---
title: "Feature Specification: Phase 30: meetings-desk-and-cards"
description: "The Meetings page gets the views Desk and Cards with one bar for search, count and a text switch."
trigger_phrases:
  - "meetings desk and cards"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Phase 30: meetings-desk-and-cards

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, the layout the operator picked for Meetings |
| **Status** | In Progress |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 30 of 33 |
| **Predecessor** | 029-floating-recorder by number. Built after 002-meetings-day-timeline and before 003-meetings-timeline-view |
| **Successor** | None by number. 003-meetings-timeline-view is built next |
| **Handoff Criteria** | Desk and Cards work with one bar, every function has a place and the present views are reachable until phase 008 removes them |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 30** of the Build the approved page layouts specification.

**Scope Boundary**: The Meetings page below the Today strip. Icons, List and Columns stay as they are behind "Views" until phase 008 removes them. Folders are phase 008.

**Dependencies**:
- Phase `001-shared-page-parts` for the page bar, the group heading and the plain selected row
- Phase `002-meetings-day-timeline`, built before this one
- This phase is built after 001 and 002 and before `003-meetings-timeline-view`, although its number is higher

**Deliverables**:
- Desk: a grouped list with sums and a reading area
- Cards: a grid grouped by week
- One bar with search, count, filter and a text switch
- A place for every function of the present views and bars
- Tests, pictures and documents
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

In round 1 the operator picked for Meetings: "B and C 2 view options (toggle)". B was a slim list with one wide reading area. C was week cards. The round 6 drawing of Meetings was approved on 2026-12-26 with the word "Approved".

On 2026-12-26 the operator answered a structured question on Icons, List and Columns with "Remove them": "They go once the new views and the Folders page work. You lose the icon grid and browsing folders in columns."

### Problem Statement
The Meetings browser has the views Icons, List and Columns under a path row, a row of page actions and a search row. None reads a meeting in a wide area with its tasks and none shows meetings as cards with their summary. The approved drawing shows Desk and Cards under one bar.

### Purpose
The person reads a meeting and ticks its tasks beside the list, or finds it by content in a grid.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

```text
$ git rev-parse --short HEAD
52b693e8a

$ git grep -n 'case icons, list, columns\|static func sections(_ rows: \[FolderMeetingRow\]' -- app/native/sources/native-app/meetings-list-layout.swift
app/native/sources/native-app/meetings-list-layout.swift:1718:    case icons, list, columns
app/native/sources/native-app/meetings-list-layout.swift:3063:    static func sections(_ rows: [FolderMeetingRow], weekly: Bool, now: Date,

$ git grep -n 'func pageActionsRow\|func searchChips\|func browserHeader' -- app/native/sources/native-app/meetings-view.swift | sed 's/(.*//'
app/native/sources/native-app/meetings-view.swift:688:    private func searchChips
app/native/sources/native-app/meetings-view.swift:3175:    func pageActionsRow
app/native/sources/native-app/meetings-view.swift:3238:    func browserHeader

$ git grep -c 'copy-notes\|Copy notes' -- app/native/sources/native-app/meetings-view.swift
app/native/sources/native-app/meetings-view.swift:2

$ git grep -c 'onToggleCheckbox:' -- app/native/sources/native-app/meetings-list-layout.swift app/native/sources/native-app/meetings-view.swift || echo 'no match'
no match

$ git grep -n 'struct ActionItem\|static func summarySection' -- app/native/sources/native-app/meeting-page-models.swift app/native/sources/native-app/meetings-list-layout.swift
app/native/sources/native-app/meeting-page-models.swift:295:    struct ActionItem: Equatable, Identifiable {
app/native/sources/native-app/meetings-list-layout.swift:778:    static func summarySection(_ markdown: String) -> String? {
```

The app has three views and no Desk or Cards. Time sections by week and month already exist for folders. The page action row and the search row stand in the Meetings view. No preview ticks a task. The notes already parse into action items and a summary section.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- A view named Desk: list grouped by day, week and month with sums, and a reading area beside it.
- A view named Cards: grid grouped by week and month with sums.
- One bar with search, meeting count, one Filter button and the switch with text labels.
- Ticking an action item in the reading area.
- A way to Icons, List and Columns from the same switch.

### Out of Scope
- Removing Icons, List, Columns and the "Views" button. That is the last step of phase 008.
- Folder rows, the folder tree and the folder page, which are phase 008.
- The Timeline segment, which is phase 003.
- The Today strip, which is phase 002.
- Choosing several meetings. The app has no such thing today.

### What each view shows

| Part | Content and order |
|---|---|
| Action bar, 38 | The place name, "Open meeting" with Return and "Actions" with Command-K, as today |
| Page bar | Search field "Search meetings and folders…", the count such as "37 meetings", Filter, then the switch Desk and Cards with glyph and text |
| Desk list | Groups "Today", "Earlier this week", "Last week", then months, each with count and length such as "2 meetings · 49m". A row has the title over start and length, and "2 open" at the right |
| Desk reading area | Title, date, time, length and folder, faces at the right, summary, "Decisions", "Action items" with "2 open", a checkbox per item with due date and owner |
| Cards grid | Headings "This week", "Last week", then months, with count and length. Three cards in a line at 1120 |
| Card | Start at the left and length at the right, title, summary of two lines, faces and "2 open" or "All done" at the foot |

### Where each present function lives in Desk and Cards

Until phase `008-folders-in-one-list` is done, Icons, List and Columns stay behind the "Views" button. Its last step removes the three views and the button. While they stay they keep their path row, action row and search row unchanged.

| Function today | Place in Desk and Cards |
|---|---|
| Path crumbs and Enclosing folder | Inside a folder or Unfiled the present path row stays above the page bar. At All meetings the action bar names the place |
| Back and Forward | Path row where it shows, and Command-[ and Command-] everywhere |
| Count and recorded length of the place | Count in the page bar, lengths in the group headings |
| View switch with three icons | Text switch. A "Views" button at its end lists Icons, List and Columns. Control-Command-1, 2 and 3 and the Actions panel stay. All of this goes with the three views in the last step of phase 008 |
| Icon size slider | Stays in Icons and goes with it |
| New folder | Actions panel, the folder menu and the folder page of phase 008 |
| Move | Action bar beside "Open meeting", Shift-Command-M, the meeting menu |
| Copy notes | New row "Copy notes" in the Actions panel and the meeting menu |
| Copy summary | Button beside the title in the reading area, Shift-Command-C, the menu |
| Export | Actions panel, Export |
| Ask | Command-J and the Actions panel |
| Model of the next meeting | New row "Transcription models" in the Actions panel, and the folded strip line |
| Sort chip | Filter menu, "Sort by" and "Order", and the same rows in the Actions panel. The sort applies within each time group |
| Scope menu: All meetings, Unfiled, folders, activity feeds, sources, People | Filter menu. The sidebar folder tree stays |
| Privacy switch | Filter menu. While Privacy is on a "Privacy" chip stands in the page bar with its explanation |
| Date range | Filter menu and the Actions panel. A chosen range stands as a chip with a cross |
| Person filter chip | Chip in the page bar with a cross |
| Multiple choice | The app has none today and this phase adds none |
| Folder rows and tiles, All meetings and Unfiled rows, folder menus, rename and delete of a folder | Icons, List and Columns, then the folder page of phase 008. Desk and Cards list meetings only |
| Drag a meeting onto a folder | Rows and cards start the same drag. The sidebar and the folder views take it |
| Drop an audio file, Import audio, Import from Granola, templates, iCloud sync | Unchanged: the page and the Actions panel |
| State tags, device tag, saved recording mark, match count | Trailing end of the row and the card foot |
| Folder name and faces of a row | Reading area and card. The folder name shows on hover in the list |
| Meeting menu and event menu | Right click on a row or card, and Command-K |
| Notices for start, filing and the hook script, the calendar notice | Unchanged places |
| Empty states and type to select | Unchanged |

### What changes for the person
- A place without a picked view opens in Desk. A picked view is kept.
- Icons, List and Columns move from three icons to the "Views" button.
- Once phase `008-folders-in-one-list` is done, the icon grid and browsing folders in columns are gone. Icons, List, Columns and the "Views" button go with them.
- In Desk and Cards the action row and the search row become one bar.
- The sort chip, the scope menu, the Privacy switch and the date menu move behind "Filter". Chips show what is set.
- New folder, Move, Copy notes, Export, Ask and the next model no longer have a button in the page.
- Desk and Cards list no folder rows.
- A Desk row shows no faces and no folder name.
- The reading area shows summary, decisions and action items first. Other sections follow under them.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/meetings-desk-view.swift` | Create | Desk list and reading area |
| `app/native/sources/native-app/meetings-cards-view.swift` | Create | Cards grid |
| `app/native/sources/native-app/meetings-reading-layout.swift` | Create | Pure rules: groups, sums, open counts, card text |
| `app/native/sources/native-app/meetings-list-layout.swift` | Modify | Two view modes, tolerant decoding, default view |
| `app/native/sources/native-app/meetings-view.swift` | Modify | One bar, switch, Filter menu, keys, ticking, panel rows |
| `app/native/tests/transcriber-tests/meetings-folder-browser-tests.swift` | Modify | Modes, default and decoding |
| `app/native/tests/transcriber-tests/meetings-list-layout-tests.swift` | Modify | Groups and sums |
| `app/native/tests/transcriber-tests/meetings-state-shots.swift` | Modify | Pictures |
| `app/native/tests/transcriber-tests/performance-budget-tests.swift` | Modify | Desk and Cards steps |
| `app/feature-catalog/meetings-library/folder-browser.md` | Modify | The views |
| `app/feature-catalog/meetings-library/meetings-screen.md` | Modify | The bar and reading area |
| `app/manual-testing-playbook/meetings-library/folder-browser.md` | Modify | Steps |
| `app/changelog/` | Modify | The pending entry |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/meetings-view.swift
app/native/sources/native-app/meetings-list-layout.swift
app/native/sources/native-app/meeting-page-models.swift
app/native/sources/native-app/meeting-notes-view.swift
app/native/sources/native-app/controller.swift
app/native/tests/transcriber-tests/meetings-folder-browser-tests.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-001 | The switch reads Desk and Cards with glyph and text. Each is picked per place and kept after a restart. A place without a pick opens in Desk. A "Views" button at the end of the switch lists Icons, List and Columns with the current one marked. It shows in every view, so each view reaches each other one. The button and the three views stay until the last step of phase 008. Control-Command-4 opens Desk and Control-Command-5 opens Cards. | `F FolderBrowserTests` prints `issues 0` |
| REQ-002 | An unknown stored view reads as no pick for that place and keeps its sort and icon size. | `F FolderBrowserTests` prints `issues 0` |
| REQ-003 | Desk and Cards have one bar, the page bar of phase 001, with search, count, Filter and switch in that order. Search, match counts and the empty result states work as today. | `F MeetingsShortPageTests` and behaviour tests print `issues 0` |
| REQ-004 | Desk groups meetings as "Today", "Earlier this week", "Last week", then months, newest first, each with count and recorded length. A row is `TranscriberRowHeight.twoLine` 44 with title, start, length and "N open" where action items are open. The chosen row is a plain plate. | Layout tests print `issues 0`, picture |
| REQ-005 | The reading area shows title, facts, faces, the summary section, decisions and action items with "N open", then any further sections of the notes. Notes with none of them, an agenda or a transcript alone show as the present preview draws them. Copy summary, people links and a chosen upcoming event work as in the present preview. | Behaviour tests print `issues 0`, pictures |
| REQ-006 | A click on a checkbox flips that line with `MeetingNotesCheckbox.toggled` and saves it through `updateMeetingNotes` with the earlier text as guard. A refused save keeps the stored text and says so. Row and card counts follow at once. | Tests with a store of their own print `issues 0` |
| REQ-007 | Cards show a grid under "This week", "Last week" and months with count and length. A card has start and length on top, the title, two lines of summary and a foot with faces and "N open", or "All done" when it has action items and all are ticked. A card without action items shows neither. | Layout tests print `issues 0`, picture |
| REQ-008 | A click chooses a row or card. A double click or Return opens the meeting. The menu is the present meeting menu. "Open meeting", "Actions" and Move in the action bar act on the chosen one. A click on a strip card chooses the meeting and scrolls Desk or Cards to it. | Behaviour tests print `issues 0` |
| REQ-009 | Every function in the table "Where each present function lives in Desk and Cards" works. | `F FolderBrowserTests`, `F TranscriberActionPanelTests` and behaviour tests print `issues 0` |
| REQ-010 | Fluid scale: both views follow the window width through rem tokens, the size ladder and `TranscriberFluidLength`, and hold from the smallest window to 1920 points at 100, 150 and 200 percent. The Desk list takes `sidePanel`, 284 to 344, about 300 at 1120. The number of cards in a line comes from `TranscriberFluidLength.columns` with a named least card width and `cardGap`. Under `narrowBreakpoint` 760 the reading area folds away, a click opens the meeting and the grid takes one or two cards. In a narrow bar the count leaves first, then the switch and Filter take a second line. | Width tests print `issues 0`, pictures with `@scale90` and at 150 and 200 percent |
| REQ-011 | No search and no scroll is slower than before. Rows and cards are built lazily. Summary and open counts are read once per meeting and notes text and never per draw. | `PerformanceBudgetTests` prints `issues 0`, with the numbers before and after |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-012 | Keyboard: Up and Down walk rows. In Cards the four arrows walk the grid. Return opens, Command-K acts, Escape goes where it goes today. Tab reaches bar, list and checkboxes. VoiceOver reads group headings with sums, rows and cards with title, time, length and open count, and checkboxes with their state. | Accessibility tests print `issues 0` |
| REQ-013 | A view change and a scroll to a chosen meeting move without animation under Reduce Motion. | Motion test prints `issues 0` |
| REQ-014 | An empty library, an empty folder and a search without match show the present empty states. A long title ends in an ellipsis and reads in full on hover and to VoiceOver. A long summary stops at two lines in a card. Hundreds of meetings stay smooth. | Pictures and behaviour tests |
| REQ-015 | The picture run shows Desk, Cards, a search, an empty folder, a set filter and a narrow window. | `ScreenshotReferenceRenderTests` with `TRANSCRIBER_SCREENSHOT_RENDER=1` prints `issues 0` |
| REQ-016 | Feature catalog, playbook, design system and changelog describe the views and where each function went. | All checkers of `scripts/checks/` print `violations=0` |
| REQ-017 | Blocks the phase: the built page matches its approved drawings `meetings-1`, `meetings-4` in `../mockups/approved/`. Each state is drawn from the app at the size of the drawing with the same invented content, laid beside the drawing and judged by a reviewer who did not build it. A difference is repaired and drawn again, or accepted with a reason and its source. The operator sees the pairs and answers. | `python3 ../scripts/drawing-check.py check 030` prints `RESULT: PASSED` |
| REQ-018 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: Desk and Cards open from the switch.
- **SC-002**: No function of the present views and bars is missing.
- **SC-003**: The operator reads and ticks a task in an installed build without opening the meeting.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | A function behind "Filter" is not found | High | Chips show what is set and every row is also in the Actions panel |
| Risk | Ticking overwrites notes edited meanwhile | High | Save only against the earlier text |
| Risk | Reading notes for many cards slows scrolling | High | Cache per meeting and notes text, built lazily |
| Risk | Phase `008-folders-in-one-list` is built after this phase, so the folder page is missing at first | Low | Folders are managed in Icons, List and Columns, which stay behind "Views" until phase 008 is done |
| Dependency | Phases 001 and 002 | Medium | Built first |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: The grouping runs once per library change.

### Security

- **NFR-S01**: Everything stays on this Mac. A tick writes to the local library only.

### Reliability

- **NFR-R01**: A meeting with an unreadable start stands in a last group as today.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- No meeting, one meeting and hundreds.
- Notes with no summary section, a failed summary and a transcript only.
- A meeting that records now, one processing and one failed.
- A note with no recorded second shows no length.
- A week that starts on Sunday in the locale and the turn of the year.
- A tick while the meeting page of the same meeting is open in another window.
- Privacy on, a date range and a person filter at once in a narrow bar.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 21/25 | Two views, one bar and the move of many functions |
| Risk | 18/25 | A write path, speed and discoverability |
| Research | 7/20 | Read in the code |
| **Total** | **46/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- None. The operator settled the three old views. The planner settled the "Filter" button, see `implementation-summary.md`.
<!-- /ANCHOR:questions -->

