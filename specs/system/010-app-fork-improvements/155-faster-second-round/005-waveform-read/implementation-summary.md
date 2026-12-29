---
title: "Implementation Summary"
description: "A waveform read stops at the next block when its reader leaves, keeps no partial peaks, and refills one buffer. Leaving a cold ten minute recording for a short one drops from 1.1 s to 54 ms in the debug build."
trigger_phrases:
  - "waveform read implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/155-faster-second-round/005-waveform-read"
    last_updated_at: "2026-12-29T23:20:00Z"
    last_updated_by: "layout-spd2"
    recent_action: "Cancellable waveform read, one buffer, WaveRead tests and pair"
    next_safe_action: "Join layout-spd2 after the joined test round"
    blockers: []
    key_files:
      - "app/native/sources/native-app/meeting-recording-player-view.swift"
      - "app/native/sources/native-app/meeting-transcript-player-view.swift"
      - "app/native/tests/transcriber-tests/wave-read-tests.swift"
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-spd2"
      parent_session_id: null
    completion_pct: 90
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: impl-summary-core | v2.4 -->
# Implementation Summary

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:metadata -->
## Metadata

| Field | Value |
|---|---|
| **Spec Folder** | 005-waveform-read |
| **Status** | In Progress |
| **Completed** | 2026-12-29 |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

Both players awaited the waveform inside a detached task, so leaving a recording did not cancel
its read. The read held the waveform cache actor until the whole file was scanned, and the next
recording waited behind it. Now:

1. Both players await `waveformLoader` directly, so the view task's cancellation reaches the read.
2. `RecordingWaveformCache` checks cancellation before a cold read and before it keeps or writes
   the result. A left read keeps nothing in memory and writes no cache file.
3. `RecordingWaveformData.load` checks cancellation before each 8,192 frame block and refills one
   buffer instead of allocating one per block. The bucket arithmetic, peak, normalisation and
   duration are unchanged. A failed allocation now throws instead of returning silent peaks.
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

**Failing first** (`runs/joined/joined-spd2-5base`, base `runs/spd2/base005`): a cancelled read of
a two minute recording finished, kept its peaks and wrote a cache file.

**After** (`runs/joined/joined-spd2-5` and `-5b`, candidate `runs/spd2/c005`): WaveRead and 10 other
player and meetings suites pass, 0 issues. `WaveRead.buffer` compares 32 full blocks and a partial
tail, mono and stereo, with the old per-block reader kept in the test: equal peaks and duration.
`WaveRead.leave` shows a left read throws `CancellationError`, keeps 0 cache entries and 0 files,
and the next recording and a later whole read give the reference peaks.

**Pair** (`L/live/spd2/pair-005`): budget step `leave a cold long recording for a short one`, a ten
minute recording whose reader has left, then a 30 second one on the same cold cache:

| Metric | Base | Candidate | Verdict |
|---|---|---|---|
| Instructions | 27,970 to 28,008 M | 1,340 to 1,343 M | -95%, all rounds, control gaps 0.05% |
| Milliseconds | 1,056 to 1,125 | 53 to 56 | -95%, all rounds |

The test build is a debug build, so a release build saves less time per switch, but the whole
scan of the left recording is gone either way.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| Await the loader directly | A detached task does not take the caller's cancellation |
| Check before each block, not inside it | A block is 8,192 frames, under a millisecond of work |
| No allocation counter | The one buffer is plain in the code, and equal peaks are tested |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| Failing first | `joined-spd2-5base`: left read finished and cached |
| Suites | `joined-spd2-5`, `joined-spd2-5b`: 11 suites, 0 issues |
| Pair | -95% instructions and milliseconds |
<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. The waveform read now runs at the caller's priority instead of utility.
2. A cancel that lands inside a block waits for that block, under a millisecond.
3. The pair step cancels before the read starts. A cancel in the middle stops at the next block;
   only the leave test covers that path at block granularity.
4. The full budget run with this step was not repeated, to keep speed runs short tonight.
<!-- /ANCHOR:limitations -->
