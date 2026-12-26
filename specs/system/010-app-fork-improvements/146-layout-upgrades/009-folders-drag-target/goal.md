---
title: "Goal: Phase 9: Folders drag target"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "folders drag target goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/009-folders-drag-target"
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
# Goal: Phase 9: Folders drag target

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A person who drags sees what is held, where it goes and what will happen, and the pointer is a closed hand until the drag ends.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawings `folders-2` are the model. A difference stands only with a reason and its source |
| D2 | A drop stores exactly what it stores today |
| D3 | A folder dragged on a sibling sets the order and never moves inside it |
| D4 | One item is dragged at a time |
| D5 | The system drag is tried first. A drag of the page's own comes only when the closed hand does not hold |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [ ] During a drag the source row is dim, a plate follows the pointer and exactly one target or one refusal shows, and `FolderBrowserTests` and `FolderMenuTests` report 0 issues
- [ ] The pointer is a closed hand until the drag ends, `DragHandCursorTests` reports 0 issues and the operator has seen it in the installed app
- [ ] Escape cancels a drag and stores nothing, and undo works after a drop, in a test with its own store and 0 issues
- [ ] Move to folder, Move up and Move down give the same result without a pointer and are announced, in tests with 0 issues
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names each new shared part or the phase record says why none changed
- [ ] `python3 scripts/drawing-check.py check 009` from the packet folder prints `RESULT: PASSED`, with a reviewer who did not build the page and the operator's answer
- [ ] `bash scripts/verify.sh 009` from the packet folder prints `RESULT: PASSED`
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
| Build | Pending | Starts when `verify.sh 008 build` pass |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
