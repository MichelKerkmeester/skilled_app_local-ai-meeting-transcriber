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
**Status:** Ready
**Date:** 2026-12-28
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given matched proposals, when BarMeasure.pair sizes and places, then each child receives each distinct proposal once and wrapping stays exact. | BarMeasureTests counters: pre-repair `runs/joined/joined-click-1/tests-0.log` (grid 8 asks, two-column 8 asks, page bar 16 measures); passed in `runs/joined/joined-click-3/tests-0.log` (4 children once each, page bar control and measure once each) | Met | - | 2026-12-30, runs/joined/joined-click-3 |
| AC-002 | REQ-002 | Given one new count, when BarMeasure.counts publishes, then only its row updates with current help and VoiceOver text. | BarMeasureTests counter: pre-repair `runs/joined/joined-click-1/tests-0.log` (0 rows redrawn); passed in `runs/joined/joined-click-3/tests-0.log` (0 sidebar passes, exactly 1 row pass, row shows its new count of 2 messages) | Met | - | 2026-12-30, runs/joined/joined-click-3 |
| AC-003 | REQ-003 | Given a missed Chat target, when paired readings finish, then its p95 falls ≥10% with no later controls, focus or counts. | Paired chat-page instructions (`live/click/pair-chat/pair.json`, loads 23–65): no difference shown (median +1.54%, control gaps to 4.34%). Per 155/001 that step is bimodal, so a change under about 13% cannot show there; no 10% p95 fall is claimed | Unmet | - | 2026-12-30 |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

AC-001 and AC-002 are Met on the BarMeasure counters. AC-003 remains Unmet: the paired chat-page readings show no difference on a busy, bimodal step, and no 10% p95 fall was measured.
<!-- /ANCHOR:closure -->
