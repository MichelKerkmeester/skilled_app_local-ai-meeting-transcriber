---
title: "Acceptance Criteria: Calendar day with the hours and the preparation"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived or superseded by a decision record."
trigger_phrases:
  - "calendar day view acceptance criteria"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/006-calendar-day-view"
    last_updated_at: "2026-12-28T05:53:00Z"
    last_updated_by: "claude-session"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "VoiceOver pass and drawing review stay open"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-006-calendar-day-view"
      parent_session_id: null
    completion_pct: 90
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Calendar day with the hours and the preparation

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/006-calendar-day-view`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given a saved order from before this change, When the sidebar draws, Then Calendar stands after Meetings and every other row keeps its order | `sidebar-layout-tests.swift` and `sidebar-section-order-tests.swift` print `issues 0` | Met | - | bcfeb9b5d |
| AC-002 | REQ-002 | Given the default order or a reordered one, When the keys are read before and after the change, Then no present key differs and Command 8 opens the calendar | A test in `sidebar-layout-tests.swift` pins every present key for the default order and for reordered ones and prints `issues 0` | Met | - | bcfeb9b5d |
| AC-003 | REQ-003 | Given the Meetings page, When the button or the Actions row is used, Then the calendar opens on today and the sidebar row is chosen | Today band and action tests print `issues 0` | Met | - | bcfeb9b5d |
| AC-004 | REQ-004 | Given a day, When an arrow or Today is pressed, Then the title, facts and both columns change to that day | Model tests print `issues 0` and the picture matches the drawing | Met | - | bcfeb9b5d |
| AC-005 | REQ-005 | Given today with two recorded and three coming meetings, When the day draws, Then five blocks stand at their times and the now line at the present time | Model tests print `issues 0` | Met | - | bcfeb9b5d |
| AC-006 | REQ-006 | Given a series with open tasks, When today draws, Then the card lists them and only the next card has Join | Model tests print `issues 0` | Met | - | bcfeb9b5d |
| AC-007 | REQ-007 | Given yesterday, When the day draws, Then its recorded meetings show their open tasks and Open works | Model tests print `issues 0` | Met | - | bcfeb9b5d |
| AC-008 | REQ-008 | Given an event in two calendars that was recorded, When the day draws, Then it shows once as the recorded meeting | `calendar-meetings-tests.swift` and a test that compares the upcoming lists print `issues 0` | Met | - | bcfeb9b5d |
| AC-009 | REQ-009 | Given the open picker, When a day is pressed, Then the page shows that day | Picker and date field tests print `issues 0` | Met | - | bcfeb9b5d |
| AC-010 | REQ-010 | Given each case of the edge list, When the page draws, Then it shows the stated form | Tests of each case print `issues 0` | Met | - | bcfeb9b5d |
| AC-011 | REQ-011 | Given any window from 520 to 1920 points at 100, 150 or 200 percent, When the page draws, Then nothing is cut, overlaps or leaves the window | A layout sweep test over window widths 520 to 1920 at the three zoom steps prints `issues 0` and `convention_check.py app` prints `violations=0` | Met | - | bcfeb9b5d |
| AC-012 | REQ-012 | Given three meetings to come, When the sidebar draws, Then the row shows 3 and nothing after the last one ends | A sidebar accessory test prints `issues 0` | Met | - | bcfeb9b5d |
| AC-013 | REQ-013 | Given an open task, When it is ticked, Then the note of that meeting holds it done | A store test with its own file prints `issues 0` | Met | - | bcfeb9b5d |
| AC-014 | REQ-014 | Given a failing account, When the day draws, Then the line names it and recorded meetings show | Tests with a failing fake transport print `issues 0` | Met | - | bcfeb9b5d |
| AC-015 | REQ-015 | Given the keyboard or VoiceOver alone, When a person uses the page, Then every control is reached, named and worked | Accessibility and key routing tests print `issues 0`, then one pass with VoiceOver by hand | Unmet | - | - |
| AC-016 | REQ-016 | Given Reduce Motion is on, When the page changes, Then nothing slides or animates | A test of the motion choice prints `issues 0` | Met | - | bcfeb9b5d |
| AC-017 | REQ-017 | Given the numbers measured before the change, When the same steps run after it, Then none costs more | `performance-budget-tests.swift` and the window resize suite for page widths print `issues 0`, with the numbers before and after in the summary | Met | - | bcfeb9b5d |
| AC-018 | REQ-018 | Given the invented fixtures, When the picture run finishes, Then every listed state has a picture that was looked at | The picture run with `TRANSCRIBER_SCREENSHOT_RENDER` writes one picture per state from `calendar-page-state-shots.swift` | Met | - | bcfeb9b5d |
| AC-019 | REQ-019 | Given the built page, When the checkers run, Then they print zero violations | `check_catalog_anchors.py` and `check_playbook_scenarios.py` print `violations=0` and `check_changelog_shape.py` passes | Met | - | bcfeb9b5d |
| AC-020 | REQ-020 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 006` | Unmet | - | - |
| AC-021 | REQ-021 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record | Met | - | bcfeb9b5d |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

Paperwork pass, 2026-12-28: CalendarPageModelTests passed in joined-36 tests-48.log, CalendarMeetingsTests in tests-46.log, DateFieldCalendarTests in tests-119.log and SidebarSectionOrderTests in tests-85.log. AC-015 still waits for one VoiceOver pass by hand. AC-020 still waits for a reviewer who did not build the page and for the answer of the operator. `drawing-check.py check 006` printed no check yet, RESULT: FAILED. Everything else stays Met on its earlier evidence.
<!-- /ANCHOR:closure -->
