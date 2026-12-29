---
title: "Feature Specification: Questions, limits and failures"
description: "The commit gate: ask before mail, ask which occurrences, say what a provider cannot do"
trigger_phrases:
  - "calendar questions and states spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Questions, limits and failures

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
| **Phase** | 10 of 12 |
| **Predecessor** | 009-new-event-and-folder |
| **Successor** | 011-narrow-zoom-keys |
| **Handoff Criteria** | Every requirement has recorded proof or a recorded gap. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

**Waits for:** 002 and 008. It runs beside 003 to 007 and 009 against the seam. See the [wait map](../spec.md#phase-documentation-map) and the [shared gates](../spec.md#shared-gates).
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
A change can mail guests or touch a whole series without anyone meaning it.

### Purpose
Put one gate between every proposal and every write.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

N/A: nothing is built or timed yet, so there is no command output to record.

**Read in the code at `4b155fec1`, not timed.** The popover deletes with `notify` false and Google edits without mail, so no question about mail exists today. Source paths are under `app/native/sources/native-app/`.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Question card. Mail: asked each time a create, change, delete or answer concerns guests, after a form save and after a drag: send, save without mail or cancel. Repeat: this event, this and following, all events, asked first. Delete question. Capability sentences such as Microsoft always mails guests, with the button off. Read only and no account states, access notice with Allow access or Open System Settings, the line that recorded meetings still show. Failure with Try again, and the block going back. Undo notice and Command-Z. Right click menu: answer, calendar, copy, delete.

**From the [provider facts](../001-provider-checks/provider-facts.md).** The mail card has no quiet button for an Outlook create, delete or guest change. It warns that mail may go out for an own-field change on Outlook and for every Mac change with guests. On Google the quiet button says guests outside Google may not get the change. This and following is off on Google and Outlook until the trials pass. Making one occurrence private on Google, and changing all events of an Outlook series with changed occurrences, say what else happens. The sentences are in section 3 of the facts.

### Out of Scope
Client code, which is 008.

### Files to Change
New:

- `app/native/sources/native-app/calendar-screen-commit.swift`
- `app/native/sources/native-app/calendar-screen-question-card.swift`
- `app/native/tests/transcriber-tests/calendar-screen-commit-tests.swift`

Changed:

- `app/native/sources/native-app/design-system/molecules/sheet-footer.swift`, only if the choices do not fit it

- `app/native/sources/native-app/calendar-event-editing.swift` and `calendar-copy.swift` (the Outlook delete question only)

**Shared parts changed:** Sheet footer, only if needed. The Settings event popover's delete question.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | CalendarCommit.mail — No proposal for an event with guests reaches a client before the person answers. There is no remembered answer. |
| REQ-002 | CalendarCommit.cancel — Cancel and Escape write nothing and put the block back. |
| REQ-003 | CalendarCommit.limits — Each function the facts mark No or Not documented takes the safe behaviour they give and shows its sentence. |
| REQ-004 | Return takes the named default and never a choice that is off. |
| REQ-006 | CalendarCommit.outlookDelete — An organizer's delete on Outlook with guests is never presented as quiet, on this page or in the Settings popover. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-005 | Undo of a mailed change asks again before it sends. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. `CalendarCommit` suite with a fake client counting writes per answer, and hosted pictures of each card.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

12 to 18 hours, medium to high risk. See the [rollback](plan.md#7-rollback-plan).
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

Two drags before the first question is answered, the event changes while the card is open, a guest list of only oneself, a declined event.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

12 to 18 hours, medium to high risk.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

See the [parent's open questions](../spec.md#4-open-questions).
<!-- /ANCHOR:questions -->
