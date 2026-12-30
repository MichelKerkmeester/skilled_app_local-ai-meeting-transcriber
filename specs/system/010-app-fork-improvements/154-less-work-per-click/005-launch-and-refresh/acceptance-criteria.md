---
title: "Acceptance Criteria: Refresh only changed library sections"
description: "Evidence for launch and refresh."
trigger_phrases:
  - "launch and refresh acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Refresh only changed library sections

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/154-less-work-per-click/005-launch-and-refresh`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-28
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given ten warm calls, when LibraryRefresh.unchanged runs, then no equal maps or sections are rewritten and divergence is repaired. | `app/native/tests/transcriber-tests/library-refresh-tests.swift:506` `LibraryRefresh.unchangedSyncDerivesNothing` in `runs/joined/joined-rest-2/tests-3.log`: zero derivations, orderings, figure readings, store reads and announcements over ten refreshes; sections written directly are restored | Met | - | d96c84d39 |
| AC-002 | REQ-002 | Given a new folder, when LibraryRefresh.filters runs, then one filtered read misses and no participants remap. | `app/native/tests/transcriber-tests/library-refresh-tests.swift:553` `LibraryRefresh.folderChangeRereadsOnlyMeetings` in `runs/joined/joined-rest-2/tests-3.log`: exactly one store read, zero name derivations, zero folder orderings, zero figure readings | Met | - | d96c84d39 |
| AC-003 | REQ-003 | Given a missed target, when paired readings finish, then navigation or first-page p95 falls ≥10% without a later result. | Not measured: no paired hidden first-page or navigation readings at comparable load on this busy Mac (load about 22), so no milliseconds are claimed; see `app/native/tests/transcriber-tests/library-refresh-tests.swift:506` for the count evidence that stands in | Unmet | - | d96c84d39 |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

AC-001 and AC-002 are Met by count tests. AC-003 remains Unmet: the paired timing gate was not run, so the timing claim is not made.
<!-- /ANCHOR:closure -->
