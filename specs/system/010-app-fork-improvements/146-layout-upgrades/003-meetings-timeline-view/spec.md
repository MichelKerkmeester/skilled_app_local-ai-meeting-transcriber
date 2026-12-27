---
title: "Feature Specification: Phase 3: meetings-timeline-view"
description: "A Timeline view of the Meetings page shows two weeks on one clock beside Desk and Cards."
trigger_phrases:
  - "meetings timeline view"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Phase 3: meetings-timeline-view

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, approved layout with one drawing question open |
| **Status** | In Progress |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 3 of 33 |
| **Predecessor** | 002-meetings-day-timeline |
| **Successor** | 004-meeting-notes-outline |
| **Handoff Criteria** | Timeline opens, shows two weeks and leaves the other views as they were |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 3** of the Build the approved page layouts specification.

**Scope Boundary**: One more view of the Meetings page, built after 001, 002 and 030. Every other view stays as it is.

**Dependencies**:
- Phase `001-shared-page-parts`
- Phase `002-meetings-day-timeline` for the card and lane rules
- Phase `030-meetings-desk-and-cards`, built before this one, for the page bar, the text switch and the reading area
- The round 6 drawing of Meetings, approved on 2026-12-26

**Deliverables**:
- A Timeline segment in the view switch
- Two weeks as day rows on one hour axis
- Cards with lanes, the chosen time on the axis and the detail pane
- Tests, pictures and documents
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

In round 2 the operator asked: "Where is the timeline tho". In round 4 he approved Meetings with the note: "I want a AND BA BUT calendar timeline view looks bit sketchy still. Improve design ...".

The operator approved the round 6 drawing of Meetings on 2026-12-26 with the word "Approved".

### Problem Statement
The Meetings browser has the views Icons, List and Columns, and phase 030 adds Desk and Cards. All of them list meetings in order. None shows when in a day a meeting was, how long it took or where two overlap. The former Timeline page was replaced by the activity feed.

### Purpose
The person sees two weeks of meetings on one clock and reads any of them without leaving the page.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

```text
$ git rev-parse --short HEAD
52b693e8a

$ git grep -n -A1 'enum FolderBrowserViewMode' -- app/native/sources/native-app/meetings-list-layout.swift
app/native/sources/native-app/meetings-list-layout.swift:1717:enum FolderBrowserViewMode: String, CaseIterable, Hashable, Codable, Sendable {
app/native/sources/native-app/meetings-list-layout.swift-1718-    case icons, list, columns

$ git grep -n 'case desk\|case cards\|case timeline' -- app/native/sources/native-app/meetings-list-layout.swift app/native/sources/native-app/meetings-view.swift || echo 'no match'
no match

$ git grep -n -B1 'var todayBandEvents' -- app/native/sources/native-app/app-state.swift
app/native/sources/native-app/app-state.swift-359-    /// the band never calls a day over that still has a meeting.
app/native/sources/native-app/app-state.swift:360:    var todayBandEvents: [UnifiedCalendarEvent] {

$ git grep -n 'let store = try? JSONDecoder().decode(FolderBrowserStore.self' -- app/native/sources/native-app/meetings-list-layout.swift
app/native/sources/native-app/meetings-list-layout.swift:1884:              let store = try? JSONDecoder().decode(FolderBrowserStore.self, from: data) else {
```

At this commit three views exist and none is named Desk, Cards or Timeline. The band reads the events of today and the days after it. A stored view setting that cannot be decoded resets all stored folder view settings.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- A segment named Timeline after Desk and Cards, with Control-Command-6 and a row in the Actions panel.
- The current and the previous calendar week of the place shown, newest day first, without paging.
- One hour axis for all day rows, cards at their start with a length bar and lanes for overlaps.
- A pane with summary, decisions, action items and Open meeting.
- The chosen time shown on the axis and as a column.
- No day strip above Timeline, as in the approved drawing.

### Out of Scope
- Removing or renaming any other view. Icons, List and Columns go in the last step of phase 008.
- Removing the Today band. It stays in every other view, so packet `145-layout-proposals` holds.
- Weeks older than the previous one, and calendar events beyond what the app holds today. The way back beyond two weeks is Desk and Cards.
- Dragging a meeting onto a folder inside Timeline.

### What the drawing shows

| Element | Content and order |
|---|---|
| Axis row | "Hours", then hour labels, the time of now in coral under it and the chosen range, such as "15:15 to 16:00" |
| Week heading | "This week" at the left and "Week 50 · 6 recorded, 3h 15m · 5 to come" at the right, then "Last week" with its own figures |
| Day row | Weekday or "Today" over the date, then the lanes. Today is tinted. Days without a meeting are left out |
| Card | Title, then start and length, with the length bar. The next event shows "in 25 min" and Join |
| Detail pane | Title, date, time, length and folder, faces, the summary, decisions and action items of the notes, then Open meeting |

The approved drawing has no day strip over Timeline. Today has its own row there with Join and the current time.

### What changes for the person
- The view switch gains a third text segment, Timeline.
- Inside Timeline the day strip is not shown. Today is a row with Join, Stop and the current time. The strip stays in every other view.
- Once phase `008-folders-in-one-list` is done, the icon grid and browsing folders in columns are gone. Icons, List, Columns and the "Views" button go with them.
- Inside Timeline the header line of the strip is not shown, with its counts and next event of a later day. The fold and the row count are untouched.
- Inside Timeline no folder rows or tiles show. Folders open through the sidebar, the path row and the Folders page.
- Inside Timeline the order is time. Sort rests and says so.
- Inside Timeline only two weeks show. Older meetings stay in Desk, Cards and search.
- Days without a meeting have no row.
- The Timeline pane shows summary, decisions and action items. The whole notes, the transcript, the agenda, the template and the copy button are not in it. Open meeting and Desk show them, and Shift-Command-C still copies.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/meetings-timeline-layout.swift` | Create | Pure rules: weeks, day rows, lanes, figures |
| `app/native/sources/native-app/meetings-timeline-view.swift` | Create | The view |
| `app/native/sources/native-app/meetings-list-layout.swift` | Modify | The Timeline view mode |
| `app/native/sources/native-app/meetings-view.swift` | Modify | Switch, panel, keys, pane and the hidden strip |
| `app/native/sources/native-app/meetings-today-timeline-layout.swift` | Modify | Lane and hour rules shared with phase 002 |
| `app/native/tests/transcriber-tests/meetings-folder-browser-tests.swift` | Modify | View mode and switch |
| `app/native/tests/transcriber-tests/meetings-state-shots.swift` | Modify | Pictures |
| `app/native/tests/transcriber-tests/performance-budget-tests.swift` | Modify | Timeline steps |
| `app/feature-catalog/meetings-library/folder-browser.md` | Modify | The Timeline view |
| `app/manual-testing-playbook/meetings-library/folder-browser.md` | Modify | Steps |
| `app/changelog/` | Modify | The pending entry |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/meetings-list-layout.swift
app/native/sources/native-app/meetings-view.swift
app/native/sources/native-app/app-state.swift
app/native/sources/native-app/design-system/molecules/segmented-control.swift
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
| REQ-001 | Timeline is the third text segment of the switch of phase 030, after Desk and Cards, with Control-Command-6 and a row in the Actions panel. It is picked per place like the other views. No other view changes. Until phase `008-folders-in-one-list` is done, Icons, List and Columns stay behind the "Views" button. Its last step removes the three views and the button. | `F FolderBrowserTests` prints `issues 0` |
| REQ-002 | Rows are the days of the current and previous calendar week of the locale that hold a meeting or an event, newest first, under the two week headings with week number, recorded count and length and the number to come. The folder scope, search, person and date filters apply. | Layout tests print `issues 0` |
| REQ-003 | All rows share one hour axis, the default 8 to 18 widened to fit every entry of both weeks. A card starts at its time, carries a length bar and is `TranscriberRowHeight.list` 36 high. Overlapping cards take further lanes 4 apart and the row grows. No meeting is hidden. | Layout tests print `issues 0`, picture |
| REQ-004 | A click chooses a card: raised plate, strong edge, its range on the axis and a faint column through all rows, and the pane shows it. A double click or Return opens the meeting. An upcoming event is chosen and never joined by a click. The next event has Join with the same action and rules as the band. The card menu is the menu of the list row. | Behaviour tests print `issues 0` |
| REQ-005 | The pane shows the title, date, time, length, folder and faces, then summary, decisions, action items and a pinned "Open meeting" button, with the reading parts of phase 030. Ticking an action item works as in Desk. Notes with none of the three sections show their text in their place. Its width is `TranscriberFluidLength.sidePanel`, about 300 at 1120. An upcoming event shows the present event preview. With nothing to choose it shows the present nothing selected state. | Behaviour tests print `issues 0`, picture |
| REQ-006 | No day strip is drawn above Timeline. Today has its own row with Join on the next event, Stop on a live recording with its warning, the current time and the card menu with capture mode. Command-T and Command-L work as in the other views. The calendar access notice stays above the axis. The strip returns with the stored height in every other view. | Behaviour tests and `F TodayOverviewTests` print `issues 0` |
| REQ-007 | Fluid scale: the view follows the window width through rem tokens, the size ladder and `TranscriberFluidLength`, and holds from the smallest window to 1920 points at 100, 150 and 200 percent. The day column has a named width. An hour has a named least width, below which the lanes and axis scroll sideways with the day column pinned. Under `TranscriberPageGrid.narrowBreakpoint` 760 the detail pane folds away and a click opens the meeting. The switch takes its compact size in a tight page bar. | Width tests print `issues 0`, pictures with `@scale90` and at 150 and 200 percent |
| REQ-008 | No search and no scroll is slower than before. Only visible day rows are built, and the rows are worked out once per library change. | `PerformanceBudgetTests` prints `issues 0`, with the numbers before and after |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-009 | Keyboard: Up and Down step through meetings across days, Left and Right within a day, Return opens, Escape goes where it goes today. VoiceOver reads week and day headings, then each card with title, start, length and state in time order. The hour lines are hidden from it. | Accessibility tests print `issues 0` |
| REQ-010 | A week with no entry keeps its heading with "No meetings". With none in both weeks the view says so and that older meetings stand in the other views. A search whose matches are older says how many are older.  | Layout tests print `issues 0` |
| REQ-011 | A long title ends in an ellipsis and reads in full on hover and to VoiceOver. Twelve meetings on one day stay readable and reachable. | Pictures |
| REQ-012 | Any scroll to a chosen card moves without animation under Reduce Motion. | Motion test prints `issues 0` |
| REQ-013 | The picture run shows two weeks, an older chosen meeting with its range, an empty place, a search and a narrow window. | `ScreenshotReferenceRenderTests` with `TRANSCRIBER_SCREENSHOT_RENDER=1` prints `issues 0` |
| REQ-014 | Feature catalog, playbook, design system and changelog describe Timeline. | All checkers of `scripts/checks/` print `violations=0` |
| REQ-015 | Blocks the phase: the built page matches its approved drawings `meetings-6`, `meetings-7` in `../mockups/approved/`. Each state is drawn from the app at the size of the drawing with the same invented content, laid beside the drawing and judged by a reviewer who did not build it. A difference is repaired and drawn again, or accepted with a reason and its source. The operator sees the pairs and answers. | `python3 ../scripts/drawing-check.py check 003` prints `RESULT: PASSED` |
| REQ-016 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: Two weeks on one clock open from the view switch.
- **SC-002**: Every other view and the strip in it behave as before.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | A function of the strip is missed in Timeline | Medium | Join, Stop, capture mode, the keys and the calendar notice are each a requirement |
| Risk | A wide hour range makes cards narrow | Medium | Least hour width and sideways scroll |
| Risk | An older build drops the folder view settings when it reads the new view | Medium | Tolerant decoding of phase 030, and the changelog says it |
| Risk | Week figures differ from the activity feed | Low | One count rule, tested |
| Dependency | Go-ahead of the operator to build | High | The drawing is approved. Building starts only on his word |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: Rows are computed off the draw path and reused while the library stands.

### Security

- **NFR-S01**: Everything is read from the library and calendar already on this Mac. Nothing is sent.

### Reliability

- **NFR-R01**: A meeting with an unreadable start time is left out of Timeline and stays in the other views.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- No meeting at all and one meeting.
- A note with no recorded second has a card with no bar.
- A meeting that crosses midnight stands on its start day and ends at the edge.
- A week that starts on Sunday in the locale.
- The turn of the year in the week number.
- A day with more lanes than the window is high.
- A recording that runs now grows its bar each minute.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 17/25 | One view, one layout file and the switch |
| Risk | 13/25 | Stored view setting and speed |
| Research | 7/20 | Widths need pictures |
| **Total** | **37/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- None. The planner settled the hidden strip, the text switch, the pane content and the two weeks without paging, see `implementation-summary.md`.
<!-- /ANCHOR:questions -->

