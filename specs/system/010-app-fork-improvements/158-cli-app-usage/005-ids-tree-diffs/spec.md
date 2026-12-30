---
title: "Feature Specification: Phase 5: stable ids, tree, diffs and errors"
description: "Stable ids for every control, the compact tree shape, what-changed diffs after every action, errors that say what to do, exit codes, JSON and a session that stays open between calls."
trigger_phrases:
  - "ids tree diffs"
  - "phase 5 ids tree diffs"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Phase 5: stable ids, tree, diffs and errors

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|-------|-------|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | Planned |
| **Created** | 2026-12-30 |
| **Branch** | `layout-drive` |
| **Parent Spec** | ../spec.md |
| **Phase** | 5 of 8 |
| **Predecessor** | 004-windows-menus-dialogs |
| **Successor** | 006-pictures-page-audit |
| **Handoff Criteria** | Every control of every page has a stable id; every action replies with a what-changed diff; every error says what to do; the session stays open between calls |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

**Waits for:** 004 (all surfaces openable). **Owner:** reads the command reference once written.
**Worker:** writes the id layer, the tree shape, the diff engine and the error table.
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
Phases 002-004 each invented their own ids and replies. A bot needs one stable id per control that
survives redraws, one tree shape, one diff format and one error table — the shape designed in
`001-research-and-way/commands.md` and proven by its mock.

### Purpose
Make the command set uniform: stable ids derived from the app's own item ids and registries with a
documented fallback, the compact tree (roles, names, states, places, ids), a what-changed diff
after every action (`+`/`-`/`~` lines, structured `changes` in JSON), errors with fixes, the exit
code table, `--json` envelopes everywhere, and `session.json` in the home so the session stays open
between CLI calls.

### Measured Behavior

N/A: planning only. Id sources read on 2026-12-30: accessibility identifiers
(`ui-inspection-server.swift` `AXReader`), menu trigger item ids (`menu-panel.swift:1315`),
secondary-click item ids (`item-context-menu.swift:116`), meeting and folder ids in the store.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- The stable-id layer: every control gets an id derived from its accessibility identifier, its
  registry item id, or its store id, with a documented deterministic fallback (role + name + place)
  when none exists; ids survive redraws and page changes; a test walks every page and asserts every
  control has one.
- The compact tree shape of `commands.md`: one line per control — role, name, value, states,
  place in points from the window's top-left, `#id`; `--json` full nodes; depth and node budgets
  (the `ui` tree's 80/6000 pattern).
- The diff engine: after every action, `+`/`-`/`~` lines against the tree before the action;
  `--quiet` suppresses; `--json` gives `changes: [{id, kind, before, after}]`.
- The error table of `commands.md`: codes, exit statuses 0/3/4/9/10/11/12/13/14, and a fix string
  that names the next command for every refusal path.
- `--json` success envelopes on every command (the CLI's `emitSuccess` pattern).
- `session.json` in the throwaway home (token, notice name, pid) so later CLI calls find the
  running session; `bot status` reads it; `bot stop` clears it.
- `bot find <text>` refined: matches name, value and id, case-insensitive.

### Out of Scope
- Element pictures, before/after pairs, the audit walk (phase 006).
- The refusal matrix and stand-ins (phase 007); docs and rehearsal (phase 008).
- New app behavior: this phase changes the bot surface only.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/bot-mode.swift` | Modify | Id layer, tree shape, diff engine |
| `app/native/sources/transcriber-core/bot-session.swift` | Modify | Id, tree node, diff and envelope types |
| `app/native/sources/transcriber-cli/bot-command.swift` | Modify | Uniform envelopes, exit codes, session file |
| `app/native/tests/transcriber-tests/bot-ids-tests.swift` | Create | Id stability walk over every page; diff and error tests |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-001 | Every control of every page has a stable id that survives redraws and page changes | AC-001: the walk test over the coverage list pages asserts an id per control and the same id after a redraw and a navigate away and back |
| REQ-002 | The tree prints the compact shape of `commands.md` with places from the window's top-left | AC-002: a golden test pins the line format; `--json` nodes carry role, name, value, states, frame, id, children |
| REQ-003 | Every action replies with the what-changed diff; `--json` gives structured changes | AC-003: a click, a type and a drag each produce the expected `+`/`-`/`~` lines and JSON changes; `--quiet` prints none |
| REQ-004 | Every refusal prints code, message, fix and the exit status of the table | AC-004: one test per row of the exit-code table asserts code, status and a fix that names a real command |
| REQ-005 | The session stays open between CLI calls via `session.json` | AC-005: two separate CLI invocations share one session; `bot status` reads it; `bot stop` clears it and later calls exit 9 |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-006 | `--json` prints the success envelope on every command | AC-006: each command has a JSON test parsing the envelope |
| REQ-007 | `bot find` matches name, value and id, case-insensitive | AC-007: find tests for each match kind |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- SC-001: `BotIdsTests` passes in the gate; the id walk covers every page of the coverage list.
- SC-002: The three examples of `001-research-and-way/commands.md` run against the real session
  with the exact shapes the mock printed.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|------|------|--------|------------|
| Risk | A control has no natural id (no identifier, no registry entry, no store id) | Unstable ids break bot scripts | Documented deterministic fallback; the walk test names every fallback id so gaps are visible |
| Risk | Ids drift when pages change later | Bot scripts break silently | The walk test runs in the gate; a drift fails it |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:not-covered -->
## 7. WHAT IS NOT COVERED

- Element pictures, before/after pairs, audit walk — phase 006. Refusal matrix — phase 007.
- Docs, catalog entries, rehearsal script — phase 008.
<!-- /ANCHOR:not-covered -->

---

<!-- ANCHOR:questions -->
## 8. OPEN QUESTIONS

- None beyond the parent's.
<!-- /ANCHOR:questions -->
