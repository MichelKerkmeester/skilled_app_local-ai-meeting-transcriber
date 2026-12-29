---
title: "Goal: The loop over the whole app that finds and repairs interface faults"
description: "The durable directive this phase parent executes against, the graph that orders its children, and the criteria that decide when the loop is done."
trigger_phrases:
  - "ui quality loop goal"
  - "whole app interface loop"
  - "seven interface rules loop"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/149-ui-quality-loop"
    last_updated_at: "2026-12-28T12:30:00Z"
    last_updated_by: "layout-specs"
    recent_action: "Authored the parent goal and loop from the approved plan of 28 December 2026"
    next_safe_action: "The main session pins the loop and records the ready items"
    blockers: []
    key_files:
      - "loop.md"
      - "scripts/verify_item.py"
      - "scripts/finder-heldout.json"
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-specs-149"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
# Goal: The loop over the whole app that finds and repairs interface faults

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** Every page of Skilled Transcriber obeys the seven interface rules as a person uses it, and the finder that measures them stays in the full test.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | Loop: graph. Cap: at most 4 rounds. No-progress exit: a round that repairs nothing while P0 or P1 findings remain goes to the owner. |
| D2 | The graph and its after edges are the approved plan of 28 December 2026; `loop.md` lists every node and edge. The hide order written later has its own node after menus. The veil order written later has its own node `veil`, waits for nothing and stands before `version-2`. |
| D3 | Executors: Sonnet 5.6 medium draws, builds and judges all design work, one at a time. DeepSeek flash high through opencode builds the logic. Muse Ember 1.1 max removes Quill and Cotypist. The main session joins, tests and installs. The owner on 28 December 2026: "Put all design work on sonnet 56 medium, use muse max for deprecation of cotypist and other one use deepseek flash high on logic work" Until 05:00 on 30 December 2026 every worker is Sonnet 5.6 medium, except the two approved Opus medium workers, one for speed and one for tests, which stay (owner, 2026-12-29). At most 8 workers in parallel, from 19:00 on 29 December at most 12, the two Opus workers included. |
| D4 | The loop repairs broken rules by itself. Changes of look or place, and removing a function, come to the owner as before and after pictures, one page per round. |
| D5 | The loop covers all of Transcriber. The present Calendar gets only P0 repairs, because it is replaced. |
| D6 | Packet 146 keeps its pinned loop and closes separately. Packet 148 removes Quill and Cotypist, packet 150 rebuilds the parts, packet 151 measures speed and memory. |
| D7 | Limits: no meeting, recording, template or setting deleted; tests never touch the real library; a push after version 1 only for joined and tested parts (owner, 2026-12-28); no install while recording; private pictures stay off workers; no language switch; no page kept open without a limit; no large change before its measurement; at a cap the loop stops and shows what is left. |
| D8 | Every verify fails today and passes only when the work is there, read from raw logs, repository files and held-out pictures, never a typed verdict. The scripts and the finder file are protected. The main session holds the hidden eight fault list and runs it itself; the repository carries only its count and sha256, and `verify_item.py finder` reads it from `FINDER_HIDDEN`. |
| D9 | One full round without a P0 or P1 finding ends the sweep, and the finder then stays in the full test. |
| D10 | Until 05:00 on 30 December 2026 the child loop `011-refinement-rounds` leads: interface, design system, speed, logic and tests run side by side in rounds, without waiting for the owner. Its `goal.md` says what stays with the owner. (owner, 2026-12-29) |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:binding -->
## 2. BINDING

Each child document binds for its phase: 001/002/003/004/005/006/008/009/010 use its `spec.md`; 007 uses `007-sweep/goal.md`. Decisions above outrank child detail; name a conflict rather than resolving it silently. Only the criteria below decide done.
<!-- /ANCHOR:binding -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [ ] `loop.cjs check` prints `ok: true` on `149-ui-quality-loop` and on `007-sweep`
- [ ] Every graph item passes `verify_item.py <item>` and parent `loop.cjs status` prints `"stop":"done"`
- [ ] `007-sweep` status prints `"stop":"done"` after one full clean rotation; the finder stays in the full test
- [ ] Every child passes `validate.sh --recursive --strict` with `RESULT: PASSED`
- [ ] Final full test 0 issues, speed test inside limits, install while no recording; the push follows the owner's yes of 2026-12-28
- [ ] `DESIGN.md` and the code skill name the seven rules; catalog, README, playbook and pictures are current
<!-- /ANCHOR:completion -->

---

<!-- ANCHOR:log -->
## 4. LOG

Everything below is VOLATILE. It is not part of the directive, it is not copied into the objective, and it is expected to grow.

### Progress

| Item | State | Evidence |
|------|-------|----------|
| Loop files | Done | `goal.md` and `loop.md` authored 2026-12-28 from the approved plan; `loop.cjs check` prints `ok: true` |
| 001 to 006, 009, 010 | In Progress | Their orders stand in the lane folder of 28 December and the lanes are queued or running |
| 007-sweep | Planned | Child loop with `goal.md`, `loop.md` and `scripts/sweep-proof.py`; starts after parts-build and finder; includes rule 7 gray inks |
| 008-rules-and-docs | Planned | The seven rules move into `DESIGN.md` and the code skill after the sweep |

### Deviations and findings

| Item | Note |
|------|------|
| Push | D7 and the last criterion changed on 28 December 2026 after the owner wrote "Commit push remote when possible" |
| Hide node | The approved plan graph names no node for 009-hide-recording-window, an owner order of 28 December written later. It has its own node after menus and gates version-2. This choice is recorded in the lane report |
| Veil node | The approved plan graph names no node for 010-veil-every-monitor, an owner order of 28 December written later. It has its own node `veil`, waits for nothing and stands before version-2. This choice is recorded in the lane report |
| Rule 7 | The owner added rule 7 on 28 December: gray is for what you may skip; names, tasks, values and labels are white or off white. All packets name seven rules and the finder and sweep check the inks per kind |
| Hidden list | The held-out list is not readable by the builder of the finder. The main session holds the eight fault list and runs it itself; `scripts/finder-heldout.json` keeps the ten known faults and only the hidden count and sha256 |
| Loop proof | `scripts/receipt.py write <item> <run>` records a passed run; `verify_item.py` re-reads the raw logs and repository files. No verdict is typed |
<!-- /ANCHOR:log -->
