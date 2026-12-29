---
title: "Implementation Plan: Writing to a provider, and undo"
description: "Draft fields, Mac writing, what each provider can do, and the way back"
trigger_phrases:
  - "calendar writing and undo plan"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Writing to a provider, and undo

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context
Swift, SwiftUI and AppKit on macOS 14.2 or later.

### Overview
Give the page one write layer that tells the truth about each provider and can undo.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
The [entry condition](spec.md#phase-context) holds.

### Definition of Done
`CalendarWrite` suite and the unchanged `GoogleCalendar` and `MicrosoftCalendarClient` suites.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
The page asks the capability table first, then the client. The journal keeps the event as it was before each write. It lives in memory and ends with the app.

### Key Components
See [Files to Change](spec.md#3-scope).

### Data Flow
Page inputs become a snapshot, views draw it, a change leaves as one proposal to the commit gate.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Shared parts: The provider clients and the editing protocol, which the Settings event popover also uses. Its behaviour stays.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Write the failing request and undo tests.
2. Extend the draft and both clients.
3. Add the Mac writer behind a protocol.
4. Add the capability table and journal.
5. Run the named suites.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Run the named checks of [the spec](spec.md#4-requirements) once at the end with suite filter `CalendarWrite|GoogleCalendar|MicrosoftCalendarClient|CalendarEvent|CalendarMonitor`. Edge cases: Token expired mid write, an event changed elsewhere, a calendar that turned read only, all day across time zones, a series with exceptions, restore that returns a new id. New suites go into `scripts/gate-config.sh` and `app/scripts/run_ci_test_shard.sh`. A picture shows no pointer, click, focus or tooltip, so test those in a hosted window.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

001 and the read fields of packet 146. It runs beside 002 to 007.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Remove the new files and restore the three client files and the sentence.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map).
<!-- /ANCHOR:phase-deps -->
