---
title: "Implementation Plan: Prove a gain on a busy Mac"
description: "Use one driver for timing and attribution."
trigger_phrases:
  - "honest timings plan"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Prove a gain on a busy Mac

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context
Swift, ContinuousClock (macOS 13), OSSignposter (12), AppKit layout and the existing run.sh comparison code. Target 14.2.

### Overview
Use one driver for timing and attribution.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
Replay the old pairs as descriptive only. Freeze the fixture, target, threshold, seeds and rejection rules before collecting new samples.

### Definition of Done
Meet all four requirements. Verify identical probes and save accepted and rejected pairs.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Give each reset, input, flush and usable result an action and generation. Drive the real preview closure in dashboard-root-view.swift:225–230 using drawn units. Fire commit once. Retain the old store-written series under its old label. Read actual divider and content frames, editor layout, expected IDs, counts, focus and last turn geometry after draw. Do this for walk and profile. Gate setup and reset on state transitions instead of settle calls (speed-walk.swift:285–292,507–515,567–587). Attach listeners before dispatch. A deadline can only fail.

Time using start-to-flush and start-to-final-flush. Keep work counters outside the time path where possible. Record reset intervals separately. sample output without timestamps is descriptive. Use explicit per-function intervals inside actions for attribution. Require positive counter controls on real calls or mark the metric unavailable.

### Key Components

```swift
struct Receipt: Equatable {
    let generation: Int
    let ids: [Int]
    let laidOut: Bool
}
// A probe subscribes before dispatch and checks the current state too.
let target = initialDrawnWidth - CGFloat(step + 1)
preview(target)
```

### Data Flow
Add a manifest beside each speed build with source revision and dirty input digest, executable digest, build options, SDK, architecture and probe version. Verify it from --app on every launch. Log actual optimisation, whole-module mode, link-time optimisation, dead stripping and executable, resources and bundle bytes. run.sh:171–187 selects SwiftPM. The Xcode override at build_native_app.sh:125–127 does not establish those flags.

Write raw grouped numeric samples after the measured action. Add the proposed pair command in the [parent](../spec.md#shared-gates). Randomise in balanced blocks, start a fresh isolated process on each side and aggregate by matched pair. Use the same comparison for the other scenarios.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Hidden host and reports. The production dashboard receives no driver.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Capture a wrong trajectory.
2. Unify the drivers.
3. Calibrate before decisions.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Run SpeedProof, SpeedWidthSteps and PerformanceBudget counts. Compare identical one-off and warm actions separately. Pin each seed. Treat zero denominators as undecided.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Reuse the current signpost labels at speed-signposts.swift:25–59. Bind numeric scenario callbacks once here.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

At one false approval or ≥2% overhead, withdraw the new verdict, isolate heavy counters and repeat A/A. Leave original results intact and labelled. No child proceeds on bad data.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Reserve shared instrumentation until controls pass.
<!-- /ANCHOR:phase-deps -->
