---
title: "Acceptance Criteria: Search without rebuilding the list structure"
description: "Evidence for list search."
trigger_phrases:
  - "list search acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Search without rebuilding the list structure

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/154-less-work-per-click/002-list-search`
**Level:** 2
**Status:** Ready
**Date:** 2026-12-28
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given the hidden fixture, when ListSearch.region runs, then apply REQ-001. Warm rows and week. Change clock convention within one minute and zone. Require one fresh build and fresh labels even with unchanged locale ID. | ListSearch.region counters | Met | - | 104a35560 |
| AC-002 | REQ-002 | Given the hidden fixture, when ListSearch.weekBound runs, then apply REQ-002. Visit 500 weeks at fixed time. Peak retained entries must be at most five. Revisit neighbours and advance the minute. | ListSearch.weekBound counters | Met | - | 104a35560 |
| AC-003 | REQ-003 | Given the hidden fixture, when ListSearch.series runs, then apply REQ-003. Change only a loaded occurrence with stable browser and announcement inputs. Require one new statistics key matching uncached output. | ListSearch.series counters | Met | - | 104a35560 |
| AC-004 | REQ-004 | Given the hidden fixture, when ListSearch.burst runs, then apply REQ-004. Insert six successive letters. Require six projections, zero regroupings, zero unrelated shell or week bodies and zero stale count writes after reversed completions. | ListSearch.burst counters | Met | - | 104a35560 |
| AC-005 | REQ-005 | Given the hidden fixture, when the paired runs finish, then apply REQ-005. At least 15% lower letter p95 to correct rows. Measure six field-editor insertions together and separately through final matching counts. Neither rows nor decorations may arrive later. | run.sh comparison and readiness log | Unmet | - | open: Release walks not completed |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No (REQ-005 waits for paired Release walks)

All checks await implementation and evidence.
<!-- /ANCHOR:closure -->
