---
title: "Feature Specification: Page frame, side nav rail and shared seams"
description: "The new page shell, the rail, the head row, the columns, the tokens and the contracts the other phases fill"
trigger_phrases:
  - "calendar page frame spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Page frame, side nav rail and shared seams

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | Complete |
| **Created** | 2026-12-29 |
| **Branch** | `layout-calspec` |
| **Parent Spec** | `../spec.md` |
| **Parent Packet** | system/010-app-fork-improvements/152-calendar-like-notion |
| **Phase** | 2 of 12 |
| **Predecessor** | 001-provider-checks |
| **Successor** | 003-day-week-grid |
| **Handoff Criteria** | Every requirement has recorded proof or a recorded gap. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

**Waits for:** The calendar value code and new read fields of packet 146 joined into the branch: day layout, strip layout, drag, day columns and event details. See the [wait map](../spec.md#phase-documentation-map) and the [shared gates](../spec.md#shared-gates).
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
The new page has four areas that several builders make at once. Without fixed seams they would edit the same files.

### Purpose
Stand up an empty new page beside the present one, with every contract in place, so later phases add files and do not share them.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

N/A: nothing is built or timed yet, so there is no command output to record.

**Read in the code at `4b155fec1`, not timed.** The rail is 68 points and the compact sidebar starts below 760 (`dashboard-root-view.swift`). The person's collapse choice is `isWideCollapsed` in `dashboard-sidebar-presentation.swift`. Source paths are under `app/native/sources/native-app/`.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
A new page view behind a hidden preference that is off. The present side nav as its 68 point rail while the new page shows, with its groups, rules, live meeting pill and Stop as they are now. The head row with month title, week number, Ask, Actions, the view menu, Today, arrows and the panel button. Slots for the calendar column, the strip, the grid and the right panel. The seam types: shown span, chosen item, panel content, edit proposal and commit gate, block menu. The reading of the shown range, all day values included, handed to each slot. The shell names every stub once, so no later phase edits the shell to plug in. All new tokens: `eventTint`, `eventTintPast`, `eventTintActive`, `eventTintPending`, `eventBarPast`.

### Out of Scope
No grid, strip, column or panel content. The present page stays the page people see. Opening the rail by hand and the remembered collapse choice of other pages do not change.

### Files to Change
New:

- `app/native/sources/native-app/calendar-screen.swift`
- `app/native/sources/native-app/calendar-screen-head.swift`
- `app/native/sources/native-app/calendar-screen-seams.swift`
- `app/native/sources/native-app/calendar-screen-copy.swift`
- Empty stubs, each replaced by one later phase: `calendar-screen-grid-view.swift`, `-strip-view.swift`, `-month-view.swift`, `-column-view.swift`, `-panel-view.swift` and `-commit.swift`
- `app/native/tests/transcriber-tests/calendar-screen-frame-tests.swift`

Changed:

- `app/native/sources/native-app/dashboard-root-view.swift`
- `app/native/sources/native-app/dashboard-sidebar-presentation.swift`
- `app/native/sources/native-app/design-system/tokens/theme.swift`
- `app/native/sources/native-app/design-system/tokens/token-catalog.swift`
- `app/design-system/DESIGN.md`
- `app/design-system/tokens/`

**Shared parts changed:** Theme tokens and token catalog, the sidebar presentation model, the dashboard root. No other phase edits these until 011.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | CalendarScreen.presentPageUnchanged — With the preference off, the present page draws and behaves as before. |
| REQ-002 | CalendarScreen.rail — On the new page the side nav is the present rail. Leaving the page brings back the person's own choice, and nothing is written to it. |
| REQ-003 | The edit proposal holds old and new slot, event, kind of change and copy flag. Only the commit gate may write. The stub gate drops every proposal. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-004 | The head holds one row, buttons without fill line up on their content, and no label is cut at 1024 points and at 150 percent. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. `CalendarScreen` suite, a hosted window test of the rail and head at 1440 and 1024 points at 100 and 150 percent, both design checks `issues 0`.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

8 to 12 hours, medium risk. See the [rollback](plan.md#7-rollback-plan).
<!-- /ANCHOR:risks -->

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
No step may delay a result the present page gives at once. Phase 006 holds the frame budget.

### Security
Invented data and fakes only. No real account, calendar or library. No new permission or scope.

### Reliability
Keep the [shared gates](../spec.md#shared-gates).
<!-- /ANCHOR:nfr -->

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

Compact window where the rail is already forced, the overlay sidebar, a recording running, a sidebar with many groups that scrolls.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

8 to 12 hours, medium risk.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

See the [parent's open questions](../spec.md#4-open-questions).
<!-- /ANCHOR:questions -->
