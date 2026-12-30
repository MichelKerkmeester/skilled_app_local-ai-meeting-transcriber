---
title: "Implementation Summary"
description: "A meeting over and recorded reads grey in the week strip, in the look the operator answered: tertiary words beside the folder-coloured bar, and the Calendar hour grid reads the same pure rule."
trigger_phrases:
  - "past meetings grey implementation summary"
importance_tier: "normal"
contextType: "general"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/159-everyday-use/002-past-meetings-grey"
    last_updated_at: "2026-12-30T19:00:00Z"
    last_updated_by: "layout-list"
    recent_action: "Answered look built; Calendar hour grid rewired to the shared rule; tasks ticked with proof"
    next_safe_action: "The operator looks at the strip in the app"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-list-round-2"
      parent_session_id: null
    completion_pct: 100
    open_questions: []
    answered_questions:
      - "Words textTertiary; the bar keeps the folder colour at the past strength; never recorded keeps white words (operator answer, order 2)"
---
<!-- SPECKIT_TEMPLATE_SOURCE: impl-summary-core | v2.4 -->
# Implementation Summary

<!-- SPECKIT_LEVEL: 1 -->

---

<!-- ANCHOR:metadata -->
## Metadata

| Field | Value |
|-------|-------|
| **Spec Folder** | 002-past-meetings-grey |
| **Completed** | Built 2026-12-30 in the `layout-list` lane, commits `904a36b52`, `994d168cf`, `a54a9fd01`, `dbf2af09b` |
| **Level** | 1 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

One pure rule, `CalendarBlockQuietLogic.isQuiet` in `calendar-page-model.swift`: a block reads quiet when it is over, not live, not recording or processing, and the app holds a recording or transcript for it. The week strip draws a quiet block with `textTertiary` words and time while its bar keeps the folder colour at the existing past strength, because the colour says which folder it is. A block that runs, records or processes now, is still to come, or is over but never recorded keeps its colour and white words. The page clock already invalidates at each card's end, so a block turns grey by itself.

The Calendar hour grid reads the same function: `calendar-screen-grid-model.swift` sets each block's `isQuiet` through `CalendarBlockQuietLogic.isQuiet`, and the grid view keys its quiet words to it while the bar and fill stay keyed to past. A past block never recorded keeps white words there too.
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

The first round built the rule and asked the look question (`L/live/list/question-1-answered.md`); the operator answered words `textTertiary`, bar option (a), never recorded keeps white words. This round changed the bar back to the folder colour, rewired the Calendar hour grid to the same function, and added the all-kinds shot, because the drawn library holds no transcript and no past block there counts as recorded.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Rationale |
|----------|-----------|
| Words `textTertiary`, bar keeps the folder colour | The operator's answer: the colour says which folder it is |
| The grid view keys only its words to the shared rule | The bar and fill stay keyed to past, so the page keeps its documented past look |
| A new all-kinds shot seeds its own four kinds | The drawn library seeds no transcript, so no past block there reads grey |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Status | Notes |
|-------|--------|-------|
| Unit cases | Pass | Over and recorded, over and not recorded, running, recording, processing, coming, and the clock moving over the end, in `MeetingsAreaDesignTests` |
| Contrast | Pass | `quietWordsKeepContrast`: `textTertiary` at least 4.5 to 1 on rest, hover and selected plates (measured 5.83, 5.08, 4.74) |
| Calendar grid | Pass | `quietBySharedRule` in `CalendarScreenGridTests`: past recorded quiet, past event never recorded not, coming recorded not yet |
| Old-code proof | Fail as required | The source-scan test fails on commit `904a36b52`, where `palette.line = TranscriberTheme.textTertiary` stood at line 663 |
| Joined run | Pass | `joined-list-4` (pool run `list/4-tests`): 20 named suites, 486 tests, RESULT PASSED, 0 issues |
| Picture | Looked at | `L/live/list/shots/week-past.png` (shot `meetings-week-past-kinds`, run `list/hidepast3`): measured ink 141 (grey) on the past recorded block, 255 (white) on the never-recorded event, live coral, coming white |
<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. The Calendar month view still keys its quiet look to past alone; only the hour grid was rewired, which is what the question named.
2. Committed reference pictures were not re-taken; the main session redraws them.
3. Light week rows approximate "recorded" as hasRecording or duration above zero.
<!-- /ANCHOR:limitations -->
