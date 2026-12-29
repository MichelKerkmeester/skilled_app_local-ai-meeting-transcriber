---
title: "Implementation Plan: Resize without rebuilding each row"
description: "Split the row shell and verify header edges."
trigger_phrases:
  - "width steps plan"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Resize without rebuilding each row

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context
Swift on macOS 14.2 or later.

### Overview
Resize without rebuilding each row.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
Confirm the [entry condition](spec.md#phase-context) and capture the unchanged path.

### Definition of Done
At least 20% lower per-step ready p95 for both hidden divider and resize sequences. Log layout calls, worst step and missed intervals separately.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Keep the frame on the outside of sidebar content. Feed only the height predicate into the pinned or scrolling footer. Keep overlay, rail and top edge decisions live. Extract a row layout shell. Use SwiftUI Layout (macOS 13) to propose the remaining inset width to Name after gaps and fixed cells. Remove competing spacer expansion. Keep the same column order and zero floor as the header.

Keep marks, people, rename, drop coverage and actions live outside equatable text. Include content, column keys, fixed widths, zoom, selection and interaction state in leaf equality (.equatable on 10.15). Never compare opaque closures by ignoring them.

Keep the exact outer timeline key. Derive WeekPresentation per day from displayed label, card forms, current day, content, colour, hover, selection and join state. Pass exact proposals to card layout including the single-day cap. Keep the three ViewThatFits (13) header choices and let the layout choose again on every change.

### Key Components

```swift
let nameWidth = max(0, available - fixed - gaps - 2 * inset)
name.place(at: origin, proposal: .init(width: nameWidth, height: height))
```

### Data Flow
Width enters layout. Only changed display choices reach content.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

dashboard-root-view.swift, design-system/organisms/sidebar-view.swift, design-system/organisms/folder-tree-row.swift, meetings-week-view.swift.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Add stableRange counters and crossing fixtures.
2. Split the row shell and verify header edges.
3. Separate day content and test live updates.
4. Isolate sidebar height and verify preview versus commit.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Run the named checks in [the spec](spec.md#4-requirements) with suite filter `Meetings|Sidebar|Panel|Folder|Zoom|Convention|DesignSystem|Speed`. Stale closures or clipped names. Compare narrow and wide images, live recording badges, event edits, rename focus, selection, hover and drop targets.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Leave folders-page.swift, folders-tree.swift and meetings-view.swift to 002.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Restore fixed cell sizing, the original day hierarchy and sidebar layout independently. Repeat the same hidden cases on the restored path.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map) and the entry condition above.
<!-- /ANCHOR:phase-deps -->
