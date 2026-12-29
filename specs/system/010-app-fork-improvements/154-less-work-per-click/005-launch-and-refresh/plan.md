---
title: "Implementation Plan: Refresh only changed library sections"
description: "Introduce section keys and map reuse."
trigger_phrases:
  - "launch and refresh plan"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Refresh only changed library sections

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context
Swift on macOS 14.2 or later.

### Overview
Refresh only changed library sections.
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
Use LibrarySnapshot sections for timeline, dictations, meetings, browser and participants. Extend existing keys with applicable dates, page size, offset, origin, application, folder, order and locale. Include direct state changes. A hit must still repair a divergent section and reconcile selection. Derive names once per changed participant set. Keep rows and pagination flags consistent. Missing version forces a read. Compare actual results before assigning changed values. Never cache failure as successful emptiness.

Measure per-slot misses with syncAppStateStoreRead. Count SQL statements, rows and main-actor time separately, including selected-row fallback and version reads. On cold paths only, use worker actors (macOS 12) with separate safe store handles for independent sections. Keep mutable cache access isolated. Recheck version, filters and request generation before main-actor publication. Repeat invalidated reads. Preserve status, device filters, source refresh and capture updates even on hits.

### Key Components

```swift
if let version, old.key == Key(version, filters) { return old }
let fresh = try await reader.load(filters)
guard generation == currentGeneration else { return }
```

### Data Flow
Read sections feed a versioned snapshot and then the main actor. Use a preseeded hidden home to isolate process to first page. Replay only safe startup phases with injected services. Never invoke production start. Separate setup, database, first sync, controls and each first visit. Record skipped services.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

controller.swift refreshUI and syncAppState, library-read-cache.swift, new library-snapshot.swift.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Fail unchanged and filters. Measure hidden launch separately.
2. Introduce section keys and map reuse.
3. Publish changed results with consistent pagination.
4. Overlap only proven independent cold reads.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Run the named checks in [the spec](spec.md#4-requirements) with suite filter `LibraryRefresh|LibraryReadCache|Meetings|Speed`. Repeat the [edge cases](spec.md#l2-edge-cases).
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Leave recording and calendar functions to 007 and 008. Serialize all three edits to controller.swift.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Return each section to synchronous refresh with the existing read cache. Remove concurrent reads first if ordering fails. Remeasure after rollback.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map).
<!-- /ANCHOR:phase-deps -->
