---
title: "Feature Specification: The menu over selected text, and text colours"
description: "The notes selection bubble becomes one row with pointer and tooltip, a text colour part colours part of a sentence and reaches every reader, a narrow note scrolls as one page, and stored Markdown marks shown to a person are found anywhere in the app."
trigger_phrases:
  - "notes bubble and colours"
  - "notes text colours"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/149-ui-quality-loop/005-notes-bubble-and-colours"
    last_updated_at: "2026-12-28T12:30:00Z"
    last_updated_by: "layout-specs"
    recent_action: "Authored the child packet from the approved plan and the lane order of 28 December"
    next_safe_action: "The main session records the order in the parent loop"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-specs-149-005"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: The menu over selected text, and text colours

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, operator feedback of 2026-12-28 |
| **Status** | In Progress |
| **Created** | 2026-12-28 |
| **Branch** | `join-1225` |
| **Parent Spec** | ../spec.md |
| **Phase** | 5 of 10 |
| **Predecessor** | 004-whole-rows |
| **Successor** | 006-finder |
| **Handoff Criteria** | The selection bubble is one row with pointer and tooltip, text colours work in every reader, a narrow note scrolls as one page, and stored Markdown marks shown to a person are repaired everywhere |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

**Scope Boundary**: The notes selection bubble, its menus and block actions, text colour storage, every reader of notes text, the narrow note page scroll of `meeting-detail-view.swift` and the whole-app scan for stored Markdown marks shown to a person.

**Dependencies**:
- after `001-menus-pointer-tooltip` for the shared pointer and tooltip modifiers; merge it first

**Deliverables**:
- One-row bubble with pointer and tooltip; four actions gone from it and handled where they stand
- Text colour button, menu, shared colour list and new Gray case
- All readers keep colours or plain words
- Narrow note page scrolls as one page with Details after the whole note
- Whole-app stored Markdown-mark scan, including the finder check, tests, pictures and docs
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The owner, with a picture of the bubble: "also no pointer cursor on hover of any of these items. Remove improve writing, proofread, shorten, make action item from that menu". On colours: "and add rich text color options as i see somethings are gray but dont see how or why". On 28 December the owner also wrote, with two pictures: "you see markdown symbols for bold text" and "also a lot of gray text in there".

### Problem Statement
The bubble has a second row that doubles its width, its items show no hand and no tooltip, and four actions sit in it. Text colours exist only for a whole block through an obscure handle menu; a part of a sentence cannot be coloured, Gray is not offered, and the reasons for gray are invisible. In a narrow window on a finished meeting the note takes only the top half of the page and scrolls by itself with Details in the other half, and stored Markdown marks show to a person in places beyond the fixed note heading list.

### Purpose
Selecting text shows one compact bubble whose items have the hand and a named tooltip, a colour button colours exactly the selection in every reader with a visible reason where default stays gray, the note in a narrow window scrolls as one page with Details after it, and stored Markdown marks are repaired anywhere they appear to a person.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

```text
$ grep -n "NotesTextColor\|colorSection" app/native/sources/native-app/notes-block-editor.swift app/native/sources/native-app/design-system/organisms/action-panel.swift | head -4
app/native/sources/native-app/notes-block-editor.swift:1467:        let color = NotesTextColor(rawValue: colorName) ?? .amber
app/native/sources/native-app/notes-block-editor.swift:1987:    func setColor(blockID: UUID, color: NotesTextColor?) { perform(.color(blockID, color)) }
app/native/sources/native-app/design-system/organisms/action-panel.swift:1938:    static func colorSection(colors: [NotesTextColor] = NotesTextColor.allCases,
```
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- **A. Selection bubble:** the second row goes with its divider, so the bubble is one row and as wide as its content. Ask stays, also its own free question on the selection. Every item of the bubble, its Text menu and Dots menu gets the hand by the shared pointer modifier and a tooltip with its name and shortcut.
- First look where Improve writing, Proofread, Shorten and Make action item stand besides this bubble (dots menu, slash menu, Command-K, a shortcut, the block row menu). They leave the bubble with its menus only; what stands elsewhere stays. If one of the four is then reachable nowhere, name it clearly in the report and remove code nobody can reach.
- The place of the bubble over the text follows its new height. Pictures of the bubble at 100 and 150 percent, also at the page edge.
- **B. Text colours:** know what exists: notes store a colour as `<span data-color="name">`, `NotesTextColor` holds the colours, and `colorSection` of the block handle colours a whole block. Gray text comes from fixed rules in `NotesBlockEditor.blockAttributes`: quotes, callouts, code, finished tasks, blocks the editor cannot read, source times, and softer inks for paragraphs and rows.
- A colour button in the bubble right after the link button: a letter A over a small bar in the colour of the selection. It opens our own menu with "Default", "Gray" and the present colours, each with its name and a small sample, a check mark at the present one. It colours exactly the selected text, over several blocks too, keeps bold, links and the rest; "Default" takes the colour away; Undo in one step.
- The same section stands in the block handle menu, slash menu and Actions panel from one shared list. Gray is new: use the secondary text token, one new case in `NotesTextColor`, and an older app version does not lose the text.
- Why something is gray must be visible: "Default" in the menu says it when the block has its own gray by kind, for example "Default, gray in a quote". Choosing a colour wins over the gray of a quote, callout or finished task. Check whether normal paragraphs are too gray beside headings, name the ink values in the report, change nothing about them.
- Every reader of notes keeps the text whole: copy as rich text and as plain text, PDF, HTML, Word, Markdown export, search, chat, summaries, CLI and list previews. Rich text, PDF and HTML show the colour; the others show the plain words and never the tag. A new summary by AI does not lose colours without the present question about replacing notes.
- Readable: every colour reaches 4.5 to 1 on the note background; names, not only colours, for VoiceOver.
- **C. The note in a narrow window:** on a finished meeting in a narrow window, or at 150 percent in a window of 1225 points, the note takes only the top half of the page and scrolls there by itself, with Details under it in the other half (`meeting-detail-view.swift`: `scrollsAsWhole(for:...)` and the VStack for `pageIsNarrow`). "In this note" then lists six headings while three show. There the page has to scroll as a whole: the whole note first, Details after it. The function for that exists and is only used in some cases. Check opening, scrolling to a heading, typing at the end, a suggestion card and the proof pane. Pictures: `04-notes-narrow`, `04w-notes-narrow-740`, `05a-notes-150`.
- **Stored Markdown marks shown to a person, anywhere in the app:** look through the whole app for the same fault: a title, list, menu, tooltip, notification, search row, export name or VoiceOver label that prints stored Markdown marks; report each place; repair it through `NotesInlineParser` plain words or `MeetingPreviewText` with one test per place. The finder also checks this: no visible text with `**`, `__`, backticks or leading `#` outside a code block or a source editor.
- **Already done, keep:** the list "In this note" shows plain heading words, reaches headings of every level, note text is `textRow`, small headings are 14 points and never gray. Keep this work when the part C page scroll and the stored mark search land.
- **Proof and docs:** tests that fail on present code: colour on half a word, over two blocks, inside bold and a link, remove, undo, save and read back byte for byte, each reader of the reader list, and the narrow note page scroll. Draw the bubble, colour menu, note with all colours and block menu at 100 and 150 percent into `live/notes/round-1` and look at each, and draw `04-notes-narrow`, `04w-notes-narrow-740` and `05a-notes-150`. Component pages, feature catalog, playbook, `app/changelog/v0.1.1.0.md` short lines. Suites `Notes|Bubble|Markdown|Export|Clipboard|Chat|DesignSystem|Convention`. Report first the actions nobody can reach any more.

### Out of Scope
- Changing normal paragraph inks; only their values are named in the report.
- Undoing or redoing the already-done outline, textRow and 14 point small headings.
- New colours beyond Default, Gray and present colours; no new palette colour.
- Changing what the four removed bubble actions do where they still stand.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| | `app/native/sources/native-app/design-system/organisms/notes-toolbar.swift` | Modify | One-row selection bubble, colour button and menus |
| | `app/native/sources/native-app/notes-block-editor.swift` | Modify | Text colour spans, undo step, default reason, plain words for marks |
| | `app/native/sources/native-app/design-system/organisms/action-panel.swift` | Modify | Shared colour list in block handle, slash menu and Actions |
| | `app/native/sources/native-app/notes-block-page.swift` | Modify | Colour model and older-version safety |
| | `app/native/sources/native-app/meeting-detail-view.swift` | Modify | Narrow note and Details page scroll through `scrollsAsWhole(for:...)` and `pageIsNarrow` |
| | `app/native/sources/native-app/` export, clipboard, search, chat, summary, CLI readers | Modify | Rich colour where named, plain words elsewhere |
| | `app/native/tests/transcriber-tests/` | Modify | Colour, undo, reader, Markdown-mark and bubble tests |
| | `app/design-system/`, `app/feature-catalog/`, `app/manual-testing-playbook/`, `app/changelog/v0.1.1.0.md` | Modify | Component pages, catalog, playbook, changelog |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/design-system/organisms/notes-toolbar.swift
app/native/sources/native-app/notes-block-editor.swift
app/native/sources/native-app/design-system/organisms/action-panel.swift
app/native/sources/native-app/notes-block-page.swift
app/native/sources/native-app/meeting-detail-view.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | The second row and its divider leave the selection bubble, so it is one row as wide as its content; Ask stays, also its own free question. Every item of the bubble, Text menu and Dots menu gets the shared pointer hand and a tooltip with its name and shortcut. |
| REQ-002 | Improve writing, Proofread, Shorten and Make action item leave the bubble and its menus; their places elsewhere are checked and kept where they stand; an action no longer reachable anywhere is named in the report first and its dead code removed. |
| REQ-003 | The bubble over the text follows its new height and works at the page edge; pictures at 100 and 150 percent are drawn and looked at. |
| REQ-004 | A colour button right after the link button (letter A over a bar in the selection colour) opens our menu with Default, Gray and present colours, each named with a sample and a check at the present one. It colours exactly the selected text over several blocks, keeps bold and links, Default removes the colour and Undo is one step. |
| REQ-005 | The same colour list stands in the block handle menu, slash menu and Actions panel from one shared list. Gray uses the secondary text token, one new case in `NotesTextColor`, and an older app version does not lose the text. |
| REQ-006 | Why a block is gray is visible: Default says it when the block has its own gray by kind (for example Default, gray in a quote); a chosen colour wins over the gray of a quote, callout or finished task. Normal paragraph inks are checked and named in the report without change. |
| REQ-007 | Every reader keeps the text whole: rich copy, plain copy, PDF, HTML, Word, Markdown export, search, chat, summaries, CLI and list previews. Rich text, PDF and HTML show the colour; the others show plain words and never the tag. A new AI summary does not lose colours without the present question about replacing notes. |
| REQ-008 | Every colour reaches 4.5 to 1 on the note background and VoiceOver reads names, not only colours. |
| REQ-009 | Already done stands: In this note shows plain heading words at every level, note text is `textRow`, small headings are 14 points and never gray. A whole-app scan finds every title, list, menu, tooltip, notification, search row, export name and VoiceOver label that prints stored Markdown marks; each is reported and repaired through `NotesInlineParser` plain words or `MeetingPreviewText` with one test per place. The finder checks too that no visible text has `**`, `__`, backticks or leading `#` outside a code block or a source editor. |
| REQ-014 | The note in a narrow window on a finished meeting, and at 150 percent in a window of 1225 points, scrolls as one page: the whole note first, Details after it, through `scrollsAsWhole(for:...)` and the `pageIsNarrow` VStack. Opening, scrolling to a heading, typing at the end, a suggestion card and the proof pane are checked, with pictures `04-notes-narrow`, `04w-notes-narrow-740` and `05a-notes-150`. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-010 | Tests that fail on present code cover colour on half a word, over two blocks, inside bold and a link, remove, undo, save and read back byte for byte, and each reader of the list. |
| REQ-011 | Pictures of the bubble, colour menu, a note with all colours and the block menu at 100 and 150 percent stand in `live/notes/round-1` and are looked at. |
| REQ-012 | Component pages, feature catalog, playbook and `app/changelog/v0.1.1.0.md` in short lines follow; the report opens with actions nobody can reach any more. |
| REQ-013 | The suites `Notes|Bubble|Markdown|Export|Clipboard|Chat|DesignSystem|Convention` print `issues 0`. |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: The selection bubble is one row with pointer hand and named tooltip on every item; the four actions are gone from it and the report says where they stand.
- **SC-002**: A colour applies to half a word, across two blocks and inside bold and a link; Default removes it; Undo is one step; save and read back byte for byte.
- **SC-003**: Every reader shows colour or plain words, with no Markdown or span tag in plain outputs; every colour reaches 4.5 to 1 and VoiceOver names it.
- **SC-004**: `verify_item.py notes` prints PASS, suites print `issues 0`, pictures are read and docs check.
- **SC-005**: On a finished meeting in a narrow window and at 150 percent in 1225 points, the whole note scrolls first with Details after it, and the three named pictures are looked at.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Dependency | Pointer and tooltip parts of 001 | No pointer on bubble items | Merge `001-menus-pointer-tooltip` first |
| Dependency | Many readers of notes text | A missed reader leaks the tag or loses colour | One test per reader in the list |
| Risk | Undo with colours becomes several steps | Medium | One undo group per colour change; test it |
| Risk | Older app versions lose coloured text | Medium | One new case in `NotesTextColor` and a round-trip test with an older reader |
| Risk | A colour fails contrast | Medium | Test 4.5 to 1 on the note background |
| Risk | Narrow note still scrolls in its own top half | High | Test opening, heading scroll, typing at end, suggestion card and proof pane with the whole page scroll and Details after the whole note |
| Risk | Stored Markdown marks remain in a label or menu elsewhere | Medium | Whole-app scan plus finder check for `**`, `__`, backticks and leading `#` outside code blocks and source editors |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
- **NFR-P01**: The bubble measures its new height and the colour menu opens without rebuilding the note.
- **NFR-P02**: The plain-word conversion of stored marks runs once per text; scroll speed stays inside limits.

### Security
- **NFR-S01**: Plain-text outputs never include a span tag or Markdown mark; rich outputs only carry the colour.
- **NFR-S02**: Tests use invented notes only.

### Reliability
- **NFR-R01**: Save and read back is byte for byte for coloured text.
- **NFR-R02**: A new summary by AI does not lose colours without the present question about replacing notes.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- Empty input: Default on text with no colour does nothing and stays one undo step.
- Maximum input: colour over several blocks and a very long note exports through every reader without losing text or colour; a narrow window at 150 percent in 1225 points scrolls the whole page.
- Failure path: a colour menu at the page edge stays inside; VoiceOver naming stays readable; an older app version reads coloured text without loss; a stored Markdown mark in a title, list, menu, tooltip, notification, search row, export name or VoiceOver label is repaired through plain words.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 18/25 | Bubble, colour storage, menus and many readers |
| Risk | 14/25 | Rich text across exports and older versions |
| Research | 7/20 | Existing colorSection and NotesBlockEditor rules known |
| **Total** | **39/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- **Not decided:** which of the four removed bubble actions stand elsewhere and which become unreachable; the report names every one first, and unreachable code is removed.
- **Not decided:** whether normal paragraph gray beside headings is too gray; its ink values are named in the report and nothing changes.
- **Not decided:** the exact names shown in VoiceOver for colours come with the component page.
<!-- /ANCHOR:questions -->

---
