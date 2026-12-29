---
title: "Implementation Plan: Measure scrolling before changing long lists"
description: "A. Record hidden steps and history split. Document which surfaces qualify and stop for review of the numbers."
trigger_phrases:
  - "scrolling and long chats plan"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Measure scrolling before changing long lists

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context
Swift on macOS 14.2 or later.

### Overview
Measure scrolling before changing long lists.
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
**A. Measurement only.** Add a hidden fixture for 40 turns, the longest transcript and expanded folder rows. Drive the existing NSScrollView clip view with scroll(to:) and reflectScrolledClipView (AppKit, 10.0). Use stable host IDs. Expand open and showsAll, verify a long document and traverse the same row boundaries both ways. Draw each one-point step. Keep 600-point jumps separate. Reject clamped or unmoved samples. Separate file validation, SQL, publication, last requested anchor in view, projection, geometry, row creation and layout. Mark selection alone as first response only after layout. Publish p95 and counters per surface. End this phase with a written decision before changing views.

**B. Simple changes.** Cancel surfaces within budget or with no repeated work. For a missed interval with redundant updates, keep raw geometry private and publish only transitions of MeetingChatConversationFade.continues, including viewport changes. Prepare transcript rows, shared names and speaker labels once per messages, speaker names and filter revision. Keep active playback and citations live. For slow turn construction precompute day and scope dividers by turn ID, preceding turn, scope, date and region. Maintain newest and streaming updates. If history I/O dominates, report the split and stop B for that path.

**C. Separate later decision.** Only reopen if optimized folder p95 still exceeds a frame and row construction or layout dominates. Compare the same rows and offsets in the optimized stack, SwiftUI List (10.15) and a view-based NSTableView using makeView(withIdentifier:owner:) (10.7). Reset reused cells fully. Limit this experiment to folder results.

### Key Components

```swift
let next = MeetingChatConversationFade.continues(contentMaxY: end, viewportHeight: height)
if next != showsFade { showsFade = next }
```

### Data Flow
Stable data feeds projections. Geometry changes reach the fade only at transitions.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

new scroll fixtures, meeting-chat-view.swift and meeting-transcript-view.swift in B, isolated folder results prototype in C only.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Fail missing coverage and add projection counters. Reproduce relevant B failures before edits.
2. A. Record hidden steps and history split. Document which surfaces qualify and stop for review of the numbers.
3. B. Implement only qualifying projections and fade changes. Measure again.
4. C. Record a separate decision. Trial both alternatives only on a proven folder bottleneck.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Run the named checks in [the spec](spec.md#4-requirements) with suite filter `ScrollCost|Chat|Transcript|Folder|Speed`. Repeat the [edge cases](spec.md#l2-edge-cases).
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Leave history reads and 003 layouts alone. C follows the 004 anchor and any work on folder geometry in 155. Rebaseline on the same container before each alternative.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Discard the table prototype first. Restore geometry and direct derivation per failed surface. Keep measurement fixtures. Remeasure after rollback.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map).
<!-- /ANCHOR:phase-deps -->
