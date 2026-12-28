---
title: "Dictionary search, sort and filters"
description: "The Dictionary page narrows the grouped word list with search text, a category chip and the Show, Tag and Threshold filters, then sorts it by a column heading or the Sort page."
trigger_phrases:
  - "dictionary search, sort and filters"
  - "search dictionary"
  - "sort dictionary"
  - "filter words by tag"
version: 1.1.0.0
---

# Dictionary search, sort and filters

## 1. OVERVIEW

The Dictionary page narrows the word list with search text and a category chip. It narrows it further with the Show, Tag and Threshold filters in Actions. The column headings sort it. The Sort page in Actions offers the same sorts by name.

The page bar holds the view switch, the search field and the category chips. The headings of the grouped table sort by Word, Category, Heard as, Tags and Corrections. None of this changes the stored words.

---

## 2. HOW IT WORKS

The search field is the shared page bar search field with the placeholder "Search words…". It shortens to "Search" when the row leaves no room for more. A clear button stands in the field while it holds text. Search folds case and diacritics. It matches the written word and every heard form of it. The matched text is tinted in the Word cell and in the Heard as cell. A blank search matches every word. Escape clears the search when no edit holds the keyboard.

The category chips read "All", "Company", "Person", "Product" and "Term" with their counts. A chip "No category" stands there too when a word has no category. One chip is chosen at a time. While a filter of the Actions panel is on, a chip with an x stands beside them. It names the filters and clears them.

The filters of the Actions panel are "Show", "Tag" and "Threshold". "Show" offers "All words", "With replacement" and "Plain words". "Tag" offers "All tags", "Untagged" and each tag with its count. "Threshold" offers "Any threshold", "Strict, above 85%", "Default, 85%" and "Loose, below 85%" and compares each entry with `defaultThresholdPercent`. A group stays in the list while one of its forms passes the filters. Clear filters stands in Actions while a filter or a category chip is on. It keeps the sort and clears the filters and the category chip.

The headings sort the grouped list by Word, Category, Heard as, Tags and Corrections. A click on a heading sorts by it and a second click reverses it. The sorted heading shows a small arrow. Text columns start A to Z. Corrections starts with the most corrections. A word without a category goes last in a category sort in either direction. A word without a heard form goes last in a heard form sort in either direction. A word without tags goes last in a tags sort in either direction. Words equal in the sorted column keep the order of the dictionary. Letter sorts ignore case and diacritics. The Sort page in Actions offers every sort in both directions with a check on the one in use, and the done sentence for each, such as "Word, A to Z" or "Corrections, Most first". The default sort is Added, newest first. It stands by the newest form of each word. It is not a column of the table.

An empty result shows "No words match" with the search text when a search emptied the list. It offers to clear the search, the filters or both. The query, the category chip and the sort live in `DictionaryBrowserState`, so they survive leaving the screen. The command line keeps its four sort names for entries. They map onto the same sort of entries.

---

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-core/dictionary-browser.swift` | Shared | line 125: DictionaryQuery holds the search text and the entry filters |
| `native/sources/transcriber-core/dictionary-groups.swift` | Shared | line 122: DictionaryGroups builds the groups, their sorts and their category counts |
| `native/sources/native-app/dictionary-page-model.swift` | Handler | line 51: DictionaryPageModel builds the groups and counts once and filters them per keystroke |
| `native/sources/native-app/dictionary-view.swift` | Handler | line 1559: filterActions builds the Show, Tag, Threshold and Sort pages of Actions |
| `native/sources/native-app/dictionary-view.swift` | Handler | line 728: headerButton draws a sortable heading of the grouped table |
| `native/sources/native-app/dictionary-list-layout.swift` | Handler | line 889: DictionaryColumns plans the widths of the grouped table |
| `native/sources/native-app/dictionary-browser-views.swift` | Handler | line 39: DictionaryBrowserState keeps the query, the page, the category and the sort |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/dictionary-browser-tests.swift` | Automated test | Checks search, sort order, each filter, combined filters and clearing |
| `native/tests/transcriber-tests/dictionary-list-layout-tests.swift` | Automated test | Checks that the search tint covers the same text in a word and its replacement that the filter matched |
| `native/tests/transcriber-tests/dictionary-table-tests.swift` | Automated test | Checks sorting by every column with missing values last and the header click direction |
| `native/tests/transcriber-tests/dictionary-words-tests.swift` | Automated test | Checks the grouped sorts, the category counts and the search over word and forms |

---

## 4. SOURCE METADATA

- Group: Dictionary
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `dictionary/dictionary-search-sort.md`
- Origin: fork-added (dictionary-sort-filter-tags)

Related references:
- [dictionary-tags.md](dictionary-tags.md) - Dictionary tags
- [dictionary-screen.md](dictionary-screen.md) - The Dictionary screen
