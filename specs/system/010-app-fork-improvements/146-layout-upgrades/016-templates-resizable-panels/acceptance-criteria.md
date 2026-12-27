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
    last_updated_at: "2026-12-26T12:00:00Z"
    last_updated_by: "claude-session"
    recent_action: "Authored the acceptance criteria for this phase"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-016-templates-resizable-panels"
      parent_session_id: null
    completion_pct: 0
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
| AC-001 | REQ-001 | Given the page, When an edge is pulled, Then the shared part moves it and two keys at most are written on release | T TemplatePanelWidthTests | Unmet | - | - |
| AC-002 | REQ-002 | Given a pull past a limit, When released, Then the width is the limit | T TemplatePanelWidthTests | Unmet | - | - |
| AC-003 | REQ-003 | Given stored widths wider than the window, When the window narrows and widens, Then the fit follows this order and the stored values are unchanged | T TemplatePanelWidthTests with a sweep of page widths | Unmet | - | - |
| AC-004 | REQ-004 | Given a chosen width, When the edge is double clicked, Then the standard returns | T TemplatePanelWidthTests | Unmet | - | - |
| AC-005 | REQ-005 | Given a stored width, When the zoom or window changes, Then the panel keeps its share and nothing overflows | T TemplatePanelWidthTests with zoom steps and window widths | Unmet | - | - |
| AC-006 | REQ-006 | Given a pull, When it is in progress, Then the label matches the two widths and leaves on release | T TemplatePanelWidthTests and the picture `templates-panels-pulling` | Unmet | - | - |
| AC-007 | REQ-007 | Given a grip next to an edge, When the pointer crosses, Then each shows its own cursor | T TemplatePanelWidthTests, tried by the operator | Unmet | - | - |
| AC-008 | REQ-008 | Given a focused edge, When an arrow or Reset width is used, Then the width changes and is announced | T TemplatePanelWidthTests | Unmet | - | - |
| AC-009 | REQ-009 | Given the stored budget, When the suite runs, Then no instruction count fails | T PerformanceBudgetTests | Unmet | - | - |
| AC-010 | REQ-010 | Given the build, When the picture run and checker run, Then both pass | the picture run writes `templates-panels-pulling` and `python3 scripts/checks/convention_check.py app` prints `violations=0` | Met | - | e35cd79 |
| AC-011 | REQ-011 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 016` | Unmet | - | - |
| AC-012 | REQ-012 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record | Unmet | - | - |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

Built and drawn. AC-010 is met by the picture run and the convention checker on commit e35cd79. The other criteria stay open where the joined test run, the running app try, or the drawing judge is still owed.
<!-- /ANCHOR:closure -->
