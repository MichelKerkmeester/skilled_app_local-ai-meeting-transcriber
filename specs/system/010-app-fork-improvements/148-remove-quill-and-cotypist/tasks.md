---
title: "Tasks: Remove Quill and Cotypist from the app"
description: "The six commit steps, the end tests and the whole-tree check of the removal."
trigger_phrases:
  - "remove quill and cotypist tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Remove Quill and Cotypist from the app

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:notation -->
## Task Notation

| Prefix | Meaning |
|--------|---------|
| `[ ]` | Pending |
| `[x]` | Completed |
| `[P]` | Parallelizable |
| `[B]` | Blocked |

**Task Format**: `T### [P?] Description (file path). Verify: <command> prints <expected output>`.
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 Make the inventory before any code (lane inventory). Verify: it lists every file, setting, shortcut, menu item, notice, model, table, search kind, chat tool, CLI command, build step, onboarding page, picture, catalog entry, playbook entry and test with the verdict goes, stays because shared, or changes. [VERIFIED_AT:7e1b343eab5eab15e680e869f066c72f06d1d9a5:405d8f5648a3]
- [x] T002 Read the shared writing-model use of Computer Use and name the neutral replacement (lane notes). Verify: one symbol name without either feature name is chosen and `ComputerUseSettingsTests` is named as its guard. [VERIFIED_AT:7e1b343eab5eab15e680e869f066c72f06d1d9a5:9656c225251e]
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T003 Commit step 1, search and texts (`app/native/sources/native-app/search-copy.swift`, `settings-copy.swift`). Verify: `git -C . grep -n -i -e quill -e cotypist -- app/native/sources/native-app/search-copy.swift app/native/sources/native-app/settings-copy.swift` prints nothing. [VERIFIED_AT:7e1b343eab5eab15e680e869f066c72f06d1d9a5:478fb0f0732c]
- [x] T004 Commit step 2, Cotypist sources, settings, shortcuts, guide, socket, analytics and tests (`app/native/sources/native-app/`). Verify: the compiler ends with exit 0 and no `cotypist` source file remains. [VERIFIED_AT:7e1b343eab5eab15e680e869f066c72f06d1d9a5:ccb70eb34a3c]
- [x] T005 Commit step 3, input method and build (`app/native/sources/cotypist-input-method/`, `app/native/Package.swift`). Verify: no target and no build, sign or packaging step names the input method. [VERIFIED_AT:7e1b343eab5eab15e680e869f066c72f06d1d9a5:1d15ee598f99]
- [x] T006 Commit step 4, Quill sources, answer panel, icons, sounds and tests (`app/native/sources/native-app/`). Verify: the compiler ends with exit 0 and no `quill` or `quil` source file remains. [VERIFIED_AT:7e1b343eab5eab15e680e869f066c72f06d1d9a5:026b6d842a16]
- [x] T007 Commit step 5, models and settings shared names (`app/native/sources/native-app/settings-definitions.swift`, `models.swift`, `controller.swift`, `computer-use-settings.swift`). Verify: `ComputerUseSettingsTests` prints 0 issues and the settings list has no empty group. [VERIFIED_AT:7e1b343eab5eab15e680e869f066c72f06d1d9a5:efbee230ee02]
- [x] T008 Commit step 6, docs, catalog, playbook, design system, README, skills and pictures (`app/`, `README.md`, skills). Verify: convention, catalog and playbook checkers print `violations=0`. [VERIFIED_AT:7e1b343eab5eab15e680e869f066c72f06d1d9a5:40ada09075f1]
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T009 Add the neutral preservation test (`app/native/tests/transcriber-tests/legacy-data-preservation-tests.swift`). Verify: `LegacyDataPreservationTests` opens an old-library fixture, searches, exports, backs up, restores with equal row counts, and opens a new library without the old tables. [VERIFIED_AT:7e1b343eab5eab15e680e869f066c72f06d1d9a5:9f77e235e808]
- [x] T010 Add the Computer Use writing-model check (`app/native/tests/transcriber-tests/computer-use-settings-tests.swift`). Verify: `ComputerUseSettingsTests` passes with a saved writing model, or the report names the choice a person makes again. [VERIFIED_AT:7e1b343eab5eab15e680e869f066c72f06d1d9a5:651262aa8f16]
- [x] T011 Run every suite of the changed files except the speed tests once at the end (`app/native/tests/transcriber-tests/`). Verify: the run prints `issues 0` and `receipt.py write removal <run folder>` records it. [VERIFIED_AT:48ea1592def33c8a0eebc1b621ef7115a90de93e:76854bb94314]
- [x] T012 Draw every page that showed either feature, before beside after, at 100 and 150 percent (`app/assets/screenshots/`). Verify: each picture is named with what it shows and none shows either feature. [VERIFIED_AT:7e1b343eab5eab15e680e869f066c72f06d1d9a5:68219aaa3427]
- [x] T013 Run the whole-tree check (`specs/system/010-app-fork-improvements/148-remove-quill-and-cotypist/scripts/check-removal.py`). Verify: it prints `removal violations=0` and lists each kept group with its reason. [VERIFIED_AT:7e1b343eab5eab15e680e869f066c72f06d1d9a5:3b1f9024cf71]
- [x] T014 Validate this packet (`spec.md`). Verify: `bash .skilled/skills/system-spec-kit/runtime/cli/spec/validate.sh specs/system/010-app-fork-improvements/148-remove-quill-and-cotypist --strict --quiet` prints `RESULT: PASSED`. [VERIFIED_AT:7e1b343eab5eab15e680e869f066c72f06d1d9a5:c8f84a036e5c]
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
|----------|----------|-------------------|
| **[P0]** | HARD BLOCKER | Cannot claim done until complete |
| **[P1]** | Required | Must complete OR get user approval |
| **[P2]** | Optional | Can defer with documented reason |
<!-- /ANCHOR:protocol -->

---

<!-- ANCHOR:pre-impl -->
## Pre-Implementation

- [ ] CHK-001 [P0] Requirements documented in `spec.md`. Evidence: `spec.md` section 4
- [ ] CHK-002 [P0] Technical approach defined in `plan.md`. Evidence: `plan.md` section 3
- [ ] CHK-003 [P1] Lane inventory stands before code. Evidence: the lane inventory file
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [ ] CHK-010 [P0] `scripts/checks/convention_check.py app` prints `violations=0`. Evidence: its output
- [ ] CHK-011 [P0] The compile log ends with `exit=0`. Evidence: the build log
- [ ] CHK-012 [P1] Shared code has a neutral name and no comment about what stood before. Evidence: `check-removal.py` prints no hit in source
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] `LegacyDataPreservationTests` prints `issues 0`. Evidence: the receipt run
- [ ] CHK-021 [P0] `ComputerUseSettingsTests` prints `issues 0`. Evidence: the receipt run
- [ ] CHK-022 [P1] Every page that showed either feature was drawn before and after. Evidence: pictures and the report
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security
- [ ] CHK-030 [P0] No stored row or config key is deleted. Evidence: old-library row counts equal before and after
- [ ] CHK-031 [P0] Tests touch only an invented library, never the operator's. Evidence: test fixture setup
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [ ] CHK-040 [P0] `check-removal.py` prints every kept hit with its reason. Evidence: its output in the report
- [ ] CHK-041 [P1] Catalog, playbook, design system, README and skills name neither feature. Evidence: checkers print `violations=0`
- [ ] CHK-042 [P1] The report lists what a person no longer has and what stayed and why. Evidence: the lane report
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization
- [ ] CHK-050 [P1] Logs and lane inventory stay outside the tracked tree. Evidence: `git status --short`
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|---|---|---|
| P0 Items | 9 | 0/9 |
| P1 Items | 6 | 0/6 |
| P2 Items | 0 | 0/0 |

**Verification Date**: Pending
<!-- /ANCHOR:summary -->

---
