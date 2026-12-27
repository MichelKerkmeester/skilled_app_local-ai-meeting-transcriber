---
title: "Acceptance Criteria: Show the date beside the time in every meeting row"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "list date beside time acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/143-list-date-beside-time"
    last_updated_at: "2026-12-25T22:00:00Z"
    last_updated_by: "scaffold"
    recent_action: "Authored the acceptance criteria for this packet"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-143-list-date-beside-time"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Show the date beside the time in every meeting row

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/143-list-date-beside-time`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-25
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given a meeting of an earlier week, When its row is shown in any list, Then it reads as "13.11.2026 16:45" | `MeetingsListLayoutTests` and the folder browser tests print `issues 0` | Unmet | - | - |
| AC-002 | REQ-002 | Given rows with a numeric day and time and a row with no start, When they stand under each other, Then their right edges line up and none is cut and the empty row keeps its column | List row tests at 100 and 150 percent print `issues 0` | Unmet | - | - |
| AC-003 | REQ-003 | Given a narrow list, When title and column do not both fit, Then the title is shortened, and at the least width the date moves under the title | Pictures at 100 and 150 percent in a wide window, the opening size and the narrowest window | Met | - | 87afbc09e |
| AC-004 | REQ-004 | Given VoiceOver, When it reads a meeting row, Then it says the day and the time once | Row label tests print `issues 0` | Unmet | - | - |
| AC-005 | REQ-005 | Given the documents, When the checkers run, Then they print zero violations | All checkers print `violations=0` | Met | - | 87afbc09e |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

The rows are built and the pictures are looked at. The suites did not run under code first,
so criteria that rest on a suite stay unmet until the run on the joined version. The operator
answer in task T010 stands open.
<!-- /ANCHOR:closure -->
