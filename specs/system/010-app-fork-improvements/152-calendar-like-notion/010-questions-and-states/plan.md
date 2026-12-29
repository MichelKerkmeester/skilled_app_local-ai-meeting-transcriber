---
title: "Implementation Plan: Questions, limits and failures"
description: "The commit gate: ask before mail, ask which occurrences, say what a provider cannot do"
trigger_phrases:
  - "calendar questions and states plan"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Questions, limits and failures

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context
Swift, SwiftUI and AppKit on macOS 14.2 or later.

### Overview
Put one gate between every proposal and every write.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
The [entry condition](spec.md#phase-context) holds.

### Definition of Done
`CalendarCommit` suite with a fake client counting writes per answer, and hosted pictures of each card.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
The gate reads the capability table, builds the questions in order, then calls the journal and client.

### Key Components
See [Files to Change](spec.md#3-scope).

### Data Flow
Page inputs become a snapshot, views draw it, a change leaves as one proposal to the commit gate.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Shared parts: Sheet footer, only if needed.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Write the failing gate tests with a fake client.
2. Build the card and the gate.
3. Add states, notices and the menu.
4. Compare with A 08, 09, 14, 15, 21.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Run the named checks of [the spec](spec.md#4-requirements) once at the end with suite filter `CalendarCommit|Sheet|ContextMenu|Convention|DesignSystem`. Edge cases: Two drags before the first question is answered, the event changes while the card is open, a guest list of only oneself, a declined event. New suites go into `scripts/gate-config.sh` and `app/scripts/run_ci_test_shard.sh`. A picture shows no pointer, click, focus or tooltip, so test those in a hosted window.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

002 and 008. It runs beside 003 to 007 and 009 against the seam.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Restore the stub gate: nothing is written.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map).
<!-- /ANCHOR:phase-deps -->
