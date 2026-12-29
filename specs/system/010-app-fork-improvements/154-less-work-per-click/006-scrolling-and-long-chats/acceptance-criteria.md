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
| AC-001 | REQ-001 | Given 100 steady positions, when ScrollCost.steady crosses twice, then only two transitions publish. | ScrollCost.steady counters | Unmet | - | - |
| AC-002 | REQ-002 | Given unchanged scrolling, when ScrollCost.projection edits a speaker, then only the edit rebuilds once. | ScrollCost.projection counters | Unmet | - | - |
| AC-003 | REQ-003 | Given a qualifying folder, when ScrollCost.folderTrial compares identical rows, then p95 falls ≥25% with exact behaviour. | ScrollCost.folderTrial counters | Unmet | - | - |
| AC-004 | REQ-004 | Given eligible paths, when paired readings finish, then B improves ≥15% and C ≥25% on their individual p95 measures. | run.sh comparison and readiness log | Unmet | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

All checks await implementation and evidence.
<!-- /ANCHOR:closure -->
