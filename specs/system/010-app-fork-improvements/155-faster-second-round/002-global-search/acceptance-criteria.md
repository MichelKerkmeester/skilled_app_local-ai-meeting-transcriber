---
title: "Acceptance Criteria: Start transcript search with the first letter"
description: "Evidence for global search."
trigger_phrases:
  - "global search acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Start transcript search with the first letter

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/155-faster-second-round/002-global-search`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-29
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given a held first response, when SearchStart.immediate runs, then only the newest publishes, once. | Request and publication trace, SearchStart.admission and clearWins in `joined-spd2-2` | Met | - | - |
| AC-002 | REQ-002 | Given a successor on the same connection, when SearchStart.interrupt runs, then it completes with the reference order. | SQLite callback counters, SearchStart.interrupt in `joined-spd2-2` | Met | - | - |
| AC-003 | REQ-003 | Given isolated queries and six-letter bursts, when global-panel runs, then ordered IDs, snippets and badges agree. | run.sh pair, `L/live/spd2/pair-panel`: 213 to 3 ms, equal stable pages | Met | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

All checks await implementation and evidence.
<!-- /ANCHOR:closure -->
