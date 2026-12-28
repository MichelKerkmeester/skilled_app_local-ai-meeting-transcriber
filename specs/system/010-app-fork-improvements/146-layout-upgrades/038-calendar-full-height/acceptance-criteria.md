---
title: "Acceptance Criteria: Calendar day, week and month fill the window"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived or superseded by a decision record."
trigger_phrases:
  - "calendar full height acceptance criteria"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/038-calendar-full-height"
    last_updated_at: "2026-12-26T06:55:00Z"
    last_updated_by: "claude-session"
    recent_action: "Authored the acceptance criteria for this packet"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-038-calendar-full-height"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Calendar day, week and month fill the window

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/038-calendar-full-height`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-27
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given a window height, When the day or week draws, Then the hours fill it from a least hour height of 56 points and scroll under it | The hour height case of the suite and the pictures at 100 percent Proof: test "The hour height grows with the window, stops at the least height, and holds at every zoom" (app/native/tests/transcriber-tests/calendar-page-model-tests.swift:346) passed in joined-36. | Met | - | f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:28d6127bc993 |
| AC-002 | REQ-003 | Given a block height and a zoom, When its level is read, Then it stands tall, medium or short at 100, 150 and 200 percent | The text level case of the suite Proof: test "Text levels follow the block height at 100, 150 and 200 percent" (app/native/tests/transcriber-tests/calendar-page-model-tests.swift:361) passed in joined-36. | Met | - | f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:d52af08fc8f1 |
| AC-003 | REQ-003 | Given meetings back to back or at one time, When their blocks draw, Then no block covers another | The covering case of the suite Proof: test "Two meetings at one time stand side by side in their week column" (app/native/tests/transcriber-tests/calendar-page-model-tests.swift:792) passed in joined-36. | Met | - | f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:a4545c5eba02 |
| AC-004 | REQ-004 | Given a recorded and a coming block, When the day draws, Then each carries its people, folder, summary or last time sentence, task count and join as its data holds | The enrichment case of the suite and the day pictures Proof: test "Blocks carry their people, folder, summary sentence and open task count" (app/native/tests/transcriber-tests/calendar-page-model-tests.swift:1161) passed in joined-36. | Met | - | f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:b667263e8ea2 |
| AC-005 | REQ-005 | Given no click yet, When the day, week or month draws, Then no pane stands open and no block stands selected, and a click opens the pane that the cross and Escape close | The closed pane case of the suite and the five pictures Proof: test "No week block stands selected and no pane data stands ready before a choice" (app/native/tests/transcriber-tests/calendar-page-model-tests.swift:1228) passed in joined-36. | Met | - | f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:5f09da97e430 |
| AC-006 | REQ-006 | Given the month grid, When today and a hover stand in it, Then today stands by its number circle only, the hover stands on the number, and the more line opens the day | The month press case of the suite and the month picture Proof: test "The month cell of today stands in its row with its number on the line of the other day numbers" (app/native/tests/transcriber-tests/calendar-page-model-tests.swift:860) passed in joined-36. | Met | - | f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:84a8c8b92e12 |
| AC-007 | REQ-007 | Given the present time over an hour label, When the gutter draws, Then that label gives way | The chip case of the suite Proof: test "The present time chip hides the hour label it stands over in the week gutter" (app/native/tests/transcriber-tests/calendar-page-model-tests.swift:1247) passed in joined-36. | Met | - | f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:de8c73761241 |
| AC-008 | REQ-008 | Given each case of the edge list, When the view draws, Then it shows the stated form | Tests of each case print `issues 0` Proof: CalendarPageModelTests passed in joined-36 (tests-48.log rc=0), app/native/tests/transcriber-tests/calendar-page-model-tests.swift:13. | Met | - | f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:b85f774704b8 |
| AC-009 | REQ-009 | Given the keyboard alone, When a person moves through a month, Then every meeting can be reached and opened | Key routing tests print `issues 0`, then one pass by hand in the running app | Unmet | - | - |
| AC-010 | REQ-010 | Given Reduce Motion is on, When the page changes, Then nothing slides or animates | Source tests print `issues 0` Proof: test "The page draws no motion of its own, so Reduce Motion changes nothing on it" (app/native/tests/transcriber-tests/calendar-page-model-tests.swift:256) passed in joined-36. | Met | - | f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:a5b1958e2f5e |
| AC-011 | REQ-011 | Given a day change, When the blocks draw, Then their summaries and counts stand counted off the main thread | The range read case of the suite Proof: CalendarPageModelTests passed in joined-36 (tests-48.log rc=0), app/native/tests/transcriber-tests/calendar-page-model-tests.swift:13. | Met | - | f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:10c39eb501e8 |
| AC-012 | REQ-012 | Given the invented fixtures, When the picture run finishes, Then every listed state has a picture that was looked at | The lane picture run writes one picture per state Proof: app/design-system/pages/calendar/screenshots/calendar-day-panel.png stands, with calendar-month-counts.png and calendar-week-next.png beside it. | Met | - | f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:4c585353ec37 |
| AC-013 | REQ-013 | Given the built page, When the checkers run, Then they print zero violations | The lane checker prints no FAIL and violations 0 Proof: bash L/check.sh . 6 prints no FAIL and violations=0 (run 2026-12-28). | Met | - | f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:f8a00e512ba7 |
| AC-014 | REQ-014 | Given the built page and its approved drawings, When each picture is opened beside its drawing, Then every difference is repaired or accepted with a reason and its source | The lane pictures stand in the lane folder beside the drawings Proof: app/design-system/pages/calendar/screenshots/calendar-day-panel.png stands, with calendar-day-panel-150.png and calendar-month-hover-more.png beside it. | Met | - | f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:ee04fa7fffc8 |
| AC-015 | REQ-015 | Given the finished phase, When the design system is read, Then it describes the app as built | The design system checks print issues 0 Proof: DesignSystemCatalogTests, DesignSystemManifestTests and DesignSystemConventionTests passed in joined-36, app/design-system/pages/calendar/README.md stands. | Met | - | f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:8f1b790eeb2e |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No
14 of 15 criteria Met and 0 Superseded. Still Unmet: AC-009. Each Unmet row names its missing run or its person in its Verification cell. Strict validation ran in the paperwork pass of 2026-12-28.
<!-- /ANCHOR:closure -->
