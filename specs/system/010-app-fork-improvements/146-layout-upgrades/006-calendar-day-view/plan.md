---
title: "Implementation Plan: Calendar day with the hours and the preparation"
description: "A calendar page over recorded meetings and a separate range read of the calendars."
trigger_phrases:
  - "calendar day view plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Calendar day with the hours and the preparation

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | None new. Events stay in memory and meetings in the store |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
The page keeps its own calendar answers for the shown range and runs the present merge rule on them. Recorded meetings come from the store. Pure rules place blocks and build cards.

### Reused parts

- `CalendarAnswers` and `CalendarMeetings.decide` for merging copies from several calendars.
- `CalendarMonitor` event mapping and filters, the disabled calendars, hidden events and the links-only choice of `AppState`.
- `TodayOverviewLogic` day window, `CalendarMeetings.isStored` for events already recorded and `TodayEventPrimary` for Join.
- `MeetingNotesStructure` for open tasks, `meetingsByCalendarEventIDs` for the series and the access notice of the Today band.
- The month grid of `date-field.swift` and the segmented control of the design system.

### Sizes

The drawing is made for a 1120 point frame. Each size maps to a named step.

| Drawing | Step or role |
|---|---|
| Frame content 924 wide, hour column 400 | A new `TranscriberFluidLength` role from 320 to 440 at 43 percent |
| Preparation list | The rest, at least 400 where the window has room |
| Hour 56 high, gutter 64 | Named constants of the day view |
| Block text 12 and 11 | Type steps 12 and 11 |
| Title 20, card title 14 | Type steps 20 and 14 |
| Card padding 12, card gap 8 | `spacing12` and `spacing8` |
| Card head 28, buttons 28 | Regular control 28 |
| Faces 22 | Face beside a name 22 |
| Picker day 28, week row 32 | Regular control 28 and menu row 32 |
| Picker 290 wide | Named constant of the picker |
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] Problem statement clear and scope documented
- [ ] Success criteria measurable
- [ ] The sidebar suites pass on the present head

### Definition of Done
- [ ] All acceptance criteria met
- [ ] The suites of the changed files print `issues 0`
- [ ] All checkers print `violations=0`
- [ ] This packet passes strict validation
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Pure rules over two sources with plain views

### Key Components
- **Sidebar entry**: a `calendar` destination in `SidebarOrder`, inserted after Meetings for saved orders, with the fixed key Command 8 and left out of the row count, with a count from the upcoming events the app already holds.
- **Range query**: events of the shown days from the Mac and accounts, merged, never written to the upcoming lists.
- **Page model**: recorded meetings plus events for a day, blocks with columns for overlaps, cards and counts.
- **Page bar**: title, facts, arrows, Today and view choice, shared with phase 007.
- **Date picker**: the month grid with week numbers and dots.

### Data Flow
The chosen day asks the store and the range query. The model merges them, drops events already stored and builds blocks and cards. Actions go through the controller to join, open or save a task.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| Sidebar | Six page rows and Chat numbered | Add Calendar outside the row count, every present key stays | `sidebar-layout-tests.swift`, `sidebar-section-order-tests.swift` |
| View menu | One item per numbered row | Gains Calendar after the numbered items | `sidebar-layout-tests.swift` |
| Switches over the destinations | Every destination handled | Add the calendar case | The compile |
| Upcoming lists | Reminders and overlay | unchanged | A test compares them |
| Today band | Today on Meetings | Gains the Calendar button, rest unchanged | `today-band-tests.swift` |
| Google client | Window reads with sync tokens | Range call apart | `google-calendar-tests.swift` |
| Store | Meeting reads | Range query added | Store test with its own file |

Required inventories:
- Every switch over `DashboardTab` and every test that pins the number or order of sidebar rows.
- Every reader of the upcoming lists.
- Every place that opens or joins a meeting from a calendar event.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Setup: check how the merge rule takes a second set of answers.
2. Sidebar destination, saved order, key and count with their tests.
3. Range query and store query with tests.
4. Page model and tests.
5. Page bar and day view.
6. Date picker.
7. Narrow windows, keyboard, VoiceOver, pictures and documents.

The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Sidebar | Default place, saved orders, every present key, Command 8, View menu, count, rail | `sidebar-layout-tests.swift`, `sidebar-section-order-tests.swift`, `responsive-sidebar-tests.swift`, `standard-menu-shortcut-tests.swift`, `sidebar-state-shots.swift` |
| Unit | Blocks, overlaps, cards, counts, days across midnight | `calendar-page-model-tests.swift` |
| Regression | Merge, filters, Today band, date field | `calendar-meetings-tests.swift`, `disabled-calendar-filter-tests.swift`, `today-band-tests.swift`, `date-field-calendar-tests.swift` |
| Accounts | Range reads with a fake transport | `google-calendar-tests.swift`, `microsoft-calendar-client-tests.swift` |
| Performance | Day change and resize | `performance-budget-tests.swift`, `window-resize-page-widths-tests.swift` |
| Visual | Today, another day, picker, narrow | `calendar-page-state-shots.swift` |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| Phase 001-shared-page-parts | Internal | Planned | No shared page bar |
| Calendar access and accounts | External | Set by the person | Page shows recorded meetings only |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: reminders change, a meeting shows twice or the Meetings page gets slower.
- **Procedure**: Revert the commits of this phase. The Today band and the calendar reads return to their former form.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► Implementation ──► Verification
```

| Phase | Depends On | Blocks |
|---|---|---|
| Setup | Phase 001 | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Close |
<!-- /ANCHOR:phase-deps -->

---

