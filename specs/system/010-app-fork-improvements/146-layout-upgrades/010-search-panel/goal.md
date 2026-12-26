---
title: "Goal: Phase 10: Search panel"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "search panel goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/010-search-panel"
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
# Goal: Phase 10: Search panel

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A person reads results in one column of titles with counts and dates in their own columns, and finds the last searches and meetings without typing.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawings `search-1`, `search-2` are the model. A difference stands only with a reason and its source |
| D2 | The search index and its ranking stay as they are |
| D3 | Recent searches and meetings stay on this Mac, are written to no log and hold no meeting title |
| D4 | Private mode records and shows nothing recent |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [ ] Titles, match counts and dates stand in straight columns, and `GlobalSearchRowTests` reports 0 issues
- [ ] An empty field shows up to three last searches and four last opened meetings, and `GlobalSearchPresentationTests` and `GlobalSearchRecentsTests` report 0 issues
- [ ] One entry or a whole list can be cleared and a deleted meeting leaves the list, in `GlobalSearchRecentsTests` with 0 issues
- [ ] Every function of the panel of today works and the global search suites report 0 issues
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names each new shared part or the phase record says why none changed
- [ ] `python3 scripts/drawing-check.py check 010` from the packet folder prints `RESULT: PASSED`, with a reviewer who did not build the page and the operator's answer
- [ ] `bash scripts/verify.sh 010` from the packet folder prints `RESULT: PASSED`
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
| Build | In Progress | Muse Ember max builds in branch `layout-010` since 2026-12-26 |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
