---
title: "Acceptance Criteria: Calendar week and month with a detail pane"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived or superseded by a decision record."
trigger_phrases:
  - "calendar week and month acceptance criteria"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/007-calendar-week-and-month"
    last_updated_at: "2026-12-26T06:55:00Z"
    last_updated_by: "claude-session"
    recent_action: "Authored the acceptance criteria for this packet"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-007-calendar-week-and-month"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Calendar week and month with a detail pane

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/007-calendar-week-and-month`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given a week with eleven meetings, When it draws, Then eleven blocks stand in their days at their times | Model tests print `issues 0` and the picture matches the drawing | Unmet | - | - |
| AC-002 | REQ-002 | Given a recorded block, When it is chosen, Then the pane shows its summary and Open and Play work | Model and action tests print `issues 0` | Unmet | - | - |
| AC-003 | REQ-003 | Given a day with five meetings, When the month draws, Then three show and "2 more" | Model tests print `issues 0` | Unmet | - | - |
| AC-004 | REQ-004 | Given today, When the month draws, Then the pane lists two recorded and three to come | Model tests print `issues 0` | Unmet | - | - |
| AC-005 | REQ-005 | Given the keyboard alone, When a person moves through a month, Then every meeting can be reached and opened | Key routing and move tests print `issues 0` | Unmet | - | - |
| AC-006 | REQ-006 | Given a week, When it draws, Then it holds what its days hold | `calendar-meetings-tests.swift` and the compare test print `issues 0` | Unmet | - | - |
| AC-007 | REQ-007 | Given any window from 520 to 1920 points at 100, 150 or 200 percent, When the page draws, Then nothing is cut, overlaps or leaves the window | A layout sweep test over window widths 520 to 1920 at the three zoom steps prints `issues 0` and `convention_check.py app` prints `violations=0` | Unmet | - | - |
| AC-008 | REQ-008 | Given each case of the edge list, When the view draws, Then it shows the stated form | Tests of each case print `issues 0` | Unmet | - | - |
| AC-009 | REQ-009 | Given the keyboard or VoiceOver alone, When a person uses the page, Then every control is reached, named and worked | Accessibility and key routing tests print `issues 0`, then one pass with VoiceOver by hand | Unmet | - | - |
| AC-010 | REQ-010 | Given Reduce Motion is on, When the page changes, Then nothing slides or animates | A test of the motion choice prints `issues 0` | Unmet | - | - |
| AC-011 | REQ-011 | Given the numbers measured before the change, When the same steps run after it, Then none costs more | `performance-budget-tests.swift` and the window resize suite for page widths print `issues 0`, with the numbers before and after in the summary | Unmet | - | - |
| AC-012 | REQ-012 | Given the invented fixtures, When the picture run finishes, Then every listed state has a picture that was looked at | The picture run with `TRANSCRIBER_SCREENSHOT_RENDER` writes one picture per state from `calendar-page-state-shots.swift` | Met | - | e37e9aebd |
| AC-013 | REQ-013 | Given the built page, When the checkers run, Then they print zero violations | `check_catalog_anchors.py` and `check_playbook_scenarios.py` print `violations=0` and `check_changelog_shape.py` passes | Unmet | - | - |
| AC-014 | REQ-014 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 007` | Unmet | - | - |
| AC-015 | REQ-015 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record | Unmet | - | - |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

The week, the month and the pane are built and drawn. AC-012 is met on the lane picture runs and the pictures looked at beside the drawings. A repair round merged the open ring of phase 006 and repaired the week block names and heights, the coming edge, the month head line and the cell of today, the pane cards and faces and the order of today in the month cell. Its pictures stand under live/007/repair-1 and were looked at beside today-2 and today-3. The catalog and playbook checkers print violations=0, and no changelog shape checker stands in this tree, so AC-013 stays open with the wanted changelog text in the handover. Every criterion that rests on a test stays open because the tests are compiled and did not run in this phase, by the code first rule. AC-009 also waits for one VoiceOver pass by hand. AC-014 waits for a reviewer who did not build the page and for the answer of the operator.
<!-- /ANCHOR:closure -->
