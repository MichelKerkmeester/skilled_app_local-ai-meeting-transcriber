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
**Status:** Planned
**Date:** 2026-12-29
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given invented data, when the phase is checked, then REQ-001 holds: CalendarReach.keys — Every key does its job, and none fires while a field holds the keyboard. | `CalendarReach` suite, accessibility tree reads in a hosted window, pictures against A 16 to 20. The owner judges spoken VoiceOver. | Pending | - | - |
| AC-002 | REQ-002 | Given invented data, when the phase is checked, then REQ-002 holds: CalendarReach.widths — At 520, 760, 1024, 1440, 1920 and 2560 points at 100 and 150 percent no label is cut beside free room, no control overlaps and every function is reachable. | `CalendarReach` suite, accessibility tree reads in a hosted window, pictures against A 16 to 20. The owner judges spoken VoiceOver. | Pending | - | - |
| AC-003 | REQ-003 | Given invented data, when the phase is checked, then REQ-003 holds: A keyboard and VoiceOver person can make, move, resize, answer and delete an event, through the same gate. | `CalendarReach` suite, accessibility tree reads in a hosted window, pictures against A 16 to 20. The owner judges spoken VoiceOver. | Pending | - | - |
| AC-004 | REQ-004 | Given invented data, when the phase is checked, then REQ-004 holds: The seven interface rules of the order hold: content sets the size, one edge and height, one click, nothing without meaning, show what is used, one row one text size, gray only for what may be skipped. | `CalendarReach` suite, accessibility tree reads in a hosted window, pictures against A 16 to 20. The owner judges spoken VoiceOver. | Pending | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

No criterion has been checked. Nothing of this phase is built.
<!-- /ANCHOR:closure -->
