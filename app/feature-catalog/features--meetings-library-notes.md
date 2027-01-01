---
title: "Skilled Transcriber app: Meetings library, notes"
description: "Feature catalog for the meetings library category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "meeting notes editing"
  - "edit meeting notes"
  - "meeting notes markdown"
  - "manual notes"
  - "rich text notes editor"
  - "markdown notes editor"
  - "notes block editor"
  - "notes toolbar"
  - "block handle"
---

# Skilled Transcriber app: Meetings library, notes

[All features](feature-catalog.md) · [Meeting notes editing](#meeting-notes-editing) · [Rich text notes editor](#rich-text-notes-editor)

---

## Meeting notes editing

Read and change a meeting's notes on the meeting detail view. The notes render the meeting's full Markdown, headings, nested lists, checkboxes, tables, code, rules and inline formatting, and edits save to the meeting. Clicking any block places the caret with no edit mode, and every change autosaves locally with a saved status.

### How it works

#### The page and its parts

- On the approved meeting page, `MeetingDetailView.documentReader` hosts the always-editable `NotesBlockEditor`.
- `MeetingNotesView` stays for read-only previews and imports, including Granola's original manual notes.
- Markdown round-trips losslessly, and edits save to the meeting.
- Hover and focus show block handles, a floating Notes toolbar over a selection, a selection bubble and page actions.
- `MeetingNotesStructure` parses decision source times, action item owner and due metadata and chapter markers from stored notes, read-only.
- Each decision draws as a `TranscriberDecisionRow` with its number, text and a trailing `TranscriberTimeLink` seek pill.
- Each action item draws as a `TranscriberActionItemRow` with a checkbox, a fixed 110 point owner chip and a 68 point due column.
- The Action items heading shows the completion count and meter.
- A source-time marker line feeds the context rail Chapters section and stays out of the prose.
- A search target highlights matching text through the shared `TranscriberSearchHighlightLogic`, while a citation keeps its own block tint.

#### The shared parser

- `MeetingNotesView` draws read-only blocks of the shared parser `TranscriberMarkdownBlock.parseLocated` in the design system, for Meetings list previews and imported manual notes.
- `NotesBlockEditor` uses the same document model for the editable meeting page, and Chat answers use the same parser.
- The parser walks the lines once and gives each block the source lines it came from.

#### Headings and rules

- Headings come in all six levels, "#" to "######", and a line underlined by "===" or "---". Each level is a step of its own, built from sizes and inks the theme already has (`MeetingNotesHeadingScale`).
- On a page they run 16, 14 and 13 point semibold in the primary ink, then 13 and 12 point semibold and 12 point medium in the secondary ink.
- In the reading type no heading drops below the 16 point body.
- The 24 and 18 point titles lead, then 16 point semibold in the primary ink, then, as on a page, 16 and 14 point semibold and 14 point medium in the secondary ink.
- The fourth level reads apart from the third by ink, and no heading matches the body in both size and ink. Chat answers take the reading scale and its inks.
- A rule is three or more "-", "*" or "_" alone on a line. A "---" under a line of text underlines a heading instead, and "- - -" is a rule, not a list.

#### Lists

- Bullets sit under "-", "*" and "+", each with "[ ]", "[x]" or "[X]" as a checkbox, and numbered items under "1." or "1)".
- Inside a list a marker alone, such as "- " or "1.", is an empty item and the list keeps going. Outside a list it stays text.
- A checkbox is drawn under those three bullet markers only, so "1. [ ] call" keeps its brackets as text.
- Indentation of two or four spaces nests a list. Ordered and unordered mix, a nested bullet draws a ring in the notes and in Chat alike, and a numbered list counts on from its first number.
- A block indented under an item after a blank line, such as the item's second paragraph, its code, a quote or a heading, belongs to the item.
- It starts at the item's text column and the list keeps one list margin around it, so a loose list reads as one list.
- Off the page edge and in Chat the blank line before such a block takes no room, so the block sits as close to its item as two items sit.
- When the next item follows straight after, the block keeps a blank line's room below it, so the loose item ends before the next one starts.
- Every number of a list sits in a column as wide as the list's widest number, with digits of one width, so the text of item 10 starts where the text of item 9 does.
- A block a numbered item holds starts there too.
- A backslash that ends an item is kept as text. A list deeper than four levels draws at the fourth level's indent, so a narrow pane keeps room for the text.
- In the list pane a number's text starts where a bullet's text does.
- After a blank line, a list of the other kind, such as numbered steps after a checklist, takes a list's margin above it, so the two lists read apart.

#### Code

- Fenced code sits under three or more backticks or tildes, with an optional language.
- Its lines stay verbatim in the theme's monospaced font, which follows the zoom in notes and in Chat alike, and are never read as markdown.
- A long line scrolls sideways inside the box. In the compact Meetings preview pane a long code line wraps inside its box instead. Other surfaces keep the sideways scroll.

#### Tables

- GitHub tables have a header row, a delimiter row whose colons set each column's alignment, and body rows padded or cut to the header.
- An escaped pipe and a pipe inside a code span stay in their cell. Cells keep inline markdown, and a `<br>` breaks the line inside its cell, as it does in a paragraph outside code.
- Chat hands the parser the answer as written, so a `<br>` reaches the table.
- Chat's link and tag policy runs on each run of inline text, never on code. Fenced code and inline code spans keep their angle brackets and link-like text.
- A long cell's text wraps at 280 points (180 in the list pane), past the cell padding.
- When the columns are too wide together and one column of long text can give up the room alone, the other columns keep their width.
- When more columns have to narrow, each gives up room in proportion to how far it can, so a short header wraps before the long text runs one word to a line.
- No column narrows below its widest word as drawn, so a word never breaks in two, and on a page none narrows below 72 points either.
- In the list pane the widest word alone sets the floor and cells keep 8 points of padding, so a four column table of short words fits the pane's 294 point text width.
- A table that does not fit even then scrolls sideways with every column at its floor, so it overflows as little as its words allow.
- A table indented under a list item is a table of its own, and the list goes on after it.
- A table runs to a blank line or the start of another block, as GFM has it, so a body line with no pipe is a row of one cell.
- Chat table cells take the answer's own font, so a table reads at the size of the text around it.

#### Quotes and line breaks

- Quotes hold any other block: text, a list, a checkbox, a heading, code or a nested quote, with a bar for each quote level.
- A list item inside a quote takes the quote's gray ink, so one quote reads in one ink off the page edge and in Chat too.
- A trailing backslash or two trailing spaces make a line break that does not show.

#### Boxes and inline text

- Code blocks and tables sit on the raised surface with the list hairline as their edge and an 8 point corner.
- A box too wide for the pane scrolls sideways on the page, in Chat and for every table, with no scroll bar, so its padding stays the same with any scroller setting.
- A fade at its right edge shows there is more.
- Code in the list preview wraps instead. Its surface and edge stay put while the content moves, so the rounded edge stays whole.
- Chat answers draw the same boxes through the same `TranscriberMarkdownBox` and `TranscriberMarkdownTableLayout`.
- A line break in the source stays a line break, so each line of text is its own row, as typed.
- `MarkdownInlineParser` renders bold, italic, both together, strikethrough, inline code, links and bare addresses inside a block.
- A link reads in the accent text, Mist, with an underline on every surface the notes sit on, set on the notes view itself so a parent's tint cannot leak in.
- Off the page edge, a blank line beside a rule, code or a table adds no height, so every box keeps the same margin.
- `MeetingNotesDocument` keeps the parsed blocks of the last few documents, so a view update that leaves the notes alone does not parse them again.
- A 2,011 line summary of headings, nested and loose lists, tables, code, quotes and rules parses in about 2 milliseconds.
- That is the median of 50 runs of the parser built with `-O`, timed with `ContinuousClock`, with the fastest run at 1.7.
- Ten times the lines took about ten times as long, about 20 milliseconds. Reading the loose items and number columns of its lists (`TranscriberMarkdownListLayout`) takes about 0.1 milliseconds more, once per document.

#### Which notes show

- `notesContent` on the meeting detail view chooses the text.
- Note-only meetings and imported manual notes show `manualNotes`. Granola imports show `formattedNotes`.
- A meeting without structured notes shows its transcript under a title heading, and other meetings show `formattedNotes`.
- `notesState` reads the transcript fallback by its whole text, so notes that start with its heading and were edited count as notes, also when a single line was corrected or removed.
- Only below the opening line of a recovery, which the page never shows, does an older copy of the transcript count as the fallback.

#### Editing and saving

- Note-only, recording, processing and failed meetings show the always-editable notes block editor bound to the manual notes.
- The editor stays for the visit once it was edited, also with empty notes.
- A page opens with `typedManualNotes`, which is ahead of the loaded row while a write still waits.
- **Mark this moment** (Command-Shift-M) puts the time on a line below the notes as one undo step, and an editor that opens for the mark takes the keyboard.
- An edit calls `cacheMeetingManualNotes`, which writes at most every 0.75 seconds.
- The end of the processing and `shutdown` write what still waits first.
- A stop, the end of the processing and a resume each draw another editor, and `NotesEditorHandle` lets it go on with the same text, caret and keyboard.
- A meeting that finishes while someone types there, in the window in use, opens on **My notes**.
- A quiet "Saving" label shows in the notes area until the local store reads the text back.
- A highlighted citation range keeps its own role apart from the shared search highlight and the neutral selection plate.

#### The grip

- The notes block grip shows an open hand on hover and a closed hand throughout its own drag, through `TranscriberDragHandCursorModifier` and `DragHandCursorOwner`.
- Release, cancellation, a hidden handle, a vanished view and a window without the keyboard restore the arrow.
- The plus keeps the arrow, and hover stays inside the cursor modifier rather than redrawing the notes page.

#### Page actions and regenerate

- A finished meeting shows Template and Regenerate beside the Notes and Transcript tabs, and Copy notes in the header action bar.
- The Command-K panel lists all three. Shift-Command-C copies the notes, "Change template" (Command-T) picks a template, and "Regenerate summary" (Command-R, "Apply template" after a choice) rewrites the notes with it through `beginSummary`.
- The action is disabled while a summary runs, while notes or transcript are being edited, and when the chosen summary provider cannot be used. Its help text names the provider.
- An edit that waits for its save is stored at the click and again before the summary is written, through `flushWaitingNotesSave`.
- Right before the write, `MeetingRegenerateUndo` in the app state takes the notes the store holds, so what was typed meanwhile is in it. A re-transcription and a resumed recording do the same.
- Until the app quits, "Restore previous notes" in the panel writes them back through `updateMeetingNotes` and holds the notes that made place.
- Every edited version stays. A summary nobody touched pushes none of them out, and choosing it again walks through them.
- It shows for an import too, whose Regenerate stands beside the tabs. It hides when the notes did not change or were blank.

#### The AI notes / My notes switch

- When a finished meeting has typed notes, `showsNotesSwitch` shows an "AI notes / My notes" switch above the notes.
- It is there without AI notes too, and stays when the notes in view were just emptied. `editorNotes` keeps them empty instead of showing the other notes or the transcript.
- `editorSource` saves an edit to the notes the editor shows, read from the present record, so an import that just got its first summary keeps its own notes.
- **My notes** shows `manualNotes`, and Copy, the notes block editor and **Export notes** follow whichever notes are showing, because `showsMyNotes` threads through `notesContent`, `notesSource`, `notesCopyContent` and `notesExportOverride`.
- The automatic export after a meeting does not read this view state and keeps writing the AI notes.
- A chat source in the typed notes and a search hit that stands only there open the page on **My notes**, through `opensOwnNotes` and `MeetingSearchTarget.locate`.
- An import has no switch, so the section with its own notes unfolds.

#### Checkbox clicks

- A click on a checkbox square in a finished meeting's notes ticks or unticks that line and saves it.
- `onToggleCheckbox` hands the first source line of the clicked item to `MeetingNotesCheckbox.toggled`, which flips that one marker of the stored text, under "-", "*" or "+", and leaves every other line as it was.
- The view saves the result through the notes source it is showing.
- Only the square takes the click, so a drag across the words still selects text.
- The squares answer clicks while no citation narrows the view, the notes are not being edited and the meeting is no longer being captured.
- The saved line reads as a ticked box in the notes and in the PDF and HTML export.

### Limits

- A checkbox inside a quote is drawn but takes no click, because the quote is cited text.
- Lines with pipes and no delimiter row stay text, and a line of pipes alone over `---` is no heading.
- An image renders as its alt text, with no picture loaded.
- A fence that never closes runs to the end.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meeting-notes-view.swift` | Code | line 8: MeetingNotesView draws read-only list previews and imported manual notes |
| `native/sources/native-app/notes-block-editor.swift` | Code | line 3476: NotesBlockEditor draws and edits the blocks on the approved meeting page |
| `native/sources/native-app/meeting-detail-view.swift` | Code | `MeetingDetailView.documentReader` hosts NotesBlockEditor and the read-only Granola import |
| `native/sources/native-app/design-system/molecules/decision-row.swift` | Code | line 11: TranscriberDecisionRow draws a numbered decision with its time link |
| `native/sources/native-app/design-system/molecules/action-item-row.swift` | Code | line 135: TranscriberActionItemRow draws an action item with owner and due columns |
| `native/sources/native-app/design-system/atoms/time-link.swift` | Code | line 40: TranscriberTimeLink draws the note source-time pill |
| `native/sources/native-app/meeting-page-models.swift` | Code | line 311: MeetingNotesStructure parses decisions, action items and chapter markers |
| `native/sources/native-app/design-system/organisms/markdown-block.swift` | Code | line 12: TranscriberMarkdownBlock parses the blocks for the notes and for Chat answers |
| `native/sources/native-app/design-system/organisms/markdown-layout.swift` | Code | `TranscriberMarkdownBox`, `TranscriberMarkdownTableLayout` and `TranscriberMarkdownQuoteBars` lay out code, tables and quotes for the notes and for Chat answers |
| `native/sources/native-app/design-system/molecules/block-handle.swift` | Code | line 27: TranscriberBlockHandle draws the insert and grip controls and line 115 applies the shared drag pointer to the grip alone |
| `native/sources/native-app/design-system/atoms/drag-hand-cursor.swift` | Code | line 31: DragHandCursorOwner owns pointer cleanup, and line 211: TranscriberDragHandCursorModifier tracks the grip without taking hits |
| `native/sources/native-app/markdown-inline-parser.swift` | Code | Parses inline bold, italic, strikethrough, code, links and image alt text |
| `native/sources/native-app/controller.swift` | Code | `updateMeetingNotes` and `updateMeetingManualNotes` persist edits |
| `native/tests/transcriber-tests/meeting-notes-inline-markdown-tests.swift` | Test | Checks inline Markdown, block markers and whitespace |
| `native/tests/transcriber-tests/meeting-notes-markdown-block-tests.swift` | Test | Checks every block of the shared parser, its edge cases, quotes that hold other blocks, a table under a list item, blocks a loose list item holds, the blank lines a loose item drops off the page edge, the number column of a list, empty items, a table row with no pipe, the table column widths, the widest drawn word of a column, a four column table that fits the list pane, the six heading steps, the blank lines beside boxes, the Chat link and tag policy sparing code, empty notes, the source lines of each block and a 2,000 line summary |
| `native/tests/transcriber-tests/meeting-notes-switch-tests.swift` | Test | Checks when the My notes switch is offered, that content, copy, export and save follow it and that emptied notes stay empty |
| `native/tests/transcriber-tests/meeting-notes-page-tests.swift` | Test | Checks the notes a live meeting opens with after Back, that cleared notes keep the editor and its undo, that the last keys before the end of the processing, a quit and a regenerate are stored and that Add to notes keeps the AI notes |
| `native/tests/transcriber-tests/meeting-regenerate-undo-tests.swift` | Test | Checks which meeting and which notes Restore previous notes puts back |
| `native/tests/transcriber-tests/meeting-notes-checkbox-tests.swift` | Test | Checks the tick and the untick of a notes line under each bullet marker, the indentation and line ending it keeps, the lines it leaves alone, the page rhythm of every block, the gap between two lists and the link underline |
| `native/tests/transcriber-tests/meeting-page-tests.swift` | Test | Checks the reading surface, decision rows, action item rows, owner and due metadata and shared highlight |
| `native/tests/transcriber-tests/drag-hand-cursor-tests.swift` | Test | Checks the notes grip integration, pointer cleanup and that the plus keeps the arrow |

Origin: fork-changed (meeting-notes-toolbar)

### Related

- [Rich text notes editor](#rich-text-notes-editor) - Formats notes with Markdown commands
- [Meeting detail view](features--meetings-library-meeting-detail.md#meeting-detail-view) - Shows notes, transcript and media for one meeting

---

## Rich text notes editor

Edit a meeting's notes in the meeting detail view with formatting commands. The editor shows Markdown as styled text and applies heading, bold, bullet and checkbox commands.

### How it works

#### The editor engine

- The earlier mode-based rich text editor and its `Edit notes` edit mode are retired. The notes surface is the always-editable notes block editor with a floating formatting bar over a selection, block handles, divider blocks and action panel menus.
- It is built on one TextKit 2 text view (`NSTextStorage` via `NSTextContentStorage` with `NSTextLayoutManager`) and the pure `NotesBlockPage`.
- `NotesBlockPage` holds the `NotesBlockDocument`, the text on the page and the place of each block in it.
- Every typed edit and every command goes through that page, and the view only draws it.
- Clicking any block places the caret, typing autosaves locally, and the page header bar reads `Saved on this Mac` after the local store reads back.
- No fixed toolbar is drawn.

#### The floating bar

- A bar floats just above a text selection, or below it near the top edge, and only while text is selected.
- In a column that holds it whole it is `TranscriberSelectionBubble`, one row as wide as its parts: the block type, the marks, the color button, the lists, `More formatting` and Ask.
- A narrower column takes the one row of `TranscriberNotesToolbar` with `NotesToolbarModel.groups` in the same order.
- With too little room it moves the list commands, the marks and the color button into `More formatting`, one step at a time, so the bar never leaves its column.
- `More formatting` also holds To-do, Quote, Callout, Divider and Insert timestamp.
- Every control shows the hand and a tooltip with its name and key.

#### Color

- The color button opens one list, which the block menu, the slash menu beside a block with words and the Actions panel share: Default, Gray, Amber, Coral, Green, Blue and Violet.
- A choice colors exactly the selected text, over several blocks too, keeps every other mark and is one undo step.
- Default takes the color away, and says where a quote, a callout or a finished task is gray already.
- Notes store a color as `<span data-color="name">`.
- Rich copy, PDF and HTML draw it, and Markdown export, plain copy, search, chat, summaries, the command line and list previews read the plain words.

#### Dividers

- A line of three or more `*`, `-` or `_` characters becomes a divider block that keeps its raw characters, so Copy notes and every copy or export write them back unchanged.
- This holds for typed, pasted and loaded lines, also directly under a line of text, where a dash run is never read as a heading underline.
- A divider line inside a paste, or a line break beside a divider, splits the block at that line in one undo step.
- Rich text from the rendered editor gives each divider as an empty line. It never gives the marks.
- Plain copy keeps the marks as written, so a paste back restores the notes byte for byte.

#### Undo and redraw

- Undo and redo stay on the keyboard and the Edit menu.
- The controller keeps the text on screen equal to what `NotesBlockPage` shows. It redraws when typing completes an inline mark, changes a block's kind or joins two blocks, and puts the caret back by block and character.
- It records whole pages for undo instead of the text view's character ranges, so one step restores the exact text and saves it, and notes replaced from outside drop their steps.
- Undo keeps at least the most recent 100 steps, up to 128 steps or 48 MB of retained page text, so older steps can no longer be undone. Typing coalescing and redo work as before.

#### Empty notes, handles and menus

- Text typed into empty notes starts a paragraph.
- A line that starts with a clock is hidden only when it was loaded as a chapter line of AI notes, and the context rail beside them lists the chapters.
- Only a numbered line draws its time as a chip, so a time link elsewhere stays in the text.
- Empty notes show the inline empty state with Add notes instead of an editor frame.
- Hover and focus reveal `TranscriberBlockHandle` with `+` and the grip for the block action menu and drag preview.
- Every menu uses the shared `TranscriberActionPanel` with no native menus.
- The grip shows an open hand on hover and a closed hand throughout its own drag through the shared cursor modifier.
- Release, cancellation, a hidden handle and a window without the keyboard restore the arrow. The plus keeps the arrow.

#### The slash inserter

- Typing `/` on a line of its own opens the slash inserter, in an empty block and on a new line below other text.
- That line becomes a block of its own first, so the chosen block replaces the slash and nothing beside it.
- The keyboard stays in the notes. Letters typed behind the slash narrow the list, the arrow keys move through it, Return puts the highlighted block in place of the slash and its letters, and Escape closes it.
- It also closes when the caret leaves the line, a new line starts or no block matches, and a slash left over by Backspace opens nothing.
- Every menu of the editor gives the keyboard back to the notes when it closes.
- After Divider the caret stands on an empty line below it, because text behind the dashes would undo the divider.
- In a quote, code or a toggle that holds text, `+` beside the block adds one below.

#### Block commands

- The block-type dropdown lists the block types.
- The floating bar's Link command opens the URL entry.
- Dragging the grip moves blocks and reassigns task owners.
- Dropping a task on an unassigned task or choosing Unassigned clears its owner.
- Reduce Motion snaps editor motion.
- An edit is read from the range it replaced, so only the blocks it touched change, and inline marks move with their characters.
- Notes stored with Windows line endings edit the same way and keep those endings.
- Quotes and callouts draw their marks and links.
- A mark that runs over two lines of a heading or list item closes on each line.
- Two quotes that an edit brings together keep a blank line between them, so the saved Markdown loads back as it was shown.
- Turning a nested list, a table or a toggle into another block keeps all of its lines.
- A toggle stands open. Its summary is the first line and its body the lines below, so every line of it is in view and can be edited.
- A command leaves each block it was not run on as it was, and what it writes takes the form a load of the saved notes gives.

#### How a command picks its lines

- The kinds in the bar work on the lines the selection touches, or on the line with the caret, through `turnSelectionInto`.
- `NotesBlockPage` first puts those lines in blocks of their own, also in a selection of several blocks, and the other lines stay as they are.
- A heading, a list item and a to-do take one line each.
- A quote, a callout, code and a toggle take the lines of plain text together, and a divider goes below them.
- Out of a quote, a callout or code the bar also takes single lines for a heading, a list or a to-do, and changes the whole block for any other kind.
- The block menu beside a block still turns the whole block.

#### Marks, keys and timestamps

- A mark goes on all of the selected text, or off when all of it has the mark, and the bar shows it as on only then.
- Command-B, Command-I, Command-U, Shift-Command-S, Command-E and Command-K run the marks and the link on selected text.
- Insert timestamp asks `playheadSeconds` at the press, so the time is the present one.
- `insertingTime` puts it at the end of the line with the caret, or on a line below a divider, a code block, a toggle or a table.
- Command-Shift-M still marks a moment through `MeetingMark`.
- Below a quote, callout, code block, toggle or table the mark gets a paragraph of its own through `addLine`.
- The live and processing My notes panes use the same block editor.
- Markdown round-trips losslessly through the corpus tests.

#### Paste and suggestions

- Pasted, dropped and sent text comes in as plain text without null characters.
- A writing skill whose answer was cut, failed or never completed gives the failed card without Accept.
- The card says On this Mac for a model on this Mac, and for Ollama and LM Studio only with a local address.
- An accepted suggestion replaces the text it was made from where that still stands once, and goes below the block otherwise.
- A suggestion card is measured and the page keeps that height free below its block, so the card never covers text, and a failed suggestion closes with Discard.

#### Action items

- The Action items heading carries the count of done tasks, a meter and the **By owner** and **In order** switch.
- By owner groups the tasks per person while the rest of the note stands above and below, drawn to read.
- A click there or on a task goes to that place in the note.
- The saved Markdown keeps its order, the choice is kept in `notes.groupsTasksByOwner` for every note, and a note with search words or a citation opens in its own order.
- By owner the keyboard never goes to the note behind the items, and a mark or a block inserted there goes to the note itself.
- **Add action item** stands under the last task of the list in both orders.

#### Layout beside the text

- `NotesEditorLayout` places what stands beside and over the text.
- The chips of a task end at the right side of the text, and with too little room for the words the chips of every task go on a line below.
- Markdown the editor keeps as source, such as a table or a nested list, is drawn with `TranscriberMarkdownResponse` until the caret enters it.
- The pages that hold the editor leave the margin the whole handle needs at every zoom, so the plus and the grip both show beside the hovered line.
- Under 44 points of margin only the grip shows, as the last resort, and its menu starts with Insert below.
- Ask in the bar hands over exactly the selected text, and Ask about this block hands over the text of the block.

### Limits

- In a quote, code or a toggle that holds text, a `/` stays text.
- Copy link to block puts its anchor above a code block or a divider and never inside the code.
- Raw HTML stays visible as source.
- A note without a heading above its tasks has no switch.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/notes-block-editor.swift` | Code | line 3476: NotesBlockEditor is the single TextKit 2 notes block editor with its toolbar, selection bubble, panels and suggestion card |
| `native/sources/native-app/notes-block-document.swift` | Code | line 978: NotesBlockDocument parses and serializes the lossless Markdown blocks, task metadata and editor presentation |
| `native/sources/native-app/notes-block-page.swift` | Code | line 24: NotesBlockPage takes every typed edit and command into the notes without a view |
| `native/sources/native-app/notes-block-interactions.swift` | Code | line 9: NotesBlockInteractions holds pure block moves, drops, conversions, marks, links and slash commands |
| `native/sources/native-app/notes-editor-layout.swift` | Code | line 11: NotesEditorLayout holds the pure placement rules for the handle, the chips, the bar and the cards |
| `native/sources/native-app/notes-ai-suggestions.swift` | Code | line 122: NotesSuggestionModel drives writing skills and summary previews through the app Ask configuration |
| `native/sources/native-app/meeting-detail-view.swift` | Code | Provides the notes block editor, local autosave status, page actions and action bar wiring |
| `native/sources/native-app/design-system/organisms/notes-toolbar.swift` | Code | line 320: TranscriberNotesToolbar and NotesToolbarModel draw the floating selection toolbar and its More formatting overflow |
| `native/sources/native-app/design-system/molecules/block-handle.swift` | Code | line 27: TranscriberBlockHandle draws the hover and focus insert and grip controls |
| `native/sources/native-app/design-system/atoms/drag-hand-cursor.swift` | Code | `TranscriberDragHandCursorModifier` and `DragHandCursorOwner` show an open hand over the grip and a closed hand during its own drag, while the plus keeps the arrow |
| `native/sources/native-app/design-system/organisms/selection-bubble.swift` | Code | line 89: TranscriberSelectionBubble and SelectionBubbleModel draw marks, the text color and Ask |
| `native/sources/native-app/design-system/molecules/page-actions.swift` | Code | line 46: TranscriberPageActions draws the always-visible page action row |
| `native/sources/native-app/design-system/tokens/notes-editor-metrics.swift` | Code | line 16: NotesEditorMetrics holds the notes editor board geometry |
| `native/tests/transcriber-tests/notes-block-editor-tests.swift` | Test | Checks toolbar, handles, drag, block menu, slash inserter, selection bubble, suggestions, action items, page actions, undo, IME, VoiceOver, Reduce Motion and search highlight |
| `native/tests/transcriber-tests/drag-hand-cursor-tests.swift` | Test | Checks pointer states and cleanup and that only the grip takes the shared modifier |
| `native/tests/transcriber-tests/notes-editor-look-tests.swift` | Test | Checks the placement rules, the view by owner, the add row, drawn Markdown, the card room and where the keyboard goes |
| `native/tests/transcriber-tests/notes-block-editor-random-tests.swift` | Test | Runs the seeded page run and its named cases, and drives the editor beside the page through every menu command |
| `native/tests/transcriber-tests/notes-page-run.swift` | Test | Holds the random edits and commands and the checks that no word is lost, changed or out of reach |
| `native/tests/transcriber-tests/notes-page-cases.swift` | Test | Holds each edit that once changed other notes, with the notes it has to save |
| `native/tests/transcriber-tests/notes-markdown-corpus-tests.swift` | Test | Checks the byte-identical Markdown round trip and extensions |
| `native/tests/transcriber-tests/notes-block-editor-spike-tests.swift` | Test | Checks the TextKit 2 single-view engine capabilities |
| `native/tests/transcriber-tests/meeting-mark-moment-tests.swift` | Test | Checks the clock prefix of a mark, its zero padding, its time zone and the new line it starts |

Origin: fork-changed (live-meeting-layout)

### Related

- [Meeting notes editing](#meeting-notes-editing) - Edits the notes stored with a meeting
- [Meeting detail view](features--meetings-library-meeting-detail.md#meeting-detail-view) - Shows notes, transcript and media for one meeting
