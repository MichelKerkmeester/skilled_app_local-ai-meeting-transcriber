---
title: "Implementation Plan: New event, guests and the Folder field"
description: "The form in the panel and filing the recording in advance"
trigger_phrases:
  - "calendar new event and folder plan"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: New event, guests and the Folder field

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context
Swift, SwiftUI and AppKit on macOS 14.2 or later.

### Overview
Make and edit an event in the panel and remember its folder.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
The [entry condition](spec.md#phase-context) holds.

### Definition of Done
Both suites, a store migration test on a copy of an invented library, hosted pictures against A 07.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
The form edits a draft and sends a proposal. The folder is stored after the provider returns the event identity.

### Key Components
See [Files to Change](spec.md#3-scope).

### Data Flow
Page inputs become a snapshot, views draw it, a change leaves as one proposal to the commit gate.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Shared parts: The store schema and the controller. No other phase of this packet edits them.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Write the failing form and folder tests.
2. Add the table and the one place a recording takes its folder.
3. Build the guest field and the form.
4. Send save to the gate.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Run the named checks of [the spec](spec.md#4-requirements) once at the end with suite filter `CalendarForm|CalendarEventFolder|DictationStore|MeetingFolder|Convention`. Edge cases: An address typed twice, a name with no address, an event moved to another calendar, a series edited from one occurrence, a folder renamed or moved. New suites go into `scripts/gate-config.sh` and `app/scripts/run_ci_test_shard.sh`. A picture shows no pointer, click, focus or tooltip, so test those in a hosted window.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

007 and 008.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Remove the files. The unused table stays and is harmless.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map).
<!-- /ANCHOR:phase-deps -->
