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
| AC-001 | REQ-001 | Given ten warm calls, when LibraryRefresh.unchanged runs, then no equal maps or sections are rewritten and divergence is repaired. | LibraryRefresh.unchanged counters | Unmet | - | - |
| AC-002 | REQ-002 | Given a new folder, when LibraryRefresh.filters runs, then one filtered read misses and no participants remap. | LibraryRefresh.filters counters | Unmet | - | - |
| AC-003 | REQ-003 | Given a missed target, when paired readings finish, then navigation or first-page p95 falls ≥10% without a later result. | run.sh comparison and readiness log | Unmet | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

All checks await implementation and evidence.
<!-- /ANCHOR:closure -->
