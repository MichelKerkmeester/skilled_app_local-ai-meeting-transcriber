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
| AC-001 | REQ-001 | Given any place and any view, When another view is picked and the app restarts, Then it opens there and the three old views work as before until phase 008 removes them | `F FolderBrowserTests` prints `issues 0` | Superseded | ADR-001, superseded by 037-meetings-one-view | - |
| AC-002 | REQ-002 | Given a stored view name the app does not know, When the store is read, Then nothing else is lost | `F FolderBrowserTests` prints `issues 0` Proof: FolderBrowserTests passed in joined-36 (tests-72.log rc=0), app/native/tests/transcriber-tests/meetings-folder-browser-tests.swift:239. | Met | - | 63c78e13eafebbc89a595c192b58ecd5539912a8:a0d0161b037a |
| AC-003 | REQ-003 | Given a typed search, When the list narrows, Then count, rows and match counts agree | `F MeetingsShortPageTests` and behaviour tests print `issues 0` Proof: MeetingsShortPageTests passed in joined-36 (tests-55.log rc=0), app/native/tests/transcriber-tests/meetings-list-layout-tests.swift:1394. | Met | - | 63c78e13eafebbc89a595c192b58ecd5539912a8:c817a887ce36 |
| AC-004 | REQ-004 | Given meetings over three months, When Desk is drawn, Then groups, sums and counts are exact | Layout tests print `issues 0`, picture | Superseded | ADR-001, superseded by 037-meetings-one-view | - |
| AC-005 | REQ-005 | Given notes of each kind, When a meeting is chosen, Then nothing the preview shows today is missing | Behaviour tests print `issues 0`, pictures | Superseded | ADR-001, superseded by 037-meetings-one-view | - |
| AC-006 | REQ-006 | Given an open item, When ticked, Then the meeting page shows it done. Given notes changed meanwhile, Then nothing is overwritten | Tests with a store of their own print `issues 0` Proof: test "A tick saves against the text that was read and never over newer notes" (app/native/tests/transcriber-tests/meetings-reading-layout-tests.swift:145) passed in joined-36. | Met | - | 63c78e13eafebbc89a595c192b58ecd5539912a8:083d199f2a2e |
| AC-007 | REQ-007 | Given meetings with open, done and no items, When drawn, Then each foot is right | Layout tests print `issues 0`, picture | Superseded | ADR-001, superseded by 037-meetings-one-view | - |
| AC-008 | REQ-008 | Given a chosen card, When Return is pressed, Then the meeting opens | Behaviour tests print `issues 0` | Superseded | ADR-001, superseded by 037-meetings-one-view | - |
| AC-009 | REQ-009 | Given each function, When used in Desk and in Cards, Then it does what it did | `F FolderBrowserTests`, `F TranscriberActionPanelTests` and behaviour tests print `issues 0` | Superseded | ADR-001, superseded by 037-meetings-one-view | - |
| AC-010 | REQ-010 | Given widths 520 to 1920 and three zoom steps, When drawn, Then every meeting and control is reachable | Width tests print `issues 0`, pictures with `@scale90` and at 150 and 200 percent | Superseded | ADR-001, superseded by 037-meetings-one-view | - |
| AC-011 | REQ-011 | Given a large invented library, When Desk and Cards are scrolled and searched, Then steps stay within the budget | `PerformanceBudgetTests` prints `issues 0`, with the numbers before and after | Superseded | ADR-001, superseded by 037-meetings-one-view | - |
| AC-012 | REQ-012 | Given keyboard or VoiceOver use, When walked, Then every meeting and item is reached | Accessibility tests print `issues 0` | Superseded | ADR-001, superseded by 037-meetings-one-view | - |
| AC-013 | REQ-013 | Given Reduce Motion on, When the view changes, Then it switches at once | Motion test prints `issues 0` | Superseded | ADR-001, superseded by 037-meetings-one-view | - |
| AC-014 | REQ-014 | Given each case, When drawn, Then nothing overlaps | Pictures and behaviour tests | Superseded | ADR-001, superseded by 037-meetings-one-view | - |
| AC-015 | REQ-015 | Given the picture run, When it draws, Then each state has a picture | `ScreenshotReferenceRenderTests` with `TRANSCRIBER_SCREENSHOT_RENDER=1` prints `issues 0` | Superseded | ADR-001, superseded by 037-meetings-one-view | - |
| AC-016 | REQ-016 | Given the documents, When the checkers run, Then they pass | All checkers of `scripts/checks/` print `violations=0` Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). | Met | - | 63c78e13eafebbc89a595c192b58ecd5539912a8:b23a52f3155a |
| AC-017 | REQ-017 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 030` | Superseded | ADR-001, superseded by 037-meetings-one-view | - |
| AC-018 | REQ-018 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record | Superseded | ADR-001, superseded by 037-meetings-one-view | - |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No
4 of 18 criteria Met and 14 Superseded. Still Unmet: none. Each Unmet row names its missing run or its person in its Verification cell. Strict validation ran in the paperwork pass of 2026-12-28.
<!-- /ANCHOR:closure -->
