---
title: "Goal: Calendar day, week and month fill the window"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "calendar full height goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/038-calendar-full-height"
    last_updated_at: "2026-12-27T16:00:00Z"
    last_updated_by: "layout-cal"
    recent_action: "Authored the durable directive"
    next_safe_action: "Build the day, week and month views and draw them"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-cal"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
# Goal: Calendar day, week and month fill the window

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A person opens the Calendar and the day or the week fills the window, reads each meeting at the height its block holds, and opens one meeting in a pane that stands closed until clicked.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawings `calendar-b-1`, `calendar-b-3`, `calendar-b-4`, `calendar-b-5` and `calendar-b-6` are the model. Picture 2 is not built |
| D2 | The block colours stand in one palette place, and the colour file of this phase is their only authority |
| D3 | The hour height grows with the window from a least of 56 points. Empty hours stand outside the window |
| D4 | The pane is one shared set with the other pages. Its close button and resize edge are the shared parts |
| D5 | The month keeps its grid. Today stands by its number only, and a day press opens no pane |
| D6 | Every present function stays, by keyboard and by press |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [x] Day and week fill the window height at 100, 150 and 200 percent, and scroll below the least hour height Proof: CalendarPageModelTests passed in joined-36 (tests-48.log rc=0), app/native/tests/transcriber-tests/calendar-page-model-tests.swift:13.
- [x] Week columns stand equal with the count and total time under each day name Proof: CalendarPageModelTests passed in joined-36 (tests-48.log rc=0), app/native/tests/transcriber-tests/calendar-page-model-tests.swift:13.
- [x] Every block shows the text its height holds, and no two blocks cover each other Proof: CalendarPageModelTests passed in joined-36 (tests-48.log rc=0), app/native/tests/transcriber-tests/calendar-page-model-tests.swift:13.
- [x] The pane stands closed in all three views until a meeting is clicked, closes by cross and Escape, resizes and remembers its width Proof: CalendarPageModelTests passed in joined-36 (tests-48.log rc=0), app/native/tests/transcriber-tests/calendar-page-model-tests.swift:13.
- [ ] Pictures of the five drawn states stand beside their drawings with no open difference
- [x] The lane checker prints no FAIL and violations 0, and the design system checks print issues 0 Proof: bash L/check.sh . 6 prints no FAIL and violations=0 (run 2026-12-28), DesignSystemCatalogTests passed in joined-36.
<!-- /ANCHOR:completion -->

---

<!-- ANCHOR:log -->
## 4. LOG

Everything below is VOLATILE. It is not part of the directive, it is not copied
into the objective, and it is expected to grow. Progress, evidence, deviations
and findings belong here.

### Progress

| Item | State | Evidence |
|------|-------|----------|
| Build | Built and drawn | One lane build, pictures in the report of the lane |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
