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
At least 10% fewer process CPU seconds or wakeups over ten idle minutes. Select the affected counter before changes. Record both and compare footprint and leaks after 50 visits and idle.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Compare ordered arrays before writing on MainActor (Swift concurrency, macOS 12). Count attempted assignments separately from downstream body runs. Share only overlapping identical available-calendar reads using one Task per reader, permission state and change generation. Clear by task identity on completion or error. A new calendar change starts a fresh generation even within a minute. Check cancellation per caller and reject stale publication.

Retain the minute timer, start checks and all event query freshness tests. Never return early from the caller on an equal calendar list. Each required notification check, monitor refresh and attendee reconciliation must still run at its existing deadline.

### Key Components

```swift
let calendars = await pending.value
guard !Task.isCancelled, generation == current else { return }
if appState.availableEventKitCalendars != calendars {
    appState.availableEventKitCalendars = calendars
}

Sample process CPU time and interrupt wakeups at the walk’s after_50_meetings and after_idle checkpoints with task_info and TASK_POWER_INFO (available on macOS 14.2). Use end minus start for each. Supply only synthetic minute ticks and calendar answers. Measure the existing timer over real idle minutes without polling.
```

### Data Flow
Each caller awaits its answer and continues its own event checks.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

controller.swift calendar refresh functions and new calendar refresh tests.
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

Run the named checks in [the spec](spec.md#4-requirements) with suite filter `IdleCalendar|Calendar|Notification|Speed`. A changed event can arrive with an unchanged calendar list. Replay moves, account disablement, midnight and access loss with invented events. Compare reminder IDs, order and deadlines.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Leave syncAppState to 005 and recording to 007. Keep calendar-monitor.swift, account queries and notification scheduling unchanged.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Remove task sharing first. Restore independent reads and assignments if needed. Leave timer cadence intact. Repeat the same hidden cases on the restored path.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map) and the entry condition above.
<!-- /ANCHOR:phase-deps -->
