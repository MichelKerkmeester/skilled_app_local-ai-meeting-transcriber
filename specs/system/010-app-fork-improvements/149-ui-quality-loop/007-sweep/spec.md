---
title: "Feature Specification: Sweep the whole app area by area until one round is clean"
description: "The child rotation loop over nine areas of the app: find, refute, repair, check until one full rotation has no P0 or P1 finding."
trigger_phrases:
  - "ui sweep"
  - "app area sweep loop"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/149-ui-quality-loop/007-sweep"
    last_updated_at: "2026-12-28T12:30:00Z"
    last_updated_by: "layout-specs"
    recent_action: "Authored the child packet from the approved plan and the lane order of 28 December"
    next_safe_action: "The main session records the order in the parent loop"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-specs-149-007"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Sweep the whole app area by area until one round is clean

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, operator feedback of 2026-12-28 |
| **Status** | Planned |
| **Created** | 2026-12-28 |
| **Branch** | `join-1225` |
| **Parent Spec** | ../spec.md |
| **Phase** | 7 of 10 |
| **Predecessor** | 006-finder |
| **Successor** | 008-rules-and-docs |
| **Handoff Criteria** | The sweep loop prints done after one full rotation with no P0 or P1 finding |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

**Scope Boundary**: The sweep loop and its evidence over nine areas. Repairs land in the shared parts and pages; packet 146 and packet 150 work stays where it is.

**Dependencies**:
- after `parts-build` and `finder` in the parent graph

**Deliverables**:
- `goal.md` and `loop.md` of the rotation
- `scripts/sweep-proof.py` and evidence protocol per area
- Repairs by area joined one at a time by the main session
- One full clean rotation and finder stays in full test
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The approved plan: "The sweep goes over: Meetings and folders, meeting page, People and Dictionary, Templates and Settings, Chat with Insights and Terminal, search with menus and side nav, notch with notices, recording pill and menu bar, onboarding with sheets. The present Calendar gets only P0 repairs, because it is replaced." Per area the plan names find, refute, repair and check; done is "one full round without P0 or P1. The finder then stays in the full test."

### Problem Statement
The seven rules broke across many pages; a findings list alone repairs nothing, and local repairs in one area can break a neighbour or speed. The sweep must find, prove, repair and re-check every area over at most four rotations, including rule 7 gray inks per kind.

### Purpose
One full sweep rotation passes with no P0 or P1 finding, each repair in a shared part behind a test that fails first, and the finder stays in the full test.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

```text
N/A: this child loop owns no probe of its own. It calls the finder suite `InterfaceFinderTests` of 006 and writes evidence under `evidence/<area>/`; its verify scripts read that evidence, commits and receipts.
```
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- **The rotation:** shape rotation with items `find`, `refute`, `repair` and `check` repeated over nine areas: meetings-and-folders, meeting-page, people-and-dictionary, templates-and-settings, chat-insights-terminal, search-menus-side-nav, notch-notices-recording-menu-bar, onboarding-with-sheets, calendar-p0. At most 4 rotations, and a rotation that repairs nothing while P0 or P1 findings remain stops for the owner.
- **Rule 7 in the sweep:** every area's find, refute, repair and check covers rule 7 gray ink faults: "Gray is for what you may skip. Names, tasks, values and labels are white or off white." The inks per kind are `textPrimary` (white) for a name, task, value, row someone opens, button or link label, chosen tab or choice and big figure; `textRow` (off white) for running text (notes, transcript, summary, excerpt, chat answer), description, message, empty state, error, consent text and an icon that does something; `textTertiary` (gray) only for section captions, column heads, form labels, facts beside a thing (date, time, count, size, source, state word), hints in empty fields, disabled controls and marks beside words; `textLabel` only for a tab or choice that is not chosen; `textSecondary` and `textReading` go. Fixes move each line to the token its kind names, with a test that fails first.
- **Stored Markdown marks:** the find also covers stored Markdown marks shown to a person anywhere in the app: no visible text with `**`, `__`, backticks or a leading `#` outside a code block or a source editor.
- **Per area:** find (finder plus the look of Sonnet), refute (false finds go, findings with one cause are joined, each P1 picture opened and false finds under one in ten), repair (in the shared part, with a test that fails first and a commit footer `Fixes: <id>` touching an app source and a test), check (this area and its neighbours, speed inside its limits, and a new finder run with no P0 or P1).
- **Where a page gets its own state because the measurements ask for it:** trial on Chat first, kept only at a gain of 15 percent or more.
- **Areas side by side; shared repairs one at a time:** the main session joins repairs in shared parts one at a time. The builder never judges its own area; Sonnet draws and judges one at a time.
- **Done:** one full rotation without a P0 or P1 finding. The finder then stays in the full test.
- **Proof:** `scripts/sweep-proof.py <step>` reads the open started row for the area from `loop-state.jsonl`, the raw finder output, commits and receipts; no typed verdict.

### Out of Scope
- Changing a settled look without the owner's before and after pictures.
- P1 or P2 repairs in the present Calendar; it gets P0 only because it is replaced.
- New features or a full language switch; the plan limits hold.
- Editing the protected scripts or held-out list; a change needs the main session and rebind.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| | `specs/system/010-app-fork-improvements/149-ui-quality-loop/007-sweep/goal.md`, `loop.md` | Create | Child loop contract |
| | `specs/system/010-app-fork-improvements/149-ui-quality-loop/007-sweep/scripts/sweep-proof.py` | Create | Verify for each step and area |
| | `specs/system/010-app-fork-improvements/149-ui-quality-loop/007-sweep/evidence/<area>/` | Create | find, refute, refind evidence |
| | `app/native/sources/native-app/design-system/` and pages | Modify | Shared repairs per area |
| | `app/native/tests/transcriber-tests/`, `app/design-system/`, `app/feature-catalog/`, `app/manual-testing-playbook/`, `README.md` | Modify | Tests, docs, pictures |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
specs/system/010-app-fork-improvements/149-ui-quality-loop/007-sweep/goal.md
specs/system/010-app-fork-improvements/149-ui-quality-loop/007-sweep/loop.md
specs/system/010-app-fork-improvements/149-ui-quality-loop/007-sweep/scripts/sweep-proof.py
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | The child loop keeps the rotation contract: `loop.cjs check --packet specs/system/010-app-fork-improvements/149-ui-quality-loop/007-sweep` prints `ok: true` with shape rotation, cap at most 4 rotations, a no-progress exit and the repeat line over the nine areas. |
| REQ-002 | Each area runs find, refute, repair and check with the proof of `sweep-proof.py`: raw finder findings with page, element, rule, measured values, state, picture and weight; refuted finds with opened P1 pictures and false rate under one in ten; repair commits with `Fixes: <id>` changing an app source and a test and a passing repair receipt; a refind with no P0 or P1 and a passing check receipt. |
| REQ-003 | Repairs are made in the shared part with a test that fails first; the builder never judges its own area; areas are searched side by side and repairs in shared parts are joined one at a time by the main session. |
| REQ-004 | One full rotation without a P0 or P1 finding ends the loop; the finder then stays in the full test. A rotation that repairs nothing while P0 or P1 remain stops for the owner at the cap. |
| REQ-005 | Where a page gets its own state because measurements ask, Chat is tried first and kept only at a gain of 15 percent or more. |
| REQ-006 | The present Calendar gets only P0 repairs; its other findings are kept as follow-ups for the new Calendar. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-007 | Each check passes this area and its neighbours and keeps speed inside its limits. |
| REQ-008 | The protected line lists `sweep-proof.py`, `receipt.py` and the held-out list of the finder; the builder edits none of them. |
| REQ-009 | Each area's report and the final status name what is left when a cap is reached. |
| REQ-010 | Every area finds, refutes, repairs and re-checks rule 7 gray ink faults with the inks per kind: `textPrimary` white for names, tasks, values, working labels and chosen choices; `textRow` off white for running text, descriptions, messages, states, errors, consent and working icons; `textTertiary` gray only for captions, column heads, form labels, facts beside a thing, empty hints, disabled controls and pointing marks; `textLabel` only for unchosen tab or choice; `textSecondary` and `textReading` gone. |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: `node .skilled/skills/system-deep-loop/deep-loop/scripts/loop.cjs check --packet specs/system/010-app-fork-improvements/149-ui-quality-loop/007-sweep` prints `ok: true`.
- **SC-002**: Every unit of every area passes `sweep-proof.py`; `loop.cjs status` prints `"stop":"done"` after one clean full rotation.
- **SC-003**: The finder stays in the full test, speed stays inside limits and the full test prints `issues 0`.
- **SC-004**: `verify_item.py sweep` prints PASS and `validate.sh` prints `RESULT: PASSED`.
- **SC-005**: Every area's find covers rule 7 gray inks and stored Markdown marks, and each repair moves the line to the token its kind names.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Dependency | `006-finder` and `parts-build` of packet 150 | Sweep cannot find or cannot judge parts before them | Starts after both in the parent graph |
| Risk | A repair in a shared part breaks a neighbour | High | Check each area and its neighbours; join shared repairs one at a time |
| Risk | False finds lead to needless changes | Medium | Refute step with pictures; under one in ten false |
| Risk | A page state trial hides a slowdown or stale content | Medium | Only Chat first, kept at 15 percent gain or more, freshness tests |
| Risk | More than four rotations with no progress | Medium | Some cap and no-progress exit stops for the owner |
| Risk | Gray ink of rule 7 is applied by guess | Medium | Use the inks per kind of the gray audit and the finder fact ink role; test each move |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
- **NFR-P01**: Each check keeps the speed budgets; a state trial is kept only at a 15 percent gain or more.
- **NFR-P02**: The sweep runs one area's finder pass under one minute.

### Security
- **NFR-S01**: Findings and pictures use the invented library only; private pictures never go to a worker.
- **NFR-S02**: The protected scripts and held-out list are not edited by a builder.

### Reliability
- **NFR-R01**: Each repair has a test that fails first and passes after.
- **NFR-R02**: A cap or no-progress stop shows what is left instead of going on.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- Empty input: a clean area's find and refute still write evidence; repair and check pass with no open P0 or P1.
- Maximum input: four rotations; at the cap the loop stops and shows the open items.
- Failure path: a false find is removed in refute; a repair without `Fixes: <id>` or without a test fails the proof; a baseline without an open start exits 1.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 20/25 | Nine areas, four steps each, one loop and proof |
| Risk | 15/25 | Shared repairs across the app and neighbours |
| Research | 8/20 | Areas and steps already named in the plan |
| **Total** | **43/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- **Not decided:** the faults each area will yield; the finder and the look of Sonnet decide per rotation.
- **Not decided:** whether a page state trial is kept; only Chat first and only at 15 percent gain or more.
- **Not decided:** what is left when a cap is reached; the loop stops and shows what is left to the owner.
- **Not decided:** which Calendar findings wait for packet 152; only P0 is repaired now.
- **Not decided:** which lines the gray audit marks as section caption, fact, hint, disabled or mark; the kinds from the gray audit decide each one.
<!-- /ANCHOR:questions -->

---
