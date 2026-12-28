---
title: "Acceptance Criteria: Phase 3: meetings-timeline-view"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "meetings timeline view acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/003-meetings-timeline-view"
    last_updated_at: "2026-12-28T05:53:00Z"
    last_updated_by: "scaffold"
    recent_action: "Paperwork pass, phase superseded by 037"
    next_safe_action: "No further action"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-003-meetings-timeline-view"
      parent_session_id: null
    completion_pct: 100
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Phase 3: meetings-timeline-view

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/003-meetings-timeline-view`
**Level:** 2
**Status:** In Progress
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given any place, When Timeline is picked and the app restarts, Then that place opens in Timeline and others are unchanged | `F FolderBrowserTests` prints `issues 0` | Superseded | ADR-001 | 2026-12-27 |
| AC-002 | REQ-002 | Given meetings across three weeks, When Timeline is drawn, Then only two weeks show with correct figures | Layout tests print `issues 0` | Superseded | ADR-001 | 2026-12-27 |
| AC-003 | REQ-003 | Given four overlapping meetings, When the row is drawn, Then four lanes show | Layout tests print `issues 0`, picture | Superseded | ADR-001 | 2026-12-27 |
| AC-004 | REQ-004 | Given a card, When clicked, double clicked or opened by menu, Then it does what a list row does | Behaviour tests print `issues 0` | Superseded | ADR-001 | 2026-12-27 |
| AC-005 | REQ-005 | Given notes with and without the three sections, When the pane is drawn, Then it shows them and the button | Behaviour tests print `issues 0`, picture | Superseded | ADR-001 | 2026-12-27 |
| AC-006 | REQ-006 | Given Timeline and then Desk, When switched, Then the strip is absent and then back unchanged, and each named action works | Behaviour tests and `F TodayOverviewTests` print `issues 0` | Superseded | ADR-001 | 2026-12-27 |
| AC-007 | REQ-007 | Given widths 520 to 1920 and three zoom steps, When drawn, Then every card is reachable and nothing overlaps | Width tests print `issues 0`, pictures with `@scale90` and at 150 and 200 percent | Superseded | ADR-001 | 2026-12-27 |
| AC-008 | REQ-008 | Given a large invented library, When Timeline is scrolled and searched, Then steps stay within the budget | `PerformanceBudgetTests` prints `issues 0`, with the numbers before and after | Superseded | ADR-001 | 2026-12-27 |
| AC-009 | REQ-009 | Given keyboard or VoiceOver use, When the view is walked, Then every meeting is reached in time order | Accessibility tests print `issues 0` | Superseded | ADR-001 | 2026-12-27 |
| AC-010 | REQ-010 | Given an empty week, an empty place and old matches, When drawn, Then each says why | Layout tests print `issues 0` | Superseded | ADR-001 | 2026-12-27 |
| AC-011 | REQ-011 | Given long names and many entries, When drawn, Then nothing overlaps | Pictures | Met | - | `002e4e79e` |
| AC-012 | REQ-012 | Given Reduce Motion on, When the arrows move off screen, Then the view jumps | Motion test prints `issues 0` | Superseded | ADR-001 | 2026-12-27 |
| AC-013 | REQ-013 | Given the picture run, When it draws, Then each state has a picture | `ScreenshotReferenceRenderTests` with `TRANSCRIBER_SCREENSHOT_RENDER=1` prints `issues 0` | Met | - | `002e4e79e` |
| AC-014 | REQ-014 | Given the documents, When the checkers run, Then they pass | All checkers of `scripts/checks/` print `violations=0` | Met | - | `002e4e79e` |
| AC-015 | REQ-015 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 003` | Superseded | ADR-001 | 2026-12-27 |
| AC-016 | REQ-016 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record | Superseded | ADR-001 | 2026-12-27 |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

Paperwork pass, 2026-12-28: every open row is Superseded by 037-meetings-one-view. Phase 037 removed the Timeline view with Desk and Cards on 2026-12-27. meetings-timeline-view.swift and meetings-timeline-layout.swift no longer stand in the tree, and no Timeline test suite stands in the tests. FolderBrowserTests passed in joined-36 tests-72.log and TodayOverviewTests in tests-63.log for the page that replaced it. AC-011, AC-013 and AC-014 stay Met on their earlier evidence. `drawing-check.py check 003` printed no check yet, RESULT: FAILED, and is superseded with the view.
<!-- /ANCHOR:closure -->
