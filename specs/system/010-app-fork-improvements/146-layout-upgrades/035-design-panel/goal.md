---
title: "Goal: A design panel for shared values, words and every part"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "design panel goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/035-design-panel"
    last_updated_at: "2026-12-26T21:40:00Z"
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
# Goal: A design panel for shared values, words and every part

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A designer changes a shared colour, space, type size or word by eye in the running Debug app, saves it into the Swift source and sees every part with the same values.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | V1 to V7 stand in that order and each step is proven before the next starts. The stop after V3 does not apply |
| D2 | The panel lives in Debug builds only, in its own window from the View menu beside the Components screen, over the invented sample library and never over real meetings |
| D3 | A tried value comes from the file named by `TRANSCRIBER_TRY_TOKENS` at process start for pictures, and from the live store for the panel. Release builds return the written value and read no file |
| D4 | Save writes the one Swift source line of a named catalog entry or copy constant, refuses every other name, never commits and never edits a view. `tokens.json` stays the export and is regenerated after a save |
| D5 | The panel edits shared values only: catalog colours and steps, type roles and copy constants of phase 034. Free layout, one use of a token on one view and words with a value inside stay out |
| D6 | A designer finishes a saved change alone inside its range, after the export and check pass and the before and after picture is kept. Outside the range a review stays |
| D7 | One sample per manifest component stands in Debug beside its part file and feeds the preview, the Components screen and the picture. The Components screen shows every part searchable |
| D8 | V7 is a trial on its own branch under its stop rule. On a fail the branch goes and only the two font tie cuts stay. On a pass the moved set and the gallery app stand and pass the suites |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [ ] Step 0 stands: the catalog gaps, type roles, copy pages, sample gaps and font ties are inventoried on the build head, and each open question of `spec.md` names the step it gates with its answer quoted before that step starts
- [ ] A value in the try file changes the picture of `app.sh look <page> --try` with no build between, and without the file every picture equals the committed one
- [ ] The live panel moves ten tried tokens on three pages with focus and scroll kept, shows contrast warnings and resets every value
- [ ] Save writes one Swift line of a named entry, refuses an unknown name, shows the diff and saves back byte for byte, with the export run twice unchanged and check-design green or amber as the range decides
- [ ] Type sizes and weights and page words save the same way, with the 150 percent pictures and the relaunch proof in the record
- [ ] Every manifest component has its Debug sample, the Components screen finds and draws each one in its forced states and the panel opens beside it
- [ ] The V7 verdict stands on its measured numbers under the stop rule, with the branch gone on a fail or the module and gallery app passing the suites on a pass
- [ ] `DesignPanel`, `DesignTry`, `ComponentSamples`, `TokenCatalog` and `PerformanceBudgetTests` report 0 issues
- [ ] `python3 scripts/drawing-check.py check 035` from the packet folder prints `RESULT: PASSED`, with a reviewer who did not build the phase and the operator's answer
- [ ] `bash scripts/verify.sh 035` from the packet folder prints `RESULT: PASSED`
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
| Build | Pending | Starts when `verify.sh 034 build` passes |
| Xcode hold | On hold | All Xcode work comes at the very end, after Calendar. The operator said on 28 December 2026: "delay all xcode stuff til lvery end so it uses less ramn / cpu". Where 035 stopped: worktree `layout-035` at `6cc1f9c1d`, four packet files uncommitted (copy in `live/035/at-xcode-pause.patch`), conversation `ses_d44566b55ffeX7dLMjvU3XW4AA` of ds-2. Left: round 2c, final tests 2, perf 2, the freeRem baseline fault (35 raw sizes in component-samples and design-panel files). Nobody opens Xcode, runs xcodebuild or writes #Preview or sample files before its turn |

### Deviations and findings

| Item | Note |
|------|------|
| Counted on `892d967e6` | 113 manifest components, 21 sample rows on the Components screen, 7 preview files, 201 `static let` lines in `theme.swift`, no try store and no design panel (see `spec.md` Measured Behavior) |
| Xcode hold | On hold since 28 December 2026, after Calendar: "delay all xcode stuff til lvery end so it uses less ramn / cpu". 035 stopped at `layout-035` `6cc1f9c1d`, four packet files uncommitted in `live/035/at-xcode-pause.patch`, conversation of ds-2; left round 2c, final tests 2, perf 2 and the freeRem baseline fault of 35 raw sizes in component-samples and design-panel files |
<!-- /ANCHOR:log -->
