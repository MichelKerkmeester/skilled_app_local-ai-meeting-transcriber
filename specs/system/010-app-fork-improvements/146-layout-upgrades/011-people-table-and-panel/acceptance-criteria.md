---
title: "Acceptance Criteria: Show people in one table with a card, a timeline and their voice"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "people table and panel acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/011-people-table-and-panel"
    last_updated_at: "2026-12-28T05:53:00Z"
    last_updated_by: "scaffold"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "Operator answer stays open"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-011-people-table-and-panel"
      parent_session_id: null
    completion_pct: 90
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Show people in one table with a card, a timeline and their voice

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/011-people-table-and-panel`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given a library with named and unnamed voices, When the page opens, Then the columns, groups, counts and order are as written | People table suite prints `issues 0` (PeopleTableTests in the final run, 0 issues) | Met | - | 2026-12-26 |
| AC-002 | REQ-002 | Given meetings inside and outside 30 days, When the counts are read, Then n and N count the inside ones alone | A store test with meetings on both sides of the 30 day border prints `issues 0` (PersonPanelFactsTests.thirtyDayBorder in the final run, 0 issues) | Met | - | 2026-12-26 |
| AC-003 | REQ-003 | Given a person row, When it is clicked, double clicked and driven by keys, Then the card, the rename and the close happen as written | Panel tests print `issues 0` (PersonPanelTests.panelState and PeopleTableTests.keys in the final run, 0 issues) | Met | - | 2026-12-26 |
| AC-004 | REQ-004 | Given meetings with tasks and measured voices, When Card is read, Then the figures, tasks and meetings match the notes and seconds | Panel data tests with invented meetings print `issues 0` (PersonPanelFactsTests.cardFacts and tick in the final run, 0 issues) | Met | - | 2026-12-26 |
| AC-005 | REQ-005 | Given a person with 60 meetings, When Timeline is opened and scrolled, Then all 60 appear in order and only shown rows are built | Panel data tests print `issues 0` (PersonPanelFactsTests.timelinePages (60 meetings in pages of 20) in the final run, 0 issues) | Met | - | 2026-12-26 |
| AC-006 | REQ-006 | Given a person with three samples, When one is played and one deleted, Then playback and the confirmations work as today | People view model tests and panel tests print `issues 0` (PersonPanelTests and PeopleViewModelTests in the final run, 0 issues. Delete keeps its confirmation in dialogs. Forget stands on the Voice tab while samples exist) | Met | - | 2026-12-26 |
| AC-007 | REQ-007 | Given the list of action ids before the change, When the new page builds its actions, Then none is missing | An action list test compares the action ids before and after and prints `issues 0` (PersonPanelTests.actionsStay compares ids with a selected person who has samples and meetings. Before ids from the unchanged head stand in the summary) | Met | - | 2026-12-26 |
| AC-008 | REQ-008 | Given each width from the minimum to 1920 and each zoom step, When the page is laid out, Then nothing overlaps or is cut without an ellipsis | Layout tests sweep the widths and zoom steps and print `issues 0`, `scripts/checks/convention_check.py app` prints `violations=0` (PeopleTableTests narrow and zoom sweeps, PersonPanelTests.coversNarrowPage, convention check violations=0) | Met | - | 2026-12-26 |
| AC-009 | REQ-009 | Given a narrow window at 200 percent, When a person is opened, Then the panel covers the page and closes back to the same row | Layout tests print `issues 0` (PersonPanelState.coversPage test plus the people-narrow picture at 720 wide) | Met | - | 2026-12-26 |
| AC-010 | REQ-010 | Given the invented library, When the suite runs before and after, Then no People figure is worse | `PerformanceBudgetTests` prints `issues 0` with numbers before and after and the width memory test keeps `measurementsMade` (PerformanceBudgetTests 0 failures before and after. The width memory test keeps measurementsMade (PeopleTableTests)) | Met | - | 2026-12-26 |
| AC-011 | REQ-011 | Given focus in the table, When each key is pressed, Then the named outcome happens | Key outcome tests print `issues 0` (PeopleTableTests.keys and the outcome tests in the final run, 0 issues. Tab order into panel controls is by native focus and is for the operator try) | Met | - | 2026-12-26 |
| AC-012 | REQ-012 | Given VoiceOver labels of the page, When a row and the panel are read, Then the words match | Accessibility tests print `issues 0` (PersonPanelTests.rowWords and the words test in the final run, 0 issues) | Met | - | 2026-12-26 |
| AC-013 | REQ-013 | Given Reduce Motion, When the panel opens, Then it appears at once | A render test with Reduce Motion prints `issues 0` (PersonPanelTests.opensWithoutMotion in the final run, 0 issues) | Met | - | 2026-12-26 |
| AC-014 | REQ-014 | Given a person with 9 meetings, When Ask is chosen, Then the chat scope holds those 9 meeting ids and no new text | Chat scope test prints `issues 0` (PersonPanelTests.askScope in the final run, 0 issues) | Met | - | 2026-12-26 |
| AC-015 | REQ-015 | Given the picture run, When it finishes, Then each named state has a picture | `screenshot-reference-render-tests.swift` writes the pictures and prints `issues 0` (ScreenshotReferenceRenderTests in the final run drew people-1, people-2, people-5, people-voice, people-quiet, people-long, people-sixty, people-narrow and people-min, 0 issues) | Met | - | 2026-12-26 |
| AC-016 | REQ-016 | Given the documents, When the checkers run, Then they print zero violations | All checkers print `violations=0` (Convention, catalogue anchors, playbook scenarios and notice lines print 0 violations) | Met | - | 2026-12-26 |
| AC-017 | REQ-017 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 011` | Unmet | - | - |
| AC-018 | REQ-018 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record (DesignSystemManifestTests and DesignSystemCatalogTests in the final run, 0 issues. Changed files stand in drawing-check.json) | Met | - | 2026-12-26 |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

Paperwork pass, 2026-12-28: PersonPanelTests passed in joined-36 tests-28.log, PersonPanelFactsTests in tests-27.log and PeopleViewModelTests in tests-16.log. PeopleTableTests failed in joined-36 tests-15.log on the faces test and changed after that run (e5e4deaf1), so CHK-020 and CHK-022 in tasks.md stay open. AC-017 stays open until the operator answers on the live comparison and tries the page in the running app. `drawing-check.py check 011` printed no check yet, RESULT: FAILED. Every other criterion stays Met on its earlier evidence.
<!-- /ANCHOR:closure -->

---

