---
title: "Feature Specification: Day and week grid"
description: "Hours, blocks, overlaps, the line of now and the block states"
trigger_phrases:
  - "calendar day week grid spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Day and week grid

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
| **Phase** | 3 of 12 |
| **Predecessor** | 002-page-frame |
| **Successor** | 004-all-day-and-month |
| **Handoff Criteria** | Every requirement has recorded proof or a recorded gap. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

**Waits for:** 002. See the [wait map](../spec.md#phase-documentation-map) and the [shared gates](../spec.md#shared-gates).
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
Today's columns stretch with the window and cannot take a drag, and blocks never overlap.

### Purpose
Draw day and week as in A: fixed hour of 51 points, scroll, today in view, tinted blocks.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

N/A: nothing is built or timed yet, so there is no command output to record.

**Read in the code at `4b155fec1`, not timed.** `calendar-week-view.swift` draws seven equal columns and the hour height grows with the window from a least of 56 points. Source paths are under `app/native/sources/native-app/`.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Time grid for 1 to 9 days with the time zone label and hour column. Places from `CalendarDayLayout`. Blocks: calendar colour bar and tint, past, declined, not answered, recorded mark, live Recording block with coral, task count in Day view, Join on a coming block in Day view. Side by side and over-the-right overlaps. Line of now with time label, strong today and faint elsewhere. Past events show dimmed and an event already stored as a meeting shows once. Day head hover text and VoiceOver carry the meeting count and total time. Loading and empty day sentences. Hover states.

### Out of Scope
Drag, strip, month, panel.

### Files to Change
New:

- `app/native/sources/native-app/calendar-screen-grid-view.swift`
- `app/native/sources/native-app/calendar-screen-grid-model.swift`
- `app/native/tests/transcriber-tests/calendar-screen-grid-tests.swift`

Changed:

- `app/native/sources/native-app/design-system/molecules/event-card.swift`
- `app/design-system/components/molecules/event-card/README.md` and its picture

**Shared parts changed:** Event card, a shared part. Its present forms keep their look: the filled states are new forms.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | CalendarGrid.places — Overlaps, events over midnight, several days, very short events and both summer time changes draw at the places the layout gives. |
| REQ-002 | CalendarGrid.once — An event stored as a meeting shows one time, and past events show on past days. |
| REQ-003 | Coral stands only for now and live. Calendar colours map to the nearest of our hues. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-004 | Text is measured. A title breaks between words, a time stands whole or not at all. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. `CalendarGrid` suite and hosted pictures of an empty, a full and an overlapping week at 1440 and 1024 points.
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

23 and 25 hour days, a block at midnight, ten events at one time, a title of one long word, a non-default first weekday.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

12 to 18 hours, medium risk.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

See the [parent's open questions](../spec.md#4-open-questions).
<!-- /ANCHOR:questions -->
