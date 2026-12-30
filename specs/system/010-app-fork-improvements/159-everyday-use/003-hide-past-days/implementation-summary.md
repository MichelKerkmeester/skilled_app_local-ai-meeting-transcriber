---
title: "Implementation Summary"
description: "Hide past days stands beside Hide empty days in the week strip, off by default and remembered, over one pure rule that keeps today and never empties the strip."
trigger_phrases:
  - "hide past days implementation summary"
importance_tier: "normal"
contextType: "general"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/159-everyday-use/003-hide-past-days"
    last_updated_at: "2026-12-30T19:00:00Z"
    last_updated_by: "layout-list"
    recent_action: "Built and proven in the list lane; tasks ticked with proof"
    next_safe_action: "The operator tries the option in the app"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-list-round-2"
      parent_session_id: null
    completion_pct: 100
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: impl-summary-core | v2.4 -->
# Implementation Summary

<!-- SPECKIT_LEVEL: 1 -->

---

<!-- ANCHOR:metadata -->
## Metadata

| Field | Value |
|-------|-------|
| **Spec Folder** | 003-hide-past-days |
| **Completed** | Built 2026-12-30 in the `layout-list` lane, commit `994d168cf` |
| **Level** | 1 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

"Hide past days" stands beside "Hide empty days" everywhere the existing option stands: the week header button (a counter-clockwise clock glyph with its own help, label and hidden-day value) and the Actions menu, built the same way through `hideEmptyDays`'s wiring. On it reads "Hide past days", hidden "Show past days". Off by default, remembered after a restart through `@AppStorage("meetings.week.hidePastDays")`.

One pure rule, `MeetingsWeekLogic.shownDays`, decides the shown days over a small reading protocol both the plain and the prepared day column answer. It hides the days before today only in the week that holds today; a week wholly past or ahead keeps its days; today always stays; with both choices on and nothing left, the strip shows today; the empty choice alone keeps its own rule, including a week without meetings standing whole. The shown days feed the existing width sharing, so arrows, Today, dragging, keys and VoiceOver keep their wiring, and the strip follows the new day at midnight through the clock it already has.
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

Built in the `layout-list` worktree in one commit, `994d168cf`: the pure rule in `meetings-week.swift`, the option wiring in `meetings-week-view.swift`, `folders-page.swift` and `meetings-view.swift` (the order's "same places, built the same way" reaches those files), copy in `meetings-copy.swift`, tests, three new shots, and the catalog and design-system pages. The CLI setting list was checked and holds no `meetings.week` entry for the existing option either, so the new option stands there neither, per the order's condition.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Rationale |
|----------|-----------|
| One pure rule over a reading protocol | The plain and the prepared day column both answer, so the strip and its tests read one function |
| Today can leave under both choices, and returns when nothing is left | The order's fallback exists only for the combination; the empty rule still hides an empty today beside busy days |
| A counter-clockwise clock glyph for the button | The calendar glyphs are taken; the history glyph says past, with its own help word |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Status | Notes |
|-------|--------|-------|
| Unit cases | Pass | `MeetingsWeekTests`: this week, last week, next week, midnight, both choices together, a week that starts on Sunday, and the empty choice alone unchanged |
| Old-code proof | Fail as required | `shownDays` did not exist at commit `904a36b52`, so the new tests fail there |
| Joined run | Pass | `joined-list-4` (pool run `list/4-tests`): 20 named suites, 486 tests, RESULT PASSED, 0 issues; no speed group pulled in |
| Pictures | Looked at | `L/live/list/shots/hide-past-on-wide.png` (1440), `hide-past-on-narrow.png` (957, one header line, nothing cut), `hide-past-and-empty-on-wide.png` (both choices, only today and the busy Friday stand); runs `list/hidepast1` |
| House checks | Pass | `check.sh`: violations 0, issues 0 |
<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. The real feel of the new header button and the Actions item is not proven; the operator should try them in the app.
2. Committed reference pictures were not re-taken; the new shot names wait for the main session's reference draw.
3. `folders-page.swift` and `meetings-view.swift` stand on the main session's do-not-edit list; the order's "same places, built the same way" required the wiring there, and the edits mirror `hideEmptyDays` exactly.
<!-- /ANCHOR:limitations -->
