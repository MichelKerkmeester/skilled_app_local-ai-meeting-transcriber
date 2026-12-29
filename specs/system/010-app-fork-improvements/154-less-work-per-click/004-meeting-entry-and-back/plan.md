---
title: "Implementation Plan: Open a meeting and return to the same place"
description: "Move reads and replace length keys."
trigger_phrases:
  - "meeting entry and back plan"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Open a meeting and return to the same place

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context
Swift on macOS 14.2 or later.

### Overview
Open a meeting and return to the same place.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
Confirm the [entry condition](spec.md#phase-context) and capture the unchanged path.

### Definition of Done
At least 12% lower p95 on each targeted entry or Back interval. End on usable editor and rail or restored interactive rows. Record editor, rail and restoration separately.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Start MeetingContextWorker at selection. Pass immutable Sendable inputs and worker-owned read handles. Start independent reads with async let (Swift concurrency on macOS 12). Keep the existing attendance barrier for related meetings. Cancel superseded work. Publish on MainActor only for the current ID and revisions of notes, transcript, speakers, threads, folder membership, siblings and display mode. Replace the rail task key with those revisions. Preserve partial error handling.

Retain a single browser presentation with query, expansion, row ID and offset. Bind scrollPosition(id:) on macOS 14 with stable targets. Restore the residual offset in the existing scroll host after layout. Explicit navigation wins. If deleted, choose the next surviving neighbour.

Keep editor session and undo manager. Skip measureBlockFrames only after a complete matching pass for text and block revision, container width, origin, font, zoom and attachment metrics. Clear on TextKit invalidation. Defer viewport-only NSTextLayoutManager (12) until full-range cost is isolated.

### Key Components

```swift
actor MeetingContextWorker {
    func load(_ input: RailInput) async throws -> RailSnapshot
}
guard !Task.isCancelled, snapshot.key == currentKey else { return }
```

### Data Flow
Selection starts reads. The current revision alone can populate the rail.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

meeting-detail-view.swift, notes-block-editor.swift, new meeting-context-worker.swift and browser-presentation.swift, meetings-view.swift after 002.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Fail rail and frames. Count mounts separately from bodies.
2. Move reads and replace length keys.
3. Guard identical editor passes and verify undo.
4. Attach one browser model and restore offsets.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Run the named checks in [the spec](spec.md#4-requirements) with suite filter `MeetingEntry|Meetings|Notes|Folder|Speed`. Stale rail, broken caret or jumping list. Check citations, attendance, deleted targets, Chat return, unsaved edits, undo and selection after rapid navigation.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Leave controller.swift to 005 and folder results to 006. Reuse the search owner.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Reinstate the original rail loader, frame calls or browser attachment separately. Keep the search repairs. Repeat the same hidden cases on the restored path.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map) and the entry condition above.
<!-- /ANCHOR:phase-deps -->
