---
title: "Feature Specification: All day strip and month"
description: "Bars over several days and the month view"
trigger_phrases:
  - "calendar all day and month spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: All day strip and month

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | In Progress |
| **Created** | 2026-12-29 |
| **Branch** | `layout-calspec` |
| **Parent Spec** | `../spec.md` |
| **Parent Packet** | system/010-app-fork-improvements/152-calendar-like-notion |
| **Phase** | 4 of 12 |
| **Predecessor** | 003-day-week-grid |
| **Successor** | 005-calendar-column |
| **Handoff Criteria** | Every requirement has recorded proof or a recorded gap. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

**Waits for:** 002. See the [wait map](../spec.md#phase-documentation-map) and the [shared gates](../spec.md#shared-gates).
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
All day events are not shown anywhere today, and the month needs the new colours and states.

### Purpose
Show all day and multi day events in week and day, and draw the month in the new page.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

N/A: nothing is built or timed yet, so there is no command output to record.

**Read in the code at `4b155fec1`, not timed.** `calendar-range-query.swift` keeps all day events out of the list the page draws. The month is drawn by `calendar-month-view.swift`. Source paths are under `app/native/sources/native-app/`.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Strip rows from `CalendarStripLayout`, fold arrow with a tooltip, its own scroll when full, N more, drawn from the all day values the frame reads. Month view with today's entries, counts, N more, one press to choose, double press and Return to open the day, a press on a line to open it in the panel, counts only under 600 points and a count under 56 points per cell. The chosen day's list and open tasks go to the panel through the seam.

### Out of Scope
Making an all day event by drag, which is 006. The present month view file.

### Files to Change
New:

- `app/native/sources/native-app/calendar-screen-strip-view.swift`
- `app/native/sources/native-app/calendar-screen-month-view.swift`
- `app/native/tests/transcriber-tests/calendar-screen-strip-month-tests.swift`

Changed:

- None

**Shared parts changed:** None. Month entries use the event card forms that stand.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | CalendarStrip.rows — Bars over several days keep one row, run past the week edge and report N more for each day. |
| REQ-002 | CalendarStrip.presentPageSame — The present page, the upcoming lists, reminders and automatic recording still get no all day event. |
| REQ-003 | CalendarMonth.rules — Every month behaviour of the present page holds. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-004 | A week with no all day event gives the strip no height. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. `CalendarStrip` and `CalendarMonth` suites and hosted pictures against A 03 and 13.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

10 to 14 hours, medium risk. See the [rollback](plan.md#7-rollback-plan).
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

An event of 30 days, an end at midnight, a week over new year, twelve bars on one day, a month of six rows.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

10 to 14 hours, medium risk.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

See the [parent's open questions](../spec.md#4-open-questions).
<!-- /ANCHOR:questions -->
