---
title: "Acceptance Criteria: Questions, limits and failures"
description: "Evidence for questions, limits and failures."
trigger_phrases:
  - "calendar questions and states acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Questions, limits and failures

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/152-calendar-like-notion/010-questions-and-states`
**Level:** 2
**Status:** In Progress
**Date:** 2026-12-29
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given invented data, when the phase is checked, then REQ-001 holds: CalendarCommit.mail — No proposal for an event with guests reaches a client before the person answers. There is no remembered answer. | `CalendarCommit mail` suite counts no write before each answer; pictures `write-mail` (run s7) and `write-mail-150` | Met | - | 851b6b20f |
| AC-002 | REQ-002 | Given invented data, when the phase is checked, then REQ-002 holds: CalendarCommit.cancel — Cancel and Escape write nothing and put the block back. | `cancel writes nothing and puts the block back`. Escape calls the same answer in `calendar-screen-commit.swift`; no key was pressed | Met | - | 851b6b20f |
| AC-003 | REQ-003 | Given invented data, when the phase is checked, then REQ-003 holds: CalendarCommit.limits — Each function the facts mark No or Not documented takes the safe behaviour they give and shows its sentence. | `CalendarCommit limits` and `series` suites and the pictures show the Outlook, Google, series, read only and no account states. Two sentences of section 3 of the facts are not on the page: Google refusing the calendar list, and Outlook refusing to move an occurrence past its neighbour (the service reply is shown instead) | Unmet | - | - |
| AC-004 | REQ-004 | Given invented data, when the phase is checked, then REQ-004 holds: Return takes the named default and never a choice that is off. | `Return takes a choice that is on, on every card` and `a delete without guests asks once, and Return never deletes` | Met | - | 851b6b20f |
| AC-005 | REQ-005 | Given invented data, when the phase is checked, then REQ-005 holds: Undo of a mailed change asks again before it sends. | `undoing a mailed change asks again before it mails anyone` | Met | - | 851b6b20f |
| AC-006 | REQ-006 | Given invented data, when the phase is checked, then REQ-006 holds: CalendarCommit.outlookDelete — An organizer's delete on Outlook with guests is never presented as quiet, on this page or in the Settings popover. | `an organizer's Outlook delete with guests is never quiet`, `the Settings popover says Outlook mails the guests`; pictures `write-mail-outlook`, `write-popover-delete` | Met | - | 851b6b20f |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

Five criteria are Met against fakes at `851b6b20f`. AC-003 is Unmet: two sentences are missing. No real account or calendar was tried.
<!-- /ANCHOR:closure -->
