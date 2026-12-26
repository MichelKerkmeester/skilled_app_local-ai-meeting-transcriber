---
title: "Tasks: Review one suggested word at a time with its sound and fix every match"
description: "Ordered tasks for dictionary review."
trigger_phrases:
  - "dictionary review tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Review one suggested word at a time with its sound and fix every match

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

- [x] T001 Measure near matches on invented transcripts and settle the floor (`app/native/sources/transcriber-core/meeting-transcript-dictionary.swift`). Verify: the counts stand in `implementation-summary.md`.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T002 Build the evidence search and near match report (`app/native/sources/transcriber-core/dictionary-suggestion-evidence.swift`). Verify: evidence tests print `issues 0`.
- [ ] T003 Add suggestion source and Later (`app/native/sources/native-app/models.swift`). Verify: config tests print `issues 0`.
- [ ] T004 Build the checked rewrite with copies and undo (`app/native/sources/transcriber-core/dictation-store.swift`). Verify: rewrite tests print `issues 0`.
- [ ] T005 Wire accept, dismiss, later, the near match switch and its pass (`app/native/sources/native-app/controller.swift`). Verify: action tests print `issues 0`.
- [ ] T006 Build the review view (`app/native/sources/native-app/dictionary-review-view.swift`). Verify: view tests print `issues 0`.
- [ ] T007 Add the view switch, bar and keys (`app/native/sources/native-app/dictionary-view.swift`). Verify: key tests print `issues 0`.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T008 Sweep widths and zoom steps (`app/native/tests/transcriber-tests`). Verify: layout tests print `issues 0`.
- [ ] T009 Measure the budget (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: no figure is worse.
- [x] T010 Write the pictures (`app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift`). Verify: the named states exist.
- [ ] T011 Update documents and changelog (`app/`). Verify: all checkers print `violations=0`.
- [x] T012 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`.
- [ ] T013 Ask the operator to try it in the next installed version (`implementation-summary.md`). Verify: the answer is quoted there.
- [ ] T014 Run the drawing loop of the parent spec for `dictionary-2` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 014` prints `RESULT: PASSED`.
- [ ] T015 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`.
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

- [ ] CHK-010 [P0] `scripts/checks/convention_check.py app` prints `violations=0`
- [ ] CHK-011 [P0] The compile log holds no error
- [ ] CHK-012 [P1] Comments explain the durable why and name no packet or task
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] The suites named in `plan.md` print `issues 0`
- [ ] CHK-021 [P0] Tests use a store of their own, never the library of the app
- [ ] CHK-022 [P1] Narrow windows, zoom steps, empty, long and many are tested
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [ ] CHK-030 [P0] No name, detail, word or sentence of a library is written to a log
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [ ] CHK-040 [P1] Changelog, catalog, playbook and design system describe the change as built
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
| P0 Items | 7 | 0/7 |
| P1 Items | 4 | 0/4 |
| P2 Items | 0 | 0/0 |

**Verification Date**: 2026-12-26, lane runs r1 and r2 built the app and drew the pictures at issues 0 and ran no suites under Code First. The suites of the changed files are written and compiled, and the joined run proves them. T013 and T014 stay open for the operator and the independent reviewer.
<!-- /ANCHOR:summary -->

---

