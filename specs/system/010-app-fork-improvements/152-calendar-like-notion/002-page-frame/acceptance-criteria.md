---
title: "Acceptance Criteria: Page frame, side nav rail and shared seams"
description: "Evidence for page frame, side nav rail and shared seams."
trigger_phrases:
  - "calendar page frame acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Page frame, side nav rail and shared seams

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/152-calendar-like-notion/002-page-frame`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-29
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given invented data, when the phase is checked, then REQ-001 holds: CalendarScreen.presentPageUnchanged — With the preference off, the present page draws and behaves as before. | `CalendarScreen` suite, a hosted window test of the rail and head at 1440 and 1024 points at 100 and 150 percent, both design checks `issues 0`. | Pending | - | - |
| AC-002 | REQ-002 | Given invented data, when the phase is checked, then REQ-002 holds: CalendarScreen.rail — On the new page the side nav is the present rail. Leaving the page brings back the person's own choice, and nothing is written to it. | `CalendarScreen` suite, a hosted window test of the rail and head at 1440 and 1024 points at 100 and 150 percent, both design checks `issues 0`. | Pending | - | - |
| AC-003 | REQ-003 | Given invented data, when the phase is checked, then REQ-003 holds: The edit proposal holds old and new slot, event, kind of change and copy flag. Only the commit gate may write. The stub gate drops every proposal. | `CalendarScreen` suite, a hosted window test of the rail and head at 1440 and 1024 points at 100 and 150 percent, both design checks `issues 0`. | Pending | - | - |
| AC-004 | REQ-004 | Given invented data, when the phase is checked, then REQ-004 holds: The head holds one row, buttons without fill line up on their content, and no label is cut at 1024 points and at 150 percent. | `CalendarScreen` suite, a hosted window test of the rail and head at 1440 and 1024 points at 100 and 150 percent, both design checks `issues 0`. | Pending | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

No criterion has been checked. Nothing of this phase is built.
<!-- /ANCHOR:closure -->
