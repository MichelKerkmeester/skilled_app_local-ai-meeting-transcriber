---
title: "Implementation Plan: Calendar day, week and month fill the window"
description: "Pure layout rules in the model, three views drawn from them, and one shared pane set."
trigger_phrases:
  - "calendar full height plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Calendar day, week and month fill the window

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | None new |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
The model carries the hour window, the hour height, the block heights, the text levels and the block colours as pure values. The day, week and month views draw from them. The meeting pane is the shared detail pane with its actions at the top, the shared close button and the shared pane divider at a remembered width.

### Reused parts

- The shared detail pane and its head, extended by its top actions variant.
- The shared close button of the Meetings lane and the shared pane divider with its width store.
- The page bar, range query, picker and model of phases 006 and 007.
- The join, open and play actions of the controller and the playback model.

### Sizes

The drawing is made for a 1120 point frame. Each size maps to a named step.

| Drawing | Step or role |
|---|---|
| Pane 300 wide | `TranscriberFluidLength.sidePanel`, stored width inside 240 to 480 |
| Hour height from 56 | The least hour height split over the shown hours |
| Week gutter 60 | Named constants shared with the day view |
| Month weekend columns 28 | Named constant of the month view |
| Block text 12 and 11 | Type steps 12 and 11, line heights at the zoom |
| Week head 44 | The name line over its count line |
| Month cell padding 4 | `spacing4` |
| Pane title 20, section 14, body 13 | Type steps 20, 14 and 13 |
| Buttons 28 | Regular control 28 |
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [x] Problem statement clear and scope documented
- [x] The approved drawings stand in the lane folder
- [x] The shared close button stands in the Meetings worktree to copy its form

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
One page model, three views

### Key Components
- **Layout rules**: the hour window, the filled hour height, block heights with the next block stop, and tall, medium and short levels at a zoom.
- **Day blocks**: the full width timeline with summaries, task counts and join buttons.
- **Week columns**: seven equal columns with day totals in the head.
- **Month cells**: up to three entries, the rest counted, today by its number only.
- **Meeting pane**: the shared detail pane with its actions at the top.

### Data Flow
The view and date give a range. The range read loads meetings, people, folder names, summaries and task counts off the main thread. The model turns them into blocks, columns or cells. A clicked meeting fills the pane. Actions go to the controller.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| Calendar page | Fixed hours and a default pane | Fill the height, close the pane until a click, equal week columns | Model and picture tests |
| Meeting page | Opened from the pane | unchanged | Page tests |
| Upcoming lists | Reminders | unchanged | Compare test of phase 006 |

Required inventories:
- Every control of the page bar that depends on the view.
- Every place that reads the chosen day of the page.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Model rules: the window, the heights, the levels, the counts and the palette, with tests.
2. Shared pane parts: the close button, the top actions variant, and the stored width id.
3. Week and month: equal columns, day totals, the number hover and the day press targets.
4. Day and pane: the full width timeline, the closed pane with its divider, and the counted values in the range read.
5. Tests, pictures at zoom and at the smallest and widest windows, repairs, and documents.

The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Hour height, trimmed window, equal columns, levels, covering, chip, enrichment, closed pane, month presses | `calendar-page-model-tests.swift` |
| Regression | Date field and calendar decision | `date-field-calendar-tests.swift`, `calendar-meetings-tests.swift` |
| Layout | 520 to 1920 points at three zoom steps in the probes of the suite | `calendar-page-model-tests.swift` |
| Performance | The range read counts off the main thread | The joined run takes the budget numbers |
| Visual | The five drawn states, zoom, smallest and wide windows | `calendar-page-state-shots.swift` |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| Phase 006-calendar-day-view | Internal | Joined | No page or data |
| Phase 007-calendar-week-and-month | Internal | Joined | No week, month or pane |
| The Meetings lane panel set | Internal | In its worktree | The close button form and the join |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: the month is slow to draw or the day view changes.
- **Procedure**: Revert the commits of this phase. The page keeps the views of phases 006 and 007.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► Implementation ──► Verification
```

| Phase | Depends On | Blocks |
|---|---|---|
| Setup | Phase 006 | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Close |
<!-- /ANCHOR:phase-deps -->

---

