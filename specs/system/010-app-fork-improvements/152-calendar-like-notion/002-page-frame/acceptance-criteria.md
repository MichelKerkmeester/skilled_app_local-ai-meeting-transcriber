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
**Status:** Complete
**Date:** 2026-12-29
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given invented data, when the phase is checked, then REQ-001 holds: CalendarScreen.presentPageUnchanged — With the preference off, the present page draws and behaves as before. | `CalendarScreenFrameTests` presentPageUnchanged and preferenceIsOff, and 17 pictures of the present Calendar page equal to the filed ones pixel for pixel | Met | - | 5865b86ac |
| AC-002 | REQ-002 | Given invented data, when the phase is checked, then REQ-002 holds: CalendarScreen.rail — On the new page the side nav is the present rail. Leaving the page brings back the person's own choice, and nothing is written to it. | `CalendarScreenFrameTests` rail, railInCompactWindow, firstPassDrawsTheRail and newPageTakesTheRail | Met | - | 5865b86ac |
| AC-003 | REQ-003 | Given invented data, when the phase is checked, then REQ-003 holds: The edit proposal holds old and new slot, event, kind of change and copy flag. Only the commit gate may write. The stub gate drops every proposal. | `CalendarScreenFrameTests` stubGateDropsProposals | Met | - | 5865b86ac |
| AC-004 | REQ-004 | Given invented data, when the phase is checked, then REQ-004 holds: The head holds one row, buttons without fill line up on their content, and no label is cut at 1024 points and at 150 percent. | `CalendarScreenFrameTests` headKeepsOneRow at 1440 and 1024 points at 100 and 150 percent, four pictures looked at, both design checks `issues 0` | Met | - | 5865b86ac |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** Yes

All four criteria are Met at `5865b86ac`. The full test suite, the speed budget and the running app were not tried. See `implementation-summary.md`.
<!-- /ANCHOR:closure -->
