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
At least 15% lower affected scroll-step or long Chat ready p95 for B. Require 25% lower folder p95 for C. Judge separately.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
**A. Measurement only.** Add a hidden fixture for 40 turns, the longest transcript and expanded folder rows. Drive the existing NSScrollView clip view with scroll(to:) and reflectScrolledClipView (AppKit, 10.0). Traverse equal offsets forward and back in one-point steps, drawing every step. Mark history read, publication, first usable turn, projection, geometry changes, row creation and layout separately. Publish p95 and counters per surface. End this phase with a written decision before changing views.

**B. Simple changes.** Cancel surfaces within budget or with no repeated work. For a missed interval with redundant updates, keep raw geometry private and publish only transitions of MeetingChatConversationFade.continues, including viewport changes. Prepare transcript rows, shared names and speaker labels once per messages, speaker names and filter revision. Keep active playback and citations live. For slow turn construction precompute day and scope dividers by turn ID, preceding turn, scope, date and region. Maintain newest and streaming updates. If history I/O dominates, report it and stop.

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

1. Fail steady with moving geometry and add projection counters.
2. A. Record hidden steps and history split. Document which surfaces qualify and stop for review of the numbers.
3. B. Implement only qualifying projections and fade changes. Measure again.
4. C. Record a separate decision. Trial both alternatives only on a proven folder bottleneck.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Run the named checks in [the spec](spec.md#4-requirements) with suite filter `ScrollCost|Chat|Transcript|Folder|Speed`. Cell reuse may lose rename focus or anchors. Compare first-row reveal, drag, context menu, selection, reading order, draft, bottom pinning, day rollover and live playback.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Leave history loading in meeting-chat-coordinator.swift untouched. Leave folders-page.swift to 002 until a separate table decision. Leave Chat layouts to 003.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Discard the table prototype first. Restore geometry and direct derivation per failed surface. Keep measurement fixtures. Repeat the same hidden cases on the restored path.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map) and the entry condition above.
<!-- /ANCHOR:phase-deps -->
