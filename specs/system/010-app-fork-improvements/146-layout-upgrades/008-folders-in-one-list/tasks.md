---
title: "Tasks: Phase 8: Folders in one list"
description: "Ordered tasks for folders in one list."
trigger_phrases:
  - "folders in one list tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Phase 8: Folders in one list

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

- [ ] T001 Confirm phases 030 and 003 are built with the open count and the guarded tick (`app/native/sources/native-app/meetings-list-layout.swift`). Verify: `git log` shows both phases and the names are written in `plan.md`.
- [ ] T002 Measure the cost of opening a folder, a letter in the list search and a list scroll on the present head (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: the numbers stand in `implementation-summary.md`.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

The code of T003 to T011 and T013 is written and builds. The boxes stay open because each Verify line needs a test run and none ran.

- [ ] T003 Extend the list rows with meetings, the more row and search opening (`app/native/sources/native-app/meetings-list-layout.swift`). Verify: `FolderBrowserTests` prints `issues 0`.
- [ ] T004 Add the page state, the history and the ways in (`app/native/sources/native-app/controller.swift`). Verify: `MeetingsNavigationTests` prints `issues 0`.
- [ ] T005 Build the tree row with guide lines and the columns (`app/native/sources/native-app/design-system/organisms/meetings-folder-browser.swift`). Verify: the design system suites print `issues 0`.
- [ ] T006 Build the Folders page with search row and keys (`app/native/sources/native-app/folders-page.swift`). Verify: `FolderBrowserTests` prints `issues 0`.
- [ ] T007 Add the entry All folders (`app/native/sources/native-app/meetings-view.swift`). Verify: `MergedMeetingsBrowserTests` prints `issues 0`.
- [ ] T008 Open the page from a sidebar folder (`app/native/sources/native-app/design-system/organisms/sidebar-view.swift`). Verify: the sidebar suites print `issues 0`.
- [ ] T009 Draw the preview with ticking and the Open meeting button (`app/native/sources/native-app/folders-page.swift`). Verify: the store tests print `issues 0`.
- [ ] T010 Fold the columns in narrow windows (`app/native/sources/native-app/folders-page.swift`). Verify: the width sweep prints `issues 0`.
- [ ] T011 Carry the present drag and drop onto the Folders page (`app/native/sources/native-app/folders-page.swift`). Verify: `FolderMenuTests` prints `issues 0`.
- [ ] T012 Test every row of the function table while the old views stand (`app/native/tests/transcriber-tests/meetings-folder-browser-tests.swift`). Verify: each row names a passing test or trial.
- [ ] T013 Last step: remove the three views, their code, tests and design entries in one commit and read old stored values as no pick (`app/native/sources/native-app/meetings-view.swift`). Verify: the build passes, the suites print `issues 0` and a search of each removed name finds nothing.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T014 Sweep widths and zoom steps (`app/native/tests/transcriber-tests/meetings-folder-browser-tests.swift`). Verify: `FolderBrowserTests` prints `issues 0`.
- [ ] T015 Add the new states to the picture run at 100, 150 and 200 percent (`app/native/tests/transcriber-tests/meetings-state-shots.swift`). Verify: the picture run writes each new name and the pictures are looked at.
- [ ] T016 Measure the budget again and compare with the setup numbers (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: `PerformanceBudgetTests` prints `issues 0` and no step costs more.
- [ ] T017 Update the design system page, the feature catalog, the playbook and the pending changelog (`app/changelog/`). Verify: the checkers in `scripts/checks` print `violations=0`.
- [ ] T018 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`.
- [ ] T019 Ask the operator to try the page in the next installed version (`implementation-summary.md`). Verify: the answer is quoted there.
- [ ] T020 Run the drawing loop of the parent spec for `folders-1` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 008` prints `RESULT: PASSED`.
- [ ] T021 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`.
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
- [ ] CHK-003 [P1] Dependencies identified and available
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [ ] CHK-010 [P0] `python3 scripts/checks/convention_check.py app` prints `violations=0`
- [ ] CHK-011 [P0] The compile log holds no error
- [ ] CHK-012 [P1] No count in `design-system-baseline.tsv` rises
- [ ] CHK-013 [P1] Comments explain the durable why and name no packet or task
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] `FolderBrowserTests`, `MergedMeetingsBrowserTests`, `FolderMenuTests`, `MeetingsNavigationTests`, `PathBarNavigationTests`, `TranscriberActionPanelTests` and `PerformanceBudgetTests` print `issues 0`
- [ ] CHK-021 [P0] Tests use a store of their own, never the settings of the app
- [ ] CHK-022 [P1] The edge cases of `spec.md` are tested
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:fix-completeness -->
## FIX ADDENDUM: FIX COMPLETENESS

- [ ] CHK-025 [P1] Every row of the feature table in `spec.md` has been tried or is covered by a test
- [ ] CHK-026 [P1] Every switch over the navigation state handles the Folders page and no caller of a removed type is left
<!-- /ANCHOR:fix-completeness -->

---

<!-- ANCHOR:security -->
## Security

- [ ] CHK-030 [P0] No meeting title, person, search word or dictated text is written to a log
- [ ] CHK-031 [P0] A tick writes to the local library only and copies no note text elsewhere
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [ ] CHK-040 [P1] Changelog, catalog, playbook, design system and the code skill describe the change as built
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization

- [ ] CHK-050 [P1] Logs and trial pictures live outside the tracked tree
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|---|---|---|
| P0 Items | 8 | 0/8 |
| P1 Items | 8 | 0/8 |
| P2 Items | 0 | 0/0 |

**Verification Date**: none, nothing is built
<!-- /ANCHOR:summary -->

---
