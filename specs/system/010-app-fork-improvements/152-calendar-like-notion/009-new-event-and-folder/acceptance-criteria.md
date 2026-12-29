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
**Status:** Planned
**Date:** 2026-12-29
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given invented data, when the phase is checked, then REQ-001 holds: CalendarEventFolder.files — A recording started from the event, by join, prompt or automatic start, lands in the chosen folder. A repeating choice covers the series unless one occurrence has its own. | Both suites, a store migration test on a copy of an invented library, hosted pictures against A 07. | Pending | - | - |
| AC-002 | REQ-002 | Given invented data, when the phase is checked, then REQ-002 holds: With no choice, folders are set exactly as today. A deleted folder leaves the recording unfiled. | Both suites, a store migration test on a copy of an invented library, hosted pictures against A 07. | Pending | - | - |
| AC-003 | REQ-003 | Given invented data, when the phase is checked, then REQ-003 holds: CalendarForm.fields — Every field shows only where the calendar supports it, and Google, Microsoft and Mac show what the capability table says. | Both suites, a store migration test on a copy of an invented library, hosted pictures against A 07. | Pending | - | - |
| AC-004 | REQ-004 | Given invented data, when the phase is checked, then REQ-004 holds: Guest suggestions come from People only, and one click leaves the cursor in the field. | Both suites, a store migration test on a copy of an invented library, hosted pictures against A 07. | Pending | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

No criterion has been checked. Nothing of this phase is built.
<!-- /ANCHOR:closure -->
