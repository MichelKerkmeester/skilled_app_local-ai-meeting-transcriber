---
title: "Goal: Edit a template as blocks beside a live example"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "templates block editor goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/015-templates-block-editor"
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
# Goal: Edit a template as blocks beside a live example

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A person builds a template from blocks, sees each block level with what it writes and can always switch to the stored text.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawings `templates-1`, `templates-2`, `templates-3` are the model. A difference stands only with a reason and its source |
| D2 | The stored text of a template stays the truth. Blocks are a view of it |
| D3 | Opening a template or switching between Blocks and Text never marks it as changed |
| D4 | No model runs to draw the example |
| D5 | Pulling the panels belongs to phase 016 |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [ ] Lead and blocks joined give the stored text byte for byte for every starter template, and `TemplateBlockDocumentTests` reports 0 issues
- [ ] Adding, editing, moving or removing a block changes only the bytes of that block, in `TemplateBlockDocumentTests` with 0 issues
- [ ] Blocks, editor and Example stand beside each other, a block can be dragged in and the example follows the typing, and `TemplateBlockEditorTests` reports 0 issues
- [ ] Text mode, duplicate, delete, import, export and the question on leaving work as today, and `MeetingTemplatesPageTests` reports 0 issues
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names each new shared part or the phase record says why none changed
- [ ] `python3 scripts/drawing-check.py check 015` from the packet folder prints `RESULT: PASSED`, with a reviewer who did not build the page and the operator's answer
- [ ] `bash scripts/verify.sh 015` from the packet folder prints `RESULT: PASSED`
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
| Build | In Progress | Muse Ember max builds in branch `layout-015` since 2026-12-26 |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
