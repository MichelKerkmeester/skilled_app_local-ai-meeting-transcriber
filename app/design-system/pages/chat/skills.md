# Skills menu and described lists

The question this guide answers: how the skills menu presents every skill and what a described list holds.

## In short

- The Skills book icon opens a searchable Menu panel grouped by source.
- Each skill carries one line that says what it does.
- Picking a skill writes its tag in front of the draft and sends nothing.
- Manage skills shows, hides, reorders, previews, duplicates, edits and deletes skills.

## Described list parts

### Rows and notes

- A described list is the Menu panel's list variant with its filter field.
- It adds a description line per row, a note after each group title, a notice above the list and a preview footer.
- `TranscriberAction.subtitle` gives a row one line in 12 point tertiary ink under its title.
- A described row grows from 32 to 46 points. The icon aligns with the title line.
- A return key, shortcut or chevron sits at the end of the title line, so the description keeps the full width.
- The filter matches the title and the description. Matches carry the shared highlight.
- A search-only row stays out while the field is empty and appears on a match with a neutral badge.
- A group note is a quieter word beside the title at 11 point tertiary ink.

### Notice, footer and empty

- The notice above the list is a first-run tip on a `surfacePrimary` plate at `cornerMedium`.
- The preview footer sits under the list on `backgroundHover` behind a hairline. It shows up to three lines in 12 point secondary ink.
- An empty list shows one line of callout in tertiary ink in place of the rows.
- A described panel is 440 points wide. The estimate counts described rows at 46 points.

## The skills menu

### Groups and preview

- Sources are From your history, Meeting templates and Yours.
- From your history holds the five bundled skills. Meeting templates holds Meeting summary and five built-in templates.
- Yours holds your own templates. Each built-in template carries a real description line.
- A custom template may carry a description and an origin of made or imported.
- A skill with `requiresQuery` shows a preview under the list saying what it reads and that nothing is sent until Send.

### Opening and filter

- The first open shows the tip `Skills are saved instructions.` until it is closed.
- New skill, Import SKILL.md and Manage skills close the list.
- The filter matches title and description, so a search finds a skill by what it does.
- The slot stays one icon button beside the settings button, so the model chip keeps its room.

## The slash list

- Typing `/` at the start of a composer line shows the same groups and rows under the composer.
- The list filters on title, description and tag, so a search also finds a hidden skill, marked `Hidden`.
- The panel header names the typed query, reading `Keep /hiring` for `/hiring` and `Keep /sum` for `/sum`.
- The plus menu's Skills page uses the same groups and order.
- The list's fixed footer offers Insert, Review before sending, New, Import and Manage.
- Up and Down move the highlight. Return inserts the highlighted skill and Escape closes the list.
- While the list holds a match, Return chooses its row and Send dims.

## Manage skills

### Managing skills

- Manage skills opens a sheet over the chat surface.
- The list groups every skill by source with an In menu checkbox, a drag handle and the detail sentence.
- Option-Command-Up and Option-Command-Down move the selected skill inside its group.
- Space shows or hides the selected skill. Escape closes the sheet.
- Hidden skills stay searchable in the menu and slash search with the `Hidden` badge.
- A drag that would land in another group is refused and the row springs back.
- Hiding a skill removes it from the menu, the `/` list and the plus menu only. Chat may still choose a hidden skill by itself.
- The hidden ids and order live under `chat_hidden_skill_ids` and `chat_skill_order`.

### Detail pane

- The detail pane shows source, description, visibility sentence, what it Reads, what it is Also used for, tag and instructions.
- A built-in skill offers Duplicate to edit and, for a template, Open in Templates. A skill of yours also offers Edit and Delete.
- The instructions box is taller and scrolls with a visible scroll cue. A skill that cannot be opened or imported says why in an alert.

## Related

- [Chat](../chat/README.md)
- [Composer and meeting scope](./composer.md)
- [Action panel component](../../components/organisms/action-panel/README.md)
