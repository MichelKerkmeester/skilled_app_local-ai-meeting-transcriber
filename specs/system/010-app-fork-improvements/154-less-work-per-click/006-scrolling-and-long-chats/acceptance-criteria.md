---
title: "Acceptance Criteria: Measure scrolling before changing long lists"
description: "Evidence for scrolling and long chats."
trigger_phrases:
  - "scrolling and long chats acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Measure scrolling before changing long lists

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/154-less-work-per-click/006-scrolling-and-long-chats`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-28
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given the hidden fixture, when ScrollCost.steady runs, then apply REQ-001. Feed 100 distinct end positions on one side of the fade threshold. Count zero redundant observable writes. Cross twice and require exactly two changes. | ScrollCost.steady counters | Unmet | - | - |
| AC-002 | REQ-002 | Given the hidden fixture, when ScrollCost.projection runs, then apply REQ-002. Warm one transcript then redraw during unchanged scrolling. Require zero new projections and one on speaker edit. Count zero repeated divider builds on unchanged turns. | ScrollCost.projection counters | Unmet | - | - |
| AC-003 | REQ-003 | Given the hidden fixture, when ScrollCost.folderTrial runs, then apply REQ-003. If C opens, compare folder step p95 to the optimized stack and require at least 25% reduction with zero row identity errors. | ScrollCost.folderTrial counters | Unmet | - | - |
| AC-004 | REQ-004 | Given the hidden fixture, when the paired runs finish, then apply REQ-004. At least 15% lower affected scroll-step or long Chat ready p95 for B. Require 25% lower folder p95 for C. Judge separately. | run.sh comparison and readiness log | Unmet | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

All checks await implementation and evidence.
<!-- /ANCHOR:closure -->
