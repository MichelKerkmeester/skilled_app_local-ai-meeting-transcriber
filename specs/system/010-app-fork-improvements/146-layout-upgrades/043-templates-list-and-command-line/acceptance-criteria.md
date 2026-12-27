---
title: "Acceptance Criteria: Templates page with a standing list, note blocks and a command line"
description: "The criteria this phase must satisfy before it may be closed."
trigger_phrases:
  - "templates list and command line acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/043-templates-list-and-command-line"
    last_updated_at: "2026-12-27T00:00:00Z"
    last_updated_by: "claude-session"
    recent_action: "Authored the acceptance criteria for this phase"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-043-templates-list-and-command-line"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Templates page with a standing list, note blocks and a command line

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/043-templates-list-and-command-line`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-27
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given the page, When it opens, Then the list stands at the left with Meeting and Daily first and its edge pulls | the picture `templates-b-1` beside its drawing, and T TemplatesCommandTests for the order | Unmet | - | - |
| AC-002 | REQ-002 | Given a kept draft stands in its file, When the page opens, Then it opens on the default with the draft offered, and Discard asks first | T TemplatesCommandTests for the opening rule, and the picture with a draft present | Unmet | - | - |
| AC-003 | REQ-003 | Given a stored template, When it opens and saves back without an edit, Then no byte changes | T TemplateBlockDocumentTests and the page suites | Unmet | - | - |
| AC-004 | REQ-004 | Given a block at rest, When it is read, Then it has no plate and no code, and plain words with a faint sample stand under its heading | the pictures `templates-b-1` and `templates-b-2` beside their drawings | Unmet | - | - |
| AC-005 | REQ-005 | Given the plus between blocks or Add a block, When it opens, Then one menu of kinds with icon, name and one line stands there | the picture `templates-b-5` beside its drawing | Unmet | - | - |
| AC-006 | REQ-006 | Given a command line input, When it is checked and created, Then every fault is named with its place, an existing name is refused, and no delete stands | T TemplatesCommandTests | Unmet | - | - |
| AC-007 | REQ-007 | Given an update, When it lands, Then a copy of the old version stands beside the config and the answer names it | T TemplatesCommandTests | Unmet | - | - |
| AC-008 | REQ-008 | Given the app runs, When a template is created through the relay, Then the open page shows it as blocks, and a template being edited is refused | T TemplatesRelayTests and T TemplatesCommandTests | Unmet | - | - |
| AC-009 | REQ-009 | Given a template the command line made, When the page shows it, Then Made with AI and its date stand beside its name | the picture of the marked template beside `templates-4` | Unmet | - | - |
| AC-010 | REQ-010 | Given the skill, When an agent is asked for a template, Then it checks and creates one by the worked example | the chapter in `templates-and-vocabulary.md` | Unmet | - | - |
| AC-011 | REQ-011 | Given the finished phase, When the present functions are listed, Then each one stands where the report names it | the implementation summary names each function | Unmet | - | - |
| AC-012 | REQ-012 | Given the checks, When they run, Then no FAIL stands and violations are 0 | `bash L/check.sh . 6` | Unmet | - | - |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

Built and drawn again after the design review in lane round2-2, with every picture opened beside its drawing. The joined test run and the operator try in the running app are still owed, so every criterion stays open at this writing.
<!-- /ANCHOR:closure -->
