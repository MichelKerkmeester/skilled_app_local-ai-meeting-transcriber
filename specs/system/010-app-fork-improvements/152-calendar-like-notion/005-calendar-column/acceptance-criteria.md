---
title: "Acceptance Criteria: Calendar column"
description: "Evidence for calendar column."
trigger_phrases:
  - "calendar calendar column acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Calendar column

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/152-calendar-like-notion/005-calendar-column`
**Level:** 2
**Status:** In Progress
**Date:** 2026-12-29
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given invented data, when the phase is checked, then REQ-001 holds: CalendarColumn.visibility — The eye hides a calendar on this page only, with its own stored choice. Reminders, automatic recording and the upcoming lists stay as they are, and a calendar turned off in Settings stays off. | `CalendarScreenColumn` passed at `2afff3f4e`. `DateFieldCalendarTests` unchanged and not run. | Met | - | 2026-12-29 |
| AC-002 | REQ-002 | Given invented data, when the phase is checked, then REQ-002 holds: No Meet with field and no control that needs a new permission. | `CalendarScreenColumn` passed at `2afff3f4e`. `DateFieldCalendarTests` unchanged and not run. | Met | - | 2026-12-29 |
| AC-003 | REQ-003 | Given invented data, when the phase is checked, then REQ-003 holds: The default calendar is the provider's primary one until a person chooses another, and the choice is remembered. | `CalendarScreenColumn` passed at `2afff3f4e`. `DateFieldCalendarTests` unchanged and not run. | Met | - | 2026-12-29 |
| AC-004 | REQ-004 | Given invented data, when the phase is checked, then REQ-004 holds: The whole calendar row is clickable and shows the hand, and a long name has a tooltip. | A press on the row is proven. The hand and the tooltip of a long name need a person. | Pending | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

Three criteria are met. AC-004 waits for a person to try the hand and the tooltip.
<!-- /ANCHOR:closure -->
