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
| AC-001 | REQ-001 | Given the hidden fixture, when MeetingEntry.rail runs, then apply REQ-001. Open then replace notes with equal-length text and switch meetings during reads. Require zero synchronous rail store reads on main and zero stale chapters. | MeetingEntry.rail counters | Unmet | - | - |
| AC-002 | REQ-002 | Given the hidden fixture, when MeetingEntry.frames runs, then apply REQ-002. Request identical frames twice. Require one full pass and another after a width or font change. | MeetingEntry.frames counters | Unmet | - | - |
| AC-003 | REQ-003 | Given the hidden fixture, when MeetingEntry.back runs, then apply REQ-003. Repeat entry and Back from a scrolled folder. Require one browser mount per return and zero anchor drift or extra mounts on rail completion. | MeetingEntry.back counters | Unmet | - | - |
| AC-004 | REQ-004 | Given the hidden fixture, when the paired runs finish, then apply REQ-004. At least 12% lower p95 on each targeted entry or Back interval. End on usable editor and rail or restored interactive rows. Record editor, rail and restoration separately. | run.sh comparison and readiness log | Unmet | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

All checks await implementation and evidence.
<!-- /ANCHOR:closure -->
