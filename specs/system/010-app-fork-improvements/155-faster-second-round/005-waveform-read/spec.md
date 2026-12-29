---
title: "Feature Specification: Read a long waveform without blocking the next one"
description: "Opening a second recording can wait behind a long waveform the owner has left."
trigger_phrases:
  - "waveform read spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Read a long waveform without blocking the next one

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | In Progress |
| **Created** | 2026-12-29 |
| **Branch** | `layout-speed2` |
| **Parent Spec** | `../spec.md` |
| **Parent Packet** | system/010-app-fork-improvements/155-faster-second-round |
| **Phase** | 5 of 10 |
| **Predecessor** | 004-search-index-writes |
| **Successor** | 006-chat-validation |
| **Handoff Criteria** | Require faster switching, complete identical peaks and safe recording holds. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

After 001, switch paths during a cold read. Open only when the old scan delays the current one. Keep warm and cold results separate. See the [common rules and sources](../spec.md#shared-gates).
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
Opening a second recording can wait behind a long waveform the owner has left.

### Purpose
Release the reader promptly when the selection changes. Retain the exact audio peaks.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

**Proven.** K:59–60 measured paused playback at 0.3 M/s with zero announcements over 20 ticks. speed-walk.swift:358–359 supplies no recording. Neither measures a cold waveform. The player already rejects a late answer.

```text
$ sed -n '45p' app/native/sources/native-app/meeting-recording-player-view.swift
            guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: framesToRead) else {
```

**Proven.** meeting-recording-player-view.swift:284–325 serializes synchronous misses on an actor. Lines 33–84 allocate inside each 8,192-frame iteration for 512 peaks. An uninterrupted hour at 16 kHz implies 7,032 buffer requests with full reads, by calculation. Lines 644–669 and meeting-transcript-player-view.swift:483–509 await detached tasks and check cancellation afterwards. A stale scan can still occupy the actor. Memory and disk hits skip decoding.

**Estimate.** 150–550 ms sooner on an early switch away from a cold hour. Actual contention needs measurement.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Waveform file reads and their ownership by the two players.

### Out of Scope
Keep capture buffers, transcription, split logic, silence thresholds, playback ticks and 154/006 scroll behaviour unchanged.

### Files to Change
meeting-recording-player-view.swift, meeting-transcript-player-view.swift, new SpeedWaveform and WaveRead tests.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/meeting-recording-player-view.swift
app/native/sources/native-app/meeting-transcript-player-view.swift
app/native/sources/native-app/meeting-audio-cleanup.swift
app/native/sources/native-app/meeting-silence-scanner.swift
```
<!-- /ANCHOR:watch-set -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | WaveRead.buffer: Decode 32 full blocks and a partial tail. Require one PCM allocation, unchanged duration and byte-identical peaks. |
| REQ-002 | WaveRead.leave: Switch A to B during block two. After cancellation allow only the in-flight block. Require zero partial cache entries and zero late callbacks. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-003 | wave-switch: Require ≥25% and ≥50 ms lower switch-to-B-ready p95 with A cold. No later first open, cache hit or gap result. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. Cancellation saves work without making a good recording appear missing.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

Dropping the hold before the last read can race cleanup. A partially read buffer can leave a stale tail. See [rollback](plan.md#7-rollback-plan).
<!-- /ANCHOR:risks -->

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
Bound scratch storage to one block per decoder. Retain the 64-entry limit.

### Security
Generated samples only. No sound output or hardware access.

### Reliability
Keep playhead, lanes, rate, skip settings, shared playback and Space ownership.
<!-- /ANCHOR:nfr -->

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

One frame, short reads, Int16 minimum, float stereo, cache corruption, same path replaced and two clients for one file.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

Estimate 1½ days, medium risk.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

Keep the serial actor. Removing work that no longer has a reader avoids parallel disk pressure.
<!-- /ANCHOR:questions -->
