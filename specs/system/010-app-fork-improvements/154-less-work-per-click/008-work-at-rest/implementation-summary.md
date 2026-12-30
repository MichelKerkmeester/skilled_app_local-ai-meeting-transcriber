---
title: "Implementation Summary"
description: "Simultaneous available-calendar reads share one enumeration, and an unchanged list is assigned once; every tick still reads and every caller still runs its own checks."
trigger_phrases:
  - "work at rest implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/154-less-work-per-click/008-work-at-rest"
    last_updated_at: "2026-12-30T08:45:00Z"
    last_updated_by: "layout-rest"
    recent_action: "Shared in-flight calendar read with generation guard; IdleCalendar counts pass"
    next_safe_action: "Ten-minute idle comparison for REQ-003 remains open"
    blockers: []
    key_files:
      - "app/native/sources/native-app/controller.swift"
      - "app/native/tests/transcriber-tests/idle-calendar-tests.swift"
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
| **Spec Folder** | 008-work-at-rest |
| **Status** | In Progress |
| **Completed** | 2026-12-30. AC-001 and AC-002 are Met; AC-003 remains Unmet |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---
<!-- ANCHOR:what-built -->
## What Was Built

`refreshAvailableEventKitCalendars` used to enumerate the calendars on every call and assign the
answer unguarded, so the minute timer, a calendar change and a permission change could each
enumerate at once and each assign the same list. Callers that arrive together now join the one
read in flight. A calendar change and a permission change move a generation: a read that started
before them publishes nothing, and the next caller reads again. A cancelled caller publishes
nothing while the caller sharing its read still does. An equal list is not assigned again
(counted by `availableCalendarsAssignmentCount`), and the caller goes on either way, because
changed events can arrive under an unchanged calendar list. The timer, the handlers and every
prompt check after the refresh are untouched.

Paused recording clocks are not part of this step: the faster-second-round packet's paused-clocks
work in the `layout-spd2` worktree already gives those clocks one entry while paused, and this
step leaves that alone.

### Files Changed

| File | Action | Purpose |
|---|---|---|
| `app/native/sources/native-app/controller.swift` | Changed | Shared in-flight read, generation guard, equal-assignment guard |
| `app/native/tests/transcriber-tests/idle-calendar-tests.swift` | Added | `IdleCalendar` same, overlap, generation and cancellation counts |

No visible part changed, so `app/design-system/` needed no update.
<!-- /ANCHOR:what-built -->

---
<!-- ANCHOR:how-delivered -->
## How It Was Delivered

Builds `runs/rest/rest-1` and `runs/rest/rest-2` exited 0; the suites ran as
`runs/joined/joined-rest-2` with an invented reader, so no real calendar was touched. Equal
assignments already announced nothing before this change (Observation suppresses them, probed
directly); what remained was the repeated enumeration by simultaneous callers and the repeated
assignment attempts, which the counts now show.
<!-- /ANCHOR:how-delivered -->

---
<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| Share only reads already in flight | A tick must still read afresh the minute after the last one; only simultaneity is waste |
| Generation moved by changes, not by reads | A read overtaken by a calendar or permission change is stale and must publish nothing |
| Return early never leaves the caller | Prompt checks and reconciliation run in the callers after the refresh, on equal lists too |

<!-- /ANCHOR:decisions -->

---
<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| `IdleCalendar.sameListAssignsOnce` | Ten ticks: ten reader calls (freshness kept), one assignment |
| `IdleCalendar.simultaneousReadsShareOneCall` | Two simultaneous refreshes: one reader call, one assignment |
| `IdleCalendar.generationChangeReadsAgain` | After a generation move the next refresh reads again, and the stale read publishes nothing when it lands |
| `IdleCalendar.cancelledWaiterPublishesNothing` | One cancelled waiter and one kept waiter on one read: one call, one assignment, the kept list shown |
| Named suites | `IdleCalendar`, `CalendarReader`, `LibraryRefresh`, `LibraryReadCache`, `RecordingClicks`, `MeetingStopLiveText` and `MeetingCrashRecovery` passed, 59 tests in `runs/joined/joined-rest-2` |
| Ten idle minutes | Not run. No CPU or wake-up rate over idle minutes is claimed |

<!-- /ANCHOR:verification -->

---
<!-- ANCHOR:limitations -->
## Known Limitations

1. **REQ-003 is unmet.** No ten-minute idle pair was taken, so the 10% CPU or wake-up gate is not
   proven; the keep decision rests on the reader-call and assignment counts.
2. **Prompt deadlines are preserved structurally.** The checks after the refresh are unchanged
   code and the calendar suites pass, but no test counted prompt checks themselves.
3. **Paused clocks belong to the other packet.** Their saving is not counted here and must not be
   added twice when the work joins.
<!-- /ANCHOR:limitations -->
