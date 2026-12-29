---
title: "Implementation Plan: Keep width changes in the Meetings layout"
description: "Separate semantic reads from the width proposal before introducing another cache."
trigger_phrases:
  - "meetings shell plan"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Keep width changes in the Meetings layout

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context
SwiftUI ViewThatFits and Layout (macOS 13), Observation (14). Target 14.2.

### Overview
Separate semantic reads from the width proposal before introducing another cache.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
Pin the minute. Use the same host to count actual header candidate measurements and body calls independently.

### Definition of Done
Meet all gates with identical pixels and accessibility trees at each crossing.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Extract FoldersPageInputs above GeometryReader. Resolve current input, existing content, ring day and week there. Keep observed selection, loaded notes and live ownership fresh in local readers. Pass the value down. A width-only call computes panel coverage, visible columns, table widths and live card fit. Preserve the existing browser update on actual input changes.

In MeetingsWeekTimeline keep picker state and weak areas stable. Supply a single shown-days value to height, hidden count and cards. Give a WeekHeader child just titles, fold, hide, count, open and styling inputs. Route commands through stable bindings reading current state. Keep ViewThatFits in current order. An unchanged header body can still receive new proposals. Count actual subview calls with a transparent test Layout. Remove the wrapper for time trials.

### Key Components

```swift
let input = pageInputs()
return GeometryReader { proxy in
    widthContent(input, size: proxy.size)
}
// Header inputs omit width. Children still receive the real proposal.
```

### Data Flow
Recompute on locale, zone, minute, event, filter, selection or formatting changes. Keep pageWidth for card fitting (meetings-week.swift:147–156). Recheck the live line directly.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Meetings list and week only. The picker plate owns the monitor (meetings-week-view.swift:416–417,458–515).
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Separate layout and data counts.
2. Move input reads outwards.
3. Isolate the header and verify crossings.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Run ShellCost and SpeedWidthSteps. Compare a fresh host at each boundary ±1 pt. Call dismissal logic directly with invented coordinates. Check focus return and latest menu actions after a live change.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Keep FoldersContentCacheBox, app storage and the current three title forms.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Below 15%, with any late crossing or stale action, restore the width-scoped context and original header separately. Keep the probes.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

May overlap 002 and 004–009. Serialize folders-page.swift with 010 and 154/004,006.
<!-- /ANCHOR:phase-deps -->
