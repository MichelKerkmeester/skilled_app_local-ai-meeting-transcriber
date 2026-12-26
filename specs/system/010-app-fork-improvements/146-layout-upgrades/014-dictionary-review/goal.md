---
title: "Goal: Review one suggested word at a time with its sound and fix every match"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "dictionary review goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/014-dictionary-review"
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
# Goal: Review one suggested word at a time with its sound and fix every match

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A person hears the place, decides in one step and the app fixes the saved transcripts they agree to.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawings `dictionary-2` are the model. A difference stands only with a reason and its source |
| D2 | No model guesses a correction or a category |
| D3 | Transcripts are changed only after the person ticks the box, each with a copy first |
| D4 | Summaries, notes and dictation history are not rewritten |
| D5 | Near matches start off |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [ ] A suggestion shows its sentence, its sound and the field "Should be", and Add word, Not a mistake and Later work, and `DictionaryReviewViewTests` reports 0 issues
- [ ] The fix replaces whole words only, skips a changed or recording meeting, says how many it changed and can be undone, and `DictionaryReviewTests` reports 0 issues
- [ ] "Suggest near matches" is off at first and never changes text, and `DictionarySuggestionConfigTests` reports 0 issues
- [ ] A test with marker words finds no sentence in the config or a log
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names each new shared part or the phase record says why none changed
- [ ] `python3 scripts/drawing-check.py check 014` from the packet folder prints `RESULT: PASSED`, with a reviewer who did not build the page and the operator's answer
- [ ] `bash scripts/verify.sh 014` from the packet folder prints `RESULT: PASSED`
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
| Build | Built and drawn under Code First | Lane runs r1 and r2 on layout-014 printed RESULT BUILT AND DRAWN, NO TESTS at issues 0. The suites of the changed files are written and compiled and did not run. The joined run proves them |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
