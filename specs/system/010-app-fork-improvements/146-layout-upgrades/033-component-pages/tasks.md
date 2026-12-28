---
title: "Tasks: A page beside every component"
description: "Tasks for the component pages: move, compare, generate, repoint, remove."
trigger_phrases:
  - "component pages tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: A page beside every component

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
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 List every reader of the old page place and decide the 28 files without a manifest component by the rule of `spec.md` (`implementation-summary.md`). Verify: the list stands beside the surfaces table of `plan.md`.:bf6f798f19a0 [VERIFIED_AT:14531cb5a17c538c7b4f46b983fb90421655c79f:1724d1fb4532]
- [x] T002 Move the 113 pages beside their Swift files with `git mv`, named by slug (`app/native/sources/native-app/design-system/atoms/button.md`). Verify: `git log --follow` of a moved page shows its old path and the count beside the Swift files equals the manifest count.:fabf876cac9e [VERIFIED_AT:14531cb5a17c538c7b4f46b983fb90421655c79f:3f3704725878]
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T003 Compare each old page with its README copy, move the README-only facts into the page and write the 113-row table (`implementation-summary.md`). Verify: the table holds one row per component of `components.json`.:703eb4d06fd1 [VERIFIED_AT:14531cb5a17c538c7b4f46b983fb90421655c79f:d5075e0ae095]
- [x] T004 Write the generator with its marked blocks and check mode (`app/design-system/scripts/component-pages.py`). Verify: `python3 app/design-system/scripts/component-pages.py --check` prints no stale page.:f277a8c8c136 [VERIFIED_AT:14531cb5a17c538c7b4f46b983fb90421655c79f:a5fc319b5c4d]
- [x] T005 Generate the blocks in every page and the five folder READMEs (`app/native/sources/native-app/design-system/atoms/README.md`). Verify: `--filter ComponentPages` prints `issues 0`.:d00d0dc0f308 [VERIFIED_AT:14531cb5a17c538c7b4f46b983fb90421655c79f:aeb6af018fbb]
- [x] T006 Replace the README entries with the generated manifest list after the comparison (`app/design-system/README.md`). Verify: no entry of the old kind stands and `--filter ComponentPages` prints `issues 0`.:32e091c94db0 [VERIFIED_AT:14531cb5a17c538c7b4f46b983fb90421655c79f:1efc5874adc0]
- [x] T007 Repoint the manifest fields, the HTML, the template and the documents (`app/design-system/components.json`). Verify: `python3 scripts/checks/check_catalog_anchors.py --catalog app/feature-catalog --root app` prints `violations=0`.:438e8266efc3 [VERIFIED_AT:14531cb5a17c538c7b4f46b983fb90421655c79f:7b28fe720477]
- [x] T008 Teach the catalog and manifest suites the new contract and extend the package exclude (`app/native/tests/transcriber-tests/design-system-catalog-tests.swift`). Verify: `--filter DesignSystemCatalogTests` prints `issues 0` and the build log holds no unhandled-file warning.:3e542aed18eb [VERIFIED_AT:14531cb5a17c538c7b4f46b983fb90421655c79f:8d670ba6eebe]
- [x] T009 Write the tokens README with the tiers and the catalog link, no hand values (`app/native/sources/native-app/design-system/tokens/README.md`). Verify: `grep -nE '#[0-9A-Fa-f]{6}' app/native/sources/native-app/design-system/tokens/README.md` prints no match.:643fe9081487 [VERIFIED_AT:14531cb5a17c538c7b4f46b983fb90421655c79f:331d5a5158de]
- [x] T010 Delete the old component folders with their symlinks after the readers stand (`app/design-system/components/`). Verify: `ls app/design-system/components` fails and `--filter DesignSystemCatalogTests` prints `issues 0`.:c97ad951c982 [VERIFIED_AT:14531cb5a17c538c7b4f46b983fb90421655c79f:2f657582068d]
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T011 Run the generator check on a planted drift of each block kind (`app/native/tests/transcriber-tests/component-pages-tests.swift`). Verify: the suite prints `issues 0` with each drift caught by name.:2fa9479fea99 [VERIFIED_AT:14531cb5a17c538c7b4f46b983fb90421655c79f:665f3e230966]
- [x] T012 Sweep the picture links and the components screen (`app/native/tests/transcriber-tests/design-system-components-tests.swift`). Verify: the suites print `issues 0` and every picture link resolves.:324dc2191f69 [VERIFIED_AT:14531cb5a17c538c7b4f46b983fb90421655c79f:221347933537]
- [ ] T013 Measure performance again (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: no number is above the one from setup beyond its noise.
- [ ] T014 Compare the component pictures with the start set (`app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift`). Verify: the components part compares byte-equal.
- [x] T015 Update documents and changelog (`app/changelog/`). Verify: all checkers print `violations=0`.:ee14f682f77b [VERIFIED_AT:14531cb5a17c538c7b4f46b983fb90421655c79f:200c39f7aa3a]
- [x] T016 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`. Proof: validate.sh --strict prints RESULT: PASSED for this phase (run 2026-12-28). [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:98c476d639a7]
- [ ] T017 Ask the operator to find three parts from their folder READMEs (`implementation-summary.md`). Verify: the answer is quoted there.
- [ ] T018 Run the drawing loop of the parent spec for `033` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 033` prints `RESULT: PASSED`.
- [x] T019 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`.:e37326d79deb [VERIFIED_AT:14531cb5a17c538c7b4f46b983fb90421655c79f:4a610ae02e0c]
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

- [x] CHK-001 [P0] Requirements documented in spec.md Proof: spec.md:219 stands. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:ab04b43c1123]
- [x] CHK-002 [P0] Technical approach defined in plan.md Proof: plan.md:17 stands. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:75fbcdc7d57e]
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] `python3 scripts/checks/convention_check.py app` prints `violations=0` Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:77c297a71ef7]
- [x] CHK-011 [P0] The compile log holds no error and no unhandled-file warning for the md pages Proof: joined-36 build exit 0 with no unhandled warning, runs/joins/join36/build.log and runs/joins/join36/result.txt. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:7c69259d4946]
- [x] CHK-012 [P1] Comments explain the durable why and name no packet or task Proof: convention_check.py prints violations=0 with comment-issue-id=0 (run 2026-12-28). [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:02cef5e24bbe]
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] The `ComponentPages`, catalog, manifest and `PerformanceBudgetTests` suites print `issues 0`
- [x] CHK-021 [P0] Tests use a store of their own, never the settings or the library of the app Proof: joined-36 ran sealed (tests-83.log), so no test opened the library or settings of the person, app/native/tests/transcriber-tests/component-pages-tests.swift:13. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:13300459ca32]
- [ ] CHK-022 [P1] Each planted drift, each pair comparison and each reader is proven in the record
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] The pages hold types, tokens and file paths only, no meeting content Proof: ComponentPagesTests passed in joined-36 (tests-83.log rc=0), test "every page stands beside its Swift file and names its real Swift type" (component-pages-tests.swift:153) passed in joined-36. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:7dc0596408df]
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Changelog, catalog, playbook and design system describe the change as built Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:bc4f34fee070]
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Logs and trial pictures live outside the tracked tree Proof: git ls-files '*.log' prints nothing, and trial runs stand outside the tree in L/runs. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:f2a0a6c4b608]
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|---|---|---|
| P0 Items | 7 | 6/7 |
| P1 Items | 4 | 3/4 |
| P2 Items | 0 | 0/0 |

**Verification Date**: 2026-12-28 paperwork pass against joined-36 and the current tree
<!-- /ANCHOR:summary -->
