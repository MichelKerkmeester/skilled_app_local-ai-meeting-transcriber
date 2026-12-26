---
title: "Implementation Plan: Edit a template as blocks beside a live example"
description: "A pure block reader over the two stored strings, then the three panel page on top of it."
trigger_phrases:
  - "templates block editor plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Edit a template as blocks beside a live example

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|--------|-------|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | The two template strings in `config.json` as today. No new field |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
A reader splits a string into a lead part and heading blocks with their byte ranges. The page edits the draft through those ranges. The example is a pure function of the blocks and a sample.

### Parts reused
- `MeetingTemplatesPageLogic` for the draft, validation, leave guard and save
- `promptHeadings` rules for headings and fences
- `TemplateLayoutBox`, `TranscriberLineNumberedEditor` and the helper for Text mode
- `TranscriberBlockHandle` grip dots and `dragHandCursor`
- `TranscriberSegmentedControl`, `TranscriberSampleNotesPreview` content types and `TranscriberFluidLength`
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] Problem statement clear and scope documented
- [ ] The decisions in `implementation-summary.md` are read
- [ ] Phase `001-shared-page-parts` is built

### Definition of Done
- [ ] All acceptance criteria met
- [ ] The suites of the changed files print `issues 0`
- [ ] `python3 scripts/checks/convention_check.py app` prints `violations=0`
- [ ] This packet passes strict validation
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Pure reader, thin view, one draft

### Key Components
- **Template blocks**: lead part, blocks, format label and range edits
- **Block editor view**: list, cards, drag and menus
- **Example builder**: blocks plus a sample or saved notes give sections

### Data Flow
Stored strings fill the draft. The reader gives blocks. A card edit writes its range back into the draft. The example is built from the draft. Save writes the draft as today, which trims outer white space of the prompt and name.

### Order against other phases
- After `001-shared-page-parts`
- Before `016-templates-resizable-panels`, which adds dragging to the two edges
- Phase `144-resizable-panels` must not plan a divider for the old template list once this page is built
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---------|--------------|--------|--------------|
| `meeting-templates-view.swift` | Form and list page | update | Page tests and pictures |
| `MeetingTemplateSkeleton.instructionBlock` | Builds what the model gets | unchanged | `meeting-template-placeholder-tests.swift` |
| Codec, import and export | Read and write templates | unchanged | `custom-meeting-template-codec-tests.swift` |
| Meetings that keep a template snapshot | Read stored strings | unchanged | Read in the code |
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Setup writes the reader and its round trip tests. Implementation builds the panels, then drag and keyboard, then the example and Text mode. Verification runs the suites, the pictures and the budget.

The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|-----------|-------|-------|
| Unit | Reading, range edits, format label | `TemplateBlockDocumentTests` |
| Unit | Folding, example, drag rules, keyboard | `TemplateBlockEditorTests` |
| Regression | Save, delete, leave guard, placeholders | `MeetingTemplatesPageTests` and the template suites |
| Visual | The states of the picture requirement | `templates-state-shots.swift` |
| Performance | Stored budget | `PerformanceBudgetTests` |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|------------|------|--------|-------------------|
| Phase `001-shared-page-parts` | Internal | Planned | Page bar and panel parts are built twice |
| Approved drawing `templates` | Internal | Approved | None |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: A template is saved with changed bytes outside an edited block, or a present template test fails
- **Procedure**: Revert the commits of this phase. Stored templates keep the same format, so nothing needs to be moved back
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup --> Implementation --> Verification
```

| Phase | Depends On | Blocks |
|-------|------------|--------|
| Setup | Phase `001-shared-page-parts` | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Close |
<!-- /ANCHOR:phase-deps -->

---
