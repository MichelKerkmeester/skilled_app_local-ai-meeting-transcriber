---
title: "Goal: Calendar day with the hours and the preparation"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "calendar day view goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/006-calendar-day-view"
    last_updated_at: "2026-12-26T08:00:00Z"
    last_updated_by: "main-session"
    recent_action: "Authored the durable directive"
    next_safe_action: "Build after the items the loop names"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-upgrades"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
# Goal: Calendar day with the hours and the preparation

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A person moves to any day, sees its meetings by the hour and reads beside them what to prepare or what was left open.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawings `today-1`, `today-4`, `today-5` are the model. A difference stands only with a reason and its source |
| D2 | Calendar is a row in the sidebar and also opens from the Today header and Actions |
| D3 | It takes Command 8 and every present key stays |
| D4 | It reads the calendar data the app already reads and creates or edits no event |
| D5 | Week and month belong to phase 007 |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [ ] The Calendar row opens the page, Command 1 to 7 stay as they are and Command 8 opens Calendar, and `SidebarShortcutTests` and `SidebarSectionOrderTests` report 0 issues
- [ ] A day shows each meeting at its hour and length, with "Prepare" for what comes and "Left open" for past days, and `CalendarPageModelTests` reports 0 issues
- [ ] The date title opens a month picker with marks for recorded and coming meetings, and `DateFieldCalendarTests` reports 0 issues
- [ ] The upcoming lists, reminders and automatic recording are the same as before, and `CalendarMeetingsTests` and a comparing test in `CalendarPageModelTests` report 0 issues
- [ ] Ticking a task writes to the note of its meeting and stays after a restart in a test with its own store
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names each new shared part or the phase record says why none changed
- [ ] `bash scripts/verify.sh 006` and `python3 scripts/drawing-check.py check 006` from the packet folder each print `RESULT: PASSED`, with a reviewer who did not build the page and the operator's answer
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
| Build | In Progress | Muse Ember max builds in branch `layout-006` since 2026-12-26 |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
