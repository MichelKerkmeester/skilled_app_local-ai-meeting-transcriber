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
    last_updated_at: "2026-12-28T12:30:00Z"
    last_updated_by: "layout-specs"
    recent_action: "Authored the acceptance criteria for the parts rebuild"
    next_safe_action: "Draw and build the groups after the owner's answers"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-150-parts-on-untitled-ui"
      parent_session_id: null
    completion_pct: 0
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
**Date:** 2026-12-28
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|-------|-----|---------------------|--------------|--------|--------|-------------|
| AC-001 | REQ-001 | Given four groups drawn with the real Untitled UI part, ours now and ours new in all states and on the named pages, When each group is about to build, Then its owner answer stands in `drawings/answers.md`, and no build starts before it | `python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/scripts/verify_item.py parts-drawing` prints PASS | Unmet | - | - |
| AC-002 | REQ-002 | Given the new parts, When their colours are checked, Then each their-tone step maps to one our token in the order of `tones.md`, no new colour exists, no button is white and a selected tab is lighter than its track | `TranscriberColorRolesTests` and `DesignTokenExportTests` print `issues 0` | Unmet | - | - |
| AC-003 | REQ-003 | Given each part against its Untitled UI source, When shapes are compared, Then padding, gaps, corners, heights, icon sizes, states and behaviour match one-to-one except a named seven-rules or Mac-habit exception with its reason in the component page | `ComponentPagesTests` prints `issues 0` and every exception names a reason in `app/design-system/` | Unmet | - | - |
| AC-004 | REQ-004 | Given the chosen four text sizes 11, 13, 16 and 20, When the roles are read, Then the old roles point to the new ones, the unused role is gone and no text size outside the four stands | `DesignTokenRoleTests`, `DesignTokenExportTests` print `issues 0` | Unmet | - | - |
| AC-005 | REQ-005 | Given the rebuilt parts, When the old controls are searched, Then one Button with kinds, one Icon button, one Button group for the segmented control and capture mode switch, one Tabs for underline tabs, one Input, one notice and one Key cap stand, and toolbar tabs are gone | `git grep -n "TranscriberToolbarTabs" -- app/native/sources/native-app` prints nothing and `DesignSystemManifestTests` prints `issues 0` | Unmet | - | - |
| AC-006 | REQ-006 | Given the part list, When the 71 parts without an example are checked, Then each has an open example added or a same-steps note, no paid part is copied, and `THIRD-PARTY-NOTICES` names the MIT licence and commit `1d8cefc` | `git grep -n "Untitled UI" THIRD-PARTY-NOTICES` prints the line and the lane report names the 71-part check | Unmet | - | - |
| AC-007 | REQ-007 | Given the rebuilt shared parts, When raw colours, corners and sizes are checked, Then no raw colour, corner or size stands outside the tokens | `python3 -I scripts/checks/convention_check.py app` prints `violations=0` and `DesignSystemConventionTests` prints `issues 0` | Unmet | - | - |
| AC-008 | REQ-008 | Given the rebuilt parts, When the performance budget runs, Then drag, scroll and resize stay inside their limits | `PerformanceBudgetTests` prints `issues 0` | Unmet | - | - |
| AC-009 | REQ-009 | Given each built group, When the documents are checked, Then component pages with pictures, DESIGN.md, code skill, feature catalog, changelog and README pictures name the change in the same commits | the convention, catalog and playbook checkers print `violations=0` and `app/design-system/` checks print `issues 0` | Unmet | - | - |
| AC-010 | REQ-010 | Given every changed part and page, When pictures at 100 and 150 percent are opened, Then each states its look and every exception list is short and reasoned | the pictures stand under `drawings/group-N/` and `python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/scripts/verify_item.py parts-build` prints PASS | Unmet | - | - |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

AC-001 to AC-010 are unmet until the four groups are drawn, answered and built.
<!-- /ANCHOR:closure -->
