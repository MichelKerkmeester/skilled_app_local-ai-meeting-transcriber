---
title: "Goal: A front door, six recipes and one check for designers"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "designer quick steps goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/034-designer-quick-steps"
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
# Goal: A front door, six recipes and one check for designers

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A designer or her agent finds the place to change a token, a word, a card or a part from one start page, sees the result with one command and reads what is wrong in plain words.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | One start page stands at `app/design-system/START.md`, one screen, linked from the code skill, `app/AGENTS.md` and the design-system README |
| D2 | The code skill carries six recipes with the five heads Find, Change, Look, Check and Hand over. A designer's agent loads the skill, one recipe and the one component page or token table the recipe names |
| D3 | The router gains a design-change route in plain words, checked before the implementation route. The thirteen requests of `spec.md` find their recipe |
| D4 | `app.sh look <page>` draws the pictures of a page against the committed pictures and writes only to the cache. Nothing in the repository changes without `--keep` |
| D5 | `app.sh check-design` adds no rule. It runs the checks that stand, prints the lane of the change and turns each finding into a sentence |
| D6 | The words of a page stand in one `<page>-copy.swift` beside the page. Shared words stand in `common-copy.swift` where they mean the same in every place. The app stays English only and the ellipsis is `…` |
| D7 | No picture changes in this phase apart from the listed ellipsis sites. A test that asserts visible words reads the copy constant and is never weakened |
| D8 | A designer finishes alone in the green lane: copy files, component pages and token values inside their range, after look and check pass with a before and after picture kept. Outside the range a review stays |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [ ] The start page stands one screen long, is linked from the three places of D1 and resolves to real files
- [ ] The six recipes stand with five heads each, the router finds each of the thirteen requests of `spec.md` and the six contradictions of `spec.md` are resolved in their files
- [ ] `bash scripts/app.sh look dictionary` draws the dictionary pictures against the committed ones, writes its sheet to the cache and changes no repository file
- [ ] `bash scripts/app.sh check-design` prints the lane, five planted faults as five plain sentences and a non-zero exit, and passes untouched on the clean tree
- [ ] Every page of the inventory has its `<page>-copy.swift`, shared words stand in `common-copy.swift`, no copy enum stands outside a copy file in scope and no loose static visible literal stands outside the listed exemptions
- [ ] The picture compare shows 0 differing pixels outside the listed ellipsis sites, at 100 and 150 percent
- [ ] The `DesignSkillRouter` and `PageCopy` suites with `DesignSystemCatalogTests`, `DesignSystemConventionTests`, `DesignSystemManifestTests` and `PerformanceBudgetTests` report 0 issues, the new suites stand in the gate list and one shard, and `sk-code--skilled-transcriber/` names the recipes, the look and check commands and the copy rule with a changelog entry
- [ ] `python3 scripts/drawing-check.py check 034` from the packet folder prints `RESULT: PASSED`, with a reviewer who did not build the phase and the operator's answer
- [ ] `bash scripts/verify.sh 034` from the packet folder prints `RESULT: PASSED`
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
| Build | Pending | Starts when `verify.sh 033 build` passes |

### Deviations and findings

| Item | Note |
|------|------|
| Counted on `892d967e6` | 408 pictures (405 stable, 3 moving), 652 Swift files under `app/native/sources/native-app/`, 31 lines with a copy enum, 451 `Text("` lines, 197 `Button("` lines, 153 `.help("` lines and 294 `accessibilityLabel("` lines (see `spec.md` Measured Behavior) |
<!-- /ANCHOR:log -->
