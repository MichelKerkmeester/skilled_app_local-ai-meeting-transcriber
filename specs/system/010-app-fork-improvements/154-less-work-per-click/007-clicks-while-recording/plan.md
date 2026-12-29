---
title: "Implementation Plan: Keep clicks responsive while recording"
description: "Add ordered intake and immutable inputs."
trigger_phrases:
  - "clicks while recording plan"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Keep clicks responsive while recording

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context
Swift on macOS 14.2 or later.

### Overview
Keep clicks responsive while recording.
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
There is no single ordered producer. Register mic and system delivery before launching their completion tasks. Serialize admission briefly at callback entry before the MainActor hop. Number by acceptance and finish each producer exactly once, including empty and cancelled retirements. Capture immutable session ID, generation, start, pause history, zone, speaker, vocabulary and all segment texts and times. Use a single session-owned actor (macOS 12) with one ordered consumer. Actor scheduling alone cannot order independent tasks. Process the next sequence immediately with no batching or dropping.

Keep current whitespace rules, clock labels and vocabulary rendering. Use a worker-owned store. On success retain commit before MainActor publication. On failure preserve current live captions, keep uncommitted words for recovery and never acknowledge a failed write. A readable commit alone cannot prove power-loss safety. Preserve activity, partial lines and provisional speaker order. Check generation again at publication. Suppress stale UI only. Never cancel accepted writes. Preserve the microphone drain and rotation barrier at meeting-session.swift:1372–1418. Seal after both producers finish. Drain accepted work before final persistence or owner cleanup without blocking MainActor. Keep explicit discard separate (controller.swift:11921–11941). Surface write failure, retain pending data and block false success. Reject the design if failure handling loses or delays any output.

Replay identical synthetic traces against original and candidate with deterministic input barriers and paired monotonic timestamps. Include multiple words and segments, blanks, rapid overlap, pauses, resume, stop with queued work, restart, stale callbacks and injected store errors. Compare ordered expected tuples including every token, speaker, adjusted label and original start/end. Read back committed rows from a fresh handle at each acknowledgement and reopen after forced interruption at each boundary. Compare transcript and indicator snapshots including partial captions after every emission.

### Key Components

```swift
actor LiveTranscriptWorker {
    func accept(_ chunk: SequencedChunk) async throws
    func finish(through last: UInt64) async throws
}
```

### Data Flow
Track each intake to its commit or failure, caption and final drain.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

controller.swift callbacks and shutdown, meeting-session.swift delivery completion and new live-transcript-worker.swift.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Fail order on main-actor writes. Capture reference timelines and recovery prefixes.
2. Add ordered intake and immutable inputs.
3. Move append and formatting together. Guard every publication.
4. Seal and drain on stop. Replay interruption and failure cases.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Run the named checks in [the spec](spec.md#4-requirements) with suite filter `RecordingClicks|LiveTranscript|Recovery|MeetingSession|Speed`. Repeat the [edge cases](spec.md#l2-edge-cases).
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Leave refresh and calendar sections to 005 and 008. Do not change audio capture, transcription models, schema or recovery format.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Drain accepted work before switching paths. Restore the original callback and shutdown order as one unit. Never dual-write a session. Remeasure after rollback.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map).
<!-- /ANCHOR:phase-deps -->
