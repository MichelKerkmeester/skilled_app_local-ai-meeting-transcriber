---
title: "Acceptance Criteria: New event, guests and the Folder field"
description: "Evidence for new event, guests and the folder field."
trigger_phrases:
  - "calendar new event and folder acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: New event, guests and the Folder field

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/152-calendar-like-notion/009-new-event-and-folder`
**Level:** 2
**Status:** In Progress
**Date:** 2026-12-29
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given invented data, when the phase is checked, then REQ-001 holds: CalendarEventFolder.files — A recording started from the event, by join, prompt or automatic start, lands in the chosen folder. A repeating choice covers the series unless one occurrence has its own. | `CalendarEventFolder` covers the table, the series rule, a new id and a meeting added from the event. Recording started by join, prompt or automatic start takes the folder in `startMeetingRecording` by code; no test starts a recording | Unmet | - | - |
| AC-002 | REQ-002 | Given invented data, when the phase is checked, then REQ-002 holds: With no choice, folders are set exactly as today. A deleted folder leaves the recording unfiled. | `a recording added from the event lands in the chosen folder, and without one as before`, `a deleted folder leaves the event unfiled`, `an older library gains the table and keeps its meetings` | Met | - | 851b6b20f |
| AC-003 | REQ-003 | Given invented data, when the phase is checked, then REQ-003 holds: CalendarForm.fields — Every field shows only where the calendar supports it, and Google, Microsoft and Mac show what the capability table says. | `CalendarForm fields` suite; pictures `write-form-new`, `write-form-edit`, `write-form-outlook`, `write-form-mac` (run s7) | Met | - | 851b6b20f |
| AC-004 | REQ-004 | Given invented data, when the phase is checked, then REQ-004 holds: Guest suggestions come from People only, and one click leaves the cursor in the field. | `people are suggested only with an address and only once` holds the source. That one click leaves the cursor in the field was not tried in a window | Unmet | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

AC-002 and AC-003 are Met against fakes at `851b6b20f`. AC-001 and AC-004 are Unmet in part: both need a trial in the running app.
<!-- /ANCHOR:closure -->
