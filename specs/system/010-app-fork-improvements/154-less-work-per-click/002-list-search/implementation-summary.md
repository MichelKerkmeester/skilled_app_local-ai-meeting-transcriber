---
title: "Implementation Summary: Search without rebuilding the list structure"
description: "Count proofs for the list search and three cache repairs."
trigger_phrases:
  - "list search implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/154-less-work-per-click/002-list-search"
    last_updated_at: "2026-12-29T00:20:00Z"
    last_updated_by: "claude-session"
    recent_action: "Recorded count proofs and left the Release measurement open"
    next_safe_action: "Run the paired Release walks and PerformanceBudget|WindowResize"
    blockers:
      - "Paired Release walks not completed"
    key_files:
      - "app/native/sources/native-app/browser-search.swift"
      - "app/native/sources/native-app/folders-page.swift"
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-002-list-search"
      parent_session_id: null
    completion_pct: 75
    open_questions:
      - "Release search p95 improvement not measured"
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: impl-summary-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Summary: Search without rebuilding the list structure

<!-- ANCHOR:metadata -->
## Metadata

| Field | Value |
|---|---|
| **Spec Folder** | 002-list-search |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:what-built -->
## What changed

- `browser-search.swift` adds `FoldersTreeIndex`, built once per filtered library, summaries, sort and regional formatting revision. It keeps ordered children, ordered direct meetings, ancestor links, subtree sets and summaries. `FoldersTreeIndex.project(query:state:scope:)` compares each trimmed title once with the existing case-insensitive and diacritic-insensitive options, expands the tree and fills scoped match ids in the original library order before the `GlobalSearchIndex.maximumSummaryCount` cap.
- `browser-search.swift` adds `BrowserSearch` with Observation (macOS 14). It keeps the query, the immediate `BrowserResult` rows and scoped ids, the selection state, the match counts and the decoration generation. It lives in `MeetingsView` with the browser owner across document visits.
- Decoration reads start at once with cancellable tasks and generation, query, scope, filter and revision checks. A reversed or late completion writes nothing. Clearing a query clears the invalid counts and lists everything again.
- `folders-page.swift` moves query observation into the search field and the results list. The page shell, context, tree index, prepared rows, week strip and panel are wrapped in small Observation hosts that read only their own search property. The fold button and week strip keep their existing public inputs and equatable wrapper.
- `folders-tree.swift` keeps `FoldersTree.rows(...)` as a wrapper over `FoldersTreeIndex` so the pure tree tests exercise the same projection.
- Regional formatting: `FoldersContentInput`, week, rows, widths, index and tree index keys carry locale, calendar identity, first weekday, time zone and a formatting revision advanced from `NSLocale.currentLocaleDidChangeNotification`. A change clears prepared weeks and makes fresh rows and week.
- Week cache: `FoldersContentCacheBox` keeps the viewed week and two neighbours each side, at most five entries, trimming on every access and clearing on a week-input change.
- Panel statistics: the effective series records (browser rows overridden by loaded records, sorted by id) feed both the week and the panel. `FoldersStatsKeyInput` carries the light series identity, so a changed loaded occurrence rebuilds the key and matches the uncached `FolderPanelLogic.statsKey` output.
- Hidden walk: `speed-walk.swift` and `speed-signposts.swift` add twenty one-point drag steps, twenty one-point resize steps and a six-letter search burst whose readiness waits for the decoration counts to land. The letter action also waits for its counts. Each action records missed frame intervals at 60 and 144 Hz from the measured times without switching the display.

<!-- /ANCHOR:what-built -->

<!-- ANCHOR:verification -->
## Evidence

- `runs/joined/joined-find-7/tests-0.log`: `ListSearchTests` passed, 6 tests.
- `runs/joined/joined-find-9/tests-0.log`: `ListSearchTests` passed, 6 tests; `tests-1.log`: `SpeedPaceTests` passed, 7 tests, including the letter and back-to-list reuse counts; `tests-2.log`: `SpeedSignpostTests` passed, 3 tests, the ten fixed action labels unchanged.
- `runs/joined/joined-find-10/`: the named suites `Meetings|Search|Folder|Panel|Convention|DesignSystem|Speed` (76 suites).
- Counts from `ListSearchTests.burst` and the earlier probe: six successive letters in the folder search gave six projections, zero tree-index builds, zero tree-row builds, zero content builds, zero summaries, zero filters, zero week event or day builds, zero week strip bodies, zero page shell or context builds after focus is settled, zero row preparations, zero column measurements and zero statistics key builds. The one letter and back-to-list checks in `SpeedPaceTests` pass with the search projections and prepared caches unchanged.
<!-- /ANCHOR:verification -->

<!-- ANCHOR:remaining-risk -->
## Remaining risk

- The paired Release walks and the final `PerformanceBudget|WindowResize` run are open; no numbers are claimed for them. See `live/find/report.md`.

<!-- /ANCHOR:remaining-risk -->

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

The index, the search model and the observation hosts were written by hand in `layout-find`; the three cache repairs were tested independently before the search change. No visible part changed.
<!-- /ANCHOR:how-delivered -->

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| ONE immutable tree index per library, summaries, sort and formatting revision | Avoid regrouping, resorting and dictionary rebuilding per letter |
| Selection state kept apart from result rows | A query whose selection stays the same wakes neither the week strip, the bar, nor the panel |
| Cancellable decoration reads guarded by generation and request key | Immediate title rows with no fixed sleep and no stale count writes |
| Three cache repairs kept independently of speed | Proven faults stay even if the Release timing gate is not met |
<!-- /ANCHOR:decisions -->

<!-- ANCHOR:limitations -->
## Known Limitations

- The paired Release walks and the missed frame counts are open; the 15% letter p95 gate is not proven.
- `PerformanceBudget|WindowResize` and the CI shard line for `ListSearchTests` still have to run or be added.
- The first editing change after programmatic field focus also turns SwiftUI focus state on and redraws the shell once; the count test settles focus before counting.
<!-- /ANCHOR:limitations -->
