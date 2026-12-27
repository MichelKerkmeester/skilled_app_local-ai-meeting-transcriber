---
title: "Word replacements"
description: "A dictionary entry holds the word to match and the text that should replace it."
trigger_phrases:
  - "word replacements"
  - "dictionary replacement"
  - "write as field"
  - "custom word target"
version: 1.0.0.0
---

# Word replacements

## 1. OVERVIEW

A dictionary entry holds the word to match and the text that should replace it.

A person fills the "Write as" field in the new word row or edits the written word in the pane when the saved spelling differs from what transcription writes. An entry without a replacement still forces the saved spelling.

---

## 2. HOW IT WORKS

`CustomWord` stores `word`, an optional `replacement` and `matchingThreshold`, beside fields that other features use. `targetWord` returns the replacement when one exists and the word otherwise. `CustomWordMatcher` writes `targetWord` over the matched words.

The pane edits one word. It holds the written word, the category and each heard form with its spelling, its match strength and its tags. Save writes the whole edit in one change and keeps the ids of the forms. An emptied heard form is refused. A form whose spelling equals the written word stays a plain word while it was plain before. The new word row above the table takes a word and its replacement. Leaving its Write as field blank saves the word with no replacement.

`CustomWordDictionaryCodec` merges an imported entry by its normalized word. In this fork an import without a replacement keeps the existing one. An import with an empty replacement clears it, so the matcher removes the matched word. `encode` writes `replacement` only for entries that have one.

---

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-core/custom-word-matcher.swift` | Shared | line 17: CustomWord holds the match word and the optional replacement |
| `native/sources/transcriber-core/dictionary-groups.swift` | Shared | `DictionaryGroupDraft` holds the edit of one word and saves it in one change |
| `native/sources/native-app/dictionary-list-layout.swift` | Handler | `DictionaryTable.applying` turns one saved cell into the entry to store |
| `native/sources/native-app/dictionary-list-layout.swift` | Handler | `DictionaryEditDraft` turns the fields into the entry to store |
| `native/sources/native-app/controller.swift` | Handler | `addCustomWord` and `updateCustomWord` store the entry |
| `native/sources/transcriber-core/custom-word-dictionary.swift` | Shared | `merge` and `encode` keep replacements across import and export |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/custom-word-matcher-tests.swift` | Automated test | Checks that a missing replacement uses the saved word |
| `native/tests/transcriber-tests/custom-word-dictionary-tests.swift` | Automated test | Checks the merge rules for a missing replacement and for an empty one |

---

## 4. SOURCE METADATA

- Group: Dictionary
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `dictionary/replacements.md`
- Origin: fork-changed (dictionary-threshold-and-import-diagnostics)

Related references:
- [word-matching.md](word-matching.md) - Custom word matching
- [matching-threshold.md](matching-threshold.md) - Matching threshold
