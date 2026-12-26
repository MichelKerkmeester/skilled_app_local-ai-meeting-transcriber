---
title: "Acceptance Criteria: Edit a template as blocks beside a live example"
description: "The criteria this phase must satisfy before it may be closed."
trigger_phrases:
  - "templates block editor acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/015-templates-block-editor"
    last_updated_at: "2026-12-26T12:00:00Z"
    last_updated_by: "layout-015-builder"
    recent_action: "Authored the acceptance criteria for this phase"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-015-templates-block-editor"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Edit a template as blocks beside a live example

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/015-templates-block-editor`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given any stored template, When it is read as blocks and written back with no edit, Then both strings are byte identical | T TemplateBlockDocumentTests | Met | - | b5458d4 |
| AC-002 | REQ-002 | Given a template with several blocks, When one block is edited or moved, Then every other byte is unchanged and Undo restores the string | T TemplateBlockDocumentTests | Met | - | b5458d4 |
| AC-003 | REQ-003 | Given a custom template, When the page opens, Then the panels, order and names are as listed | T TemplateBlockEditorTests and the picture `templates-blocks-editing` | Met | - | 37c3702 |
| AC-004 | REQ-004 | Given a template with and without a layout, When it is shown, Then every stored word stands in the editor | T TemplateBlockEditorTests | Met | - | b5458d4 |
| AC-005 | REQ-005 | Given bullet, task and mixed lines, When a card is drawn and saved, Then the label matches and the bytes are unchanged | T TemplateBlockEditorTests | Met | - | b5458d4 |
| AC-006 | REQ-006 | Given a chosen meeting, When the template changes, Then the example follows and no summary or network client is called | T TemplateBlockEditorTests | Met | - | 37c3702 |
| AC-007 | REQ-007 | Given saved notes with one matching heading, When that meeting is chosen, Then one section shows its lines and the rest say Not in this meeting | T TemplateBlockEditorTests | Met | - | b5458d4 |
| AC-008 | REQ-008 | Given a drag over the editor, When it is released or cancelled, Then the template changes exactly once or not at all | T TemplateBlockEditorTests and the picture `templates-blocks-dragging` | Met | - | 37c3702 |
| AC-009 | REQ-009 | Given a starter and a changed own template, When the bar is used, Then each control does what it did before | T MeetingTemplatesPageTests | Unmet | - | - |
| AC-010 | REQ-010 | Given an edit in Text, When Blocks is chosen, Then the cards show it and Undo still works | T MeetingTemplatesPageTests | Met | - | b5458d4 |
| AC-011 | REQ-011 | Given any window width and zoom, When the page is laid out, Then the named panels show and no control is outside its panel | T TemplateBlockEditorTests with a sweep of page widths and zoom steps, pictures at both folded sizes | Unmet | - | - |
| AC-012 | REQ-012 | Given a focused block, When the hint shows, Then it carries that sentence and closes on Escape | T TemplateBlockEditorTests and the picture `templates-blocks-hint` | Met | - | 37c3702 |
| AC-013 | REQ-013 | Given no blocks, a 200 character name and 40 blocks, When the page is drawn, Then nothing overflows | T TemplateBlockEditorTests | Unmet | - | - |
| AC-014 | REQ-014 | Given keyboard only, When a block is added, moved and removed, Then it works and each change is announced | T TemplateBlockEditorTests | Unmet | - | - |
| AC-015 | REQ-015 | Given the stored budget, When the suite runs, Then no instruction count fails | T PerformanceBudgetTests | Met | - | b5458d4 |
| AC-016 | REQ-016 | Given the picture run, When it finishes, Then each named state has a picture | `TRANSCRIBER_SCREENSHOT_RENDER=1 swift test --package-path app/native --filter ScreenshotReferenceRenderTests` writes the pictures | Met | - | b5458d4 |
| AC-017 | REQ-017 | Given the documents, When the checker runs, Then it prints zero violations | `python3 scripts/checks/convention_check.py app` prints `violations=0` | Met | - | b5458d4 |
| AC-018 | REQ-018 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 015` | Unmet | - | - |
| AC-019 | REQ-019 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record | Unmet | - | - |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

Built and drawn, with the criteria above open where the joined test run, the running app try, or the drawing judge is still owed.
<!-- /ANCHOR:closure -->
