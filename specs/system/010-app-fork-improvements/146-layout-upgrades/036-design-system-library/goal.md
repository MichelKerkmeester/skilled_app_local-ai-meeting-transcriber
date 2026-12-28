---
title: "Goal: A browsable design system with scannable READMEs"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "design system library goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/036-design-system-library"
    last_updated_at: "2026-12-27T06:20:00Z"
    last_updated_by: "main-session"
    recent_action: "Authored the durable directive"
    next_safe_action: "Start the eleven writing lanes"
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
# Goal: A browsable design system with scannable READMEs

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A designer opens one folder, sees README, picture and code of a part or a page together, and finds one fact in a few seconds.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | README and picture of a part stand in `app/design-system/` as real files. The places beside the code link to them, and only Swift code is a link there |
| D2 | No Swift source moves. A real Markdown file may stand in the folder when no source has that text |
| D3 | App pages stand in `app/design-system/pages/`, system rules in `app/design-system/guides/`, and the front README stays short |
| D4 | One template in the code skill gives the form. `check-readme-shape.py` holds its limits |
| D5 | Shorter never means less: every fact gets a place or a stated reason |
| D6 | DeepSeek v1214 flash at high effort writes every lane. The main session joins, one reviewer who did not build judges |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [x] `component-links.py` prints `issues 0` with atoms, molecules, organisms, tokens and 19 app pages in place Proof: DesignSystemCatalogTests passed in joined-36 (tests-1.log rc=0), app/native/tests/transcriber-tests/design-system-catalog-tests.swift:16.
- [x] `check-readme-shape.py` prints `issues 0` for every part, token, helper, page, layer and guide Proof: DesignSystemCatalogTests passed in joined-36 (tests-1.log rc=0), app/native/tests/transcriber-tests/design-system-catalog-tests.swift:16.
- [x] Each lane report gives every old fact a place or a reason, and samples read against the code are true Proof: the eleven lane fact folders under L/live hold the fact lists, check-readme-shape.py prints issues 0 (run 2026-12-28).
- [x] `ComponentPages`, `DesignSystemCatalogTests` and `DesignSystemManifestTests` report 0 issues and fail on a planted long paragraph and a broken link Proof: ComponentPagesTests passed in joined-36, python3 app/design-system/scripts/test_check_readme_shape.py prints OK (run 2026-12-28).
- [x] The code skill, the start page and the changelogs name the folders, the template and the commands Proof: bash L/check.sh . 6 prints no FAIL and violations=0 (run 2026-12-28), sk-code--skilled-transcriber/references/swiftui/design-system-folder.md:22 stands.
- [ ] `python3 scripts/drawing-check.py check 036` from the parent folder prints `RESULT: PASSED`, with a reviewer who did not build the phase and the answer of the operator
- [ ] `bash scripts/verify.sh 036` from the parent folder prints `RESULT: PASSED`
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
| Foundation | Done | Links, template, shape check, model page and faster page check stand with their tests |
| Lanes | In Progress | Eleven lanes on DeepSeek flash high, orders in the lane folder |

### Deviations and findings

| Item | Note |
|------|------|
| Phase 033 | Its REQ-005 asked that the browsable folder is gone. The operator wants it back on 2026-12-27, so links stand there now and the old copies stay gone |
| Amendment of D1 | 2026-12-27. GitHub showed none of the linked pictures, so the operator asked for the originals in the design system folder and links in the source places |
| Handover | The operator asked for no session handover until this phase is planned, specced and started |
<!-- /ANCHOR:log -->
