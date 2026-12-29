---
title: "Implementation Plan: Provider checks"
description: "Settle what Google, Microsoft and the Mac can do before code promises it"
trigger_phrases:
  - "calendar provider checks plan"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Provider checks

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context
Swift, SwiftUI and AppKit on macOS 14.2 or later.

### Overview
Give every provider fact a status and a source before phases 008, 009 and 010 rely on it.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
The [entry condition](spec.md#phase-context) holds.

### Definition of Done
A reader check: no row lacks a status, every Documented row has a page address, every Open row has a safe behaviour.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
One table, one row per function and provider. A fact with no document is Open. Never turn Open into Documented from memory.

### Key Components
See [Files to Change](spec.md#3-scope).

### Data Flow
Page inputs become a snapshot, views draw it, a change leaves as one proposal to the commit gate.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Shared parts: None.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. List the calls and fields phases 008 to 010 need.
2. Fill the facts table from the published documents.
3. Write the invented requests and answers.
4. Mark what only the owner can try with an own account.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Run the named checks of [the spec](spec.md#4-requirements) once at the end with suite filter `none, documents only`. Edge cases: An account type that lacks a feature, a calendar without write access, a guest list the organizer hid. New suites go into `scripts/gate-config.sh` and `app/scripts/run_ci_test_shard.sh`. A picture shows no pointer, click, focus or tooltip, so test those in a hosted window.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Nothing. It can start at once.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Delete the facts file.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map).
<!-- /ANCHOR:phase-deps -->
