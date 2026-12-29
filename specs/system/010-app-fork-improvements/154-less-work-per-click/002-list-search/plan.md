---
title: "Implementation Plan: Search without rebuilding the list structure"
description: "Fail weekBound, then bound retention."
trigger_phrases:
  - "list search plan"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Search without rebuilding the list structure

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context
Swift on macOS 14.2 or later.

### Overview
Search without rebuilding the list structure.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
Confirm the [entry condition](spec.md#phase-context) and capture the unchanged path.

### Definition of Done
At least 15% lower letter p95 to correct rows. Measure six field-editor insertions together and separately through final matching counts. Neither rows nor decorations may arrive later.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Observe NSLocale.currentLocaleDidChangeNotification on the browser owner. Advance a formatting revision even when the identifier stays equal. Carry it with locale, calendar identity, first weekday and zone through outer, week, row, width and index keys. Clear prepared weeks. On every week access retain at most the viewed week and two neighbours each side using calendar arithmetic. Key statistics by effective series sorted by ID including folder, event ID, occurrence identity and start. Use the same merged records for the result.

Build immutable FoldersTreeIndex once per filtered library, summaries, sort and formatting revision. Store ordered children, direct meetings, ancestors, newest subsets and original scoped order. In project, compare trimmed words once per title with caseInsensitive and diacriticInsensitive. Use hits for tree expansion and for scoped IDs in original request order before GlobalSearchIndex.maximumSummaryCount. Preserve folder-name hits, Unfiled, older rows and clear state.

Keep BrowserSearch in the persistent browser owner with Observation (macOS 14). Place WeekHost beside a stack of SearchTools and BrowserResults. Move query, total and row count reads into these children. Publish title rows synchronously. Replace the sleep with immediate cancellable matchSummaries. Guard success and failure by generation, query, scope, filters and revision. Clear invalid counts on change.

### Key Components

```swift
@MainActor @Observable final class BrowserSearch {
    var query = ""
    var result = BrowserResult.empty
    var generation = 0
}
```

### Data Flow
Library revisions feed the index. Each query produces rows and scoped IDs together.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

folders-page.swift, folders-tree.swift, meetings-view.swift, new browser-search.swift.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Fail region, then repair formatting keys.
2. Fail weekBound, then bound retention.
3. Fail series, then key by effective records.
4. Fail burst and compare scoped IDs. Build the index.
5. Move query observation and guard asynchronous counts.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Run the named checks in [the spec](spec.md#4-requirements) with suite filter `Meetings|Search|Folder|Panel|Convention|DesignSystem|Speed`. Wrong scope or lost state. Compare IDs against existing ordering above the cap. Cover accents, marked text, rapid clear, presets, first-row reveal, rename, filters, live edits and return focus.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Leave week and row views and dashboard to 001. Preserve their input types. Hand browser state to 004 after integration.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Keep all three fault repairs. Restore the original tree and observation boundaries if speed misses. Retain immediate safe reads without a timer. Repeat the same hidden cases on the restored path.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map) and the entry condition above.
<!-- /ANCHOR:phase-deps -->
