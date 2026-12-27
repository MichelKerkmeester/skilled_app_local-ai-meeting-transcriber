# Templates

Templates manages summary templates and edits their instructions and output layout.

![Templates](./screenshots/57-templates-structured.png)

| Fact | Value |
|---|---|
| Opens from | Sidebar, Command-2 |
| Main code | [`meeting-templates-view.swift`](../../../native/sources/native-app/meeting-templates-view.swift) |
| Words | [`templates-copy.swift`](../../../native/sources/native-app/templates-copy.swift) |

## What you can do

- Pick a template from the name menu or start a new one.
- Start from a blank template, a starter or a copy.
- Edit the name, icon and Use for new meetings switch.
- Write Instructions as one text.
- Edit the Output layout as blocks or as raw text.
- Insert placeholders or build headings from Instructions.
- Preview an Example from invented or saved meetings.
- Import, export, duplicate or delete templates.

## Layout

| Area | Holds | Built from |
|---|---|---|
| Action bar | Templates title, New template, Save or Edit template, errors and Cancel | [Action bar](../../components/organisms/action-bar/README.md) |
| Page bar | Template name menu, block count, default switch and Blocks or Text switch | [Page bar](../../components/molecules/page-bar/README.md) |
| Block palette | Seven block kinds and app-filled placeholder chips | [Card](../../components/organisms/card/README.md) |
| Cards column | Instructions and one card per heading with drag and remove | [Block handle](../../components/molecules/block-handle/README.md) |
| Example panel | Sample meeting notes under the current draft | [Sample notes preview](../../components/molecules/sample-notes-preview/README.md) |
| Text mode | Instructions and Output layout document with placeholder chips | [Markdown block](../../components/organisms/markdown-block/README.md) |
| Icon picker | Floating panel of template icons | [Card](../../components/organisms/card/README.md) |
| Action panel | Template, edit, import and export actions | [Action panel](../../components/organisms/action-panel/README.md) |

## Window width

| Width | What changes |
|---|---|
| Under 900 points | The page takes one column and the Example folds behind its bar button. |
| Under 520 points | The block palette folds away and the bar drops the duplicate icon. |
| Under 480 points | The leave banner stacks its buttons under the text. |
| Palette width | Runs from 160 to 280 points. |
| Example width | Runs from 240 to 560 points. |
| Editor width | Stays at least 360 points while panels shrink. |

## States

| State | What shows | Picture |
|---|---|---|
| No custom template | Create your first template with New template. | [View](./screenshots/57d-templates-empty.png) |
| Starter open | Read-only notice, instructions as reading text and no grip or add. | [View](./screenshots/57f-templates-starter.png) |
| Unsaved draft | Unsaved marker, Save and Cancel in the bar. | - |
| Validation error | Error notice naming the placeholder and line with Remove line. | [View](./screenshots/57b-templates-validation-error.png) |
| Repair | Broken line marked and Remove line keeps the rest. | [View](./screenshots/57h-templates-repair.png) |
| Preview | Example panel beside the draft or folded under its button. | [View](./screenshots/57c-templates-preview.png) |
| Narrow | One column with the Example folded. | [View](./screenshots/57e-templates-narrow.png) |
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
- The icon picker, default switch and Duplicate stand in the page bar.
- Blocks show one card per heading and keep text outside cards verbatim.
- The palette adds a block after the chosen card, or at the end.
- Remove offers Undo and drag reorders by the grip.
- Show as text and Show as document keep the same text and caret.
- The Example never calls a model and reads the draft alone.

### Bar and layout document

- With no custom template the bar New template stands filled in one column and in two.
- Fixed words of the layout take the secondary ink, known placeholder chips the primary ink and broken ones the destructive ink.
- Each written layout line carries its number on its own middle. A blank line takes a number only where a full line pitch fits on both sides, and the trailing blank takes none.
- The Output layout heading fades with the first row of its editor where that row cannot fit whole under it.

### Save and files

- Save refuses an empty name or a template with no Instructions and no layout.
- A changed stored template opens as a new unsaved draft with a notice.
- Duplicate names the copy with a growing number and never makes it default.
- Deleting the default resets the default to Auto.
- Export writes a transcriber-templates version 2 JSON file.
- Import merges by name and skips empty or invalid entries.
- A kept draft file restores an unsaved draft after a restart.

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

- Each palette row reads its block kind and that Return adds it.
- A card reads its title, format and place among the blocks.
- Moving a block announces its new place in the list.
- A divider reads its panel name, width and adjustable hint.

## Change this page

- Words: [`change-words.md`](../../../../sk-code--skilled-transcriber/recipes/change-words.md)
- A picture: [`change-a-picture.md`](../../../../sk-code--skilled-transcriber/recipes/change-a-picture.md)
