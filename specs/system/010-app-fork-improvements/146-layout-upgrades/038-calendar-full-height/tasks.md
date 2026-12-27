---
title: "Tasks: Calendar day, week and month fill the window"
description: "The model rules, the shared pane parts, the three views, the tests and the pictures."
trigger_phrases:
  - "calendar full height tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Calendar day, week and month fill the window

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

- [x] T001 Trim the hour window and count recorded, live and coming blocks apart (`calendar-page-model.swift`). Verify: the suite holds the trimmed window case
- [x] T002 Add the filled hour height, the block height with its next block stop and the text levels at a zoom (`calendar-page-model.swift`). Verify: the suite holds the hour height and level cases
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T003 Enrich every block and put every block colour in the one palette (`calendar-page-model.swift`). Verify: the suite holds the enrichment case
- [x] T004 Add the shared close button and the top actions variant (`close-button.swift`, `detail-pane.swift`, `pane-divider.swift`). Verify: a pane with the variant draws no foot
- [x] T005 Draw seven equal week columns with day totals, filled hours and the chip rule (`calendar-week-view.swift`). Verify: the suite holds the equal columns and chip cases
- [x] T006 Mark today by its number only in the month, put the hover on the number, and make the more line and meeting lines open the day (`calendar-month-view.swift`). Verify: the suite holds the month press case
- [x] T007 Draw the full width day timeline and stand the meeting pane closed until a click (`calendar-page-view.swift`, `calendar-detail-pane.swift`). Verify: the day and week pictures stand beside their drawings
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T008 Sweep the probes at widths and zoom steps (`calendar-page-model-tests.swift`). Verify: `issues 0` on the joined run.
- [ ] T009 Run the picture run (`calendar-page-state-shots.swift`). Verify: one picture per drawn state, each opened beside its drawing.
- [ ] T010 Update the feature catalogue, the playbook and the design system (`app/design-system`). Verify: the lane checker prints no FAIL and the design checks print issues 0.
- [x] T011 Validate this packet (`spec.md`). Verify: `RESULT: PASSED`.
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

- [ ] CHK-010 [P0] `python3 -I scripts/checks/convention_check.py app` prints `violations=0`
- [ ] CHK-011 [P0] The compile log holds no error
- [ ] CHK-012 [P1] Comments explain the durable why and name no packet or task
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] The calendar page and date field suites print `issues 0` on the joined run
- [ ] CHK-021 [P0] Tests use a store of their own, never the library or the settings of the app
- [ ] CHK-022 [P1] Empty day, empty week, six week month, many entries and long names are tested
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [ ] CHK-030 [P0] No meeting title, transcript text or person is written to a log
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
|----------|-------|----------|
| P0 Items | 7 | 0/7 |
| P1 Items | 4 | 0/4 |
| P2 Items | 0 | 0/0 |

**Verification Date**: none, nothing is built
<!-- /ANCHOR:summary -->

---

