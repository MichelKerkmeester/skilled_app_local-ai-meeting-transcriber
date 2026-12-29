---
title: "Implementation Summary"
description: "The calendar column of the new Calendar page: search, new event, small month and the calendar list."
trigger_phrases:
  - "calendar column implementation summary"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/152-calendar-like-notion/005-calendar-column"
    last_updated_at: "2026-12-29T12:00:00Z"
    last_updated_by: "layout-calcol"
    recent_action: "Column built, drawn and checked by its named suites"
    next_safe_action: "Join the branch, then run the full tests on the joined version"
    blockers: []
    key_files:
      - "app/native/sources/native-app/calendar-screen-column-view.swift"
      - "app/native/sources/native-app/calendar-screen-column-model.swift"
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-calcol"
      parent_session_id: null
    completion_pct: 90
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: impl-summary-core | v2.4 -->
# Implementation Summary

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:metadata -->
## Metadata

| Field | Value |
|---|---|
| **Spec Folder** | 005-calendar-column |
| **Status** | In Progress |
| **Completed** | Not yet |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

The 240 point column of the new Calendar page. It holds search of the shown events, a new event button, a small month and the calendars of every account and of the Mac. An eye hides a calendar on this page only. The title opens the month picker when the column is folded.

### Files Changed

| File | Action | Purpose |
|---|---|---|
| `calendar-screen-column-view.swift` | Filled | The column and the title picker |
| `calendar-screen-column-model.swift` | Created | List, default calendar and new event rules |
| `calendar-screen-column-copy.swift` | Created | Words |
| `design-system/organisms/date-field.swift` | Changed | A column form of the month picker |
| `calendar-page-model.swift`, `calendar-page-view.swift` | Changed | One day marks rule for both pages |
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

Code and tests first, then a build with pictures and a run of the named suites. Invented data only.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| The default calendar is chosen from the row's menu | The column needs no control that takes fixed room |
| A button without fill stands on the content's line | The interface rules go before the drawing |
| The column takes the keys while search has the caret | The page's key monitor would step days on the arrows |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| Suites `CalendarScreenColumn`, `CalendarAccount`, `CalendarScreen`, `Convention`, `DesignSystem` at `2afff3f4e` | 275 tests, one failure that stands on the base: `drop-area.swift` has no manifest entry |
| Pictures at 1440 and 1024 points, 100 and 150 percent | Looked at |
| `DateFieldCalendarTests` and the full suite | Not run |
<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. The search text is stored for the grid. Marking the found events belongs to the grid.
2. A Mac calendar chosen as default is stored. The writer of new events has to read it.
3. The arrows of the keyboard do not move a ringed day in the title picker.
4. The hand, the tooltips, the row menu and VoiceOver need a person.
<!-- /ANCHOR:limitations -->
