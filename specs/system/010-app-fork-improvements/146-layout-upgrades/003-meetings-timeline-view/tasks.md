---
title: "Tasks: Phase 3: meetings-timeline-view"
description: "Ordered tasks of phase 3, built and drawn with the Timeline budget steps measured."
trigger_phrases:
  - "meetings timeline view tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Phase 3: meetings-timeline-view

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

`F <Suite>` in a Verify line means the filtered test command of `app/maintenance/README.md`, section 3, with that suite as the filter.
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 List every use of the view mode (`app/native/sources/native-app/meetings-list-layout.swift`). Verify: the list stands in `implementation-summary.md`.
- [ ] T002 Measure the budget on the head after phase 030 (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: the numbers stand in `implementation-summary.md`.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T003 Write the layout rules for weeks, days, lanes and figures (`app/native/sources/native-app/meetings-timeline-layout.swift`). Verify: timeline layout tests print `issues 0`.
- [ ] T004 Add the Timeline view mode (`app/native/sources/native-app/meetings-list-layout.swift`). Verify: `F FolderBrowserTests` prints `issues 0`.
- [ ] T005 Build the view with axis, rows and cards (`app/native/sources/native-app/meetings-timeline-view.swift`). Verify: behaviour tests print `issues 0`.
- [ ] T006 Wire choice, menu, Join, Stop, the pane and the hidden strip (`app/native/sources/native-app/meetings-view.swift`). Verify: `F FolderBrowserTests` and `F TodayOverviewTests` print `issues 0`.
- [ ] T007 Add empty states, older matches, keys, VoiceOver and narrow widths (`app/native/sources/native-app/meetings-timeline-view.swift`). Verify: accessibility and width tests print `issues 0`.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T008 Add Timeline steps to the budget and compare (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: no step costs more than in T002.
- [x] T009 Draw the pictures at 100, 150 and 200 percent and at the least window (`app/native/tests/transcriber-tests/meetings-state-shots.swift`). Verify: every state has a picture and matches the drawing.
- [x] T010 Update catalog, playbook, design system and changelog (`app/feature-catalog/meetings-library/folder-browser.md`). Verify: all checkers print `violations=0`.
- [ ] T011 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`.
- [ ] T012 Ask the operator to try the view in the next installed version (`implementation-summary.md`). Verify: the answer is quoted there.
- [ ] T013 Run the drawing loop of the parent spec for `meetings-6`, `meetings-7` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 003` prints `RESULT: PASSED`.
- [ ] T014 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`.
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
- [ ] CHK-003 [P1] Every use of the view mode is listed
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] `python3 -I scripts/checks/convention_check.py app` prints `violations=0`
- [x] CHK-011 [P0] The compile log holds no error
- [x] CHK-012 [P1] Comments explain the durable why and name no packet or task
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] The browser, timeline, band, resize and performance suites print `issues 0`
- [ ] CHK-021 [P0] Tests use a store of their own, never the settings of the app
- [ ] CHK-022 [P1] The edge cases of `spec.md` are tested
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [ ] CHK-030 [P0] No meeting title or person is written to a log
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [ ] CHK-040 [P1] Changelog, feature catalog, playbook and design system describe the change as built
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
| P1 Items | 5 | 0/5 |
| P2 Items | 0 | 0/0 |

**Verification Date**: none, nothing is built
<!-- /ANCHOR:summary -->
