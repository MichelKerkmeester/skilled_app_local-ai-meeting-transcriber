---
title: "Tasks: Show every dictionary word with its category, what it was heard as and its corrections"
description: "Ordered tasks for dictionary words."
trigger_phrases:
  - "dictionary words tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Show every dictionary word with its category, what it was heard as and its corrections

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

- [x] T001 Record the dictionary budget figures and action ids on the present head (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: they stand in `implementation-summary.md`. [VERIFIED_AT:39471b96a:200f8605d1f7]
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T002 Add the optional category and keep it through config, import and export (`app/native/sources/transcriber-core/custom-word-matcher.swift`). Verify: config and import tests print `issues 0`. [VERIFIED_AT:39471b96a:e5ce591f6a46]
- [x] T003 Add the correction record and its cleanup (`app/native/sources/transcriber-core/dictionary-correction-log.swift`). Verify: record tests print `issues 0`. [VERIFIED_AT:39471b96a:a62b7cafade8]
- [x] T004 Record replacements from meetings, imports and dictations (`app/native/sources/native-app/controller.swift`). Verify: record tests print `issues 0`. [VERIFIED_AT:39471b96a:92eea4c9e4a3]
- [x] T005 Group, filter and sort by written form (`app/native/sources/transcriber-core/dictionary-browser.swift`). Verify: browser suite prints `issues 0`. [VERIFIED_AT:39471b96a:8d7076da71c2]
- [x] T006 Show the new columns and chips (`app/native/sources/native-app/dictionary-view.swift`). Verify: table suite prints `issues 0`. [VERIFIED_AT:39471b96a:dada6f73a903]
- [x] T007 Build the pane with sentences and editing (`app/native/sources/native-app/dictionary-word-detail-view.swift`). Verify: pane tests print `issues 0`. [VERIFIED_AT:39471b96a:4fe9c00d4c8c]
- [x] T008 Move filters and sort into Actions (`app/native/sources/native-app/dictionary-view.swift`). Verify: action id test prints `issues 0`. [VERIFIED_AT:39471b96a:27e3bef24cfb]
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T009 Sweep widths and zoom steps (`app/native/tests/transcriber-tests`). Verify: layout tests print `issues 0`. [VERIFIED_AT:39471b96a:e82dd80850f4]
- [x] T010 Measure the budget again (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: no figure is worse. [VERIFIED_AT:39471b96a:e0c6c83818c2]
- [x] T011 Write the pictures (`app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift`). Verify: the named states exist. [VERIFIED_AT:39471b96a:db58f71f2cab]
- [x] T012 Update documents and changelog (`app/`). Verify: all checkers print `violations=0`. [VERIFIED_AT:39471b96a:06276f60f5fc]
- [x] T013 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`. [VERIFIED_AT:39471b96a:ad50cafe8f87]
- [ ] T014 Ask the operator to try it in the next installed version (`implementation-summary.md`). Verify: the answer is quoted there.
- [ ] T015 Run the drawing loop of the parent spec for `dictionary-1` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 013` prints `RESULT: PASSED`.
- [x] T016 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`. [VERIFIED_AT:39471b96a:902051375e21]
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

- [x] CHK-001 [P0] Requirements documented in spec.md [VERIFIED_AT:39471b96a:6b81ec863404]
- [x] CHK-002 [P0] Technical approach defined in plan.md [VERIFIED_AT:39471b96a:d316328cc723]
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] `scripts/checks/convention_check.py app` prints `violations=0` [VERIFIED_AT:39471b96a:bd9862cdfc1d]
- [x] CHK-011 [P0] The compile log holds no error [VERIFIED_AT:39471b96a:127793430ae0]
- [x] CHK-012 [P1] Comments explain the durable why and name no packet or task [VERIFIED_AT:39471b96a:ffd352dc97ec]
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [x] CHK-020 [P0] The suites named in `plan.md` print `issues 0` [VERIFIED_AT:39471b96a:f3ded4f0ad2a]
- [x] CHK-021 [P0] Tests use a store of their own, never the library of the app [VERIFIED_AT:39471b96a:373d5cf4f2a5]
- [x] CHK-022 [P1] Narrow windows, zoom steps, empty, long and many are tested [VERIFIED_AT:39471b96a:f31e4daf2e78]
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No name, detail, word or sentence of a library is written to a log [VERIFIED_AT:39471b96a:5e49b64fe974]
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Changelog, catalog, playbook and design system describe the change as built [VERIFIED_AT:39471b96a:8e24a3f172e3]
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Logs and trial pictures live outside the tracked tree [VERIFIED_AT:39471b96a:7ea6e5a38791]
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|---|---|---|
| P0 Items | 7 | 7/7 |
| P1 Items | 4 | 4/4 |
| P2 Items | 0 | 0/0 |

**Verification Date**: 2026-12-26, lane run r6 on the uncommitted tree and run r7 on the committed tree, and repair round lane run repairfinal2 on commit 39471b96a, which built and drew 18 pictures at issues 0 and ran no suites under Code First. T014 and T015 stay open for the operator and the independent reviewer.
<!-- /ANCHOR:summary -->

---

