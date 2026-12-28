---
title: "Acceptance Criteria: Phase 10: Search panel"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived or superseded by a decision record."
trigger_phrases:
  - "search panel acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/010-search-panel"
    last_updated_at: "2026-12-28T05:53:00Z"
    last_updated_by: "claude-session"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "VoiceOver try and drawing review stay open"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-010-search-panel"
      parent_session_id: null
    completion_pct: 90
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Phase 10: Search panel

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/010-search-panel`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given each row of the table, When tried, Then it works | The global search suites print `issues 0` | Met | - | repair round 1 iteration run repair1 ran its 12 GlobalSearch suites with 253 tests and 1 issue in a new test now fixed, and run repairfinal built and drew from commit 5e6080863 under the code first lane rule |
| AC-002 | REQ-002 | Given long, short and empty excerpts, When drawn, Then the columns stay at one x | `GlobalSearchRowTests` prints `issues 0` and pictures | Met | - | GlobalSearchRowTests passed in repair round 1 iteration run repair1, pictures live/010/repair-1 from run repairfinal |
| AC-003 | REQ-003 | Given a stored history, When the panel opens, Then both lists show in order | `GlobalSearchPresentationTests` and `GlobalSearchRecentsTests` print `issues 0` | Met | - | both passed in repair round 1 iteration run repair1 |
| AC-004 | REQ-004 | Given opened meetings, When the stored value is read, Then it holds ids and times alone | `GlobalSearchRecentsTests` prints `issues 0` and a source test finds no other writer | Met | - | passed in repair round 1 iteration run repair1, one-writer source test passes |
| AC-005 | REQ-005 | Given each way to clear, When used, Then the lists match | `GlobalSearchRecentsTests` prints `issues 0` | Met | - | Passed in repair round 1 iteration run repair1, with the draft discard and privacy reread now covered |
| AC-006 | REQ-006 | Given a second open of one meeting, When read, Then it stands once at the top | `GlobalSearchRecentsTests` prints `issues 0` | Met | - | Passed in repair round 1 iteration run repair1 |
| AC-007 | REQ-007 | Given each state, When drawn, Then the foot matches | `GlobalSearchRowTests` prints `issues 0` and pictures | Met | - | GlobalSearchRowTests passed in repair round 1 iteration run repair1, pictures live/010/repair-1 from run repairfinal |
| AC-008 | REQ-008 | Given each row kind, When read, Then the parts are spoken | `GlobalSearchActionTests` prints `issues 0`, tried with VoiceOver | Unmet | - | An automated probe at the panel reads a result, a folded result, a recent search and a recent meeting in repair round 1. The VoiceOver pass in the running app is part of the open operator try |
| AC-009 | REQ-009 | Given each width and zoom step, When drawn, Then nothing is cut | `GlobalSearchLayoutTests` sweeps the widths and prints `issues 0`, pictures at three zoom steps | Met | - | Width sweep passed in repair round 1 iteration run repair1, pictures at 520, 1000, 1920 and 150 and 200 percent in live/010/repair-1 from run repairfinal |
| AC-010 | REQ-010 | Given Reduce Motion, When the panel opens, Then nothing animates | `GlobalSearchLayoutTests` prints `issues 0` | Met | - | Passed in repair round 1 iteration run repair1, with the reserved rows keeping the recent state still |
| AC-011 | REQ-011 | Given the budget run, When measured, Then the letter costs no more | `PerformanceBudgetTests` prints `issues 0` with the letter in global search before and after | Met | - | Builder numbers in run main5 stand. Letter in global search 3.1 instructions and 1.8 ms after, 3.1 and 1.8 before (runs/002/base). The repair round did not rerun the budget under the code first lane rule and the letter path is unchanged |
| AC-012 | REQ-012 | Given the documents, When the checkers run, Then they print zero violations | The picture run writes the new names and the checkers print `violations=0` | Met | - | convention, catalog anchor and playbook checkers print violations=0. The changelog text stands in the handover |
| AC-013 | REQ-013 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 010` | Unmet | - | Repair round 1 restarted the record empty and drew both states again in run repairfinal. The kept differences stand in live/010/proposed.json. The operator answer on the live page is open |
| AC-014 | REQ-014 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record | Met | - | The design system pages describe the panel options in repair round 1. The code skill text stands in the handover for the main session |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

Paperwork pass, 2026-12-28: GlobalSearchRowTests, GlobalSearchActionTests, GlobalSearchPresentationTests, GlobalSearchRecentsTests, GlobalSearchTests and GlobalSearchLayoutTests passed in joined-36. AC-008 stays Unmet (VoiceOver pass in the running app by the operator). AC-013 stays Unmet (`drawing-check.py check 010` printed no check yet, RESULT: FAILED, and the operator has not answered on the live comparison).
<!-- /ANCHOR:closure -->

---
