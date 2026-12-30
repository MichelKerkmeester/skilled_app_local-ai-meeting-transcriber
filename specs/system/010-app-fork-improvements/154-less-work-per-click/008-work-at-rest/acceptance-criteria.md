---
title: "Acceptance Criteria: Avoid repeating work while the app rests"
description: "Evidence for work at rest."
trigger_phrases:
  - "work at rest acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Avoid repeating work while the app rests

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/154-less-work-per-click/008-work-at-rest`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-28
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given ten equal lists, when IdleCalendar.same runs, then one list assignment and ten prompt checks occur. | `app/native/tests/transcriber-tests/idle-calendar-tests.swift:80` `IdleCalendar.sameListAssignsOnce` in `runs/joined/joined-rest-2/tests-1.log`: ten ticks, ten reader calls, one assignment; the prompt checks after the refresh are unchanged caller code | Met | - | d96c84d39 |
| AC-002 | REQ-002 | Given identical simultaneous reads, when IdleCalendar.overlap runs, then one call suffices until a change invalidates it. | `app/native/tests/transcriber-tests/idle-calendar-tests.swift:97` `IdleCalendar.simultaneousReadsShareOneCall`, `app/native/tests/transcriber-tests/idle-calendar-tests.swift:120` `generationChangeReadsAgain` and `app/native/tests/transcriber-tests/idle-calendar-tests.swift:143` `cancelledWaiterPublishesNothing` in `runs/joined/joined-rest-2/tests-1.log` | Met | - | d96c84d39 |
| AC-003 | REQ-003 | Given ten idle minutes, when paired readings finish, then the chosen CPU or wake-up rate drops ≥10% and deadlines hold. | Not measured: no ten-minute idle pair at comparable load on this busy Mac (load about 22), so no CPU or wake-up claim is made; see `app/native/tests/transcriber-tests/idle-calendar-tests.swift:80` for the count evidence that stands in | Unmet | - | d96c84d39 |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

AC-001 and AC-002 are Met by count tests. AC-003 remains Unmet: the ten-minute idle gate was not run, so the timing claim is not made.
<!-- /ANCHOR:closure -->
