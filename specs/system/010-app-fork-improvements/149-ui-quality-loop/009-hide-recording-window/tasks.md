---
title: "Tasks: The floating recording window can be hidden during a meeting"
description: "Ordered tasks for hide-recording-window."
trigger_phrases:
  - "hide-recording-window tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: The floating recording window can be hidden during a meeting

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

**Task Format**: `T### [P?] Description (file path). Verify: <command> prints <expected output>`.
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [ ] T001 Read the seven named files and write the six failing tests of the order (`settings-definitions.swift`, `floating-indicator-controller.swift`, tests). Verify: the tests fail on the present code.
- [ ] T002 Note the three warnings and the stop question and countdown that must show while hidden (lane notes). Verify: each is named and tested.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T003 Add the three forms with the dot plate (at least 24 points to hit, red mark, amber paused) and its drag place (`floating-indicator-controller.swift`, `meeting-recorder-view.swift`). Verify: dot tests pass.
- [ ] T004 Add the hide button on card heading row and line, context menu Hide and Show, and Keep shown on the card (`meeting-recorder-view.swift`). Verify: hide and Keep shown tests pass.
- [ ] T005 Implement hover in and out over the dot, click opens card at once, pointer passing does not, and leaving returns to dot (`floating-indicator-controller.swift`). Verify: hover and click tests pass.
- [ ] T006 Keep live transcript closed from dot and add Show transcript in the card (`floating-meeting-transcript-panel.swift`). Verify: transcript tests pass.
- [ ] T007 Show warnings, stop question and automatic countdown from hidden and return to dot; hit test lets clicks through outside dot; panel never takes focus (`floating-indicator-controller.swift`). Verify: warning, click-through and focus tests pass.
- [ ] T008 Add the During a meeting setting, config key, settings CLI, search words, Actions entry, menu bar command and Command-K command (`settings-definitions.swift`, `settings-section-list.swift`, `status-bar-controller.swift`, CLI). Verify: config loads and saves, setting acts during a meeting, commands show while recording.
- [ ] T009 Apply wings removal with dot under notch, VoiceOver label with time, keyboard reach and Reduce motion; hand pointer on dot and buttons (`notch-indicator-controller.swift`, shared pointer). Verify: VoiceOver, keyboard and motion tests pass.
- [ ] T010 Draw the pictures sheet `live/hide/sheet.png` and open it; update feature catalog, playbook, settings CLI, component pages and changelog lines in the report. Verify: pictures looked at and checkers print `violations=0`.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T011 Run the order suites and record them (`receipt.py write hide <run folder>`). Verify: `Float|Notch|Indicator|Recorder|LiveTranscript|Settings|StatusBar|Menu|DesignSystem|Convention` suites print `issues 0` and `verify_item.py hide` prints PASS.
- [ ] T012 Validate this packet (`spec.md`). Verify: `validate.sh specs/system/010-app-fork-improvements/149-ui-quality-loop/009-hide-recording-window --strict --quiet` prints `RESULT: PASSED`.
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

- [ ] CHK-001 [P0] Requirements documented in `spec.md`. Evidence: `spec.md` section 4
- [ ] CHK-002 [P0] Technical approach defined in `plan.md`. Evidence: `plan.md` section 3
- [ ] CHK-003 [P1] Failing-first tests written before the repair. Evidence: the order suites fail on the present code
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [ ] CHK-010 [P0] `scripts/checks/convention_check.py app` prints `violations=0`. Evidence: its output
- [ ] CHK-011 [P0] The build and touched suites print `issues 0`. Evidence: the recorded run
- [ ] CHK-012 [P1] Comments give the durable why and name no packet or task. Evidence: convention checker
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] The order suites print `issues 0`. Evidence: the recorded receipt run
- [ ] CHK-021 [P0] Every named fault has a test that fails on the present code. Evidence: the failed-first run
- [ ] CHK-022 [P1] Pictures at 100 and 150 percent are drawn and looked at. Evidence: pictures and the report
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security
- [ ] CHK-030 [P0] Tests use an invented library only and never the operator's data. Evidence: test fixture setup
- [ ] CHK-031 [P0] No meeting, recording, template or setting is deleted or changed. Evidence: no data write in the change
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [ ] CHK-040 [P0] Documents named by the order follow in the same change. Evidence: checkers print `violations=0`
- [ ] CHK-041 [P1] The lane report names findings, pictures, tests and choices. Evidence: the lane report
- [ ] CHK-042 [P1] No private picture or real name stands in a tracked file. Evidence: scan of the change
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization
- [ ] CHK-050 [P1] Logs and trial pictures stay outside the tracked tree. Evidence: `git status --short`
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|---|---|---|
| P0 Items | 9 | 0/9 |
| P1 Items | 6 | 0/6 |
| P2 Items | 0 | 0/0 |

**Verification Date**: Pending
<!-- /ANCHOR:summary -->

---
