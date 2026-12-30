---
title: "Feature Specification: Narrow windows, zoom, keys and VoiceOver"
description: "Folding, 150 percent, every key and every spoken label"
trigger_phrases:
  - "calendar narrow zoom keys spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Narrow windows, zoom, keys and VoiceOver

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
| **Phase** | 11 of 12 |
| **Predecessor** | 010-questions-and-states |
| **Successor** | 012-switch-over |
| **Handoff Criteria** | Every requirement has recorded proof or a recorded gap. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

**Waits for:** 002 to 010. See the [wait map](../spec.md#phase-documentation-map) and the [shared gates](../spec.md#shared-gates).
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
Each part is built alone. Only the joined page shows what fits and what a keyboard reaches.

### Purpose
Make the joined page work in a small window, at large zoom, without a pointer and with VoiceOver.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

N/A: nothing is built or timed yet, so there is no command output to record.

**Read in the code at `4b155fec1`, not timed.** Page keys are settled in `CalendarPageKeyLogic` in `calendar-page-model.swift`. Only T is a bare letter today. Source paths are under `app/native/sources/native-app/`.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Under about 1200 points, zoom counted, the column folds to a head button and opens over the grid. Opening the side nav folds it too, so there are never two full columns. A day column is never under 88 points and fewer days show. Under 760 points the panel covers the page. 520 by 600 shows three days. Keys: C, T, D, W, M, J, K, arrows, up and down, 1 to 9, Return, Command-T, Command-J, Command-K, Command-8, Delete, Command-Z, question mark, slash, Escape, Command-F stays global search and Command-N stays Start meeting. Actions rows of today plus New event, and the side nav rows. Keyboard way to make, move and resize a block. VoiceOver labels and order for title, day heads, blocks, strip, month cells, picker, calendar rows, questions.

### Out of Scope
New features.

### Files to Change
New:

- `app/native/sources/native-app/calendar-screen-keys.swift`
- `app/native/sources/native-app/calendar-screen-actions.swift`
- `app/native/tests/transcriber-tests/calendar-screen-reach-tests.swift`

Changed:

- The `calendar-screen` view files of 002 to 010

**Shared parts changed:** All new page files, so it runs alone.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | CalendarReach.keys — Every key does its job, and none fires while a field holds the keyboard. |
| REQ-002 | CalendarReach.widths — At 520, 760, 1024, 1440, 1920 and 2560 points at 100 and 150 percent no label is cut beside free room, no control overlaps and every function is reachable. |
| REQ-003 | A keyboard and VoiceOver person can make, move, resize, answer and delete an event, through the same gate. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-004 | The seven interface rules of the order hold: content sets the size, one edge and height, one click, nothing without meaning, show what is used, one row one text size, gray only for what may be skipped. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. `CalendarReach` suite, accessibility tree reads in a hosted window, pictures against A 16 to 20. The owner judges spoken VoiceOver.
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

Fluid zoom, a very long month name, J and K while the picker stands open, Delete in a text field.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

12 to 18 hours, medium risk.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

See the [parent's open questions](../spec.md#4-open-questions).
<!-- /ANCHOR:questions -->
