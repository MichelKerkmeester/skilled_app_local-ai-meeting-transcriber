---
title: "Implementation Summary"
description: "A paused recording no longer asks its clocks for the time once or twice a second."
trigger_phrases:
  - "paused clocks implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/155-faster-second-round/010-paused-clocks"
    last_updated_at: "2026-12-30T07:30:00Z"
    last_updated_by: "layout-spd2"
    recent_action: "MeetingClockSchedule on the recorder, sidebar, meeting page and folders clocks"
    next_safe_action: "Join layout-spd2"
    blockers: []
    key_files:
      - "app/native/sources/native-app/meeting-recording-readings.swift"
      - "app/native/sources/native-app/meeting-recorder-view.swift"
      - "app/native/tests/transcriber-tests/recording-clock-cost-tests.swift"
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
| **Spec Folder** | 010-paused-clocks |
| **Status** | In Progress |
| **Completed** | 2026-12-30 |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

`MeetingClockSchedule` gives one entry while the recording is paused and the periodic entries of
before while it runs. It is still only when both the paused word and the recorded time say paused.
Used by the floating recorder (line, card and hidden dot), the sidebar clock, the meeting page's
recording bar and the live line of the Meetings page. The timeline keeps its place in the view, so
no control is replaced.
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

**Failing first** (`runs/joined/joined-spd2-155base`): a paused recorder, shown and hidden, went on
asking for the time.

**Pair** (`L/live/spd2/pair-010`), budget step `rest on a paused recording`: the line, the hidden
dot and the Meetings clock, paused, for 4 s. Load 11 to 18.

| Metric | Base | Candidate | Verdict |
|---|---|---|---|
| Instructions | 8.9 M | 0.5 M | -94%, all rounds, control gaps 0.0% |
| Milliseconds | the 4 s wait | the same | not a measure here |
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| One schedule type that can stand still | Swapping views would drop keyboard and VoiceOver focus |
| Freeze only when both readings agree | A clock must never stop while its time still runs |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| RecordingClockCost | Zero reads paused, reads again after resume, zero after the second pause |
| RecordingClockSchedule | One entry paused, the old cadence running |
| Recorder, sidebar, meeting suites | `joined-spd2-155b`, 205 suites, passed |
<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. The saving is very small: about 2 million instructions a second for three clocks in the debug
   build. No wake-up count or power was measured.
2. The sidebar and meeting page clocks share the schedule but were not hosted in a test of their own.
3. VoiceOver and keyboard focus across pause and resume were not checked by hand.
<!-- /ANCHOR:limitations -->
