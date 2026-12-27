---
title: "Goal: Drag the panels of the Templates page wider or narrower"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "templates resizable panels goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/016-templates-resizable-panels"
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
# Goal: Drag the panels of the Templates page wider or narrower

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A person pulls either edge, sees the two widths change and keeps them after a restart.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawings `templates-4` are the model. A difference stands only with a reason and its source |
| D2 | Both edges use the divider of packet 144. This phase builds no second one |
| D3 | The phase starts after 015 and after packet 144 has landed |
| D4 | A folded panel has no edge |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [ ] Blocks is 160 to 280 points wide, Example 240 to 560 and the editor never under 360, and `TemplatePanelWidthTests` reports 0 issues
- [ ] A pull changes only the two panels of that edge, shows both widths beside the pointer and keeps them after a restart, in `TemplatePanelWidthTests` with 0 issues
- [ ] A double click on an edge returns that panel to its standard width, in `TemplatePanelWidthTests` with 0 issues
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names each new shared part or the phase record says why none changed
- [ ] `python3 scripts/drawing-check.py check 016` from the packet folder prints `RESULT: PASSED`, with a reviewer who did not build the page and the operator's answer
- [ ] `bash scripts/verify.sh 016` from the packet folder prints `RESULT: PASSED`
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
| Build | Built and drawn | Lane runs build-1 and build-2 drew the panel pictures. Tests did not run on this commit under the code first rule |

### Deviations and findings

| Item | Note |
|------|------|
| Shared divider additions | The divider and store gained the Templates panel ids and a held plate offset option with today's look as default. The handover names them for the join with packet 144 |
| Tests and operator try | The full test runs once on the joined version. The pull try under a real pointer stays open for the operator |
<!-- /ANCHOR:log -->
