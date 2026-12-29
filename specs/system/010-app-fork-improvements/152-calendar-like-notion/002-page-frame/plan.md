---
title: "Implementation Plan: Page frame, side nav rail and shared seams"
description: "The new page shell, the rail, the head row, the columns, the tokens and the contracts the other phases fill"
trigger_phrases:
  - "calendar page frame plan"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Page frame, side nav rail and shared seams

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context
Swift, SwiftUI and AppKit on macOS 14.2 or later.

### Overview
Stand up an empty new page beside the present one, with every contract in place, so later phases add files and do not share them.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
The [entry condition](spec.md#phase-context) holds.

### Definition of Done
`CalendarScreen` suite, a hosted window test of the rail and head at 1440 and 1024 points at 100 and 150 percent, both design checks `issues 0`.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
New names start with `CalendarScreen` so old and new live side by side until 012. Each later phase replaces one stub view with its own file.

### Key Components
See [Files to Change](spec.md#3-scope).

### Data Flow
Page inputs become a snapshot, views draw it, a change leaves as one proposal to the commit gate.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Shared parts: Theme tokens and token catalog, the sidebar presentation model, the dashboard root. No other phase edits these until 011.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Write the failing frame tests.
2. Add the tokens and their two changed design rules as proposed text.
3. Add the seam types and stubs.
4. Add the page, head and rail behind the preference.
5. Run the named suites and both design checks.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Run the named checks of [the spec](spec.md#4-requirements) once at the end with suite filter `CalendarScreen|Sidebar|DesignTokenExport|Convention|DesignSystem`. Edge cases: Compact window where the rail is already forced, the overlay sidebar, a recording running, a sidebar with many groups that scrolls. New suites go into `scripts/gate-config.sh` and `app/scripts/run_ci_test_shard.sh`. A picture shows no pointer, click, focus or tooltip, so test those in a hosted window.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

The calendar value code and new read fields of packet 146 joined into the branch: day layout, strip layout, drag, day columns and event details.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Remove the preference branch and the new files.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map).
<!-- /ANCHOR:phase-deps -->
