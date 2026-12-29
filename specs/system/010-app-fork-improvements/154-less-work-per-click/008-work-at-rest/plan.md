---
title: "Implementation Plan: Avoid repeating work while the app rests"
description: "Guard equal assignments and verify deadlines."
trigger_phrases:
  - "work at rest plan"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Avoid repeating work while the app rests

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context
Swift on macOS 14.2 or later.

### Overview
Avoid repeating work while the app rests.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
Confirm the [entry condition](spec.md#phase-context) and capture the unchanged path.

### Definition of Done
Apply the [requirements](spec.md#4-requirements) separately to each affected path.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Compare ordered arrays before writing on MainActor (Swift concurrency, macOS 12). Count attempted assignments separately from downstream body runs. If duplicates are costly, share only overlapping available-calendar reads. Key by an explicit reader revision, permission and change generation. CalendarReader contains closures, so compare no closures. Clear by task identity on completion or error. A new calendar change starts a fresh generation even within a minute. Check cancellation per caller and reject stale publication.

Retain the minute timer, start checks and all event query freshness tests. Never return early from the caller on an equal calendar list. Each required notification check, monitor refresh and attendee reconciliation must still run at its existing deadline.

### Key Components

```swift
let calendars = await pending.value
guard !Task.isCancelled, generation == current else { return }
if appState.availableEventKitCalendars != calendars {
    appState.availableEventKitCalendars = calendars
}

```

Use process CPU and interrupt wakeup deltas from proc_pid_rusage (RUSAGE_INFO_V4 as in performance-budget-tests.swift:355–362). In the hidden walk inject the timer handler with fake calendars, account answers, reminders and monitors. Never start EventKit. Bracket ten minutes inside the app between checkpoint acknowledgements and the next marker. Exclude memory tools, polling and the one-second idle loop. Record a timer-free control separately. Use the same boundaries on both builds.

### Data Flow
Each caller awaits its answer and continues its own event checks.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

controller.swift available-calendar refresh and IdleCalendar tests. Coordinate the hidden measurement with the common driver.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Fail same and overlap with an injected reader.
2. Guard equal assignments and verify deadlines.
3. Share only proven duplicate reads and test cancellation.
4. Compare ten-minute idle counters and all four memory readings.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Run the named checks in [the spec](spec.md#4-requirements) with suite filter `IdleCalendar|Calendar|Notification|Speed`. Repeat the [edge cases](spec.md#l2-edge-cases).
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Leave syncAppState to 005 and recording to 007. Keep calendar-monitor.swift, account queries and notification scheduling unchanged.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Remove task sharing first. Restore independent reads and assignments if needed. Leave timer cadence intact. Remeasure after rollback.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map).
<!-- /ANCHOR:phase-deps -->
