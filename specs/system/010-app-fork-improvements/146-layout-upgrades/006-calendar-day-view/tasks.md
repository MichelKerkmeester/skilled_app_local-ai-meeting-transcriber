---
title: "Tasks: Calendar day with the hours and the preparation"
description: "Ordered tasks for calendar day view."
trigger_phrases:
  - "calendar day view tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Calendar day with the hours and the preparation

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

- [x] T001 List every switch over the destinations and every test that pins the sidebar rows (`app/native/sources/native-app/sidebar-order.swift`). Verify: the list stands in `plan.md`. [VERIFIED_AT:bcfeb9b5d:2244c8d62e97]
- [x] T002 Check that the merge rule runs on a second set of answers without writing shared state (`app/native/sources/native-app/calendar-meetings.swift`). Verify: the finding stands in `plan.md`. [VERIFIED_AT:bcfeb9b5d:cb276d82d36d]
- [x] T003 Measure Meetings page scroll and resize on the present head (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: the numbers stand in `implementation-summary.md`. [VERIFIED_AT:bcfeb9b5d:a4589231700b]
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T004 Pin every present page key in a test for the default and reordered sidebars before any change (`app/native/tests/transcriber-tests/sidebar-layout-tests.swift`). Verify: the new test prints `issues 0` on the present head. [VERIFIED_AT:bcfeb9b5d:e63b2c2abb80]
- [x] T005 Add the calendar destination after Meetings with section, label, icon, saved order rule, count and Command 8 outside the row count (`app/native/sources/native-app/sidebar-order.swift`). Verify: the sidebar suites print `issues 0`. [VERIFIED_AT:bcfeb9b5d:2d202097b297]
- [x] T006 Show the count on the row and handle the destination in every switch (`app/native/sources/native-app/design-system/organisms/sidebar-view.swift`). Verify: the build holds no error and the sidebar pictures show the row. [VERIFIED_AT:bcfeb9b5d:758a69965a0c]
- [x] T007 Read Mac events for a range and merge the accounts apart from the upcoming lists (`app/native/sources/native-app/calendar-range-query.swift`). Verify: its tests print `issues 0`. [VERIFIED_AT:bcfeb9b5d:c74587d4c638]
- [x] T008 Add a Google range call that leaves the window cache alone (`app/native/sources/native-app/google-calendar-client.swift`). Verify: `google-calendar-tests.swift` prints `issues 0`. [VERIFIED_AT:bcfeb9b5d:edd89ccd61cb]
- [x] T009 Add the meetings of a range to the store (`app/native/sources/transcriber-core/dictation-store.swift`). Verify: the store test prints `issues 0`. [VERIFIED_AT:bcfeb9b5d:fd2ee97ac2eb]
- [x] T010 Write the page model (`app/native/sources/native-app/calendar-page-model.swift`). Verify: `calendar-page-model-tests.swift` prints `issues 0`. [VERIFIED_AT:bcfeb9b5d:366568d36253]
- [x] T011 Draw the page bar and day view (`app/native/sources/native-app/calendar-page-view.swift`). Verify: the first picture matches the drawing. [VERIFIED_AT:bcfeb9b5d:724ba5ba1522]
- [x] T012 Add the date picker (`app/native/sources/native-app/design-system/organisms/date-field.swift`). Verify: the date field suite prints `issues 0`. [VERIFIED_AT:bcfeb9b5d:f576a1ce7c8a]
- [x] T013 Wire the Calendar button, the Actions row, keys, join, open and task save (`app/native/sources/native-app/controller.swift`). Verify: the calendar suites print `issues 0`. [VERIFIED_AT:bcfeb9b5d:8bff5b644cf0]
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T014 Compare the upcoming lists before and after opening the page (`app/native/tests/transcriber-tests/calendar-page-model-tests.swift`). Verify: no difference. [VERIFIED_AT:bcfeb9b5d:7a1afbd27b6d]
- [x] T015 Sweep widths and zoom steps (`app/native/tests/transcriber-tests/window-resize-page-widths-tests.swift`). Verify: `issues 0`. [VERIFIED_AT:bcfeb9b5d:3e63cf017d10]
- [x] T016 Measure again (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: no step costs more. [VERIFIED_AT:bcfeb9b5d:44dbc8c1772f]
- [x] T017 Run the picture run (`app/native/tests/transcriber-tests/calendar-page-state-shots.swift`). Verify: one picture per state. [VERIFIED_AT:bcfeb9b5d:f7bb55b81537]
- [x] T018 Update catalog, playbook, design system and changelog (`app/changelog`). Verify: all checkers print `violations=0`. [VERIFIED_AT:bcfeb9b5d:9f2e89d877f8]
- [x] T019 Validate this packet (`spec.md`). Verify: `RESULT: PASSED`. [VERIFIED_AT:bcfeb9b5d:0d5f35bcfb87]
- [ ] T020 Run the drawing loop of the parent spec for `today-1`, `today-4`, `today-5` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 006` prints `RESULT: PASSED`.
- [x] T021 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`. [VERIFIED_AT:bcfeb9b5d:0df0625c67c8]
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [ ] All tasks marked `[x]` (T020 stays open for the reviewer and the operator)
- [x] No `[B]` blocked tasks remaining [VERIFIED_AT:bcfeb9b5d:dfdf9422c311]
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

- [x] CHK-001 [P0] Requirements documented in spec.md [VERIFIED_AT:bcfeb9b5d:6b81ec863404]
- [x] CHK-002 [P0] Technical approach defined in plan.md [VERIFIED_AT:bcfeb9b5d:d316328cc723]
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] `python3 -I scripts/checks/convention_check.py app` prints `violations=0` [VERIFIED_AT:bcfeb9b5d:8ffb86685920]
- [x] CHK-011 [P0] The compile log holds no error [VERIFIED_AT:bcfeb9b5d:127793430ae0]
- [x] CHK-012 [P1] Comments explain the durable why and name no packet or task [VERIFIED_AT:bcfeb9b5d:ffd352dc97ec]
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [x] CHK-020 [P0] The calendar, sidebar, Today band, date field, account client and performance suites print `issues 0` [VERIFIED_AT:bcfeb9b5d:7a2f46975327]
- [x] CHK-021 [P0] Tests use a store of their own, never the library or the settings of the app [VERIFIED_AT:bcfeb9b5d:24c0e04e2a42]
- [x] CHK-022 [P1] No access, no meetings, overlaps, odd hours and many cards are tested [VERIFIED_AT:bcfeb9b5d:7396eb00127f]
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No meeting title, transcript text or person is written to a log [VERIFIED_AT:bcfeb9b5d:4494a5868170]
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Changelog, catalog, playbook and design system describe the change as built [VERIFIED_AT:bcfeb9b5d:8e24a3f172e3]
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Logs and trial pictures live outside the tracked tree [VERIFIED_AT:bcfeb9b5d:7ea6e5a38791]
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|----------|-------|----------|
| P0 Items | 7 | 7/7 |
| P1 Items | 4 | 4/4 |
| P2 Items | 0 | 0/0 |

**Verification Date**: 2026-12-28, paperwork pass against joined-36 (see implementation-summary.md)
<!-- /ANCHOR:summary -->

---

