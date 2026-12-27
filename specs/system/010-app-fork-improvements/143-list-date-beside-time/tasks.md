---
title: "Tasks: Show the date beside the time in every meeting row"
description: "Tasks for the date beside the time."
trigger_phrases:
  - "list date beside time tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Show the date beside the time in every meeting row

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

- [x] T001 List every place that draws a meeting row and every test that pins its time (`app/native/sources/native-app/meetings-list-layout.swift`). Verify: the list stands in `implementation-summary.md`. Evidence: the inventory stands in `implementation-summary.md`. [VERIFIED_AT:87afbc09e:430e99a901cd]
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T002 Add the column kind for date and time with its samples (`app/native/sources/native-app/design-system/molecules/list-row.swift`). Verify: the list row suite prints `issues 0`. Evidence: the column and its 12 hour and midnight checks stand in `DesignSystemMoleculeTests`. The suites run on the joined version. [VERIFIED_AT:1cc97993e:1a9d39e9d2a1]
- [x] T003 Fill it for every meeting row and remove the unused option (`app/native/sources/native-app/meetings-list-layout.swift`). Verify: `grep -rn includesDay app/native` prints nothing. Evidence: the option and `datedStart` are gone and `accessories` fills the day and time column. [VERIFIED_AT:1cc97993e:7a2a38265495]
- [x] T004 Keep the time beside the day in folder rows (`app/native/sources/native-app/folders-page.swift`). Verify: the folder browser suite prints `issues 0`. Evidence: the Folders page has one Date and time column. The suites run on the joined version. [VERIFIED_AT:1cc97993e:edd49f8272b4]
- [x] T005 Move meeting rows of the activity list to the column (`app/native/sources/native-app/activity-list-layout.swift`). Verify: the activity suite prints `issues 0`. Evidence: meeting rows take the column through `MeetingsListLogic.accessories`. The suites run on the joined version. [VERIFIED_AT:1cc97993e:b9cb59bd428e]
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T006 Compile and run the list, folder, activity, search and resize suites (`app/native/tests/transcriber-tests/`). Verify: the run prints `issues 0`. Evidence: the lane run compiles app and tests. The suites did not run under code first and run once on the joined version.
- [x] T007 Look at the pictures at 100 and 150 percent (`app/native/tests/transcriber-tests/`). Verify: no date is cut and every title keeps readable words. Evidence: the pictures of the lane run stand in the report folder and each one was looked at. [VERIFIED_AT:1cc97993e:29620d15a997]
- [x] T008 Update documents and changelog (`app/`). Verify: all checkers print `violations=0`. Evidence: feature catalog and the list row and folder tree row component pages and one changelog line describe the column as built. [VERIFIED_AT:87afbc09e:db73d5184e92]
- [x] T009 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`. Evidence: the strict validation prints `RESULT: PASSED` with no errors and no warnings. [VERIFIED_AT:87afbc09e:ed66feb30ad6]
- [ ] T010 Ask the operator about the rows in the next installed version (`implementation-summary.md`). Verify: the answer is quoted there.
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

- [ ] CHK-020 [P0] The list, folder, activity and resize suites print `issues 0`
- [ ] CHK-021 [P1] A 12 hour and a 24 hour region are tested
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [ ] CHK-030 [P0] No meeting title or person is written to a log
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
| P0 Items | 6 | 0/6 |
| P1 Items | 4 | 0/4 |
| P2 Items | 0 | 0/0 |

**Verification Date**: none, nothing is built
<!-- /ANCHOR:summary -->

---
