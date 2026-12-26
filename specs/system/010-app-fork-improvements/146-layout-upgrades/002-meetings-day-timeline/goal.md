---
title: "Goal: Phase 2: meetings-day-timeline"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "meetings day timeline goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/002-meetings-day-timeline"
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
# Goal: Phase 2: meetings-day-timeline

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** The person sees today on a clock and pulls the strip to the height they want.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawings `meetings-1`, `meetings-2`, `meetings-3`, `meetings-5` are the model. A difference stands only with a reason and its source |
| D2 | The band stays and the person chooses its height. A low page draws one row and keeps the chosen height stored |
| D3 | The heights are two rows, one row and folded, with nothing between |
| D4 | A card never leaves its start time. A title gives way first |
| D5 | The Desk, Cards and Timeline views stay out of this phase |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [ ] Each meeting of today stands at its start on an hour axis with a bar of its true length, two lanes and a "+N" control reach every meeting, and `TodayBandCalendarTests` and `TodayBandPageTests` report 0 issues
- [ ] Pulling the lower edge snaps to two rows, one row or folded, and `meetings_today_rows` and the fold read the same after a restart in a test with its own store
- [ ] Join, Stop, capture mode, Command-T, the calendar notice and the finished list still work, and `TodayInterruptedCardTests`, `TranscriberListSelectionTests` and `MeetingsShortPageTests` report 0 issues
- [ ] The strip shows every control from 520 to 1920 points at 100, 150 and 200 percent in a width test with 0 issues
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names each new shared part or the phase record says why none changed
- [ ] `python3 scripts/drawing-check.py check 002` from the packet folder prints `RESULT: PASSED`, with a reviewer who did not build the page and the operator's answer
- [ ] `bash scripts/verify.sh 002` from the packet folder prints `RESULT: PASSED`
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
| Build | In Progress | Muse Ember max builds in branch `layout-002` since 2026-12-26 |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
