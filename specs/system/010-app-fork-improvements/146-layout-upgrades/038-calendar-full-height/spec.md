---
title: "Feature Specification: Calendar day, week and month fill the window"
description: "The Calendar day and week fill the window height with blocks that show the text their height holds, seven equal week columns with day totals, a month that marks today by its number only, and a meeting pane that stands closed until a meeting is clicked."
trigger_phrases:
  - "calendar full height"
  - "calendar day week month fill window"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Calendar day, week and month fill the window

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | In Progress |
| **Created** | 2026-12-27 |
| **Branch** | `layout-cal` |
| **Parent Spec** | ../spec.md |
| **Phase** | 38 of 38 |
| **Predecessor** | 036-design-system-library by number. Built on phases 006 and 007 |
| **Successor** | None |
| **Handoff Criteria** | The five drawn states are built and drawn, the tests of this phase stand written, and the lane checker prints no FAIL |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 38** of the Build the approved page layouts specification.

**Scope Boundary**: The Calendar page in the day, week and month views, its meeting pane, and the shared detail pane variant and close button it uses. The Meetings, People and Dictionary pages keep their own panes and views.

**Dependencies**:
- 006-calendar-day-view gives the day hours, blocks, cards and picker
- 007-calendar-week-and-month gives the week grid, the month grid and the detail pane
- 036-design-system-library gives the design system folder shape

**Deliverables**:
- A day and a week that fill the window height
- Seven equal week columns with day totals and height decided block text
- A month that marks today by its number only and opens a day by its more line
- A meeting pane closed until a click, with its action at the top
- Tests, pictures and documents
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The approved calendar drawings `calendar-b-1`, `calendar-b-3`, `calendar-b-4`, `calendar-b-5` and `calendar-b-6` show a day and a week that fill the window, blocks that carry their people and folder, and a pane that stands beside the grid only for a chosen meeting. Picture 2 was not chosen.

### Problem Statement
The day and week draw fixed 56 point hours under a default 9 to 18 window, so a tall window leaves empty room and empty hours take the room meetings need. A block shows one line at every height. Weekend columns stand narrow. The week pane opens on a default meeting nobody chose.

### Purpose
The day and the week fill the window height. Each block shows the text its real height holds at the text zoom of the window. The pane stands closed until a meeting is clicked, and then reads as one shared panel with its action at the top.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Run from the repository root on the code before this phase.

```text
$ git grep -n 'static let hourHeight' HEAD -- app/native/sources/native-app/calendar-page-view.swift
1564:    static let hourHeight: CGFloat = 56

$ git grep -n 'defaultFirstHour\|defaultLastHour' HEAD -- app/native/sources/native-app/calendar-page-model.swift
392:    static let defaultFirstHour = 9
393:    static let defaultLastHour = 18

$ git grep -n 'weekendWidth: CGFloat = 48' HEAD -- app/native/sources/native-app/calendar-week-view.swift
332:    static let weekendWidth: CGFloat = 48

$ git grep -n 'defaultChosenID' HEAD -- app/native/sources/native-app/calendar-week-view.swift
28:        return snapshot.defaultChosenID
```

The hour height stands fixed at 56 points, the window opens at 9 and 18 on every day, weekend columns stand 48 points wide over the narrow breakpoint, and the week choice falls back to a default meeting.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Day and week fill the window height with an hour height that grows from a least of 56 points. Below that height the page scrolls. Empty hours at the start and end of a day stand outside the window, and meetings outside the normal hours widen it.
- Seven equal week columns. A day name carries under it the number of its meetings and their total time, and nothing when the day is empty.
- Block text levels by real height and text zoom, tall, medium and short. Tall shows the start to end time, the title over at most two lines, the people and the folder. Medium shows the time range and the title. Short shows the time and the title on one line. The day view shows the same levels with the summary and the open task count beside the title, and a join button on a coming meeting.
- No two blocks cover each other, at the same time or close together. The red present time label never covers an hour label.
- The month keeps its grid and entries. Today stands by its number in a filled circle only. A day gets no plate on hover, and a hovered day shows its state on its number only. A press on a day opens no pane. The more line and a meeting line open that day.
- The meeting pane stands closed in all three views until a meeting is clicked. Cross and Escape close it. It resizes with the shared pane divider and remembers its width. Its main action stands at the top under the facts, and nothing stands pinned at the foot.
- Every block, meeting line, day name, more line and button carries a visible hover state.
- The block colours stand in one palette place in the model.

### Out of Scope
- The Meetings, People and Dictionary pages.
- The drawing colours of the blocks. The colour file of this phase stands over them.
- The month entry cap of three meetings a day with a more line.
- Any change to the range reads, the calendar accounts or the stored settings.
- Dragging meetings to another time, creating or editing events, a year view and all-day events.

### What changes for the person
- The day shows its meetings as blocks across the full width instead of a cards column. The open tasks tick in the pane.
- The week columns stand equal with their day totals under their names.
- The month day press chooses the day for the bar and the keys. The more line, a meeting line, a double press and Return open the day.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/calendar-page-model.swift` | Modify | Block enrichment, counts, the hour window, the hour height, the text levels and the block palette |
| `app/native/sources/native-app/calendar-page-view.swift` | Modify | The full height day timeline, the day blocks, and the pane beside or over the grid |
| `app/native/sources/native-app/calendar-week-view.swift` | Modify | Equal columns, day totals, filled hours and the three text levels |
| `app/native/sources/native-app/calendar-month-view.swift` | Modify | Today by its number only, the number hover, and the more line and meeting lines as press targets |
| `app/native/sources/native-app/calendar-detail-pane.swift` | Modify | The meeting pane with its action at the top and its people and folder lines |
| `app/native/sources/native-app/calendar-copy.swift` | Modify | The pane width words and the open task counts |
| `app/native/sources/native-app/design-system/organisms/detail-pane.swift` | Modify | The shared close button and the top actions variant |
| `app/native/sources/native-app/design-system/molecules/close-button.swift` | Add | The shared close button in the same form as the Meetings lane |
| `app/native/sources/native-app/design-system/molecules/pane-divider.swift` | Modify | The stored width id of the calendar pane |
| `app/native/tests/transcriber-tests/calendar-page-model-tests.swift` | Modify | The hour height, equal columns, text levels, covering, chip, closed pane and month press cases |
| `app/native/tests/transcriber-tests/calendar-page-state-shots.swift` | Modify | Pictures of the five drawn states plus zoom, smallest window and wide window
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/calendar-page-model.swift
app/native/sources/native-app/calendar-page-view.swift
app/native/sources/native-app/calendar-week-view.swift
app/native/sources/native-app/calendar-month-view.swift
app/native/sources/native-app/calendar-detail-pane.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-001 | Day and week fill the window height. The hour height grows with the window from a least of 56 points, empty hours at the start and end of a day stand outside the window, meetings outside the normal hours widen it, and below the least hour height the page scrolls. | The hour height and trimmed window tests print `issues 0` and the pictures match the drawings |
| REQ-002 | Week columns stand equal at every width. A day name carries under it the number of its meetings and their total time, and nothing on an empty day. Today stands by its number in a filled circle. | The equal columns test and the week picture |
| REQ-003 | A block shows the text its real height holds at the text zoom. Tall shows the start to end time, the title over at most two lines, the people and the folder. Medium shows the time range and the title. Short shows the time and the title on one line. Text starts at the top left and no line stands cut through its middle. Meetings close together or at the same time never cover each other. | The text level and covering tests at 100, 150 and 200 percent, and the pictures |
| REQ-004 | The day block of a coming meeting shows the start to end time, the title, the people written out, the folder, its last time sentence, its open tasks and its join. A recorded meeting shows its one-line summary and open tasks. A line with no data stands absent. | The enrichment test and the day pictures |
| REQ-005 | The side panel stands closed in the day, the week and the month views until a meeting is clicked, with no fallback choice. Cross and Escape close it. It resizes with the shared pane divider and remembers its width. Its main action stands at the top under the facts and nothing stands pinned at the foot. | The closed pane test and the pictures with and without the pane |
| REQ-006 | The month keeps its grid and its cap of three meetings a day. Today is marked only by its number in a filled circle, never by a background of the day. A day gets no plate on hover, and a hovered day shows its state on its number only. A press on a day opens no panel. The more line opens that day. | The month press test and the month picture |
| REQ-007 | The red present time label never covers an hour label. | The chip test in the suite and the week probe |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-008 | Empty, long and many look as the edge cases say. | Tests of each case print `issues 0` |
| REQ-009 | Keyboard and VoiceOver: arrows, Return, Escape, T, D, W, M, Command T, Command J and Command K work as listed, each block reads title, times and kind, each day cell reads date and count, and Escape closes the pane in every view. | Key routing tests print `issues 0`, then one pass by hand in the running app |
| REQ-010 | Reduce Motion: changing view, moving a block choice and opening or closing the pane happen without sliding. | Source tests print `issues 0` for no animation and no transition in the calendar views |
| REQ-011 | The day block values are counted in the range read off the main thread, so a day change draws from standing values. No search and no scroll is slower than before. | The range read test prints `issues 0`. The joined run takes the budget numbers |
| REQ-012 | The picture run holds the five drawn states at 100 percent, the week and the day at 150 percent, the smallest window and 1920 points wide. | The lane run writes one picture per state from `calendar-page-state-shots.swift` |
| REQ-013 | Documents are true: feature catalogue, manual testing playbook and design system. The wanted changelog and code skill text stands in the lane handover file. | The catalog and playbook checkers print `violations=0` beside the lane checker |
| REQ-014 | Blocks the phase: the built page matches its approved drawings `calendar-b-1`, `calendar-b-3`, `calendar-b-4`, `calendar-b-5` and `calendar-b-6`. Each picture is opened beside its drawing and repaired. Picture 2 is not built. | The lane pictures stand in `live/cal/round-1` beside the drawings |
| REQ-015 | Blocks the phase: the design system describes the app as built. The changed detail pane and the new close button stand with entry, page, picture and index, and a place on the components screen. | The design system checks print `issues 0` |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: The day and the week fill the window height at every zoom, and scroll below the least hour height.
- **SC-002**: A person can reach every meeting of a day, a week and a month with the keyboard alone, and open its pane.
- **SC-003**: The operator tries the page in the running app. That try stands open in this packet.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | A month of many events is slow to draw | High | Cells draw at most three blocks from precomputed rows |
| Risk | A short block stands shorter than one line when the next meeting follows at once | Medium | The block stops before the next in its lane, and the level falls to short |
| Risk | The colour file lands apart from this packet | Medium | Every block colour stands in the one palette in the model |
| Dependency | Phase 006-calendar-day-view | High | Built and joined |
| Dependency | The Meetings lane close button and panel set | Medium | Same name and form in both worktrees, one copy at the join |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: Changing day, week or month draws from the cached range and reads the rest off the main thread. The summary sentence and open task count of every block are counted in that read.

### Security

- **NFR-S01**: Summaries and task counts are read in the range read that already loads the notes. No new read touches a store on the main thread.

### Reliability

- **NFR-R01**: A failed read keeps the last good answer and names the source.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- An empty day shows one hour line and its empty claim. An empty week shows its grid with no day totals.
- A month of five or six weeks fits the height or scrolls.
- More than three meetings on one day show three and "N more". The more line opens the day.
- Meetings at one time stand side by side in their day and week columns.
- A meeting with no summary and no open tasks shows neither line.
- A recording that is gone shows no Play.
- A long name is cut with a tail ellipsis, never through its middle.
- The first day of the week follows the calendar setting of the Mac.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 19/25 | Three views restyled and one pane set shared |
| Risk | 15/25 | Height decided text at every zoom |
| Research | 7/20 | Draws on phase 006 |
| **Total** | **41/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- The operator answer and the tries in the running app. They stand open in this packet.

### Decisions of the planner

- The week starts as the calendar setting of the Mac says. Reason: a person sees one week order everywhere.
- The pane opens only for a clicked meeting. Reason: a fallback meeting reads as a choice nobody made.
- A press on a month day chooses it without a pane, and the more line opens it. Reason: the month stays a grid, and the day view holds the hours.
- The day cards give their place to the day blocks and the pane. Reason: the drawing shows one full width timeline, and the pane holds the tasks.
<!-- /ANCHOR:questions -->

---

