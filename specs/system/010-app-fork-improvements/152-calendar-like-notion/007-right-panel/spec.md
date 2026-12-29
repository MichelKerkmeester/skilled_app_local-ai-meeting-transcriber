---
title: "Feature Specification: Right panel with the idle state"
description: "Next meeting when nothing is chosen, meeting and event details when something is"
trigger_phrases:
  - "calendar right panel spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Right panel with the idle state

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
| **Phase** | 7 of 12 |
| **Predecessor** | 006-drag |
| **Successor** | 008-writing-and-undo |
| **Handoff Criteria** | Every requirement has recorded proof or a recorded gap. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

**Waits for:** 002. It reads stub choices until 003 and 004 land. See the [wait map](../spec.md#phase-documentation-map) and the [shared gates](../spec.md#shared-gates).
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
Event details live in a popover in another file and the pane is empty until a block is clicked.

### Purpose
Put all of it in one panel, with B's idle state.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

N/A: nothing is built or timed yet, so there is no command output to record.

**Read in the code at `4b155fec1`, not timed.** The pane is built by `CalendarPageModel.meetingPane` and event details live in `CalendarEventPopover` in `calendar-event-editing.swift`. Source paths are under `app/native/sources/native-app/`.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Idle: live recording card with Live meeting and Stop, next meeting with time to start, the split Join button, last time, open tasks to tick, people, and the week facts. Meeting: open, play or stop when the file exists, Join and transcribe, Join only, Record only, Add to meetings, people, folder, summary. Event: guests with Show all, organizer and optional marks, answers Yes, Maybe, No, Join, Open in Google or Outlook, Edit, Delete and a copy in the foot, view-only sentence. Cross, Escape, hide button, remembered width, covers the page under 760 points. Month day list.

**From the [provider facts](../001-provider-checks/provider-facts.md).** A Mac event has no answer buttons, since EventKit cannot change a participant.

### Out of Scope
The form, which is 009. The questions and any write, which go through the gate of 010.

### Files to Change
New:

- `app/native/sources/native-app/calendar-screen-panel-view.swift`
- `app/native/sources/native-app/calendar-screen-panel-model.swift`
- `app/native/tests/transcriber-tests/calendar-screen-panel-tests.swift`

Changed:

- `app/native/sources/native-app/design-system/organisms/detail-pane.swift`
- `app/design-system/components/organisms/detail-pane/README.md` and its picture

**Shared parts changed:** Detail pane gains a foot. Its other uses keep their look.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | CalendarPanel.functions — Every panel and popover function in the parent's function list has a control here. |
| REQ-002 | With nothing chosen the next meeting of today or the coming days shows, or one plain sentence, and no empty sections. |
| REQ-003 | Answer, edit, copy and delete send a proposal to the gate and never call a client. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-004 | A tick writes to the meeting notes as today. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. `CalendarPanel` suite and hosted pictures of each state, panel open and closed.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

12 to 18 hours, medium risk. See the [rollback](plan.md#7-rollback-plan).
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

No account, a guest list of 200, no next meeting for weeks, a deleted recording file, a long title, a meeting without people.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

12 to 18 hours, medium risk.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

See the [parent's open questions](../spec.md#4-open-questions).
<!-- /ANCHOR:questions -->
