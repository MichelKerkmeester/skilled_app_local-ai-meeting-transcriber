---
title: "Acceptance Criteria: A test tool that finds interface faults like a person would"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "finder acceptance criteria"
  - "finder closure gate"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/149-ui-quality-loop/006-finder"
    last_updated_at: "2026-12-28T12:30:00Z"
    last_updated_by: "layout-specs"
    recent_action: "Authored the acceptance criteria for the child packet"
    next_safe_action: "Meet each criterion during the order"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-specs-149-006"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: A test tool that finds interface faults like a person would

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/149-ui-quality-loop/006-finder`
**Level:** 2
**Status:** In Progress
**Date:** 2026-12-28
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|-------|-----|---------------------|--------------|--------|--------|-------------|
| AC-001 | REQ-001 | Given the shared parts in Debug and Release, Then the fact modifier reports needed and given width, text size, frame, pointer, area, role, ink role and row when the finder switches it on, and a release build holds none | fact tests and the release test pass; `verify_item.py finder` prints PASS | Unmet | - | - |
| AC-002 | REQ-002 | Given a page with a fault, Then the matching check among the ten base checks fails and names the measured values | each check fails on a planted fault of its kind | Unmet | - | - |
| AC-003 | REQ-003 | Given the invented data matrix, Then 60-letter names, 300 meetings, 40 folders four deep, nameless people, empty and full week, Privacy on and off, features off, panel open and closed, 1024 to 2560 and 100 and 150 percent run, with each pair meeting at least once and the choice stated | data tests pass and the report states the choice | Unmet | - | - |
| AC-004 | REQ-004 | Given the reach list, Then every page, menu, sheet, Settings page, notch, notice, recording pill, menu bar and onboarding is opened or listed as unreachable in the report | reach tests pass and the report has no silent gap | Unmet | - | - |
| AC-005 | REQ-005 | Given a run, Then `findings.json` and `findings.md` carry page, element, rule, measured values, state, picture and weight, one cause is one finding with a list, and a stale exception fails | output schema and exception tests pass | Unmet | - | - |
| AC-006 | REQ-006 | Given commit `29f7f2350`, Then the ten known faults and six own planted faults are found, and the main session holds and runs the hidden eight fault list itself and reports the count found | the proof run and report pass; `FINDER_HIDDEN` is read only by the main session | Unmet | - | - |
| AC-007 | REQ-007 | Given every P1 finding, Then its picture was opened and marked true or false and false P1 finds stay under one in ten | the accuracy table in the report passes | Unmet | - | - |
| AC-008 | REQ-008 | Given a full run and a page run, Then they take under ten minutes and under one minute and run as `InterfaceFinderTests` with its own filter | timed runs and the suite filter pass; `verify_item.py finder` prints PASS | Unmet | - | - |
| AC-009 | REQ-009 | Given the finder code, Then it builds on the three named probes and `SidebarNameTip.isCut` with no second probe | code reading and `git grep` show it | Unmet | - | - |
| AC-010 | REQ-010 | Given the docs, Then the code skill and design system guide say how to run and read the finder and the report stands | doc checkers print `violations=0` | Unmet | - | - |
| AC-011 | REQ-011 | Given a gray name, task, value, running text or working label, Then the finder flags rule 7 gray ink with the token kind and reports it under rule 7 | planted gray ink faults of each kind are found; ink kind mapping matches the rule | Unmet | - | - |
| AC-012 | REQ-012 | Given visible text with `**`, `__`, backticks or a leading `#` outside a code block or a source editor, Then the finder flags it in a title, list, menu, tooltip, notification, search row, export name or VoiceOver label | planted stored Markdown marks are found and code blocks and source editors are spared | Unmet | - | - |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

AC-001 to AC-012 are unmet until the order lands and its proofs stand.
<!-- /ANCHOR:closure -->
