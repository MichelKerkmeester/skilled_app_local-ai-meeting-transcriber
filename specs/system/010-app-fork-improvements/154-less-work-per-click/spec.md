---
title: "Feature Specification: Less work per click"
description: "Reduce work on common actions without delaying any result."
trigger_phrases:
  - "less work per click spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: phase-parent-spec | v2.3 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Less work per click

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | In Progress |
| **Created** | 2026-12-28 |
| **Branch** | `layout-astra` |
| **Parent Spec** | `../spec.md` |
| **Parent Packet** | system/010-app-fork-improvements |
| **Phase** | 154 |
| **Predecessor** | None |
| **Successor** | None |
| **Handoff Criteria** | Decide each phase from hidden measurements and retain verified repairs. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
Typing, opening Chat and returning to the list took longer than their goals in the original hidden walk. The first repairs cut repeated work. We still need milliseconds for the repaired app.

### Purpose
Keep only changes that make the same result available sooner. Preserve every function and repair three proven list faults independently of speed.

**Evidence.** Marks means `live/marks/report.md` lines 57–76 and §3, with [the original measurements](../151-speed-and-memory/reports/speed.md) at `8ac05a010`. Pace means `live/pace/report.md` §1 on the synthetic 320-meeting library. Its counts show work avoided. They establish no elapsed gain. The first two phases keep their original references. Estimates are separate and cannot be added.

**29 December change.** Rechecked 003–008 at `1e95377f3` on `layout-speed2`, then again at `5c8ea36bc`, the newest joined version. Between those two only line numbers in 004, 006 and 008 moved. No cause changed. File lines start in `app/native/sources/native-app/`, tests in `app/native/tests/transcriber-tests/`. Width means `live/width/report.md`. In `runs/joined/`, **57** is `joined-57-speed/PerformanceBudgetTests.log` at `5933e0f85` and **K** is `joined-longchat-keepid/PerformanceBudgetTests.log` at `562b3b1af` (see `runs/longchat/keepid/result.txt`). M means millions of Debug process instructions through first flush, 210 meetings and 11 folders. Release uses 320 meetings and 40 folders. No elapsed claim for this revision follows. `runs/pace57.log` repeats two suites without producing Release times.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Time usable results for the same ten actions. Extend the hidden walk only where it can reproduce the operation safely.

### Out of Scope
No visible window, activation, real pointer or keyboard, display switch or display trace. No real library, recording, calendar service or network. No fixed wait, debounce, delayed result, placeholder, visual change, lost feature or new stack. Keep Swift, SwiftUI and AppKit on macOS 14.2. Leave the tour reducer alone. Its inclusive samples include its children. Avoid another week preparation layer, retaining whole pages or replacing lists across the app.

### Files to Change
Each child lists its source files and tests. Coordinate shared hidden probes in `speed-walk.swift` and `speed-signposts.swift` once before comparisons. Keep `app/scripts/speed/run.sh` as the sole measurement route. Where a probe needs a file outside an order, name it in the report for separate integration. Do not edit it in parallel. Use the same probe on both versions.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:phase-map -->
## PHASE DOCUMENTATION MAP

| Phase | Folder | Focus | Status |
|---|---|---|---|
| 1 | 001-width-steps/ | Resize without rebuilding each row | In Progress |
| 2 | 002-list-search/ | Search without rebuilding the list structure | In Progress |
| 3 | 003-chat-and-page-bar-measuring/ | Measure Chat and page bars once | Planned |
| 4 | 004-meeting-entry-and-back/ | Open a meeting and return to the same place | Planned |
| 5 | 005-launch-and-refresh/ | Refresh only changed library sections | Planned |
| 6 | 006-scrolling-and-long-chats/ | Measure scrolling before changing long lists | Planned |
| 7 | 007-clicks-while-recording/ | Keep clicks responsive while recording | Planned |
| 8 | 008-work-at-rest/ | Avoid repeating work while the app rests | Planned |

### Answers and waiting steps

- **001-width-steps:** built and joined. Commits end at `414dd825e`. The joined
  width work is `43a88ae87` and the later pass is in `6415f0519`. AC-001 and
  AC-002 are Met. AC-003 is Unmet. Pair 3 fell 21.2% on drag p95 and
  14.1% on resize p95. Its baseline recorded one build. Resize missed 20%.
  Pair 4 rose 24.3% on drag and 51.5% on resize. Neither gain is proven.
  The report keeps the layout split because it is the P0 count repair. The named
  suites, `PerformanceBudget|WindowResize` and the design checks are recorded in
  `live/width/report.md`.
- **002-list-search:** built and joined. Commits are `97703a965`,
  `5be0b275b`, `f8f2be117`, `104a35560`, `8c83725bd` and `899ef9b6f`. It joined
  in `8beb0d96d`. AC-001 to AC-004 are Met. AC-005 is Unmet. The paired Release
  walks were not completed. No new milliseconds or missed-frame counts are
  claimed. The `PerformanceBudget|WindowResize` run is also open in the report.
  The count proof and named suites are recorded in `live/find/report.md`.
- **003 to 008:** stay Planned and wait on the timing gate. No clean low-load
  paired Release readings exist for all ten actions after 001 and 002. The newer work counts do not settle this gate.

The verification dates in 001 and 002 belong to the recorded builds. Watched files have changed since then. Repeat the two sets of count, image and interaction checks on the combined baseline before using them as current evidence.

### Phase Transition Rules
Keep the joined width and search repairs. Take a new baseline including both. See [155](../155-faster-second-round/spec.md) for shared measurement fixes. Its busy-machine comparison cannot clear this quiet gate.

**Timing gate for 003–008.** Keep all six Planned until the current speed work has actual Release milliseconds for all ten actions, including quiet paired readings after 001 and 002 together. Apply each child's open or cancel rule to that revision. Collect missing hidden baseline probes before deciding. Missing evidence leaves work planned. Cancel a path already meeting its goals unless repeated continuous steps miss their frame budget. Record the reason. No speculative performance edits.

Take 003, 004 and 005 in that order of priority. Independent files can proceed together. Next take 006 measurement, then decide its simpler changes and finally its optional trial. Serialize controller edits in order 005, 007, 008. A cancelled predecessor releases its files. Run timed comparisons separately and recheck the combined build.

### Shared gates
1. Add the named regression check first. Record its failure before repair. The checks are proposed, never reported as run here. Where a suspected cost fails to reproduce, omit that change. Run the child suite filters. Run `PerformanceBudget|WindowResize` once at the end across the combined work.
2. Use the hidden Release app in an isolated temporary home, activation prohibited, no frontmost or visible window. Use 150% zoom, 2160 × 1269 points, list view and open history. Use the same invented fixture, power, display and comparable load below eight with zero competing builds throughout. Run `bash app/scripts/speed/run.sh walk --app "$APP" --out "$OUT" --iterations 30` with a distinct output directory per run. Alternate baseline, candidate, baseline, candidate. Record revision, load, power and build count. Use `run.sh compare` on each pair.
3. Save median, p95 and worst milliseconds for first layout and usable content, body and measurement counts, and missed intervals at 60 and 144 Hz. For each elapsed sample use `max(0, ceil(ms * Hz / 1000) - 1)`. The flush at speed-walk.swift:473–477 cannot prove presentation. Exclude reset from attribution (536–564,821–867). Keep original stops and add readiness predicates on both versions (507–534,682–756). Use completion signals. For new probes, use OSSignposter (macOS 12) with numeric data only. Timeout is failure.
4. Require twenty consecutive one-point changes in drawn width. Check preview and window geometry after each draw. The current drag writes one stored point per step at 150% and the profile repeats step zero (speed-walk.swift:625–674,821–867). Keep that series separate. For search keep the hidden editor burst and time each prefix separately. Check exact rows and counts. Lines 615–621,734–740 give one interval for six inserts and only check for matches. Never synthesize hardware input.
5. Ready p95 goals in ms are 50 for Meetings, Back and folder, 100 for both meeting and both Chat opens, 33 for a letter and one display interval per width step. First layout goals are 50 for navigation and opens, 33 for typing and 16.7 for width (speed-signposts.swift:25–59). Log both. If the baseline is zero, a percentage saving cannot be established. Choose the affected metric before editing. For each pair calculate 100 × (baseline − candidate) / baseline. Require both gains to meet the child threshold and both absolute savings to exceed the absolute difference between baseline readings. Reject later results, regressions or inconclusive comparisons. Revert failed performance edits and remeasure. Keep proven fault fixes.
6. Compare hidden images and accessibility trees at narrow, wide and boundary sizes with fluid zoom. Preserve focus, selection, scroll place, keyboard actions, drag, undo, drafts, VoiceOver labels and order, live events and recording safety. Exercise state changes directly. For memory compare footprint and leaks at start, after the walk, after 50 visits and with `--idle-minutes 10`. Follow [151](../151-speed-and-memory/acceptance-criteria.md) AC-004, 006 and 010–012.

### Phase Handoff Criteria
Record before and after counts and times for all ten actions, residual cost by function, removed changes, missed goals and open checks. Update the implementation summary when work starts. Record design system reuse and update affected README, pictures and lists together. Require design checks to print `issues 0` and convention, catalog and playbook checks to print `violations=0`. Validate each packet strictly.
<!-- /ANCHOR:phase-map -->

<!-- ANCHOR:questions -->
## 4. OPEN QUESTIONS

Only the owner can judge actual displayed smoothness, held divider tracking, inertial scrolling, hardware typing and input composition, spoken VoiceOver behaviour, real launch and live recording feel in the app. Leave these open. No product decision is needed to start.

**Answered:** 001 and 002 are built and joined. The 001 count checks are Met and
its REQ-003 stays Unmet. The 002 fault repairs and count checks are Met and its
REQ-005 stays unproven.

**Open:** steps 003 to 008 wait on the parent timing gate. They stay Planned
until actual Release milliseconds exist for all ten actions on the combined
joined code.

## RELATED DOCUMENTS

[Parent map](../spec.md) · [Speed and memory](../151-speed-and-memory/spec.md)
<!-- /ANCHOR:questions -->
