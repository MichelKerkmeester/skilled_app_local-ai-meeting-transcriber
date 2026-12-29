---
title: "Acceptance Criteria: Writing to a provider, and undo"
description: "Evidence for writing to a provider, and undo."
trigger_phrases:
  - "calendar writing and undo acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Writing to a provider, and undo

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/152-calendar-like-notion/008-writing-and-undo`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-29
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given invented data, when the phase is checked, then REQ-001 holds: CalendarWrite.requests — Each write sends exactly the invented request of 001 to a fake transport or a fake event store. No test reaches a network or a real calendar. | `CalendarWrite` suite and the unchanged `GoogleCalendar` and `MicrosoftCalendarClient` suites. | Pending | - | - |
| AC-002 | REQ-002 | Given invented data, when the phase is checked, then REQ-002 holds: CalendarWrite.mail — No write mails a guest unless the caller passed the choice to send. Where the provider cannot hold back mail, the write refuses without that choice. | `CalendarWrite` suite and the unchanged `GoogleCalendar` and `MicrosoftCalendarClient` suites. | Pending | - | - |
| AC-003 | REQ-003 | Given invented data, when the phase is checked, then REQ-003 holds: CalendarWrite.undo — Create, move, resize and field edits undo by the inverse write. After a delete without guests, Google restores the event and Outlook and the Mac make a new one from the kept copy. A write that mailed guests is not silently undone: the caller is told the undo mails them again. | `CalendarWrite` suite and the unchanged `GoogleCalendar` and `MicrosoftCalendarClient` suites. | Pending | - | - |
| AC-004 | REQ-004 | Given invented data, when the phase is checked, then REQ-004 holds: A rule that the repeat value cannot hold is never rewritten. | `CalendarWrite` suite and the unchanged `GoogleCalendar` and `MicrosoftCalendarClient` suites. | Pending | - | - |
| AC-005 | REQ-005 | Given invented data, when the phase is checked, then REQ-005 holds: A failed write leaves the calendar as it was and returns a reason. A half finished series split is reported with what was done. | `CalendarWrite` suite and the unchanged `GoogleCalendar` and `MicrosoftCalendarClient` suites. | Pending | - | - |
| AC-006 | REQ-006 | Given invented data, when the phase is checked, then REQ-006 holds: CalendarWrite.keeps — A change sends only what changed. An Outlook body keeps its formatting and meeting part, its other locations stay, and a Google answer changes only the own guest entry. | `CalendarWrite` suite reading the request a fake transport received. | Pending | - | - |
| AC-007 | REQ-007 | Given invented data, when the phase is checked, then REQ-007 holds: CalendarWrite.retry — Try again after a lost answer makes no second event and mails nobody twice. | `CalendarWrite` suite with a fake transport that drops the first answer. | Pending | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

No criterion has been checked. Nothing of this phase is built.
<!-- /ANCHOR:closure -->
