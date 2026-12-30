---
title: "Tasks: Hide past days in the timeline"
description: "Ordered tasks so that a person can give the whole strip to today and the days ahead."
trigger_phrases:
  - "hide past days in the timeline tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Hide past days in the timeline

<!-- SPECKIT_LEVEL: 1 -->
---

<!-- ANCHOR:notation -->
## Task Notation

| Prefix | Meaning |
|--------|---------|
| `[ ]` | Pending |
| `[x]` | Completed |

**Task Format**: `T### Description (file path). Verify: <check>`.
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 Read the present behaviour and draw it (`app/native/sources/native-app/meetings-week-view.swift`). Verify: a test or a picture shows it. Result: the present behaviour was read in `meetings-week-view.swift` and `meetings-week.swift`; the before pictures stand in `L/live/list/shots/before--*.png` from the previous round.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T002 REQ-001: With the option on, the current week starts at today (`app/native/sources/native-app/meetings-week-view.swift`). Verify: Unit cases: this week, week that starts on Sunday, midnight. Result: one pure rule, `MeetingsWeekLogic.shownDays`; `MeetingsWeekTests` cover this week (today first, today stays even empty), a week that starts on Sunday, and midnight (the first shown day moves with the new day). The option stands beside Hide empty days in the header and in Actions, off by default, remembered through `@AppStorage("meetings.week.hidePastDays")`.
- [x] T003 REQ-002: A week wholly past or ahead shows its days as before, and the strip is never empty (`app/native/sources/native-app/meetings-copy.swift`). Verify: Unit cases: last week, next week, both options together. Result: `pastDaysOtherWeeks` keeps all days of a last and a next week; `pastDaysWithEmptyDays` covers both choices together, where nothing left shows today, and the empty choice alone keeps its own rule. Copy: "Hide past days" / "Show past days" in `MeetingsCopy.Week`.
- [x] T004 REQ-003: The days that stay share the width, and arrows, Today, dragging and keys work (`app/native/tests/transcriber-tests/meetings-area-design-tests.swift`). Verify: The strip suites pass and the pictures wide and narrow are looked at. Result: the shown days feed the existing `columnWidth(shownCount:)`; only the shown day list changes, so arrows, Today, dragging, keys and VoiceOver keep their wiring. Pictures looked at: `meetings-week-hide-past-on` (1440), `meetings-week-hide-past-on-small` (957) and `meetings-week-hide-past-empty-on` (both choices, run `list/hidepast1`); copies in `L/live/list/shots/`.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T005 Run the named suites and look at the pictures (`app/native/tests/transcriber-tests/meetings-area-design-tests.swift`). Verify: `RESULT PASSED` in the run's `out.txt`. Result: `joined-list-4` (pool run `list/4-tests`): 20 named suites, 486 tests, RESULT PASSED, 0 issues; no speed group was pulled in. The CLI setting list was checked: the existing Hide empty days stands in no CLI settings catalog (`settings-catalog.swift` holds no `meetings.week` entry), so the new option stands there neither.
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [x] All tasks marked `[x]`
- [x] No `[B]` blocked tasks remaining
- [x] The joined round passes (`joined-list-4`, RESULT PASSED)
<!-- /ANCHOR:completion -->

---

<!-- ANCHOR:cross-refs -->
## Cross-References

- **Specification**: See `spec.md`
- **Plan**: See `plan.md`
<!-- /ANCHOR:cross-refs -->
