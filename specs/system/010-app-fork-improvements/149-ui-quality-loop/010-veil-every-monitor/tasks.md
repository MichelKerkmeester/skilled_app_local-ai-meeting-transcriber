---
title: "Tasks: The full screen meeting reminder covers every monitor"
description: "Ordered tasks for veil-every-monitor."
trigger_phrases:
  - "veil every monitor tasks"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: The full screen meeting reminder covers every monitor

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

- [ ] T001 Read `meeting-now-overlay.swift`, `controller.swift`, `veil-keyboard.swift` and `meeting-now-overlay-tests.swift` whole (lane notes). Verify: the notes name the active display pick, the single panel, the keyboard rule and the test routes.
- [ ] T002 Write the failing tests first: six frames give six panels, act on the third closes all six, one key panel, display added and removed while shown, alert keeps the keyboard, dashboard on any covered display counts as covered, display move and resize, no screens and return, open and close six 200 times (`meeting-now-overlay-tests.swift`). Verify: every named test fails on the present code.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T003 Add one small owner for the set (`veil-displays.swift`): one panel per display in `NSScreen.screens`, mirrored displays once, same turn show, show, hide and covered frames. Verify: six frames give six panels and hide frees all.
- [ ] T004 Give every display the same background and same full card with working buttons; fit each card to its display size, scale, portrait and small size (`meeting-now-overlay.swift`). Verify: panel count and per-display fit tests pass.
- [ ] T005 Keep state shared in AppState and make capture mode chosen on one card show on all; any action on any card, or Escape, closes all at once (`meeting-now-overlay.swift`, `controller.swift`). Verify: shared state and close all tests pass.
- [ ] T006 Exactly one panel holds the keyboard: pointer display at start, then clicked panel; others never take the key back; Tab, Escape and key gate work on the key panel and Escape is handled once (`meeting-now-overlay.swift`, `veil-keyboard.swift`). Verify: one key panel and Escape once tests pass.
- [ ] T007 Judge covered windows and outside clicks against all veil frames in `covers`, `VeilKeyboardRule.frame` and `tells`, `meetingNowPresentationBlockedByDialog` and `updateMeetingNowDashboardCoverage`; alert and macOS password prompt keep keyboard (`veil-keyboard.swift`, `controller.swift`, `dashboard-root-view.swift`). Verify: covered window, alert and dashboard coverage tests pass.
- [ ] T008 Handle displays that come, go, move or change size while the veil is up; when key display goes another takes key; no veil on gone display; no screens for a moment does not crash and veil returns with first screen while meeting is due (`veil-displays.swift`, `meeting-now-overlay.swift`). Verify: display add, remove, move, resize and no-screen tests pass.
- [ ] T009 Moving artwork runs only on key panel, others stand still until key; countdown on all; one sound, one VoiceOver announcement, one timer for the set. Verify: cost sharing tests pass and CPU and drawing times with 1 and 6 panels are recorded.
- [ ] T010 Hiding frees all panels: views, monitors, observers and timers; open and close six 200 times leaves nothing behind. Verify: leak count test passes.
- [ ] T011 Keep theme preview in Settings and connector theme tools unchanged; update "covers the active display" and like sentences in component page, layer page, feature catalog, playbook and Settings copy; draw the six display sheet at 100 and 150 percent into `live/veil/sheet.png` and open it. Verify: doc checkers print `violations=0` and the sheet is looked at.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T012 Run the order suites and record them (`receipt.py write veil <run folder>`). Verify: `MeetingNow|Veil|Overlay|MeetingNotification|SettingsWindow|DesignSystem|Convention` suites print `issues 0` and `verify_item.py veil` prints PASS.
- [ ] T013 Measure CPU and drawing time with 1 and 6 panels and put both in the report under the numbers; put changelog lines under Changelog. Verify: the report names both numbers and the changelog lines.
- [ ] T014 Validate this packet (`spec.md`). Verify: `validate.sh specs/system/010-app-fork-improvements/149-ui-quality-loop/010-veil-every-monitor --strict --quiet` prints `RESULT: PASSED`.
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
- [ ] CHK-022 [P1] Pictures at 100 and 150 percent are drawn and looked at. Evidence: `live/veil/sheet.png` and the report
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security
- [ ] CHK-030 [P0] Tests use invented displays and an invented library only and never the operator's data. Evidence: test fixture setup
- [ ] CHK-031 [P0] No meeting, recording, template or setting is deleted or changed. Evidence: no data write in the change
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [ ] CHK-040 [P0] Documents named by the order follow in the same change. Evidence: checkers print `violations=0`
- [ ] CHK-041 [P1] The lane report names findings, sheet, tests, measurements and choices. Evidence: the lane report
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
