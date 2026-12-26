---
title: "Tasks: Phase 9: Folders drag target"
description: "Ordered tasks for folders drag target."
trigger_phrases:
  - "folders drag target tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Phase 9: Folders drag target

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

- [ ] T001 [B] Trial the closed hand on a system drag from a page row and record the result (`app/native/sources/native-app/design-system/atoms/drag-hand-cursor.swift`). Verify: the result and the chosen drag kind stand in `implementation-summary.md`.
- [x] T002 List every place that starts or takes this drag (`app/native/sources/native-app/design-system/organisms/sidebar-view.swift`). Verify: the list stands in `plan.md`.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T003 Add the target and words rule with its tests (`app/native/sources/native-app/design-system/organisms/sidebar-view.swift`). Verify: `FolderBrowserTests` prints `issues 0`.
- [x] T004 Report targets from page rows and dim the source (`app/native/sources/native-app/meetings-view.swift`). Verify: `FolderBrowserTests` prints `issues 0`.
- [x] T005 Claim the hand from page rows (`app/native/sources/native-app/meetings-row-shell.swift`). Verify: `DragHandCursorTests` prints `issues 0`.
- [ ] T006 Keep the closed hand during the drag (`app/native/sources/native-app/design-system/atoms/drag-hand-cursor.swift`). Verify: `DragHandCursorTests` prints `issues 0`.
- [x] T007 Draw the plate, the outline and the line between rows (`app/native/sources/native-app/design-system/organisms/sidebar-view.swift`). Verify: the design system suites print `issues 0`.
- [x] T008 Add spring opening and close it after the drag (`app/native/sources/native-app/meetings-view.swift`). Verify: `FolderBrowserTests` prints `issues 0`.
- [x] T009 Show the drag words in the action bar (`app/native/sources/native-app/meetings-view.swift`). Verify: `MergedMeetingsBrowserTests` prints `issues 0`.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T010 Try every ending under a real pointer with the operator (`implementation-summary.md`). Verify: the result is written there.
- [x] T011 Add the new states to the picture run at 100, 150 and 200 percent (`app/native/tests/transcriber-tests/meetings-state-shots.swift`). Verify: the picture run writes each new name and the pictures are looked at.
- [ ] T012 Measure the budget again and compare with the setup numbers (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: `PerformanceBudgetTests` prints `issues 0` and no step costs more.
- [ ] T013 Update the design system page, the feature catalog, the playbook and the pending changelog (`app/changelog/`). Verify: the checkers in `scripts/checks` print `violations=0`.
- [ ] T014 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`.
- [ ] T015 Ask the operator to try the page in the next installed version (`implementation-summary.md`). Verify: the answer is quoted there.
- [ ] T016 Run the drawing loop of the parent spec for `folders-2` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 009` prints `RESULT: PASSED`.
- [ ] T017 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`.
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

- [ ] CHK-020 [P0] `FolderBrowserTests`, `FolderMenuTests`, `DragHandCursorTests`, `MergedMeetingsBrowserTests` and `PerformanceBudgetTests` print `issues 0`
- [ ] CHK-021 [P0] Tests use a store of their own, never the settings of the app
- [ ] CHK-022 [P1] The edge cases of `spec.md` are tested
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:fix-completeness -->
## FIX ADDENDUM: FIX COMPLETENESS

- [ ] CHK-025 [P1] Every row of the feature table in `spec.md` has been tried or is covered by a test
- [ ] CHK-026 [P1] Every `folderDrag.begin` caller passes a hand claim
<!-- /ANCHOR:fix-completeness -->

---

<!-- ANCHOR:security -->
## Security

- [ ] CHK-030 [P0] No meeting title, person, search word or dictated text is written to a log
- [ ] CHK-031 [P0] The drag provider stays visible to the own process only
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
