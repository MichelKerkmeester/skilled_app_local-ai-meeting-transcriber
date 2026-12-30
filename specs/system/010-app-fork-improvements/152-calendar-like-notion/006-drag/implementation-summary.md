---
title: "Implementation Summary"
description: "Make, move, resize and copy by drag on the new Calendar page, with one layer that follows the pointer."
trigger_phrases:
  - "calendar drag implementation summary"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/152-calendar-like-notion/006-drag"
    last_updated_at: "2026-12-30T06:10:00Z"
    last_updated_by: "layout-caldrag"
    recent_action: "Drag built, drawn and checked by the calendar suites"
    next_safe_action: "Read the frame time again on an idle Mac"
    blockers: []
    key_files:
      - "app/native/sources/native-app/calendar-screen-drag.swift"
      - "app/native/sources/native-app/calendar-screen-drag-layer.swift"
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-caldrag"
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
| **Spec Folder** | 006-drag |
| **Status** | In Progress |
| **Completed** | Not yet |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

A drag over free time makes a block, over several days one long one, and in the all day strip an all day event. A click on free time makes half an hour. A drag moves an event, its lower edge changes its length, Option copies it, and a bar or a month line moves between days. Escape puts it back. The hours scroll when the drag is held near their top or bottom. One layer draws the block and its time; the rest of the page is not drawn again.

### Files Changed

| File | Action | Purpose |
|---|---|---|
| `calendar-screen-drag.swift` | Created | Session, the rule of who is dragged, tracks of hours, strip and month |
| `calendar-screen-drag-layer.swift` | Created | The layer, the gesture and the scroll view reader |
| `calendar-screen-drag-proposal.swift` | Created | Where a finished drag goes |
| `calendar-time-drag.swift` | Changed | A block made over several columns becomes one long block |
| `calendar-screen-grid-view.swift`, `-strip-view`, `-month-view` | Changed | Hook points and drawing counters |
| `calendar-screen.swift`, `calendar-screen-seams.swift` | Changed | Escape ends a drag first; the session lives on the model |
| `design-system/atoms/drag-hand-cursor.swift` and its README | Changed | The up and down resize pointer |
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

Code and tests, then the calendar, pointer, convention and design system suites. The window tests send mouse events to a wholly transparent window that ignores the real pointer. Invented data only.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| A new block becomes the draft, a change goes to the commit gate | Nothing is written before it has been seen, and Escape drops an empty one |
| A declined invitation and a recording are not dragged | One is no longer wanted, the other stands at the time it was made |
| A dragged block in the gate's hands is not taken hold of again | Its drawn place is not yet the event's time |
| The strip label says no days | The columns under the bar say them |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| Run `joined-caldrag-10`: calendar, pointer, panel width, convention and design system suites | 49 suites |
| Drawing counts during a hosted move, resize, make, strip move and month move | Page, grid, block, strip and month unchanged; no proposal until release |
| Frame time, Debug build, run `joined-caldrag-9`, 200 steps, shared Mac | 100 percent: median 1.7 to 1.8 ms, p95 2.4 to 2.5, worst 2.9 to 8.5. 150 percent: median 1.8 to 2.1, p95 3.7 to 7.9, worst 13.9 to 19.8 |
| Pictures of a running move, resize, make, strip drag and month move | Looked at |
| Run `joined-caldrag-25`: the drag suites with the day head drag and the writes through the gate, fake provider | 21 tests passed, before the token and interface rounds were merged in |
| Run `joined-caldrag-26`, merged with the join of 30 December (build `c8`): all calendar, pointer, panel width, convention, design system and catalog suites | 63 suites passed |
| Optimised copy holding only the drag tests (`-c release`, debug counts on), 7 runs of 200 steps each | Median 0.7 to 1.9 ms. In the two calmest runs, p95 0.7 to 8.6 ms and worst 1.3 to 20.0 ms; at 100 percent worst 1.3 to 8.7, at 150 percent worst 7.4 to 20.0. In the five other runs, at load averages up to 159, p95 6 to 89 ms and worst 65 to 260 ms |
| Where the slow steps fall, Debug, runs `joined-caldrag-d1` to `d5` | The slowest step changes with every run, case and zoom. Each drew the layer once or nothing, like the fast ones. Some that drew nothing took 45 to 260 ms |
| Release build, full suite | Not run |
<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. REQ-001 is not met as written. The usual step is far inside 8.3 ms, the slowest is not, also in the calmest runs at 150 percent. The readings come from a shared, loaded Mac, and the counts show no extra work of ours behind a slow step, so the layer was not moved to AppKit (REQ-002). A reading on an idle Mac decides it.
2. An Outlook occurrence that passes its neighbour is refused by the gate, not by the drag.
3. The pointer shapes, Option while held, and the feel on a real display need a person.
<!-- /ANCHOR:limitations -->
