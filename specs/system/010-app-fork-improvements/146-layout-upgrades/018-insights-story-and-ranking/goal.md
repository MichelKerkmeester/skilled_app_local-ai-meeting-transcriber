---
title: "Goal: Tell how meeting time changed and rank who you meet with"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "insights story and ranking goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/018-insights-story-and-ranking"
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
# Goal: Tell how meeting time changed and rank who you meet with

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A person reads one sentence and one line about their meeting time and opens a ranking to see who, which folder and which template took it.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawings `insights-1`, `insights-2`, `insights-3` are the model. A difference stands only with a reason and its source |
| D2 | No figure needs a model or a network call |
| D3 | No name of a person or folder enters a saved or copied image or summary |
| D4 | Column counts per window width belong to phase 019 |
| D5 | Every card of today stays |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [ ] The page opens with a story of recorded time against the period before, its weekly chart and four figures, and `InsightsBklitChartTests` reports 0 issues
- [ ] The ranking card opens a page for people, folders and templates with their details, and `InsightsRankingTests` reports 0 issues
- [ ] Every card of today still drags, hides, shows, undoes and resets, and `InsightsCardLayoutTests` reports 0 issues
- [ ] A test finds no person or folder name in Save image, Copy image, Copy summary or a log
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names each new shared part or the phase record says why none changed
- [ ] `python3 scripts/drawing-check.py check 018` from the packet folder prints `RESULT: PASSED`, with a reviewer who did not build the page and the operator's answer
- [ ] `bash scripts/verify.sh 018` from the packet folder prints `RESULT: PASSED`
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
| Build | In Progress | Muse Ember max builds in branch `layout-018` since 2026-12-26 |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
