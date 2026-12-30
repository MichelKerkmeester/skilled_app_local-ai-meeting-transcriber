---
title: "Dictionary screen"
description: "The Dictionary destination lists one row per written word with its category, its heard forms and its correction count, and a pane shows the sentences of meetings."
trigger_phrases:
  - "dictionary screen"
  - "dictionary destination"
  - "custom words list"
  - "edit dictionary words"
  - "dictionary table"
version: 1.1.0.0
---

# Dictionary screen

## 1. OVERVIEW

The Dictionary destination lists saved words as one row per written word. Each row shows a check box, the word, its category, the forms it is heard as, its tags and how often it corrected a saved transcript. The pane beside the list shows the chosen word with its sentences from meetings. A person can add a word, edit a word in the pane, tag words, sort and filter the list and delete words.

A person opens the page from the "Dictionary" item in the sidebar. Every change goes through the controller. The controller writes the word list into the app config. The correction counts come from a local table in the database. That table holds no sentence.

---

## 2. HOW IT WORKS

The page bar holds the view switch "All words" and "To review" with their counts. It also holds the search field. The category chips stand at the right of the bar. They read "All", "Company", "Person", "Product" and "Term" with their counts. A chip "No category" stands there too when a word has no category. One chip is chosen at a time. Search matches the written word and every heard form. The view switch takes its own line in the narrowest page. The chips wrap below the search when the page is narrow. With no word and nothing to review, the row of views, search and chips does not show.

The table has five columns. They are "Word", "Category", "Heard as", "Tags" and "Corrections". The headings sort the list. A second click on a heading reverses the order. Words without a category stand last in a category sort. Words without a heard form stand last in a heard form sort. Words without tags stand last in a tags sort.

The Tags cell draws whole flat badges to the column width. The tags behind the width stand behind a count such as +2. The count takes a hover plate under the pointer. The full names stand in the cell help and in the spoken row. A word without tags leaves the cell empty. A word without a category reads No category in its cell.

Every row carries a check box at all times. A press on a row box marks that word alone and opens no pane. A press elsewhere in the row chooses the word as before. The header box shows a tick when every shown word is marked and a dash when some are. It marks or clears the shown words only, so a word a search or a filter hides keeps its mark. A new list starts with the newest word first. The newest of its forms decides its place. The foot of the page reads the count of words and of corrections. It also reads the day counting began. An example is "7 words · 98 corrections since 26.12.2026".

Entries that share a written word stand in one row. The match ignores case. Heard as lists the heard forms with commas. A plain word has no heard form and the cell stays empty. Each heard form keeps its own entry. It keeps its match strength, its tags and its date. The pane shows them form by form.

A word has an optional category. The choices are Company, Person, Product and Term, and a word without one reads No category in the table, the pane and the edit menu. No model guesses it. The category stands in the config file. It stands in export and import too. A command line edit keeps it. A config without a category opens with no category.

The pane follows the chosen row. It shows the word and its category. Under them it reads the count of corrections and the last use. It reads the day counting began too. A word without corrections reads "0 corrections since" with that day, in the short wording of the page foot. The Details section shows Category and Tags rows and the Matching section shows Heard as and Match rows, each row one button over the panel width with a hover plate. A hairline stands under the head and between the groups, and a Tags value draws as tag chips. With several heard forms chips choose which one the rows stand on and an add chip adds another. A press on a row opens the edit on that field. The section "In your meetings" shows up to five sentences. Each sentence shows the meeting title and its date. The sentence holds the written word marked. Under it stands the heard form struck through. A click on the title opens the meeting at that line. A meeting without line times shows its title alone. Edit stands at the head beside the close button, and the panel edge pulls to a width the page remembers.

Edit changes the written word, the category and each heard form. The written word is a field in the title place, and Category, Tags, Heard as and Match stand as fields beside their labels in the reading rows, for the heard form the chips choose. A form can be added or removed. Cancel and Save stand once at the head beside the cross while the pane edits, and the page bar holds none beside it. Save writes all of it in one change. An edit that cannot be saved keeps its words and reason. Leaving the page keeps an open edit and its typed words; returning restores it with its reason, and nothing is written until Save. A search or filter that hides the edited word leaves its pane open with Save and Cancel. The ids of the forms stay the same. Deleting a word removes all its forms. The confirmation names their count.

Each replacement in a saved meeting or dictation writes one row to the local correction table. A row holds the id of the word entry, the heard form, the written form, the source and the line time. It holds no sentence. The pane reads the sentence back from the stored transcript. A sentence whose line no longer holds the word drops out. A retranscription replaces the rows of its meeting. Private mode records nothing. Deleting a meeting or a dictation removes its rows. Clear removes them too. Live drafts and the command line preview record nothing.

Counts start on the day the table first stands in the database. Older meetings have no count. The page says that day in the foot and in the pane.

Add word keeps its insertion row. A typed new word row returns after another page is visited and nothing is stored until Return or Save. Return adds the word and keeps the row ready for the next one. The floating suggestion card with Add and Ignore stays as before. The "To review" view holds the queue of waiting suggestions and the one open suggestion with its sentence, its sound, the field "Should be", the categories and the answers "Add word", "Not a mistake" and "Later". The bar counts the answers given today. The Accessibility permission prompt stays. The empty state and the nothing found state stay too.

Command-K opens the Actions panel. It holds the word actions and the page actions. The filters Show, Tag and Threshold stand there. The Sort page stands there too. Clear filters stands there while a filter or a category chip is on. Select, the bulk actions, Duplicate, Delete, Import, Export, the suggestion switch and the near match switch stay in the panel and in the menu of a row. On the review page the panel also holds Add word, Not a mistake, Play and Later. The command line keeps its commands and its fields.

Arrows move the chosen row. Return opens the edit in the pane. Shift-Command-N adds a word. Command-K opens Actions. Escape closes the pane, and leaves an edit before it clears the search. Tab reaches the chips, the pane and its forms. VoiceOver reads a row as its word, its category, its heard forms, its tags and its corrections. With Reduce Motion the pane appears without motion.

The page follows the window width. Row height is two lines. The spare width is shared between Word, Category, Heard as and Tags in the drawn proportion 1.2 to 1 to 1.2 to 1, with Corrections fixed and least widths first. A column leaves only when the least widths no longer fit. Tags leaves the table first. Heard as leaves next. Category leaves last of the three, and Word and Corrections always stay. The Tags least width is one whole chip and the count behind it where a word holds more tags. When less than 400 points stand beside the pane, the pane covers the list. The pane opens on a click on a word and on no other choice, so the page opens with no pane. Its edge pulls to a remembered width between a least width of 284 points and the width that leaves the list its least room. A list the window cuts ends on a whole row over "More below". The page holds from the smallest window to 1920 points wide. It holds at 100, 150 and 200 percent.

A press on a row of the word pane opens that row ready to use. Heard as takes the cursor at the end of its words, and Category, Tags and Match open their lists.

---

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/dictionary-view.swift` | Handler | line 53: DictionaryView renders the page, its bar, the grouped table, the actions and the keys |
| `native/sources/native-app/dictionary-word-detail-view.swift` | Handler | line 18: DictionaryWordDetailView draws the pane with the heard forms, the sentences and the edit of one word |
| `native/sources/native-app/dictionary-page-model.swift` | Handler | line 51: DictionaryPageModel builds the grouped index, the counts and the sentences once per change |
| `native/sources/native-app/dictionary-list-layout.swift` | Handler | line 892: DictionaryColumns plans the columns of the grouped table, and DictionaryPageCopy holds its words |
| `native/sources/native-app/dictionary-browser-views.swift` | Handler | line 39: DictionaryBrowserState keeps the shared page state, the open drafts and the bulk calls beside it |
| `native/sources/native-app/design-system/molecules/choice-chip.swift` | Shared | line 12: TranscriberChoiceChip draws one choice of a row of choices |
| `native/sources/transcriber-core/dictionary-groups.swift` | Shared | line 122: DictionaryGroups builds the groups by written word, their sorts and the edit draft of a word |
| `native/sources/transcriber-core/dictionary-correction-log.swift` | Shared | line 235: DictionaryCorrectionWriter writes the local record of corrections off the main thread |
| `native/sources/transcriber-core/dictionary-sentences.swift` | Shared | line 119: dictionarySentences reads the sentences of one word from the stored transcripts |
| `native/sources/transcriber-core/custom-word-matcher.swift` | Shared | line 17: CustomWord carries its optional category |
| `native/sources/transcriber-core/custom-word-dictionary.swift` | Shared | line 16: CustomWordDictionaryCodec keeps the category in import and export |
| `native/sources/transcriber-core/dictation-store.swift` | Shared | line 144: migrateIfNeeded runs the migration of the correction table in its chain |
| `native/sources/native-app/controller.swift` | Handler | line 8902: DictionaryCorrectionWriter records the corrections of saved meetings and dictations |
| `native/sources/native-app/dashboard-root-view.swift` | Handler | line 1142: DictionaryView takes the `dictionary` destination |
| `native/sources/native-app/sidebar-order.swift` | Shared | line 582: Dictionary names the destination and gives it a sidebar icon |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/dictionary-words-tests.swift` | Automated test | Checks grouping, sorts, category counts, search, the category coding and the edit of a word |
| `native/tests/transcriber-tests/dictionary-correction-log-tests.swift` | Automated test | Checks the migration, the record, its cleanup and the sentences |
| `native/tests/transcriber-tests/dictionary-browser-tests.swift` | Automated test | Checks search, filters, sort order and the count labels of the entries |
| `native/tests/transcriber-tests/dictionary-table-tests.swift` | Automated test | Checks sorting, saving, the keys and the narrow window of the table |
| `native/tests/transcriber-tests/dictionary-cli-write-tests.swift` | Automated test | Checks that a command line edit keeps the category |
| `native/tests/transcriber-tests/dictionary-cli-read-tests.swift` | Automated test | Checks the read commands of the dictionary |

---

## 4. SOURCE METADATA

- Group: Dictionary
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `dictionary/dictionary-screen.md`
- Origin: fork-changed (dictionary-sort-filter-tags)

Related references:
- [dictionary-import-export.md](dictionary-import-export.md) - Import and export the dictionary
- [dictionary-search-sort.md](dictionary-search-sort.md) - Dictionary search, sort and filters
