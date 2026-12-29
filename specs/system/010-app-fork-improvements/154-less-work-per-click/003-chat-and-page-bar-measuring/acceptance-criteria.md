---
title: "Acceptance Criteria: Measure Chat and page bars once"
description: "Evidence for chat and page bar measuring."
trigger_phrases:
  - "chat and page bar measuring acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Measure Chat and page bars once

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/154-less-work-per-click/003-chat-and-page-bar-measuring`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-28
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given the hidden fixture, when BarMeasure.pair runs, then apply REQ-001. Size then place at matching constraints. Count one measurement per child per distinct proposal. Change a label, font, zoom or width and require fresh affected sizes. | BarMeasure.pair counters | Unmet | - | - |
| AC-002 | REQ-002 | Given the hidden fixture, when BarMeasure.counts runs, then apply REQ-002. Publish a changed count. Require zero sidebar body runs and one updated row with current help and spoken text. | BarMeasure.counts counters | Unmet | - | - |
| AC-003 | REQ-003 | Given the hidden fixture, when the paired runs finish, then apply REQ-003. At least 10% lower Chat ready p95. Split first appearance from reopen. Require correct laid-out controls, history and count readiness in both. | run.sh comparison and readiness log | Unmet | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

All checks await implementation and evidence.
<!-- /ANCHOR:closure -->
