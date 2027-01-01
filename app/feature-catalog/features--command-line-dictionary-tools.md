---
title: "Skilled Transcriber app: COMMAND LINE"
description: "Feature catalog for the COMMAND LINE category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "list the dictionary words"
  - "transcriber-cli dictionary list"
  - "custom words from the command line"
  - "filter the dictionary"
  - "import a dictionary file"
  - "transcriber-cli dictionary import"
  - "merge custom words from a file"
  - "import words from another Mac"
  - "export the dictionary"
  - "transcriber-cli dictionary export"
  - "portable dictionary file"
  - "copy custom words to another Mac"
  - "try the dictionary on a text"
  - "transcriber-cli dictionary apply"
  - "what would the dictionary replace"
  - "test custom words on a transcript"
---

# Skilled Transcriber app: COMMAND LINE

## List the dictionary words

**List the dictionary words (transcriber-cli dictionary list)**

The dictionary list command lists the words of the Skilled Transcriber dictionary with the Dictionary screen's search, filters and sort, the shown and total counts and the tag counts.

An agent reads it to see what the dictionary holds before it adds, edits or removes a word, and again after a write to check the result. The command is read-only and writes nothing.

### How It Works

#### Query and payload

`transcriber-cli dictionary list` takes `--query`, `--tag` or `--untagged`, `--replacement with|plain`, `--threshold strict|standard|loose`, `--sort newest|oldest|az|za` and `--limit`. `DictionaryCLI.query` turns the flags into the Dictionary screen's `DictionaryQuery`, with `newest` as the default sort. A value outside its choices fails with `invalid_input` and the list of choices, and so do `--tag` with `--untagged` and a `--limit` below 1. `--query` matches the text or the replacement of a word with case and accents ignored. `strict`, `standard` and `loose` mean a threshold above, at or below 85 percent. `--tag` is spelled the way `dictionary edit` stores a tag, trimmed with each run of spaces made one, and matched with case ignored, so `"  LANTERN "` names `lantern`. A blank `--tag` fails with `invalid_input` and "A tag cannot be blank." instead of matching no word and dropping the filter. A `--tag` no word carries is dropped, as the screen drops it, and `meta.warnings` says so.

The command reads only the `custom_words` key of `<support-dir>/config.json` through `DictionaryConfigFile.read`. A missing file fails with `not_found` and exit 3, and the fix names `--support-dir`. `DictionaryBrowser.visible` filters and sorts the words the way the screen does, and `--limit` cuts the list after that. `shown` counts every matching word, `total` counts every word, `countLabel` is the screen's label, such as `3 of 12 words`, and `tagCounts` counts each tag over every word.

Each word carries `id`, `word`, `replacement`, `thresholdPercent`, `tags` and `addedAt`, and a field with no value is left out of the JSON. `dictionaryState` reads `stored`, `absentKey` or `undecodable`. With no `custom_words` key, or a value that does not decode, the list holds Skilled Transcriber's built-in default (the one word `Skilled Transcriber`), `usesBuiltInDefault` is `true` and `meta.warnings` explains it. No other key of config.json is read or printed, and a read leaves config.json byte for byte as it was and adds no file to its folder.

#### Exit behavior

`main()` in `cli.swift` runs every `dictionary` command itself, so each refusal leaves the process with its own exit code: `not_found` 3, `invalid_input` 4, `database_unavailable` 5, `database_error` 6, `config_changed` 7 and `config_overwritten` 8, never 1. A call the parser refuses, such as an unknown flag, a missing argument or a value of the wrong type, fails with `invalid_input`, exit 4 and the fix "Run `transcriber-cli spec` for valid usage." instead of the parser's usage exit 64. `--help` prints the help with exit 0.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-cli/dictionary-command.swift` | Handler | line 1119: DictionaryListCommand declares the command, its filter, sort and limit options and emits the payload |
| `native/sources/transcriber-cli/dictionary-command.swift` | Shared | line 186: query maps each flag onto the Dictionary screen's query and refuses a value outside its choices |
| `native/sources/transcriber-cli/dictionary-command.swift` | Shared | line 224: list filters, sorts and limits the words and builds the counts and the tag counts |
| `native/sources/transcriber-cli/dictionary-command.swift` | Shared | line 138: warnings explains a list that holds the built-in default |
| `native/sources/transcriber-core/dictionary-browser.swift` | Shared | line 246: visible applies the screen's filters and order |
| `native/sources/transcriber-core/dictionary-browser.swift` | Shared | line 279: countLabel builds the screen's count label |
| `native/sources/transcriber-core/dictionary-config-file.swift` | Shared | line 127: read reads the dictionary of config.json and tells a stored list from the built-in default |
| `native/sources/transcriber-core/dictionary-browser.swift` | Shared | line 273: canonicalTag trims a tag and makes each run of spaces one, as edit stores it |
| `native/sources/transcriber-cli/cli.swift` | Shared | line 415: main runs the dictionary commands itself, so each refusal exits with its own code |
| `native/sources/transcriber-cli/cli.swift` | Shared | line 474: exit turns a dictionary call the parser refuses into `invalid_input` with exit 4 |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/dictionary-cli-read-tests.swift` | Automated test | `DictionaryCLIReadTests` checks each filter and sort flag against the screen's query, the counts and the tag counts, a `--tag` typed with other case and runs of spaces, a refused blank `--tag`, an empty stored list, the built-in default, a refused flag value, a missing config.json, that no other config key is printed in any error, fix or warning, and that a read leaves config.json byte for byte as it was |
| `native/tests/transcriber-tests/dictionary-browser-tests.swift` | Automated test | Checks the search, the filters, the sort order and the count labels the command shares with the screen |

### Related

- Origin: fork-added (cli-dictionary)
- [Show a dictionary word](features--command-line-dictionary-words.md#show-a-dictionary-word) - Shows one word by id or text
- [Dictionary search, sort and filters](features--dictionary-dictionary-screen.md#dictionary-search-sort-and-filters) - The search, sort and filters as the app shows them

## Import a dictionary file

**Import a dictionary file (transcriber-cli dictionary import)**

The dictionary import command merges a portable dictionary file or a Skilled Transcriber config.json into the dictionary in config.json, as the Dictionary screen's import does, and counts what it added, updated, skipped and adjusted.

An agent runs it with `--dry-run` first to read the counts and the change, and runs the write only on the operator's yes for that change.

### How It Works

The caller passes one file and may pass `--dry-run`. A path that holds no file fails with `not_found` and exit 3. `CustomWordDictionaryCodec.decodeReportingAdjustments` takes a JSON array of words, as the screen exports it, or a Skilled Transcriber config.json and its `custom_words`. A file in neither shape, or with an entry of the wrong type, fails with `invalid_input` and names the file.

`CustomWordDictionaryCodec.merge` merges the words the way the screen's import does, by the word's key with case and runs of spaces ignored. A word already present keeps its id and added date, takes the new threshold, adds the new tags and keeps its replacement when the file has none. A new word gets a new id. A blank word, and a word the merge would leave as it is, count as skipped. A threshold outside 70 to 95 is clamped into the range, as the screen does, and counted.

The write is the one `dictionary add` describes: a dated backup, a swap only of an unchanged file, the notice to the running app and a read back. `importSummary` carries `file`, `addedCount`, `updatedCount`, `skippedCount` and `adjustedThresholdCount`, and a dry run carries it too. When a running Skilled Transcriber saved over the first write and the command merges the file again into the list the app left, `importSummary` holds the counts of that second merge, the one written. An import that changes nothing writes nothing, and `meta.warnings` says "This changes no word, so nothing was written." Each refusal exits with its own code, and a call the parser refuses exits 4, as `dictionary list` describes.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-cli/dictionary-command.swift` | Handler | line 1266: DictionaryImportCommand declares the command, its file argument and the dry run flag |
| `native/sources/transcriber-cli/dictionary-command.swift` | Shared | line 907: importing reads the file, refuses a missing or unreadable one and merges it with its counts |
| `native/sources/transcriber-cli/dictionary-command.swift` | Shared | line 409: DictionaryImportSummary holds the file and the four counts |
| `native/sources/transcriber-cli/dictionary-command.swift` | Shared | line 497: commit writes the merged list with a backup and checks it stayed |
| `native/sources/transcriber-core/custom-word-dictionary.swift` | Shared | line 65: decodeReportingAdjustments reads either file shape and counts the thresholds outside the range |
| `native/sources/transcriber-core/custom-word-dictionary.swift` | Shared | line 127: merge merges by the word's key and counts added, updated and skipped words |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/dictionary-cli-write-tests.swift` | Automated test | `DictionaryCLIWriteTests` checks the merge of a portable file and of an app config file with their counts, the clamp of a threshold below and above the range, that a retried import reports the counts of the merge it wrote the second time, and that a dry run of import leaves the file as it was |

### Related

- Origin: fork-added (cli-dictionary)
- [Export the dictionary](#export-the-dictionary) - Writes the file this command reads
- [Import and export the dictionary](features--dictionary-dictionary-screen.md#import-and-export-the-dictionary) - Import and export in the app

## Export the dictionary

**Export the dictionary (transcriber-cli dictionary export)**

The dictionary export command writes the dictionary as the Dictionary screen's portable JSON file to a new path, or returns its words, and never changes config.json.

An agent uses it to keep a copy of the words or move them to another Mac, where `dictionary import` reads the file. It needs no yes, because it never changes config.json and never replaces a file.

### How It Works

#### Output and publication

`transcriber-cli dictionary export` may take `--output <new-file>` and `--dry-run`. `CustomWordDictionaryCodec.encode` builds the screen's portable array: each word with `word`, `replacement`, `matching_threshold`, `added_at` and `tags`, without the ids, sorted keys and a line break at the end.

Without `--output` the words come back in `data.words` and nothing is written. With `--output` the command writes the exact bytes to a temporary file `.transcriber-export-<id>.tmp` in the target's folder, flushes it to the disk and publishes it only when nothing is there, so a file that appeared meanwhile is kept. A volume without the exclusive move, such as SMB or exFAT, gets the file linked into place. A volume without hard links as well gets the target created only when nothing is there and the bytes written directly. Exclusive rename and hard-link publication leave no partial target if interrupted, while the direct-create fallback can leave a partial target if killed during its write. A write that returns an error unlinks that direct-created target. Temporary-file cleanup and error cleanup are guaranteed only on handled paths, not after a kill. Every path refuses to replace a file. The file is created with mode 0666 before the umask, as a portable file to share.

#### Output-path refusals

Every output-path refusal below is `invalid_input` with exit 4. A missing config.json remains `not_found` with exit 3 because export reads the snapshot before checking the output path:

- A path that is taken, a link that points nowhere included, fails with "A file already exists at <path>, and export never replaces one."
- A path that is a folder fails with "<path> is a folder, and export writes a file." and a fix that names a file path inside it, such as `<path>/dictionary.json`.
- An `--output` that ends in a slash fails with "<path>/ names a folder, and export writes a file.", instead of writing a file named like the folder.
- A folder that is missing, is a file or cannot be written, a file name longer than the volume allows (255 bytes) and a full path of 1024 bytes or more fail with "<name> could not be written: <reason>", such as "No such file or directory", "Not a directory", "Permission denied" or "File name too long", and the fix "Pass --output with a path in a folder this user can write."

#### Dry runs and payload

`--dry-run` checks the path and writes nothing, and it refuses each of these outputs with the same message the real run gives. A stored `custom_words` value that does not decode refuses `--output`, dry run or not, with the message and fix every write gives, because the file would hold the built-in default as if it were the dictionary. Without `--output` such a dictionary still returns the default words, flagged by `dictionaryState` `undecodable` and the warning. The payload carries `count`, `dryRun`, `outputPath`, `written`, `words`, `dictionaryState` and `usesBuiltInDefault`. A dictionary with no `custom_words` key exports the built-in default, and `meta.warnings` says so. A call the parser refuses exits 4, as `dictionary list` describes.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-cli/dictionary-command.swift` | Handler | line 1289: DictionaryExportCommand declares the command, its output option and the dry run flag |
| `native/sources/transcriber-cli/dictionary-command.swift` | Shared | line 928: export encodes the words, refuses an existing file and writes or returns them |
| `native/sources/transcriber-cli/dictionary-command.swift` | Shared | line 995: writeNewFile writes a temporary file and moves it into place only when no file is there |
| `native/sources/transcriber-cli/dictionary-command.swift` | Shared | line 1038: takenTarget refuses a taken path and names a folder as one |
| `native/sources/transcriber-cli/dictionary-command.swift` | Shared | line 1051: folderProblem finds the missing, wrong or unwritable folder a dry run refuses |
| `native/sources/transcriber-cli/dictionary-command.swift` | Shared | line 443: DictionaryPortableRow is one entry of the portable file, with the same keys and no id |
| `native/sources/transcriber-core/custom-word-dictionary.swift` | Shared | line 116: encode builds the portable array the screen exports |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/dictionary-cli-write-tests.swift` | Automated test | `DictionaryCLIWriteTests` checks that export returns the screen's portable array, writes its exact bytes to a new file through a temporary file it removes, links or creates the file on a volume without the exclusive move, never overwrites a file, takes the longest file name the volume allows, refuses a folder, an output ending in a slash and an unreadable dictionary, and that a dry run refuses a missing, wrong or unwritable folder, a dangling link, a name over the volume's limit and a path too long, as the real run does |

### Related

- Origin: fork-added (cli-dictionary)
- [Import a dictionary file](#import-a-dictionary-file) - Reads the file this command writes
- [Import and export the dictionary](features--dictionary-dictionary-screen.md#import-and-export-the-dictionary) - Import and export in the app

## Try the dictionary on a text

**Try the dictionary on a text (transcriber-cli dictionary apply)**

The dictionary apply command runs the dictionary over a text or a meeting transcript, line by line as the app does, and lists each replacement. It saves nothing.

An agent uses it to see what a new word or threshold would change before it proposes a write, or to check a past meeting against the dictionary. It writes neither config.json nor the meeting, so it needs no yes.

### How It Works

The caller passes exactly one of `--text`, `--stdin` and `--meeting <id>`, and may pass `--only-changed`. None, or more than one, fails with `invalid_input`. `--stdin` reads standard input as UTF-8, and bytes that are not valid UTF-8 fail with `invalid_input`, the message "Standard input is not valid UTF-8 text, so it was not read." and a fix to convert the text with `iconv -t UTF-8`, instead of being matched as replacement characters. For `--text` and `--stdin` one leading byte order mark is dropped, so line 1 keeps its timestamp and speaker label, and CRLF and lone CR line breaks are read as LF, so each line keeps its number and its label. `--meeting` reads the stored transcript through the store call `meetings get` uses, without the schema upgrade that command runs first, because the upgrade is a write, and takes the transcript as the app reads it, with its line breaks unchanged. A missing database fails with `database_unavailable`, exit 5, a file that is not a Skilled Transcriber library with `database_error`, exit 6, and an unknown meeting with `not_found`, exit 3. A call the parser refuses exits 4, as `dictionary list` describes.

`MeetingTranscriptDictionary.applyReporting` is the line rule the app runs on a meeting transcript. Each line keeps its timestamp, its speaker label and its line break, and only the text after the label passes through `CustomWordMatcher.applyReporting`. Each match becomes a row with `line` (counted from 1), `heard`, `entry`, `entryID`, `written`, `similarity`, `kind` (`exact` or `fuzzy`) and `changesText`. A match that writes the words it heard is listed with `changesText: false` and changes no line, and `--only-changed` leaves it out.

The payload carries `source`, `meetingID`, `onlyChanged`, `lineCount`, `changedLineCount`, `replacements`, the replaced `text`, `dictionaryState` and `usesBuiltInDefault`. `lineCount` counts lines as an editor does: one line break at the end closes the last line and starts no other, so the text of `echo x` is one line, and each replacement's `line` stays within the count. The words come from config.json as `dictionary list` reads them.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-cli/dictionary-command.swift` | Handler | line 1162: DictionaryApplyCommand declares the command, its text, stdin and meeting sources and the only changed flag |
| `native/sources/transcriber-cli/dictionary-command.swift` | Shared | line 283: applySource takes exactly one source |
| `native/sources/transcriber-cli/dictionary-command.swift` | Shared | line 299: apply runs the line rule over the text and builds the payload |
| `native/sources/transcriber-cli/dictionary-command.swift` | Shared | line 348: typedText drops a leading byte order mark and reads CRLF and CR as LF |
| `native/sources/transcriber-cli/dictionary-command.swift` | Shared | line 363: lineCount counts the lines as an editor does |
| `native/sources/transcriber-cli/dictionary-command.swift` | Shared | line 371: meetingTranscript reads a stored transcript without the schema upgrade |
| `native/sources/transcriber-cli/dictionary-command.swift` | Shared | line 59: DictionaryApplyRow is one replacement with its line |
| `native/sources/transcriber-core/meeting-transcript-dictionary.swift` | Shared | line 107: applyReporting keeps each timestamp and speaker label and records each match with its line |
| `native/sources/transcriber-core/meeting-transcript-dictionary.swift` | Shared | line 91: splitSpeakerPrefix finds the timestamp and speaker label of a line |
| `native/sources/transcriber-core/custom-word-matcher.swift` | Shared | line 137: applyReporting replaces words and reports each match in reading order |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/dictionary-apply-report-tests.swift` | Automated test | `DictionaryApplyReportTests` checks that the reporting matcher gives the text of apply, the kept timestamps and labels with each line number, a match that changes no line, the three sources, `--only-changed`, a line break at the end, CRLF and CR line breaks, a leading byte order mark, refused standard input that is not UTF-8, a file that is not a library with `database_error` and exit 6, and that no file or meeting changes |

### Related

- Origin: fork-added (cli-dictionary)
- [Dictionary in meeting transcripts](features--dictionary-word-matching.md#dictionary-in-meeting-transcripts) - The dictionary in meeting transcripts
- [Custom word matching](features--dictionary-word-matching.md#custom-word-matching) - How a word is matched
