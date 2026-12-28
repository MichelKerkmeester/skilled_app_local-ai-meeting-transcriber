---
title: "Acceptance Criteria: Show the meeting recorder on one line with more on hover"
description: "The criteria this packet must satisfy before it may be closed, each one met or else waived or superseded by a decision record."
trigger_phrases:
  - "floating recorder acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/029-floating-recorder"
    last_updated_at: "2026-12-26T08:00:00Z"
    last_updated_by: "claude-session"
    recent_action: "Authored the acceptance criteria for this packet"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-029-floating-recorder"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Show the meeting recorder on one line with more on hover

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/029-floating-recorder`
**Level:** 2
**Status:** Built, awaiting reviewer and operator
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given a recording of 21 minutes with a pause, When the line draws, Then it shows the recorded time and five parts in order | swift test --package-path app/native --filter FloatingRecorderTests passes the line cases | Met | - | 5e08810cf:74ff61f07709 |
| AC-002 | REQ-002 | Given a running meeting, When Pause and Stop are pressed, Then the same controller calls run as today | swift test --package-path app/native --filter FloatingRecorderTests passes the pause and stop cases | Met | - | 5e08810cf:220a67d75b46 |
| AC-003 | REQ-003 | Given the line at any of the ten places, When hovered, Then the card opens on screen and Pause and Stop do not move | swift test --package-path app/native --filter FloatingRecorderTests passes the hover cases | Met | - | 5e08810cf:b3cdcddecedc |
| AC-004 | REQ-004 | Given each place and a dragged point, When a meeting starts, Then the line is fully on screen there | swift test --package-path app/native --filter FloatingRecorderTests passes the placement cases | Met | - | 5e08810cf:19c8d7e90575 |
| AC-005 | REQ-005 | Given an open editor with unsaved text, When Mark and Note are used, Then both lines and the typed text are in My notes once | swift test --package-path app/native --filter FloatingRecorderTests and swift test --package-path app/native --filter MeetingMarkMomentTests pass | Met | - | 5e08810cf:7a94fef2c725 |
| AC-006 | REQ-006 | Given another app in front, When Pause is pressed, Then that app keeps the keyboard | swift test --package-path app/native --filter FloatingRecorderTests passes the focus cases | Met | - | 5e08810cf:be095ed189be |
| AC-007 | REQ-007 | Given zoom at 67 and 200 percent and a wide and a narrow main window, When the recorder draws, Then its size is the same | swift test --package-path app/native --filter FloatingRecorderTests passes the zoom cases | Met | - | 5e08810cf:e85ca8b4548d |
| AC-008 | REQ-008 | Given a very long title and a starting meeting, When drawn, Then the width does not change | swift test --package-path app/native --filter FloatingRecorderTests passes the title and starting cases | Met | - | 5e08810cf:88f71baf5c1d |
| AC-009 | REQ-009 | Given a narrow screen, When drawn, Then all four stay whole | swift test --package-path app/native --filter FloatingRecorderTests passes the narrow screen case | Met | - | 5e08810cf:d6ffc872f272 |
| AC-010 | REQ-010 | Given the table of functions, When each is used, Then each behaves as described | swift test --package-path app/native --filter FloatingRecorderTests and swift test --package-path app/native --filter NotchIndicatorTests pass | Met | - | 5e08810cf:3427a2c073c1 |
| AC-011 | REQ-011 | Given the recorder, When only the keyboard is used, Then every control is reached and does what a click does | swift test --package-path app/native --filter FloatingRecorderTests passes the keyboard cases | Met | - | 5e08810cf:e88685f2dcab |
| AC-012 | REQ-012 | Given VoiceOver, When the recorder is read, Then each control and state has a spoken name | swift test --package-path app/native --filter FloatingRecorderTests passes the accessibility cases | Met | - | 5e08810cf:95433de33fcf |
| AC-013 | REQ-013 | Given Reduce Motion, When a state changes, Then nothing moves on its own | swift test --package-path app/native --filter FloatingRecorderTests passes the Reduce Motion case | Met | - | 5e08810cf:2ae1d9c671eb |
| AC-014 | REQ-014 | Given the numbers measured before the change, When they are measured after it, Then no budget fails | swift test --package-path app/native --filter PerformanceBudgetTests passes and prints the numbers | Met | - | 5e08810cf:bedd34b9aa36 |
| AC-015 | REQ-015 | Given the picture run, When it finishes, Then every named state has a picture that was looked at | TRANSCRIBER_SCREENSHOT_RENDER=1 TRANSCRIBER_SCREENSHOT_ROOT=<folder outside the tree> swift test --package-path app/native --filter ScreenshotReferenceRenderTests writes one picture per state | Met | - | 5e08810cf:2cdc72d74820 |
| AC-016 | REQ-016 | Given the named documents, When they are read against the app, Then each is true and the convention check prints no violation | python3 scripts/checks/convention_check.py app prints `violations=0` and every named document is read against the app | Met | - | 5e08810cf:64aa6a0b0b69 |
| AC-017 | REQ-017 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 029` | Unmet | - | - |
| AC-018 | REQ-018 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record | Met | - | 5e08810cf:558f89f81845 |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No
17 of 18 criteria Met and 0 Superseded. Still Unmet: AC-017. Each Unmet row names its missing run or its person in its Verification cell. Strict validation ran in the paperwork pass of 2026-12-28.
<!-- /ANCHOR:closure -->
