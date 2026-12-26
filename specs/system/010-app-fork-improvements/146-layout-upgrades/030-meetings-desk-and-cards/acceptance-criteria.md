---
title: "Acceptance Criteria: Phase 30: meetings-desk-and-cards"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "meetings desk and cards acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/030-meetings-desk-and-cards"
    last_updated_at: "2026-12-26T08:30:00Z"
    last_updated_by: "scaffold"
    recent_action: "Authored the acceptance criteria for this packet"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-030-meetings-desk-and-cards"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Phase 30: meetings-desk-and-cards

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/030-meetings-desk-and-cards`
**Level:** 2
**Status:** In Progress
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given any place and any view, When another view is picked and the app restarts, Then it opens there and the three old views work as before until phase 008 removes them | `F FolderBrowserTests` prints `issues 0` | Unmet | - | - |
| AC-002 | REQ-002 | Given a stored view name the app does not know, When the store is read, Then nothing else is lost | `F FolderBrowserTests` prints `issues 0` | Unmet | - | - |
| AC-003 | REQ-003 | Given a typed search, When the list narrows, Then count, rows and match counts agree | `F MeetingsShortPageTests` and behaviour tests print `issues 0` | Unmet | - | - |
| AC-004 | REQ-004 | Given meetings over three months, When Desk is drawn, Then groups, sums and counts are exact | Layout tests print `issues 0`, picture | Unmet | - | - |
| AC-005 | REQ-005 | Given notes of each kind, When a meeting is chosen, Then nothing the preview shows today is missing | Behaviour tests print `issues 0`, pictures | Unmet | - | - |
| AC-006 | REQ-006 | Given an open item, When ticked, Then the meeting page shows it done. Given notes changed meanwhile, Then nothing is overwritten | Tests with a store of their own print `issues 0` | Unmet | - | - |
| AC-007 | REQ-007 | Given meetings with open, done and no items, When drawn, Then each foot is right | Layout tests print `issues 0`, picture | Unmet | - | - |
| AC-008 | REQ-008 | Given a chosen card, When Return is pressed, Then the meeting opens | Behaviour tests print `issues 0` | Unmet | - | - |
| AC-009 | REQ-009 | Given each function, When used in Desk and in Cards, Then it does what it did | `F FolderBrowserTests`, `F TranscriberActionPanelTests` and behaviour tests print `issues 0` | Unmet | - | - |
| AC-010 | REQ-010 | Given widths 520 to 1920 and three zoom steps, When drawn, Then every meeting and control is reachable | Width tests print `issues 0`, pictures with `@scale90` and at 150 and 200 percent | Unmet | - | - |
| AC-011 | REQ-011 | Given a large invented library, When Desk and Cards are scrolled and searched, Then steps stay within the budget | `PerformanceBudgetTests` prints `issues 0`, with the numbers before and after | Unmet | - | - |
| AC-012 | REQ-012 | Given keyboard or VoiceOver use, When walked, Then every meeting and item is reached | Accessibility tests print `issues 0` | Unmet | - | - |
| AC-013 | REQ-013 | Given Reduce Motion on, When the view changes, Then it switches at once | Motion test prints `issues 0` | Unmet | - | - |
| AC-014 | REQ-014 | Given each case, When drawn, Then nothing overlaps | Pictures and behaviour tests | Unmet | - | - |
| AC-015 | REQ-015 | Given the picture run, When it draws, Then each state has a picture | `ScreenshotReferenceRenderTests` with `TRANSCRIBER_SCREENSHOT_RENDER=1` prints `issues 0` | Unmet | - | - |
| AC-016 | REQ-016 | Given the documents, When the checkers run, Then they pass | All checkers of `scripts/checks/` print `violations=0` | Unmet | - | - |
| AC-017 | REQ-017 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 030` | Unmet | - | - |
| AC-018 | REQ-018 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record | Unmet | - | - |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

Desk and Cards are built and drawn on this branch. The first repair round merged the joined pages and the finished stack, aligned both views with the drawings and read the rows' notes in batches off the main thread. No test ran, because the operator chose to build first and test the joined version once. Every criterion therefore stays open. Pictures are in the lane folder `live/030/repair-1/`. The drawing review and the answer of the operator are open.
<!-- /ANCHOR:closure -->
