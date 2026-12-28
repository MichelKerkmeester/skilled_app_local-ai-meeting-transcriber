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
    last_updated_at: "2026-12-28T05:53:00Z"
    last_updated_by: "claude-session"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "Open rows stay Unmet for the reasons in the closure"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-007-calendar-week-and-month"
      parent_session_id: null
    completion_pct: 80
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
| AC-001 | REQ-001 | Given a week with eleven meetings, When it draws, Then eleven blocks stand in their days at their times | Model tests print `issues 0` and the picture matches the drawing | Met | - | CalendarPageModelTests passed in joined-36 tests-48.log, calendar-page-model-tests.swift:751 drawn week test, app/design-system/pages/calendar/screenshots/today-2.png stands |
| AC-002 | REQ-002 | Given a recorded block, When it is chosen, Then the pane shows its summary and Open and Play work | Model and action tests print `issues 0` | Met | - | CalendarPageModelTests passed in joined-36 tests-48.log, calendar-page-model-tests.swift:961 pane of a recorded meeting test |
| AC-003 | REQ-003 | Given a day with five meetings, When the month draws, Then three show and "2 more" | Model tests print `issues 0` | Met | - | CalendarPageModelTests passed in joined-36 tests-48.log, calendar-page-model-tests.swift:883 drawn month test |
| AC-004 | REQ-004 | Given today, When the month draws, Then the pane lists two recorded and three to come | Model tests print `issues 0` | Met | - | CalendarPageModelTests passed in joined-36 tests-48.log, calendar-page-model-tests.swift:944 day pane test |
| AC-005 | REQ-005 | Given the keyboard alone, When a person moves through a month, Then every meeting can be reached and opened | Key routing and move tests print `issues 0` | Met | - | CalendarPageModelTests passed in joined-36 tests-48.log, calendar-page-model-tests.swift:1023 segment keys test |
| AC-006 | REQ-006 | Given a week, When it draws, Then it holds what its days hold | `calendar-meetings-tests.swift` and the compare test print `issues 0` | Met | - | CalendarMeetingsTests passed in joined-36 tests-46.log and CalendarPageModelTests in tests-48.log, calendar-page-model-tests.swift:767 week holds what its days hold |
| AC-007 | REQ-007 | Given any window from 520 to 1920 points at 100, 150 or 200 percent, When the page draws, Then nothing is cut, overlaps or leaves the window | A layout sweep test over window widths 520 to 1920 at the three zoom steps prints `issues 0` and `convention_check.py app` prints `violations=0` | Unmet | - | - |
| AC-008 | REQ-008 | Given each case of the edge list, When the view draws, Then it shows the stated form | Tests of each case print `issues 0` | Met | - | CalendarPageModelTests passed in joined-36 tests-48.log, tests at calendar-page-model-tests.swift:767 empty week, :907 six week month and :1376 long titles |
| AC-009 | REQ-009 | Given the keyboard or VoiceOver alone, When a person uses the page, Then every control is reached, named and worked | Accessibility and key routing tests print `issues 0`, then one pass with VoiceOver by hand | Unmet | - | - |
| AC-010 | REQ-010 | Given Reduce Motion is on, When the page changes, Then nothing slides or animates | A test of the motion choice prints `issues 0` | Met | - | CalendarPageModelTests passed in joined-36 tests-48.log, calendar-page-model-tests.swift:256 and :1063 draw no motion tests |
| AC-011 | REQ-011 | Given the numbers measured before the change, When the same steps run after it, Then none costs more | `performance-budget-tests.swift` and the window resize suite for page widths print `issues 0`, with the numbers before and after in the summary | Unmet | - | - |
| AC-012 | REQ-012 | Given the invented fixtures, When the picture run finishes, Then every listed state has a picture that was looked at | The picture run with `TRANSCRIBER_SCREENSHOT_RENDER` writes one picture per state from `calendar-page-state-shots.swift` | Met | - | e37e9aebd |
| AC-013 | REQ-013 | Given the built page, When the checkers run, Then they print zero violations | `check_catalog_anchors.py` and `check_playbook_scenarios.py` print `violations=0` and `check_changelog_shape.py` passes | Unmet | - | - |
| AC-014 | REQ-014 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 007` | Unmet | - | - |
| AC-015 | REQ-015 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record | Met | - | DesignSystemManifestTests passed in joined-36 tests-4.log, DesignSystemCatalogTests passed in joined-36 tests-1.log |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

Paperwork pass, 2026-12-28: CalendarPageModelTests and CalendarMeetingsTests passed in joined-36, so the test criteria AC-001 to AC-006, AC-008, AC-010 and AC-015 are Met. AC-007 stays Unmet: the page widths sweep suite WindowResizePageWidthsTests failed in joined-36-speed on an Insights card test. AC-009 stays Unmet (VoiceOver by hand). AC-011 stays Unmet (PerformanceBudgetTests failed in joined-36-speed). AC-013 stays Unmet (check_changelog_shape.py is not in this tree, the checkers that stand print violations=0). AC-014 stays Unmet (`drawing-check.py check 007` printed no check yet, RESULT: FAILED, and the operator has not answered).
<!-- /ANCHOR:closure -->
