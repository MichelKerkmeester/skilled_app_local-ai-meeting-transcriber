---
title: "Acceptance Criteria: Phase 2: meetings-day-timeline"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "meetings day timeline acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/002-meetings-day-timeline"
    last_updated_at: "2026-12-28T05:53:00Z"
    last_updated_by: "scaffold"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "Superseded rows need no further action"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-002-meetings-day-timeline"
      parent_session_id: null
    completion_pct: 100
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Phase 2: meetings-day-timeline

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/002-meetings-day-timeline`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given meetings at 9:53 and 14:00, When the strip is drawn, Then each edge and bar match the clock | Layout tests in `F TodayTimelineLayoutTests` and `F TodayBandPageTests` print `issues 0`, picture | Met | - | - |
| AC-002 | REQ-002 | Given each card state, When it is drawn, Then colour, text and size match | `F TodayBandCalendarTests`, `F TodayBandPageTests` and `F TodayInterruptedCardTests` prints `issues 0`, pictures of each state | Met | - | - |
| AC-003 | REQ-003 | Given three meetings at one time, When the strip is drawn, Then two cards and one control for the third are shown and all three can be opened | Lane tests in `F TodayTimelineLayoutTests` and `F TodayBandPageTests` print `issues 0` | Met | - | - |
| AC-004 | REQ-004 | Given two meetings 70 minutes apart and two at one time, When one row is drawn, Then starts are exact and every meeting is reachable | `F TodayBandCalendarTests`, `F TodayBandPageTests` and `F TodayInterruptedCardTests` prints `issues 0`, picture | Met | - | - |
| AC-005 | REQ-005 | Given a drag to any height, When released, Then the strip stands at the nearest stop | Divider tests print `issues 0`, tried by the operator | Superseded | ADR-001 | 2026-12-27 |
| AC-006 | REQ-006 | Given a stored 1, When the app starts again, Then one row shows | Config tests with a store of their own print `issues 0` | Met | - | - |
| AC-007 | REQ-007 | Given each function, When used in two rows, one row and folded, Then it does what it did | `F TodayBandCalendarTests`, `F TodayBandPageTests` and `F TodayInterruptedCardTests`, `F TranscriberListSelectionTests` and `F MeetingsShortPageTests` print `issues 0` | Superseded | ADR-001 | 2026-12-27 |
| AC-008 | REQ-008 | Given widths 520 to 1920 and three zoom steps, When the strip is drawn, Then no control leaves the page and all cards are reachable | Width tests in `F TodayBandCalendarTests`, `F TodayBandPageTests` and `F TodayInterruptedCardTests` print `issues 0`, pictures with `@scale90` and at 150 and 200 percent | Met | - | - |
| AC-009 | REQ-009 | Given the budget before, When it runs after, Then no step costs more | `PerformanceBudgetTests` prints `issues 0`, with the numbers before and after | Met | - | - |
| AC-010 | REQ-010 | Given keyboard only use, When the strip is walked and resized, Then every meeting and height is reachable | Accessibility tests in `F TodayBandCalendarTests`, `F TodayBandPageTests` and `F TodayInterruptedCardTests` print `issues 0` | Met | - | - |
| AC-011 | REQ-011 | Given Reduce Motion on, When the edge is released, Then the height changes at once | Motion test prints `issues 0` | Met | - | - |
| AC-012 | REQ-012 | Given no meeting, nine meetings and a long title, When drawn, Then each state holds | Pictures and `F TodayBandCalendarTests`, `F TodayBandPageTests` and `F TodayInterruptedCardTests` | Met | - | - |
| AC-013 | REQ-013 | Given the picture run, When it draws, Then each state has a picture | `ScreenshotReferenceRenderTests` with `TRANSCRIBER_SCREENSHOT_RENDER=1` prints `issues 0` | Met | - | - |
| AC-014 | REQ-014 | Given the documents, When the checkers run, Then they pass | All checkers of `scripts/checks/` print `violations=0` | Met | - | - |
| AC-015 | REQ-015 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 002` | Superseded | ADR-001 | 2026-12-27 |
| AC-016 | REQ-016 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record | Met | - | - |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

Paperwork pass, 2026-12-28: AC-005, AC-007 and AC-015 are Superseded by 037-meetings-one-view. The draggable day strip and the Desk page drawings they judge are gone with the one Meetings page. TodayBandCalendarTests passed in joined-36 tests-62.log and TodayOverviewTests in tests-63.log. TodayBandPageTests, TodayInterruptedCardTests and TodayTimelineLayoutTests no longer stand in the tree. CHK-020 and CHK-022 in tasks.md stay open.
<!-- /ANCHOR:closure -->
