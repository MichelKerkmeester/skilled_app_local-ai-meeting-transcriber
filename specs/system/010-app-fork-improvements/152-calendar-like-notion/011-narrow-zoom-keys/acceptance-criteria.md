---
title: "Acceptance Criteria: Narrow windows, zoom, keys and VoiceOver"
description: "Evidence for narrow windows, zoom, keys and voiceover."
trigger_phrases:
  - "calendar narrow zoom keys acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Narrow windows, zoom, keys and VoiceOver

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/152-calendar-like-notion/011-narrow-zoom-keys`
**Level:** 2
**Status:** In Progress
**Date:** 2026-12-29
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given invented data, when the phase is checked, then REQ-001 holds: CalendarReach.keys — Every key does its job, and none fires while a field holds the keyboard. | `CalendarReach keys` suite: each key and its job, no editing key while a field holds the keyboard, keys sent to a hidden window | Met | - | join-1225 + this phase |
| AC-002 | REQ-002 | Given invented data, when the phase is checked, then REQ-002 holds: CalendarReach.widths — At 520, 760, 1024, 1440, 1920 and 2560 points at 100 and 150 percent no label is cut beside free room, no control overlaps and every function is reachable. | `CalendarReach widths` suite: head whole, apart and in the page at six widths and two zooms; three days at 520. Pictures `calendar-screen-reach-*` (runs k2 to k6) opened. Block titles are cut only inside their own block. The narrow rows of the calendar column and the panel were not measured | Met | - | join-1225 + this phase |
| AC-003 | REQ-003 | Given invented data, when the phase is checked, then REQ-003 holds: A keyboard and VoiceOver person can make, move, resize, answer and delete an event, through the same gate. | Keys make a draft, choose, move, resize, delete and answer through the gate in `CalendarReach keys`; Command-Return and Escape of the form are read in the code. Spoken VoiceOver was not tried | Unmet | - | - |
| AC-004 | REQ-004 | Given invented data, when the phase is checked, then REQ-004 holds: The seven interface rules of the order hold: content sets the size, one edge and height, one click, nothing without meaning, show what is used, one row one text size, gray only for what may be skipped. | Pictures with long names and a full week, and `calendar-screen-reach-many-calendars`, `-empty-week` and `-empty-week-520` (run n1), opened. Long calendar names end in dots at the column edge | Met | - | 2026-12-30 |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

AC-001, AC-002 and AC-004 are Met against fakes. AC-003 is Unmet in part: the owner judges spoken VoiceOver.
<!-- /ANCHOR:closure -->
