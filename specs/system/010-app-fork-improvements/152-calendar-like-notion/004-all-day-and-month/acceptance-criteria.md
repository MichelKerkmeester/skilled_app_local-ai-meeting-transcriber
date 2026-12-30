---
title: "Acceptance Criteria: All day strip and month"
description: "Evidence for all day strip and month."
trigger_phrases:
  - "calendar all day and month acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: All day strip and month

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/152-calendar-like-notion/004-all-day-and-month`
**Level:** 2
**Status:** In Progress
**Date:** 2026-12-29
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given invented data, when the phase is checked, then REQ-001 holds: CalendarStrip.rows — Bars over several days keep one row, run past the week edge and report N more for each day. | `CalendarScreenStripTests` rows, noHeight and pressAndFold passed at `4ada0f4c1` | Met | - | 2026-12-29 |
| AC-002 | REQ-002 | Given invented data, when the phase is checked, then REQ-002 holds: CalendarStrip.presentPageSame — The present page, the upcoming lists, reminders and automatic recording still get no all day event. | `presentPageUnchanged`, `reminders and automatic recording take no all day event` and `the upcoming lists show a timed event and no all day one`, run joined-calask-19 | Met | - | 2026-12-30 |
| AC-003 | REQ-003 | Given invented data, when the phase is checked, then REQ-003 holds: CalendarMonth.rules — Every month behaviour of the present page holds. | `CalendarScreenMonthTests` and the double press case passed in joined-calask-19. With day opening switched off both cases failed (calask run 18). The Return case fails in joined-calask-19 because the test presses Return before the single press has landed; the repair is not run | Pending | - | - |
| AC-004 | REQ-004 | Given invented data, when the phase is checked, then REQ-004 holds: A week with no all day event gives the strip no height. | `CalendarScreenStripTests.noHeight` passed at `4ada0f4c1` | Met | - | 2026-12-29 |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

AC-003 lacks one passing run of the Return case.
<!-- /ANCHOR:closure -->
