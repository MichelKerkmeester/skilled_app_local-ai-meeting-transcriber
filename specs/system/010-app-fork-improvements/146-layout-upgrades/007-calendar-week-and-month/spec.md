---
title: "Feature Specification: Calendar week and month with a detail pane"
description: "The calendar page gets a week view and a month view with a pane that shows the chosen meeting or day, moved through by keys."
trigger_phrases:
  - "calendar week and month"
  - "calendar week view"
  - "calendar month view"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Calendar week and month with a detail pane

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
| **Phase** | 7 of 33 |
| **Predecessor** | 006-calendar-day-view |
| **Successor** | 008-folders-in-one-list |
| **Handoff Criteria** | Week and month draw from the page model of phase 006 and pass its suites |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 7** of the Build the approved page layouts specification.

**Scope Boundary**: The Week and Month choices of the calendar page and their panes. The day view and the date picker belong to phase 006.

**Dependencies**:
- 001-shared-page-parts comes first
- 006 gives the page, its bar, the range read, the picker and the model

**Deliverables**:
- Week view with a meeting pane
- Month view with a day pane
- Key moves, tests, pictures and documents
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The operator wrote on 2026-12-26: "Its nice but i want to be able to also switch to week and month view and be able to pwgibste days, weeks, months, similar to calendar apps". On the first drawing the operator approved with the note "Improve design ...". The operator approved the redrawn calendar drawing on 2026-12-26 with the word "Approved".

### Problem Statement
The app has no week or month view. A person cannot see how a week or a month is filled, cannot open a past meeting from a date and cannot see what comes later than three days.

### Purpose
A person sees a week or a month of meetings, picks one and reads or acts on it in a pane beside the grid.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Run from the repository root on 2026-12-26.

```text
$ grep -rln 'struct TranscriberCalendarCell\|struct TranscriberCalendarHeatmap:' app/native/sources/native-app/design-system/organisms
app/native/sources/native-app/design-system/organisms/calendar-heatmap.swift
app/native/sources/native-app/design-system/organisms/date-field.swift

$ grep -rn 'WeekView\|MonthView\|weekOfYear' app/native/sources/native-app | grep -v 'meetings-list-layout\|insights\|heatmap' | wc -l
       0

$ grep -n 'static let sidePanel\|static let sideColumn' app/native/sources/native-app/design-system/tokens/fluid.swift
52:    static let sideColumn = TranscriberFluidLength(minimum: TranscriberBrowserMetrics.tightPlaces, share: 0.25,
55:    static let sidePanel = TranscriberFluidLength(minimum: TranscriberBrowserMetrics.compactPreview, share: 0.3,

$ grep -n 'var visibleUpcomingCalendarEvents\|var todayBandEvents' app/native/sources/native-app/app-state.swift
360:    var todayBandEvents: [UnifiedCalendarEvent] {
373:    var visibleUpcomingCalendarEvents: [UnifiedCalendarEvent] {
```

The app holds a month grid for the date field and a heat map for dictated words. Neither shows meetings by time. It has no week or month view. The upcoming lists reach three days at most, so these views need the range read of phase 006.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Week view: seven day columns headed by day and date with today circled, hours at the left, meeting blocks with time and name, the now line and weekend columns narrower.
- Week pane: title, date, time, length and state, faces, then "Summary" and open tasks with "Open meeting" and "Play" for a recorded meeting, or "Last time" and "still open" with "Join" for one to come.
- A press on a day opens the pane. Return or a double click opens the day.
- Month view: weeks as rows with days of the other months dimmed, at most three meetings a day and "N more", the chosen day marked and today circled.
- Month pane: the chosen day with "Recorded" and "To come" lists and a Join button for the next meeting.
- Moving: left and right move by week or month, up, down, left and right move the choice in the grid, Return opens the meeting or the day, T goes to today, D, W and M change the view.

### Out of Scope
- Dragging meetings to another time.
- Creating or editing events.
- A year view.
- All-day events.
- Short names made by the app. A long name is cut, not rewritten.

### What changes for the person
- Nothing is removed from the app. These are new views of the calendar page.
- Week and month show names cut to the column, with the whole name in the pane and the help text.
- A week gives a short meeting a little more height than its time and a month shows at most three meetings a day.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/calendar-page-view.swift` | Modify | Week and month views and their panes, made by phase 006 |
| `app/native/sources/native-app/calendar-page-model.swift` | Modify | Week and month rows, overlaps, count lines and key moves, made by phase 006 |
| `app/native/sources/native-app/design-system/tokens/fluid.swift` | Modify | Uses the side panel role for the pane |
| `app/native/sources/native-app/controller.swift` | Modify | Open, play and join from the pane |
| `app/native/tests/transcriber-tests/calendar-page-model-tests.swift` | Modify | Week, month and moves |
| `app/native/tests/transcriber-tests/calendar-page-state-shots.swift` | Modify | Pictures of the views |
| `app/feature-catalog/meetings-library/today-overview.md` | Modify | Calendar views |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/design-system/tokens/fluid.swift
app/native/sources/native-app/controller.swift
app/native/sources/native-app/calendar-meetings.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-001 | Week view shows seven day columns, starting on the day the calendar setting of the Mac says, with day and date heads and today circled, hours at the left, each meeting as a block with time and name at its time, the now line in today and narrower weekend columns. The title shows month and year and the facts line shows week, dates, recorded count and length and count to come. | Model tests print `issues 0` and the picture matches the drawing |
| REQ-002 | The week pane reads in one order: title, date with time and length and state, faces, "Summary" or "Last time", open tasks, then "Open meeting" and "Play" when recorded or "Join" when to come. | Model and action tests print `issues 0` |
| REQ-003 | Month view shows week rows that start on the day the calendar setting of the Mac says, days of other months dimmed, each day with at most three meetings and "N more", today circled and the chosen day marked. | Model tests print `issues 0` |
| REQ-004 | The month pane shows the chosen day with "Recorded" and "To come" rows of time, title, length, faces and for the next one "in N minutes", and a "Join" button for the next meeting. | Model tests print `issues 0` |
| REQ-005 | Left and right move by week or month, arrows move the choice inside the grid, a press on a day opens the pane, Return or a double click opens the day, Return opens the meeting in week, T goes to today, D, W and M switch views and Command T joins. | Key routing and move tests print `issues 0` |
| REQ-006 | Calendar data is the merged data of phase 006, with the same filters and no second entry per meeting. The upcoming lists do not change. | `calendar-meetings-tests.swift` and the compare test print `issues 0` |
| REQ-007 | Fluid scale: the page follows the window width, takes rem tokens, size ladder steps and `TranscriberFluidLength` for page lengths, and holds from the smallest window of 520 by 600 to 1920 points at 100, 150 and 200 percent. Below 760 unzoomed points the pane folds away and opens over the grid from a chosen meeting or day. When a day column is under its least width a block shows the start time only. Below 600 weekend columns become the same width as the others and the month shows a count per day. | A layout sweep test over window widths 520 to 1920 at the three zoom steps prints `issues 0` and `convention_check.py app` prints `violations=0` |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-008 | Empty, long and many look as the edge cases say. | Tests of each case print `issues 0` |
| REQ-009 | Keyboard and VoiceOver: Arrows, Return, T, D, W, M and Command T work as listed, each block reads title, day, time and state, each day cell reads date and count, and the pane reads after the grid. | Accessibility and key routing tests print `issues 0`, then one pass with VoiceOver by hand |
| REQ-010 | Reduce Motion: Changing view, week or month and opening the pane happen without sliding. | A test of the motion choice prints `issues 0` |
| REQ-011 | No search and no scroll is slower than before, and no resize step costs more. | `performance-budget-tests.swift` and the window resize suite for page widths print `issues 0`, with the numbers before and after in the summary |
| REQ-012 | The picture run holds these states: week with a recorded and with a coming meeting, month with the day pane, a busy day, the picker over the week, a narrow window and 200 percent. | The picture run with `TRANSCRIBER_SCREENSHOT_RENDER` writes one picture per state from `calendar-page-state-shots.swift` |
| REQ-013 | Documents and changelog are true: feature catalog, manual testing playbook, design system and the pending entry in `app/changelog/`. | `check_catalog_anchors.py` and `check_playbook_scenarios.py` print `violations=0` and `check_changelog_shape.py` passes |
| REQ-014 | Blocks the phase: the built page matches its approved drawings `today-2`, `today-3` in `../mockups/approved/`. Each state is drawn from the app at the size of the drawing with the same invented content, laid beside the drawing and judged by a reviewer who did not build it. A difference is repaired and drawn again, or accepted with a reason and its source. The operator sees the pairs and answers. | `python3 ../scripts/drawing-check.py check 007` prints `RESULT: PASSED` |
| REQ-015 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: A week and a month show the same meetings as their days.
- **SC-002**: A person can reach every meeting of a month with the keyboard alone.
- **SC-003**: The operator uses both views on real calendars in the next installed version.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | A month of many events is slow to draw | High | Cells draw at most three blocks from precomputed rows |
| Risk | Narrow columns cut every name | Medium | Below a least column width a block shows the start time and the pane holds the name |
| Risk | A six week month does not fit a low window | Medium | The grid scrolls down and row height keeps a floor |
| Dependency | Phase 006-calendar-day-view | High | Built first |
| Dependency | Packet 144-resizable-panels | Low | If built first, the pane takes its divider |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: Changing week or month draws from the cached range and reads the rest off the main thread.

### Security

- **NFR-S01**: Summaries and tasks are read only for the chosen meeting.

### Reliability

- **NFR-R01**: A failed read keeps the last good answer and names the source.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- An empty week shows the grid and the pane says "Nothing this week".
- A month of five or six weeks fits the height or scrolls.
- Three meetings and more on one day show three and "N more". A press on it opens the day.
- Meetings at one time stand side by side in the week column.
- A meeting with no summary shows the tasks only. One with neither shows "Nothing left open."
- A recording that is gone shows no Play.
- A long name is cut with a tail ellipsis.
- The first day of the week follows the calendar setting of the Mac.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 19/25 | Two views, two panes and key moves |
| Risk | 15/25 | Density and narrow columns |
| Research | 7/20 | Draws on phase 006 |
| **Total** | **41/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- None.

### Decisions of the planner

- The week starts as the calendar setting of the Mac says. Reason: a person sees one week order everywhere.
- A press on a day opens the pane and Return or a double click opens the day. Reason: a single press must not leave the month.
- The week pane opens on the next meeting to come, else on the last recorded one of the week. Reason: the pane is never empty in a week with meetings.
<!-- /ANCHOR:questions -->

---

