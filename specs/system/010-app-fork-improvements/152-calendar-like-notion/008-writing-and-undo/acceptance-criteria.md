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
**Status:** Complete
**Date:** 2026-12-29
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given invented data, when the phase is checked, then REQ-001 holds: CalendarWrite.requests — Each write sends exactly the invented request of 001 to a fake transport or a fake event store. No test reaches a network or a real calendar. | `CalendarWriteRequestTests` reads each request a fake transport received; `mac` reads the save a fake store received | Met | - | 39f19cfb3 |
| AC-002 | REQ-002 | Given invented data, when the phase is checked, then REQ-002 holds: CalendarWrite.mail — No write mails a guest unless the caller passed the choice to send. Where the provider cannot hold back mail, the write refuses without that choice. | `CalendarWriteMailTests`: refusals leave the fake with no request | Met | - | 39f19cfb3 |
| AC-003 | REQ-003 | Given invented data, when the phase is checked, then REQ-003 holds: CalendarWrite.undo — Create, move, resize and field edits undo by the inverse write. After a delete without guests, Google restores the event and Outlook and the Mac make a new one from the kept copy. A write that mailed guests is not silently undone: the caller is told the undo mails them again. | `CalendarWriteUndoTests`: move and edit, Outlook move, create, delete on both, mailed undo, change made elsewhere | Met | - | 39f19cfb3 |
| AC-004 | REQ-004 | Given invented data, when the phase is checked, then REQ-004 holds: A rule that the repeat value cannot hold is never rewritten. | `CalendarWriteUndoTests` keptRule | Met | - | 39f19cfb3 |
| AC-005 | REQ-005 | Given invented data, when the phase is checked, then REQ-005 holds: A failed write leaves the calendar as it was and returns a reason. A half finished series split is reported with what was done. | `CalendarWriteRetryTests` refused and unclear; `CalendarWriteUndoTests` halfSplit | Met | - | 39f19cfb3 |
| AC-006 | REQ-006 | Given invented data, when the phase is checked, then REQ-006 holds: CalendarWrite.keeps — A change sends only what changed. An Outlook body keeps its formatting and meeting part, its other locations stay, and a Google answer changes only the own guest entry. | `CalendarWriteRequestTests` outlookKeeps, outlookBody, googleAnswer, googleGuests | Met | - | 39f19cfb3 |
| AC-007 | REQ-007 | Given invented data, when the phase is checked, then REQ-007 holds: CalendarWrite.retry — Try again after a lost answer makes no second event and mails nobody twice. | `CalendarWriteRetryTests` createOnce, landed, twice. Outlook relies on Graph ignoring a repeated `transactionId`, which the fake copies | Met | - | 39f19cfb3 |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** Yes

All seven criteria are Met at `39f19cfb3` against fakes. No real account or calendar was tried. See `implementation-summary.md`.
<!-- /ANCHOR:closure -->
