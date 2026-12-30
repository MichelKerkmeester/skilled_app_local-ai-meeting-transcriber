---
title: "Implementation Summary"
description: "After Stop each turn is matched against the speaker intervals near it, not against all of them. An invented hour in one room costs 80 percent fewer instructions in the debug build, with the same transcript."
trigger_phrases:
  - "speaker lookup implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/155-faster-second-round/008-speaker-lookup"
    last_updated_at: "2026-12-30T07:30:00Z"
    last_updated_by: "layout-spd2"
    recent_action: "Interval order per route per pass; SpeakerCost tests and pair"
    next_safe_action: "Join layout-spd2; take a calm release reading if wanted"
    blockers: []
    key_files:
      - "app/native/sources/native-app/speaker-attribution.swift"
      - "app/native/sources/native-app/transcript-formatter.swift"
      - "app/native/sources/native-app/transcript-reconciler.swift"
      - "app/native/tests/transcriber-tests/speaker-cost-tests.swift"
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
| **Spec Folder** | 008-speaker-lookup |
| **Status** | In Progress |
| **Completed** | 2026-12-30 |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

Every turn scanned every diarized interval, several times between the reconciler and the
formatter. `SpeakerIntervals` keeps the intervals of one route in time order, with the greatest end
up to each position, for one pass. A turn reads only those that can touch it, in their original
order, so sums and ties are unchanged. The two second nearest speaker fallback still reads the
whole list. A list with a time that is not a number, or a turn that would read most of the list,
takes the old scan. Nothing is stored, nothing can throw, and `meeting-session.swift` is untouched.
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

**Count.** By reading: 3,600 turns against 3,600 intervals is 12,960,000 comparisons a pass. After:
`SpeakerCost.sparse` reads at most two intervals a turn on average.

**Pair** (`L/live/spd2/pair-008`, base `runs/spd2/base155`, candidate `runs/spd2/c155`), budget step
`label the speakers of a long meeting`: reconcile and format of 1,800 turns in one room, two
voices. Load 4.5 to 4.7.

| Metric | Base | Candidate | Verdict |
|---|---|---|---|
| Instructions | 25,614 to 25,623 M | 5,169 to 5,175 M | -80%, all rounds, control gaps 0.03% |
| Milliseconds | 1,282 to 1,432 | 216 to 221 | -83%, all rounds |

All 99 printed transcripts of both builds have one digest, `4d3e4e43843f9099`.

**Release, lookup alone** (`L/live/spd2/speaker-lookup-release.swift`, `swiftc -O`, seven passes,
load 6.6 to 25): 1,800 turns 12.5 ms before and 2.3 ms after, 3,600 turns 46 ms before and 4.7 ms
after. So a person gains about 10 ms for an hour in one room and 40 ms for two hours. That is under
the step's estimate of 25 to 125 ms, and under its 20 ms gate at one hour. The change is kept on
the pair of the debug builds; whether 10 to 40 ms is worth 75 lines is the owner's choice.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| Keep the old scan as the reference and the fallback | Tests compare the two, and odd input behaves as before |
| Candidates in their original order | Float sums and ties stay bit for bit |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| SpeakerCost | 200 seeded lists, out of order, nested, reversed, plus not a number and boundaries: same speaker and same file rule |
| Speaker, transcript, meeting and Stop suites | `joined-spd2-155b`, 205 suites, passed |
| Pair | -80% instructions, same transcript |
<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. The measured part is reconcile and format, not the whole Stop to saved summary. Recognition,
   diarization and the summary model were not run.
2. A call with one voice on each side skips this work and gains nothing.
3. No test injects a failure in the middle of a Stop: the change is a pure read with no throw and
   no write. The existing Stop failure suites ran unchanged.
4. Found, not repaired: `TranscriptReconciler.dedupeSystemSegments` still compares every system
   turn with every other, which is likely the larger cost of a long call with many system turns.
<!-- /ANCHOR:limitations -->
