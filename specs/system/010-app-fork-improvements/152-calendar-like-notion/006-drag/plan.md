---
title: "Implementation Plan: Make, move and resize within one frame"
description: "Drag layer for new, moved, resized and copied blocks, 8.3 ms per step"
trigger_phrases:
  - "calendar drag plan"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Make, move and resize within one frame

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context
Swift, SwiftUI and AppKit on macOS 14.2 or later.

### Overview
Follow the pointer within one frame at 120 Hz and hand one proposal to the commit gate on release.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
The [entry condition](spec.md#phase-context) holds.

### Definition of Done
`CalendarDragSpeed` numbers for p95 and worst in the implementation summary, with the revision, build and load. A hidden window cannot prove what reaches the glass, so the owner judges feel.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
The pure drag value holds the state. The layer draws one block and one time label. The probe feeds positions to the layer, never real input.

### Key Components
See [Files to Change](spec.md#3-scope).

### Data Flow
Page inputs become a snapshot, views draw it, a change leaves as one proposal to the commit gate.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Shared parts: Grid and strip hook points. 003 and 004 are done, so no one else holds them.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Write the drag behaviour tests and the frame probe.
2. Build the SwiftUI layer and measure it.
3. Move the layer to AppKit only if the measure fails.
4. Record both readings.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Run the named checks of [the spec](spec.md#4-requirements) once at the end with suite filter `CalendarDragSpeed|CalendarTimeDrag|CalendarScreen|Convention`. Edge cases: Drag over midnight, over a summer time change, past the grid edges, while the grid scrolls, over a live block, while the data refreshes under the pointer. New suites go into `scripts/gate-config.sh` and `app/scripts/run_ci_test_shard.sh`. A picture shows no pointer, click, focus or tooltip, so test those in a hosted window.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

003 and 004.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Remove the layer; blocks stay readable and are edited in the panel.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map).
<!-- /ANCHOR:phase-deps -->
