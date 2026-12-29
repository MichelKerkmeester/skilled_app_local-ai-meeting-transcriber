---
title: "Implementation Plan: Start transcript search with the first letter"
description: "Separate the reason for a refresh from the time of its dispatch."
trigger_phrases:
  - "global search plan"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Start transcript search with the first letter

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context
Swift cancellation and actors (macOS 12), Observation (14), system SQLite progress handler on 14.2.

### Overview
Separate the reason for a refresh from the time of its dispatch.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
Use 320 meetings plus a separate 10,000-document index. Seed transcript hits absent from titles. Keep a sorted answer oracle.

### Definition of Done
Meet all three checks with no growth in queued searches.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Keep .task(id: request) as the lifetime. In GlobalSearchPresentation issue a generation before the first await, including changeToken. Replace debounce semantics with a typed/live reason. Use one running operation and one replaceable pending request per panel. Cancel superseded work immediately. Check generation and cancellation before entering the actor, again before SQL, then before each publication. A stale completion cannot clear a successor's spinner.

In GlobalSearchIndex install a scoped progress handler only on the active SELECT under the existing lock. Check the current task every 1,000 virtual machine operations. Restore on every exit. Map an interrupted cancelled step to CancellationError before partial-source handling. Never interrupt migration or a writer. Keep row and evidence checks for time outside SQLite.

### Key Components

```swift
enum RefreshReason { case typed, live }
// Synchronous, task-bound SELECT only.
sqlite3_progress_handler(db, 1000, { _ in
    Task.isCancelled ? 1 : 0
}, nil)
defer { sqlite3_progress_handler(db, 0, nil, nil) }
```

### Data Flow
Keep 200 candidates and 100 displayed hits, 101 for a person including the extra paging row (core/global-search-service.swift:69–116, panel:55–65). Retain revision retry, sort-by-count before display and later in-place summaries for other sorts.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Global panel, its live refresh and worker reads shared by list badges.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Record the two sleep paths.
2. Change admission and cancellation.
3. Verify ranking through final counts.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Run GlobalSearchPresentation, SearchStart and GlobalSearchIndex checks. Compare each prefix after receipt and the final burst. Exercise People and simultaneous list summaries separately.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Keep existing test entry points via typed/live adapters or update global-search-presentation-tests.swift in this phase.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Below either gain, at one stale result or if burst CPU rises over 10%, remove the scheduling change and scoped callback together. Restore the original reader and compare.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

May overlap 003 and 005–010 after 001. Serialize global-search-index.swift with 004.
<!-- /ANCHOR:phase-deps -->
