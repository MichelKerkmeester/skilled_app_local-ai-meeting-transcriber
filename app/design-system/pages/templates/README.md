# Templates

Templates manages summary templates and edits their instructions and output layout.

![Templates](./screenshots/57-templates-structured.png)

| Fact | Value |
|---|---|
| Opens from | Sidebar, Command-2 |
| Main code | [`meeting-templates-view.swift`](../../../native/sources/native-app/meeting-templates-view.swift) |
| Words | [`templates-copy.swift`](../../../native/sources/native-app/templates-copy.swift) |

## What you can do

- Pick a template from the standing list at the left or start a new one there.
- Start from a blank template, a starter or a copy.
- Edit the name, icon and Use for new meetings switch.
- Write Instructions as one text.
- Edit the Output layout as blocks or as raw text, insert placeholders or build headings from Instructions.
- Insert a block from the plus between blocks or from Add a block.
- Preview an Example from invented or saved meetings.
- Import, export, duplicate or delete templates.

## Layout

| Area | Holds | Built from |
|---|---|---|
| Action bar | Templates title, a bordered Save with errors and Cancel while a draft differs or a block is edited, Actions otherwise | [Action bar](../../components/organisms/action-bar/README.md) |
| Template list | New template, the offered unsaved draft, Yours and Built in, each row with its block count and the Default badge | [Pane divider](../../components/molecules/pane-divider/README.md) |
| Page bar | Template name, its lock on a starter, the Made with AI mark, default switch, Blocks or Text switch and Duplicate | [Page bar](../../components/molecules/page-bar/README.md) |
| Blocks column | Lead words as Instructions, the head of the note, then one unboxed block per heading with its actions on hover | [Block handle](../../components/molecules/block-handle/README.md) |
| Insert rows | A plus on a hairline between blocks with the menu of kinds, reachable by keyboard | [Action panel](../../components/organisms/action-panel/README.md) |
| Example panel | Sample meeting notes under the current draft | [Sample notes preview](../../components/molecules/sample-notes-preview/README.md) |
| Text mode | Instructions and Output layout document with placeholder chips | [Markdown block](../../components/organisms/markdown-block/README.md) |
| Icon picker | Floating panel of template icons | [Card](../../components/organisms/card/README.md) |
| Action panel | Template, edit, import and export actions | [Action panel](../../components/organisms/action-panel/README.md) |

## Window width

| Width | What changes |
|---|---|
| Under 900 points in the editor area | The Example folds behind its bar button, which narrows to an eye. |
| Under 520 points in the editor area | The bar drops the duplicate icon. |
| Under 480 points | The leave banner stacks its buttons under the text. |
| List width | Runs from 180 to 304 points, standard 224. Below 540 points of page width it folds behind the name caret. |
| Example width | Runs from 240 to 560 points. |
| Editor width | Stays at least 360 points while panels shrink. |

## States

| State | What shows | Picture |
|---|---|---|
| No custom template | Create your first template with New template. | [View](./screenshots/57d-templates-empty.png) |
| Starter open | The lock and Read-only beside the name, its lead words as instructions and the rest as blocks, with no grip or add. | [View](./screenshots/templates-b-starter.png) |
| Unsaved draft | The unsaved draft offered in the list with Continue and Discard, the page open on the default template. | [View](./screenshots/templates-made-with-ai.png) |
| Made with AI | Made with AI and its date beside the name of a template the command line made. | [View](./screenshots/templates-made-with-ai.png) |
| Block at rest | No plate, plain words and a faint sample in its real form. | [View](./screenshots/templates-b-1.png) |
| Block editing | The chosen block with its instruction field, form and length. | [View](./screenshots/templates-b-2.png) |
| Text mode | The whole stored text as Instructions and Output layout, codes in Text alone. | [View](./screenshots/templates-b-text.png) |
| Continued draft | A kept draft opened with Continue, Unsaved beside its bordered Save. | [View](./screenshots/templates-b-continued.png) |
| Discard question | The offered draft asking before it is discarded. | [View](./screenshots/templates-b-discard.png) |
| Drag a block | The dragged card dimmed, its ghost at the pointer and the drop slot where it lands. | [View](./screenshots/templates-b-drag.png) |
| Undo a removal | Block removed with its Undo under the page bar. | [View](./screenshots/templates-b-undo.png) |
| Hovered row and chips | A list row and the head of the note under the pointer. | [View](./screenshots/templates-b-hover.png) |
| Insert a block | The plus between blocks with the menu of kinds centred on it. | [View](./screenshots/templates-b-5.png) |
| Menu row held | A row of the insert menu held selected under the pointer. | [View](./screenshots/templates-b-menu-row.png) |
| Validation error | Error notice naming the placeholder and line with Remove line. | [View](./screenshots/57b-templates-validation-error.png) |
| Repair | Broken line marked and Remove line keeps the rest. | [View](./screenshots/57h-templates-repair.png) |
| Preview | Example panel beside the draft or folded under its button. | [View](./screenshots/57c-templates-preview.png) |
| Narrow | The list folded behind the name caret with the Example folded, and nothing cut. | [View](./screenshots/templates-b-smallest.png) |
| Leave draft | Leave this draft banner with Keep editing and Discard changes. | - |

## Rules

### Template model

- A template holds a name, an icon, Instructions and an optional Output layout.
- Placeholders are title, date, attendees, summary, action_items and decisions.
- Placeholders work only in the Output layout, never in Instructions.
- An unknown, malformed or unclosed placeholder blocks saving.
- Instructions-only templates are valid and use their headings alone.
- App-filled placeholders are title, date and attendees, while the model writes the other three.

### Editing

- The page edits one draft at a time and guards it before leaving.
- The page opens on the default template. A kept draft is offered in the list and opens only on Continue.
- The icon picker stands in Actions, the default switch and Duplicate in the page bar.
- Blocks stand without a plate at rest, one per heading, with codes in Text alone.
- The plus between blocks and Add a block open one menu of kinds. The plus and the head of the note take focus and open with Return or Space.
- Remove offers Undo, which puts the block back at its place and keeps edits made since. Drag reorders by the grip.
- Show as text and Show as document keep the same text and caret.
- The Example never calls a model and reads the draft alone.

### Bar and layout document

- With no custom template the bar New template stands as the primary button in one column and in two.
- Fixed words of the layout take the secondary ink, known placeholder chips the primary ink and broken ones the destructive ink.
- Each written layout line carries its number on its own middle. A blank line takes a number only where a full line pitch fits on both sides, and the trailing blank takes none.
- The Output layout heading fades with the first row of its editor where that row cannot fit whole under it.

### Save and files

- Save refuses an empty name or a template with no Instructions and no layout.
- A clean open template follows a stored change at once. A changed draft keeps its words and opens as a new unsaved draft with a notice.
- Duplicate names the copy with a growing number and never makes it default.
- Deleting the default resets the default to Auto.
- Export writes a transcriber-templates version 2 JSON file.
- Import merges by name and skips empty or invalid entries.
- A kept draft file is offered in the list after a restart and opens on Continue.
- A template the command line made carries its origin and date and shows Made with AI with the date. An older build reads it without the mark.

## Keyboard and VoiceOver

### Keyboard

- `Command-2`: opens Templates.
- `Command-S`: saves the template.
- `Shift-Command-N`: starts a new template.
- `Command-D`: duplicates the template.
- `Command-K`: opens the action panel.
- `Command-J`: opens the chat.
- `Command-E`: exports templates.
- `Shift-Command-I`: imports templates.

### VoiceOver

- Each template row reads its name, its block count and whether it is the default.
- A block reads its title, format and place among the blocks.
- Moving a block announces its new place in the list.
- The plus between blocks reads Add a block here and opens its menu.
- The head of the note reads Top of the note and opens its editor.
- A divider reads its panel name, width and adjustable hint.

## Change this page

- Words: [`change-words.md`](../../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-words.md)
- A picture: [`change-a-picture.md`](../../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-a-picture.md)
