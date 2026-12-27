---
title: "Feature Specification: Templates page with a standing list, note blocks and a command line"
description: "The Templates page shows its list at the left and its blocks as a note. The command line lists, reads, checks, creates and updates templates through the settings relay."
trigger_phrases:
  - "templates list and command line"
  - "phase 43 templates list and command line"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Templates page with a standing list, note blocks and a command line

<!-- SPECKIT_LEVEL: 2 -->

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|-------|-------|
| **Level** | 2 |
| **Priority** | P1, layout approved by the operator on 2026-12-27 |
| **Status** | In Progress |
| **Created** | 2026-12-27 |
| **Branch** | `layout-tpl` |
| **Parent Spec** | ../spec.md |
| **Phase** | 43 of 43 |
| **Predecessor** | 016-templates-resizable-panels |
| **Successor** | None |
| **Handoff Criteria** | The page matches drawing version A, and the skill can make a template through the command line |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 43** of the Build the approved page layouts specification.

**Scope Boundary**: The Templates page and the templates command of `transcriber-cli`. No template of the owner is renamed, rewritten or deleted. The chat skills sheet keeps its surface.

**Dependencies**:
- Phase `015-templates-block-editor` for the block reader, the editor and the example
- Phase `016-templates-resizable-panels` for the panel divider and the width store
- The settings command for the relay pattern and the write style

**Deliverables**:
- The standing resizable list with the default open and the offered draft
- Note blocks with the insert menu between them
- The templates command and the skill chapter
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The operator approved drawing version A of the Templates page on 2026-12-27 and asked on the same day for templates that an AI makes through the command line (order `tpl`).

### Problem Statement

The page hides its list behind the caret beside the name, so the templates stand out of sight. Each block stands in a bordered card whose body shows codes a note would not show. An agent cannot make a template without hand writing the config file.

### Purpose
A person sees every template at a glance, reads each block as it stands in the note, and an agent makes a template through one checked command while the open app shows it at once.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Run from the repository root on 2026-12-27.

```text
$ grep -n 'MARK: - 6. LIST COLUMN' app/native/sources/native-app/meeting-templates-view.swift
2195:    // MARK: - 6. LIST COLUMN

$ grep -n 'restoreKeptDraftIfNeeded()' app/native/sources/native-app/meeting-templates-view.swift
2840:    private func restoreKeptDraftIfNeeded() {

$ grep -rn 'TemplatesCommand' app/native/sources/transcriber-cli | wc -l
0
```

The list section stands empty since the block editor. The kept draft opens by itself on appear. Each block stands in `TranscriberCard`. The templates of the config carry an origin for made and imported, with no date.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- A standing resizable list: New template, the offered unsaved draft, Yours with Meeting and Daily first, Built in
- The page opens on the default template. The draft is offered with Continue and Discard, and Discard asks first
- Blocks at rest without a plate, with plain words and a faint sample. Plate, grip, form, copy and remove on hover, on keyboard focus and while chosen
- One menu of kinds from the plus between blocks and from Add a block
- `templates list, get, check, create and update` beside settings, with `--json`, a copy of the old version on update and no delete
- The made-with-AI origin with its date, and the skill chapter

### What changes for the person
- The caret beside the name and the block count stand down. The list takes their place, and Duplicate keeps its button at the right of the page bar. Change icon, Move up, Move down, Start from a starter and Delete stand in Actions, as they stood in the name menu
- The block palette panel stands down. Its kinds stand in the insert menus, and dragging a card by its grip and the keyboard moves stay
- A read only starter shows its lock and Read-only beside the name instead of a notice under the bar
- The chosen section of the example stands plain. A section a drag previews still stands marked new
- Codes stand in Text only. In Blocks a code line reads as the plain words of its kind

### Out of Scope
- Deleting a template through the command line
- A length field in the stored template. The command line takes a length word and writes it into the instruction it checks
- Running a summary model for the example or a sample

### Files to Change

| File Path | Change Type | Description |
|-----------|-------------|-------------|
| `app/native/sources/native-app/meeting-templates-view.swift` | Modify | The list, the offered draft, the opening on the default and the page bar marks |
| `app/native/sources/native-app/meeting-templates-manager-view.swift` | Modify | No change needed. A save there keeps the origin and date of a template it does not set |
| `app/native/sources/native-app/meeting-templates-blocks-view.swift` | Modify | Note blocks, the insert rows and menus, the top head, the form menu and copy |
| `app/native/sources/native-app/meeting-templates-layout.swift` | Modify | The list widths and its readout |
| `app/native/sources/transcriber-core/custom-meeting-template-codec.swift` | Modify | The origin and date through import and export |
| `app/native/sources/native-app/settings-apply-relay.swift` | Modify | The template relay server with the refusal while edited |
| `app/native/sources/transcriber-cli/templates-command.swift` | Create | list, get, check, create and update |
| `sk-cli--skilled-transcriber/` | Modify | When and how to make a template, with one worked example |
<!-- /ANCHOR:scope -->

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/meeting-templates-view.swift
app/native/sources/native-app/meeting-templates-blocks-view.swift
app/native/sources/transcriber-core/meeting-templates.swift
app/native/sources/transcriber-core/meeting-template-blocks.swift
app/native/sources/native-app/controller.swift
```
<!-- /ANCHOR:watch-set -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQs run in one sequence. A check that rests on a test run stays unmet on this commit under the code first rule. The lane build compiles the tests.

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-001 | **The standing list.** New template leads at full width, then the offered draft when there is one, then Yours with Meeting and Daily first among the person's own templates, then Built in. Each row shows the name, its block count and the Default badge. The edge pulls between 180 and 304 points through the shared divider and keeps its width. | Picture `templates-b-1` beside its drawing, and `TemplatesCommandTests` for the order. Tests did not run on this commit |
| REQ-002 | **Opening on the default.** The page opens on the default template. A kept draft (`templates-unsaved-draft.json`) is offered with Continue and Discard and never opens by itself. Discard asks on the row first. | `TemplatesCommandTests` for the opening rule, and the picture with a draft present beside `templates-4` |
| REQ-003 | **Round trip.** A stored template opens and saves back without a changed byte when nothing was edited. Meeting and Daily are never renamed, rewritten or deleted by this phase. | `TemplateBlockDocumentTests` and the page tests compile |
| REQ-004 | **Note blocks.** At rest a block has no plate: the icon stands in the margin, the heading reads as in a note, plain words say what the section writes and a faint sample stands in its real form. Plate, grip, form, copy and remove show on hover, on keyboard focus and while chosen. Codes show only in Text. Text no block understands stays as a plain text block. | Pictures `templates-b-1`, `templates-b-2` and `templates-b-5` beside their drawings |
| REQ-005 | **One insert menu.** A plus between two blocks and Add a block open the same menu of kinds with icon, name and one line. Inserting chooses the new block. | Picture `templates-b-5` beside its drawing |
| REQ-006 | **The command line.** `templates list, get, check, create and update` stand beside settings in its style, with `--json`. Create and update take a file or standard input with name, instructions and sections of kind, heading, instruction, form and length. | `TemplatesCommandTests` compiles. Tests did not run on this commit |
| REQ-007 | **Check, create, update.** Check names every fault with its place and stores nothing. Create refuses a name that exists. Update keeps a copy of the old version beside the config and says where. There is no delete. Setting the default needs `--set-default`. | `TemplatesCommandTests` for each fault, the copy and the flag |
| REQ-008 | **The relay.** A write with `--yes` goes through the relay the settings command uses while the app runs, so the open page shows the template at once. A template being edited in the app is refused with a clear message. | `TemplatesCommandTests` for the refusal and the live apply with a test relay |
| REQ-009 | **Made with AI.** A template the command line made carries its origin and date in the config, and the page says Made with AI with the date. An older build still reads the config. | The picture of the marked template beside `templates-4` |
| REQ-010 | **The skill.** `sk-cli--skilled-transcriber` explains when and how to make a template, with one worked example from an invented request to check and create. | The chapter stands in the skill and its changelog shape passes |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-011 | **Present functions stay.** Dragging a card, the grip menu with Move up, Move down and Remove with its Undo, Return inserts, keyboard focus, Duplicate, New template, Save and Cancel with their keys, Change icon, Delete, Import, Export, Start from a starter, the default switch, Text mode with its editors, and the example with its meeting choice all stay. | The report lists each one and where it stands now |
| REQ-012 | **Checks.** `bash L/check.sh . 6` shows no FAIL and `violations=0`. One lane build draws the chosen states at 100 percent, the first at 150 percent and at the smallest window. Each picture is opened beside its drawing. | The check output and the round folder hold the pictures |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: The page opens on the default with a draft offered beside it, and the list order holds Meeting and Daily first
- **SC-002**: An agent checks a template input, sees each fault named, creates it, and the open app shows its blocks
- **SC-003**: A stored template saved back without an edit keeps every byte
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|------|------|--------|------------|
| Risk | A saved template changes bytes through the new list or blocks | High | The draft opens from the stored template as today, and a clean save path writes nothing. Editing tests pin the ranges |
| Risk | The command line writes beside a running app | High | The relay owns every write while the app runs, as settings does. The closed write compares the file it read |
| Risk | A template being edited is overwritten | High | The relay refuses it by the kept draft the page holds, and names the way out |
| Dependency | Phase `016-templates-resizable-panels` | High | Built. The list edge reuses its divider and store |
<!-- /ANCHOR:risks -->

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
- **NFR-P01**: Reading the list counts blocks from the stored strings only. No model runs.

### Security
- **NFR-S01**: The relay checks the support folder and the reply path as the settings relay does. Meeting content never enters a templates call.

### Reliability
- **NFR-R01**: A template no block understands stays as plain text blocks. A broken stored width counts as the standard.
<!-- /ANCHOR:nfr -->
<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- A kept draft whose stored template changed opens through Continue as a new unsaved template, as today
- A template name the command line writes over a built-in name is refused
- An update that renames onto an existing name is refused
- A code line in a block reads as plain words in Blocks and stands unchanged in Text
- The smallest window: the list keeps its least width, the example folds, and nothing overlaps
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|-----------|-------|-------|
| Scope | 18/25 | A list, a block restyle, a command and a relay |
| Risk | 16/25 | Stored words and a write beside a running app |
| Research | 8/20 | The settings command and relay carry the pattern |
| **Total** | **42/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- None. The order settles each question, and the one open choice, the length word, stands in the scope.
<!-- /ANCHOR:questions -->
