---
title: "Goal: Calendar week and month with a detail pane"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "calendar week and month goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/007-calendar-week-and-month"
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
# Goal: Calendar week and month with a detail pane

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A person sees a week or a month of meetings, picks one and reads or acts on it in a pane beside the grid.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawings `today-2`, `today-3` are the model. A difference stands only with a reason and its source |
| D2 | Weeks start on the day the Mac calendar says |
| D3 | No event is created, edited or dragged, and there is no year view |
| D4 | A long name is cut and never rewritten |
| D5 | The data is the merged data of phase 006 |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [ ] The week view shows seven day columns with each meeting at its time, today circled and the now line in today, and `CalendarPageModelTests` reports 0 issues
- [ ] The month view shows at most three meetings per day and "N more", in `CalendarPageModelTests` with 0 issues
- [ ] The pane beside the grid shows the chosen meeting or day with "Open meeting", "Play" or "Join" and holds the merged data of phase 006, and `CalendarMeetingsTests` reports 0 issues
- [ ] D, W, M, T, the arrows, Return and Command T do what the page says in key tests with 0 issues, and `DateFieldCalendarTests` reports 0 issues
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names each new shared part or the phase record says why none changed
- [ ] `python3 scripts/drawing-check.py check 007` from the packet folder prints `RESULT: PASSED`, with a reviewer who did not build the page and the operator's answer
- [ ] `bash scripts/verify.sh 007` from the packet folder prints `RESULT: PASSED`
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
| Build | Pending | Starts when `verify.sh 006 build` pass |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
