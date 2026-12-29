---
title: "Implementation Plan: Validate Chat without decoding the conversation twice"
description: "Recognise file-free reads at the point where a complete ordered snapshot already exists."
trigger_phrases:
  - "chat validation plan"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Validate Chat without decoding the conversation twice

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context
Existing Swift actor and task cancellation (macOS 12) with Observation publication (14). Target 14.2.

### Overview
Recognise file-free reads at the point where a complete ordered snapshot already exists.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
Time worker reads and issue receipts only for the requested selection or active attempt.

### Definition of Done
Meet all source checks and the separate latency gate for each retained caller.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Extract the exact dependency choice. For history read sessions and hasChatHistory, then load turns once for a surviving selection. With no live files that is the final read. For a file-bearing conversation pass those turns to the existing validator. After validation fetch fresh sessions, flag and turns in the original order so removed answers and reset titles are reflected. Keep the original route for ambiguous or failing reads.

For canPublishSummary load the turns once right before checking state. With live references validate them and reread after validation as today. Always verify pending state, attempt, source version and current dependencies under the existing rules. No await or stored reuse between classification and the file-free check.

### Key Components

```swift
func hasFiles(_ turns: [MeetingChatTurn]) -> Bool {
    turns.contains { turn in
        turn.state != .sourceDeleted &&
        !(turn.fileDependencies ?? turn.fileAttachments ?? []).isEmpty
    }
}
```

### Data Flow
Retain generation and selection guards (674–704,751–759), active request checks, synchronous reload (643–655) and the existing file scrub, including rolling memory and generated title.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Chat history and reasoning summaries in the page and floating view.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Count decodes per call.
2. Check the no-file path.
3. Repeat with stale data and files.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Run ChatRead, ChatAttachment and MeetingChatStore with the old result as oracle. Compare every progress step, not just the final text. Inject cancellation and interleaved deletion.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Keep store privacy checks and the ordered reader. Never infer no files from the composer or session alone.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Below 10% or on any stale answer, increased file-path latency or retained draft loss, restore that caller's two reads. Recheck scrub tests.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

May overlap 002–005 and 007–010. Sequence with 154/003 if it changes coordinator count reads.
<!-- /ANCHOR:phase-deps -->
