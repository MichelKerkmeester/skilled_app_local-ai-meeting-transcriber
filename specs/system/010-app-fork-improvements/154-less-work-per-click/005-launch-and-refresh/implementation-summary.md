---
title: "Implementation Summary"
description: "An unchanged library refresh derives no participant names, reorders no folders and reads no history figures; a folder-only change re-reads only the meetings list."
trigger_phrases:
  - "launch and refresh implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/154-less-work-per-click/005-launch-and-refresh"
    last_updated_at: "2026-12-30T08:45:00Z"
    last_updated_by: "layout-rest"
    recent_action: "LibraryRefresh derivation counts pass"
    next_safe_action: "Paired first-page timings for REQ-003 remain open"
    blockers: []
    key_files:
      - "app/native/sources/native-app/library-read-cache.swift"
      - "app/native/sources/native-app/controller.swift"
      - "app/native/tests/transcriber-tests/library-refresh-tests.swift"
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
| **Spec Folder** | 005-launch-and-refresh |
| **Status** | In Progress |
| **Completed** | 2026-12-30. AC-001 and AC-002 are Met; AC-003 remains Unmet |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---
<!-- ANCHOR:what-built -->
## What Was Built

The nine-slot read cache already kept an unchanged refresh from reading the store. What it did not
keep was the work around the reads: every refresh rebuilt the meeting people names from the
participants, put the folders into tree order again, and spawned a fresh reading of the history
figures. The participants read now derives the display names once and keeps them in the same slot
(`PeopleBox`, counted by `participantNamesDerivation`). The folder order is kept while the folders
and the configured order stand (counted by `folderTreeOrdering`). The history figures are keyed by
the library version the kept connection saw, the dictation filters and the dictionary size, and an
unchanged refresh spawns no reading (counted by `historyStatsRead`); a reading is kept only when
it took every figure. Assignments into the app state are unchanged, so a section written directly
is still put back from the kept result on the next refresh, and each navigation still refreshes
exactly once.

### Files Changed

| File | Action | Purpose |
|---|---|---|
| `app/native/sources/native-app/library-read-cache.swift` | Changed | `PeopleBox` keeps derived names with the participants read; three counters |
| `app/native/sources/native-app/controller.swift` | Changed | Names read from the cache, folder order kept, history figures keyed by version and filters |
| `app/native/tests/transcriber-tests/library-refresh-tests.swift` | Changed | `unchangedSyncDerivesNothing` and `folderChangeRereadsOnlyMeetings` counts |

No visible part changed, so `app/design-system/` needed no update.
<!-- /ANCHOR:what-built -->

---
<!-- ANCHOR:how-delivered -->
## How It Was Delivered

The first joined run (`runs/joined/joined-rest-1`) failed only the two new counts, because the
tests had not kept a main-thread connection the way `start()` does, so the cache had no version to
keep results under. The tests now keep one like the read-cache suite. Builds `runs/rest/rest-1`
and `runs/rest/rest-2` exited 0; the passing suites ran as `runs/joined/joined-rest-2`.
<!-- /ANCHOR:how-delivered -->

---
<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| Derive names inside the participants slot | One derivation per participants read, never per refresh, and no second store read |
| Keep figures only on a full reading | A partial failure must be retried by the next refresh, never stand in for it |
| No version, no skip | Without the kept connection nothing is known unchanged, so the figures are read |
| Cold reads stay serial | No count showed the serial cold reads dominating the first page; overlapping them without that proof was left out |

<!-- /ANCHOR:decisions -->

---
<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| `LibraryRefresh.unchangedSyncDerivesNothing` | Over ten unchanged refreshes: zero name derivations, zero folder orderings, zero figure readings, zero store reads, zero announcements; ten refreshes counted, one per navigation. A section written directly is restored with no new derivation |
| `LibraryRefresh.folderChangeRereadsOnlyMeetings` | Changing only the selected folder: exactly one store read (the meetings list), zero derivations and zero figure readings |
| Already gone | The nine-slot read cache and equal-assignment silence were already in place and are counted here, not claimed as new |
| Named suites | `LibraryRefresh` (23 tests), `LibraryReadCache`, `RecordingClicks`, `IdleCalendar`, `MeetingStopLiveText`, `CalendarReader` and `MeetingCrashRecovery` passed, 59 tests in `runs/joined/joined-rest-2` |
| Paired first-page timings | Not run on this busy Mac (load about 22). No milliseconds are claimed |

<!-- /ANCHOR:verification -->

---
<!-- ANCHOR:limitations -->
## Known Limitations

1. **REQ-003 is unmet.** No paired hidden first-page or navigation p95 exists, so the 10% gate is
   not proven.
2. **Cold launch reads stay serial.** Phase 4 of the plan (overlapping independent cold reads)
   was left out: no count showed them dominating the first page.
3. **The timeline revision bump is untouched.** Every refresh still moves it, which the existing
   Activity test expects; changing that announcement rule is outside this step.
<!-- /ANCHOR:limitations -->
