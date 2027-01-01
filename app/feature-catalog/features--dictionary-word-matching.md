---
title: "Skilled Transcriber app: Dictionary, word matching"
description: "Feature catalog for the dictionary category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "dictionary in meeting transcripts"
  - "meeting custom words"
  - "dictionary in live captions"
  - "correct meeting transcript names"
  - "vocabulary prompt for meeting models"
  - "whisper meeting vocabulary"
  - "dictionary hint for whisper"
  - "meeting model vocabulary tokens"
  - "custom word matching"
  - "fuzzy word match"
  - "jaro winkler matching"
  - "replace transcribed words"
  - "matching threshold"
  - "similarity threshold"
  - "threshold slider"
  - "fuzzy match threshold"
  - "word replacements"
  - "dictionary replacement"
  - "write as field"
  - "custom word target"
  - "word suggestions from corrections"
  - "dictionary suggestions"
  - "suggested corrections"
  - "add correction"
---

# Skilled Transcriber app: Dictionary, word matching

[All features](feature-catalog.md) · [Dictionary in meeting transcripts](#dictionary-in-meeting-transcripts) · [Vocabulary prompt for meeting models](#vocabulary-prompt-for-meeting-models) · [Custom word matching](#custom-word-matching) · [Matching threshold](#matching-threshold) · [Word replacements](#word-replacements) · [Word suggestions from corrections](#word-suggestions-from-corrections)

---

## Dictionary in meeting transcripts

Skilled Transcriber applies your personal dictionary to meeting transcripts, imported recordings and live captions, so the names, brands and internal terms you saved in the Dictionary destination come out spelled the same way in the meeting text. The replacement rewrites the transcript text after transcription. In this fork the dictionary is applied to meeting transcripts and to live captions.

### How it works

#### The line rule

- `MeetingVocabulary.apply` walks the transcript line by line.
- `splitSpeakerPrefix` takes a leading timestamp and speaker name off each line.
- Only the remaining spoken text goes through `CustomWordMatcher.apply`.
- The result is a `Replacement` that carries the new text and `changedLineCount`.
- A replacement that holds a line break is flattened to spaces before the matcher runs, so a meeting transcript keeps its line count.

#### When it runs

- The finished meeting transcript takes this path after the mic and system segments are merged, so the notes and the automatic title are built from the corrected text.
- A live meeting calls `liveLine` for each new caption and writes the timestamp, the speaker and the corrected words as one line.
- A re-transcription calls `applyRecordingOffMain` on the diarized transcript. An imported recording calls `applyRecording` after diarization.
- The recording variants also return the corrections they made.
- Once the corrected transcript is saved, the corrections go to the local correction table.

#### The term list for a model

- `hintTerms` turns the same dictionary into the term list that a meeting model can receive.
- It reads each entry's `targetWord`, drops blank targets and repeats, then stops at `hintTermLimit`.

### Limits

- The speaker label keeps its original spelling.
- Live caption lines record nothing.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-core/meeting-transcript-dictionary.swift` | Code | line 55: MeetingTranscriptDictionary holds the line rule: splitSpeakerPrefix, the applyReporting line walk and changedLineCount |
| `native/sources/native-app/meeting-vocabulary.swift` | Code | Forwards splitSpeakerPrefix, apply and applyOffMain to MeetingTranscriptDictionary as the app-side face of the line rule, and adds the recording variants that also return the corrections |
| `native/sources/native-app/meeting-session.swift` | Code | Applies the dictionary to the stitched transcript before the title and the notes |
| `native/sources/native-app/controller.swift` | Code | Builds live caption lines with `liveLine` and re-runs the replacement on a re-transcribed meeting |
| `native/sources/native-app/audio-file-import-controller.swift` | Code | Runs the replacement on an imported recording after diarization |
| `native/sources/transcriber-core/custom-word-matcher.swift` | Code | `CustomWordMatcher.apply` does the word matching for each line |
| `native/tests/transcriber-tests/meeting-vocabulary-tests.swift` | Test | Checks speaker labels, live lines, per-entry thresholds and the hint on meeting routes |
| `native/tests/transcriber-tests/meeting-vocabulary-corpus-tests.swift` | Test | Runs recorded meeting lines through `apply` and `liveLine` |

Origin: fork-added (meeting-custom-words)

### Related

- [Vocabulary prompt for meeting models](#vocabulary-prompt-for-meeting-models)
- [Custom word matching](#custom-word-matching)

---

## Vocabulary prompt for meeting models

In this fork a Whisper meeting model gets a vocabulary prompt built from the personal dictionary, as prompt tokens for the audio it transcribes. You do not set this prompt by hand. It follows the saved dictionary and reaches meeting transcription only.

### How it works

- `setMeetingVocabularyTerms` on `TranscriptionCoordinator` stores the term list.
- `transcribeMeeting` and `transcribeMeetingChunk` run the backend call inside `MeetingVocabulary.$activeHintTerms.withValue`, so the terms are visible for that meeting request.
- The `transcribe` method of `WhisperKitTranscriber` reads `MeetingVocabulary.activeHintTerms` when the loaded model exposes a tokenizer.
- `MeetingVocabulary.promptTokens` encodes each term with that tokenizer, drops tokens at or above `specialTokenBegin`, keeps whole terms and stops at `hintTokenBudget`.
- A non-empty result becomes `decodeOptions.promptTokens`.
- `hintTerms` builds the list from each entry's `targetWord`, so a replacement spelling is what reaches the model.
- The controller sets the terms when a meeting starts and when a meeting is re-transcribed. The audio import controller sets them for an imported recording.

### Limits

- `transcribeDictation` does not publish the terms.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/whisper-cpp-backend.swift` | Code | line 10: WhisperKitTranscriber adds the vocabulary hint to the decode options of a Whisper transcription |
| `native/sources/native-app/meeting-vocabulary.swift` | Code | `promptTokens` keeps whole terms inside the token budget |
| `native/sources/native-app/transcription-runtime.swift` | Code | `setMeetingVocabularyTerms` stores the terms and the meeting routes publish `activeHintTerms` |
| `native/sources/native-app/controller.swift` | Code | Supplies `hintTerms` at meeting start and at re-transcription |
| `native/sources/native-app/audio-file-import-controller.swift` | Code | Supplies `hintTerms` for an imported recording |
| `native/tests/transcriber-tests/meeting-vocabulary-tests.swift` | Test | Checks the token budget and that meeting routes carry the hint while dictation does not |

Origin: fork-added (meeting-custom-words)

### Related

- [Dictionary in meeting transcripts](#dictionary-in-meeting-transcripts)
- [Matching threshold](#matching-threshold)

---

## Custom word matching

The matcher replaces near-miss transcriptions with the saved spelling when the score reaches the threshold on the entry. In the app nobody runs it by hand. The command line tool applies it in its transcribe command when a dictionary file is given. In this fork it also runs on each line of a meeting transcript.

### How it works

#### How a window is scored

- `CustomWordMatcher.apply` splits the text on white space and tries windows of words, starting from the longest dictionary entry.
- A window is compared on its lowercased words with the boundary punctuation stripped.
- An exact match wins first. Without one, the private `jaroWinkler(_:_:flags1:flags2:)` overload scores the window and the best entry that reaches its `matchingThreshold` is used.
- A multi-word entry only matches a window with the same number of words. Every word must reach the threshold.

#### Punctuation and line breaks

- Punctuation at the edges of the window moves around the replacement.
- A comma between two words of a candidate window stops the phrase match, so the saved phrase is not written there. A line break does the same.
- White space outside a replaced window is preserved. Separators between consumed words are not copied.
- The matcher appends the replacement with its outer punctuation and only the separator after the last consumed word.
- A phrase cannot cross a line break, so list lines stay intact.

#### Where it runs

- `finalizeDictationTranscript` runs `applyCustomWords` on the finished text of a dictation. It builds `CustomWord` entries from the serialized config and calls `apply`.
- `MeetingVocabulary` calls the same matcher once per meeting line.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-core/custom-word-matcher.swift` | Code | line 95: CustomWordMatcher scores word windows and writes the replacement text |
| `native/sources/native-app/transcription-runtime.swift` | Code | `finalizeDictationTranscript` and `applyCustomWords` run the matcher on a dictation |
| `native/sources/native-app/meeting-vocabulary.swift` | Code | `MeetingVocabulary` runs the matcher on each meeting line |
| `native/tests/transcriber-tests/custom-word-matcher-tests.swift` | Test | Checks exact matches, fuzzy matches, phrase windows, punctuation and threshold cutoffs |
| `native/tests/transcriber-tests/meeting-vocabulary-tests.swift` | Test | Checks that a phrase spread over two merged segments matches on one line |

Origin: fork-changed (meeting-custom-words)

### Related

- [Word replacements](#word-replacements)
- [Matching threshold](#matching-threshold)

---

## Matching threshold

Use this to choose how strictly the dictionary matches a transcribed word against a saved word. You meet the threshold in the Match cell of each heard form in the pane, as a meter, the exact percent and the band, in the slider that cell opens and as presets in the action panel. A low value accepts more distant words and a high value leaves more text as transcribed.

### How it works

#### The range

- One similarity range sets how close a transcribed word must be to a saved word before the dictionary replaces it.
- `CustomWord.thresholdRange` runs from 0.70 to 0.95.
- `clampedThreshold` moves any value into that range in the constructor and in the decoder.
- An entry saved without a value keeps the 0.85 default.
- The `similarity` function in `CustomWordMatcher` keeps a match only when the score is at or above the entry's `matchingThreshold`.
- In this fork the slider, the percentage field and the stored entry share one range.

#### The Match cell and its panel

- The Match cell of each heard form shows a meter from the loosest to the strictest value, the exact whole percent and the band its value falls in: "Strict" above 85%, "Default" at 85% and "Loose" below.
- A caret at the end of the cell shows that it opens.
- A click on the cell, or Return while it holds the keyboard, opens the app's own panel under the cell with a percentage field, `TranscriberSlider` and the presets "Loose 75", "Default 85" and "Strict 95", the one in use filled.
- The panel keeps its value while open.
- Return in the percentage field and choosing a preset commit immediately. Closing the panel commits its current draft.
- While the cell holds the keyboard, the Left and Right arrows step the threshold by one point and save each step.
- The field, the slider and the arrow steps read `CustomWord.thresholdRange` as their bounds, so a typed 99 lands on 95. The slider rounds to a whole percent.

#### The action panel

- The "Match" submenu (Shift-Command-M) in the action panel offers the presets "Strict, 95%", "Default, 85%" and "Loose, 75%" plus "Custom match…", which opens the same panel.

#### Import

- An import counts entries whose `matching_threshold` sits outside the range in `adjustedThresholdCount`.
- `importDictionary` adds a sentence that names the count and the range when it is not zero and the import was saved. The imported entries themselves arrive clamped.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-core/custom-word-matcher.swift` | Code | line 82: thresholdRange holds the single range that CustomWord clamps to |
| `native/sources/native-app/dictionary-view.swift` | Code | `DictionaryMatchCell` draws the cell and `DictionaryMatchPanelHost` with `DictionaryMatchPanel`, `DictionaryMatchDraft` and `TranscriberSlider` draws the panel the cell opens, reading the range and rounding the percentage |
| `native/sources/native-app/dictionary-list-layout.swift` | Code | `DictionaryTable.stepped` moves a threshold by whole points inside the range |
| `native/sources/transcriber-core/custom-word-dictionary.swift` | Code | `decodeReportingAdjustments` counts the entries that sit outside the range |
| `native/sources/native-app/dictionary-file-operations.swift` | Code | `importDictionary` reports the adjusted count to the view |
| `native/tests/transcriber-tests/custom-word-matcher-tests.swift` | Test | Checks the bounds and that the constructor clamps a value |
| `native/tests/transcriber-tests/custom-word-dictionary-tests.swift` | Test | Checks that only values outside the range are counted |
| `native/tests/transcriber-tests/dictionary-file-operations-tests.swift` | Test | Checks the adjusted message in singular and plural |

Origin: fork-changed (dictionary-threshold-and-import-diagnostics)

### Related

- [Custom word matching](#custom-word-matching)
- [Import and export the dictionary](features--dictionary-dictionary-screen.md#import-and-export-the-dictionary)

---

## Word replacements

A dictionary entry holds the word to match and the text that should replace it. You fill the "Write as" field in the new word row or edit the written word in the pane when the saved spelling differs from what transcription writes. An entry without a replacement still forces the saved spelling.

### How it works

#### The entry

- `CustomWord` stores `word`, an optional `replacement` and `matchingThreshold`, beside fields that other features use.
- `targetWord` returns the replacement when one exists and the word otherwise. `CustomWordMatcher` writes `targetWord` over the matched words.

#### The pane

- The pane edits one word. It holds the written word, the category and each heard form with its spelling, its match strength and its tags.
- Save writes the whole edit in one change and keeps the ids of the forms.
- A form whose spelling equals the written word stays a plain word while it was plain before.
- The new word row above the table takes a word and its replacement. Leaving its Write as field blank saves the word with no replacement.

#### Import and export

- `CustomWordDictionaryCodec` merges an imported entry by its normalized word. In this fork an import without a replacement keeps the existing one.
- An import with an empty replacement clears it, so the matcher removes the matched word.
- `encode` writes `replacement` only for entries that have one.

### Limits

- An emptied heard form is refused.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-core/custom-word-matcher.swift` | Code | line 17: CustomWord holds the match word and the optional replacement |
| `native/sources/transcriber-core/dictionary-groups.swift` | Code | `DictionaryGroupDraft` holds the edit of one word and saves it in one change |
| `native/sources/native-app/dictionary-list-layout.swift` | Code | `DictionaryTable.applying` turns one saved cell into the entry to store |
| `native/sources/native-app/dictionary-list-layout.swift` | Code | `DictionaryEditDraft` turns the fields into the entry to store |
| `native/sources/native-app/controller.swift` | Code | `addCustomWord` and `updateCustomWord` store the entry |
| `native/sources/transcriber-core/custom-word-dictionary.swift` | Code | `merge` and `encode` keep replacements across import and export |
| `native/tests/transcriber-tests/custom-word-matcher-tests.swift` | Test | Checks that a missing replacement uses the saved word |
| `native/tests/transcriber-tests/custom-word-dictionary-tests.swift` | Test | Checks the merge rules for a missing replacement and for an empty one |

Origin: fork-changed (dictionary-threshold-and-import-diagnostics)

### Related

- [Custom word matching](#custom-word-matching)
- [Matching threshold](#matching-threshold)

---

## Word suggestions from corrections

After a dictation the app reads the focused app text and offers to add a noticed correction to the dictionary. You meet the feature in the "To review" view of the "Dictionary" screen. You answer with "Add word", "Not a mistake" or "Later".

### How it works

- The action panel offers "Turn suggestions on" or "Turn suggestions off" and "Turn near matches on" or "Turn near matches off".
- You turn on "Dictionary suggestions" on the "Dictionary" screen.
- When macOS has not granted Accessibility access, the app shows the alert "Enable Accessibility?" with "Enable" and "Cancel". The switch stays off until the permission is granted.
- A pending request is settled at the next launch of Skilled Transcriber when the permission has been granted by then and the request is at most 24 hours old.

#### The prompt

- The app also shows a small card after a dictation when it sees you fix a word. That card keeps its "Add" and "Ignore" buttons.
- With the switch on, `DictationCorrectionMonitor` reads the focused text after a dictation until `monitoringWindowSeconds` passes.
- It compares stable snapshots with the original transcript and passes them to `DictionaryCorrectionDetector`.
- A correction counts when the observed form loses an occurrence and the replacement gains one.
- One session stops after `maxSuggestionsPerSession` suggestions.
- A suggestion appears as a floating card titled "Add correction?" with the observed text, the replacement, an "Add" button and an "Ignore" button.
- The card starts a countdown of `dismissDuration` and fades out when the countdown ends.
- Pointing at the card pauses the countdown and leaving the card resumes it.
- Only "Add" or "Ignore" suppresses the pair later, so a countdown that ends does not.

#### The review queue

- The queue at the left lists the waiting suggestions. The open suggestion stands at the right with its sentence and sound.
- The "To review" view lists the stored `dictionarySuggestions` that stand today, newest first.
- Each row shows the heard word, an arrow and the written word.
- A badge says "New word" when no word has that written form yet. Other rows say "Add variant".
- Under the pair stand the meeting or app name and the day.
- The first suggestion is open on entry. The bar counts the answers given today.
- The open suggestion shows the meeting title, its day and the time into the meeting.
- The sentence stands under it with the heard word marked.
- The stretch of the kept recording that the line speaks in plays from the line time to the next line. Its wave is the slice of the recording peaks for that stretch.
- Where no recording is kept, a line says the recording for this place is not kept.
- Where no saved meeting holds the heard word, the view shows the app name and the count, with no sentence, sound or fix box.
- A line without clock times counts its place from the words before it.
- Under the sentence stand the field "Should be" with "Heard n times", the category chips "Company", "Person", "Product" and "Term", the fix box and the three answers.
- No category is chosen at first for a new word. For a variant the category of the word it joins is chosen. No model guesses a correction or a category.
- "Add word" stores the entry or the variant under the existing word, with the chosen category. It removes the suggestion and counts as reviewed today.
- "Not a mistake" records the pair as dismissed, as "Ignore" does on the floating card.
- "Later" hides the suggestion until the next day and changes nothing else.
- Arrows move in the queue. Return adds. Delete says not a mistake. Space plays or stops.
- While the "Should be" field holds the keyboard, Delete and Space type in it.
- Focus goes to the next suggestion after each answer.
- In a narrow window the queue leaves and the open suggestion fills the page, with previous and next buttons.
- With nothing to review, the view says so.
- With both switches off it also offers "Turn suggestions on", which keeps the permission prompt, and "Suggest near matches", which asks for no permission.

#### Fixing saved meetings

- The fix box names the count first, such as "Fix all 4 matches across 3 meetings". It stands ticked as drawn and can be unticked.
- With the box ticked, "Add word" replaces the heard word as whole words in the transcript body of every listed meeting.
- Clock times and speaker names never change.
- Each meeting keeps a `transcript-backup-` copy first.
- A meeting is written only while its text is still the text that was read.
- A meeting that changed in between, or that records or processes, is skipped.
- The answer says how many matches were changed and how many meetings were skipped.
- "Undo fix" then restores a meeting only while its text is still the text the fix wrote.
- Clearing meetings removes the copies, as it removes every transcript copy.

#### Near matches

- "Suggest near matches" is a switch of its own. It stands off at first and needs no Accessibility permission.
- After a meeting transcript is saved, the matcher runs off the main thread with each word strength lowered by 0.10 to a floor of 0.70.
- A match under the real strength becomes a suggestion.
- The pass never changes text and never opens the floating card.
- It respects dismissed pairs, the cap of 50 and private mode. It runs only while its switch stands on.
- `addDictionarySuggestion` stores a new pair at the front of the list or increments the count of an existing pair.
- `acceptDictionarySuggestion` stores the observed-to-replacement pair at 92% Strict with an added date, removes that pair from `dictionarySuggestions` and clears its dismissed key. If the pair already exists, it adds no duplicate.
- A dismissed pair goes to `dismissedDictionarySuggestionKeys` and is not offered again while it is among the newest `maxDismissedDictionarySuggestionKeys` keys.
- The stored list is cut to `maxDictionarySuggestions` entries.

#### The empty dictionary

- The empty dictionary centers in the All words view.
- Add word leads in the action bar as its primary action with Shift-Command-N on the words page.
- Import dictionary is the one button in the group, bordered, with Shift-Command-I and a visible focus ring.
- Cancelling the file panel returns focus to Import dictionary.

### Limits

- Summaries and notes are not rewritten. Dictation history is not fixed.
- Nothing is sent off this Mac for the review. No sentence stands in the config or in a log.
- The suggestion holds only the heard word, the correction, the app, a count, dates, its source and the day it was put aside until.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/dictionary-suggestion-prompt-controller.swift` | Code | line 12: DictionarySuggestionPromptController shows the floating card and runs its countdown |
| `native/sources/native-app/dictation-correction-monitor.swift` | Code | line 976: DictationCorrectionMonitor polls focused text and emits suggestions |
| `native/sources/native-app/dictation-correction-monitor.swift` | Code | line 31: DictionaryCorrectionDetector selects the correction pairs |
| `native/sources/native-app/dictionary-view.swift` | Code | line 958: handleDictionaryCorrectionPromptsToggle routes the switch through the controller |
| `native/sources/native-app/controller.swift` | Code | line 5934: addDictionarySuggestion stores a suggestion and queues the prompt |
| `native/sources/native-app/models.swift` | Code | line 1708: DictionarySuggestion carries the observed and replacement text |
| `native/tests/transcriber-tests/dictionary-suggestion-prompt-controller-tests.swift` | Test | Checks the auto-dismiss decisions at timer fire and after the fade |
| `native/tests/transcriber-tests/dictionary-correction-detector-tests.swift` | Test | Checks which edit shapes become suggestions |
| `native/tests/transcriber-tests/dictionary-browser-tests.swift` | Test | Checks that an accepted suggestion gets an added date |
| `native/tests/transcriber-tests/dictionary-review-tests.swift` | Test | Checks evidence, the fix and its undo on a synthetic store, near matches, the config and the review words and keys |
| `native/tests/transcriber-tests/design-review-experimental-tests.swift` | Test | DesignReviewExperimentalTests covers the suggestions description, the combined VoiceOver label and value and the empty dictionary shortcuts |

Origin: fork-changed (dictionary-sort-filter-tags)

### Related

- [Dictionary screen](features--dictionary-dictionary-screen.md#dictionary-screen)
- [Custom word matching](#custom-word-matching)
