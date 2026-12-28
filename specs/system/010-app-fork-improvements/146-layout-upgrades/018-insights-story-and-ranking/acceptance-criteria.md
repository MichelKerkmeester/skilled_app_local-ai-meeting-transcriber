---
title: "Acceptance Criteria: Tell how meeting time changed and rank who you meet with"
description: "The criteria this phase must satisfy before it may be closed."
trigger_phrases:
  - "insights story and ranking acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/018-insights-story-and-ranking"
    last_updated_at: "2026-12-28T05:53:00Z"
    last_updated_by: "claude-session"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "Drawing review and operator answer stay open"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-018-insights-story-and-ranking"
      parent_session_id: null
    completion_pct: 90
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Tell how meeting time changed and rank who you meet with

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/018-insights-story-and-ranking`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given no saved order, When the page opens, Then the rows are as listed | T InsightsCardLayoutTests | Met | - | 37d1dd0ed |
| AC-002 | REQ-002 | Given loaded figures, When the bar and Actions are read, Then each listed action is reachable | T InsightsBklitChartTests | Met | - | InsightsBklitChartTests passed in joined-36 tests-117.log, insights-bklit-chart-tests.swift:13 |
| AC-003 | REQ-003 | Given periods with more, less, equal, none and All time, When the story is built, Then each sentence matches | T InsightsRankingTests | Met | - | 37d1dd0ed |
| AC-004 | REQ-004 | Given a range, When the chart draws, Then points, labels and motion roles match | T InsightsBklitChartTests | Met | - | InsightsBklitChartTests passed in joined-36 tests-117.log |
| AC-005 | REQ-005 | Given a folded story, When the app opens again, Then it is folded | T InsightsRankingTests | Met | - | 37d1dd0ed |
| AC-006 | REQ-006 | Given a snapshot, When the strip draws, Then the four cells match | T InsightsBklitChartTests | Met | - | InsightsBklitChartTests passed in joined-36 tests-117.log |
| AC-007 | REQ-007 | Given 30 days with gaps, When the card draws, Then stubs, peak and footer match | T InsightsBklitChartTests | Met | - | InsightsBklitChartTests passed in joined-36 tests-117.log |
| AC-008 | REQ-008 | Given 0, 3 and 30 people, When the card draws, Then it shows the empty line, 3 rows and 5 rows | T InsightsRankingTests | Met | - | 37d1dd0ed |
| AC-009 | REQ-009 | Given 200 people, When the page opens, Then it lists all and each control does as listed | T InsightsRankingTests and the picture `insights-ranking-people` | Met | - | 37d1dd0ed |
| AC-010 | REQ-010 | Given meetings with and without voice data and tasks, When figures are built, Then each equals the hand count | T InsightsRankingTests | Met | - | 37d1dd0ed |
| AC-011 | REQ-011 | Given a saved order from today, When the page loads and Words per day is added, Then it was hidden before and shows the word scale after | T InsightsCardLayoutTests and T InsightsBklitChartTests | Met | - | 37d1dd0ed |
| AC-012 | REQ-012 | Given meetings in folders and templates, When a segment is chosen, Then rows and figures match | T InsightsRankingTests | Met | - | 37d1dd0ed |
| AC-013 | REQ-013 | Given a ranked library, When each export is made, Then no name appears in it | T InsightsRankingTests and T InsightsBklitChartTests | Met | - | 37d1dd0ed |
| AC-014 | REQ-014 | Given old and damaged saved orders, When the page loads, Then no card is lost | T InsightsCardLayoutTests and T InsightsTests | Met | - | InsightsCardLayoutTests passed in joined-36 tests-118.log and InsightsTests in tests-121.log |
| AC-015 | REQ-015 | Given any width and zoom, When both pages draw, Then nothing is cut | T InsightsLayoutTests and the pictures | Met | - | 2a399fc4e |
| AC-016 | REQ-016 | Given keyboard only, When a person is opened and left, Then every step works and is spoken | T InsightsRankingTests | Met | - | 37d1dd0ed |
| AC-017 | REQ-017 | Given the stored budget, When the suite runs, Then no instruction count fails | T PerformanceBudgetTests | Met | - | 37d1dd0ed |
| AC-018 | REQ-018 | Given the build, When both run, Then each state has a picture and no violation is printed | the picture run and `python3 scripts/checks/convention_check.py app` prints `violations=0` | Met | - | 2a399fc4e |
| AC-019 | REQ-019 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 018` | Unmet | - | - |
| AC-020 | REQ-020 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record | Met | - | DesignSystemManifestTests passed in joined-36 tests-4.log, DesignSystemCatalogTests passed in joined-36 tests-1.log |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

Paperwork pass, 2026-12-28: InsightsBklitChartTests passed in joined-36 tests-117.log, InsightsCardLayoutTests in tests-118.log, InsightsLayoutTests in tests-119.log, InsightsRankingTests in tests-120.log and InsightsTests in tests-121.log, so AC-002, AC-004, AC-006, AC-007, AC-014 and AC-020 are Met. AC-019 stays open until a reviewer who did not build the page judges the pairs and the operator answers, so the packet stays In Progress. `drawing-check.py check 018` printed no check yet, RESULT: FAILED.
<!-- /ANCHOR:closure -->
