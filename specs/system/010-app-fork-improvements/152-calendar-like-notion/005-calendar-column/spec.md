---
title: "Feature Specification: Calendar column"
description: "Search, new event, small month and the calendar list"
trigger_phrases:
  - "calendar calendar column spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Calendar column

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
| **Phase** | 5 of 12 |
| **Predecessor** | 004-all-day-and-month |
| **Successor** | 006-drag |
| **Handoff Criteria** | Every requirement has recorded proof or a recorded gap. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

**Waits for:** 002. See the [wait map](../spec.md#phase-documentation-map) and the [shared gates](../spec.md#shared-gates).
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
The page has no place to see or hide calendars, and the month picker opens only from the title.

### Purpose
Build A's 240 point column with our own parts.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

N/A: nothing is built or timed yet, so there is no command output to record.

**Read in the code at `4b155fec1`, not timed.** The month grid with week numbers and dots is `TranscriberMonthPickerView` in `design-system/organisms/date-field.swift`. Source paths are under `app/native/sources/native-app/`.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Search of the shown events and new event buttons. Small month with week numbers, chosen week band, coral today square, recorded and coming dots and VoiceOver. Calendars per account with colour square, eye to hide, default mark, read-only lock. Add calendar account, which opens the present Settings place. The title opens the month picker when the column is folded.

**From the [provider facts](../001-provider-checks/provider-facts.md).** Google's calendar list may be refused with the present permissions (D1). The column then shows that sentence for the account and no empty list. A new permission is the owner's choice.

### Out of Scope
Meet with, Scheduling links, rooms and any per event colour. A calendar colour chooser. Folding by width, which is 011.

### Files to Change
New:

- `app/native/sources/native-app/calendar-screen-column-view.swift`
- `app/native/sources/native-app/calendar-screen-column-model.swift`
- `app/native/tests/transcriber-tests/calendar-screen-column-tests.swift`

Changed:

- `app/native/sources/native-app/design-system/organisms/date-field.swift`
- `app/design-system/components/organisms/date-field/README.md` and its picture

**Shared parts changed:** The month picker in the date field. Its present uses keep their look.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | CalendarColumn.visibility — The eye hides a calendar on this page only, with its own stored choice. Reminders, automatic recording and the upcoming lists stay as they are, and a calendar turned off in Settings stays off. |
| REQ-002 | No Meet with field and no control that needs a new permission. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-003 | The default calendar is the provider's primary one until a person chooses another, and the choice is remembered. |
| REQ-004 | The whole calendar row is clickable and shows the hand, and a long name has a tooltip. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. `CalendarColumn` suite and `DateFieldCalendarTests` unchanged.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

8 to 12 hours, low to medium risk. See the [rollback](plan.md#7-rollback-plan).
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

No account, one Mac calendar, many calendars that scroll, two accounts with the same calendar name.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

8 to 12 hours, low to medium risk.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

See the [parent's open questions](../spec.md#4-open-questions).
<!-- /ANCHOR:questions -->
