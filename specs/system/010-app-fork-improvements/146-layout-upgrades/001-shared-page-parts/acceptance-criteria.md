---
title: "Acceptance Criteria: Phase 1: shared-page-parts"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "shared page parts acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/001-shared-page-parts"
    last_updated_at: "2026-12-28T05:53:00Z"
    last_updated_by: "scaffold"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "Operator try and drawing comparison stay open"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-001-shared-page-parts"
      parent_session_id: null
    completion_pct: 85
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Phase 1: shared-page-parts

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/001-shared-page-parts`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given a bar with title, facts and two controls, When it is drawn, Then left and right slots share one middle line and the height is the named constant | `F DesignSystemMoleculeTests` prints `issues 0`, pictures of both forms | Met | - | e65f87ef6 |
| AC-002 | REQ-002 | Given short, long and empty content, When the pane is drawn, Then the order holds and the actions stay in view | `F DesignSystemOrganismTests` prints `issues 0`, pictures of the three states | Met | - | e65f87ef6 |
| AC-003 | REQ-003 | Given a selected row, When it is drawn, Then no lighter line lies along its top edge | `F DesignSystemMoleculeTests` prints `issues 0`, pictures of a list and a table before and after | Met | - | e65f87ef6 |
| AC-004 | REQ-004 | Given the suites of the pages that draw a plate, When they run after the change, Then none fails | `F TranscriberListSelectionTests`, `F MeetingsShortPageTests` and `F FolderBrowserTests` print `issues 0` | Met | - | e65f87ef6 |
| AC-005 | REQ-005 | Given window widths 520 to 1920 and the three zoom steps, When each part is drawn, Then nothing is cut except a one line ellipsis | Width tests in `F DesignSystemMoleculeTests` and `F SizeLadderTests` print `issues 0`, pictures with `@scale90` and at 150 and 200 percent | Met | - | e65f87ef6 |
| AC-006 | REQ-006 | Given the measured budget before the change, When it runs after it, Then no step costs more | `PerformanceBudgetTests` prints `issues 0`, with the numbers before and after | Met | - | e65f87ef6 |
| AC-007 | REQ-007 | Given a long title and facts, When the heading is drawn, Then the facts stay whole | `F DesignSystemMoleculeTests` prints `issues 0` | Met | - | e65f87ef6 |
| AC-008 | REQ-008 | Given tabs in the bar, When an arrow key is pressed, Then the next tab opens and one hairline is drawn | `F DesignSystemMoleculeTests` prints `issues 0` | Met | - | e65f87ef6 |
| AC-009 | REQ-009 | Given a host that passes a width, When the pane is drawn, Then it takes that width and its leading edge holds no control | `F DesignSystemOrganismTests` prints `issues 0` | Met | - | e65f87ef6 |
| AC-010 | REQ-010 | Given a focused part, When keys are pressed or VoiceOver reads, Then order and headings are correct | Accessibility tests in `F DesignSystemMoleculeTests` print `issues 0`, tried by the operator | Unmet | - | - |
| AC-011 | REQ-011 | Given the picture run, When it draws the components, Then each state has a picture | `ScreenshotReferenceRenderTests` with `TRANSCRIBER_SCREENSHOT_RENDER=1` prints `issues 0` | Met | - | e65f87ef6 |
| AC-012 | REQ-012 | Given the documents, When the checkers run, Then they pass | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers of `scripts/checks/` pass | Met | - | e65f87ef6 |
| AC-013 | REQ-013 | Given the parts, When the first page phase uses them, Then they are compared with its drawings there | `python3 ../scripts/drawing-check.py check 001` | Unmet | - | - |
| AC-014 | REQ-014 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record | Met | - | e65f87ef6 |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

AC-010 is open: the operator tries keyboard order and VoiceOver on the first page that uses the parts. AC-013 is open: the parts are compared with the drawings on that page. Paperwork pass, 2026-12-28: the design system suites passed in joined-36 and joined-34. drawing-check.py check 001 still fails (the app changed after the run commit, the reviewer was asked something else, CRITERION AC-005 and AC-010 unmet) and the operator has not answered.
<!-- /ANCHOR:closure -->
