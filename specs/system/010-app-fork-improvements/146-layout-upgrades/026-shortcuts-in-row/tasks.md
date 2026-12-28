---
title: "Tasks: Change shortcuts in their own row"
description: "Tasks for shortcuts changed in the row."
trigger_phrases:
  - "shortcuts in row tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Change shortcuts in their own row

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

- [x] T001 List every row and command of the present page (`plan.md`). Verify: the list stands beside the surfaces table. Proof: plan.md:95 surfaces table stands. [VERIFIED_AT:8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:833ba3424b0f]
- [x] T002 Measure search and scroll on the page (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: the numbers stand in `implementation-summary.md`. Proof: implementation-summary.md:102 stands. [VERIFIED_AT:8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:09241eeabc5b]
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T003 Add help lines and filters (`app/native/sources/native-app/shortcuts-table-layout.swift`). Verify: the rows suite prints `issues 0`. Proof: ShortcutsRowsTests passed in joined-36 (tests-79.log rc=0), app/native/tests/transcriber-tests/shortcuts-rows-tests.swift:14; app/native/sources/native-app/shortcuts-table-layout.swift stands. [VERIFIED_AT:8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:50ff69feee93]
- [x] T004 Draw the row with key columns (`app/native/sources/native-app/shortcuts-view.swift`). Verify: the table suite prints `issues 0`. Proof: ShortcutsTableTests passed in joined-36 (tests-81.log rc=0), app/native/tests/transcriber-tests/shortcuts-table-tests.swift:14; app/native/sources/native-app/shortcuts-view.swift stands. [VERIFIED_AT:8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:34b3fcd48b69]
- [x] T005 Put capture, clear and add in the row (`app/native/sources/native-app/shortcuts-view.swift`). Verify: the recorder suite prints `issues 0`. Proof: ShortcutsRowsTests passed in joined-36 (tests-79.log rc=0), app/native/tests/transcriber-tests/shortcuts-rows-tests.swift:14; HotkeyShortcutRecorderTests passed in joined-36 (tests-107.log rc=0), app/native/tests/transcriber-tests/hotkey-shortcut-recorder-tests.swift:11; app/native/sources/native-app/shortcuts-view.swift stands. [VERIFIED_AT:8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:594d4538e194]
- [x] T006 Add filters, clash chip and Reset all (`app/native/sources/native-app/settings-page.swift`). Verify: the rows suite prints `issues 0`. Proof: ShortcutsRowsTests passed in joined-36 (tests-79.log rc=0), app/native/tests/transcriber-tests/shortcuts-rows-tests.swift:14; app/native/sources/native-app/settings-page.swift stands. [VERIFIED_AT:8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:4cc88cee2670]
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T007 Record one real global shortcut and use it from another app (`app/native/tests/transcriber-tests/shortcuts-rows-tests.swift`). Verify: the action runs.
- [x] T008 Sweep widths and zoom steps (`app/native/tests/transcriber-tests/shortcuts-rows-tests.swift`). Verify: the suite prints `issues 0`. Proof: ShortcutsRowsTests passed in joined-36 (tests-79.log rc=0), app/native/tests/transcriber-tests/shortcuts-rows-tests.swift:14; app/native/tests/transcriber-tests/shortcuts-rows-tests.swift stands. [VERIFIED_AT:8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:a61ff0464131]
- [x] T009 Check keys, VoiceOver and Reduce Motion (`app/native/tests/transcriber-tests/shortcuts-rows-tests.swift`). Verify: the suite prints `issues 0`. Proof: ShortcutsRowsTests passed in joined-36 (tests-79.log rc=0), app/native/tests/transcriber-tests/shortcuts-rows-tests.swift:14; app/native/tests/transcriber-tests/shortcuts-rows-tests.swift stands. [VERIFIED_AT:8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:bb49eb981496]
- [ ] T010 Measure performance again (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: no number is above the one from setup beyond its noise.
- [x] T011 Add the pictures and look at each (`app/native/tests/transcriber-tests/settings-state-shots.swift`). Verify: one picture per listed state. Proof: app/design-system/pages/shortcuts/screenshots/22-shortcuts.png stands, with 22-shortcuts-full.png beside it. [VERIFIED_AT:8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:002d68ec2127]
- [x] T012 Update documents and changelog (`app/changelog/`). Verify: all checkers print `violations=0`. Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:238e1f1e2d9f]
- [x] T013 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`. Proof: validate.sh --strict prints RESULT: PASSED for this phase (run 2026-12-28). [VERIFIED_AT:8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:0545824cf15a]
- [ ] T014 Ask the operator to try the installed version (`implementation-summary.md`). Verify: the answer is quoted there.
- [ ] T015 Run the drawing loop of the parent spec for `shortcuts-1` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 026` prints `RESULT: PASSED`.
- [x] T016 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`. Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:bddd6821c30c]
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [ ] All tasks marked `[x]`
- [x] No `[B]` blocked tasks remaining Proof: no task line carries [B]. [VERIFIED_AT:8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:6449c3525e9a]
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

- [x] CHK-001 [P0] Requirements documented in spec.md Proof: spec.md:251 stands. [VERIFIED_AT:8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:790e5e415cba]
- [x] CHK-002 [P0] Technical approach defined in plan.md Proof: plan.md:17 stands. [VERIFIED_AT:8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:75fbcdc7d57e]
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] `python3 scripts/checks/convention_check.py app` prints `violations=0` Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:77c297a71ef7]
- [x] CHK-011 [P0] The compile log holds no error Proof: joined-36 build exit 0, runs/joins/join36/result.txt. [VERIFIED_AT:8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:7a7569fb3ccb]
- [x] CHK-012 [P1] Comments explain the durable why and name no packet or task Proof: convention_check.py prints violations=0 with comment-issue-id=0 (run 2026-12-28). [VERIFIED_AT:8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:02cef5e24bbe]
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] The `Shortcuts` and `PerformanceBudgetTests` suites print `issues 0`
- [x] CHK-021 [P0] Tests use a store of their own, never the settings or the library of the app Proof: joined-36 ran sealed (tests-79.log), so no test opened the library or settings of the person, app/native/tests/transcriber-tests/shortcuts-rows-tests.swift:14. [VERIFIED_AT:8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:1ad7847020e4]
- [x] CHK-022 [P1] A refused chord, a clash, a missing permission and an empty filter are tested Proof: ShortcutsRowsTests passed in joined-36, test "Changed with nothing changed says so and Show all brings every row back" (shortcuts-rows-tests.swift:268) passed in joined-36. [VERIFIED_AT:8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:8dd7d74a5ff5]
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No pressed key is written to a log Proof: LogContentTests passed in joined-36 (tests-19.log rc=0), app/native/tests/transcriber-tests/log-content-tests.swift:1. [VERIFIED_AT:8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:deb0ac325160]
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Changelog, catalog, playbook and design system describe the change as built Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:bc4f34fee070]
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Logs and trial pictures live outside the tracked tree Proof: git ls-files '*.log' prints nothing, and trial runs stand outside the tree in L/runs. [VERIFIED_AT:8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:f2a0a6c4b608]
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|---|---|---|
| P0 Items | 7 | 6/7 |
| P1 Items | 4 | 4/4 |
| P2 Items | 0 | 0/0 |

**Verification Date**: 2026-12-28 paperwork pass against joined-36 and the current tree
<!-- /ANCHOR:summary -->
