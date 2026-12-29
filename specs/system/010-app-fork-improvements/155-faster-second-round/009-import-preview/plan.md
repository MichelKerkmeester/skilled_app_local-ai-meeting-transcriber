---
title: "Implementation Plan: Give each import preview one cancellable reader"
description: "Run the preview on a worker with cancellation tied to the sheet."
trigger_phrases:
  - "import preview plan"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Give each import preview one cancellable reader

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context
Swift Task and withTaskCancellationHandler (macOS 10.15 with concurrency support). Use DictationStore(databaseURL:readOnly:) at core/dictation-store.swift:131.

### Overview
Run the preview on a worker with cancellation tied to the sheet.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
Trace a cancelled first block, a mixed success and an isolated long VTT parse.

### Definition of Done
Meet the independent cancellation and snapshot gates. Confirm no change to stored results.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Copy URLs and resolved database URL on main. Give ImportPreviewReader.read a Sendable result of records, IDs and file preview. Construct the sheet value on main for the latest generation only. Guard errors and cleanup the same way. Use a worker-local read-only store for the same two lookups with existing fallback. Call synchronous FileImportReader.read inside the worker.

### Key Components

```swift
let job = Task.detached(priority: .userInitiated) { try load(input) }
return try await withTaskCancellationHandler {
    try await job.value
} onCancel: { job.cancel() }
```

### Data Flow
Check before and after each read, before either query and on each ZIP block. Rethrow CancellationError before the generic catch at core/granola-import.swift:101–102. Check CSV every 4,096 scalars and each record (145,183). Add internal throwing overloads for preview parsing. Check every 128 cue lines through core/file-import.swift:1182,1279,1321,1448. Keep nonthrowing callers intact. Retain the authoritative checks at store time.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Preview and Cancel only. Never cancel a confirmed write.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Trace worker lifetime.
2. Protect generation and cancellation.
3. Check query placement independently.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Drive sheet actions directly. Compare parsed records, selected count, file pairs, move-back edits and both store reports. Count security scopes at exit. Inject cancellation at boundaries without timers.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Use 001 stage hooks and the 153 fixtures.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Restore each original read path below its gate. Revert on a leaked scope, late result, stale UI or identity difference. No database rollback is needed.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

May overlap 002–008 and 010. Sequence controller.swift edits with 154/004–005 and 007.
<!-- /ANCHOR:phase-deps -->
