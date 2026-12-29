---
title: "Implementation Summary"
description: "One budget step, two test bundles, the base against itself as control, in fresh processes side by side. Proven twice: the same version shows no difference and a planted slowdown is found."
trigger_phrases:
  - "honest timings implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/155-faster-second-round/001-honest-timings"
    last_updated_at: "2026-12-29T12:00:00Z"
    last_updated_by: "layout-spd1"
    recent_action: "pair.py built; control and planted slowdown proven; speedtest59 hint read as noise"
    next_safe_action: "Steps 002 to 010 compare their base and candidate caches with run.sh pair"
    blockers: []
    key_files:
      - "app/scripts/speed/pair.py"
      - "app/scripts/speed/run.sh"
      - "app/scripts/speed/README.md"
      - "app/native/tests/transcriber-tests/performance-budget-tests.swift"
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-spd1"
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
| **Spec Folder** | 001-honest-timings |
| **Status** | In Progress |
| **Completed** | 2026-12-29, simpler method built and proven. The thorough method of spec.md is not built |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

The owner asked for less engineering in tests. A simpler method gives the certainty the next nine
steps need: interleaved runs, a control of the same version against itself, and counts beside
times.

`bash app/scripts/speed/run.sh pair --base CACHE_A --candidate CACHE_B --step NAME --out DIR`
runs `app/scripts/speed/pair.py`. A and B are lane caches with a built test bundle. Every round
starts three fresh processes side by side: A, A and B, each in a home of its own, so all three
meet the same load. Each process measures the named step of the performance budget test six times
and reports the median of the last five. The two A runs give the control gap. B costs more or less
only when every one of three rounds puts B beyond the largest control gap, in the same direction.
A busy moment widens the gap, so noise can hide a difference but cannot make one. `pair.json` keeps
every reading, the raw samples, the work counts, the load before and after each process and the
SHA-256 of both test executables. A bundle that changes during the run fails it.

The decision on instructions comes first. A busy Mac hardly moves them: the control gaps of
`go to Meetings` stayed within 0.25% at a load of 25 to 32. Milliseconds stand beside them and
follow the load: their control gaps on the same runs reached 17%.

In `performance-budget-tests.swift`, `TRANSCRIBER_BUDGET_ONLY` names one step. The other steps
still act six times, as the checks between steps expect, but without waits or arrival checks,
and the process ends right after the named step. `TRANSCRIBER_BUDGET_PLANT` adds thousands of loop
turns inside that step's measured window. Without these variables the test runs as before.

### Files Changed

| File | Action | Purpose |
|---|---|---|
| `app/scripts/speed/pair.py` | Added | The paired comparison with its control |
| `app/scripts/speed/run.sh` | Changed | `pair` command |
| `app/scripts/speed/README.md` | Changed | Section 6, the pair method |
| `app/native/tests/transcriber-tests/performance-budget-tests.swift` | Changed | One named step, the planted slowdown |
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

Build `runs/spd1/b1` and `runs/spd1/b2`. All results are in `L/live/spd1/` (L is the lanes
folder of the layout work).

| Run | What | Instructions | Milliseconds |
|---|---|---|---|
| `aa-meet` | Same build against itself, `go to Meetings` | No difference shown. B vs A +0.12, -0.18, +0.10%, control gaps up to 0.25% | No difference shown, control gaps up to 17% |
| `plant-meet` | B with 2 million planted turns, about 4,000 M | B costs more in all three rounds, +490% | B costs more |
| `plant20-meet` | B with 20 thousand planted turns, about 40 M or 5% | B costs more in all three rounds: +5.09, +4.89, +4.96%, control gaps up to 0.42% | No difference shown: the 5% drowns in the load |
| `aa-chat` | Same build against itself, `go to the chat page` | No difference shown. B vs A -24.3, -1.4, +2.5%, control gaps up to 12.6% | No difference shown |

**The speedtest59 hint.** `go to the chat page 1597.4 of 1460.0` (`runs/speedtest59.log`) is noise,
not a proven slowdown. In the same build the step's own repeats fall in two groups: about 800 to
880 M and about 1,350 to 1,920 M. The median of five then depends on how many cheap repeats a
process draws. Nine processes of one build gave medians from 1,124 to 1,581 M, and earlier joined
runs read 1,377, 1,500, 1,407, 1,411 and 1,478. A process that draws no cheap repeat lands at 1,580
to 1,650, where 1597.4 stands. The two groups differ by about 700 M, a cost this step pays on some
visits and not on others. Its cause is not known yet. Step 006 (Chat validation) is the first place
to look. Until it is found, this step can only show a change larger than about 13%.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| Measure in the debug test bundle the lanes build, not the hidden Release app | The lanes may build and measure only through `lane.sh` and `pool.py`. Release speed builds would need a second build path |
| Decide on instructions, print milliseconds beside them | Instructions held within 0.25% at load 32. Milliseconds moved 17% between two runs of one build |
| Run A, A and B side by side | All three meet the same load, and one comparison takes about a minute |
| Three rounds and the rule "every round beyond the largest control gap" | In a replay of random noise this calls a version against itself different about 1 time in 100 and finds a difference of four control deviations about 8 times in 10. Two rounds give 6 in 100 |
| No resampling, no p95 of 30 repeats, no 64-pair blocks | The same rule on three rounds already rejects noise, and the owner asked for less |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:left-out -->
## Left Out, And Why

| From spec.md | Why it is left out |
|---|---|
| REQ-001 one-point drawn moves in the walker at 150% | It repairs the hidden Release walker, which the lanes do not build. The budget test is what the steps compare |
| REQ-002 receipts with generations and paced prefixes | Each step already checks its arrival, and the counts stand beside the instructions |
| REQ-003 10,000 resamples, two groups of eight pairs, balanced AB and BA | Three rounds with a control give the same answer on the proofs above at a tenth of the cost |
| REQ-004 independent identical binaries | One build against itself is the control. A second identical build costs another full build |
| Build manifest beside each speed build | The SHA-256 of both test executables, before and after, is the identity check |
| Thermal state, power mode, display checks | The load and running builds are logged per process. Instructions do not depend on them |
| First visits of every tab, idle, memory over 500 visits, streams | Each later step adds the scenario it needs |
| The constant `width measurements=0` count | The counter it read was removed earlier, so it is always 0. Removing the column touches the shared step code that step 002 also edits. Left for a later cleanup |
<!-- /ANCHOR:left-out -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| Swift syntax | `swiftc -frontend -parse performance-budget-tests.swift` passed |
| Builds | `runs/spd1/b1`, `runs/spd1/b2`: build exit 0 |
| Control, same build | `aa-meet` and `aa-chat`: no difference shown on instructions and milliseconds |
| Planted slowdown | `plant-meet` (+490%) and `plant20-meet` (+5%): found in all three rounds |
| Time of one comparison | `plant20-meet` alone: 54.6 s for nine processes at load 19 |
| Full budget without the variables | `runs/joined/joined-spd1-1`: PerformanceBudget and SpeedSignpost passed, 0 issues, chat page 1436.3 M |
| Replay | `pair.py replay` on `aa-meet`, `plant-meet`, `aa-chat`: saved verdicts match |
<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. **A minute only when alone.** A comparison alone took 55 s. The first three ran at the same
   time, nine processes each building the invented library, and took 6.5 to 7 minutes each. The
   readings were as steady, only slower.
2. **Base without the named step.** A base built before this change ignores
   `TRANSCRIBER_BUDGET_ONLY` and runs the whole budget, about 4 minutes per process. It still
   reports the step and the comparison stays valid, only slower.
3. **Bimodal steps.** `go to the chat page` cannot show changes below about 13% until its dear
   visits are explained.
4. **Milliseconds.** Side by side processes compete, so milliseconds are descriptive. Use
   `--one-by-one` when a step must be judged on time.
<!-- /ANCHOR:limitations -->
