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
| AC-001 | REQ-001 | Given invented data, when the phase is checked, then REQ-001 holds: CalendarEventFolder.files — A recording started from the event, by join, prompt or automatic start, lands in the chosen folder. A repeating choice covers the series unless one occurrence has its own. | `CalendarEventFolder` covers the table, the series rule, a new id and a meeting added from the event. `every start takes the events folder` starts by join, prompt and automatic start with fakes | Met | - | this round |
| AC-002 | REQ-002 | Given invented data, when the phase is checked, then REQ-002 holds: With no choice, folders are set exactly as today. A deleted folder leaves the recording unfiled. | `a recording added from the event lands in the chosen folder, and without one as before`, `a deleted folder leaves the event unfiled`, `an older library gains the table and keeps its meetings` | Met | - | 851b6b20f |
| AC-003 | REQ-003 | Given invented data, when the phase is checked, then REQ-003 holds: CalendarForm.fields — Every field shows only where the calendar supports it, and Google, Microsoft and Mac show what the capability table says. | `CalendarForm fields` suite; pictures `write-form-new`, `write-form-edit`, `write-form-outlook`, `write-form-mac` (run s7) | Met | - | 851b6b20f |
| AC-004 | REQ-004 | Given invented data, when the phase is checked, then REQ-004 holds: Guest suggestions come from People only, and one click leaves the cursor in the field. | `people are suggested only with an address and only once`; `one press on a suggested person adds them and leaves the caret in the guest field`, a hidden window, run joined-calask-16 | Met | - | 2026-12-30 |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** Yes

AC-001 to AC-004 are Met against fakes and a hidden window. Real accounts were not used.
<!-- /ANCHOR:closure -->
