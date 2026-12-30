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
**Status:** Ready
**Date:** 2026-12-28
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given 100 steady positions, when ScrollCost.steady crosses twice, then only two transitions publish. | ScrollCostTests counter: pre-repair `runs/joined/joined-click-1/tests-2.log` (99 steady publications, 101 for two crossings); passed in `runs/joined/joined-click-3/tests-3.log` (0 steady, exactly 2 crossings, 1 more for the viewport crossing) | Met | - | 2026-12-30, runs/joined/joined-click-3 |
| AC-002 | REQ-002 | Given unchanged scrolling, when ScrollCost.projection edits a speaker, then only the edit rebuilds once. | ScrollCostTests counter: pre-repair `runs/joined/joined-click-1/tests-2.log` (2 builds on a redraw, 7 on one edit); passed in `runs/joined/joined-click-3/tests-3.log` (0 on a redraw, exactly 1 on the speaker edit, new name drawn) | Met | - | 2026-12-30, runs/joined/joined-click-3 |
| AC-003 | REQ-003 | Given a qualifying folder, when ScrollCost.folderTrial compares identical rows, then p95 falls ≥25% with exact behaviour. | Trial C not opened: no proven folder scroll bottleneck in today's lazy stack was measured in this lane, and `folders-page.swift` is a main-session file here. Decision recorded in `tasks.md` T004 | Unmet | Not opened; no qualifying folder cost proven | 2026-12-30 |
| AC-004 | REQ-004 | Given eligible paths, when paired readings finish, then B improves ≥15% and C ≥25% on their individual p95 measures. | No continuous-scroll p95 pair was run; the instruction pairs in `live/click/` exercise opening and returning, not steady scrolling. Kept on counts instead (see AC-001/AC-002) | Unmet | - | 2026-12-30 |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

AC-001 and AC-002 are Met on the ScrollCost counters. AC-003 stays Unmet because the folder trial was not opened, and AC-004 stays Unmet because no 15% p95 fall was measured.
<!-- /ANCHOR:closure -->
