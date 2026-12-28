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
    last_updated_at: "2026-12-28T05:53:00Z"
    last_updated_by: "claude-session"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "Open rows stay Unmet for the reasons in the closure"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-019-insights-fluid-layout"
      parent_session_id: null
    completion_pct: 75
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
| AC-001 | REQ-001 | Given page widths from 400 to 4400, When the rule runs, Then the counts change once at 900 and once near 1160 | T InsightsLayoutTests | Met | - | InsightsLayoutTests passed in joined-36 tests-119.log, column rule test at insights-layout-tests.swift:441 |
| AC-002 | REQ-002 | Given the standard order, When packed for 1, 2 and 3 columns, Then the rows are as listed and no card is lost | T InsightsCardLayoutTests | Met | - | InsightsCardLayoutTests passed in joined-36 tests-118.log, insights-card-layout-tests.swift:14 |
| AC-003 | REQ-003 | Given a window of 520, When the page draws, Then nothing scrolls sideways or is cut | T InsightsLayoutTests and the picture `insights-520` | Unmet | - | - |
| AC-004 | REQ-004 | Given those windows, When the page draws, Then the rows match the drawings | the pictures `insights-1000` and `insights-1920` compared with the approved drawings | Unmet | - | - |
| AC-005 | REQ-005 | Given scales 1.02 and 1.12, When the page draws, Then columns and order equal those at 1920 | T InsightsLayoutTests and the pictures `insights-2560@scale102` and `insights-5120@scale112` | Unmet | - | - |
| AC-006 | REQ-006 | Given zoom 100, 150 and 200, When swept, Then nothing is cut | T InsightsLayoutTests and T InsightsBklitChartTests | Met | - | InsightsLayoutTests passed in joined-36 tests-119.log and InsightsBklitChartTests in tests-117.log |
| AC-007 | REQ-007 | Given narrow and wide cards, When the chart and strip draw, Then labels do not touch and cells are 4 or 2 per line | T InsightsBklitChartTests | Met | - | InsightsBklitChartTests passed in joined-36 tests-117.log |
| AC-008 | REQ-008 | Given 520, 1000 and 1920 windows, When the page draws, Then each shape is as stated | T InsightsLayoutTests and the pictures of the ranking at both sizes | Unmet | - | - |
| AC-009 | REQ-009 | Given three columns, When a card is moved by pointer and keys, Then the order changes as shown | T InsightsCardLayoutTests | Met | - | InsightsCardLayoutTests passed in joined-36 tests-118.log |
| AC-010 | REQ-010 | Given a resize across a border, When the columns change, Then no reveal replays | T InsightsBklitChartTests | Met | - | InsightsBklitChartTests passed in joined-36 tests-117.log |
| AC-011 | REQ-011 | Given the stored budget, When the suite runs, Then no instruction count fails | T PerformanceBudgetTests | Unmet | - | - |
| AC-012 | REQ-012 | Given the documents, When the checker runs, Then it prints zero violations | `python3 scripts/checks/convention_check.py app` prints `violations=0` | Met | - | c5ad41c65 |
| AC-013 | REQ-013 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 019` | Unmet | - | - |
| AC-014 | REQ-014 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record | Met | - | DesignSystemManifestTests passed in joined-36 tests-4.log, DesignSystemCatalogTests passed in joined-36 tests-1.log |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

Paperwork pass, 2026-12-28: InsightsLayoutTests, InsightsCardLayoutTests and InsightsBklitChartTests passed in joined-36, so the test criteria AC-001, AC-002, AC-006, AC-007, AC-009, AC-010 and AC-014 are Met. AC-003, AC-004, AC-005 and AC-008 stay Unmet: the named pictures insights-520, insights-1000, insights-1920, insights-2560@scale102, insights-5120@scale112 and the ranking size pictures do not stand under those names in app/design-system/pages/insights/screenshots/. AC-011 stays Unmet (PerformanceBudgetTests failed in joined-36-speed). AC-013 stays Unmet: `drawing-check.py check 019 build` fails (no live picture for insights-4 and insights-5 in the last round, no reviewer session, the app changed after the run commit) and the operator has not answered.
<!-- /ANCHOR:closure -->
