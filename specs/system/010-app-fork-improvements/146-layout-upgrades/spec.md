---
title: "Feature Specification: Build the approved page layouts"
description: "Builds the 18 page layouts the operator approved on 2026-12-26, in 36 planned phases that share one set of page parts."
trigger_phrases:
  - "layout upgrades"
  - "approved page layouts"
  - "build the new layouts"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades"
    last_updated_at: "2026-12-26T07:05:00Z"
    last_updated_by: "layout-planner"
    recent_action: "Planned 36 phases from the approved drawings, 036 added"
    next_safe_action: "Wait for the go of the operator, then build phase 001"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-upgrades-plan"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: phase-parent-spec | v2.3 -->

<!-- SPECKIT_LEVEL: phase -->
# Feature Specification: Build the approved page layouts

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|-------|-------|
| **Level** | 2 |
| **Priority** | P1, layouts approved by the operator on 2026-12-26 |
| **Status** | In Progress |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | `../spec.md` |
| **Parent Packet** | system/010-app-fork-improvements |
| **Predecessor** | 145-layout-proposals |
| **Successor** | None |
| **Handoff Criteria** | The go for all phases stands since 2026-12-26, and each phase passes `scripts/verify.sh` |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
The operator wrote on 2026-12-26: "Start creating phases or multiple phases per request design upgrade".

Pages of the app place titles, searches, details and selected rows in different ways, and several lack what the operator asked for, such as a timeline that can be pulled smaller, personal details on a person and panels of any width. The approved layouts of all 18 pages exist only as drawings.

### Purpose
Every page of the app looks and works like its approved drawing, follows the window width and loses no function without a yes.

> **Phase-parent note:** This spec.md is the ONLY authored document at the parent level. All detailed planning, task breakdowns, checklists, and decisions live in the child phase folders listed in the Phase Documentation Map below. This keeps the parent from drifting stale as phases execute and pivot.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- The approved layout of each of the 18 pages, with one phase per upgrade that can land alone.
- The drawings as they were approved, kept as source under `mockups/`. The object `R4` in `mockups/pages-5.js` holds the last version of each page.
- What a person loses or finds in another place, named in each phase.
- Rem tokens, the size ladder and the fluid scale of `app/design-system/README.md` in every phase. The drawings show a frame 1120 points wide, so their numbers map to ladder steps.

### Out of Scope
- Installing, pushing or deleting app data without the yes that each of these needs.
- The shared divider for panels of all pages, which packet 144 plans.
- Board, Widgets and OpenRouter, which were removed for good.
- Removing the Today band with its day line.

### Files to Change
Each phase names its own files. This table is the summary.

| File Path | Change Type | Phase | Description |
|-----------|-------------|-------|-------------|
| `app/native/sources/native-app/design-system/` | Modify | 001 | Shared page parts |
| `app/native/sources/native-app/` | Modify | 002 to 035 | The pages, named in each phase |
| `app/native/tests/transcriber-tests/` | Modify | All | Tests and pictures |
| `app/` | Modify | All | Documents and changelog |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:phase-map -->
## PHASE DOCUMENTATION MAP

> This spec uses phased decomposition. Each phase is an independently executable child spec folder. All implementation details (plan, tasks, checklist, decisions, continuity) live inside the phase children.

| Phase | Folder | Focus | Status |
|-------|--------|-------|--------|
| 1 | 001-shared-page-parts/ | One page bar, detail pane, row, table head and control height for every page | In Progress |
| 2 | 002-meetings-day-timeline/ | The day timeline over Desk and Cards, pulled to two rows, one row or folded | In Progress |
| 3 | 003-meetings-timeline-view/ | Timeline as a third view beside Desk and Cards, two weeks on one clock | Planned |
| 4 | 004-meeting-notes-outline/ | Meeting page, notes with an outline, times that open the words said and a details pane | In Progress |
| 5 | 005-meeting-transcript-player/ | Meeting page, transcript rows with a player that shows a lane per speaker | Planned |
| 6 | 006-calendar-day-view/ | A calendar day with its hours and what to prepare | In Progress |
| 7 | 007-calendar-week-and-month/ | Week and month views with a detail pane and a date picker | Planned |
| 8 | 008-folders-in-one-list/ | Folders that open in place in one list with fixed columns | Planned |
| 9 | 009-folders-drag-target/ | Dragging into a folder with a closed hand and one clear target | Planned |
| 10 | 010-search-panel/ | The search panel of today with straight columns and a state before typing | In Progress |
| 11 | 011-people-table-and-panel/ | People as a table with a panel for card, timeline and voice | In Progress |
| 12 | 012-people-personal-details/ | Job title, location, age, gender and own fields on a person | In Progress |
| 13 | 013-dictionary-words/ | All words with the detail of a word beside them | In Progress |
| 14 | 014-dictionary-review/ | Reviewing suggested words one at a time | Planned |
| 15 | 015-templates-block-editor/ | Templates built from blocks with a live example | In Progress |
| 16 | 016-templates-resizable-panels/ | All three Templates panels pulled wider or narrower | Planned |
| 17 | 017-dictations-feed/ | Dictations as a feed with their full text | In Progress |
| 18 | 018-insights-story-and-ranking/ | Insights with a story on top and a ranking that opens | In Progress |
| 19 | 019-insights-fluid-layout/ | Insights at every window width under the fluid scale | Planned |
| 20 | 020-chat-page/ | The chat page with its scope, steps and numbered sources | In Progress |
| 21 | 021-chat-beside-a-meeting/ | Chat docked beside a meeting and its suggestion in the note | Planned |
| 22 | 022-terminal-meeting-files/ | The terminal with the list of meetings beside it | In Progress |
| 23 | 023-settings-grouped-cards/ | Settings in groups by when they apply | In Progress |
| 24 | 024-models-jobs/ | Models by job with speed and accuracy | Planned |
| 25 | 025-models-compare/ | Two models beside each other on one own recording | Planned |
| 26 | 026-shortcuts-in-row/ | A shortcut changed in its own row | Planned |
| 27 | 027-first-start-checklist/ | First start as one checklist of seven steps | In Progress |
| 28 | 028-first-start-voice-test/ | A voice test inside the first start | Planned |
| 29 | 029-floating-recorder/ | The floating recorder on one line, with more under the pointer | In Progress |
| 30 | 030-meetings-desk-and-cards/ | Desk and Cards as the views of the Meetings page, built after 002 and before 003 | In Progress |
| 31 | 031-audio-cleanup-and-automatic-summary/ | Delete audio after a time and write a summary automatically, the two drawn settings the app lacks, built after 023 | Planned |
| 32 | 032-token-system/ | One token system: a plain step scale, four thin families, one catalog and one checker scope, lanes file by file with identical pictures, then the named visible corrections, built after every page phase | Planned |
| 33 | 033-component-pages/ | A page beside every component: one md per component next to its Swift file with properties, tokens and where it is used, after the token names of 032 settle | Planned |
| 34 | 034-designer-quick-steps/ | The quick steps for designers: a start page with six recipes and plain router words, `app.sh look <page>`, `app.sh check-design` with its lane, and the words of each page in one Swift file, after 033 | Planned |
| 35 | 035-design-panel/ | The design panel in V1 to V7 order: try file, live panel, Save into the Swift source, type, words, every part sampled on the Components screen, and the design module trial under its stop rule, after 034 | Planned |
| 36 | 036-design-system-library/ | A browsable design system: one folder per part, token file and app page with README, code and picture through links, guides, and every README short enough to scan by one template | In Progress |

### Phase Transition Rules

- Phase 001 lands first. After it the pages are independent of each other, apart from the pairs in the table below
- Phase 032 waits for every page build, and lands before the one full test. Phase 033 waits for build-032, and lands before the full test and before the designer phases
- Phase 034 waits for build-033, and lands before the one full test. Phase 035 waits for build-034, and lands before the full test
- Phase 036 waits for build-033, runs beside the last lanes of 032 and 034, and lands before the full test
- A phase may start on the unfinished branch of the phase it depends on. It is joined and recorded only after that phase passes `scripts/verify.sh <number> build`. The operator's answer closes a phase and holds no other phase back
- `loop.md` holds the two stages of each phase, and `goal.md` in each folder says when it is done
- Parent spec tracks aggregate progress via this map
- Use `/speckit:resume [parent-folder]/[NNN-phase]/` to resume a specific phase
- Run `validate.sh --recursive` on parent to validate all phases as integrated unit

### Drawing Loop

Every phase with a drawing runs this loop before it closes. The map of phases and drawings is `mockups/drawings.json`, the pictures stand in `mockups/approved/`.

1. **Draw.** Add a picture of each drawn state to the picture run, with the invented content of the drawing. Take it as `<name>@1120x660@scale100`, so both have one size and one scale.
2. **Lay side by side.** `python3 scripts/drawing-check.py sheet <phase> <pictures> <run>` takes pictures of a run and puts the drawing, the live picture, one over the other and the difference on one sheet.
3. **Judge.** A reviewer who did not build the page judges eight points for each pair: parts, order, alignment, sizes, type, colour, words and state, and each criterion in the code. `drawing-check.py prompt <phase>` prints the question, one read-only Sonnet run answers it and `review` names its session. Every difference becomes a finding.
4. **Repair or accept.** A finding is repaired, or accepted with a reason and its source: a token or ladder step of the app, a decision in the phase or a word of the operator. After a repair the loop starts at step 1 with a new round.
5. **Look wider.** The page is looked at in the smallest window, at 1000 and 1920 points and at 150 and 200 percent. A drawing shows one size, so these follow the fluid rules.
6. **Try it.** Pulling, dragging, hovering and keys are tried in the running app, since a picture proves none of them.
7. **Show.** The pairs go on the private live page beside the proposals. The operator looks there and answers in the question dialog, and `answer` names that session.
8. **Check.** `python3 scripts/drawing-check.py check <phase>` passes only when all of this holds. It reads the verdicts from the session files, never from a typed record.

After five rounds, or two rounds with the same open difference, the phase stops and the operator decides.

### Design System and Code Skill

Each phase leaves both true in its own commits. A new or changed part gets its entry, page, picture and index in `app/design-system/` and its place on the components screen. The code skill `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets a changelog entry. The record of the phase names the changed files, or says why none had to change.

### Operator Decisions

| Date | Question | Answer | Phase |
|---|---|---|---|
| 2026-12-26 | When may building start? | "Start with phase 1" | 001 |
| 2026-12-26 | What happens to Icons, List and Columns? | "Remove them" | 008 |
| 2026-12-26 | Play in Dictations without stored sound | "Keep the sound" | 017 |
| 2026-12-26 | Personal details and an agent in the Terminal | "Yes, and say so" | 012 |
| 2026-12-26 | Where the Calendar page opens from | "Both" | 006 |
| 2026-12-26 | Source of the speed and accuracy bars | "Measured and sourced" | 024 |
| 2026-12-26 | Two drawn settings the app lacks | "Build both" | 031 |
| 2026-12-26 | The wings beside the notch | "Line, wings optional" | 029 |
| 2026-12-26 | Which phases may be built after 001? | "All phases in order", several side by side where they do not touch the same files | 002 to 035 |
| 2026-12-26 | Title request with the automatic summary off | "Keep the title request", the setting says that a short part is sent | 031 |
| 2026-12-26 | Checks | "Make sure those planned mockups phases have very goood verification loop of checking artifact with proposals vs live result" | All |
| 2026-12-26 | Design system and code skill | "we need to maintain the design system and sk code as we go through phases" | All |
| 2026-12-26 | Who builds, and how many at once? | "Use muse ember max, max parlisation for all openwork cli opencode" | 002 to 035 |
| 2026-12-26 | How many page builds at once? | "even 5 or 8 at a time, i wont be using the mac myself untill tomorrow 09:00 or so", then "Go straight for 8" | All |
| 2026-12-26 | May a page start before the page it depends on is joined? | "Yes, start early (Recommended)" | 003, 005, 007, 008, 009, 014, 019, 021, 024 to 026, 028, 030 and 031 |
| 2026-12-26 | Who builds the longest chain? | "some sonnet mediums 5.6, but sparingly not too many", the main session chose this from the options the operator named | 030, 008 and 009 |
| 2026-12-26 | Who reviews? | "Use sonnet medium for review but dont use more than 1 sonnet medium at a time" | All |
| 2026-12-26 | Goals and loop | "Make sure parent goal is updated and set and each phase has child goal and we make use of deep:loop" | All |
| 2026-12-26 | How does the app get one token system? | "Yes, plan it (Recommended)": keep the system, close its holes, own phase after the page joins and before the full test | 032 |
| 2026-12-26 | Shall the blue countdown bars become neutral? | "Give proper meaning or picknfitting color" | 032 |
| 2026-12-26 | Shall sizes just outside the scale move to the nearest step? | "Yes, show me first (Recommended)" | 032 |
| 2026-12-26 | Shall every component get its own page? | "Add phase where we add md files to all design system subfolders and add a md per component descriving the component its properties, tokens / variables and its uses and where its used" | 033 |
| 2026-12-26 | Where does the one text per component live? | "Next to the Swift code (Recommended)" | 033 |
| 2026-12-26 | Shall the app get a panel to edit its design by eye? | "Everything at once": try file, live panel, Save, type, words, all parts and the trial of a design module | 035 |
| 2026-12-26 | Shall the code skill get a start page with recipes, a before and after command and a check in plain words? | "Yes, after the joins (Recommended)" | 034 |
| 2026-12-26 | Who may finish a design change without a review? | "Designer alone, in range (Recommended)" | 034 and 035 |
| 2026-12-26 | Does the app stay English for the coming year? | "English only (Recommended)" | 034 and 035. The words of a page stand in one Swift file |
| 2026-12-26 | Is sand right for a meeting still to come, and how is its day marked? | "Yes, sand (Recommended)" and "Open ring (Recommended)" | 006, 002 |
| 2026-12-26 | May packet 144, the draggable panels, be built? | "Build all, after joins (Recommended)" | 016 and packet 144 |
| 2026-12-27 | How shall the design system folder look? | "want all atoms, molecules, tokens, components etc with screenshot , of code and readme per subfolder", "Also pages subfolder inside design system root folder" and "make more easily scannable and readable" | 036 |
| 2026-12-26 | Where does the page of each component live? | "Next to the Swift code (Recommended)" | 033, still to be made |

### Phase Handoff Criteria

| From | To | Criteria | Verification |
|------|-----|----------|--------------|
| 001-shared-page-parts | 002 to 028, 030 and 031 | The shared parts are in the design system and no page works differently | `verify.sh 001 build` prints `RESULT: PASSED` |
| 002-meetings-day-timeline | 030-meetings-desk-and-cards | The day timeline stands above the list | `verify.sh 002 build` prints `RESULT: PASSED` |
| 030-meetings-desk-and-cards | 003-meetings-timeline-view | The switch has its views with text labels and the event card of 002 is a shared part | `verify.sh 030 build` prints `RESULT: PASSED` |
| 004-meeting-notes-outline | 005-meeting-transcript-player | Both share the page bar and tabs of a meeting | `verify.sh 004 build` prints `RESULT: PASSED` |
| 006-calendar-day-view | 007-calendar-week-and-month | The calendar has its page bar, arrows and date picker | `verify.sh 006 build` prints `RESULT: PASSED` |
| 030-meetings-desk-and-cards | 008-folders-in-one-list | The count of open tasks and the safe write of a ticked task exist | `verify.sh 030 build` prints `RESULT: PASSED` |
| 008-folders-in-one-list | 009-folders-drag-target | The list opens folders in place | `verify.sh 008 build` prints `RESULT: PASSED` |
| 011-people-table-and-panel | 012-people-personal-details | The panel has tabs | `verify.sh 011 build` prints `RESULT: PASSED` |
| 013-dictionary-words | 014-dictionary-review | The dictionary has its two views | `verify.sh 013 build` prints `RESULT: PASSED` |
| 015-templates-block-editor | 016-templates-resizable-panels | The three panels exist and packet 144 has landed its divider | `verify.sh 015 build` prints `RESULT: PASSED` |
| 018-insights-story-and-ranking | 019-insights-fluid-layout | The cards exist in their new order | `verify.sh 018 build` prints `RESULT: PASSED` |
| 004-meeting-notes-outline and 020-chat-page | 021-chat-beside-a-meeting | The meeting page has its details pane, answers and sources are shared parts | `verify.sh 004 build` and `verify.sh 020 build` each print `RESULT: PASSED` |
| 023-settings-grouped-cards | 024-models-jobs and 026-shortcuts-in-row | The settings list and the group card are shared parts | `verify.sh 023 build` prints `RESULT: PASSED` |
| 024-models-jobs | 025-models-compare | The table of models exists | `verify.sh 024 build` prints `RESULT: PASSED` |
| 027-first-start-checklist | 028-first-start-voice-test | The checklist opens a step in place | `verify.sh 027 build` prints `RESULT: PASSED` |
| 023-settings-grouped-cards | 031-audio-cleanup-and-automatic-summary | The group cards exist | `verify.sh 023 build` prints `RESULT: PASSED` |
| 001 to 031 (every page phase) | 032-token-system | Every page build passes on the joined app, so its counts and start pictures measure the joined head; 032 lands before the one full test | Each `verify.sh <page> build` prints `RESULT: PASSED`, then `verify.sh 032 build` prints `RESULT: PASSED` |
| 032-token-system | 033-component-pages | The token names, values and catalog stand settled, so the component pages quote them without a second list | `verify.sh 032 build` prints `RESULT: PASSED` |
| 033-component-pages | 034-designer-quick-steps | The component pages stand beside the Swift files, so the recipes name them and the token names of 032 settle | `verify.sh 033 build` prints `RESULT: PASSED` |
| 033-component-pages | 036-design-system-library | The pages beside the Swift files are the one text the folders link to | `verify.sh 033 build` prints `RESULT: PASSED` |
| 034-designer-quick-steps | 035-design-panel | `app.sh look` stands for `--try`, the lane table of check-design stands and the words of every page stand in one Swift file | `verify.sh 034 build` prints `RESULT: PASSED` |
<!-- /ANCHOR:phase-map -->

---

<!-- ANCHOR:questions -->
## 4. OPEN QUESTIONS

- Each phase names its own open questions.
<!-- /ANCHOR:questions -->

---

## RELATED DOCUMENTS

- **Phase children**: See sub-folders `[0-9][0-9][0-9]-*/` for per-phase spec.md, plan.md, tasks.md
- **Parent Spec**: See `../spec.md`
- **Graph Metadata**: See `graph-metadata.json` for `derived.last_active_child_id` pointer
