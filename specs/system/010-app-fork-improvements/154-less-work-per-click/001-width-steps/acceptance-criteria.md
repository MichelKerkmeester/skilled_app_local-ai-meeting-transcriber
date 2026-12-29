---
title: "Acceptance Criteria: Resize without rebuilding each row"
description: "Evidence for width steps."
trigger_phrases:
  - "width steps acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Resize without rebuilding each row

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/154-less-work-per-click/001-width-steps`
**Level:** 2
**Status:** Ready
**Date:** 2026-12-28
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given the hidden fixture, when WidthSteps.stableRange runs, then apply REQ-001. Warm a full week and populated list. Drive 20 consecutive one-point steps each way per path. Count zero unchanged row and day content bodies and zero preparations. Instrument the same content before extraction. | WidthSteps.stableRange counters | Unmet | - | - |
| AC-002 | REQ-002 | Given the hidden fixture, when WidthSteps.crossings runs, then apply REQ-002. Sweep one point either side of every column, card, header, footer and fluid zoom transition. Require zero stale choices and zero header alignment errors on the crossing step. | WidthSteps.crossings counters | Unmet | - | - |
| AC-003 | REQ-003 | Given the hidden fixture, when the paired runs finish, then apply REQ-003. At least 20% lower per-step ready p95 for both hidden divider and resize sequences. Log layout calls, worst step and missed intervals separately. | run.sh comparison and readiness log | Unmet | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

All checks await implementation and evidence.
<!-- /ANCHOR:closure -->
