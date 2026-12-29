---
title: "Implementation Summary"
description: "The shared parts take the shape of Untitled UI on our tokens. All four groups are built and joined in 4b155fec1. The full test on that head stays open."
trigger_phrases:
  - "parts on untitled ui implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/150-parts-on-untitled-ui"
    last_updated_at: "2026-12-29T06:00:00Z"
    last_updated_by: "layout-paper"
    recent_action: "Recorded the joined state of groups 1 to 4 in 4b155fec1 and the open checks"
    next_safe_action: "Read the open checks and the group reports"
    blockers:
      - "Full test on 4b155fec1 not ended in the sources"
    key_files:
      - "spec.md"
      - "plan.md"
      - "tasks.md"
      - "acceptance-criteria.md"
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-150-parts-on-untitled-ui"
      parent_session_id: null
    completion_pct: 60
    open_questions:
      - "Full test on 4b155fec1 not ended"
      - "Full picture pass not done"
      - "verify_item.py checks not recorded"
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: impl-summary-core | v2.4 -->
# Implementation Summary

<!-- SPECKIT_LEVEL: 2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

---

<!-- ANCHOR:metadata -->
## Metadata

| Field | Value |
|---|---|
| **Spec Folder** | 150-parts-on-untitled-ui |
| **Status** | In Progress |
| **Completed** | Not closed. Groups 1 to 4 are built and joined in `4b155fec1` |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

All four groups are built and joined in `4b155fec1`. Group 1 head is `d5c8842a1`.
Group 2 head is `b0f141952`. Group 3 head is `33ccacdf7`. Group 4 head is
`08307c7ea`. The join of groups 1 to 3 is `3d199238d`. The join of group 4 is
`4b155fec1`.

- Group 1 builds the four text sizes 11, 13, 16 and 20, part corners, one Button
  with kinds, one joined Button group, one Tabs part, no dead gaps and the two
  inks. Toolbar tabs are removed.
- Group 2 builds menus, dropdowns, selects, the search field and search window,
  the Command-K panel, tags and filter chips. The chips stay and the button only
  sorts.
- Group 3 builds dark check boxes and radios, a lighter off switch, one box
  stepper, a slider without end dots, date fields, a changeable shortcut in a box,
  field hover and error lines, Pick dates in Filter and a drop area on the Granola
  sheet. The group report says points 1 and 2 are built in part and point 3 is
  not built there.
- Group 4 builds one badge, tables where names lead, the app's own delete dialog,
  a neutral notice with Undo, a warning line without a box and the new side panel.
  The group report lists states not built.

### Group reports

| Group | Head | Report |
|---|---|---|
| 1 | `d5c8842a1` | `live/parts/report-build-1.md` |
| 2 | `b0f141952` | `live/parts/report-build-2.md` |
| 3 | `33ccacdf7` | `live/parts/report-build-3.md` |
| 4 | `08307c7ea` | `live/parts/report-build-4.md` |

### Files Changed

| File | Action | Purpose |
|---|---|---|
| `app/native/sources/native-app/design-system/` | Modified | Shared parts, tokens and corners in four groups |
| `app/native/tests/transcriber-tests/` | Modified | Part tests, page tests and pictures |
| `app/design-system/` | Modified | Component pages, DESIGN.md, tokens and pictures |
| `app/feature-catalog/`, `app/changelog/`, `sk-code--skilled-transcriber/`, `README.md` | Modified | Catalog lines, changelog, code skill and pictures |
| `THIRD-PARTY-NOTICES` | Modified | Names the open Untitled UI library at `1d8cefc` |
| `specs/system/010-app-fork-improvements/150-parts-on-untitled-ui/` | Modified | Joined state and open checks |
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

The groups were built on branch `layout-parts` in order. Each group was drawn,
answered in `decision-record.md` and then built. The reports stand in
`live/parts/report-build-1.md` to `live/parts/report-build-4.md`. Group 4 was
joined in `4b155fec1` on top of `84606f426`, which held groups 1 to 3.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| Their shape, our sizes and colours | The owner asked for our tokens and dark mode while keeping the look close to Untitled UI. Their heights would grow every row by about a third |
| No new colour | Every place of their dark ladder maps to an existing token in `tones.md` |
| Four groups, answer before build | The owner asked to judge each group. Four pages keep one review small |
| Nothing paid copied | Only the open MIT library at `1d8cefc` is read |
| Chips stay in the search window | The owner approved the chips, they take one click and all six kinds are there. The button only sorts |
| Import meetings sheet point 3 stays out of group 3 | It belongs to packet 153 and waits for its own build |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| Group 1 build | Full run `joined-parts-t3` had 12 failed tests and one failed speed budget. Later repairs ran 60 suites in `joined-parts-t4`, not a full run. `joined-parts-t5` ran 19 catalog and component page tests with 0 faults on `d5c8842a1` |
| Group 1 speed | Letter in list search 142 against 113 stored. Warnings on chat thread, Terminal page and list scroll |
| Group 2 tests | 86 suites ran once with 4 issues in 3 tests, then fixed. 21 related suites ran again with one issue, fixed, then 3 suites passed. The 86 were not all run again. Speed passed once before the last fixes |
| Group 3 tests | `joined-parts-g3t1` ran 170 suites with 10 issues, fixed. The failed suites then passed in `g3t2`. 25 touched suites passed again in `g3t3`. Speed passed before the last small fixes |
| Group 4 tests | The new suite (5 tests) passes. All suites ran once before fixes. After the fixes 139 suites passed. Speed passed once before the last small changes |
| Round 56 on `84606f426` | 10,215 tests with 7 failed tests. Speed passed with Terminal 612 of 600 and long chat 374 of 320. Release stopped at a marker repaired in `5933e0f85`. 1,311 pictures drawn, not looked at and not filed |
| Back to list check | Failed once in round 56. Passed 3 of 3 alone with the same counts in `runs/pace56.log`. The failure came from load and needed no repair |
| Group 4 join | `4b155fec1` had no conflicts, checks 0 and looked-at pictures. The full test after the join has not ended in the sources used here |
| Tests against old code | Not run in any group report |
| `PerformanceBudgetTests` | Not reported as 0 on the joined head. Each group records its speed test passing before later fixes or failing in group 1 |
| Checkers | Reports record 0 faults in the checks they name. Group 1 records the convention check at 307, the same as `join-1225` |
| Packet validation | Validated on 2026-12-29 after this paper pass |
<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. **Full test on the joined head is open.** The last full run in the sources is
   round 56 on `84606f426` with 7 failed tests. Commit `ae6ef5e65` repairs them.
   The full test on `4b155fec1` started as `next57` and has no result in the
   sources.
2. **Pictures are not complete.** Group 1 says six pictures show the old look and
   its picture look was a sample. Group 2 names one filed picture with no shot.
   Group 3 has no picture of the Pick dates panel and did not redraw filed page
   screenshots. Round 56 drew 1,311 pictures that were not looked at and not
   filed.
3. **Group reports record partial reruns.** The new tests were never run against
   the old code. Group 2 did not rerun all 86 suites after its last fixes. The
   speed test passed before later small fixes in groups 2 to 4.
4. **Some drawn states are not built.** The reports list the differences. Group 3
   point 3 is not built there. Group 4 has no loading or failed delete states and
   no full tooltip sweep.
5. **Larger checks are open.** The `verify_item.py parts-drawing` and `parts-build`
   results are not in the sources. The 71-part check is not recorded there.
<!-- /ANCHOR:limitations -->
