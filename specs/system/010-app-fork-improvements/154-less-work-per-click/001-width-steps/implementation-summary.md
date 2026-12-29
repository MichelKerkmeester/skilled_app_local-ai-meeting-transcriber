---
title: "Implementation Summary"
description: "Rows and day columns keep unchanged content across ordinary width steps. The row layout proposes the remaining width to Name, the week strip compares days on their display choices, and sidebar footer height feeds only its own choice. Tests fail first and pass after."
trigger_phrases:
  - "width steps implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/154-less-work-per-click/001-width-steps"
    last_updated_at: "2026-12-29T00:45:00Z"
    last_updated_by: "layout-width"
    recent_action: "WidthSteps tests pass; named suites pass; paired hidden walks pending"
    next_safe_action: "Read the four hidden walk results and update the report and acceptance"
    blockers: []
    key_files:
      - "app/native/sources/native-app/design-system/organisms/folder-tree-row.swift"
      - "app/native/sources/native-app/meetings-week-view.swift"
      - "app/native/sources/native-app/design-system/organisms/sidebar-view.swift"
      - "app/native/sources/native-app/speed-walk.swift"
      - "app/native/tests/transcriber-tests/width-steps-tests.swift"
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-width"
      parent_session_id: null
    completion_pct: 85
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
| **Spec Folder** | 001-width-steps |
| **Status** | Builder work complete; AC-003 remains Unmet |
| **Completed** | 2026-12-29 builder handover |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

Rows of the folder tree and day columns of the week strip keep their content across width steps inside one presentation. Name takes the remaining space beside the fixed trailing columns through `TranscriberFolderTreeRowLayout`. The row text cells are equatable leaves compared on content, column, fixed width, zoom, selection and interaction state. Marks, people, rename, drop coverage and actions stay live outside those leaves. `WeekPresentation` holds the display choices of each day column. Day content compares on that value while cards and the overflow row read the unzoomed column width and their actions from the environment. The header keeps its three `ViewThatFits` alternatives. `SidebarFooterHeightHost` switches the pinned and scrolling columns from the height predicate alone. The shared hidden walk now drives twenty one-point steps per drag and resize round, records missed intervals at 60 and 144 Hz and runs a six-letter search burst ending at its match counts.

### Files Changed

| File | Action | Purpose |
|---|---|---|
| `app/native/sources/native-app/design-system/organisms/folder-tree-row.swift` | Changed | Flexible Name layout and equatable text leaves |
| `app/native/sources/native-app/meetings-week-view.swift` | Changed | `WeekPresentation`, day content leaf, environment width and actions |
| `app/native/sources/native-app/design-system/organisms/sidebar-view.swift` | Changed | Height-predicate footer host |
| `app/native/sources/native-app/speed-walk.swift` | Changed | Widened hidden walk and missed-interval fields |
| `app/native/tests/transcriber-tests/width-steps-tests.swift` | Added | `WidthSteps.stableRange` and `WidthSteps.crossings` |
| `app/scripts/speed/README.md` | Changed | Driver notes for the widened walk |
| `app/design-system/DESIGN.md`, `components/organisms/folder-tree-row/README.md`, `components/organisms/sidebar/README.md` | Changed | Design records |
| `app/feature-catalog/app-shell/settings-window.md`, `zoom.md`, `phosphor-icons.md`, `meetings-library/people-page.md` | Changed | Line anchors follow the moved sidebar lines |

`dashboard-root-view.swift` already frames the sidebar width outside its content and needed no edit.
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

The WidthSteps test first failed on the repaired code with 772 row and 280 day content bodies on the
sidebar path and 760 row and 280 day content bodies on the window path
(`runs/joined/joined-width-stablefail/tests-0.log`). After the change both tests pass
(`runs/joined/joined-width-check3/tests-1.log`). The named suites passed 83 suites and 1078 tests in
13 shards (`runs/joined/joined-width-suites3/`). The paired hidden walks and the final
`PerformanceBudget|WindowResize` run are reported in `live/width/report.md`.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| Keep no width in the row name leaf or day presentation | A stored width would go stale when the layout proposes another width |
| Keep card fitting at the block leaf | The fitted title and action change with width while day choices stay equal |
| Hold day actions and width in the environment | Actions stay live without entering day content equality |
| Keep dashboards' existing outer sidebar frame | Sidebar width already sits outside its content |
| Keep the shared walk edits in this lane | The order asks for the widened hidden walk and both versions use the same probe |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| `SpeedWidthStepsTests.stableRange` | Failed first with 5 issues, then passed in `joined-width-check3/tests-1.log` |
| `SpeedWidthStepsTests.crossings` | Passed in `joined-width-check3/tests-1.log` |
| Named suites | 83 suites, 1078 tests, 0 issues in `joined-width-suites3/` |
| `PerformanceBudget|WindowResize` | 8 suites, 34 tests, 0 issues, `RESULT PASSED` in `runs/joined/joined-width-finalpass/` |
| Paired hidden walks | Clean pair `walk-base-3`/`walk-cand-3`: drag 22.6 to 17.8 ms (+21.2%), resize 19.9 to 17.1 ms (+14.1%); second pair noisy; REQ-003 Unmet |
| Design system checks | `component-pages.py --check` issues 0 and `check-readme-shape.py` issues 0 |
<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. **REQ-003 misses its threshold on resize** The clean paired walk met 20% on drag only; resize
   reached 14.1%, and the second candidate run carried p95 spikes. The layout split stays because
   it is the P0 count repair; the report records the gap and the remaining frame owners.
2. **Hidden walk limits remain** The drag writes the panel width store, the resize changes the
   window frame, and the search burst uses the hidden field editor. No real pointer, hardware key,
   visible window, activation or display trace is used.
<!-- /ANCHOR:limitations -->
