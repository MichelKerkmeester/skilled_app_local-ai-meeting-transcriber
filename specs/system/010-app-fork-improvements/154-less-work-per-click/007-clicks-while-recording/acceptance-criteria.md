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
| AC-001 | REQ-001 | Given 1,000 chunks, when RecordingClicks.order drains, then no main writes, losses, duplicates or reordering occur. | RecordingClicks.order counters | Unmet | - | - |
| AC-002 | REQ-002 | Given injected failures, when RecordingClicks.deadlines stops, then captions stay timely and every expected recovery prefix survives. | RecordingClicks.deadlines counters | Unmet | - | - |
| AC-003 | REQ-003 | Given loaded and unloaded controls, when the ten actions finish, then target p95 falls ≥10% with no later or missing result. | run.sh comparison and readiness log | Unmet | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

All checks await implementation and evidence.
<!-- /ANCHOR:closure -->
