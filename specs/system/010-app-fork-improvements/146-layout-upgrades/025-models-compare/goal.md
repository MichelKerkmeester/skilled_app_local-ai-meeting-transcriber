---
title: "Goal: Compare two models on one minute of your own recording"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "models compare goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/025-models-compare"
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
# Goal: Compare two models on one minute of your own recording

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A person hears one minute of their own recording, reads it from two models and picks one, with nothing stored and nothing sent.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawings `models-2` are the model. A difference stands only with a reason and its source |
| D2 | A comparison is a trial. Nothing is saved and nothing is sent |
| D3 | Both models run on this Mac, one after the other |
| D4 | The app never says which text is right |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [x] A test compares library, config and temporary folder before and after a comparison and finds no change Proof: ModelsCompareTests passed in joined-36 (tests-80.log rc=0), app/native/tests/transcriber-tests/models-compare-tests.swift:16.
- [x] No comparison starts during a recording, import or model change, and starting a meeting or dictation cancels it, in the `ModelsCompare` suite with 0 issues Proof: ModelsCompareTests passed in joined-36 (tests-80.log rc=0), app/native/tests/transcriber-tests/models-compare-tests.swift:16.
- [x] Words that differ are marked in both columns by underline and plate, in `ModelsCompare` with 0 issues Proof: ModelsCompareTests passed in joined-36 (tests-80.log rc=0), app/native/tests/transcriber-tests/models-compare-tests.swift:16.
- [x] "Use for meetings" sets the final model of Meetings only, in `ModelsCompare` with 0 issues Proof: ModelsCompareTests passed in joined-36 (tests-80.log rc=0), app/native/tests/transcriber-tests/models-compare-tests.swift:16.
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names each new shared part or the phase record says why none changed
- [ ] `python3 scripts/drawing-check.py check 025` from the packet folder prints `RESULT: PASSED`, with a reviewer who did not build the page and the operator's answer
- [ ] `bash scripts/verify.sh 025` from the packet folder prints `RESULT: PASSED`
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
| Build | Pending | Starts when `verify.sh 024 build` pass |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
