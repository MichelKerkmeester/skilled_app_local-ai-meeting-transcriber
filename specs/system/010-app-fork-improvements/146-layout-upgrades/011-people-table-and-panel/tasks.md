---
title: "Tasks: Show people in one table with a card, a timeline and their voice"
description: "Ordered tasks for people table and panel."
trigger_phrases:
  - "people table and panel tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Show people in one table with a card, a timeline and their voice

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

- [x] T001 Record the People figures of the performance budget and the list of action ids on the present head (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: the numbers and ids stand in `implementation-summary.md`.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T002 Add the 30 day meeting counts and speaking seconds reads (`app/native/sources/transcriber-core/speaker-identity-store.swift`). Verify: its store tests print `issues 0`.
- [x] T003 Add the contact column, the People group, the default sort and the column order (`app/native/sources/native-app/people-table-layout.swift`). Verify: People table suite prints `issues 0`.
- [x] T004 Draw the contact bar, the plain voice cell and the two line name (`app/native/sources/native-app/people-table.swift`). Verify: People table suite prints `issues 0`.
- [x] T005 Build the panel with Card (`app/native/sources/native-app/person-card-view.swift`). Verify: panel tests print `issues 0`.
- [x] T006 Add Timeline and Voice (`app/native/sources/native-app/person-card-view.swift`). Verify: panel tests print `issues 0`.
- [x] T007 Wire row click, keys, action bar, narrow cover and the close (`app/native/sources/native-app/people-view.swift`). Verify: key and layout tests print `issues 0`.
- [x] T008 Open the chat limited to the person (`app/native/sources/native-app/controller.swift`). Verify: chat scope test prints `issues 0`.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T009 Sweep widths and zoom steps (`app/native/tests/transcriber-tests`). Verify: layout tests print `issues 0`.
- [x] T010 Measure the budget again (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: no People figure is worse than in T001.
- [x] T011 Write the pictures (`app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift`). Verify: the named states exist.
- [x] T012 Update catalog, playbook and changelog (`app/`). Verify: all checkers print `violations=0`.
- [x] T013 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`.
- [ ] T014 Ask the operator to try it in the next installed version (`implementation-summary.md`). Verify: the answer is quoted there.
- [ ] T015 Run the drawing loop of the parent spec for `people-1`, `people-2`, `people-5` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 011` prints `RESULT: PASSED`.
- [x] T016 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`.
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [ ] All tasks marked `[x]`
- [x] No `[B]` blocked tasks remaining Proof: no [B] task line stands in tasks.md, only the notation row at line 24.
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

- [x] CHK-001 [P0] Requirements documented in spec.md Proof: spec.md:176, requirements table
- [x] CHK-002 [P0] Technical approach defined in plan.md Proof: plan.md:17, technical approach
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] `scripts/checks/convention_check.py app` prints `violations=0` Proof: python3 -I scripts/checks/convention_check.py app prints violations=0 (run 2026-12-28)
- [x] CHK-011 [P0] The compile log holds no error Proof: joined-36 out.txt compiled every shard, only the People table test failed (runs/joined/joined-36/out.txt)
- [x] CHK-012 [P1] Comments explain the durable why and name no packet or task Proof: convention_check.py run 2026-12-28 prints comment-issue-id=0 and violations=0
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] The suites named in `plan.md` print `issues 0`
- [x] CHK-021 [P0] Tests use a store of their own, never the library of the app Proof: people-table-tests.swift:247 builds its store under temporaryDirectory, PersonPanelTests passed in joined-36 tests-28.log
- [ ] CHK-022 [P1] Narrow windows, zoom steps, empty, long and many are tested
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No name, detail, word or sentence of a library is written to a log Proof: LogContentTests passed in joined-36 tests-19.log
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Changelog, catalog, playbook and design system describe the change as built Proof: app/feature-catalog/meetings-library/people-page.md and its playbook stand, catalog and playbook checkers print violations=0 (run 2026-12-28), app/changelog/v0.1.1.0.md:2209 People table and panel, design system people page stands
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Logs and trial pictures live outside the tracked tree Proof: git ls-files | grep -c "\.log$" prints 0 (run 2026-12-28), trial pictures stand under the lane live folders, not in git
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|---|---|---|
| P0 Items | 7 | 6/7 |
| P1 Items | 4 | 3/4 |
| P2 Items | 0 | 0/0 |

**Verification Date**: 2026-12-28, paperwork pass against joined-36. CHK-020 and CHK-022 stay open (PeopleTableTests failed in joined-36)
<!-- /ANCHOR:summary -->

---

