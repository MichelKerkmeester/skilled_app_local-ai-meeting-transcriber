---
title: "Tasks: A front door, six recipes and one check for designers"
description: "Tasks for the designer quick steps: inventory, front door, look, check, copy files by group, join."
trigger_phrases:
  - "designer quick steps tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: A front door, six recipes and one check for designers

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

Steps and their exclusive files stand in `plan.md` §4. A group task touches only its inventory list.
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [ ] T001 Re-measure Measured Behavior on the build head and write the inventory: page keys, copy enums, loose literals, exemptions, shared words, ellipsis sites and the six Find lists (`implementation-summary.md`). Verify: every in-scope file stands once in the inventory and the group lists of `plan.md` §4 are fixed by name.
- [ ] T002 Draw the start pictures of the build head for the identity compare (`app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift`). Verify: `TRANSCRIBER_SCREENSHOT_RENDER=1 swift test --package-path app/native --filter ScreenshotReferenceRenderTests` prints the start set path in the record.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T003 Write the start page and its three links (`app/design-system/START.md`). Verify: `--filter DesignSkillRouter` prints `issues 0` and every link resolves.
- [ ] T004 Write the six recipes with the five heads and the re-measured Find lists (`sk-code--skilled-transcriber/recipes/change-words.md`). Verify: `--filter DesignSkillRouter` prints `issues 0` with each recipe and head found.
- [ ] T005 Add the `DESIGN_CHANGE` route in plain words before `IMPLEMENTATION` with the recipes base, and the thirteen requests test (`sk-code--skilled-transcriber/ROUTER.md`). Verify: `--filter DesignSkillRouter` prints `issues 0` and the pseudocode run returns the recipe of `spec.md` for each request.
- [ ] T006 Resolve the six contradictions in their files (`sk-code--skilled-transcriber/references/swiftui/design-system.md`). Verify: the six old wordings of REQ-005 print no match.
- [ ] T007 [P] Build `app.sh look <page>` with the cache sheet and the unknown-key refusal (`scripts/app.sh`). Verify: `bash scripts/app.sh look dictionary` on the clean tree prints 0 changed apart from the named moving pictures and `git status --porcelain` for `app/assets` is empty.
- [ ] T008 [P] Add `look --keep` with the rebuilt picture indexes (`scripts/checks/look-sheet.py`). Verify: the one-word sheet stands in the record and `python3 -I scripts/checks/check_readme_images.py --root .` prints no violation.
- [ ] T009 [P] Build `app.sh check-design` with the lane table and the plain sentences (`scripts/checks/check-design.py`). Verify: `bash scripts/app.sh check-design` on the clean tree prints lane green and `issues 0` in each named suite.
- [ ] T010 Plant the five faults in a throwaway copy and quote the five sentences (`implementation-summary.md`). Verify: `python3 -I scripts/checks/test_check_design.py` prints `issues 0` and each quoted run names its lane.
- [ ] T011 [P] Group G1 copy files, moved enums, loose literals and ellipsis sites (`app/native/sources/native-app/meetings-view.swift`). Verify: `--filter PageCopy` for the group lists prints `issues 0` and its pictures differ only at its ellipsis sites.
- [ ] T012 [P] Group G2 copy files, moved enums, loose literals and ellipsis sites (`app/native/sources/native-app/dictionary-view.swift`). Verify: `--filter PageCopy` for the group lists prints `issues 0` and its pictures differ only at its ellipsis sites.
- [ ] T013 [P] Group G3 copy files, moved enums, loose literals and ellipsis sites (`app/native/sources/native-app/chat-page-view.swift`). Verify: `--filter PageCopy` for the group lists prints `issues 0` and its pictures differ only at its ellipsis sites.
- [ ] T014 [P] Group G4 copy files, moved enums, loose literals and ellipsis sites (`app/native/sources/native-app/settings-view.swift`). Verify: `--filter PageCopy` for the group lists prints `issues 0` and its pictures differ only at its ellipsis sites.
- [ ] T015 [P] Group G5 copy files, moved enums, loose literals and ellipsis sites (`app/native/sources/native-app/insights-view.swift`). Verify: `--filter PageCopy` for the group lists prints `issues 0` and its pictures differ only at its ellipsis sites.
- [ ] T016 [P] Group G6 floating surfaces and `common-copy.swift` with the shared words of the inventory (`app/native/sources/native-app/common-copy.swift`). Verify: `--filter PageCopy` prints `issues 0` and the shared sites list stands in the record.
- [ ] T017 Join the groups and write `PageCopyTests` against the inventory (`app/native/tests/transcriber-tests/page-copy-tests.swift`). Verify: `--filter PageCopy` prints `issues 0` with no copy enum outside a copy file in scope.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T018 Compare the pictures with the start set at 100 and 150 percent and with Increase Contrast (`app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift`). Verify: 0 differing pixels outside the listed ellipsis sites.
- [ ] T019 Sweep the longest words at 150 percent in the smallest window (`app/native/tests/transcriber-tests/size-ladder-tests.swift`). Verify: the suite prints `issues 0`.
- [ ] T020 Measure performance again (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: no number is above the one from setup beyond its noise.
- [ ] T021 Run one fresh word change from the change-words recipe alone on a copy and quote the sheet (`implementation-summary.md`). Verify: one copy file changed and one picture differed.
- [ ] T022 Update documents, gate list, shard and changelog (`scripts/gate-config.sh`). Verify: all checkers print `violations=0`.
- [ ] T023 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`.
- [ ] T024 Ask the operator to try the longest words and one recipe change (`implementation-summary.md`). Verify: the answers are quoted there.
- [ ] T025 Run the drawing loop of the parent spec for `034` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 034` prints `RESULT: PASSED`.
- [ ] T026 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`.
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [ ] All tasks marked `[x]`
- [ ] No `[B]` blocked tasks remaining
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

- [ ] CHK-001 [P0] Requirements documented in spec.md
- [ ] CHK-002 [P0] Technical approach defined in plan.md
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [ ] CHK-010 [P0] `python3 scripts/checks/convention_check.py app` prints `violations=0`
- [ ] CHK-011 [P0] The compile log holds no error
- [ ] CHK-012 [P1] Comments explain the durable why and name no packet or task
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] The named suites of `spec.md` print `issues 0`
- [ ] CHK-021 [P0] Tests use a store of their own, never the settings or the library of the app
- [ ] CHK-022 [P1] Each lane, each planted fault and each picture compare is proven in the record
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [ ] CHK-030 [P0] Look uses a synthetic home and the cache, and no meeting content stands in a tracked file
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [ ] CHK-040 [P1] Changelog, catalog, playbook and design system describe the change as built
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization

- [ ] CHK-050 [P1] Logs, sheets and trial pictures live outside the tracked tree
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|---|---|---|
| P0 Items | 7 | 0/7 |
| P1 Items | 4 | 0/4 |
| P2 Items | 0 | 0/0 |

**Verification Date**: none, nothing is built
<!-- /ANCHOR:summary -->
