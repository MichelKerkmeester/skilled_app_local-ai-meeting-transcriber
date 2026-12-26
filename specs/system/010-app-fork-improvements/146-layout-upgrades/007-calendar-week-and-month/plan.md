---
title: "Implementation Plan: Calendar week and month with a detail pane"
description: "Two more views over the page model of phase 006 with one detail pane."
trigger_phrases:
  - "calendar week and month plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Calendar week and month with a detail pane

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
The page model builds seven day columns or a grid of weeks from the same merged entries. One pane shows the chosen meeting or day.

### Reused parts

- The page bar, range query, picker and model of phase 006.
- The first weekday and month grid rules of `date-field.swift`.
- The join, open and play actions of the controller and the playback model.
- Avatar stacks, checkbox rows and the access notice of the design system.

### Sizes

The drawing is made for a 1120 point frame. Each size maps to a named step.

| Drawing | Step or role |
|---|---|
| Pane 300 wide | `TranscriberFluidLength.sidePanel` |
| Week gutter 60, hour 56 | Named constants shared with the day view |
| Weekend columns 48 in week and 28 in month | Named constants of the views |
| Block text 12 and 11 | Type steps 12 and 11 |
| Week head 36 | List row 36 |
| Month cell padding 4 | `spacing4` |
| Pane title 20, section 14, body 13 | Type steps 20, 14 and 13 |
| Buttons 28 | Regular control 28 |
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] Problem statement clear and scope documented
- [ ] Success criteria measurable
- [ ] Phase 006 is built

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
- **Week rows**: day columns, block places with overlaps, now line.
- **Month cells**: up to three entries and the rest counted.
- **Key moves**: the next choice for each arrow in each view.
- **Detail pane**: meeting form and day form.

### Data Flow
The view and date give a range. The model turns merged entries into columns or cells. A choice fills the pane. Actions go to the controller.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| Calendar page | Day only | Add week and month | Model and picture tests |
| Meeting page | Opened from the pane | unchanged | Page tests |
| Upcoming lists | Reminders | unchanged | Compare test of phase 006 |

Required inventories:
- Every control of the page bar that depends on the view.
- Every place that reads the chosen day of the page.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Setup: measure a month of 120 entries.
2. Week and month rows in the model with tests.
3. Week view and pane.
4. Month view and pane.
5. Key moves.
6. Narrow windows, VoiceOver, pictures and documents.

The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Columns, cells, counts, moves, first weekday | `calendar-page-model-tests.swift` |
| Regression | Date field and calendar decision | `date-field-calendar-tests.swift`, `calendar-meetings-tests.swift` |
| Layout | 520 to 1920 points at three zoom steps | `window-resize-page-widths-tests.swift` |
| Performance | Month change and resize | `performance-budget-tests.swift` |
| Visual | Week, month, picker over week, narrow | `calendar-page-state-shots.swift` |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| Phase 006-calendar-day-view | Internal | Planned | No page or data |
| Phase 001-shared-page-parts | Internal | Planned | No shared parts |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: the month is slow to draw or the day view changes.
- **Procedure**: Revert the commits of this phase. The page keeps its day view.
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

