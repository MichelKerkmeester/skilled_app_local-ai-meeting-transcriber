---
title: "Implementation Plan: The menu over selected text, and text colours"
description: "The plan for notes-bubble-and-colours: what changes, in which order, and how it is proved."
trigger_phrases:
  - "notes-bubble-and-colours plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: The menu over selected text, and text colours

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later, AppKit where the present parts use it |
| **Framework** | The design system of the app |
| **Storage** | None changed; no user data touched |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` and the order filter |

### Overview
Setup checks bubble, colour code and the narrow note page scroll, and writes failing tests. Implementation repairs the bubble, adds the colour part and every reader, makes the narrow note scroll as one page, and scans for stored marks anywhere in the app. Verification runs suites, pictures and docs.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] The lane worktree is based on `join-1225` and the earlier orders it needs are merged
- [ ] The order and its files are read and the failing tests are written

### Definition of Done
- [ ] All acceptance criteria met
- [ ] The order suites print `issues 0` and `verify_item.py notes` prints PASS
- [ ] Pictures at 100 and 150 percent are drawn and looked at
- [ ] `validate.sh --strict --quiet` prints `RESULT: PASSED`
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
One bubble part, one colour list, one span model

### Key Components
- **Selection bubble**: one row with the shared pointer and tooltip modifiers; Ask and its free question stay; colour button after link.
- **Shared colour list**: Default, Gray and present colours used by bubble menu, block handle, slash menu and Actions panel.
- **`NotesTextColor`**: one new Gray case using the secondary text token; stored as `<span data-color="name">`.
- **Readers**: rich/PDF/HTML show colour; plain marks, search, chat, summaries, CLI and previews use `NotesInlineParser` plain words or `MeetingPreviewText`.
- **Narrow note page**: `meeting-detail-view.swift` uses `scrollsAsWhole(for:...)` and the `pageIsNarrow` VStack so the whole note comes first and Details follows; covers opening, heading scroll, typing at end, suggestion card and proof pane.
- **Stored Markdown marks**: whole-app scan for visible `**`, `__`, backticks and leading `#` outside code blocks and source editors, repaired through `NotesInlineParser` plain words or `MeetingPreviewText`; the finder checks the same rule.

### Data Flow
Colour applies a span over the selected range across blocks; undo groups one change. Readers parse the stored text once through one helper. Default reason text derives from block attributes.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| | `notes-toolbar.swift` | Two-row bubble without pointer | one row, pointer, tooltip, colour button | bubble tests and pictures |
| | `notes-block-editor.swift` | Block colour only, gray rules hidden | text colour spans, undo step, default reason | colour and undo tests |
| | `action-panel.swift` | Block colorSection | shares one colour list with menus | menu tests |
| | `meeting-detail-view.swift` | Narrow note scrolls in its top half beside Details | whole page scrolls as one page with Details after the whole note | narrow page tests and pictures |
| | Export, clipboard, search, chat, summary, CLI | May print tags or drop colour | colour in rich outputs, plain words in others | reader tests |
| | Whole app labels and menus | May print stored Markdown marks | plain words through one parser; finder flags marks outside code blocks and source editors | one test per place and finder check |
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Follow the ordered tasks in `tasks.md`. It owns the Setup, Implementation and Verification phase checkboxes and task state. Setup checks bubble, colour code and the narrow note page scroll, and writes failing tests. Implementation repairs the bubble, adds the colour part and every reader, makes the narrow note scroll as one page, and scans for stored marks anywhere in the app. Verification runs suites, pictures and docs.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| | Unit | Bubble row, pointer, tooltip; colour half word, across blocks, bold and link; undo; default reason; older version; readers; narrow note whole page scroll cases; stored Markdown marks | Swift Testing suites with `Notes|Bubble|Markdown|Export|Clipboard|Chat|DesignSystem|Convention` |
| | Visual | Bubble, colour menu, note with all colours, block menu at 100 and 150 percent and page edge; narrow note `04-notes-narrow`, `04w-notes-narrow-740`, `05a-notes-150` | pictures in `live/notes/round-1` and named pictures |
| | Contrast | 4.5 to 1 on the note background | colour contrast test |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| | `001-menus-pointer-tooltip` | Internal | Runs first | Shared pointer and tooltip |
| | Earlier notes edits on join-1225 | Internal | Joined | Merge first, keep the outline and textRow work |
| | Shared build slot | External | One line at low priority | Builds wait |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a reader loses text or shows a tag, undo takes more than one step, save round trip differs, or a colour fails contrast.
- **Procedure**: revert the commits of the colour or bubble change; spans are stored as text, so old notes stay readable.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► bubble and pointer ──► colour part and readers ──► narrow note and whole-app Markdown scan ──► Verification
```
| Phase | Depends On | Blocks |
|---|---|---|
| Setup | 001 merged | Implementation |
| Bubble | Setup | Colour work |
| Colour and readers | Bubble | Narrow note and Markdown scan |
| Narrow note and Markdown scan | Colour | Verification |
| Verification | All | Close |
<!-- /ANCHOR:phase-deps -->

---
