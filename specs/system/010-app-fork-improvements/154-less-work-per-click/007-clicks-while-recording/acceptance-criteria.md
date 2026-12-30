---
title: "Acceptance Criteria: Keep clicks responsive while recording"
description: "Evidence for clicks while recording."
trigger_phrases:
  - "clicks while recording acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Keep clicks responsive while recording

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/154-less-work-per-click/007-clicks-while-recording`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-28
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given 1,000 chunks, when RecordingClicks.order drains, then no main writes, losses, duplicates or reordering occur. | `app/native/tests/transcriber-tests/recording-clicks-tests.swift:32` `RecordingClicks.order` and `app/native/tests/transcriber-tests/recording-clicks-tests.swift:105` `RecordingClicks.savesToStoreOffMainThread` counters in `runs/joined/joined-rest-2/tests-2.log`: exact per-meeting sequences over 1,000 fake chunks and zero main-thread connections over 200 real-store chunks | Met | - | d96c84d39 |
| AC-002 | REQ-002 | Given injected failures, when RecordingClicks.deadlines stops, then captions stay timely and every expected recovery prefix survives. | `app/native/tests/transcriber-tests/recording-clicks-tests.swift:57` `RecordingClicks.clicksDuringSave` (main thread free while a save is held, later chunks in order) and `app/native/tests/transcriber-tests/recording-clicks-tests.swift:90` `RecordingClicks.failedSaveKeepsGoing` in `runs/joined/joined-rest-2/tests-2.log`; checkpoint text reads back in order from a real store; Stop seals before completion (`MeetingStopLiveText` passes) | Met | - | d96c84d39 |
| AC-003 | REQ-003 | Given loaded and unloaded controls, when the ten actions finish, then target p95 falls ≥10% with no later or missing result. | Not measured: no paired Release readings at comparable load on this busy Mac (load about 22), so no milliseconds are claimed; see `app/native/tests/transcriber-tests/recording-clicks-tests.swift:32` for the count evidence that stands in | Unmet | - | d96c84d39 |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

AC-001 and AC-002 are Met by count tests. AC-003 remains Unmet: the paired Release gate was not run, so the timing claim is not made.
<!-- /ANCHOR:closure -->
