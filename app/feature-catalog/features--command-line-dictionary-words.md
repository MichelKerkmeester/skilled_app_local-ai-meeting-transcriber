---
title: "Skilled Transcriber app: Command line, dictionary words"
description: "Feature catalog for the command line category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "show a dictionary word"
  - "transcriber-cli dictionary show"
  - "find a custom word by id"
  - "look up a dictionary word"
  - "add dictionary words"
  - "transcriber-cli dictionary add"
  - "add a custom word from the command line"
  - "write the dictionary while Skilled Transcriber runs"
  - "edit dictionary words"
  - "transcriber-cli dictionary edit"
  - "rename a custom word"
  - "change a dictionary threshold"
  - "remove dictionary words"
  - "transcriber-cli dictionary remove"
  - "delete a custom word"
  - "remove a word from the dictionary"
---

# Skilled Transcriber app: Command line, dictionary words

[All features](feature-catalog.md) · [Show a dictionary word](#show-a-dictionary-word) · [Add dictionary words](#add-dictionary-words) · [Edit dictionary words](#edit-dictionary-words) · [Remove dictionary words](#remove-dictionary-words)

---

## Show a dictionary word

Use this to read one word of the dictionary. An agent reads it to check one word before it edits or removes it. The command is read-only and writes nothing.

**Example:** `transcriber-cli dictionary show "  CAIVEX "`

### How it works

- `transcriber-cli dictionary show <word-or-id>` takes one argument, an id or a word text.
- `DictionaryCLI.resolve` takes the id first, and an id matches with case ignored.
- Otherwise it compares the text by the key the dictionary import merges on, with case and runs of spaces ignored, so `caivex` finds `Caivex`.
- The payload carries `word` with `id`, `word`, `replacement`, `thresholdPercent`, `tags` and `addedAt`, and `dictionaryState` and `usesBuiltInDefault` as `dictionary list` gives them.
- The command reads only the `custom_words` key of config.json.
- When the stored `custom_words` value does not decode, the words searched are the built-in default. A word the default holds, `Skilled Transcriber`, is shown with `dictionaryState` `undecodable` and the warning.

### Limits

- An unknown id or text fails with `not_found` and exit 3. The fix reads "Run `transcriber-cli dictionary list` to see every word with its id, or `transcriber-cli dictionary list --query <text>` to find a word by its text.", because `--query` matches text and never an id.
- Two stored words with the same key fail with `invalid_input` and both ids, so the caller picks one. A blank argument fails with `invalid_input`.
- A missing config.json fails with `not_found`.
- When the stored dictionary does not decode, a word the built-in default does not hold fails with `invalid_input` and exit 4, not `not_found`, which would say the word was never added. The message is "The dictionary stored in config.json cannot be read in full, so this command falls back to the built-in default." and the fix is to restore a backup, since every write is refused.
- Each refusal exits with its own code, and a call the parser refuses exits 4, as `dictionary list` describes.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-cli/dictionary-command.swift` | Code | line 1144: DictionaryShowCommand declares the command and its word or id argument and emits the payload |
| `native/sources/transcriber-cli/dictionary-command.swift` | Code | line 248: show reads the dictionary and builds the payload of one word |
| `native/sources/transcriber-cli/dictionary-command.swift` | Code | line 152: resolve finds a word by id or by its text and refuses a text two words share |
| `native/sources/transcriber-core/custom-word-dictionary.swift` | Code | line 242: normalizedWordKey ignores case and runs of spaces, as the import does |
| `native/tests/transcriber-tests/dictionary-cli-read-tests.swift` | Test | `DictionaryCLIReadTests` checks a word found by id, by an id in upper case and by text, an unknown word with `not_found`, exit 3 and the fix naming both list commands, a text two stored words share refused with both ids, and a dictionary that does not decode refusing a word the default lacks while it still shows a default word |

Origin: fork-added (cli-dictionary)

### Related

- [List the dictionary words](features--command-line-dictionary-tools.md#list-the-dictionary-words) - Lists the words and their ids
- [Edit dictionary words](#edit-dictionary-words) - Changes a word found the same way

---

## Add dictionary words

Use this to add one or more words to the dictionary in config.json, safe while Skilled Transcriber runs. An agent runs `--dry-run` first, shows the operator the change and runs the write only on the operator's yes for that change. The running app takes the new words in, so its next save of any setting keeps them.

**Example:** `transcriber-cli dictionary add Caivex "Zentrabox Arch" --threshold 90 --tag lantern`

### How it works

#### The change

- The caller passes one or more words and may pass `--replacement`, `--threshold`, `--tag` (repeatable) and `--dry-run`.
- `DictionaryCLI.adding` trims each word and refuses a blank one with `invalid_input`.
- `--threshold` takes a whole percent from 70 to 95 and defaults to 85.
- A blank replacement is stored as none.
- Each tag takes the spelling the dictionary already uses, so `client` joins an existing `Client`.
- Each new word gets a new id and the time of the command as its added date.

#### The write

- `DictionaryCLI.commit` reads config.json and refuses every write with `invalid_input` when the stored dictionary does not decode, until a backup is restored.
- A change that leaves the words as they are writes nothing, makes no backup and posts no notice, and `meta.warnings` says "This changes no word, so nothing was written."
- With `--dry-run` the command builds the new file through the same checks as a write and prints the change. It writes nothing and makes no backup.
- `DictionaryConfigFile.write` changes only the bytes of the `custom_words` value, and every other key keeps its exact bytes. It checks that the new file decodes and that no other key changed.
- It first saves the file as it was to `config-backup-<yyyy-MM-dd-HHmmss>.json` beside config.json, with mode 0600 and a `-2`, `-3` or higher numeric suffix when writes share a second. It never overwrites a backup.
- It then replaces config.json atomically with mode 0600, but only when the file still holds the bytes that were read.
- When another writer changed it in between, nothing is written, the backup goes and the command fails with `config_changed` and exit 7. The fix is to run it again.
- After the swap the command posts `com.skilled.transcriber.dictionaryChanged` for immediate delivery, because AppKit holds back a notice for an inactive app. Skilled Transcriber sits in the menu bar, inactive while the command runs in Terminal.
- The running app's `DictionaryExternalChangeRelay` reads the dictionary of the file and applies it the way a Dictionary screen edit does, so the app's next save carries the new words.
- When the app starts, the relay also reads the file once, so a write that landed between the app's first read and the relay's start is taken in too.
- That check compares the words without their ids, so a stored word without an id, which gets a new id on every read, never makes the app save at launch.
- With Skilled Transcriber closed the command reads the file back at once. With Skilled Transcriber running it waits 1.5 seconds and reads it again.
- On a miss, or a file it cannot read back, it applies the change to the file as the app left it and writes once more, with a second backup and `retried: true`. A second miss fails with `config_overwritten` and exit 8.
- The message names the first backup and the file Skilled Transcriber left before the second write, in the folder that holds them, which is the folder of the file config.json points to when config.json is a link. The fix is "Close Skilled Transcriber, then run the command again."
- Every other failure after the first write landed keeps its own code and fix. Its message starts with "This change was written to config.json once and then not found in it when the file was checked." and names the first backup and its folder, so the caller knows the file may hold neither the old list nor the change.
- It then names the step that failed: config.json could not be read back to write the change again, the change was refused when applied to the file as it is now, or the second write failed, which also names the backup that write made.
- The cause keeps its own words after that, so a second write refused with `config_changed`, exit 7, still ends in "nothing was written", which is true of the second write alone.
- A file that cannot be read back after the second write is not reported as a Skilled Transcriber save. The message says the change was written twice and the file could not be read back to check it, names both backups and gives the cause, such as a missing file, a dictionary that does not decode, or a file that changed or could not be read for a moment while the change was checked.

#### The payload

- The payload carries `action`, `dryRun`, `changed`, `written`, `configPath`, `backupPath`, `retryBackupPath`, `transcriberRunning`, `noticePosted`, `retried`, `verified`, `added`, `updated`, `removed`, `before`, `after`, `importSummary`, `dictionaryState` and `usesBuiltInDefault`, and a field with no value is left out of the JSON.
- `verified` is `true` only when the file was read back holding `after`.
- After a confirmed write `dictionaryState` is `stored` and `usesBuiltInDefault` is `false`, because the file now stores the list, while a dry run and a change that writes nothing report the state they read.
- With no `custom_words` key the first write stores Skilled Transcriber's built-in default (the word `Skilled Transcriber`) with the change, and `meta.warnings` says "config.json had no custom_words, so this change was made to Skilled Transcriber's built-in default words, and the result is now stored in config.json."
- To restore, copy a `config-backup-*.json` over config.json while Skilled Transcriber is closed, then reopen Skilled Transcriber.

### Limits

- A word whose key, with case and runs of spaces ignored, an existing word already has fails with `invalid_input`. It names the stored word and its id, and the fix names `dictionary edit <id>`.
- When the list is Skilled Transcriber's built-in default, whose word gets a new id on every read, the fix names the word in single quotes instead, such as `transcriber-cli dictionary edit 'Skilled Transcriber'`, so it can be pasted as printed.
- The same word given twice in one call is refused the same way.
- A `--threshold` value outside 70 to 95 is refused with `invalid_input`, never clamped.
- Each refusal exits with its own code, and a call the parser refuses exits 4, as `dictionary list` describes.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-cli/dictionary-command.swift` | Code | line 1186: DictionaryAddCommand declares the command, its replacement, threshold and tag options and the dry run flag |
| `native/sources/transcriber-cli/dictionary-command.swift` | Code | line 751: adding trims each word and refuses a blank word, a word already present and a threshold outside the range |
| `native/sources/transcriber-cli/dictionary-command.swift` | Code | line 729: canonicalTags spells each tag as the dictionary already spells it |
| `native/sources/transcriber-cli/dictionary-command.swift` | Code | line 497: commit runs the dry run or the write, posts the notice, checks the file after a running app had time to react and retries once |
| `native/sources/transcriber-cli/dictionary-command.swift` | Code | line 420: DictionaryWritePayload holds the fields every dictionary write prints |
| `native/sources/transcriber-cli/cli.swift` | Code | line 102: CLIError gives `config_changed` exit 7 and `config_overwritten` exit 8 |
| `native/sources/transcriber-core/dictionary-config-file.swift` | Code | line 158: threshold refuses a percent outside 70 to 95 instead of clamping it |
| `native/sources/transcriber-core/dictionary-config-file.swift` | Code | line 222: write makes the dated backup, swaps the file only when it is unchanged and reads it back |
| `native/sources/transcriber-core/dictionary-config-file.swift` | Code | line 169: render replaces the bytes of custom_words only and checks the result decodes |
| `native/sources/transcriber-cli/dictionary-command.swift` | Code | line 624: afterFirstWrite says the first write landed and names each backup on every later failure |
| `native/sources/transcriber-cli/dictionary-command.swift` | Code | line 616: storedNotes says a write over a file without custom_words stored the built-in default with the change |
| `native/sources/transcriber-core/paths.swift` | Code | line 103: postAcrossProcesses posts the notice the running app relays, for immediate delivery |
| `native/sources/native-app/dictionary-external-change-relay.swift` | Code | line 12: DictionaryExternalChangeRelay takes the words the command wrote into the running app's copy, and reads the file once when it starts |
| `native/tests/transcriber-tests/dictionary-cli-write-tests.swift` | Test | `DictionaryCLIWriteTests` checks the backup, the notice and the read back of an add, many words in one write, the dry run, the refused words and thresholds, the wait and the retry while Skilled Transcriber runs, `config_overwritten` with both backups and the folder of a linked config.json, `config_changed`, each failure after the first write naming its backups, the built-in default and the fix that names its word, the state after a confirmed write, the note of a change that writes nothing, a restored backup and that no other config key is printed |
| `native/tests/transcriber-tests/dictionary-config-file-tests.swift` | Test | `DictionaryConfigFileTests` checks that only the dictionary bytes change, the mode 0600 of the file and the backup, a backup made before the swap, backups in one second, a file changed before the swap, a file holding custom_words twice, a result that does not decode and the refused threshold |
| `native/tests/transcriber-tests/dictionary-external-change-tests.swift` | Test | `DictionaryExternalChangeTests` checks that the notice is posted for immediate delivery, that the relay keeps a word the command wrote through the app's next save, reads the file once when it starts with ids ignored, ignores a file it cannot read and makes no save for a notice with no new words |

Origin: fork-added (cli-dictionary)

### Related

- [Edit dictionary words](#edit-dictionary-words) - Changes a word already in the dictionary
- [Remove dictionary words](#remove-dictionary-words) - Removes words, the undo of this command
- [Dictionary screen](features--dictionary-dictionary-screen.md#dictionary-screen) - Adding a word in the app

---

## Edit dictionary words

Use this to change dictionary words in config.json. You can change the replacement, the threshold, the tags or the text, and each word keeps its id and added date. An agent runs `--dry-run` first and runs the write only on the operator's yes for that change.

**Example:** `transcriber-cli dictionary edit Caivex --threshold 90 --add-tag orchard`

### How it works

- The caller passes one or more words or ids, at least one of `--replacement`, `--clear-replacement`, `--threshold`, `--add-tag`, `--remove-tag` and `--rename`, and may pass `--dry-run`.
- Each word is found as `dictionary show` finds it. The words are counted after they are found, so one word named by its text and by its id is one word and `--rename` takes it.
- The write is the one `dictionary add` describes: a dated backup, a swap only of an unchanged file, the notice to the running app and a read back.

#### The flags

- `DictionaryCLI.editing` applies the flags to each word found.
- `--rename` trims the new text and refuses a blank text. A text another word already has by its key fails with `invalid_input` and names that word.
- `--replacement` stores a trimmed text, and a blank one stores none. `--clear-replacement` removes the replacement.
- `--threshold` takes a whole percent from 70 to 95 and refuses a value outside it.
- `--add-tag` goes through the Dictionary screen's tag menu edit, so the tag takes the spelling the dictionary already uses.
- `--remove-tag` spells the tag the way `--add-tag` stores it, trimmed with each run of spaces made one, and removes it with case ignored, so `"  ORCHARD  "` removes `orchard`.
- Both tag flags repeat.

#### The payload

- The payload is that of every dictionary write. `updated` holds each changed word with its `before` and `after`.

### Limits

- An unknown word fails with `not_found` and exit 3.
- No change flag fails with `invalid_input`, with the message "Nothing to change was given." The same refusal meets `--replacement` with `--clear-replacement` and `--rename` with more than one word.
- A blank `--add-tag` or `--remove-tag` fails with `invalid_input` and "A tag cannot be blank.", and nothing is written.
- An edit that changes nothing, such as the removal of a tag the word lacks, writes nothing, and `meta.warnings` says "This changes no word, so nothing was written."
- Each refusal exits with its own code, and a call the parser refuses exits 4, as `dictionary list` describes.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-cli/dictionary-command.swift` | Code | line 1210: DictionaryEditCommand declares the command, its change options and the dry run flag |
| `native/sources/transcriber-cli/dictionary-command.swift` | Code | line 797: WordEdit holds the requested changes and tells an empty edit |
| `native/sources/transcriber-cli/dictionary-command.swift` | Code | line 812: editing refuses the conflicting flags, renames one word and applies the replacement, threshold and tags |
| `native/sources/transcriber-cli/dictionary-command.swift` | Code | line 497: commit writes the change with a backup and checks it stayed |
| `native/sources/transcriber-core/dictionary-browser.swift` | Code | line 294: DictionaryEdits adds and removes tags as the screen's tag menu does |
| `native/tests/transcriber-tests/dictionary-cli-write-tests.swift` | Test | `DictionaryCLIWriteTests` checks the replacement, threshold and tag edits of one and many words with their ids and dates kept, a rename, a rename of one word named by text and by id, a `--remove-tag` typed with other case and runs of spaces, an unknown id with `not_found` and nothing written, and the refused rename of two words, rename onto another word, empty edit, both replacement flags and blank `--add-tag` and `--remove-tag` |

Origin: fork-added (cli-dictionary)

### Related

- [Add dictionary words](#add-dictionary-words) - The write every dictionary change shares
- [Show a dictionary word](#show-a-dictionary-word) - Finds a word the same way
- [Dictionary tags](features--dictionary-dictionary-screen.md#dictionary-tags) - Tags as the app shows them

---

## Remove dictionary words

Use this to take words out of the dictionary in config.json. An agent runs `--dry-run` first and writes only on the operator's yes for that change. The dated backup holds the removed words, and `dictionary add` or a restored backup puts them back.

**Example:** `transcriber-cli dictionary remove Caivex "Zentrabox Arch"`

### How it works

- The caller passes one or more words or ids and may pass `--dry-run`.
- `DictionaryCLI.removing` finds each one as `dictionary show` finds it.
- The words found leave the list through the same edit as the Dictionary screen's delete.
- The write is the one `dictionary add` describes: a dated backup, a swap only of an unchanged file, the notice to the running app and a read back, with `config_changed`, exit 7, and `config_overwritten`, exit 8, as its two refusals.
- While Skilled Transcriber runs, the check after the write also confirms that each removed word is gone, and a removal the app saved over twice fails with `config_overwritten`.
- `removed` holds the removed words, and `before` and `after` hold the whole list.

### Limits

- No word fails with `invalid_input`. An unknown word or id fails with `not_found` and exit 3, with nothing written.
- Each refusal exits with its own code, and a call the parser refuses exits 4, as `dictionary list` describes.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-cli/dictionary-command.swift` | Code | line 1245: DictionaryRemoveCommand declares the command, its word or id arguments and the dry run flag |
| `native/sources/transcriber-cli/dictionary-command.swift` | Code | line 878: removing finds each word and drops it from the list |
| `native/sources/transcriber-cli/dictionary-command.swift` | Code | line 497: commit writes the change with a backup and checks it stayed |
| `native/sources/transcriber-core/dictionary-browser.swift` | Code | line 306: removing drops the chosen ids, as the screen's delete does |
| `native/tests/transcriber-tests/dictionary-cli-write-tests.swift` | Test | `DictionaryCLIWriteTests` checks that remove takes one or many words by id or text, that an unknown word is `not_found` with nothing written, that a dry run leaves the file as it was and that a removal a running Skilled Transcriber saves over twice fails with `config_overwritten` and exit 8 |

Origin: fork-added (cli-dictionary)

### Related

- [Add dictionary words](#add-dictionary-words) - The write every dictionary change shares
- [Dictionary bulk actions](features--dictionary-dictionary-screen.md#dictionary-bulk-actions) - Deleting words in the app
