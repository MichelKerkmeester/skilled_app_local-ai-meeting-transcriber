---
title: "Implementation Summary"
description: "Built. Templates are edited as blocks beside a live example, with the stored text one switch away."
trigger_phrases:
  - "templates block editor implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/015-templates-block-editor"
    last_updated_at: "2026-12-28T05:53:00Z"
    last_updated_by: "layout-015-builder"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "Drawing judge and operator answer stay open"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-015-templates-block-editor"
      parent_session_id: null
    completion_pct: 85
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: impl-summary-core | v2.4 -->
# Implementation Summary

<!-- SPECKIT_LEVEL: 2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

---

<!-- ANCHOR:metadata -->
## Metadata

| Field | Value |
|---|---|
| **Spec Folder** | 015-templates-block-editor |
| **Completed** | Built. Open: the drawing judge and the operator answer (AC-018, T013), and CHK-020 after the budget suite failed in joined-36-speed |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

A template is edited as blocks beside a live example, on the shared page bar, with a switch to the stored text.

- `meeting-template-blocks.swift` in the core reads a stored string as a lead part and heading blocks with their ranges. The parts partition the string, so they join back byte for byte. Edits replace a heading title, a body, or a whole block by range, and add, move and remove blocks with only the line breaks a heading needs.
- `meeting-templates-blocks-view.swift` draws the three panels. The block list holds Summary, Decisions, Questions, Quotes, Numbers, Per person and Timeline at regular control height with a gap of 8, then the filled tags title, date and people. The editor column reads Instructions and For the whole note over the whole note text, then one card per block with grip, heading, format label and lines. A layout lead that holds words is a first card named Top of the note that cannot move. Add a block ends the column. The example panel shows the chosen meeting and one section per block.
- The page bar holds the name with its caret menu, the block count, Use for new meetings, the Blocks and Text switch, Duplicate and New template. The template list left the page for the name menu, with the default mark on the default template, Move up and Move down, Change icon and Delete. The action bar reads Templates with Save and Actions. Ask stays in Actions with Command J.
- Text mode keeps the instructions editor, the heading helper, the output layout editor with its document and text faces, its line numbers, errors and Insert placeholder, and the disclosure of what is sent to the model. The example panel stays in both modes.
- The example is built from the draft alone. An invented meeting fills the seven kinds and the next steps with invented lines, fills a placeholder body from its sample, and says the model writes an own heading. A saved meeting of this Mac contributes the lines under a heading of the same name, compared without case, and every other block says it is not in this meeting. No model runs.
- Fluid roles `blockColumn` (160 to 180 at 20 percent) and `exampleColumn` (284 to 344 at 37.5 percent) size the panels. From 900 points there are three panels. Under it the example folds behind an Example button in the page bar. Under 520 the block list folds into Add a block.

Changed shared parts: the two fluid roles in `fluid.swift`, documented in the fluid page lengths table of the design system readme, and the page bar button title form in `page-bar.swift` in the `title2Semibold` role, as phase 006 built it. No new shared component was added. The workspace is a page part of the Templates page, so it has no design system entry of its own. Its pure rules stand in `TemplateBlocksLogic` with tests.
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

Built on branch `layout-015` from the approved drawings `templates-1`, `templates-2` and `templates-3`. The stored format did not change, so no stored template moves. Pictures were drawn at 1120 by 660 at full scale and laid beside the drawings in round 1 under the live lane folder for this phase.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| Blocks are a reading of the stored text, no new format | Existing templates, export files and meeting snapshots stay valid |
| A layout template takes its blocks from the layout | The layout is what fixes the order of the note |
| The example never runs a model | It must follow each keystroke and keep data on this Mac |
| A layout template shows its layout lines as cards and its instructions whole above | Each stored string stays in one place and no word moves between them |
| The example starts on an invented meeting | Own meetings show only when the person picks one |
| Move up and Move down in the name menu stand in for dragging templates | A menu cannot be relied on to drag. Drag is added only if the shared panel allows it |
| The block list holds the seven drawn blocks and Next steps is a section of its own | The list matches the approved drawing and the section stays editable |
| The seven sentences stay as a first version | They can change without touching stored templates |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| `TemplateBlockDocumentTests` | 20 tests passed in the lane runs at commits 4ce658a and ef4e664 |
| `TemplateBlockEditorTests` and `MeetingTemplatesGuidedStackTests` | 29 tests passed in the lane runs |
| `MeetingTemplatesDefaultFallbackTests` | 11 tests passed in the lane runs |
| `MeetingTemplatesPageTests` | 149 tests with 29 issues at 4ce658a, then 7 page issues among 173 tests at ef4e664. The repairs at b5458d4 (shared card, menu default mark, caret flushes, narrow page bar) built and drew in run r7. The lane ran no tests on that commit. The joined version still owes this suite a clean run |
| `DesignSystemConventionTests` | 4 issues at ef4e664 from the hand drawn cards and one plain button style. Both are repaired at b5458d4 and built in run r7, again without a test run |
| `DesignSystemManifestTests`, `DesignSystemCatalogTests`, `ActionBarHeaderTests` | Passed in run r6 at ef4e664 |
| `PerformanceBudgetTests` | Passed before (lane base run of phase 002: memory growth 2.5 MB, 0 instruction failures) and after (runs r4 to r6: memory growth 2.8 MB, 0 instruction failures) |
| Pictures `templates-1` to `templates-3` and the block states | Drawn at 1120 by 660 at full scale in runs r4 to r7 and copied to the live folder for this phase, round 1. Run r7 drew the committed tree with no tests, as its result line states. The repair 2 pictures stand in `repair-2` beside them, drawn again after the card heights, the whole note well, the example plates and surfaces, the type steps, the drop slot, the hover hint and the outlined bar buttons were repaired to the drawings, with the 40 block picture beside them. The repair 3 pictures stand in `repair-3` beside them, drawn after the card text took the heading edge, the cards took their drawn heights and corner, the name took the button title form, the switch took the tinted plate, and the example sections and tasks took the card pitch and the notes tick face. The lane ran no tests on the repair commits |
| Convention, catalog and playbook checkers | `violations=0`, `entries=269 anchors=1210 violations=0` and `scenarios=269 entries=269 violations=0` after the last edits |
| Strict spec validation and `verify.sh` | Both fail while the drawing loop stands open and the status stays In Progress. The validator also reports the two standing codes `not_opted_in` and `missing_verified_at` |
<!-- /ANCHOR:verification -->

---

Paperwork pass, 2026-12-28: TemplateBlockEditorTests, TemplateBlockDocumentTests and MeetingTemplatesPageTests passed in joined-36. The page was rebuilt by 043-templates-list-and-command-line (list at the left, blocks as a note, palette view removed). PerformanceBudgetTests failed in joined-36-speed on the list scroll and Terminal steps, so CHK-020 stays open. `drawing-check.py check 015` printed no check yet, RESULT: FAILED.

Strict validation, paperwork pass 2026-12-28: `validate.sh --strict --quiet` prints RESULT: PASSED after repair-derived.

<!-- ANCHOR:limitations -->
## Known Limitations

1. A saved meeting can only show sections whose heading matches a block.
2. The seven block sentences and default lines are a first version.
3. A filled tag goes to the end of the chosen card body, because a plain card editor does not report its caret. In Text mode the document editor draws the tags as chips.
4. Dragging by a grip and by the palette row is drawn by the harness states and covered by the placement rules in tests. Pulling and hovering still need a try in the running app.
5. The drawing loop stands open until a reviewer who did not build the page judges the pairs and the operator answers.
6. The panel grips of the drawings belong to the successor phase and the shared divider of packet 144. This phase draws none of them.
<!-- /ANCHOR:limitations -->

---
