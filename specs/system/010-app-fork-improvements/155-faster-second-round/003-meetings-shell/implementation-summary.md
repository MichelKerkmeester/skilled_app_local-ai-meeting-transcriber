---
title: "Implementation Summary"
description: "The week header described all its buttons again on every width step. A compared header child stopped that, but no time or instruction gain showed, so the change was taken out."
trigger_phrases:
  - "meetings shell implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/155-faster-second-round/003-meetings-shell"
    last_updated_at: "2026-12-29T19:20:00Z"
    last_updated_by: "layout-spd2"
    recent_action: "Header child built, counted, compared; no gain; taken out"
    next_safe_action: "Revisit after the folders page owner allows the page input change"
    blockers: []
    key_files:
      - "app/native/sources/native-app/meetings-week-view.swift"
      - "app/native/tests/transcriber-tests/width-steps-tests.swift"
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-spd2"
      parent_session_id: null
    completion_pct: 30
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
| **Spec Folder** | 003-meetings-shell |
| **Status** | In Progress |
| **Completed** | 2026-12-30, both parts tried or measured. No product change |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

Nothing stays. The coordinator kept `folders-page.swift` out of this lane, because the folders
and sidebar code is changing there. The page input change of the plan lives in that file, so
only the week strip part could be tried.

The tried change moved the week header into a child view compared on its titles, fold, empty
days, hidden count and picker state, so a width step proposes it the new width without
describing its buttons again. The change is kept as `L/live/spd2/003-taken-out.patch` (L is the
lanes folder of the layout work).

**The page part, measured on 30 December and not written.** A temporary counter in
`makeFoldersContext` split each call into the parts that depend on the width and the rest (the
content input and its cache check, the week choice and prepared week, the selected meeting, the
search input). Over 362 calls in the test suites (`runs/joined/joined-spd2-155a`, counter removed
afterwards) the width-free part had a median of 0.75 M instructions and the width part 0.23 M. A
resize step of the budget costs 232 M and a drag step 443 M, so moving the width-free part out of
the GeometryReader could save about 0.3 percent at most, under the control gaps of 0.8 to 5
percent. No gain can be shown, so no change was made.
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

**The fault, counted.** With `meetingsWeekHeaderRuns` added to the counted bodies of
`WidthSteps.stableRange`, the old code describes the header 40 times in 40 one-point steps, on the
sidebar path and on the window path (`runs/joined/joined-spd2-3basec`). With the child the count
is 0 and the drawn window still equals a fresh host (`runs/joined/joined-spd2-3`, 4 suites passed).

**The gain, not shown.** The pair (`L/live/spd2/pair-003-*`, base `runs/spd2/base003b`, candidate
`runs/spd2/c003c`):

| Step | Instructions B vs A | Control gaps | Verdict |
|---|---|---|---|
| drag a panel divider step | -1.73, -0.70, -1.54% | up to 0.80% | No difference shown: one round inside the noise |
| resize the meetings page | -3.07, +18.58, +5.17% | up to 5.24% | No difference shown |

Milliseconds showed no difference on either step, with control gaps up to 31%. At most about 1.5%
of a drag step is saved, which is not a real gain by the owner's rule, so the change came out.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| Take the header child out | No step goes in without a real gain, and the gain did not show |
| Do not touch `folders-page.swift` | The coordinator holds it for the folders and sidebar lane |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| Header bodies per 40 width steps | 40 before, 0 with the child |
| Drawn window after the steps | Equal to a fresh host with the child |
| Pair, drag and resize | No difference shown |
<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. **The page part is not worth its change**, see above; a past week in a library with hundreds of busy days was not measured. Earlier note: It builds the page inputs and the folders
   context inside the GeometryReader on every width step (`makeFoldersContext(width:)`). Moving
   the width-free inputs above the GeometryReader is the larger part of this step. The owner of
   that file can make it, or allow this lane to.
2. The budget steps move the width by 160 points or a whole sidebar step. A one-point drag trial
   in the hidden Release walker could show a smaller gain, but the lanes do not build it.
3. **Refine after round 71: a passing minute.** The page content input carried the minute, so
   each minute rebuilt the content, 320 meeting rows, 42 places, the summaries and the week
   (`runs/joined/joined-spd2-clkbase`). The content now keeps the moment of its last build until
   the clock can change what it shows: the next midnight, a meeting entering or leaving the eight
   week window, a week block starting or ending, or every minute while recording or under a filter
   that runs to now. A passing minute rebuilds nothing, a passing day rebuilds the rows
   (`runs/joined/joined-spd2-clk`, 9 suites passed). The pace fixture has a fixed clock. No time
   was measured for this refine.
<!-- /ANCHOR:limitations -->
