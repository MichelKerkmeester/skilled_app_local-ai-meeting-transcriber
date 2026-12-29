---
title: "Implementation Plan: Day and week grid"
description: "Hours, blocks, overlaps, the line of now and the block states"
trigger_phrases:
  - "calendar day week grid plan"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Day and week grid

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context
Swift, SwiftUI and AppKit on macOS 14.2 or later.

### Overview
Draw day and week as in A: fixed hour of 51 points, scroll, today in view, tinted blocks.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
The [entry condition](spec.md#phase-context) holds.

### Definition of Done
`CalendarGrid` suite and hosted pictures of an empty, a full and an overlapping week at 1440 and 1024 points.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
A grid model turns the page inputs into positioned blocks. The view holds no rules. Block content compares on its display values.

### Key Components
See [Files to Change](spec.md#3-scope).

### Data Flow
Page inputs become a snapshot, views draw it, a change leaves as one proposal to the commit gate.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Shared parts: Event card, a shared part. Its present forms keep their look: the filled states are new forms.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Write the failing grid tests.
2. Add the filled card forms.
3. Build the grid, blocks and line of now.
4. Compare hidden pictures with the drawings A 01, 02, 05, 06, 11, 12.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Run the named checks of [the spec](spec.md#4-requirements) once at the end with suite filter `CalendarGrid|CalendarDayLayout|EventCard|Convention|DesignSystem`. Edge cases: 23 and 25 hour days, a block at midnight, ten events at one time, a title of one long word, a non-default first weekday. New suites go into `scripts/gate-config.sh` and `app/scripts/run_ci_test_shard.sh`. A picture shows no pointer, click, focus or tooltip, so test those in a hosted window.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

002.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Restore the event card and remove the new files.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map).
<!-- /ANCHOR:phase-deps -->
