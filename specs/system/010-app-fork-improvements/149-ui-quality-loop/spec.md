---
title: "Feature Specification: The loop over the whole app that finds and repairs interface faults"
description: "One loop that finds today's interface faults with a measuring finder, repairs them by area, and sweeps the whole app until one round has no P0 or P1 finding."
trigger_phrases:
  - "ui quality loop"
  - "whole app interface loop"
  - "seven interface rules loop"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/149-ui-quality-loop"
    last_updated_at: "2026-12-28T12:30:00Z"
    last_updated_by: "layout-specs"
    recent_action: "Authored the phase parent, its goal and graph loop from the approved plan"
    next_safe_action: "The main session pins the loops and records the ready child orders"
    blockers: []
    key_files:
      - "goal.md"
      - "loop.md"
      - "scripts/verify_item.py"
      - "007-sweep/loop.md"
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-specs-149"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: phase-parent-spec | v2.3 -->

<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: The loop over the whole app that finds and repairs interface faults

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|-------|-------|
| **Level** | 2 |
| **Priority** | P1, operator feedback of 28 December 2026 |
| **Status** | In Progress |
| **Created** | 2026-12-28 |
| **Branch** | `join-1225` |
| **Parent Spec** | `../spec.md` |
| **Parent Packet** | system/010-app-fork-improvements |
| **Predecessor** | 148-remove-quill-and-cotypist |
| **Successor** | None |
| **Handoff Criteria** | Every child passes strict validation, the graph and the sweep rotation print `ok: true`, and one full sweep rotation closes with no P0 or P1 finding |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
On 28 December the operator sent about twenty remarks on the installed app, and said the app feels slow in general, that sketchy parts should be based on Untitled UI, and that memory leaks must be looked for. The remarks come down to seven rules. Our checks missed them because they compare pictures of single parts with short invented names. A picture shows no pointer, click, focus or tooltip, and nobody judged a row as a whole.

### Purpose
The loop repairs broken rules by itself, shows changes of look or place and removed functions to the owner as before and after pictures one page per round, and leaves a finder in the full test that measures the seven rules.

> **Phase-parent note:** This spec.md is the ONLY authored document at the parent level. All detailed planning, task breakdowns, checklists, and decisions live in the child phase folders listed in the Phase Documentation Map below. This keeps the parent from drifting stale as phases execute and pivot.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- The seven rules as the lane notes of 28 December state them:
  1. **Content sets the size.** Real text is measured, no label is cut beside free room.
  2. **One edge, one height.** Bar, search row, table and panel share their left and right lines. Controls side by side have one height. A fill-less button stands on its content line at the edge, its padding and hover area hanging over the edge; controls side by side have one centre line.
  3. **One click, and you see it.** Hand cursor, the whole row reacts, the cursor stands in the field, the ring only on the input. Tabs that belong together have no dead gap and clickable areas touch, the first and last with no extra outer padding.
  4. **Nothing without a meaning.** An icon, arrow, gray or cut text has a word or a tooltip, or it goes.
  5. **Show what is used.** Features that are off, empty days and fixed notices take no fixed room.
  6. **One row, one text size**, that of the button label.
  7. **Gray is for what you may skip.** Names, tasks, values and labels are white or off white. What someone reads, does or opens is white or off white: names, tasks, note text, values, a row, the label of a button. Gray is only for a section caption, a fact beside the thing (date, count, duration), a hint in an empty field, a tab or choice that is not chosen, and what is disabled. The same kind of text has the same ink on every page. Inks per kind: `textPrimary` (white) for names, tasks, values, button and link labels, the chosen tab or choice and a big figure; `textRow` (off white) for running text (notes, transcript, summaries, chat answers), descriptions, messages, empty states, errors, consent text and icons that do something; `textTertiary` (gray) only for section captions, column heads, form labels, facts beside a thing (date, time, count, size, source, state word), hints in empty fields, disabled controls and marks beside words; `textLabel` only for a tab or choice that is not chosen; `textSecondary` and `textReading` go.
- The finder: a Debug-only fact layer on the shared parts and a suite that opens every page in a hidden window with invented data and measures the seven rules, with the hidden planted list held by the main session and only its count and sha256 in the repository file. It checks the gray ink of rule 7 on a value, a name, a task, running text and the label of something that works, and it checks that no visible text shows stored Markdown marks (`**`, `__`, backticks or leading `#`) outside a code block or a source editor.
- The ten children: the feedback orders of 28 December that already run in their lanes (`001` to `006` and `009`), the sweep loop (`007`), the move of the seven rules into the design system and code skill with updated catalog, README and pictures (`008`), and the veil order for every monitor (`010`).
- The graph loop of `goal.md` and `loop.md`: finder, menus, meetings-week, people, speed-marks and `veil` wait for nothing; rows and notes wait for menus; ready-rows and memory wait for speed-marks; removal waits for meetings-week, notes and rows; `veil` stands before version-2; then version-2, parts-drawing, parts-build, sweep (also after finder), rules-and-docs and version-3.
- Version 2 and version 3 gates: join, full test, speed test, install while no meeting records. The push follows once the part is joined and tested (Q004).
- Your own groups in the side nav, made in the side nav itself (Q002).

### Out of Scope
- The removal of Quill and Cotypist, which is packet 148; the parts rebuild on Untitled UI, which is packet 150; the speed and memory repairs, which are packet 151.
- Packet 146, which keeps its pinned loop and closes separately.
- Changes of look or place, and removed functions, without the owner's answer on before and after pictures.
- P0 repairs only in the present Calendar, because it is replaced by the Calendar of packet 152.
- Any change to a meeting, recording, template or setting; a test on the real library; an install while recording; a push of a part that is not joined and tested; private pictures to a worker; a complete switch to another language; a page kept open without a limit; a large change before its measurement.

### Files to Change

| File Path | Change Type | Phase | Description |
|-----------|-------------|-------|-------------|
| `app/native/sources/native-app/design-system/` | Modify | 001 to 008 | Shared parts, pointer, tooltip, rows, bubble, tables, panes, marks |
| `app/native/sources/native-app/` (pages) | Modify | 001 to 008, 010 | Meetings and folders, meeting page, People and Dictionary, Templates and Settings, Chat, Insights, Terminal, Search, Notch, recorder, onboarding, Meeting now veil across displays |
| `app/native/tests/transcriber-tests/` | Modify | 001 to 008 | Tests that fail on the present code and the finder suite |
| `app/design-system/DESIGN.md`, `sk-code--skilled-transcriber/`, `app/feature-catalog/`, `app/manual-testing-playbook/`, `README.md` | Modify | 008 | The seven rules, component pages, catalog, playbook, README and pictures |
| `specs/system/010-app-fork-improvements/149-ui-quality-loop/scripts/` | Create | Parent | `verify_item.py`, `receipt.py` and the finder file with ten known faults and only count and sha256 of the hidden list |
| `specs/system/010-app-fork-improvements/149-ui-quality-loop/007-sweep/scripts/` | Create | 007 | `sweep-proof.py` for the rotation |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:phase-map -->
## PHASE DOCUMENTATION MAP

> This spec uses phased decomposition. Each phase is an independently executable child spec folder. All implementation details (plan, tasks, checklist, decisions, continuity) live inside the phase children.

| Phase | Folder | Focus | Status |
|-------|--------|-------|--------|
| 1 | 001-menus-pointer-tooltip/ | Dropdown widths by content with 16 point padding, one shared pointer, full text on hover for cut text, search window at the top | In Progress |
| 2 | 002-meetings-week-and-ready-rows/ | The fifteen Meetings findings, hide empty days, week head, notice in the list, speaker icon, first speed step and ready rows and week as plain values | In Progress |
| 3 | 003-people-and-dictionary-feedback/ | One click on Add opens the active field, ring only on the input, the search row uses the whole width | In Progress |
| 4 | 004-whole-rows/ | A row with an arrow is one whole-button row, and no button, tab, chip or head cuts its label while room is free | In Progress |
| 5 | 005-notes-bubble-and-colours/ | Selection bubble as one row with pointer and tooltip, and a text colour part that reaches every reader | In Progress |
| 6 | 006-finder/ | Debug-only facts on shared parts and a suite that opens every page hidden and measures the seven rules and stored Markdown marks, proved on known and hidden faults | In Progress |
| 7 | 007-sweep/ | Child loop over nine areas: find, refute, repair, check, until one full round has no P0 or P1, including rule 7 gray inks | Planned |
| 8 | 008-rules-and-docs/ | The seven rules move into DESIGN.md and the code skill; catalog, playbook, README and pictures follow | Planned |
| 9 | 009-hide-recording-window/ | The floating recorder hides to a small dot during a meeting, from a hide button and a setting, with warnings still shown | In Progress |
| 10 | 010-veil-every-monitor/ | The full screen meeting reminder covers every monitor: one panel per display, one keyboard owner, shared state and clean display changes | In Progress |
| 11 | 011-refinement-rounds/ | Night loop until 05:00 on 30 December: interface, design system, speed, logic and tests side by side, each round joined, tested, installed and published | In Progress |
| 12 | 012-finish-and-publish/ | Night loop until 06:00 on 31 December: the calendar work and its pictures end in one tested, published and installed app | In Progress |
| 13 | 013-repair-version/ | Repair version of 31 December: stuck question, 4 GB of memory, Google sign-in, calendar and Settings order, tried in the running app before it is installed | In Progress |

### Phase Transition Rules

- The parent graph in `goal.md` and `loop.md` orders the children and the packets they share. `001`, `002`, `003`, `006`, `009` and `010` start orders already; `004` and `005` wait for `001`; `002` also carries `ready-rows` which waits for `speed-marks`; `010` (`veil`) waits for nothing and stands before `version-2`; `007` waits for `parts-build` and `finder`; `008` waits for `007`
- Each phase passes `validate.sh` independently, and the parent passes `--recursive --strict`
- Areas of `007` are searched side by side; repairs in shared parts are joined one at a time by the main session
- Use `/speckit:resume [parent-folder]/[NNN-phase]/` to resume a specific phase
- Parent spec tracks aggregate progress via this map

### Phase Handoff Criteria

| From | To | Criteria | Verification |
|------|-----|----------|--------------|
| 001-menus-pointer-tooltip | 004-whole-rows and 005-notes-bubble-and-colours | Shared pointer and cut-text tooltip parts stand | `verify_item.py menus` prints PASS |
| 001-menus-pointer-tooltip | 009-hide-recording-window | Shared pointer modifier stands | `verify_item.py menus` prints PASS |
| 002-meetings-week-and-ready-rows | 148-remove-quill-and-cotypist | Meetings-week repairs stand; ready-rows waits for speed-marks | `verify_item.py meetings-week` prints PASS; `verify_item.py ready-rows` prints PASS after speed-marks |
| 003-people-and-dictionary-feedback | version-2 | People and Dictionary feedback stands | `verify_item.py people` prints PASS |
| 004-whole-rows and 005-notes-bubble-and-colours | 148-remove-quill-and-cotypist | Whole-row and notes feedback stand | `verify_item.py rows` and `notes` print PASS |
| 006-finder | 007-sweep | The finder finds today's and planted faults and stays in the full test | `verify_item.py finder` prints PASS |
| 010-veil-every-monitor | version-2 | The reminder covers every display with one key panel and clean display changes | `verify_item.py veil` prints PASS |
| 148-remove-quill-and-cotypist | version-2 | Quill and Cotypist leave the tree with old libraries whole | `verify_item.py removal` prints PASS |
| 150-parts-on-untitled-ui | 007-sweep | Four groups drawn, answered and built | `verify_item.py parts-drawing` and `parts-build` print PASS |
| 007-sweep | 008-rules-and-docs | One full rotation closes with no P0 or P1 | `loop.cjs status --packet .../007-sweep` prints `"stop":"done"` |
| 008-rules-and-docs | version-3 | DESIGN.md and code skill name the seven rules; catalog, README and pictures current | `verify_item.py rules-and-docs` prints PASS |
<!-- /ANCHOR:phase-map -->

---

<!-- ANCHOR:questions -->
## 4. OPEN QUESTIONS

- **Not decided:** the exact list and count of faults the finder finds at first; the finder order names ten known faults and six planted faults of its own, while the main session holds the hidden eight fault list and runs it itself. `scripts/finder-heldout.json` carries the ten known faults and only the hidden list's count and sha256, and `verify_item.py finder` reads the list from `FINDER_HIDDEN` only.
- **Not decided:** the owner's answers to part groups 2 to 4 of packet 150; group 1 is approved in its order.
- **Not decided:** whether a page needs its own observable state or a list layer in AppKit; the plan says a trial on Chat first is kept only at a gain of 15 percent or more.
- **Not decided:** the node for the hide order in the plan graph. The plan names no node for the later order `009-hide-recording-window`; the loop gives it its own node after menus and before version-2, recorded in the lane report.
- **Not decided:** the node for the veil order in the plan graph. The plan names no node for the later order `010-veil-every-monitor`; the loop gives it its own node `veil`, waiting for nothing and standing before version-2, recorded in the lane report.
- **Not decided:** what a page change asks of the owner when it changes look or place, or removes a function; the owner answers before and after pictures one page per round.
<!-- /ANCHOR:questions -->

---

## RELATED DOCUMENTS

- **Phase children**: See sub-folders `[0-9][0-9][0-9]-*/` for per-phase spec.md, plan.md, tasks.md
- **Parent Spec**: See `../spec.md`
- **Graph Metadata**: See `graph-metadata.json` for `derived.last_active_child_id` pointer
- **Goal**: See `goal.md` for the durable directive and the graph loop
- **Loop**: See `loop.md` for the items, edges and verify commands
