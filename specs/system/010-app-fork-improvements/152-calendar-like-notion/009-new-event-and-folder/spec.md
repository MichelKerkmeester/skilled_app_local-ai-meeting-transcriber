---
title: "Feature Specification: New event, guests and the Folder field"
description: "The form in the panel and filing the recording in advance"
trigger_phrases:
  - "calendar new event and folder spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: New event, guests and the Folder field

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
| **Phase** | 9 of 12 |
| **Predecessor** | 008-writing-and-undo |
| **Successor** | 010-questions-and-states |
| **Handoff Criteria** | Every requirement has recorded proof or a recorded gap. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

**Waits for:** 007 and 008. See the [wait map](../spec.md#phase-documentation-map) and the [shared gates](../spec.md#shared-gates).
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
A new event is made in Settings, has no guests or repeat, and nothing says where its recording goes.

### Purpose
Make and edit an event in the panel and remember its folder.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

N/A: nothing is built or timed yet, so there is no command output to record.

**Read in the code at `4b155fec1`, not timed.** The new-event form is opened from Settings (`CalendarNewEventButton`). The library already stores a meeting's folder and calendar series. Source paths are under `app/native/sources/native-app/`.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Form with type where the account has types, title, start, end with length, date, all day, time zone line, repeat, guests from People or by address with optional marks and remove, add everyone from last time, meeting link, place, description, calendar, Folder, busy or free, visibility, reminders. Only what the calendar supports shows. Save with Command-Return, Cancel with Escape, errors for unreadable time and end before start, Try again. The folder choice is stored by event and series in the library and used when a recording starts from that event, by any route.

**From the [provider facts](../001-provider-checks/provider-facts.md).** A Mac calendar shows no guests, meeting link or private. Reminders are at most five on Google and one on Outlook. The meeting link switch is fixed once an Outlook event has it. The calendar of an existing Outlook event is fixed. No type switch until trial O8. The folder choice follows an event to a new id.

### Out of Scope
The mail and repeat questions, which are 010. Provider contacts, which need a new permission.

### Files to Change
New:

- `app/native/sources/native-app/calendar-screen-event-form.swift`
- `app/native/sources/native-app/calendar-screen-guest-field.swift`
- `app/native/sources/native-app/calendar-event-folder.swift`
- `app/native/tests/transcriber-tests/calendar-screen-form-tests.swift`
- `app/native/tests/transcriber-tests/calendar-event-folder-tests.swift`

Changed:

- `app/native/sources/transcriber-core/dictation-store.swift` (one new table)
- `app/native/sources/native-app/controller.swift` (folder of a starting recording only)

**Shared parts changed:** The store schema and the controller. No other phase of this packet edits them.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | CalendarEventFolder.files — A recording started from the event, by join, prompt or automatic start, lands in the chosen folder. A repeating choice covers the series unless one occurrence has its own. |
| REQ-002 | With no choice, folders are set exactly as today. A deleted folder leaves the recording unfiled. |
| REQ-003 | CalendarForm.fields — Every field shows only where the calendar supports it, and Google, Microsoft and Mac show what the capability table says. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-004 | Guest suggestions come from People only, and one click leaves the cursor in the field. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. Both suites, a store migration test on a copy of an invented library, hosted pictures against A 07.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

16 to 24 hours, medium to high risk. See the [rollback](plan.md#7-rollback-plan).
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

An address typed twice, a name with no address, an event moved to another calendar, a series edited from one occurrence, a folder renamed or moved.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

16 to 24 hours, medium to high risk.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

See the [parent's open questions](../spec.md#4-open-questions).
<!-- /ANCHOR:questions -->
