---
title: "Implementation Summary"
description: "Live transcript checkpoints save on a per-recording worker in arrival order; the main thread shows a batch only after its save, and Stop seals the worker before completing the meeting."
trigger_phrases:
  - "clicks while recording implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/154-less-work-per-click/007-clicks-while-recording"
    last_updated_at: "2026-12-30T08:45:00Z"
    last_updated_by: "layout-rest"
    recent_action: "LiveTranscriptWorker wired into the live callback and Stop; RecordingClicks counter tests pass"
    next_safe_action: "Paired Release walks for REQ-003 remain open"
    blockers: []
    key_files:
      - "app/native/sources/native-app/live-transcript-worker.swift"
      - "app/native/sources/native-app/controller.swift"
      - "app/native/tests/transcriber-tests/recording-clicks-tests.swift"
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-rest"
      parent_session_id: null
    completion_pct: 80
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
| **Spec Folder** | 007-clicks-while-recording |
| **Status** | In Progress |
| **Completed** | 2026-12-30. AC-001 and AC-002 are Met; AC-003 remains Unmet |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---
<!-- ANCHOR:what-built -->
## What Was Built

`LiveTranscriptWorker` is a session-owned actor that saves one meeting's checkpoint batches one at
a time in the order they are handed to it. The live callback still builds the entries on the main
thread and still checks whether the lines belong to the live text, but it now awaits the worker
instead of opening a connection and committing on the main thread. A batch is shown only after its
save, exactly as before, and the generation is checked again at publication because the save took
time. A failed save is logged by the worker and the lines are still shown, as before. Stop captures
the recording's worker and seals it after the session has stopped and before the completion that
deletes the checkpoints in its transaction; a sealed worker takes nothing more, so no line can land
after that deletion. The pause write and the provisional speaker names are unchanged: pauses are
rare beside chunks, and the names are memory only.

### Files Changed

| File | Action | Purpose |
|---|---|---|
| `app/native/sources/native-app/live-transcript-worker.swift` | Added | Ordered checkpoint saves off the main thread, with sealing |
| `app/native/sources/native-app/controller.swift` | Changed | Worker created per capture, used in the live callback, sealed by Stop before completion |
| `app/native/tests/transcriber-tests/recording-clicks-tests.swift` | Added | `RecordingClicks` order, clicks-during-save, failure and real-store counts |

No visible part changed, so `app/design-system/` needed no update.
<!-- /ANCHOR:what-built -->

---
<!-- ANCHOR:how-delivered -->
## How It Was Delivered

The old path opened a database connection per chunk batch on the main thread inside
`appendLiveTranscriptCheckpoints`, which parses the schema again per connection. The new path
counts zero main-thread connections over 200 real-store chunks. No separate failing-first build
was run for this step; the count proof stands in for it, and the order test cannot pass on the old
path because there was no worker to feed. Builds `runs/rest/rest-1` and `runs/rest/rest-2` exited
0; the suites ran as `runs/joined/joined-rest-2`.
<!-- /ANCHOR:how-delivered -->

---
<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| Save before showing, off the main thread | A shown line must already be durable for crash recovery, and a click must not wait for the commit |
| One worker per recording, sealed by its Stop | The completion deletes checkpoints in its transaction; sealing behind accepted batches keeps that order without a main-thread check-and-save |
| Generation rechecked at publication | Batches that arrive while another meeting takes the live view must not caption the wrong view |
| Pause writes left on the main thread | They happen on pause and resume only, not per chunk |

<!-- /ANCHOR:decisions -->

---
<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| `RecordingClicks.order` | 1,000 invented chunks over two meetings saved in exact per-meeting order, nothing lost or doubled; after sealing, one more chunk is refused and saves nothing |
| `RecordingClicks.clicksDuringSave` | With the first save held inside the fake store, 1,000 main-thread turns complete and the gate never times out; later chunks then save behind it in order |
| `RecordingClicks.failedSaveKeepsGoing` | A throwing save reports `.failed` once, and the chunks after it still save in order |
| `RecordingClicks.savesToStoreOffMainThread` | 200 chunks over a real store: zero main-thread connections, checkpoint text reads back in order |
| Named suites | `RecordingClicks`, `MeetingStopLiveText`, `MeetingCrashRecovery`, `LibraryRefresh`, `LibraryReadCache`, `IdleCalendar` and `CalendarReader` passed, 59 tests in `runs/joined/joined-rest-2` |
| Paired Release walks | Not run on this busy Mac (load about 22). No milliseconds are claimed |

<!-- /ANCHOR:verification -->

---
<!-- ANCHOR:limitations -->
## Known Limitations

1. **REQ-003 is unmet.** No paired Release comparison at comparable load exists, so the 10% loaded
   p95 gate is not proven. The keep decision rests on the counts: the commit no longer runs on the
   main thread at all.
2. **The controller callback itself has no direct test.** The worker is tested with fakes and a
   real store; the wiring is covered indirectly by the stopped-meeting live-text and crash
   recovery suites. A real recording with hardware input was not exercised.
3. **A live line landing between sealing and completion is dropped**, like a line arriving after
   the old synchronous save completed the meeting. Lines from the stopped session itself arrive
   before the seal, which sits after the session stop.
<!-- /ANCHOR:limitations -->
