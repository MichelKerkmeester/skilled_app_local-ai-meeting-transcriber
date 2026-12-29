---
title: "Acceptance Criteria: Right panel with the idle state"
description: "Evidence for right panel with the idle state."
trigger_phrases:
  - "calendar right panel acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Right panel with the idle state

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/152-calendar-like-notion/007-right-panel`
**Level:** 2
**Status:** Complete
**Date:** 2026-12-29
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given invented data, when the phase is checked, then REQ-001 holds: CalendarPanel.functions — Every panel and popover function in the parent's function list has a control here. | `CalendarScreenPanelTests` model and hosted checks, pictures of each state. Keys stand with phase 011 | Met | - | 331a027db |
| AC-002 | REQ-002 | Given invented data, when the phase is checked, then REQ-002 holds: With nothing chosen the next meeting of today or the coming days shows, or one plain sentence, and no empty sections. | `CalendarScreenPanelTests` idleNext, idleEmpty, idleFarAhead and idleLive | Met | - | 331a027db |
| AC-003 | REQ-003 | Given invented data, when the phase is checked, then REQ-003 holds: Answer, edit, copy and delete send a proposal to the gate and never call a client. | `CalendarScreenPanelTests` proposals: answer, edit, duplicate and delete reach a spy gate | Met | - | 331a027db |
| AC-004 | REQ-004 | Given invented data, when the phase is checked, then REQ-004 holds: A tick writes to the meeting notes as today. | `CalendarScreenPanelTests` tick: the stored notes hold the ticked line | Met | - | 331a027db |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** Yes

All four criteria are Met at `331a027db`. The full test suite, the speed budget and the running app were not tried. See `implementation-summary.md`.
<!-- /ANCHOR:closure -->
