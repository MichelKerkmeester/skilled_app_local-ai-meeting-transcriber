---
title: "Implementation Plan: Read a long waveform without blocking the next one"
description: "Propagate the player's cancellation to the scanning task and reuse its scratch buffer."
trigger_phrases:
  - "waveform read plan"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Read a long waveform without blocking the next one

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context
AVAudioFile and AVAudioPCMBuffer (macOS 10.10), Swift tasks and actors (12) on 14.2.

### Overview
Propagate the player's cancellation to the scanning task and reuse its scratch buffer.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
Generate a cold one-hour PCM file and a ten-second file before timing. Use the same switch boundary and warm controls. Supply a silent player substitute.

### Definition of Done
Meet all gates with identical peak arrays and lifetime traces.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Await the existing asynchronous waveformLoader directly from each view task. Its production implementation hops to RecordingWaveformCache. Keep I/O inside that actor. Check cancellation on entry, before every read and before publishing a completed cache value. A second caller on the same key retains its own request and hold. It may retry after a cancelled first read.

Allocate once outside the loop. Use min(capacity, remaining) and process only buffer.frameLength. Preserve bucket calculation, channel peak, normalisation and duration. Keep the existing file stamp and atomic persistence. On unexpected EOF or allocation failure do not cache partial peaks.

### Key Components

```swift
try Task.checkCancellation()
let data = try await waveformLoader(url)
try Task.checkCancellation()
guard recordingPath == expectedPath else { return }
```

### Data Flow
Hold MeetingAudioHold through the final read or transfer it to playback. A cancelled request neither unloads the successor nor reports an error. Keep silence scanning after first waveform publication and measure it separately.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Recording and transcript player. Check other RecordingWaveformData.load consumers for unchanged output.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Capture switch overlap.
2. Propagate cancellation.
3. Reuse storage and test the tail.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Run player, stale-read and audio cleanup suites. Suspend a fake decoder at an explicit read barrier. For timing signal the switch from the real read without sleeping. Check memory, disk and replaced-file cases.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Retain current path guards and shared player handover. Use the silence scanner's existing single-buffer pattern (meeting-silence-scanner.swift:53–71).
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Below either gain, at one stale frame, early hold release or later warm result, restore original loading and allocation. Keep all existing stale-result guards.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

May overlap 002–004 and 006–010. Keep player views separate from 154's transcript list.
<!-- /ANCHOR:phase-deps -->
