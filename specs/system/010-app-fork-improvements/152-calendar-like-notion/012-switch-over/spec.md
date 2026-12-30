---
title: "Feature Specification: Switch over, tests and docs"
description: "Make the new page the page, remove the old one, prove nothing was lost"
trigger_phrases:
  - "calendar switch over spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Switch over, tests and docs

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | Planned |
| **Created** | 2026-12-29 |
| **Branch** | `layout-calspec` |
| **Parent Spec** | `../spec.md` |
| **Parent Packet** | system/010-app-fork-improvements/152-calendar-like-notion |
| **Phase** | 12 of 12 |
| **Predecessor** | 011-narrow-zoom-keys |
| **Successor** | None |
| **Handoff Criteria** | Every requirement has recorded proof or a recorded gap. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

**Waits for:** 001 to 011. The speed walk file is also used by packet 154: take turns. See the [wait map](../spec.md#phase-documentation-map) and the [shared gates](../spec.md#shared-gates).
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
Two pages stand side by side until someone checks the list and removes one.

### Purpose
Turn the new page on, delete the old one and record it.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

N/A: nothing is timed yet, so there is no command output to record. Built by 2026-12-30
(order-3 round): the default-on switch only — `CalendarScreenPreference.isOn()` honours a stored
choice and reads an unset key as on; the old page and its views are still in the code.

**Read in the code at `4b155fec1`, not timed.** The page is `calendar-page-view.swift` and its model is about 1500 lines, with week, month and pane views beside it. Source paths are under `app/native/sources/native-app/`.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Walk the parent's function list and tick each row with its test or picture. Remove the preference and the old page, week, month and pane views and their tests; keep tests of pure rules that still run. Update the design system page, pictures and lists, the two changed design rules, the feature catalog, the playbook and the speed walk. Run the named suites once, then the full run on the joined version.

### Out of Scope
The event list in Settings, Meetings and its popover.

### Files to Change
New:

- None

Changed:

- `app/native/sources/native-app/dashboard-root-view.swift`
- `app/native/sources/native-app/calendar-page-view.swift`, `calendar-week-view.swift`, `calendar-month-view.swift`, `calendar-detail-pane.swift` (removed)
- `app/native/sources/native-app/calendar-page-model.swift` (parts no one reads)
- `app/native/sources/native-app/speed-walk.swift`
- `app/native/tests/transcriber-tests/calendar-page-model-tests.swift`, `calendar-page-state-shots.swift`
- `app/design-system/pages/calendar/`
- `app/design-system/DESIGN.md`
- `app/feature-catalog/meetings-library/calendar-day.md` and its index
- `app/manual-testing-playbook/meetings-library/calendar-day.md` and its index

**Shared parts changed:** Everything of the Calendar page. It runs alone and last.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | Every row of the parent's function list has a named test or picture. |
| REQ-002 | The joined full test run passes, both design checks print `issues 0` and catalog, playbook and convention checks print `violations=0`. |
| REQ-003 | Upcoming lists, reminders, automatic recording and Settings calendar behave as before. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-004 | Opening the page and moving a week are no slower than the old page on the same invented fixture. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. Full run log, check outputs, the ticked function list.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

10 to 16 hours, medium risk. See the [rollback](plan.md#7-rollback-plan).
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

A stored old segment or pane width, a person who opens the page on a day far in the past.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

10 to 16 hours, medium risk.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

See the [parent's open questions](../spec.md#4-open-questions).
<!-- /ANCHOR:questions -->
