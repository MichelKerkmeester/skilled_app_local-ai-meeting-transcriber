---
title: "Implementation Summary"
description: "Global search starts with the first letter. A newer letter cancels the older search, which leaves the worker at once or stops inside SQLite."
trigger_phrases:
  - "global search implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/155-faster-second-round/002-global-search"
    last_updated_at: "2026-12-29T16:30:00Z"
    last_updated_by: "layout-spd2"
    recent_action: "Typed search starts without the 200 ms wait; SearchStart tests and pair comparison"
    next_safe_action: "Join layout-spd2 after the joined test round"
    blockers: []
    key_files:
      - "app/native/sources/native-app/global-search-panel.swift"
      - "app/native/sources/native-app/global-search-worker.swift"
      - "app/native/sources/transcriber-core/global-search-index.swift"
      - "app/native/tests/transcriber-tests/search-start-tests.swift"
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-spd2"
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
| **Spec Folder** | 002-global-search |
| **Status** | In Progress |
| **Completed** | 2026-12-29 |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

A typed letter in global search now starts its search at once. Before, the panel slept 200 ms
before each typed search and before each People search, so a finished answer waited behind that
pause. The pause also kept a fast typist from piling up searches. Two small guards take over that
job without a wait:

1. **Admission.** Each worker read checks for cancellation as it enters the worker. The panel's
   `.task(id: request)` cancels the search of the letter before, so letters typed while the
   worker is busy reach it already cancelled and leave without touching the database. Of six
   quick letters only the first, already running, and the newest read the database.
2. **Interrupt.** `GlobalSearchIndex` installs a SQLite progress handler only around its ranked
   reads, under the existing lock, and removes it on every exit. Every 1,000 virtual machine
   steps it asks whether the task is cancelled. A cancelled broad match stops inside its first
   step, such as the ranking sort, instead of ranking every match first. Writers and the index
   install never run under it.

The flag `debounce` became `typed`, because it also decides which rows stay on screen, which
selection wins and whether a typed answer is counted. That behaviour is unchanged. A late answer
cannot replace a newer one: the generation check before each publication stays as it was. The
SQL, the limits and the ranking are untouched, so search finds the same rows in the same order.

### Files Changed

| File | Action | Purpose |
|---|---|---|
| `app/native/sources/native-app/global-search-panel.swift` | Changed | No 200 ms wait, `debounce` renamed `typed` |
| `app/native/sources/native-app/global-search-worker.swift` | Changed | Cancellation check as each read enters |
| `app/native/sources/transcriber-core/global-search-index.swift` | Changed | Progress handler around ranked reads, a test probe |
| `app/native/tests/transcriber-tests/search-start-tests.swift` | Added | `immediate`, `clearWins`, `admission`, `interrupt` |
| `app/native/tests/transcriber-tests/performance-budget-tests.swift` | Changed | Step `letter in the global search panel`, with the found rows printed |
| `global-search-presentation-tests.swift`, `search-bar-tests.swift` | Changed | The renamed flag |
| `scripts/gate-config.sh` | Changed | `SearchStartTests` in the gate |
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

The tests failed first on the old code (`runs/joined/joined-spd2-1/tests-0.log`): a typed search
waited 212.8 ms and People 209.8 ms, six quick letters ran six database reads, and a cancelled
broad match still returned all 200 rows with SQLite status 101 (done), not interrupted.

After the change all four SearchStart tests pass, with the other global search suites and the
whole performance budget (`runs/joined/joined-spd2-2`: 13 suites, 0 issues, `RESULT PASSED`).

The pair (`L/live/spd2/pair-panel`, base `runs/spd2/p0b` is the old code with the new budget
step, candidate `runs/spd2/p2`) measured `letter in the global search panel`, from the edit to
the first page through the panel's own typed refresh:

| Metric | Base | Candidate | Verdict |
|---|---|---|---|
| Milliseconds | 211.9 to 216.5 | 1.9 to 4.5 | B costs less in all three rounds, -97.9 to -99.1%, control gaps under 0.9% |
| Instructions | 3.6 to 3.9 M | 3.3 to 3.5 M | No difference shown: -4.1 to -10.8% against control gaps up to 5.4% |
| Work counts | equal | equal | No more work |

The comparison took 130 s at a load of 35 to 41. Found rows: the pages for `a` (100 rows) and for
`ag` to `agend` (0 rows) have the same digest in all nine processes, base and candidate. The page
for `agenda` differs between every two processes, the two base runs too, because it holds invented
chats whose IDs are new UUIDs in each process. Within one process the interrupt test requires the
search after a cancelled one to equal the reference page.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| Keep the earlier worker's change almost whole | It removes only the wait, and adds the two guards the spec names. Nothing in it writes to the index |
| Base for the comparison is the original code plus the new budget step | So the pair compares the real before and after |
| No new refresh reason type, no pending request queue | The task cancellation of `.task(id:)` and the entry check already admit only the newest |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| Failing first | `joined-spd2-1/tests-0.log`: 212.8 ms wait, 6 reads for 6 letters, cancelled read ran to the end |
| SearchStart and global search suites | `joined-spd2-2`: 146 tests in 12 suites, 0 issues |
| PerformanceBudget | `joined-spd2-2`: passed, 0 instruction failures |
| Pair | `L/live/spd2/pair-panel`: -98% milliseconds, equal counts, equal stable pages |
| Writes to the index | None changed. No half-done change for step 004 was found in `global-search-index.swift` |
<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. People search is not interrupted inside SQLite. It leaves at the worker entry when cancelled.
2. The panel reads `changeToken()` before each search. A cancelled letter still reads it, a
   single cheap pragma.
3. Found while measuring, not changed: `ag`, `age`, `agen` and `agend` find nothing in the budget
   library, in the old code too, while `a` and `agenda` find 100 rows each.
<!-- /ANCHOR:limitations -->
