---
title: "Feature Specification: Make, move and resize within one frame"
description: "Drag layer for new, moved, resized and copied blocks, 8.3 ms per step"
trigger_phrases:
  - "calendar drag spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Make, move and resize within one frame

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
| **Phase** | 6 of 12 |
| **Predecessor** | 005-calendar-column |
| **Successor** | 007-right-panel |
| **Handoff Criteria** | Every requirement has recorded proof or a recorded gap. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

**Waits for:** 003 and 004. See the [wait map](../spec.md#phase-documentation-map) and the [shared gates](../spec.md#shared-gates).
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
A drag that redraws the week through the whole view tree can miss frames.

### Purpose
Follow the pointer within one frame at 120 Hz and hand one proposal to the commit gate on release.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

N/A: nothing is built or timed yet, so there is no command output to record.

**Read in the code at `4b155fec1`, not timed.** The present day and week views draw fixed blocks and take no drag. `CalendarDrag` from packet 146 holds drag values only. Source paths are under `app/native/sources/native-app/`.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Press and drag on a free slot makes a block, a drag over several days makes one long event, a drag in the strip makes an all day event. Drag moves, the lower edge resizes, Option drag copies, Escape restores. 15 minute snapping from `CalendarDrag`. The block being dragged is one layer over a still grid. Only the organizer's writable events drag. Autoscroll at the top and bottom edge. Pointer shapes. A click on free space makes a block with the cursor in its title.

**From the [provider facts](../001-provider-checks/provider-facts.md).** A Mac event drags only when its calendar allows changes and the person is its organizer (D10). Outlook refuses an occurrence that passes its neighbour, and 010 puts the block back with the reason.

### Out of Scope
Writing. The layer only proposes.

### Files to Change
New:

- `app/native/sources/native-app/calendar-screen-drag-layer.swift`
- `app/native/sources/native-app/calendar-screen-drag-nsview.swift` only if the gate below fails
- `app/native/tests/transcriber-tests/calendar-screen-drag-tests.swift`

Changed:

- `app/native/sources/native-app/calendar-screen-grid-view.swift`
- `app/native/sources/native-app/calendar-screen-strip-view.swift`

**Shared parts changed:** Grid and strip hook points. 003 and 004 are done, so no one else holds them.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | CalendarDragSpeed.frame — In a hidden Release build with a full week of invented events, 200 consecutive drag steps each for make, move and resize take at most 8.3 ms per step from input to committed drawing, at p95 and at worst, at 100 and 150 percent. |
| REQ-002 | If the SwiftUI layer misses REQ-001, the dragged layer moves to AppKit and is measured again with the same probe. Nothing else moves. |
| REQ-003 | CalendarDragSpeed.stillGrid — Zero unchanged blocks and zero day columns rebuild during a drag. |
| REQ-004 | Escape gives the first state back and sends no proposal. A read-only event does not move. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-005 | A drag that ends where it began sends no proposal. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. `CalendarDragSpeed` numbers for p95 and worst in the implementation summary, with the revision, build and load. A hidden window cannot prove what reaches the glass, so the owner judges feel.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

14 to 22 hours, high risk. See the [rollback](plan.md#7-rollback-plan).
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

Drag over midnight, over a summer time change, past the grid edges, while the grid scrolls, over a live block, while the data refreshes under the pointer.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

14 to 22 hours, high risk.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

See the [parent's open questions](../spec.md#4-open-questions).
<!-- /ANCHOR:questions -->
