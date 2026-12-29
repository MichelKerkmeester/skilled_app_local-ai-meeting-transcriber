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
**Status:** Planned
**Date:** 2026-12-28
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given equal-length edits, when MeetingEntry.rail switches documents, then no reads block main or leave stale chapters. | MeetingEntry.rail counters | Unmet | - | - |
| AC-002 | REQ-002 | Given two identical passes, when MeetingEntry.frames scrolls, then one full pass covered the duplicate and moved frames remain exact. | MeetingEntry.frames counters | Unmet | - | - |
| AC-003 | REQ-003 | Given a scrolled folder, when MeetingEntry.back returns, then one mount restores the offset unless an explicit reveal wins. | MeetingEntry.back counters | Unmet | - | - |
| AC-004 | REQ-004 | Given an affected path, when paired readings finish, then its p95 falls ≥12% without delaying editor, rail or rows. | run.sh comparison and readiness log | Unmet | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

All checks await implementation and evidence.
<!-- /ANCHOR:closure -->
