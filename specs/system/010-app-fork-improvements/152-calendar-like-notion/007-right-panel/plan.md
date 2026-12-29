---
title: "Implementation Plan: Right panel with the idle state"
description: "Next meeting when nothing is chosen, meeting and event details when something is"
trigger_phrases:
  - "calendar right panel plan"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Right panel with the idle state

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context
Swift, SwiftUI and AppKit on macOS 14.2 or later.

### Overview
Put all of it in one panel, with B's idle state.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
The [entry condition](spec.md#phase-context) holds.

### Definition of Done
`CalendarPanel` suite and hosted pictures of each state, panel open and closed.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
One model builds the panel data from the same inputs as the grid. The present popover file is read, not edited, because Settings still uses it.

### Key Components
See [Files to Change](spec.md#3-scope).

### Data Flow
Page inputs become a snapshot, views draw it, a change leaves as one proposal to the commit gate.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Shared parts: Detail pane gains a foot. Its other uses keep their look.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Write the failing panel tests.
2. Add the foot to the detail pane.
3. Build idle, meeting, event and day states.
4. Compare with A 06, 10, 14, 15 and B 05.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Run the named checks of [the spec](spec.md#4-requirements) once at the end with suite filter `CalendarPanel|DetailPane|ActionItemRow|Convention|DesignSystem`. Edge cases: No account, a guest list of 200, no next meeting for weeks, a deleted recording file, a long title, a meeting without people. New suites go into `scripts/gate-config.sh` and `app/scripts/run_ci_test_shard.sh`. A picture shows no pointer, click, focus or tooltip, so test those in a hosted window.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

002. It reads stub choices until 003 and 004 land.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Remove the new files and restore the detail pane.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map).
<!-- /ANCHOR:phase-deps -->
