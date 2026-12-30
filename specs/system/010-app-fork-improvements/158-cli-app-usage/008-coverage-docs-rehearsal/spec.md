---
title: "Feature Specification: Phase 8: coverage, docs and rehearsal"
description: "The coverage list executed, catalog and playbook entries, the CLI README and user guide, the operator's rehearsal script, and packet validation."
trigger_phrases:
  - "coverage docs rehearsal"
  - "phase 8 coverage docs rehearsal"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Phase 8: coverage, docs and rehearsal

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
| **Phase** | 8 of 8 |
| **Predecessor** | 007-safety-stand-ins |
| **Successor** | None |
| **Handoff Criteria** | Every row of `coverage.md` is testable by a bot command, the docs name the commands, the operator can run the rehearsal script alone, and the packet validates |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

**Waits for:** 002-007 (everything the docs describe). **Owner:** runs the rehearsal script alone
on the Mac and reads the overview. **Worker:** executes the coverage list, writes the docs and the
script, validates the packet.
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
A feature no document names does not exist for the operator. The catalog, playbook, CLI README and
user guide must name the `bot` commands, and the coverage list must be executed, not just written.

### Purpose
Close the packet: execute `coverage.md` row by row, write the catalog and playbook entries, update
the CLI README, `sk-cli--skilled-transcriber/references/cli-capabilities.md` and the user guide,
deliver the operator's rehearsal script, and validate the packet as 157 was validated.

### Measured Behavior

N/A: planning only. Doc surfaces read on 2026-12-30: `app/feature-catalog/command-line/`
(45 entries including `ui-inspection.md`), `app/manual-testing-playbook/`,
`app/native/sources/transcriber-cli/README.md` section 5 (the `ui` commands),
`sk-cli--skilled-transcriber/references/cli-capabilities.md`.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Execute `../coverage.md`: every row marked with a phase has a bot command and a test by now;
  rows marked stand-in have their refusal test from phase 007; the list is updated to reality.
- Feature catalog entries for the `bot` group (category `command-line`, beside `ui-inspection.md`)
  and playbook scenarios; the catalog anchor checker and playbook checker pass.
- `app/native/sources/transcriber-cli/README.md` gains the `bot` section; the CLI `spec` command
  lists every `bot` command with usage and examples.
- `sk-cli--skilled-transcriber/references/cli-capabilities.md` and `user-guide.md` name the bot
  mode, its safety rules and the rehearsal script.
- The operator's rehearsal script (one file, plain commands): start a session, walk the pages,
  click, drag, audit, take pictures, stop — each command one line, as the repo's chat rules ask.
- `L/live/drive/overview.md` stays the one-page plain-English summary for the operator.
- Packet validation: `validate.sh --strict` on the packet and each phase folder, as 157 was
  validated; the design-system checks stay at `issues 0` (no visible change expected).
- The parent spec's phase map statuses updated to reality.

### Out of Scope
- Any app behavior change; no visible surface (no design-system folder change expected — if one
  appears, it lands in the same commit per the app rules).
- Repairing audit findings (packet 149).
- Committing or pushing beyond the lane's own rules; the operator's go-ahead governs any push.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/feature-catalog/command-line/bot-*.md` | Create | One entry per bot command group |
| `app/manual-testing-playbook/command-line/` | Modify | Scenarios for the bot commands |
| `app/native/sources/transcriber-cli/README.md` | Modify | The `bot` section |
| `app/native/sources/transcriber-cli/cli.swift` | Modify | `spec` entries for the `bot` group |
| `sk-cli--skilled-transcriber/references/cli-capabilities.md`, `user-guide.md` | Modify | Bot mode, safety rules, rehearsal |
| `specs/system/010-app-fork-improvements/158-cli-app-usage/` | Modify | Coverage list to reality; phase map statuses |
| rehearsal script (path named in the user guide) | Create | The operator's one-file rehearsal |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-001 | Every row of `coverage.md` is testable by a bot command or has its stand-in refusal test | AC-001: the executed list marks each row done with its test name; no row is left unmarked |
| REQ-002 | The catalog and playbook name the `bot` commands and their checkers pass | AC-002: `check_catalog_anchors.py` and `check_playbook_scenarios.py` print violations=0 |
| REQ-003 | The CLI README, `spec` output, cli-capabilities reference and user guide name the commands and the safety rules | AC-003: a reader finds every command, its exit codes and the safety rules in each document |
| REQ-004 | The operator can run the rehearsal script alone | AC-004: the operator runs it on the Mac; every command is one line; it ends with the session stopped and the home removed |
| REQ-005 | The packet validates as 157 was validated | AC-005: `validate.sh --strict` prints RESULT: PASSED for the packet and each phase folder |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-006 | The design-system checks stay at `issues 0` | AC-006: both checks print `issues 0`; any visible change lands with its folder entry in the same commit |
| REQ-007 | The parent phase map statuses match reality | AC-007: `PHASE_MAP_STATUS_DRIFT` passes |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- SC-001: The operator reads one page (`L/live/drive/overview.md`), runs one script, and has used
  the whole app through the command line on an invented library.
- SC-002: The packet validates clean and the joined round is green.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|------|------|--------|------------|
| Risk | Docs drift from the commands | The operator tries a command that does not exist | The `spec` command and the catalog checkers pin the names; docs land in the same commit as the commands |
| Risk | The rehearsal script touches the real library by mistake | Real data read | The script uses only `bot start` defaults (throwaway home) and ends with `bot stop`; phase 007's guards back it |
| Dependency | All earlier phases | Docs describe reality | Phase order |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:not-covered -->
## 7. WHAT IS NOT COVERED

- Nothing within this packet. Repairs of audit findings belong to packet 149; any push belongs to
  the operator's go-ahead.
<!-- /ANCHOR:not-covered -->

---

<!-- ANCHOR:questions -->
## 8. OPEN QUESTIONS

- None beyond the parent's.
<!-- /ANCHOR:questions -->
