---
title: "Goal: Phase 30: meetings-desk-and-cards"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "meetings desk and cards goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/030-meetings-desk-and-cards"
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
# Goal: Phase 30: meetings-desk-and-cards

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** The person reads a meeting and ticks its tasks beside the list, or finds it by content in a grid.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawings `meetings-1`, `meetings-4` are the model. A difference stands only with a reason and its source |
| D2 | Desk is the view of a place without a pick |
| D3 | Icons, List and Columns stay behind "Views" until the last step of phase 008 |
| D4 | A ticked task is saved only when the stored text is still the text that was read |
| D5 | Folders and Timeline belong to phases 008 and 003 |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [ ] Desk and Cards are picked per place and kept after a restart, and `FolderBrowserTests` reports 0 issues Superseded by 037-meetings-one-view.
- [ ] Desk shows the chosen meeting beside the list with summary, decisions and action items, in behaviour tests with 0 issues Superseded by 037-meetings-one-view.
- [ ] Ticking a task saves it and the counts on row and card follow, and a refused save says so, in tests with their own store and 0 issues Superseded by 037-meetings-one-view.
- [x] Search, filter, menus and every function of the present views work, and `MeetingsShortPageTests` and `TranscriberActionPanelTests` report 0 issues Proof: MeetingsShortPageTests passed in joined-36 (tests-55.log rc=0), app/native/tests/transcriber-tests/meetings-list-layout-tests.swift:1394; TranscriberActionPanelTests passed in joined-36 (tests-65.log rc=0), app/native/tests/transcriber-tests/meetings-list-layout-tests.swift:427.
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names each new shared part or the phase record says why none changed
- [ ] `python3 scripts/drawing-check.py check 030` from the packet folder prints `RESULT: PASSED`, with a reviewer who did not build the page and the operator's answer Superseded by 037-meetings-one-view.
- [ ] `bash scripts/verify.sh 030` from the packet folder prints `RESULT: PASSED`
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
| Build | Pending | Starts when `verify.sh 002 build` pass |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
