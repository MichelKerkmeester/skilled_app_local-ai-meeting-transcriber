---
title: "Feature Specification: Writing to a provider, and undo"
description: "Draft fields, Mac writing, what each provider can do, and the way back"
trigger_phrases:
  - "calendar writing and undo spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Writing to a provider, and undo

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
| **Phase** | 8 of 12 |
| **Predecessor** | 007-right-panel |
| **Successor** | 009-new-event-and-folder |
| **Handoff Criteria** | Every requirement has recorded proof or a recorded gap. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

**Waits for:** 001 and the read fields of packet 146. It runs beside 002 to 007. See the [wait map](../spec.md#phase-documentation-map) and the [shared gates](../spec.md#shared-gates).
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
The draft has no guests, repeat, busy, private or reminders, the Mac's calendars are read only, and a wrong drag cannot be taken back.

### Purpose
Give the page one write layer that tells the truth about each provider and can undo.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

N/A: nothing is built or timed yet, so there is no command output to record.

**Read in the code at `4b155fec1`, not timed.** `CalendarEventDraft` holds title, start, end, all day, location, notes and a meeting link. The app already asks for full calendar access, and its usage sentence says it reads events. Source paths are under `app/native/sources/native-app/`.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Draft fields and the request shapes of 001. Span for a repeating event: this, this and following, all, with the two-step series split where a provider has no single call. Mail choice where a provider has one. Move between calendars where possible. A Mac writer over EventKit under the access already held, and a new usage sentence that says the app also changes events. A capability table per calendar that says what is missing and the sentence to show. A journal of the last writes with the inverse of each.

**From the [provider facts](../001-provider-checks/provider-facts.md).** Build against section 1 and 2 of the facts. This and following is built from two writes on Google and Microsoft and stays off until the owner's trials pass; the Mac uses its own span. Send only changed fields to Outlook, keep the body's formatting and meeting part, and treat its delete by an organizer with guests as mail. Answer on Google with `attendeesOmitted`. Name `sendUpdates` on every Google write. Give each create an id. Keep the series time zone when a series changes. Mark a Mac event changeable from its calendar. Offer Meet only where the calendar allows it, and read the link again while it is pending. Restore on Google, make a new event on Outlook and the Mac, and report the new id so the folder choice follows.

### Out of Scope
Any view. Any new scope or permission. Any call to a real account or calendar.

### Files to Change
New:

- `app/native/sources/native-app/calendar-write-capabilities.swift`
- `app/native/sources/native-app/calendar-write-journal.swift`
- `app/native/sources/native-app/calendar-mac-writer.swift`
- `app/native/tests/transcriber-tests/calendar-write-tests.swift`

Changed:

- `app/native/sources/native-app/calendar-client.swift`
- `app/native/sources/native-app/google-calendar-client.swift`
- `app/native/sources/native-app/microsoft-calendar-client.swift`
- `app/native/sources/native-app/calendar-monitor.swift` (changeable Mac events)
- `app/scripts/build_native_app.sh` (the usage sentence only)

**Shared parts changed:** The provider clients and the editing protocol, which the Settings event popover also uses. Its behaviour stays.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | CalendarWrite.requests — Each write sends exactly the invented request of 001 to a fake transport or a fake event store. No test reaches a network or a real calendar. |
| REQ-002 | CalendarWrite.mail — No write mails a guest unless the caller passed the choice to send. Where the provider cannot hold back mail, the write refuses without that choice. |
| REQ-003 | CalendarWrite.undo — Create, move, resize and field edits undo by the inverse write. After a delete without guests, Google restores the event and Outlook and the Mac make a new one from the kept copy. A write that mailed guests is not silently undone: the caller is told the undo mails them again. |
| REQ-004 | A rule that the repeat value cannot hold is never rewritten. |
| REQ-006 | CalendarWrite.keeps — A change sends only what changed. An Outlook body keeps its formatting and meeting part, its other locations stay, and a Google answer changes only the own guest entry. |
| REQ-007 | CalendarWrite.retry — Try again after a lost answer makes no second event and mails nobody twice. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-005 | A failed write leaves the calendar as it was and returns a reason. A half finished series split is reported with what was done. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. `CalendarWrite` suite and the unchanged `GoogleCalendar` and `MicrosoftCalendarClient` suites.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

18 to 28 hours, high risk. See the [rollback](plan.md#7-rollback-plan).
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

Token expired mid write, an event changed elsewhere, a calendar that turned read only, all day across time zones, a series with exceptions, restore that returns a new id.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

18 to 28 hours, high risk.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

See the [parent's open questions](../spec.md#4-open-questions).
<!-- /ANCHOR:questions -->
