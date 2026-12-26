---
title: "Feature Specification: Edit a template as blocks beside a live example"
description: "The Templates page shows a block list, an editor with one card per section and a live example, with a switch to the stored text."
trigger_phrases:
  - "templates block editor"
  - "phase 15 templates block editor"
  - "template blocks and example"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Edit a template as blocks beside a live example

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|-------|-------|
| **Level** | 2 |
| **Priority** | P1, layout approved by the operator on 2026-12-26 |
| **Status** | In Progress |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 15 of 33 |
| **Predecessor** | 014-dictionary-review |
| **Successor** | 016-templates-resizable-panels |
| **Handoff Criteria** | The three panels stand at their standard widths and fold as required, so phase 016 can add dragging |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 15** of the Build the approved page layouts specification.

**Scope Boundary**: The Templates page only. Dragging a panel edge is phase 016. The stored template format does not change.

**Dependencies**:
- Phase `001-shared-page-parts` for the page bar, the panel plate and the drag parts
- The approved drawing `templates` of 2026-12-26 with three of its states: editing, dragging a block in and the hint of a block

**Deliverables**:
- A lossless reading of a template as blocks
- The three panel page with drag, hint, live example and the Blocks or Text switch
- Tests and pictures of the states
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The operator wrote on 2026-12-25: "Combine a with c want both features". On 2026-12-26 he wrote: "Blocks on keft panek needs to be bit more compact, less height and gave done more spacing between them". The drawing was approved on 2026-12-26 without a note.

### Problem Statement
A template is edited as one long form: name, default switch, an instructions field, an output layout and a sample result under them. A person cannot see which part of the note comes from which words and cannot put a section in or move it without editing text by hand.

### Purpose
A person builds a template from blocks, sees each block level with what it writes and can always switch to the stored text.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Run from the repository root on 2026-12-26.

```text
$ grep -n 'var prompt: String\|var skeleton: String?' app/native/sources/transcriber-core/meeting-templates.swift | head -2
12:    package var prompt: String
14:    package var skeleton: String?

$ grep -c 'TemplatesBlock\|TemplateBlock' app/native/sources/native-app/meeting-templates-view.swift
0

$ grep -n 'fixturePlanningSession,\|fixtureCustomerCall,' app/native/sources/transcriber-core/meeting-template-skeleton.swift
399:        fixturePlanningSession,
400:        fixtureCustomerCall,

$ wc -l < app/native/sources/native-app/meeting-templates-view.swift
    4568
```

A template stores two plain strings: `prompt` and an optional `skeleton`. The page has no block type. The sample result reads one of two invented meetings and no model runs for it.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Read a template as blocks without changing its stored text
- Show a block list, an editor with one card per section and a live example side by side
- Add, move and remove blocks by drag, menu and keyboard
- Switch between Blocks and Text
- Build the example from the stored text, invented samples and saved notes, never from a new model run

### What changes for the person
- The template list leaves the page. It opens from the caret beside the template name, with the own templates, the starters, the default mark and New template.
- Move up and Move down in the name menu and in Actions stand in for dragging templates in the list. Dragging inside the open menu is added only if the shared panel allows it.
- The right click menu of a template row moves to the name in the page bar.
- The icon button leaves the title. Change icon stands in the name menu.
- The name is edited by clicking it in the page bar. Name errors stand under it.
- The default switch keeps its effect and reads Use for new meetings in the page bar. Its long explanation becomes its help text.
- Duplicate and New template become the two icon buttons at the right of the page bar. A starter is duplicated with the first one.
- Save shows in the action bar with Command S. Cancel stands beside it while there is something to lose and Escape still works. Command Return still saves.
- Ask is not in the drawn action bar. It stays in Actions with Command J.
- The instructions field, the output layout editor, its line numbers, Insert placeholder, the heading helper and What is sent to the model move to Text.
- The sample result card at the foot becomes the Example panel. Its choice of sample meeting becomes the button at the top of that panel.
- Import, Export, Delete, Start from a starter, the leave question and the kept draft stay as today in Actions, the name menu and the page.

### Out of Scope
- Dragging panel edges, which is phase 016
- New placeholder names or a new stored field
- Running a summary model to draw the example
- The chat skills sheet in `meeting-templates-manager-view.swift`, which is another surface

### Files to Change

| File Path | Change Type | Description |
|-----------|-------------|-------------|
| `app/native/sources/transcriber-core/meeting-template-blocks.swift` | Create | Pure reading of a string as a lead part and heading blocks, with edits by byte range |
| `app/native/sources/native-app/meeting-templates-blocks-view.swift` | Create | Block list, editor cards, example panel and page bar |
| `app/native/sources/native-app/meeting-templates-view.swift` | Modify | Page takes the new shape, list column and form go, Text mode keeps its editors |
| `app/native/sources/native-app/design-system/tokens/fluid.swift` | Modify | Two page length roles for the block column and the example panel |
| `app/native/sources/transcriber-core/meeting-template-skeleton.swift` | Modify | Invented sample text per block kind |
| `app/native/tests/transcriber-tests/template-block-document-tests.swift` | Create | Round trip and edit tests |
| `app/native/tests/transcriber-tests/template-block-editor-tests.swift` | Create | Page rules, example, keyboard and accessibility |
| `app/native/tests/transcriber-tests/templates-state-shots.swift` | Modify | Pictures of the new states |
| `app/native/tests/transcriber-tests/meeting-templates-page-tests.swift` | Modify | Expectations that pin the old form |
| `app/design-system/README.md` | Modify | The Templates page as built |
| `app/feature-catalog/summaries-and-templates/meeting-templates.md` | Modify | Behavior as built |
| `app/manual-testing-playbook/summaries-and-templates/meeting-templates.md` | Modify | Steps as built |
| `app/changelog/` | Modify | Entry of the pending version |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/meeting-templates-view.swift
app/native/sources/transcriber-core/meeting-templates.swift
app/native/sources/transcriber-core/meeting-template-skeleton.swift
app/native/sources/native-app/notes-template-layout.swift
app/native/sources/native-app/design-system/molecules/sample-notes-preview.swift
app/native/sources/native-app/design-system/atoms/drag-hand-cursor.swift
app/native/sources/native-app/design-system/tokens/fluid.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables. `T <Suite>` in a check means `swift test --package-path app/native --filter <Suite>` prints `issues 0`.

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-001 | **Lossless reading.** Blocks are read from the `skeleton` when the template has one and from the `prompt` when it has none. A block starts at a line beginning `## ` or `### ` outside a code fence and runs to the next one. The text before the first block is the lead part. Lead and blocks joined give the stored string byte for byte, for every starter and for text with CRLF, no final line break, fences, repeated headings and `{{{{`. | T TemplateBlockDocumentTests |
| REQ-002 | **Edits touch only their range.** Editing, adding, moving or removing a block changes only the bytes of that block and the line breaks needed to keep headings on own lines. The other string of the template is not rewritten. Opening a template or switching Blocks and Text never marks it as changed. Text that `TemplateLayoutText.canEditAsDocument` refuses shows Blocks as unavailable with a reason and is edited in Text. | T TemplateBlockDocumentTests |
| REQ-003 | **Three panels as drawn.** From left: Blocks, the editor and Example, separated by hairlines. The Blocks panel lists Summary, Decisions, Questions, Quotes, Numbers, Per person and Timeline in this order, each with a grip, an icon and its name, then Filled by the app with the tags title, date and people. Next steps is no list block: it is a section with its own heading, taken from the template or added as an empty block, and stays editable like every section. Block rows are control height regular (28) with a gap of spacing 8. | T TemplateBlockEditorTests and the picture `templates-blocks-editing` |
| REQ-004 | **Editor column.** The head reads Instructions and For the whole note. Under it stands the text for the whole note: the lead part of a prompt only template, or the whole prompt of a template with a layout. Each block is a card with grip, heading, a format label and its lines. A lead part of a layout that is not empty is its own first card named Top of the note, which cannot be moved. Add a block ends the column and offers the seven kinds and an empty block with an own heading. The card with the caret is the one chosen. | T TemplateBlockEditorTests |
| REQ-005 | **Format label and filled tags.** A card reads Tasks when every written line starts `- [ ] `, Bullets when every written line starts `- ` and nothing otherwise. A marker shared by all lines is not drawn and is written back unchanged. A new line gets the same marker. The tags title, date and people insert `{{title}}`, `{{date}}` and `{{attendees}}` at the caret of a layout template and draw as chips. In a template without a layout they are dimmed and their help says the app fills them only in a layout. | T TemplateBlockEditorTests |
| REQ-006 | **Live example.** The Example panel shows the title, date and length of the chosen meeting and one section per block, level with its card while both are shown. It updates as the person types. It is made only from the template text, invented samples and notes saved on this Mac. No model, network call or new summary run is involved. | T TemplateBlockEditorTests |
| REQ-007 | **Example source.** The button at the top of the panel offers the two invented meetings and the recent meetings of this Mac, newest first. For a saved meeting a section shows the lines of its saved notes under a heading of the same name, compared without case. A block with no match says Not in this meeting. For an invented meeting the seven kinds show invented lines and an own heading says The model writes this from your instruction. The button starts on an invented meeting. A meeting of this Mac shows only when the person picks it. Notes are read off the main thread once per choice and nothing is stored. | T TemplateBlockEditorTests |
| REQ-008 | **Drag and drop.** A block is dragged from the list into the editor or a card is moved by its grip. The pointer is the open hand over a grip and the closed hand during the drag through `dragHandCursor`. The source row turns dashed and dim, a ghost follows the pointer, the target reads Drop Decisions here with the dragged name and the example shows the new section marked New. Release inserts, Escape or release outside changes nothing. | T TemplateBlockEditorTests and the picture `templates-blocks-dragging` |
| REQ-009 | **Page bar.** It holds the name with a caret, the block count, Use for new meetings with its switch, the Blocks and Text control, Duplicate and New template. The action bar reads Templates with Save and Actions. A starter or Auto is read only: no drag, grips hidden, and the switch and Duplicate still work. Duplicate, delete, import, export and the leave question behave as today. | T MeetingTemplatesPageTests |
| REQ-010 | **Text mode.** Text shows the instructions editor, the output layout editor with its raw view, line numbers, errors and Insert placeholder, the heading helper and What is sent to the model. The Example panel stays. Both modes edit the same draft, so a change in one shows in the other and each keeps its caret and undo steps. | T MeetingTemplatesPageTests |
| REQ-011 | **Fluid scale.** Every length is a rem token or a ladder step. The block column is a new role `blockColumn`, 20 percent of the page between 160 and 180. The example is a new role `exampleColumn`, 37.5 percent between `compactPreview` (284) and `preview` (344). The editor takes the rest and its content stops at `readingColumn`. From `twoColumnBreakpoint` (900) there are three panels. Under it Example folds behind an Example button in the page bar that swaps it with the editor. Under 520 the block list folds into Add a block too. At 100, 150 and 200 percent from the smallest window to 1920 nothing is cut or overlaps. | T TemplateBlockEditorTests with a sweep of page widths and zoom steps, pictures at both folded sizes |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-012 | **Hint per block.** After the pointer rests on a block or the keyboard focuses it, a small card beside it names the block and says in one sentence what it writes. Quotes reads "Keeps exact wording and names the speaker." Summary: "A short overview of the meeting." Decisions: "Lists what was agreed." Questions: "Lists questions left open." Numbers: "Keeps figures and what they count." Per person: "Sorts points by who said them." Timeline: "Puts events in the order they came up." It closes on leave, Escape and drag. | T TemplateBlockEditorTests and the picture `templates-blocks-hint` |
| REQ-013 | **Empty, long and many.** A template with no heading shows the whole text above Add a block. An empty new template shows Add a block with the line Drag a block here. Names and headings end in an ellipsis with the full text as help. The block count reads 1 block and N blocks. With 40 blocks the editor and example scroll together and the list and page bar stay. | T TemplateBlockEditorTests |
| REQ-014 | **Keyboard, VoiceOver and Reduce Motion.** Return on a focused block adds it after the chosen card. A focused grip moves its card with the arrow keys and opens a menu with Move up, Move down and Remove. Remove offers Undo. Every control has a name, a block says its kind and hint and a move is announced with its new place. With Reduce Motion cards snap to their places. | T TemplateBlockEditorTests |
| REQ-015 | **Speed.** Reading blocks and building the example do not slow typing, search or scroll. Typing in a card reads only that draft. | T PerformanceBudgetTests |
| REQ-016 | **Pictures.** The picture run draws editing, dragging in, hint, a starter, Text, an empty template, both folded sizes and 150 percent. | `TRANSCRIBER_SCREENSHOT_RENDER=1 swift test --package-path app/native --filter ScreenshotReferenceRenderTests` writes the pictures |
| REQ-017 | **Documents and changelog.** Design system, catalog, playbook and changelog say what was built. | `python3 scripts/checks/convention_check.py app` prints `violations=0` |
| REQ-018 | Blocks the phase: the built page matches its approved drawings `templates-1`, `templates-2`, `templates-3` in `../mockups/approved/`. Each state is drawn from the app at the size of the drawing with the same invented content, laid beside the drawing and judged by a reviewer who did not build it. A difference is repaired and drawn again, or accepted with a reason and its source. The operator sees the pairs and answers. | `python3 ../scripts/drawing-check.py check 015` prints `RESULT: PASSED` |
| REQ-019 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: Every starter and every test template reads as blocks and writes back byte for byte
- **SC-002**: A person adds, moves and removes a block without typing Markdown
- **SC-003**: The example follows each keystroke with no model run
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|------|------|--------|------------|
| Risk | A block edit drops or reorders words | High | Edits work on byte ranges of the stored string and the round trip is tested before any view is built |
| Risk | A duplicated starter has a layout, so its cards show layout lines and its instructions stay one text above | Medium | All words are shown in the place that the stored string gives them |
| Risk | A line in a layout is copied into the note as written | Medium | An added block writes a guidance line as the starters do. What is sent stays visible in Text |
| Dependency | Phase `001-shared-page-parts` | High | Build it first and reuse its parts |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
- **NFR-P01**: The example is rebuilt from the draft alone and reads a saved meeting once per choice

### Security
- **NFR-S01**: Notes of a saved meeting are shown on this Mac only and are never written into the template or the config

### Reliability
- **NFR-R01**: A template that Blocks cannot read is still edited in Text
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- Two blocks with the same heading keep their own cards
- A heading inside a code fence is not a block
- A prompt and a layout with different heading order keep their own order
- The chosen meeting is deleted while the page is open: the example falls back to an invented one
- A drag while the draft has a broken placeholder keeps the placeholder as it is
- Import or another window changes the template: today the draft is detached and that stays
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|-----------|-------|-------|
| Scope | 19/25 | A new reader, a new page and pictures |
| Risk | 17/25 | User text must survive every edit |
| Research | 7/20 | Two strings per template shape the mapping |
| **Total** | **43/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- None. The planner settled each question and the decisions stand with their reasons in `implementation-summary.md`.
<!-- /ANCHOR:questions -->

---
