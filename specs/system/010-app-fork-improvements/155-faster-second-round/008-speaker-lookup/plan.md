---
title: "Implementation Plan: Find speakers sooner after Stop"
description: "Bound possible overlaps, then apply the existing speaker rules in their original order."
trigger_phrases:
  - "speaker lookup plan"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Find speakers sooner after Stop

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context
Plain Swift arrays and binary search on macOS 14.2. No new dependency.

### Overview
Bound possible overlaps, then apply the existing speaker rules in their original order.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
Profile a full synthetic stop and a format-only run. Separate real service duration as unknown.

### Definition of Done
Meet all gates with identical outputs on normal, resumed and interrupted stops.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Build SpeakerIntervals once in micSpeakerResolver and once per eligible formatter route. Keep original ordinals. Sort by start, retaining the greatest end seen up to each position. Binary search the first prefix maximum strictly above query start and the first start at or beyond query end. Recheck actual overlaps. Visit candidates in original order for the same Float additions and ties.

For ordinary speech retain the 0.1 s minimum and existing two-second midpoint fallback on the full array. Keep the five-second local significance rule. Conservative file matching uses Double bounds and no nearest fallback (audio-file-import-controller.swift:502–528). Preserve these distinct comparisons. Use the original scan for nonfinite, reversed, small or very dense inputs.

### Key Components

```swift
let lo = firstGreater(prefixEnd, start)
let hi = firstAtLeast(starts, end)
guard lo < hi else { return [] }
return entries[lo..<hi].map(\.ordinal).sorted()
```

### Data Flow
Record drain, retained audio, final chunks, diarization, reconciliation, title, latest manual notes, summary completion and persistence. Use the same deterministic callbacks and inspect input equality in memory. Treat controller.swift:12530–12552 resume/save and 12638–12641 optional later full pass as distinct milestones.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Stop, retranscription and long audio import. No stored transcript edits.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Count comparisons.
2. Index only eligible routes.
3. Verify the full output pipeline.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Run SpeakerAttribution, TranscriptReconciler, TranscriptFormatter and audio import checks. Compare indexed and reference results on seeded, shuffled and adversarial intervals. Verify speaker changes still block merges.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Supply fake completion signals through 001. No model downloads, real audio devices or backend calls.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Below either local gate or on any output mismatch, restore the original resolver for that path and run the same fixtures again.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

May overlap 002–007 and 009–010. Keep meeting-session.swift and controller.swift read-only here.
<!-- /ANCHOR:phase-deps -->
