---
title: "Implementation Summary"
description: "The People page as a table with contact bars and a panel with Card, Timeline and Voice for one person."
trigger_phrases:
  - "people table and panel implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/011-people-table-and-panel"
    last_updated_at: "2026-12-28T05:53:00Z"
    last_updated_by: "claude-session"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "Operator answer and try stay open, table suite needs a rerun"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-011-people-table-and-panel"
      parent_session_id: null
    completion_pct: 85
    open_questions: []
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
| **Spec Folder** | 011-people-table-and-panel |
| **Completed** | Built. Open: the operator answer, the try in the running app, and CHK-020 and CHK-022 after PeopleTableTests failed in joined-36 |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

The People page is a table with a contact column and a panel beside it for one person. The panel has the tabs Card, Timeline and Voice. The page bar of phase 001 holds the search field and the scope chip. The sort chip is gone and a heading click sorts. Return opens the panel.

| File | Change |
|---|---|
| `people-table-layout.swift` | Contact column with its drop order, the People group, Last met as the default sort, the columns the panel hides, the keys for open and close |
| `people-table.swift` | Two line rows with faces, the contact bar cell, the plain voice cell, a double click on the name and the email |
| `people-view.swift` | The page bar, the panel beside or over the page, row click and keys, Ask about the person, the bar words |
| `person-card-view.swift` | Created. Panel state by id, the reads of one person, Card with figures and tickable tasks, Timeline in pages of 20, Voice samples |
| `people-view-model.swift` | Contact counts on each person, panel reads off the main thread, the meeting ids of one person for chat |
| `speaker-identity-store.swift` | Meetings of one person with their notes, contact counts of 30 days in one query, speaking seconds and recorded length per person |
| `controller.swift` and `meeting-chat-coordinator.swift` | A chat limited to the meetings of one person, with typed words kept |
| `dashboard-root-view.swift` and `meetings-list-layout.swift` | Ask with its own words goes to the page through askRequest |
| Design system parts | The unknown dashed avatar, meter width and tint, the plain group heading, askLabel on the action bar, the centred detail pane head |

An earlier worker built the first version of this phase and stopped before its first build. This session read that diff in full, kept what fits the spec and repaired the rest. The first run compiled with no error and failed nine test expectations. Round 2 repaired them.

A repair round then compared the pictures with the drawings again and found the faults the first judging had marked as same. The columns now stand at the widths the board draws with the Email column taking what the fixed columns leave, headings faces group titles and row lines share the page insets, trailing headings end where their numbers end, cell words use the caption roles, and the line about the bars stands only while the bars show. A new test measures the columns and those frames. The views at the smallest window and at 1000 and 1920 points and at 150 and 200 percent were drawn and looked at in that round, table and open panel each time.

## What stayed

Every action of the old page stands where the spec names it. `PersonPanelTests` compares the action ids. Rename, Edit email, Play sample, Play a chosen sample, Merge with, Open a meeting, Delete a sample and Forget voice stand in the Actions panel and the right click menu. Forget all voices, Review older meetings and Voice settings and calibration stand in the Actions panel. The lock beside a name from Contacts, the line on where to change it, the empty states, the note on the 20 newest unnamed voices and the failed load state stay as they were. The hint to play a sample stays on the Needs a name line.

Gone by the spec and the drawing: the sort chip, the fold triangle and its arrow keys, the sample bars in the Voice cell and the Play hint and Edit email second action on the bar. The meetings of the fold stand on the Timeline tab and in Open a meeting. The samples stand on the Voice tab.

## Repairs in shared parts of phase 001

| Part | Repair |
|---|---|
| `detail-pane.swift` | The close button stands on the middle line of the face and the title block. The gap to the top row is spacing4. The title carries its tooltip |
| `avatar.swift` | The unknown face is an empty circle with a dashed edge, for a voice nobody named |
| `editable-table.swift` | The meter takes a width, a tint and no minimum fill at zero. The group heading takes the plain style for a table whose rows carry hairlines |
| `action-bar.swift` | Ask takes its own words through askLabel |

<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

The performance budget ran on the unchanged code first. The table and panel were then built and tested. Round 1 failed nine expectations in three suites and the panel did not open in the pictures, because the selection follow closed it before the first read landed. Round 2 fixed the follow by id, seeded the quiet person with a confirmed voice and repaired the nine expectations. The tests that changed are the ones the spec moves: Return, the bar words, the drop order at one width, the row words and the email field probe.

Round 1 ran 78 tests in the people suites and the performance budget. It failed nine expectations in three suites. Round 2 ran the same suites plus the design system manifest and catalogue suites (89 tests) and failed one expectation. The final run passed all 89 tests in 8 suites, the performance budget and the picture run with 0 issues.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| The panel is new and the table stays | The table already edits, sorts and plays and the drawing keeps it |
| No model writes the Timeline line | A summary per person would send a person to a model and the operator asked for none |
| Talk time comes from stored voice prints | The meeting page already uses those seconds |
| A click on a row opens the card, Command-R and Edit rename and a double click on the name renames | One click then does one thing and renaming stays two ways away |
| A double click on the email edits it | The email follows the rule of the name and Edit email stays in Actions |
| The fold triangle goes and its meetings live in the panel as drawn | The panel shows the same meetings and more |
| The Voice tab is the sample list with play, delete and Forget voice | It holds every voice action of today |
| The Timeline line is the count of open tasks, else the first decision | Both are already in the notes and no model is asked |
| Edit starts a rename until phase 012 opens its Details editing | The name is the one thing to edit before then |
| Details tab, job title and note stay out | Phase 012 owns typed details |
| The bar shows Name voice while an unnamed voice is the first row | Nothing is chosen at rest and no row wears a plate, as on the page before this phase. The bar names the first row Return would act on, and the drawing shows Open card there |
| Locks stand beside Contacts names in the pictures | The spec keeps the lock as it is. The drawing draws no lock |
| Calendar stands where the drawing says Meeting | The spec names the source words and calls Meeting sample text |

<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| Build | No error in round 1 or round 2 |
| People suites and panel suites | Round 2 numbers stand under How It Was Delivered |
| Design system manifest and catalogue suites | Round 2 |
| `PerformanceBudgetTests` | 0 failures before and after. The suite has no People step, so the Meetings steps stand as the before and after numbers |
| Pictures people-1, people-2 and people-5 beside the drawings | Two rounds in `drawing-check.json`. Round 1 found the closed panel. Round 2 is the judged round |
| Views smallest, 1000, 1920, 150 and 200 percent | Drawn and looked at in the repair round, table and open panel each time. Nothing is cut or overlaps. At 1000 points the contact column has given way, at 150 percent the panel covers the page, and at 1920 points the centred column holds with the Email column taking the extra room |
| Checkers | Convention, catalogue anchors, playbook scenarios and notice lines print 0 violations |
| Strict validation of this packet | `RESULT: PASSED` |

Instructions of the budget suite in millions. Before from the run on the unchanged code.

| Step | Before | After |
|---|---|---|
| go to Meetings | 1032.3 | 1043.7 |
| open a folder | 924.4 | 936.7 |
| open a subfolder | 1067.0 | 1080.7 |
| back to the list | 1033.3 | 1043.3 |
| open a middle meeting | 683.0 | 683.8 |
| open the longest meeting | 762.4 | 766.8 |
| letter in the list search | 91.7 | 91.6 |
| letter in global search | 3.5 | 3.6 |
| arrow key in the list | 183.6 | 185.5 |
| scroll the list by 600 points | 193.0 | 196.6 |
| unchanged refresh | 7.9 | 7.8 |
| list at rest, per second | 0.2 | 0.4 |
| paused recording at rest, per second | 1.5 | 1.3 |

Open is the operator answer on the live comparison. `python3 ../scripts/drawing-check.py check 011` therefore fails on the answer alone. Keys, hover and double clicks are not proven by pictures. The try in the running app is the operator's.
<!-- /ANCHOR:verification -->

---

Paperwork pass, 2026-12-28: PersonPanelTests, PersonPanelFactsTests and PeopleViewModelTests passed in joined-36. PeopleTableTests failed there on the faces test (people-table-tests.swift:559 in that run) and the test changed after the run in e5e4deaf1, so no current run proves the table suite. PerformanceBudgetTests failed in joined-36-speed on other pages. `drawing-check.py check 011` printed no check yet, RESULT: FAILED.

Strict validation, paperwork pass 2026-12-28: `validate.sh --strict --quiet` prints RESULT: PASSED after repair-derived.

<!-- ANCHOR:limitations -->
## Known Limitations

1. Talk time counts only meetings whose voices were measured.
2. The Voice tab shows Forget voice only while the person has a sample. With none it reads No voice yet.
3. A click on the play button of a row may also open the panel through the row click. The running app try settles it.
4. The contact bar takes keyboard focus in each row, so Tab can rest on a bar. Hover and focus show its words, as the spec asks.

<!-- /ANCHOR:limitations -->

---
