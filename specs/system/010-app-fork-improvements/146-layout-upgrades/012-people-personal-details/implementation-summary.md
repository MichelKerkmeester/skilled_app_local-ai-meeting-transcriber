---
title: "Implementation Summary"
description: "Planned only. Nothing of people personal details is built yet."
trigger_phrases:
  - "people personal details implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/012-people-personal-details"
    last_updated_at: "2026-12-28T05:53:00Z"
    last_updated_by: "claude-session"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "Budget rerun, drawing review and operator answer stay open"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-012-people-personal-details"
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
| **Spec Folder** | 012-people-personal-details |
| **Completed** | Built and drawn. Open: the budget rerun (AC-012, T012) and the drawing review with operator answer (AC-022, T016, T017) |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

- Two additive tables, `meeting_person_details` and `meeting_person_custom_fields`, with a dated SQLite backup before their first creation on a library that already holds people. A failed backup leaves no tables and the next launch tries again.
- A details store: typed reads in one batch for the table and one read for the open person, one transaction per save, value checks with the reason under the field, merge fill with a journal and undo, and a details use in the removal check.
- A Details tab between Card and Timeline with Work, Personal and Contact, read at rest on the menu row step and edited in one frame per group with the words standing directly in their rows. The panel head and the table row show the job title and company under the name. The Card tab gained a note under Recent meetings.
- People with typed details stay listed without a voice. The People search matches job title and company. Clearing meetings removes the details with the people, and `speakers remove-person` refuses a person with typed details and says so.
- The privacy suite walks the chat history, the summary prompt, an export, the command line, the global search and the sync records with marker values in every field.
- Schema guide, feature catalog and manual playbook describe the fields, the backup and the privacy rule. No shared design-system part changed, so no design-system entry changed. The wanted changelog and code skill text stand in the phase handover for the main session.
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

Built in the `layout-012` worktree on the joined phase 011 base. The build and picture run is the lane run recorded under Verification. Per the code-first rule of 26 December 2026 the lane run built and drew pictures only. The new suites were written and compile in that build. They did not run. The main session runs the full tests once on the joined version.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| Own tables instead of new columns on people | The people rows feed a search index and triggers and stay untouched |
| A backup before the first creation | The migration only adds, and the operator asked for the backup rule of the app |
| Typed values only | The operator wants them entered and nothing guessed |
| Not in the global search, export or command line | Each of those can show or send a detail outside the People page |
| The details are stored like meetings are today and the Details tab and the documents say so. | the operator chose this on 2026-12-26 with the answer Yes, and say so. |
| Chat, summaries, command line, export and sync never see details. | each can send them off this Mac or out of the app. |
| The People search matches job title and company and the global search does not. | a detail then shows only on the People page. |
| The time zone is an optional picker beside Location in the edit state and without one no local time shows. | a zone worked out from a typed place would be a guess. |
| A birthday gives the age and a typed age stays as typed with its year. | the app cannot know when a typed age changes. |
| Gender offers Woman, Man, Non-binary, Not set and typed words. | the operator drew the four and a person may need another word. |
| Details save in private mode. | a person types them on purpose. |
| Copy from contact is out of scope. | every field is typed by the person. |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| Page and data in the code | Read at `52b693e8a`, then read again on the joined phase 011 base |
| Lane build and pictures, runs `build-4` and repair rounds `repair1` to `repair7` | `RESULT PASSED`, build complete with warnings only, pictures written with 0 issues. The last run `repair7` ran from the clean commit `7934ffa5b` and drew the two drawing pairs, Card with its note, the empty, long, many, narrow and long-name states, and the five views for Details and for the edit form |
| Tests | Written and compiled in the lane build. Not run, by the code-first rule. The main session runs them once on the joined version |
| Performance budget | Not run, by the code-first rule. Before numbers stand in `runs/002/base/PerformanceBudgetTests.log` |
| Convention, catalog anchors and playbook checkers | `violations=0` each |
| Strict validation of this packet | `RESULT: PASSED` after repairing the derived graph metadata |
| Drawing loop | Repair round 1 pictures stand in `live/012/repair-1` beside `people-3` and `people-4`, with the five views for Details and for the edit form in `views/`, and Card with its note as `people-2`. The differences that stay stand in `live/012/proposed.json`. The reviewer session and the operator answer stay open for the main session on the joined tree |

Differences from the drawings that stay, each with its source. They stand in `proposed.json` beside the repair report:

- Field rows stand on the menu row step of 32 points where the drawing steps 28. Source: `TranscriberRowHeight.menu` in `app/native/sources/native-app/design-system/tokens/size-ladder.swift`, named by REQ-011.
- The value column starts 85 points from a group heading where the drawing starts 93, because the label column is the least width that keeps the longest label word whole and the panel is narrower than the drawn one. Source: `app/native/sources/native-app/person-details-view.swift`.
- The panel is 284 points wide where the drawing draws 300. Source: the fluid side panel length in `app/native/sources/native-app/design-system/tokens/fluid.swift`.
- A lock stands beside a name from Contacts in the table. Source: `specs/system/010-app-fork-improvements/146-layout-upgrades/011-people-table-and-panel/spec.md`.
- The Source column reads Calendar where the drawing reads Meeting. Source: `app/native/sources/native-app/people-list-layout.swift`.
- The chosen row of a menu carries its check in the mark column at the left of the row where the drawing puts the check at the right. Source: `app/native/sources/native-app/design-system/organisms/action-panel.swift`.
- The bar names the page and the edited person where the drawing bar reads the totals alone. Source: `app/native/sources/native-app/design-system/organisms/action-bar.swift`.
<!-- /ANCHOR:verification -->

---

Paperwork pass, 2026-12-28: the eight PersonDetails suites and PeopleViewModelTests passed in joined-36. The Details tab was rebuilt by 039-people-and-dictionary-panels and its suites still pass. PerformanceBudgetTests failed in joined-36-speed on the list scroll and Terminal steps, so the budget comparison stays open. `drawing-check.py check 012` printed no check yet, RESULT: FAILED.

Strict validation, paperwork pass 2026-12-28: `validate.sh --strict --quiet` prints RESULT: PASSED after repair-derived.

<!-- ANCHOR:limitations -->
## Known Limitations

1. Other programs that run as the same user can read the database file.
2. The local time needs a time zone choice that the drawing does not show.
3. The tests did not run under the code-first rule, so every criterion that rests on a test stays Unmet until the joined run. Keys, hover, double click and the row play button opening the panel cannot be proven by pictures.
4. The operator answer on the live comparison and the try in the running app stay open.
<!-- /ANCHOR:limitations -->

---

