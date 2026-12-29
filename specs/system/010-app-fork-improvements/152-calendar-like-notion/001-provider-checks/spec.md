---
title: "Feature Specification: Provider checks"
description: "Settle what Google, Microsoft and the Mac can do before code promises it"
trigger_phrases:
  - "calendar provider checks spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Provider checks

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
| **Phase** | 1 of 12 |
| **Predecessor** | None |
| **Successor** | 002-page-frame |
| **Handoff Criteria** | Every requirement has recorded proof or a recorded gap. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

**Waits for:** Nothing. It can start at once. See the [wait map](../spec.md#phase-documentation-map) and the [shared gates](../spec.md#shared-gates).
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
Most of the provider table rests on memory of each interface. A control built on a wrong fact would send mail or lose an event.

### Purpose
Give every provider fact a status and a source before phases 008, 009 and 010 rely on it.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

N/A: documents only, so there is no command output to record.

**Read in the code at `4b155fec1`, not timed.** Google writes ask for `calendar.events` and Microsoft for `Calendars.ReadWrite`. A Google edit sends `sendUpdates=none` and an answer sends `all`. A Microsoft answer always sends `sendResponse: true`. Source paths are under `app/native/sources/native-app/`.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Read the published interface documents of Google Calendar, Microsoft Graph and EventKit. Fill `provider-facts.md` in this folder, one row per function and provider: Yes, No or Not documented, with its page and date. Write one invented request and answer for each call the app will send.

### Out of Scope
No call to any provider. No account, no calendar, no sign-in and no code change.

### Files to Change
New:

- `provider-facts.md` in this phase folder

Changed:

- None

**Shared parts changed:** None.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | Every row of the provider table in the proposal has a status, a source and the sentence the page shows when the function is missing. |
| REQ-002 | These start as open and stay Not documented until a document settles them: save without mail on Microsoft create, change and delete; mail Google may still send with `sendUpdates=none`; this and following on Google and Microsoft; focus time and out of office by account type; move between calendars; restore of a deleted Google event; reminders count on Microsoft; the Mac's span choices for a repeating event. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-003 | A row that is Not documented names the safe behaviour: the control is off or the question says mail may go out. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. A reader check: no row lacks a status, every Yes or No has a page, every Not documented has a safe behaviour.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

3 to 5 hours, low risk. See the [rollback](plan.md#7-rollback-plan).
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

An account type that lacks a feature, a calendar without write access, a guest list the organizer hid.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

3 to 5 hours, low risk.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

See the [parent's open questions](../spec.md#4-open-questions).
<!-- /ANCHOR:questions -->
