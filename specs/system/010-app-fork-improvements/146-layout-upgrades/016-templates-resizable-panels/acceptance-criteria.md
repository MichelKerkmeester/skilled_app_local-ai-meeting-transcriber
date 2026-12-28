---
title: "Acceptance Criteria: Drag the panels of the Templates page wider or narrower"
description: "The criteria this phase must satisfy before it may be closed."
trigger_phrases:
  - "templates resizable panels acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/016-templates-resizable-panels"
    last_updated_at: "2026-12-28T05:53:00Z"
    last_updated_by: "claude-session"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "Open rows stay Unmet for the reasons in the closure"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-016-templates-resizable-panels"
      parent_session_id: null
    completion_pct: 80
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Drag the panels of the Templates page wider or narrower

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/016-templates-resizable-panels`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given the page, When an edge is pulled, Then the shared part moves it and two keys at most are written on release | T TemplatePanelWidthTests | Met | - | TemplatePanelWidthTests passed in joined-36 tests-57.log, pull test at template-panel-width-tests.swift:58 |
| AC-002 | REQ-002 | Given a pull past a limit, When released, Then the width is the limit | T TemplatePanelWidthTests | Met | - | TemplatePanelWidthTests passed in joined-36 tests-57.log, limits test at template-panel-width-tests.swift:11 and :43 |
| AC-003 | REQ-003 | Given stored widths wider than the window, When the window narrows and widens, Then the fit follows this order and the stored values are unchanged | T TemplatePanelWidthTests with a sweep of page widths | Met | - | TemplatePanelWidthTests passed in joined-36 tests-57.log, narrow fit test at template-panel-width-tests.swift:73 |
| AC-004 | REQ-004 | Given a chosen width, When the edge is double clicked, Then the standard returns | T TemplatePanelWidthTests | Met | - | TemplatePanelWidthTests passed in joined-36 tests-57.log, PanelDividerKeyboardTests passed in tests-121.log |
| AC-005 | REQ-005 | Given a stored width, When the zoom or window changes, Then the panel keeps its share and nothing overflows | T TemplatePanelWidthTests with zoom steps and window widths | Met | - | TemplatePanelWidthTests passed in joined-36 tests-57.log, sweep test at template-panel-width-tests.swift:94 |
| AC-006 | REQ-006 | Given a pull, When it is in progress, Then the label matches the two widths and leaves on release | T TemplatePanelWidthTests and the picture `templates-panels-pulling` | Unmet | - | - |
| AC-007 | REQ-007 | Given a grip next to an edge, When the pointer crosses, Then each shows its own cursor | T TemplatePanelWidthTests, tried by the operator | Unmet | - | - |
| AC-008 | REQ-008 | Given a focused edge, When an arrow or Reset width is used, Then the width changes and is announced | T TemplatePanelWidthTests | Met | - | TemplatePanelWidthTests passed in joined-36 tests-57.log, PanelDividerKeyboardTests passed in tests-121.log and PanelDividerAccessibilityTests in tests-119.log |
| AC-009 | REQ-009 | Given the stored budget, When the suite runs, Then no instruction count fails | T PerformanceBudgetTests | Unmet | - | - |
| AC-010 | REQ-010 | Given the build, When the picture run and checker run, Then both pass | the picture run writes `templates-panels-pulling` and `python3 scripts/checks/convention_check.py app` prints `violations=0` | Met | - | e35cd79 |
| AC-011 | REQ-011 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 016` | Unmet | - | - |
| AC-012 | REQ-012 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record | Met | - | DesignSystemManifestTests passed in joined-36 tests-4.log, DesignSystemCatalogTests passed in joined-36 tests-1.log |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

Paperwork pass, 2026-12-28: TemplatePanelWidthTests passed in joined-36 tests-57.log, so AC-001 to AC-005, AC-008 and AC-012 are Met. The templates list edge was rebuilt by 043-templates-list-and-command-line through the same shared divider. AC-006 stays Unmet: the picture templates-panels-pulling does not stand in app/design-system. AC-007 stays Unmet (the operator tries the cursors). AC-009 stays Unmet (PerformanceBudgetTests failed in joined-36-speed). AC-011 stays Unmet (`drawing-check.py check 016` printed no check yet, RESULT: FAILED, and the operator has not answered).
<!-- /ANCHOR:closure -->
