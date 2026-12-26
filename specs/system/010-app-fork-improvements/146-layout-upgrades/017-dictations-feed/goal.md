---
title: "Goal: Phase 17: Dictations feed"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "dictations feed goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/017-dictations-feed"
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
# Goal: Phase 17: Dictations feed

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A person reads every dictation in full, copies it from its row and turns the chosen one into better words or into a note.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawings `dictations-1` are the model. A difference stands only with a reason and its source |
| D2 | The sound of a dictation is kept on this Mac, by the operator's word "Keep the sound", for 7 days unless set otherwise |
| D3 | Kept sound is never synced, exported, shared, dragged out or given to a model |
| D4 | Private mode keeps no sound |
| D5 | Improve uses a model on this Mac unless the person chose a hosted one and said yes |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [ ] Every dictation shows its whole text in straight columns with Play and Copy, and `ActivityRowTests` and `ActivityKeyTests` report 0 issues
- [ ] Kept sound follows Off, 1, 7, 30 or 90 days, goes with its dictation and is absent in private mode, and `DictationAudioStoreTests` reports 0 issues
- [ ] Accept keeps the original text and Undo brings it back after a restart, and Into a note makes one meeting, in `ActivityActionTests` and `DictationStoreTests` with 0 issues
- [ ] Every function of the page of today still works and the activity and dictation suites report 0 issues
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names each new shared part or the phase record says why none changed
- [ ] `python3 scripts/drawing-check.py check 017` from the packet folder prints `RESULT: PASSED`, with a reviewer who did not build the page and the operator's answer
- [ ] `bash scripts/verify.sh 017` from the packet folder prints `RESULT: PASSED`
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
| Build | In Progress | Muse Ember max builds in branch `layout-017` since 2026-12-26 |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
