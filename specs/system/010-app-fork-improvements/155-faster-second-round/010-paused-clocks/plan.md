---
title: "Implementation Plan: Let paused recording clocks rest"
description: "Provide a single date for immutable elapsed time and the existing periodic dates while running."
trigger_phrases:
  - "paused clocks plan"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Let paused recording clocks rest

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context
SwiftUI TimelineView and TimelineSchedule on macOS 12. The app requires 14.2.

### Overview
Provide a single date for immutable elapsed time and the existing periodic dates while running.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
Compare a hidden populated pause with the same unpaused hosts and an empty host.

### Definition of Done
Meet the chosen energy proxy and both schedule checks. Keep identical running intervals.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Implement RecordingClockSchedule: TimelineSchedule with an Equatable paused flag and existing interval. Keep the same TimelineView position. Return the initial entry only when frozen. Delegate to PeriodicTimelineSchedule otherwise. Check that changing the schedule resumes delivery while mounted. Avoid an identity reset on the bar or button.

### Key Components

```swift
func entries(from startDate: Date, mode: Mode) -> AnySequence<Date> {
    if frozen { return AnySequence([startDate]) }
    let live = PeriodicTimelineSchedule(from: startDate, by: interval)
    return AnySequence(live.entries(from: startDate, mode: mode))
}
```

### Data Flow
Observe paused state and recorded time outside the tick. Freeze when both agree. Use current time for the transition value. Reuse the same formatted string for text and truncation. Keep the nil and pinned cases in meetings-today-overview.swift:410–413 and each host. Follow controller.swift:2158–2174 and floating-indicator-controller.swift:503,895 for updates.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Recorder, sidebar, detail and Meetings only. Leave processing and alerts live.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Count requested dates.
2. Apply the schedule to elapsed fields.
3. Check publication and energy.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Drive elapsed time with explicit dates. Compare paused and resumed strings, event order and accessibility actions. Exercise missing and inconsistent state before both publications arrive. Trace active scheduling through the next changing second.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Use 001 idle scenarios. No production timer or poll.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Restore the periodic schedule if savings miss the chosen gate, callbacks continue, the next second is late or focus changes. No stored state changes.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

May overlap 002 and 004–009. Sequence folders-page.swift with 003 and meeting-detail-view.swift with 154/004.
<!-- /ANCHOR:phase-deps -->
