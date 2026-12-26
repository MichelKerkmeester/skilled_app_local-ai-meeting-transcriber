---
title: "Goal: Show people in one table with a card, a timeline and their voice"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "people table and panel goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/011-people-table-and-panel"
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
# Goal: Show people in one table with a card, a timeline and their voice

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A person scans the table, opens one row and sees who this is, how often you met, what is open and what their voice sounds like.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawings `people-1`, `people-2`, `people-5` are the model. A difference stands only with a reason and its source |
| D2 | Typed personal details belong to phase 012 |
| D3 | The page lists the same people as today |
| D4 | Pulling the panel to another width belongs to packet 144 |
| D5 | No model writes a line in the panel |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [ ] The table shows Name, Email, Source, Contact, Meetings, Last met and Voice, and each heading sorts, and `PeopleTableTests` reports 0 issues
- [ ] A click or Return opens the panel with Card, Timeline and Voice, and Escape closes it, and `PersonPanelTests` reports 0 issues
- [ ] The contact bar and the talk time count the last 30 days without deleted meetings, and `PersonPanelFactsTests` reports 0 issues
- [ ] Every action of the page of today still exists in a test that compares the actions before and after, and `PeopleViewModelTests` reports 0 issues
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names each new shared part or the phase record says why none changed
- [ ] `python3 scripts/drawing-check.py check 011` from the packet folder prints `RESULT: PASSED`, with a reviewer who did not build the page and the operator's answer
- [ ] `bash scripts/verify.sh 011` from the packet folder prints `RESULT: PASSED`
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
| Build | In Progress | Muse Ember max builds in branch `layout-011` since 2026-12-26 |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
