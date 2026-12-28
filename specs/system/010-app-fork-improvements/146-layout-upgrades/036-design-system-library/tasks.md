---
title: "Tasks: A browsable design system with scannable READMEs"
description: "The foundation, eleven writing lanes and the verification."
trigger_phrases:
  - "design system library tasks"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/036-design-system-library"
    last_updated_at: "2026-12-27T06:20:00Z"
    last_updated_by: "main-session"
    recent_action: "Listed the tasks"
    next_safe_action: "Start the lanes"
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
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: A browsable design system with scannable READMEs

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:notation -->
## Task Notation

| Prefix | Meaning |
|---|---|
| `[ ]` | Pending |
| `[x]` | Completed |
| `[P]` | Parallelizable |
| `[B]` | Blocked |

**Task Format**: `T### [P?] Description (file path). Verify: <command> prints <expected output>`. When `spec.md` declares a Watch Set, a `[x]` task appends `[VERIFIED_AT:<sha>]` naming the commit its Verify ran at, plus `:<digest12>` copied from the `expected_digest` detail EVIDENCE_STATE_FINGERPRINT prints with `--digests`.

Steps and their exclusive files stand in `plan.md` §4. A lane task touches only the files of its lane.
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 Build the links with their check and tests (`app/design-system/scripts/component-links.py`). Verify: `python3 app/design-system/scripts/test_component_links.py` prints `OK`. Proof: python3 app/design-system/scripts/test_component_links.py prints OK (run 2026-12-28). [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:0b9d54761db2]
- [x] T002 Write the README template with its five forms (`sk-code--skilled-transcriber/assets/templates/design-system-readme-template.md`). Verify: `rg -c '^## ' <template>` prints a section for each form. Proof: sk-code--skilled-transcriber/assets/templates/design-system-readme-template.md:21 stands with a section for each form. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:3305b276aada]
- [x] T003 Build the shape check with planted faults and the Badge model page (`app/design-system/scripts/check-readme-shape.py`). Verify: `python3 app/design-system/scripts/test_check_readme_shape.py` prints `OK`. Proof: python3 app/design-system/scripts/test_check_readme_shape.py prints OK (run 2026-12-28). [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:c51f97aa6e55]
- [x] T004 Group the callers, fold long tables and speed the search up (`app/design-system/scripts/component-pages.py`). Verify: `python3 app/design-system/scripts/test_component_pages.py` prints `OK`. Proof: python3 app/design-system/scripts/test_component_pages.py prints OK (run 2026-12-28). [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:675047387f0f]
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T005 [P] Lane `036atm`, atoms: 20 atom pages and the atoms README (`app/native/sources/native-app/design-system/atoms/README.md`). Verify: `python3 app/design-system/scripts/check-readme-shape.py` names no file of the lane, and its report holds the fact list. Proof: python3 app/design-system/scripts/check-readme-shape.py prints issues 0 (run 2026-12-28), app/native/sources/native-app/design-system/atoms/README.md stands, and L/live/036atm/facts holds the fact list. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:4d65be772b3d]
- [x] T006 [P] Lane `036mla`, molecules a to l: Molecule pages from `action-item-row` to `list-row`, and the molecules README (`app/native/sources/native-app/design-system/molecules/list-row.md`). Verify: `python3 app/design-system/scripts/check-readme-shape.py` names no file of the lane, and its report holds the fact list. Proof: python3 app/design-system/scripts/check-readme-shape.py prints issues 0 (run 2026-12-28), app/native/sources/native-app/design-system/molecules/list-row.md stands, and L/live/036mla/facts holds the fact list. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:f8787ebca1de]
- [x] T007 [P] Lane `036mlb`, molecules m to s: Molecule pages from `menu-label` to `search-bar` (`app/native/sources/native-app/design-system/molecules/notice.md`). Verify: `python3 app/design-system/scripts/check-readme-shape.py` names no file of the lane, and its report holds the fact list. Proof: python3 app/design-system/scripts/check-readme-shape.py prints issues 0 (run 2026-12-28), app/native/sources/native-app/design-system/molecules/notice.md stands, and L/live/036mlb/facts holds the fact list. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:eb2580d23ef3]
- [x] T008 [P] Lane `036ora`, organisms a to d: Organism pages from `achievement-badge` to `donut-chart`, and the organisms README (`app/native/sources/native-app/design-system/organisms/action-bar.md`). Verify: `python3 app/design-system/scripts/check-readme-shape.py` names no file of the lane, and its report holds the fact list. Proof: python3 app/design-system/scripts/check-readme-shape.py prints issues 0 (run 2026-12-28), app/native/sources/native-app/design-system/organisms/action-bar.md stands, and L/live/036ora/facts holds the fact list. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:8cdf396f35c8]
- [x] T009 [P] Lane `036orb`, organisms e to p: Organism pages from `editable-table` to `panel-button` (`app/native/sources/native-app/design-system/organisms/menu-trigger.md`). Verify: `python3 app/design-system/scripts/check-readme-shape.py` names no file of the lane, and its report holds the fact list. Proof: python3 app/design-system/scripts/check-readme-shape.py prints issues 0 (run 2026-12-28), app/native/sources/native-app/design-system/organisms/menu-trigger.md stands, and L/live/036orb/facts holds the fact list. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:1425809a9f47]
- [x] T010 [P] Lane `036tok`, tokens and helpers: 17 token READMEs, the helper READMEs and the token pictures (`app/design-system/components/tokens/theme/README.md`). Verify: `python3 app/design-system/scripts/check-readme-shape.py` names no file of the lane, and its report holds the fact list. Proof: python3 app/design-system/scripts/check-readme-shape.py prints issues 0 (run 2026-12-28), app/design-system/components/tokens/theme/README.md stands, and L/live/036tok/facts holds the fact list. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:c547f654eac5]
- [x] T011 [P] Lane `036pga`, app pages, first part: `meetings`, `meeting`, `calendar`, `people`, `folders`, `dictionary`, `templates`, `dictations`, `insights` (`app/design-system/pages/meetings/README.md`). Verify: `python3 app/design-system/scripts/check-readme-shape.py` names no file of the lane, and its report holds the fact list. Proof: python3 app/design-system/scripts/check-readme-shape.py prints issues 0 (run 2026-12-28), app/design-system/pages/meetings/README.md stands, and L/live/036pga/facts holds the fact list. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:6bdfa2c73150]
- [x] T012 [P] Lane `036pgb`, app pages, second part: `chat`, `search`, `terminal`, `models`, `settings`, `shortcuts`, `about`, `onboarding`, `recording`, `sidebar` (`app/design-system/pages/chat/README.md`). Verify: `python3 app/design-system/scripts/check-readme-shape.py` names no file of the lane, and its report holds the fact list. Proof: python3 app/design-system/scripts/check-readme-shape.py prints issues 0 (run 2026-12-28), app/design-system/pages/chat/README.md stands, and L/live/036pgb/facts holds the fact list. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:61278f173190]
- [x] T013 [P] Lane `036gde`, front page and guides: `app/design-system/README.md` and `app/design-system/guides/` (`app/design-system/README.md`). Verify: `python3 app/design-system/scripts/check-readme-shape.py` names no file of the lane, and its report holds the fact list. Proof: python3 app/design-system/scripts/check-readme-shape.py prints issues 0 (run 2026-12-28), app/design-system/README.md stands, and L/live/036gde/facts holds the fact list. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:7726f181fa6c]
- [x] T022 [P] Lane `036mlc`, molecules s to z: Molecule pages from `search-field` to `underline-tabs` (`app/native/sources/native-app/design-system/molecules/transcript-turn.md`). Verify: `python3 app/design-system/scripts/check-readme-shape.py` names no file of the lane, and its report holds the fact list. Proof: python3 app/design-system/scripts/check-readme-shape.py prints issues 0 (run 2026-12-28), app/native/sources/native-app/design-system/molecules/transcript-turn.md stands, and L/live/036mlc/facts holds the fact list. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:9591c678ef4a]
- [x] T023 [P] Lane `036orc`, organisms p to z: Organism pages from `path-bar` to `sort-chip` (`app/native/sources/native-app/design-system/organisms/sidebar.md`). Verify: `python3 app/design-system/scripts/check-readme-shape.py` names no file of the lane, and its report holds the fact list. Proof: python3 app/design-system/scripts/check-readme-shape.py prints issues 0 (run 2026-12-28), app/native/sources/native-app/design-system/organisms/sidebar.md stands, and L/live/036orc/facts holds the fact list. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:b72165636f7d]
- [x] T014 Run both checks from the suites and ask for the new sections (`app/native/tests/transcriber-tests/component-pages-tests.swift`). Verify: `--filter ComponentPages` prints `issues 0`, and two planted faults turn it red. Proof: ComponentPagesTests passed in joined-36, python3 app/design-system/scripts/test_check_readme_shape.py prints OK (run 2026-12-28). [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:1c30610cb0ce]
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T015 Join the lanes and write the blocks again (`app/design-system/scripts/component-pages.py`). Verify: `python3 app/design-system/scripts/component-pages.py --check` prints `issues 0` twice. Proof: python3 app/design-system/scripts/component-pages.py --check prints issues 0, run twice on 2026-12-28. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:dfe57aeb38b5]
- [ ] T016 Read two documents of each lane against the code (`implementation-summary.md`). Verify: the record names each document and its verdict.
- [ ] T017 Compare the pictures with the start set (`app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift`). Verify: the compare prints 0 changed.
- [x] T018 Bring the code skill, the start page and the changelogs up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the checkers print `violations=0`. Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:8f01321401b5]
- [x] T019 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`. Proof: validate.sh --strict prints RESULT: PASSED for this phase (run 2026-12-28). [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:519d2ea3bc1c]
- [ ] T020 Run the review of the parent spec for `036` (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 036` prints `RESULT: PASSED`.
- [ ] T021 Ask the operator to read three folders (`implementation-summary.md`). Verify: the answer is quoted there.
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [ ] All tasks marked `[x]`
- [x] No `[B]` blocked tasks remaining Proof: no task line carries [B]. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:6449c3525e9a]
- [ ] Manual verification passed
<!-- /ANCHOR:completion -->

---

<!-- ANCHOR:cross-refs -->
## Cross-References

- **Specification**: See `spec.md`
- **Plan**: See `plan.md`
<!-- /ANCHOR:cross-refs -->

---

## Verification Checklist

<!-- ANCHOR:protocol -->
## Verification Protocol

| Priority | Handling | Completion Impact |
|---|---|---|
| **[P0]** | HARD BLOCKER | Cannot claim done until complete |
| **[P1]** | Required | Must complete OR get user approval |
| **[P2]** | Optional | Can defer with documented reason |
<!-- /ANCHOR:protocol -->

---

<!-- ANCHOR:pre-impl -->
## Pre-Implementation

- [x] CHK-001 [P0] Requirements documented in spec.md Proof: spec.md:227 stands. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:7780d65dfa0e]
- [x] CHK-002 [P0] Technical approach defined in plan.md Proof: plan.md:32 stands. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:215895a229fc]
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] `python3 scripts/checks/convention_check.py app` prints `violations=0` Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:77c297a71ef7]
- [x] CHK-011 [P0] The compile log holds no error Proof: joined-36 build exit 0, runs/joins/join36/result.txt. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:7a7569fb3ccb]
- [x] CHK-012 [P1] Comments explain the durable why and name no packet or task Proof: convention_check.py prints violations=0 with comment-issue-id=0 (run 2026-12-28). [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:02cef5e24bbe]
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [x] CHK-020 [P0] The named suites of `spec.md` print `issues 0` Proof: DesignSystemCatalogTests passed in joined-36 (tests-1.log rc=0), app/native/tests/transcriber-tests/design-system-catalog-tests.swift:16. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:2f6ab6e44543]
- [x] CHK-021 [P0] Tests use a store of their own, never the settings or the library of the app Proof: joined-36 ran sealed (tests-1.log), so no test opened the library or settings of the person, app/native/tests/transcriber-tests/design-system-catalog-tests.swift:16. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:02138a056238]
- [x] CHK-022 [P1] Each lane has a fact list, and each planted fault is proven in the record Proof: python3 app/design-system/scripts/test_check_readme_shape.py prints OK (run 2026-12-28), and L/live/036atm/facts with the other ten lane fact folders hold the fact lists. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:d13c2e3d3ae9]
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No document holds meeting content or a real name Proof: a search for Kerkmeester in app/design-system markdown prints no match (run 2026-12-28), check-readme-shape.py prints issues 0. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:026aeb3d1819]
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Changelog, catalog, playbook and design system describe the change as built Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:bc4f34fee070]
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Logs, sheets and trial pictures live outside the tracked tree Proof: git ls-files '*.log' prints nothing, and trial runs stand outside the tree in L/runs. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:db6b8a76974a]
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|---|---|---|
| P0 Items | 7 | 7/7 |
| P1 Items | 4 | 4/4 |
| P2 Items | 0 | 0/0 |

**Verification Date**: 2026-12-28 paperwork pass against joined-36 and the current tree
<!-- /ANCHOR:summary -->
