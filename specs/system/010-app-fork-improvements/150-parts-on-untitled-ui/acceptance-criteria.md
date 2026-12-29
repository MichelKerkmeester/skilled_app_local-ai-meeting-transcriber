---
title: "Acceptance Criteria: Rebuild the shared parts on Untitled UI"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "parts on untitled ui acceptance criteria"
  - "shared parts closure gate"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/150-parts-on-untitled-ui"
    last_updated_at: "2026-12-29T06:00:00Z"
    last_updated_by: "layout-paper"
    recent_action: "Recorded the joined state of groups 1 to 4 and kept unproven checks open"
    next_safe_action: "Run the full test and picture checks on the joined head"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-150-parts-on-untitled-ui"
      parent_session_id: null
    completion_pct: 60
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Rebuild the shared parts on Untitled UI

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/150-parts-on-untitled-ui`
**Level:** 2
**Status:** In Progress
**Date:** 2026-12-29
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|-------|-----|---------------------|--------------|--------|--------|-------------|
| AC-001 | REQ-001 | Given four groups drawn with the real Untitled UI part, ours now and ours new in all states and on the named pages, When each group is about to build, Then its owner answer stands in `drawings/answers.md`, and no build starts before it | `python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/scripts/verify_item.py parts-drawing` prints PASS. Open: `decision-record.md` holds the answers and all four groups are built in `d5c8842a1`, `b0f141952`, `33ccacdf7` and `08307c7ea`. The drawings folder and the `verify_item.py` result are not in the sources used here | Unmet | - | - |
| AC-002 | REQ-002 | Given the new parts, When their colours are checked, Then each their-tone step maps to one our token in the order of `tones.md`, no new colour exists, no button is white and a selected tab is lighter than its track | Group 1 report `live/parts/report-build-1.md` says no white button stands. Open: `TranscriberColorRolesTests` and `DesignTokenExportTests` results on the joined head are not listed in the sources | Unmet | - | - |
| AC-003 | REQ-003 | Given each part against its Untitled UI source, When shapes are compared, Then padding, gaps, corners, heights, icon sizes, states and behaviour match one-to-one except a named seven-rules or Mac-habit exception with its reason in the component page | The four group reports list differences from the drawings. Open: `ComponentPagesTests` on `4b155fec1` and a check that every exception names a reason are not in the sources | Unmet | - | - |
| AC-004 | REQ-004 | Given the chosen four text sizes 11, 13, 16 and 20, When the roles are read, Then the old roles point to the new ones, the unused role is gone and no text size outside the four stands | Group 1 report says four sizes 11, 13, 16 and 20 are built in `d5c8842a1`, joined in `4b155fec1`. Open: `DesignTokenRoleTests` and `DesignTokenExportTests` results on the joined head are not listed | Unmet | - | - |
| AC-005 | REQ-005 | Given the rebuilt parts, When the old controls are searched, Then one Button with kinds, one Icon button, one Button group for the segmented control and capture mode switch, one Tabs for underline tabs, one Input, one notice and one Key cap stand, and toolbar tabs are gone | Group 1 report says toolbar tabs are removed with their tests and page. Commit `352e2a2b5` drops the suite. Open: the exact grep output and `DesignSystemManifestTests` result on `4b155fec1` are not in the sources | Unmet | - | - |
| AC-006 | REQ-006 | Given the part list, When the 71 parts without an example are checked, Then each has an open example added or a same-steps note, no paid part is copied, and `THIRD-PARTY-NOTICES` names the MIT licence and commit `1d8cefc` | Group 1 report says `THIRD-PARTY-NOTICES` got one added entry for the open library. Open: the 71-part check is not recorded in the sources | Unmet | - | - |
| AC-007 | REQ-007 | Given the rebuilt shared parts, When raw colours, corners and sizes are checked, Then no raw colour, corner or size stands outside the tokens | Reports record 0 faults in the checks they name. Group 1 records the convention check at 307, the same as `join-1225`. Open: `violations=0` from `convention_check.py` and `DesignSystemConventionTests` on `4b155fec1` are not in the sources | Unmet | - | - |
| AC-008 | REQ-008 | Given the rebuilt parts, When the performance budget runs, Then drag, scroll and resize stay inside their limits | Open: `PerformanceBudgetTests` on the joined head is not reported. Group 1 records one speed budget failure. Groups 2 to 4 record the speed test passing before later small fixes | Unmet | - | - |
| AC-009 | REQ-009 | Given each built group, When the documents are checked, Then component pages with pictures, DESIGN.md, code skill, feature catalog, changelog and README pictures name the change in the same commits | Reports 1 to 4 record the document updates. Open: the full convention, catalog, playbook and design system checks on `4b155fec1` are not in the sources | Unmet | - | - |
| AC-010 | REQ-010 | Given every changed part and page, When pictures at 100 and 150 percent are opened, Then each states its look and every exception list is short and reasoned | Open: group reports list missing and unread pictures. Round 56 drew 1,311 pictures that were not looked at and not filed. The `verify_item.py parts-build` result is not in the sources | Unmet | - | - |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

All four groups are built and joined in `4b155fec1`. The full test on that head,
the full picture pass and the named verification commands stay open in the
sources used here. AC-001 to AC-010 stay Unmet until that evidence is present.
<!-- /ANCHOR:closure -->
