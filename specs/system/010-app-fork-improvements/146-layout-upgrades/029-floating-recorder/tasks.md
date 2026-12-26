---
title: "Tasks: Show the meeting recorder on one line with more on hover"
description: "Tasks for the floating recorder."
trigger_phrases:
  - "floating recorder tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Show the meeting recorder on one line with more on hover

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

**Task Format**: `T### [P?] Description (file path). Verify: <command> prints <expected output>`. When `spec.md` declares a Watch Set, a `[x]` task appends `[VERIFIED_AT:<sha>]` naming the commit its Verify ran at, plus `:<digest12>` copied from the `expected_digest` detail EVIDENCE_STATE_FINGERPRINT prints with `--digests`.
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 Write down the cost of drawing while recording (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: the numbers stand in `implementation-summary.md`.
- [x] T002 Write the frame rules for every place, the notch and screen edges (`app/native/tests/transcriber-tests/floating-recorder-tests.swift`). Verify: the placement cases name each place.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T003 Build the line and the card (`app/native/sources/native-app/meeting-recorder-view.swift`). Verify: the line, hover and title cases pass.
- [x] T004 Host the view in the floating panel (`app/native/sources/native-app/floating-indicator-controller.swift`). Verify: the placement, focus and zoom cases pass.
- [x] T005 Add the Notch style setting with Line as its standard (`app/native/sources/native-app/settings-definitions.swift`). Verify: the placement cases pass for both styles.
- [x] T006 Show a notch meeting as the line under the notch in the Line style (`app/native/sources/native-app/notch-indicator-controller.swift`). Verify: `swift test --package-path app/native --filter NotchIndicatorTests` passes.
- [x] T007 Add Mark and Note with one write path (`app/native/sources/native-app/controller.swift`). Verify: the notes cases and `swift test --package-path app/native --filter MeetingMarkMomentTests` pass.
- [x] T008 Open the transcript under the card (`app/native/sources/native-app/floating-meeting-transcript-panel.swift`). Verify: `swift test --package-path app/native --filter FloatingSurfacesTests` passes.
- [x] T009 Move Discard to the context menu and Option-click (`app/native/sources/native-app/floating-indicator-controller.swift`). Verify: the function table cases pass.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T010 Cover every requirement in the new suite (`app/native/tests/transcriber-tests/floating-recorder-tests.swift`). Verify: `swift test --package-path app/native --filter FloatingRecorderTests` passes.
- [x] T011 Run the budgets again and compare with Setup (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: `swift test --package-path app/native --filter PerformanceBudgetTests` passes and both sets of numbers stand in `implementation-summary.md`.
- [x] T012 Draw and look at the states with the window at 100, 150 and 200 percent and see that the recorder does not grow (`app/native/tests/transcriber-tests/floating-state-shots.swift`). Verify: the picture run writes one picture per state and nothing is cut.
- [x] T013 Update documents and changelog (`app/changelog/v0.1.1.0.md`). Verify: `python3 scripts/checks/convention_check.py app` prints `violations=0`.
- [x] T014 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`.
- [ ] T015 Ask the operator to try it in the next installed version (`implementation-summary.md`). Verify: the answer is quoted there.
- [ ] T016 Run the drawing loop of the parent spec for `floating-1` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 029` prints `RESULT: PASSED`.
- [x] T017 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`.
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [ ] All tasks marked `[x]`, except T015 and T016 which wait on the operator and the reviewer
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

- [x] CHK-001 [P0] Requirements documented in spec.md [VERIFIED_AT:81bc06e18:6b81ec863404]
- [x] CHK-002 [P0] Technical approach defined in plan.md [VERIFIED_AT:81bc06e18:d316328cc723]
- [x] CHK-003 [P1] Phase 001-shared-page-parts is built [VERIFIED_AT:81bc06e18:dfdbfcea830c]
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] `python3 scripts/checks/convention_check.py app` prints `violations=0` [VERIFIED_AT:81bc06e18:cc49e66790fc]
- [x] CHK-011 [P0] The compile log holds no error [VERIFIED_AT:81bc06e18:127793430ae0]
- [x] CHK-012 [P1] Comments explain the durable why and name no packet or task [VERIFIED_AT:81bc06e18:ffd352dc97ec]
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [x] CHK-020 [P0] The new suite, the suites of the changed files and the budget suite pass [VERIFIED_AT:81bc06e18:2ed136320b90]
- [x] CHK-021 [P0] Tests use a store of their own, never the library or settings of the person [VERIFIED_AT:81bc06e18:acc32e0ae660]
- [x] CHK-022 [P1] The edge cases of `spec.md` are tested [VERIFIED_AT:81bc06e18:fd5e341ce286]
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No title or note text is written to a log [VERIFIED_AT:81bc06e18:ebc13fa2274c]
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Changelog, catalog, playbook and design system describe the change as built [VERIFIED_AT:81bc06e18:8e24a3f172e3]
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Logs and trial pictures live outside the tracked tree [VERIFIED_AT:81bc06e18:7ea6e5a38791]
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|----------|-------|----------|
| P0 Items | 7 | 7/7 |
| P1 Items | 5 | 5/5 |
| P2 Items | 0 | 0/0 |

**Verification Date**: 2026-12-26, runs r3, r4 and r6 in the lane log. T015 and T016 stay open
<!-- /ANCHOR:summary -->

---
