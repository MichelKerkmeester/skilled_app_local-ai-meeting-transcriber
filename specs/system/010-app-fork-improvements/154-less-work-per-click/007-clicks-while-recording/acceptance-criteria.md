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
| AC-001 | REQ-001 | Given the hidden fixture, when RecordingClicks.order runs, then apply REQ-001. Feed 1,000 synthetic chunks. Require zero main-actor checkpoint writes. Assert exact expected nonblank segment, word, checkpoint and caption sequences with zero omissions, duplicates or cross-session lines. | RecordingClicks.order counters | Unmet | - | - |
| AC-002 | REQ-002 | Given the hidden fixture, when RecordingClicks.deadlines runs, then apply REQ-002. For each input sequence compare callback-to-durable-read, transcript word and indicator caption times against paired baseline. Require zero later outputs, zero extra pending writes at stop and identical recovery prefixes. | RecordingClicks.deadlines counters | Unmet | - | - |
| AC-003 | REQ-003 | Given the hidden fixture, when the paired runs finish, then apply REQ-003. At least 10% lower targeted loaded p95. Run all ten actions with chunks at the same boundaries and again unloaded. Any single missing, reordered or later output vetoes the change even if averages improve. Inconclusive timing also blocks acceptance. | run.sh comparison and readiness log | Unmet | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

All checks await implementation and evidence.
<!-- /ANCHOR:closure -->
