---
title: "Goal: Phase 8: Folders in one list"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "folders in one list goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/008-folders-in-one-list"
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
# Goal: Phase 8: Folders in one list

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A person opens folders where they stand and reads the folders and meetings of all of them in one list with the same columns, with the chosen meeting beside it. Meetings then has one set of views and nothing else is lost but the icon grid and browsing in columns.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawings `folders-1` are the model. A difference stands only with a reason and its source |
| D2 | Icons, List and Columns are removed, by the operator's word "Remove them" |
| D3 | The removal is the last step and its own commit |
| D4 | Only the icon grid and browsing in columns are lost |
| D5 | New drop targets and the closed hand belong to phase 009 |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [ ] Folders open in place with their meetings under them in the same columns, several at once, and `FolderBrowserTests` reports 0 issues
- [ ] `grep -rnw TranscriberBrowserColumns app/native/sources` finds nothing, and Meetings offers Desk, Cards and Timeline only
- [ ] A stored pick of Icons, List or Columns opens Desk and keeps its sort in a test with 0 issues
- [ ] Ticking a task in the preview saves it, and a refused save keeps the stored text and says so, in tests with 0 issues
- [ ] Moving a meeting into a folder and ordering folders by drag work before the old views go, and `FolderMenuTests` reports 0 issues
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names each new shared part or the phase record says why none changed
- [ ] `bash scripts/verify.sh 008` and `python3 scripts/drawing-check.py check 008` from the packet folder each print `RESULT: PASSED`, with a reviewer who did not build the page and the operator's answer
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
| Build | Pending | Starts when `verify.sh 030 build` pass |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
