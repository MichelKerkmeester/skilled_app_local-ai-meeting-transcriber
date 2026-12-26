---
title: "Tasks: Phase 2: meetings-day-timeline"
description: "Ordered tasks of phase 2, all open."
trigger_phrases:
  - "meetings day timeline tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Phase 2: meetings-day-timeline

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

- [x] T001 Map each band test to the function table (`app/native/tests/transcriber-tests/today-band-tests.swift`). Verify: the map stands in `implementation-summary.md`.
- [x] T002 Measure the budget on the present head (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: the numbers stand in `implementation-summary.md`.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T003 Write the layout rules for hours, frames, lanes, overflow and stops (`app/native/sources/native-app/meetings-today-timeline-layout.swift`). Verify: `F TodayTimelineLayoutTests` prints `issues 0`.
- [x] T004 Add the stored row count (`app/native/sources/native-app/models.swift`). Verify: config tests print `issues 0`.
- [x] T005 Draw the axis, the now line and the two row cards in the band (`app/native/sources/native-app/meetings-today-overview.swift`). Verify: `F TodayBandCalendarTests`, `F TodayBandPageTests` and `F TodayInterruptedCardTests` prints `issues 0`.
- [x] T006 Draw one row and the header group with Join or Stop (`app/native/sources/native-app/meetings-today-overview.swift`). Verify: `F TodayBandCalendarTests`, `F TodayBandPageTests` and `F TodayInterruptedCardTests` prints `issues 0`.
- [x] T007 Order the selection by start time and keep the menus and keys (`app/native/sources/native-app/meetings-list-layout.swift`). Verify: `F TranscriberListSelectionTests` prints `issues 0`.
- [x] T008 Take the divider of packet 144 or build it, then add snap, double click, arrows and VoiceOver (`app/native/sources/native-app/design-system/molecules/pane-divider.swift`). Verify: divider and accessibility tests print `issues 0`.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T009 Compare the budget and the resize steps (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: no step costs more than in T002.
- [x] T010 Draw the pictures at 100, 150 and 200 percent and at the least window (`app/native/tests/transcriber-tests/today-state-shots.swift`). Verify: every state has a picture and matches the drawing.
- [x] T011 Update catalog, playbook, design system and changelog (`app/feature-catalog/meetings-library/today-overview.md`). Verify: all checkers print `violations=0`.
- [x] T012 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`.
- [ ] T013 Ask the operator to pull the edge in the next installed version (`implementation-summary.md`). Verify: the answer is quoted there.
- [ ] T014 Run the drawing loop of the parent spec for `meetings-1`, `meetings-2`, `meetings-3`, `meetings-5` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 002` prints `RESULT: PASSED`.
- [x] T015 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`.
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
- [ ] CHK-003 [P1] Each band test is mapped to a function
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [ ] CHK-010 [P0] `python3 -I scripts/checks/convention_check.py app` prints `violations=0`
- [ ] CHK-011 [P0] The compile log holds no error
- [ ] CHK-012 [P1] Comments explain the durable why and name no packet or task
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] The band, list layout, resize and performance suites print `issues 0`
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
| P0 Items | 7 | 7/7 |
| P1 Items | 5 | 4/5 |
| P2 Items | 0 | 0/0 |

**Verification Date**: 2026-12-26, lane runs `build5` and `joined-1`. The operator pull and the drawing review stay open
<!-- /ANCHOR:summary -->
