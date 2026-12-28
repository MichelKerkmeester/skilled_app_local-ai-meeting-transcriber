---
title: "Templates manager"
description: "The dedicated Templates page picks read-only starters and custom meeting templates in a name menu and edits one template as blocks beside a live Example, with create, duplicate, edit, delete, reorder, set default, export and import."
trigger_phrases:
  - "templates manager"
  - "templates page"
  - "manage templates"
  - "custom meeting templates"
  - "new meeting template"
version: 1.0.0.0
---

# Templates manager

## 1. OVERVIEW

The Templates page is the dedicated management page for meeting templates. Its template name menu offers the custom templates and the read-only starters. A template opens in a blocks workspace beside a live Example, with its Instructions and Output layout, and the page lets the user create, duplicate, edit, delete, reorder, set default, export and import templates.

A name match on import replaces the prompt, skeleton, icon or description of an existing template. The Chat skill editor sheet uses `MeetingTemplatesManagerView` with its `initialDraft` path.

A user opens the Templates page from the Templates row under Library in the sidebar, from "Manage templates…" in the "Templates" row of the "After a meeting" section of the "Meetings" pane of Settings, from the Meetings action panel, or from the template menu of a meeting.

---

## 2. HOW IT WORKS

### List and detail

The page fills the area beside the sidebar. The action bar heads the page with a hairline under it. It reads "Templates" with the selected starter's name as its context while no draft is open. It carries New template with Shift-Command-N, the primary action, Ask and the Command-K panel. The primary action reads "Edit template" for a stored custom template, "Save" for a new or changed draft, "Go to error" while the draft holds a problem and "Duplicate to edit" for a read-only starter. The Actions panel holds Ask about meetings, New template, Import templates… with Shift-Command-I and Export templates… with Command-E. While no custom template exists and nothing is open, New template is the bar's primary action, and the page shows "Create your first template" with the same primary button. With custom templates and nothing open, the page shows "Select a template or create one" under a page bar that holds the template name menu and a New template button.

When a template is open the page bar holds the name, the caret menu that lists every template, the block count, the "Use for new meetings" switch, the Example button while the Example is folded, the Blocks and Text switch, the Duplicate button and the New template button. The caret menu lists the custom templates under "Your templates", the starters under "Starters" with a Default badge on the default template, then New template, Duplicate, Change icon, Move up, Move down and Delete…. A block count reads "1 block" or "N blocks". Under 520 points the bar drops the Duplicate button.

### Viewing and editing

The page labels the stored prompt **Instructions** and the stored skeleton **Output layout**. The names apply on this page and its help text. The stored fields, the file format and the summary call keep their names. A starter opens read-only with its lock and Read-only beside its name. Its Output layout help reads "None. Auto uses the layout written in its instructions." A starter uses the same workspace as a copy, read only, with cards shown plain and no grips. The action bar primary action reads "Duplicate to edit", and Set as default stands in the Actions panel when the starter is not the default.

A custom template opens under a "Custom template" or "New template" context in the action bar, with its name in the page bar and its "Use for new meetings" switch beside it. A click on the name edits it in place. The switch is staged in the draft and saved with it, and its help reads "Existing meeting notes stay as they are.". The Blocks workspace shows the cards column and the Example side by side. The cards column starts with Instructions for the whole note, holding only the words outside the sections, then one card per heading with its heading field, its body lines and its format label, and a Length menu where the closing sentence names one. The head of a layout stands as chips for title, date and people. A layout with words before its first heading holds them in a first card named "Top of the note", which has no grip. A grip opens Move up, Move down and Remove. Remove shows a "Block removed." notice with Undo. Undo puts the block back at its place and keeps every edit made since. When that place is gone it goes at the end and never over words. Below the cards, "Add a block" offers every kind and Blank block, and a plus between two blocks opens the same menu. Every plus between blocks and the head of a note are focusable buttons in the keyboard order and the accessibility tree, opening with Return or Space and showing the shared focus ring while their resting look stays the same. A clean open template follows a stored change made elsewhere at once, while a changed draft keeps its words and its conflict guard. An unknown code stays as written under any heading. Dragging a card by its grip moves it to a new place. The choice of a card marks its section in the Example.

The Text face keeps the same draft as the Blocks face. It shows the Instructions editor, the heading helper, the Output layout header with Insert placeholder, and a raw line-numbered editor for a layout the document editor cannot hold byte for byte. "Show as text" and "Show as document" switch a readable layout between the document editor and the numbered editor, and each keeps its caret and undo steps. A placeholder shows as a chip named Title, Date, Attendees, Summary, Action items or Decisions, while the stored text keeps `{{name}}`. The insert menu offers the placeholders and the block types, and Insert placeholder inserts the chosen one at the last caret or on its own line at the end. An invalid layout shows an error notice above the editor with Remove line, marks the line and token, and blocks Save. Validation stays live. One line at a time stands under the editor: the error, or else a note such as "Leave the layout blank to use only your instructions." A layout the document editor cannot hold byte for byte opens only as text and says so. The draft uses the shared edit session in the action bar: the title, "Unsaved" with a warning dot once edited, an error count that jumps to the first problem, one "Cancel" with Escape and one "Save" with Command-S, bordered and live only while the draft can be saved. Escape answers that hint: an open menu or panel closes first, then a dirty draft is discarded and a new draft closes even while it is empty, exactly like the bar Cancel. It does so wherever the caret is, Instructions and Output layout included. In a narrow window closing a new draft returns to the no-selection page, and with nothing to cancel both Escape and Cancel leave the detail for the no-selection page. A dirty draft asks before switching selection or starting another action in one inline "Leave this draft?" banner under the header, naming where the user is going, with Keep editing and Discard changes, one above the other on a page under 480 points. Escape, Return and the bar's Cancel keep editing, and saving the draft closes the banner. Discard changes puts the saved template back before it goes where the user was going, the template picker included. In a tight window "Unsaved" and the error count take a line of their own above the header's buttons. Save trims the name and texts, validates placeholders, refuses an empty name or empty instructions and layout, and writes through `updateConfig`.

### Kept unsaved drafts

An unsaved draft is written to `templates-unsaved-draft.json` beside the library shortly after the last change and at least every two seconds while changes continue. One background queue keeps the writes in order. Normal application termination flushes and waits for the newest draft. Leaving the page hands the newest write to the queue without waiting. A crash or force quit restores only the last successfully written draft and can lose changes still waiting in the 0.15-second debounce or two-second maximum-delay window. Leaving the page asks no question, so a recording or call notice never waits.

Returning to the page restores the draft as Unsaved without consuming the file. The next change writes it again. Save, Cancel, Discard and an edit that returns the draft to the stored template clear it. The kept draft carries the full stored template it began from. If that template is newer, renamed, has a newer description or was deleted, the stored version stays untouched and the kept text opens as a new unsaved template with a free name and one notice. Save checks the same baseline before updating, so an old draft never replaces a newer stored template.

A file that cannot be read is moved aside under a dated name in the same folder, also when it is found while writing, and the current draft is then written in its place. A notice names the path of the moved file and stays until it is closed, whatever is written or cleared after it. A failed move leaves the original untouched and blocks replacement, and the notice then also says that the current draft stays in memory only. A failed write keeps the draft in memory, shows a quiet page notice and tries again with the next change. Picture sessions and tests use no real kept-draft file.

### Heading helper and sample result

When the layout is empty and the instructions hold level-two or level-three headings, a callout counts them and offers "Create layout from headings" and "Keep instructions only". It states its limit before it is used: only a heading that names a summary, actions or decisions gets a placeholder the model fills, so it names how many other sections would keep only the text written under them. The helper keeps each heading at its level and skips headings inside a fenced code block. With a valid layout the Example renders the sections as a sample notes card under the chosen meeting, with its title and date line, and follows every change while typing. Its source menu picks Planning session or Customer call under "Invented meetings", or a recent meeting of this Mac under "Recent meetings", for a custom template and a starter alike. A saved meeting fills each section from notes under a heading of the same name, compared without case, and a block with no match says "Not in this meeting.". With instructions only the Example lists the sections the instructions ask for and says the exact output depends on the meeting. "What is sent to the model" discloses the instruction tail.

### Create, duplicate, delete and default

"New template" opens an unsaved draft with a fresh UUID on Save and an optional "Start from a starter" menu, drawn with the app's own Menu panel rather than a native pop-up. Duplicate copies a starter or custom template into a new draft named with a unique "Copy" suffix, copies the icon, prompt and skeleton and never the default flag. Delete asks for confirmation, keeps saved meeting snapshots and resets a deleted default template to `MeetingTemplates.autoID`. Setting the default calls `updateDefaultMeetingTemplate(id:)` and reads back in Settings and every template menu.

### Import and export

The page's Import opens a JSON file panel and says that it is running, then reports added, updated and skipped counts in the shared notice at the head of the page, including the names of templates whose prompt, skeleton, icon or description changed and the first invalid-skeleton reason. Export writes the version 2 envelope with all custom templates and no starters to `transcriber-templates.json`. The decoder accepts v2, the legacy bare array and the config shape, and refuses a newer version with a message. An invalid-skeleton entry is skipped and counted; a second import while one runs is refused. The Chat skill editor sheet still uses `MeetingTemplatesManagerView` with its `initialDraft` path.
### Library page review

The Repair board governs the page. A template name reads whole in the page bar and its errors stand under the bar. Short Instructions size to their content. An invalid Output layout names the unknown placeholder in an error notice above the editor with its Remove line repair, marks its line and token, disables Save in the bar, and shows "1 error" in the bar's edit session, which goes to the error when pressed. Remove line clears only the standalone offending line and preserves the draft. The Example stands beside the editor, renders the invented sample notes as a reading-type card with the exact input behind What is sent to the model, and never saves. Under 900 points the Example folds behind the Example button and its edge goes with it. Under the width the least list and editor need together, the list folds away behind the name caret. A leave banner stacks its buttons under the text under 480 points. Instruction-only templates surface the heading decision next to Instructions and name the fillable Summary, Action items and Decisions sections. A starter wears its lock and Read-only beside its name. The page keeps the name menu where the list folds, the default switch and the Blocks or Text switch in the page bar.

---

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/meeting-templates-manager-view.swift` | Handler | line 125: MeetingTemplatesManagerView draws the list, the editor and the file panels |
| `native/sources/native-app/controller.swift` | Handler | line 4518: createCustomMeetingTemplate stores a new custom template |
| `native/sources/native-app/meeting-templates-view.swift` | Handler | line 985: TemplatesPage draws the page bar, the blocks or text editor, the Example, file panels and banners |
| `native/sources/native-app/meeting-templates-blocks-view.swift` | Handler | line 702: TemplateBlocksWorkspace draws the cards column, the Example and the panel edges |
| `native/sources/transcriber-core/meeting-template-blocks.swift` | Shared | line 11: TemplateBlockKind declares the eight block kinds and their heading matches |
| `native/sources/native-app/meeting-templates-view.swift` | Handler | line 15: MeetingTemplatesPageLogic holds the pure duplicate, reorder, dirty, validation, selection, list order, heading and copy helpers |
| `native/sources/native-app/meeting-templates-view.swift` | Handler | line 4642: TemplatesDraftKeeper serializes kept-draft writes, restoration, conflict snapshots and file recovery |
| `native/sources/native-app/notes-template-layout.swift` | Handler | What the notes block editor does for a template layout: placeholder chips, the insert menu, read-only starters and the byte check |
| `native/sources/native-app/design-system/molecules/form-parts.swift` | Handler | Shared form section header, callout, insert tag group and popover title |
| `native/sources/native-app/design-system/organisms/item-context-menu.swift` | Handler | TranscriberMenuButton opens the Menu panel from a primary click for Start from a starter |
| `native/sources/native-app/controller.swift` | Handler | line 4601: duplicateCustomMeetingTemplate and the move helpers update the custom template array |
| `native/sources/native-app/controller.swift` | Handler | line 7865: showMeetingTemplatesManager selects the Templates destination |
| `native/sources/native-app/meeting-template-file-operations.swift` | Handler | Runs the import and export tasks and reports the result |
| `native/sources/native-app/sidebar-order.swift` | Handler | line 29: SidebarOrder places Templates under Library beside Meetings |
| `native/sources/native-app/meeting-templates-manager-view.swift` | Handler | line 125: MeetingTemplatesManagerView remains the Chat skill editor sheet |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meeting-templates-page-tests.swift` | Automated test | Checks the Templates sidebar row, duplicate naming, reorder bounds, dirty guard, the leave banner, Escape discard, save validation, default reset, selection reconciliation, import banners, narrow threshold, kept-draft timing and recovery, stored-template conflicts, file failures and keyboard handoff |
| `native/tests/transcriber-tests/notes-template-layout-tests.swift` | Automated test | Checks that the document editor keeps every byte of a layout, chips, placeholders, Undo and the insert menu |
| `native/tests/transcriber-tests/meeting-templates-guided-stack-tests.swift` | Automated test | Checks the custom-first order and keyboard order, the level-two and level-three heading reader, the section count and helper note, the editor, leave and starter copy, the default switch copy, the help lines and placeholder insertion at the remembered caret |
| `native/tests/transcriber-tests/meeting-template-file-operations-tests.swift` | Automated test | Checks the import message, the export file and a refused file |
| `native/tests/transcriber-tests/meetings-navigation-tests.swift` | Automated test | Checks that the Manage Templates entry opens the Templates page and keeps the meetings context |

---

## 4. SOURCE METADATA

- Group: Summaries and templates
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `summaries-and-templates/templates-manager.md`
- Origin: fork-changed (template-transfer-and-snapshot-fallback)

Related references:
- [meeting-templates.md](meeting-templates.md) - Meeting note templates
- [template-export-import.md](template-export-import.md) - Export and import templates
