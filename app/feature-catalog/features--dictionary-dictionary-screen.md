---
title: "Skilled Transcriber app: Dictionary, dictionary screen"
description: "Feature catalog for the dictionary category of the app skill."
version: 1.1.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "dictionary screen"
  - "dictionary destination"
  - "custom words list"
  - "edit dictionary words"
  - "dictionary table"
  - "import and export the dictionary"
  - "import dictionary"
  - "export dictionary"
  - "dictionary json file"
  - "dictionary search, sort and filters"
  - "search dictionary"
  - "sort dictionary"
  - "filter words by tag"
  - "dictionary tags"
  - "add a tag to a word"
  - "filter words by tag"
  - "edit tags"
  - "dictionary bulk actions"
  - "select all words"
  - "delete selected words"
  - "add tag to selection"
---

# Skilled Transcriber app: Dictionary, dictionary screen

[All features](feature-catalog.md) · [Dictionary screen](#dictionary-screen) · [Import and export the dictionary](#import-and-export-the-dictionary) · [Dictionary search, sort and filters](#dictionary-search-sort-and-filters) · [Dictionary tags](#dictionary-tags) · [Dictionary bulk actions](#dictionary-bulk-actions)

---

## Dictionary screen

Use the Dictionary screen to review the words the app saved, correct them and see the meetings where they fixed a transcript. You open it from the "Dictionary" item in the sidebar. Every change goes through the controller, and the controller writes the word list into the app config.

### How it works

#### The list and the page bar

- The destination lists saved words as one row per written word. Each row shows a check box, the word, its category, the forms it is heard as, its tags and how often it corrected a saved transcript.
- The pane beside the list shows the chosen word with its sentences from meetings. You can add a word, edit a word in the pane, tag words, sort and filter the list and delete words.
- The page bar holds the view switch "All words" and "To review" with their counts, and the search field. The category chips stand at the right of the bar.
- The chips read "All", "Company", "Person", "Product" and "Term" with their counts. A chip "No category" stands there too when a word has no category. One chip is chosen at a time.
- Search matches the written word and every heard form.
- The view switch takes its own line in the narrowest page. The chips wrap below the search when the page is narrow.
- With no word and nothing to review, the row of views, search and chips does not show.

#### The table

- The table has five columns. They are "Word", "Category", "Heard as", "Tags" and "Corrections". The headings sort the list. A second click on a heading reverses the order.
- Words without a category stand last in a category sort. Words without a heard form stand last in a heard form sort. Words without tags stand last in a tags sort.
- The Tags cell draws whole flat badges to the column width. The tags behind the width stand behind a count such as +2. The count takes a hover plate under the pointer.
- The full names stand in the cell help and in the spoken row. A word without tags leaves the cell empty. A word without a category reads No category in its cell.
- Every row carries a check box at all times. A press on a row box marks that word alone and opens no pane. A press elsewhere in the row chooses the word as before.
- The header box shows a tick when every shown word is marked and a dash when some are. It marks or clears the shown words only, so a word a search or a filter hides keeps its mark.
- A new list starts with the newest word first. The newest of its forms decides its place.
- The foot of the page reads the count of words and of corrections, and the day counting began. An example is "7 words · 98 corrections since 26.12.2026".

#### Grouping and categories

- Entries that share a written word stand in one row. The match ignores case. Heard as lists the heard forms with commas.
- A plain word has no heard form and the cell stays empty. Each heard form keeps its own entry. It keeps its match strength, its tags and its date. The pane shows them form by form.
- A word has an optional category. The choices are Company, Person, Product and Term, and a word without one reads No category in the table, the pane and the edit menu. No model guesses it.
- The category stands in the config file. It stands in export and import too. A command line edit keeps it. A config without a category opens with no category.

#### The pane

- The pane follows the chosen row. It shows the word and its category. Under them it reads the count of corrections and the last use. It reads the day counting began too.
- A word without corrections reads "0 corrections since" with that day, in the short wording of the page foot.
- The Details section shows Category and Tags rows and the Matching section shows Heard as and Match rows, each row one button over the panel width with a hover plate.
- A hairline stands under the head and between the groups, and a Tags value draws as tag chips.
- With several heard forms chips choose which one the rows stand on and an add chip adds another. A press on a row opens the edit on that field.
- The section "In your meetings" shows up to five sentences. Each sentence shows the meeting title and its date.
- The sentence holds the written word marked. Under it stands the heard form struck through. A click on the title opens the meeting at that line. A meeting without line times shows its title alone.
- Edit stands at the head beside the close button, and the panel edge pulls to a width the page remembers.

#### Editing a word

- Edit changes the written word, the category and each heard form. The written word is a field in the title place, and Category, Tags, Heard as and Match stand as fields beside their labels in the reading rows, for the heard form the chips choose.
- A form can be added or removed. Cancel and Save stand once at the head beside the cross while the pane edits, and the page bar holds none beside it. Save writes all of it in one change.
- An edit that cannot be saved keeps its words and reason.
- Leaving the page keeps an open edit and its typed words. Returning restores it with its reason, and nothing is written until Save.
- A search or filter that hides the edited word leaves its pane open with Save and Cancel. The ids of the forms stay the same.
- Deleting a word removes all its forms. The confirmation names their count.

#### Corrections

- Each replacement in a saved meeting or dictation writes one row to the local correction table. A row holds the id of the word entry, the heard form, the written form, the source and the line time. It holds no sentence.
- The correction counts come from a local table in the database. That table holds no sentence. The pane reads the sentence back from the stored transcript.
- A retranscription replaces the rows of its meeting. Deleting a meeting or a dictation removes its rows. Clear removes them too.

#### Adding words and the review queue

- Add word keeps its insertion row. A typed new word row returns after another page is visited, and nothing is stored until Return or Save. Return adds the word and keeps the row ready for the next one.
- The floating suggestion card with Add and Ignore stays as before.
- The "To review" view holds the queue of waiting suggestions and the one open suggestion with its sentence, its sound, the field "Should be", the categories and the answers "Add word", "Not a mistake" and "Later". The bar counts the answers given today.
- The Accessibility permission prompt stays. The empty state and the nothing found state stay too.

#### Actions and keys

- Command-K opens the Actions panel. It holds the word actions and the page actions. The filters Show, Tag and Threshold stand there. The Sort page stands there too. Clear filters stands there while a filter or a category chip is on.
- Select, the bulk actions, Duplicate, Delete, Import, Export, the suggestion switch and the near match switch stay in the panel and in the menu of a row.
- On the review page the panel also holds Add word, Not a mistake, Play and Later. The command line keeps its commands and its fields.
- Arrows move the chosen row. Return opens the edit in the pane. Shift-Command-N adds a word. Command-K opens Actions.
- Escape closes the pane, and leaves an edit before it clears the search. Tab reaches the chips, the pane and its forms.
- VoiceOver reads a row as its word, its category, its heard forms, its tags and its corrections. With Reduce Motion the pane appears without motion.

#### Window width

- The page follows the window width. Row height is two lines.
- The spare width is shared between Word, Category, Heard as and Tags in the drawn proportion 1.2 to 1 to 1.2 to 1, with Corrections fixed and least widths first.
- A column leaves only when the least widths no longer fit. Tags leaves the table first. Heard as leaves next. Category leaves last of the three, and Word and Corrections always stay.
- The Tags least width is one whole chip and the count behind it where a word holds more tags.
- When less than 400 points stand beside the pane, the pane covers the list. The pane opens on a click on a word and on no other choice, so the page opens with no pane.
- Its edge pulls to a remembered width between a least width of 284 points and the width that leaves the list its least room.
- A list the window cuts ends on a whole row over "More below". The page holds from the smallest window to 1920 points wide. It holds at 100, 150 and 200 percent.
- A press on a row of the word pane opens that row ready to use. Heard as takes the cursor at the end of its words, and Category, Tags and Match open their lists.

### Limits

- Private mode records nothing. Live drafts and the command line preview record nothing.
- A sentence whose line no longer holds the word drops out.
- Counts start on the day the table first stands in the database. Older meetings have no count. The page says that day in the foot and in the pane.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/dictionary-view.swift` | Code | line 53: DictionaryView renders the page, its bar, the grouped table, the actions and the keys |
| `native/sources/native-app/dictionary-word-detail-view.swift` | Code | line 18: DictionaryWordDetailView draws the pane with the heard forms, the sentences and the edit of one word |
| `native/sources/native-app/dictionary-page-model.swift` | Code | line 51: DictionaryPageModel builds the grouped index, the counts and the sentences once per change |
| `native/sources/native-app/dictionary-list-layout.swift` | Code | line 892: DictionaryColumns plans the columns of the grouped table, and DictionaryPageCopy holds its words |
| `native/sources/native-app/dictionary-browser-views.swift` | Code | line 39: DictionaryBrowserState keeps the shared page state, the open drafts and the bulk calls beside it |
| `native/sources/native-app/design-system/molecules/choice-chip.swift` | Code | line 12: TranscriberChoiceChip draws one choice of a row of choices |
| `native/sources/transcriber-core/dictionary-groups.swift` | Code | line 122: DictionaryGroups builds the groups by written word, their sorts and the edit draft of a word |
| `native/sources/transcriber-core/dictionary-correction-log.swift` | Code | line 235: DictionaryCorrectionWriter writes the local record of corrections off the main thread |
| `native/sources/transcriber-core/dictionary-sentences.swift` | Code | line 119: dictionarySentences reads the sentences of one word from the stored transcripts |
| `native/sources/transcriber-core/custom-word-matcher.swift` | Code | line 17: CustomWord carries its optional category |
| `native/sources/transcriber-core/custom-word-dictionary.swift` | Code | line 16: CustomWordDictionaryCodec keeps the category in import and export |
| `native/sources/transcriber-core/dictation-store.swift` | Code | line 144: migrateIfNeeded runs the migration of the correction table in its chain |
| `native/sources/native-app/controller.swift` | Code | line 8905: DictionaryCorrectionWriter records the corrections of saved meetings and dictations |
| `native/sources/native-app/dashboard-root-view.swift` | Code | line 1138: DictionaryView takes the `dictionary` destination |
| `native/sources/native-app/sidebar-order.swift` | Code | line 582: Dictionary names the destination and gives it a sidebar icon |
| `native/tests/transcriber-tests/dictionary-words-tests.swift` | Test | Checks grouping, sorts, category counts, search, the category coding and the edit of a word |
| `native/tests/transcriber-tests/dictionary-correction-log-tests.swift` | Test | Checks the migration, the record, its cleanup and the sentences |
| `native/tests/transcriber-tests/dictionary-browser-tests.swift` | Test | Checks search, filters, sort order and the count labels of the entries |
| `native/tests/transcriber-tests/dictionary-table-tests.swift` | Test | Checks sorting, saving, the keys and the narrow window of the table |
| `native/tests/transcriber-tests/dictionary-cli-write-tests.swift` | Test | Checks that a command line edit keeps the category |
| `native/tests/transcriber-tests/dictionary-cli-read-tests.swift` | Test | Checks the read commands of the dictionary |
| `manual-testing-playbook/dictionary/dictionary-screen.md` | Playbook | Tries adding two words, editing one in its pane with a category and a tag, then sorting and filtering the list |

Origin: fork-changed (dictionary-sort-filter-tags)

### Related

- [Import and export the dictionary](#import-and-export-the-dictionary)
- [Dictionary search, sort and filters](#dictionary-search-sort-and-filters)

---

## Import and export the dictionary

Use Import and export to save the word list as a file and load one back.

### How it works

#### Running an import or export

- The action panel of the "Dictionary" screen offers "Import dictionary…" and "Export dictionary…" in the untitled file section after the Dictionary section. You use them to save the word list as a file and to load one back.
- In this fork, an import reports how many matching thresholds it adjusted and why a file cannot be read.
- Press Command-K on the "Dictionary" screen and choose "Import dictionary…", or press Shift-Command-I. The open panel is titled "Import Skilled Transcriber Dictionary", accepts a JSON file and returns one URL.
- The app reads the file in a detached task, merges the entries into `customWords` and saves the config.
- "Export dictionary…", or Command-E, opens a save panel titled "Export Skilled Transcriber Dictionary" with `transcriber-dictionary.json` as the file name.
- While an operation runs, both actions are disabled and the action bar reads "Importing…" or "Exporting…".

#### The file and the merge

- The decoder accepts a portable JSON array of entries or an app config object with a `custom_words` array.
- The exported file is a pretty-printed array of portable entries that can carry `word`, `replacement`, `matching_threshold`, `added_at`, `tags` and `category`, and it leaves out app identifiers.
- A merge keeps the stored identifier of an updated entry and adds a new one for a new entry.
- An omitted replacement keeps the stored replacement, an empty replacement clears it and imported tags join the stored tags.
- An imported category replaces the stored one. An omitted category keeps it.
- The result counts added, updated and skipped entries.

#### The result alert

- When the work ends, an alert titled "Dictionary" shows one message.
- A successful import reports the counts of new and updated entries, plus skipped entries when some were skipped.
- If nothing changed, the message is "All dictionary entries were already present." or, for an empty file, "The selected dictionary did not contain any entries."
- When the save worked and the decoder moved thresholds into the 70% to 95% range, the message also gives how many it adjusted.

### Limits

- A save that fails says the entries stay active until Skilled Transcriber quits.
- A file that `CustomWordDictionaryCodec` cannot parse reports "The file is not valid JSON.", "The file is not a valid Skilled Transcriber dictionary." or "Entry N has a missing or invalid <field>." when one entry is malformed. N is the 1-based entry index and the field is "entry", "word", "replacement" or "matching_threshold".

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/dictionary-file-operations.swift` | Code | line 8: DictionaryFileOperation declares the importing and exporting states |
| `native/sources/transcriber-core/custom-word-dictionary.swift` | Code | line 16: CustomWordDictionaryCodec decodes, merges and encodes the portable dictionary |
| `native/sources/native-app/dictionary-view.swift` | Code | line 1852: importDictionary opens the open panel and starts the import |
| `native/sources/native-app/app-state.swift` | Code | line 435: dictionaryFileOperation stores the running file operation |
| `native/tests/transcriber-tests/dictionary-file-operations-tests.swift` | Test | Checks import merging, export content, reported thresholds and a failed save |
| `native/tests/transcriber-tests/custom-word-dictionary-tests.swift` | Test | Checks the portable array, the config shape and merge rules |
| `manual-testing-playbook/dictionary/dictionary-import-export.md` | Playbook | Tries exporting the word list to a JSON file and importing it back after one word is deleted |

Origin: fork-changed (dictionary-threshold-and-import-diagnostics)

### Related

- [Dictionary screen](#dictionary-screen)
- [Dictionary bulk actions](#dictionary-bulk-actions)

---

## Dictionary search, sort and filters

Use search, the category chips and the filters to narrow the word list to a few words, and the column headings or the Sort page to change their order.

### How it works

#### Search

- The page bar holds the view switch, the search field and the category chips. The headings of the grouped table sort by Word, Category, Heard as, Tags and Corrections.
- The search field is the shared page bar search field with the placeholder "Search words…". It shortens to "Search" when the row leaves no room for more.
- A clear button stands in the field while it holds text.
- Search folds case and diacritics. It matches the written word and every heard form of it. The matched text is tinted in the Word cell and in the Heard as cell.
- A blank search matches every word. Escape clears the search when no edit holds the keyboard.

#### Chips and filters

- The category chips read "All", "Company", "Person", "Product" and "Term" with their counts. A chip "No category" stands there too when a word has no category. One chip is chosen at a time.
- While a filter of the Actions panel is on, a chip with an x stands beside them. It names the filters and clears them.
- The filters of the Actions panel are "Show", "Tag" and "Threshold". "Show" offers "All words", "With replacement" and "Plain words".
- "Tag" offers "All tags", "Untagged" and each tag with its count.
- "Threshold" offers "Any threshold", "Strict, above 85%", "Default, 85%" and "Loose, below 85%" and compares each entry with `defaultThresholdPercent`.
- A group stays in the list while one of its forms passes the filters.
- Clear filters stands in Actions while a filter or a category chip is on. It keeps the sort and clears the filters and the category chip.

#### Sorting

- The headings sort the grouped list by Word, Category, Heard as, Tags and Corrections. A click on a heading sorts by it and a second click reverses it. The sorted heading shows a small arrow.
- Text columns start A to Z. Corrections starts with the most corrections.
- A word without a category goes last in a category sort in either direction. A word without a heard form goes last in a heard form sort in either direction. A word without tags goes last in a tags sort in either direction.
- Words equal in the sorted column keep the order of the dictionary. Letter sorts ignore case and diacritics.
- The Sort page in Actions offers every sort in both directions with a check on the one in use, and the done sentence for each, such as "Word, A to Z" or "Corrections, Most first".
- The default sort is Added, newest first. It stands by the newest form of each word.

#### Empty results and memory

- An empty result shows "No words match" with the search text when a search emptied the list. It offers to clear the search, the filters or both.
- The query, the category chip and the sort live in `DictionaryBrowserState`, so they survive leaving the screen.
- The command line keeps its four sort names for entries. They map onto the same sort of entries.

### Limits

- None of this changes the stored words.
- The default sort, Added, is not a column of the table.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-core/dictionary-browser.swift` | Code | line 125: DictionaryQuery holds the search text and the entry filters |
| `native/sources/transcriber-core/dictionary-groups.swift` | Code | line 122: DictionaryGroups builds the groups, their sorts and their category counts |
| `native/sources/native-app/dictionary-page-model.swift` | Code | line 51: DictionaryPageModel builds the groups and counts once and filters them per keystroke |
| `native/sources/native-app/dictionary-view.swift` | Code | line 1582: filterActions builds the Show, Tag, Threshold and Sort pages of Actions |
| `native/sources/native-app/dictionary-view.swift` | Code | line 761: headerButton draws a sortable heading of the grouped table |
| `native/sources/native-app/dictionary-list-layout.swift` | Code | line 892: DictionaryColumns plans the widths of the grouped table |
| `native/sources/native-app/dictionary-browser-views.swift` | Code | line 39: DictionaryBrowserState keeps the query, the page, the category and the sort |
| `native/tests/transcriber-tests/dictionary-browser-tests.swift` | Test | Checks search, sort order, each filter, combined filters and clearing |
| `native/tests/transcriber-tests/dictionary-list-layout-tests.swift` | Test | Checks that the search tint covers the same text in a word and its replacement that the filter matched |
| `native/tests/transcriber-tests/dictionary-table-tests.swift` | Test | Checks sorting by every column with missing values last and the header click direction |
| `native/tests/transcriber-tests/dictionary-words-tests.swift` | Test | Checks the grouped sorts, the category counts and the search over word and forms |
| `manual-testing-playbook/dictionary/dictionary-search-sort.md` | Playbook | Tries a search, a column header, the Sort page and a filter, then clears them |

Origin: fork-added (dictionary-sort-filter-tags)

### Related

- [Dictionary tags](#dictionary-tags)
- [Dictionary screen](#dictionary-screen)

---

## Dictionary tags

Use tags to group the words of the dictionary. A word can carry several tags, and the Tag page in Actions narrows the list to one tag.

### How it works

#### Tags in the pane and the table

- In the edit pane tags stand under each heard form beside its match strength. The pane holds them per form.
- The table has a Tags column between Heard as and Corrections. Whole tags of the word stand there in the shared tag shape and the rest behind a count such as +2, which takes a hover plate under the pointer.
- The full names stand in the cell help and the spoken row, and the heading sorts by the tags with untagged words last.
- The pane shows every tag of the shown form, while it reads and while it is edited. Each tag has its cross inside, the tags wrap on the edge of the other values and "Add tag" stands after them.

#### The tag picker

- "Add tag…" opens the tag picker. Its "Search or create a tag" field takes the keyboard when the picker opens.
- Rows under "On this word" carry the value "Remove" and remove a tag from the word. Rows under "Existing tags" reuse a tag that another word carries.
- The "Create tag “<name>”" row adds the typed name as a new tag. The new word row's Tags field opens that picker directly.

#### Tags from the keyboard

- In the action panel the "Tags" submenu (Command-T) holds a checkable row per tag, so Return on a row adds or removes that tag on every form of the word, and its "Add tag…" row opens the tag picker.
- The same work runs from the keyboard in Command-K. The "Tags" submenu (Command-T) lists every existing tag with a check mark on the ones the word carries, so Return on a row toggles that tag, and ends with "Add tag…", which opens the popover.
- With words marked, "Add tag to N words" (Command-T) opens a page of the existing tags plus "New tag…" and tags every marked word.

#### Names and counts

- Adding trims whitespace and drops duplicates that differ only by case. `normalizedTags` performs that cleanup for every tag a word receives.
- When the tag already exists in a different case, `canonicalTag` reuses that spelling.
- The Tag page in Actions offers "All tags", "Untagged" and each tag with its count from `tagCounts`. Choosing a tag narrows the list to the words that carry it.

### Limits

- A tag may carry any name. One called "all", "untagged" or "new" stays its own choice in the panel's Tag page and Tags submenu, apart from the fixed rows "All tags", "Untagged" and "Add tag…".

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/dictionary-view.swift` | Code | line 2159: DictionaryTagsCell shows the tags or their count and the plus that opens the Tags panel |
| `native/sources/native-app/dictionary-browser-views.swift` | Code | line 247: DictionaryTagPickerPanel shows the tag picker panel that adds, removes and creates tags on one word |
| `native/sources/native-app/dictionary-browser-views.swift` | Code | line 91: addTag writes a tag to the selected words through the controller |
| `native/sources/transcriber-core/dictionary-browser.swift` | Code | line 251: tagCounts spells each tag once and counts its words |
| `native/sources/transcriber-core/dictionary-browser.swift` | Code | line 273: canonicalTag reuses an existing tag spelling |
| `native/sources/transcriber-core/custom-word-metadata.swift` | Code | line 8: normalizedTags cleans and deduplicates tags |
| `native/sources/native-app/dictionary-view.swift` | Code | line 1906: DictionaryGroupRow draws a word row and hosts its tag editor for the tags of every form |
| `native/sources/native-app/dictionary-list-layout.swift` | Code | line 1020: DictionaryActionIDs keeps the ids of the panel's tag pages apart from any tag name |
| `native/tests/transcriber-tests/dictionary-browser-tests.swift` | Test | Checks tag counts, case-insensitive matching and spelling reuse in tag edits |
| `native/tests/transcriber-tests/dictionary-list-layout-tests.swift` | Test | Checks that tags named all, untagged or new leave every id of the tag pages unique |
| `manual-testing-playbook/dictionary/dictionary-tags.md` | Playbook | Tries adding a tag to one word, narrowing the list by that tag and creating a tag named all |

Origin: fork-added (dictionary-sort-filter-tags)

### Related

- [Dictionary search, sort and filters](#dictionary-search-sort-and-filters)
- [Dictionary bulk actions](#dictionary-bulk-actions)

---

## Dictionary bulk actions

Use bulk actions to mark several words at once and tag them, set their match strength or delete them in one step. Command-click or Shift-click marks words, and the action bar turns into a bulk bar for them.

### How it works

#### Marking words

- A plain click selects one word. Command-click marks or unmarks a word, and the first Command-click also marks the word that was selected. Shift-click marks the run from the last clicked word.
- "Select" in the action panel, or Shift-Command-Return, marks or unmarks the word under the cursor, so arrows and that key build a selection word by word.
- "Select all shown words" in the panel, or Command-A while the search field or the panel query is empty, marks every word the search and filters show.
- Every line draws its mark box at all times, so marking never moves a column. A click in the box marks that word alone and keeps the other marks, and opens no pane.
- The header box shows a tick when every shown word is marked and a dash when some are, and it marks or clears the shown words only.
- A marked word carries a lighter plate than the word under the cursor, so the two read apart.

#### The bulk bar

- While words are marked, the action bar reads "3 selected" with "Clear" (Escape), "Delete…" in coral, "Add tag", "Set match" (Return key cap), then "Ask" (Command-J) and "Actions" (Command-K).
- A page too narrow for that bar folds its actions into Actions, where the panel holds the same commands for the marked words. Nothing on the page runs past the window edge then.
- The drawn words leave the count to the bar context, "3 selected", and VoiceOver reads the delete item as "Delete 3 words".
- "Set match" offers the presets "Strict, 95%", "Default, 85%" and "Loose, 75%" and gives all marked words that value.
- "Add tag" opens the tag editor and applies the entered tag to all of them. Return opens the "Set match" choices instead of editing one word, so the marks stay.
- The action panel offers "Select" or "Deselect" for the word under the cursor, "Select all shown words" while some are unmarked, the same actions for the marked words, and "Clear selection".

#### Delete

- "Delete…" opens a confirmation dialog. `deleteTitle` gives the dialog a title that matches the number of selected words.
- The message says the words leave the dictionary and suggests exporting first. Confirming removes the selected words from `customWords` and clears the selection.
- `DictionaryEdits` holds the tag, tag removal and delete edits that the controller applies.

### Limits

- Bulk actions apply only to words the current filters show, so a word hidden by a filter leaves the selection that the actions use.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-core/dictionary-browser.swift` | Code | line 294: DictionaryEdits applies tag additions, tag removals and deletions to a set of words |
| `native/sources/transcriber-core/dictionary-browser.swift` | Code | line 284: effectiveSelection limits the selection to the visible words |
| `native/sources/transcriber-core/dictionary-browser.swift` | Code | line 288: deleteTitle builds the confirmation title from the selected count |
| `native/sources/native-app/dictionary-browser-views.swift` | Code | line 86: removeCustomWords writes the removal through the controller |
| `native/sources/native-app/dictionary-view.swift` | Code | line 1751: bulkBar shows the marked count with Clear, Delete, Add tag and Set match, folded into Actions on a narrow page |
| `native/sources/native-app/dictionary-list-layout.swift` | Code | line 283: clicked turns a click with Command or Shift into the marked set |
| `native/sources/native-app/dictionary-view.swift` | Code | line 53: DictionaryView holds the marked words and the delete confirmation |
| `native/tests/transcriber-tests/dictionary-browser-tests.swift` | Test | Checks selection limits, tag edits, deletions and the count labels |
| `native/tests/transcriber-tests/dictionary-list-layout-tests.swift` | Test | Checks click marking, the bulk threshold and the Escape order |
| `manual-testing-playbook/dictionary/dictionary-bulk-actions.md` | Playbook | Tries marking two words, giving them one tag and deleting them after one confirmation |

Origin: fork-added (dictionary-sort-filter-tags)

### Related

- [Dictionary tags](#dictionary-tags)
- [Dictionary search, sort and filters](#dictionary-search-sort-and-filters)
