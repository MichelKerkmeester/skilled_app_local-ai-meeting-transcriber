---
title: "Acceptance Criteria: Open a meeting and return to the same place"
description: "Evidence for meeting entry and back."
trigger_phrases:
  - "meeting entry and back acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Open a meeting and return to the same place

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/154-less-work-per-click/004-meeting-entry-and-back`
**Level:** 2
**Status:** Ready
**Date:** 2026-12-28
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given equal-length edits, when MeetingEntry.rail switches documents, then no reads block main or leave stale chapters. | MeetingEntryTests counters: pre-repair `runs/joined/joined-click-1/tests-1.log` (key kept on equal-length edits, store read 3 times on main); passed with 0 main-thread reads and both chapters found in `runs/joined/joined-click-3/tests-5.log` | Met | - | 2026-12-30, runs/joined/joined-click-3 |
| AC-002 | REQ-002 | Given two identical passes, when MeetingEntry.frames scrolls, then one full pass covered the duplicate and moved frames remain exact. | MeetingEntryTests frames counter: pre-repair `runs/joined/joined-click-1/tests-1.log` (2 extra walks, 3 after scroll); passed in `runs/joined/joined-click-3/tests-5.log` (0 extra walks, 1 after a 37-point scroll, first frame moved by 37) | Met | - | 2026-12-30, runs/joined/joined-click-3 |
| AC-003 | REQ-003 | Given a scrolled folder, when MeetingEntry.back returns, then one mount restores the offset unless an explicit reveal wins. | One mount per return already holds in `meetings-view.swift` (Group swap); exact residual-offset restore needs `folders-page.swift`/`folders-tree.swift` (main-session files here) — exact change in `implementation-summary.md`. Pair `live/click/pair-back/pair.json` shows no instruction difference | Unmet | - | 2026-12-30 |
| AC-004 | REQ-004 | Given an affected path, when paired readings finish, then its p95 falls ≥12% without delaying editor, rail or rows. | Pair instructions, loads 14–25: open a middle meeting median −2.26% (`live/click/pair-middle/pair.json`, beyond control gaps), Back median −0.12% (no difference). No 12% p95 fall measured on a busy shared Mac | Unmet | - | 2026-12-30 |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

AC-001 and AC-002 are Met on the MeetingEntry counters. AC-003 waits for the exact Back offset change in the main-session files, and AC-004's 12% p95 fall was not measured; the pair instructions support the open path only (−2.26% median on a middle meeting).
<!-- /ANCHOR:closure -->
