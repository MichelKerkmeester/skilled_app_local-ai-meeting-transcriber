---
title: "Acceptance Criteria: Phase 8: coverage-docs-rehearsal"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "coverage docs rehearsal acceptance criteria"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/158-cli-app-usage/008-coverage-docs-rehearsal"
    last_updated_at: "2026-12-30T10:31:21Z"
    last_updated_by: "scaffold"
    recent_action: "Authored the acceptance criteria for this packet"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-008-coverage-docs-rehearsal"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---

<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Coverage, docs and rehearsal
<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/158-cli-app-usage/008-coverage-docs-rehearsal`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-30
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given the phase entry condition, when the named check runs, then REQ-001 holds: every row of coverage.md is testable by a bot command or has its stand-in refusal test. | the executed list marks each row done with its test name; no row is left unmarked. | Pending | - | - |
| AC-002 | REQ-002 | Given the phase entry condition, when the named check runs, then REQ-002 holds: the catalog and playbook name the bot commands and their checkers pass. | check_catalog_anchors.py and check_playbook_scenarios.py print violations=0. | Pending | - | - |
| AC-003 | REQ-003 | Given the phase entry condition, when the named check runs, then REQ-003 holds: the CLI README, spec output, cli-capabilities reference and user guide name the commands and the safety rules. | a reader finds every command, its exit codes and the safety rules in each document. | Pending | - | - |
| AC-004 | REQ-004 | Given the phase entry condition, when the named check runs, then REQ-004 holds: the operator can run the rehearsal script alone. | the operator runs the script alone; every command one line; it ends stopped with the home removed. | Pending | - | - |
| AC-005 | REQ-005 | Given the phase entry condition, when the named check runs, then REQ-005 holds: the packet validates as 157 was validated. | validate.sh --strict prints RESULT: PASSED for the packet and each phase folder. | Pending | - | - |
| AC-006 | REQ-006 | Given the phase entry condition, when the named check runs, then REQ-006 holds: the design-system checks stay at issues 0. | both design-system checks print issues 0. | Pending | - | - |
| AC-007 | REQ-007 | Given the phase entry condition, when the named check runs, then REQ-007 holds: the parent phase map statuses match reality. | PHASE_MAP_STATUS_DRIFT passes. | Pending | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

No criterion has been checked. Nothing of this phase is built.
<!-- /ANCHOR:closure -->
