---
title: "Implementation Plan: Measure Chat and page bars once"
description: "Cache intrinsic sizes and verify column rounding."
trigger_phrases:
  - "chat and page bar measuring plan"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Measure Chat and page bars once

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context
Swift on macOS 14.2 or later.

### Overview
Measure Chat and page bars once.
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
Give ChatQuestionGridLayout, ChatTwoColumnLayout and TranscriberPageBarLayout one SwiftUI Layout.Cache each (macOS 13). Store one last plan with sizes and offsets. Key it by proposal, actual constraints, spacing, minimums, line metrics, zoom and subview generation. Distinguish nil, infinity and zero. Reset on updateCache and content or typography changes.

Share intrinsic sizes in the question grid but recompute placement columns with the existing rounding rule. Reuse two-column heights only for equal cell widths. For the bar keep intrinsic and wrapped control measurements separate. Always place relative to current origin.

Only if a changed count wakes unrelated readers, keep stable per-session observable counts (Observation, 14). Preserve ChatHistoryIndexRow equality for selection and the outer menu with current actions. Key requests on ordered IDs and updates. Reject cancelled or older answers. Read only in history row bodies for metadata, help and spoken text. Match results by ID and update revision. Drop removed sessions.

### Key Components

```swift
struct Cache { var last: (Key, Plan)? }
func updateCache(_ cache: inout Cache, subviews: Subviews) {
    cache.last = nil
}
```

### Data Flow
Sizing supplies the last plan. Placement validates it before reuse.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

chat-popover-metrics.swift, chat-popover-chrome.swift, design-system/molecules/page-bar.swift.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Trace all three layouts. Reproduce duplicate requests or count invalidation separately.
2. Cache intrinsic sizes and verify column rounding.
3. Reuse constrained heights and bar plans.
4. Move count reads to rows where the trace warrants it.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Run the named checks in [the spec](spec.md#4-requirements) with suite filter `Chat|PageBar|Zoom|DesignSystem|Speed`. Repeat the [edge cases](spec.md#l2-edge-cases).
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Leave meeting-chat-view.swift to 006 and meeting-detail-view.swift to 004.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Remove each cache separately and restore sidebar state ownership. Keep the existing folded composer. Remeasure after rollback.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map).
<!-- /ANCHOR:phase-deps -->
