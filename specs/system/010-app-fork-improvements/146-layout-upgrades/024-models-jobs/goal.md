---
title: "Goal: Models arranged by the four jobs they do"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "models jobs goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/024-models-jobs"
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
# Goal: Models arranged by the four jobs they do

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A person sees which model does each of four jobs and changes one job without changing another.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawings `models-1` are the model. A difference stands only with a reason and its source |
| D2 | Speed comes from runs on this Mac and accuracy from a named public source. Nothing is estimated |
| D3 | The app starts no test run to fill in a speed |
| D4 | The default models stay as they are |
| D5 | Comparing two models belongs to phase 025 |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [x] Four job cards show their model, and Use changes one job and no other stored key, and the `ModelsJobs` suite reports 0 issues Proof: ModelsJobsTests passed in joined-36 (tests-82.log rc=0), app/native/tests/transcriber-tests/models-jobs-tests.swift:16.
- [x] A speed shows only after 5 runs with 2 minutes of audio together, and the `ModelScores` suite reports 0 issues Proof: ModelScoresTests passed in joined-36 (tests-79.log rc=0), app/native/tests/transcriber-tests/model-scores-tests.swift:14.
- [x] Every accuracy figure has its source, address, test set and date, and a model without one shows no number, in `ModelScores` with 0 issues Proof: ModelScoresTests passed in joined-36 (tests-79.log rc=0), app/native/tests/transcriber-tests/model-scores-tests.swift:14.
- [x] Every model, variant and action of the page of today can still be reached, in a comparing test with 0 issues Proof: ModelsJobsTests passed in joined-36 (tests-82.log rc=0), app/native/tests/transcriber-tests/models-jobs-tests.swift:16.
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names each new shared part or the phase record says why none changed
- [ ] `python3 scripts/drawing-check.py check 024` from the packet folder prints `RESULT: PASSED`, with a reviewer who did not build the page and the operator's answer
- [ ] `bash scripts/verify.sh 024` from the packet folder prints `RESULT: PASSED`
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
| Build | Pending | Starts when `verify.sh 023 build` pass |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
