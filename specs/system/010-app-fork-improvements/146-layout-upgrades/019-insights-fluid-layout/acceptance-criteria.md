---
title: "Acceptance Criteria: Let every Insights card follow the window width"
description: "The criteria this phase must satisfy before it may be closed."
trigger_phrases:
  - "insights fluid layout acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/019-insights-fluid-layout"
    last_updated_at: "2026-12-26T20:30:00Z"
    last_updated_by: "claude-session"
    recent_action: "Built the fluid columns and drew both drawings"
    next_safe_action: "Run the suites on the joined version, then review and operator answer"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-019-insights-fluid-layout"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Let every Insights card follow the window width

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/019-insights-fluid-layout`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given page widths from 400 to 4400, When the rule runs, Then the counts change once at 900 and once near 1160 | T InsightsLayoutTests | Unmet | - | - |
| AC-002 | REQ-002 | Given the standard order, When packed for 1, 2 and 3 columns, Then the rows are as listed and no card is lost | T InsightsCardLayoutTests | Unmet | - | - |
| AC-003 | REQ-003 | Given a window of 520, When the page draws, Then nothing scrolls sideways or is cut | T InsightsLayoutTests and the picture `insights-520` | Unmet | - | - |
| AC-004 | REQ-004 | Given those windows, When the page draws, Then the rows match the drawings | the pictures `insights-1000` and `insights-1920` compared with the approved drawings | Unmet | - | - |
| AC-005 | REQ-005 | Given scales 1.02 and 1.12, When the page draws, Then columns and order equal those at 1920 | T InsightsLayoutTests and the pictures `insights-2560@scale102` and `insights-5120@scale112` | Unmet | - | - |
| AC-006 | REQ-006 | Given zoom 100, 150 and 200, When swept, Then nothing is cut | T InsightsLayoutTests and T InsightsBklitChartTests | Unmet | - | - |
| AC-007 | REQ-007 | Given narrow and wide cards, When the chart and strip draw, Then labels do not touch and cells are 4 or 2 per line | T InsightsBklitChartTests | Unmet | - | - |
| AC-008 | REQ-008 | Given 520, 1000 and 1920 windows, When the page draws, Then each shape is as stated | T InsightsLayoutTests and the pictures of the ranking at both sizes | Unmet | - | - |
| AC-009 | REQ-009 | Given three columns, When a card is moved by pointer and keys, Then the order changes as shown | T InsightsCardLayoutTests | Unmet | - | - |
| AC-010 | REQ-010 | Given a resize across a border, When the columns change, Then no reveal replays | T InsightsBklitChartTests | Unmet | - | - |
| AC-011 | REQ-011 | Given the stored budget, When the suite runs, Then no instruction count fails | T PerformanceBudgetTests | Unmet | - | - |
| AC-012 | REQ-012 | Given the documents, When the checker runs, Then it prints zero violations | `python3 scripts/checks/convention_check.py app` prints `violations=0` | Met | - | c5ad41c65 |
| AC-013 | REQ-013 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 019` | Unmet | - | - |
| AC-014 | REQ-014 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record | Unmet | - | - |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

The page is built and drawn. AC-012 is met. Every other criterion rests on a test run, an independent review or the operator answer, and none of those has happened on this branch yet.
<!-- /ANCHOR:closure -->
