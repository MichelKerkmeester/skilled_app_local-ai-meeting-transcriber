---
title: "Feature Specification: Calendar day with the hours and the preparation"
description: "A calendar page shows one day with its hours at the left and preparation or open work at the right, with arrows, Today and a date picker."
trigger_phrases:
  - "calendar day view"
  - "day with preparation"
  - "calendar date picker"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Calendar day with the hours and the preparation

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | In Progress |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 6 of 33 |
| **Predecessor** | 005-meeting-transcript-player |
| **Successor** | 007-calendar-week-and-month |
| **Handoff Criteria** | The calendar page shell, the day range read and the date picker are in place for week and month |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 6** of the Build the approved page layouts specification.

**Scope Boundary**: A new calendar page with its day view, its page bar, its date picker and its sidebar entry. Week and month belong to phase 007. The Today band of the Meetings page does not change.

**Dependencies**:
- 001-shared-page-parts comes first
- 007 builds on the page shell and the range read of this phase

**Deliverables**:
- Calendar page with page bar and day view
- Calendar entry in the sidebar, the button in the Today header and the row in Actions
- A read of calendar events for any day range
- Date picker with week numbers and dots
- Tests, pictures and documents
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The operator wrote on 2026-12-26: "Its nice but i want to be able to also switch to week and month view and be able to pwgibste days, weeks, months, similar to calendar apps". The first pick on 2026-12-25 was "Combine b with c". On the first drawing the operator approved with the note "Improve design ...". The operator approved the redrawn calendar drawing on 2026-12-26 with the word "Approved". Asked on 2026-12-26 where to open the page, the operator answered "Both": the labelled Calendar button in the Today header with a row in Actions, and a Calendar entry of its own in the sidebar under Meetings.

### Problem Statement
The app shows today only, in the Today band of the Meetings page. A person cannot look at another day with its hours, cannot prepare for the next meetings from what was left open and cannot jump to a date. The app reads calendar events from now forward and at most three days ahead.

### Purpose
A person moves to any day, sees its meetings by the hour and reads beside them what to prepare or what was left open.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Run from the repository root on 2026-12-26.

```text
$ grep -n '.dictations, .insights, .meetings' app/native/sources/native-app/sidebar-order.swift
16:        .dictations, .insights, .meetings, .templates, .people, .meetingChat, .dictionary

$ grep -n 'rows.prefix(9), 1...9' app/native/sources/native-app/sidebar-order.swift
207:        return zip(rows.prefix(9), 1...9).map { ($0, TranscriberShortcut(String($1), .command)) }

$ grep -n 'return (known + defaults)' app/native/sources/native-app/sidebar-order.swift
26:        return (known + defaults).filter { seen.insert($0.rawValue).inserted }

$ grep -rn 'Hide from sidebar' app/native/sources/native-app | wc -l
       0

$ grep -rn 'case calendar' app/native/sources/native-app/app-state.swift | wc -l
       0

$ grep -n 'case sixHours\|case twelveHours\|case today =\|case twoDays\|case threeDays' app/native/sources/native-app/upcoming-meetings-window.swift
8:    case sixHours = 6
9:    case twelveHours = 12
10:    case today = 1
11:    case twoDays = 2
12:    case threeDays = 3

$ grep -n 'predicateForEvents(withStart: now, end: future' app/native/sources/native-app/calendar-monitor.swift
274:        let predicate = freshStore.predicateForEvents(withStart: now, end: future, calendars: nil)

$ grep -n 'resolve(dayCount: daysAhead)' app/native/sources/native-app/google-calendar-client.swift
174:        let resolvedDayCount = UpcomingMeetingsWindow.resolve(dayCount: daysAhead).dayCount
459:        let resolvedDayCount = UpcomingMeetingsWindow.resolve(dayCount: daysAhead).dayCount

$ grep -n 'static let todayShortcut' app/native/sources/native-app/meetings-list-layout.swift
555:    static let todayShortcut = TranscriberShortcut("t", .command)

$ grep -n 'meetingsByCalendarEventIDs(_' app/native/sources/transcriber-core/dictation-store.swift
2126:    public func meetingsByCalendarEventIDs(_ calendarEventIDs: Set<String>, seriesIDs: Set<String> = []) throws -> [MeetingRecord] {
```

There is no calendar page. The app reads the Mac calendar and connected Google and Microsoft accounts, but the Mac read starts at now and the windows stop at three days. The Google read clamps any larger count to one of those windows, so it needs a call of its own for a range. The sidebar numbers its seven rows from the top with Command 1 to 7, leaves Command 8 and 9 unused, adds a destination that a saved order does not know at the end and has no switch that hides one entry. The Microsoft client already takes a range. Recorded meetings are all in the store. Earlier meetings of a series are found by the series id, which the series of today already uses.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- A Calendar entry in the Library section of the sidebar, by default straight after Meetings and its folders, with icon, its own fixed key Command 8, count, drag order and compact rail form like the other entries.
- A labelled Calendar button in the Today header of Meetings and a Calendar row in Actions.
- A calendar page with a page bar: the date as title, a line with week number, recorded count and length, count to come and the next time, arrows, Today and the Day, Week and Month choice.
- Day view: hours at the left with every meeting as a block and a red line at the present time on today. Recorded and upcoming blocks differ, upcoming with a blue edge.
- Today at the right: "Prepare" with one card per meeting to come, its open tasks from the last meeting of the same series and the line "Last time". Only the next card carries Join. "Finished today" opens below.
- Another day at the right: "Left open" with one card per recorded meeting, open tasks with owner and due date and the summary line. The chosen card carries Open. "Nothing left open." when there is none.
- A date picker under the title with week numbers, a dot for recorded and upcoming, the chosen week marked and a Today button.
- Page bar keys as drawn: left and right move by a day, T returns to today, Return opens the chosen meeting and Command T joins.
- A read of calendar events for any range from the same calendars with the same filters.

### Out of Scope
- Week and month views, which phase 007 builds.
- Creating or editing events on this page.
- All-day events, which the app does not read.
- Past calendar events that were never recorded. A past day shows recorded meetings.
- Any change to reminders, automatic recording or the meeting-now overlay.
- A switch that hides one sidebar entry. No entry has one today.

### What changes for the person
- Nothing leaves the Meetings page. The Today band and its day line stay and its header gains the Calendar button.
- The sidebar gains the row Calendar, by default under Meetings and its folders.
- Calendar takes Command 8. Every page key a person uses today stays on its page.
- A person who reordered the sidebar keeps every row and every key. Calendar appears straight after Meetings, keeps Command 8 wherever it is moved and is left out of the row count.
- The calendar reads further than before only while the calendar page is open. Reminders keep the window chosen in Settings.
- Join on this page follows the join default of Settings, as the Today card does.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/app-state.swift` | Modify | A calendar destination and its chosen day |
| `app/native/sources/native-app/sidebar-order.swift` | Modify | Default place, section, label, icon, saved orders and count of the entry |
| `app/native/sources/native-app/design-system/organisms/sidebar-view.swift` | Modify | The count of the Calendar row |
| `app/native/sources/native-app/page-history-routing.swift` | Modify | Back and forward know the page |
| `app/native/sources/native-app/ui-inspection-server.swift` | Modify | The page can be opened by name |
| `app/native/sources/native-app/dashboard-root-view.swift` | Modify | Show the calendar page |
| `app/native/sources/native-app/meetings-today-overview.swift` | Modify | A labelled Calendar button in the Today header |
| `app/native/sources/native-app/meetings-view.swift` | Modify | Actions panel row and keys |
| `app/native/sources/native-app/controller.swift` | Modify | Range read, join and open from the page |
| `app/native/sources/native-app/calendar-monitor.swift` | Modify | Mac events for a range |
| `app/native/sources/native-app/google-calendar-client.swift` | Modify | Events for a range without touching the window cache |
| `app/native/sources/transcriber-core/dictation-store.swift` | Modify | Meetings that start within a range |
| `app/native/sources/native-app/design-system/organisms/date-field.swift` | Modify | Month grid with week numbers and dots |
| `app/native/sources/native-app/design-system/tokens/fluid.swift` | Modify | A page length for the hour column |
| `app/native/sources/native-app/calendar-page-view.swift` | Create | Page bar, day view and picker |
| `app/native/sources/native-app/calendar-page-model.swift` | Create | Pure rules: blocks, overlaps, cards, counts |
| `app/native/sources/native-app/calendar-range-query.swift` | Create | Range read and merge of the sources |
| `app/native/tests/transcriber-tests/calendar-page-model-tests.swift` | Create | Rules and ranges |
| `app/native/tests/transcriber-tests/calendar-page-state-shots.swift` | Create | Pictures of the states |
| `app/native/tests/transcriber-tests/sidebar-layout-tests.swift` | Modify | Every present key pinned, Calendar on Command 8 and the View menu |
| `app/native/tests/transcriber-tests/sidebar-section-order-tests.swift` | Modify | Library order and saved orders with Calendar |
| `app/native/tests/transcriber-tests/sidebar-state-shots.swift` | Modify | Sidebar pictures with the entry |
| `app/feature-catalog/app-shell/sidebar.md` | Modify | The entry and its count |
| `app/feature-catalog/app-shell/app-menus.md` | Modify | The View menu item for Calendar |
| `app/manual-testing-playbook/app-shell/sidebar.md` | Modify | Steps for the entry |
| `app/manual-testing-playbook/app-shell/sidebar-order.md` | Modify | Order with Calendar and unchanged keys |
| `app/design-system/README.md` | Modify | Command 8 for Calendar beside the present page keys |
| `app/feature-catalog/meetings-library/today-overview.md` | Modify | The Calendar button of the header |
| `app/feature-catalog/meeting-detection/calendar-access.md` | Modify | What the page reads |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/app-state.swift
app/native/sources/native-app/sidebar-order.swift
app/native/sources/native-app/design-system/organisms/sidebar-view.swift
app/native/sources/native-app/page-history-routing.swift
app/native/sources/native-app/ui-inspection-server.swift
app/native/sources/native-app/dashboard-root-view.swift
app/native/sources/native-app/meetings-today-overview.swift
app/native/sources/native-app/meetings-view.swift
app/native/sources/native-app/controller.swift
app/native/sources/native-app/calendar-monitor.swift
app/native/sources/native-app/calendar-meetings.swift
app/native/sources/native-app/google-calendar-client.swift
app/native/sources/native-app/microsoft-calendar-client.swift
app/native/sources/native-app/design-system/organisms/date-field.swift
app/native/sources/native-app/design-system/tokens/fluid.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-001 | The sidebar has a Calendar row in Library, by default straight after Meetings and its folders, with icon and label, chosen while the page shows. It moves by drag and by Move up and Move down, "Reset sidebar order" restores it, a saved order without it gets it after Meetings and the compact rail shows its icon. | `sidebar-layout-tests.swift` and `sidebar-section-order-tests.swift` print `issues 0` |
| REQ-002 | Calendar takes the fixed key Command 8, listed in the View menu and shown on hover and keyboard focus. It is left out of the row count, so every present key stays: by default Meetings 1, Templates 2, People 3, Dictionary 4, Dictations 5, Insights 6 and Chat 7. In a reordered sidebar each row keeps the number it has today and Calendar keeps 8 wherever it stands. | A test in `sidebar-layout-tests.swift` pins every present key for the default order and for reordered ones and prints `issues 0` |
| REQ-003 | A labelled button "Calendar" in the Today header of Meetings and a row "Calendar" in Actions open the page as the sidebar row does. The button stays in a narrow header. | Today band and action tests print `issues 0` |
| REQ-004 | The page bar shows the date as title, the facts line (week, recorded count and length, count to come and next time. The day before reads "Yesterday"), a previous and next arrow, Today and Day, Week and Month with Day chosen. Arrows move one day and Today returns. | Model tests print `issues 0` and the picture matches the drawing |
| REQ-005 | The left column shows the hours with each meeting as a block at its time and length, recorded and upcoming told apart by the blue edge, the chosen block marked and on today a red line with the time. | Model tests print `issues 0` |
| REQ-006 | Today shows "Prepare" with a card per meeting to come in time order: time, title, faces, open tasks of the last meeting of the series and "Last time". Only the next card has Join, or "Add to meetings" without a link. "Finished today, N meetings" opens a list. | Model tests print `issues 0` |
| REQ-007 | A day that is not today shows "Left open" for past days and "Prepare" for later days. A past card holds tasks with owner and due date, the summary line and "Open" on the chosen card, or "Nothing left open." Today shows a border and the page bar offers "Back to today" with T. | Model tests print `issues 0` |
| REQ-008 | The page reads only the range it shows, read only and with the permission the app already has. The data is what the app already reads: Mac calendar and connected accounts with disabled calendars, hidden events and the links-only choice applied, one entry per meeting and none for an event that is already a meeting. The upcoming lists, reminders and automatic recording do not change. | `calendar-meetings-tests.swift` and a test that compares the upcoming lists print `issues 0` |
| REQ-009 | A press on the date title opens a month picker under it: month and arrows, week numbers, a dot for recorded and for upcoming, the chosen day filled, its week marked, a legend and Today. A day press goes there, Return goes to the chosen date and Escape closes. | Picker and date field tests print `issues 0` |
| REQ-010 | Empty, long and many: no meetings, no calendar access, overlapping and odd-hour meetings, long names and many cards look as the edge cases say. | Tests of each case print `issues 0` |
| REQ-011 | Fluid scale: the page follows the window width, takes rem tokens, size ladder steps and `TranscriberFluidLength` for page lengths, and holds from the smallest window of 520 by 600 to 1920 points at 100, 150 and 200 percent. Below 760 unzoomed points the two columns stack with the cards first and the hours under them in one scroll. Below 600 the page bar wraps the view choice onto a second line. | A layout sweep test over window widths 520 to 1920 at the three zoom steps prints `issues 0` and `convention_check.py app` prints `violations=0` |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-012 | At rest the row shows the count of meetings still to come today and no count at zero. The count reads no calendar the app has not already read. | A sidebar accessory test prints `issues 0` |
| REQ-013 | Ticking a task writes to the note of its meeting as a task does today and the row keeps its new state after a restart. | A store test with its own file prints `issues 0` |
| REQ-014 | A failed account or missing access shows one line that names it, and the recorded meetings still show. | Tests with a failing fake transport print `issues 0` |
| REQ-015 | Keyboard and VoiceOver: Left and right move by day, T goes to today, Command T joins, Return opens, Tab reaches bar, blocks and cards. Each block reads title, time, state and length. The picker is a grid that reads each day with its dots. | Accessibility and key routing tests print `issues 0`, then one pass with VoiceOver by hand |
| REQ-016 | Reduce Motion: Changing the day and opening the picker happen without sliding. | A test of the motion choice prints `issues 0` |
| REQ-017 | No search and no scroll is slower than before, and no resize step costs more. | `performance-budget-tests.swift` and the window resize suite for page widths print `issues 0`, with the numbers before and after in the summary |
| REQ-018 | The picture run holds these states: today, another day with open tasks, an empty day, the open picker, no access, a narrow window and 200 percent. | The picture run with `TRANSCRIBER_SCREENSHOT_RENDER` writes one picture per state from `calendar-page-state-shots.swift` |
| REQ-019 | Documents and changelog are true: feature catalog, manual testing playbook, design system and the pending entry in `app/changelog/`. | `check_catalog_anchors.py` and `check_playbook_scenarios.py` print `violations=0` and `check_changelog_shape.py` passes |
| REQ-020 | Blocks the phase: the built page matches its approved drawings `today-1`, `today-4`, `today-5` in `../mockups/approved/`. Each state is drawn from the app at the size of the drawing with the same invented content, laid beside the drawing and judged by a reviewer who did not build it. A difference is repaired and drawn again, or accepted with a reason and its source. The operator sees the pairs and answers. | `python3 ../scripts/drawing-check.py check 006` prints `RESULT: PASSED` |
| REQ-021 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: A person opens the page from the sidebar, the Today header, Actions and the View menu.
- **SC-002**: Today, the day before and a day ten days ahead each show the meetings that the calendars and the library hold.
- **SC-003**: The upcoming events that drive reminders are the same before and after opening the page.
- **SC-004**: The operator uses the page on real calendars in the next installed version.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | The row count gives Calendar a number and moves the keys below it | High | Numbering skips Calendar and gives it a fixed Command 8. A test pins every present key for the default and a reordered sidebar |
| Risk | A saved sidebar order puts the new row at the end | Medium | The reader inserts Calendar after Meetings and a test holds it |
| Risk | A range read changes what reminders and automatic recording act on | High | The page holds its own answers. It writes none of the upcoming lists. A test compares them before and after |
| Risk | The same meeting shows twice from two calendars | High | The page runs the one existing decision on its own answers |
| Risk | A range read of an account is slow or fails | Medium | Recorded meetings show at once, events fill in and a failed account is named in one line |
| Dependency | Phase 001-shared-page-parts | High | Built first |
| Dependency | Calendar access | Medium | Without it the page shows recorded meetings and the access notice of the Today band |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: Moving by a day draws from memory when the range is cached and never blocks on the network.

### Security

- **NFR-S01**: Only calendar reads that the person allowed are made. No data goes anywhere else.

### Reliability

- **NFR-R01**: A read that fails keeps the last good answer and names the source.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- A saved order without Calendar shows it straight after Meetings. After a move it stays where the person put it.
- With no meeting to come today the row shows no count.
- The compact rail shows the icon with its name and key as help text.
- With the sidebar hidden the button, the Actions row and the View menu still open the page.
- A day without meetings shows the hours and "Nothing on this day".
- No calendar access shows recorded meetings and the access row with its button.
- Two meetings at the same time stand side by side and share the width.
- A meeting before 9:00 or after 18:00 widens the hours to whole hours that hold it.
- A meeting of ten minutes keeps a least height and its name.
- A long name is cut with a tail ellipsis and is whole in the card and the help text.
- Twenty cards scroll in the right column and the hours scroll on their own.
- A one-off event shows its card with the line "Nothing from before".
- A meeting across midnight shows on its start day.
- A change of the day or of the time zone moves the now line and the title.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 20/25 | New page, range read and picker |
| Risk | 19/25 | Calendar reads, duplicates and reminders |
| Research | 12/20 | Range reads of three sources |
| **Total** | **51/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- None.

### Decisions of the planner

- The entry stands in the Library section straight after Meetings and its folders and can be moved like the other rows. Reason: the operator asked for it under Meetings and the folders belong to Meetings.
- Its key is Command 8 and it is left out of the row count. Reason: no key a person uses today may move and Command 8 is the first one free.
- Its count is the meetings still to come today and none shows at zero. Reason: it is the number the day view calls to come and needs no new read.
- It has no hide switch of its own and follows the sidebar and the compact rail. Reason: no entry can be hidden one by one today.
- Its icon is the Phosphor calendar glyph. Reason: the sidebar draws every entry from that set.
- The page reads the range it shows, read only and with the permission the app has. Reason: reminders and automatic recording must stay as they are.
- Ticking a task writes to the note as a task does today. Reason: a task keeps one truth.
- A one-off event says that there is nothing from before. Reason: only the same series links an event to an earlier meeting for certain.
- A past event without a recording is not shown. Reason: a past day shows what the app holds.
<!-- /ANCHOR:questions -->

---

