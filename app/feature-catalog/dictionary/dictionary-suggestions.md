---
title: "Word suggestions from corrections"
description: "After a dictation the app reads focused app text and offers to add a noticed correction to the dictionary."
trigger_phrases:
  - "word suggestions from corrections"
  - "dictionary suggestions"
  - "suggested corrections"
  - "add correction"
version: 1.0.0.0
---

# Word suggestions from corrections

## 1. OVERVIEW

After a dictation the app reads focused app text and offers to add a noticed correction to the dictionary.

You meet the feature in the "To review" view of the "Dictionary" screen. The queue at the left lists the waiting suggestions. The open suggestion stands at the right with its sentence and sound. You answer with "Add word", "Not a mistake" or "Later". The action panel offers "Turn suggestions on" or "Turn suggestions off" and "Turn near matches on" or "Turn near matches off". The app also shows a small card after a dictation when it sees you fix a word. That card keeps its "Add" and "Ignore" buttons.

---

## 2. HOW IT WORKS

You turn on "Dictionary suggestions" on the "Dictionary" screen. When macOS has not granted Accessibility access, the app shows the alert "Enable Accessibility?" with "Enable" and "Cancel". The switch stays off until the permission is granted. A pending request is settled at the next launch of Skilled Transcriber when the permission has been granted by then and the request is at most 24 hours old.

### The prompt

With the switch on, `DictationCorrectionMonitor` reads the focused text after a dictation until `monitoringWindowSeconds` passes. It compares stable snapshots with the original transcript and passes them to `DictionaryCorrectionDetector`. A correction counts when the observed form loses an occurrence and the replacement gains one. One session stops after `maxSuggestionsPerSession` suggestions.

A suggestion appears as a floating card titled "Add correction?" with the observed text, the replacement, an "Add" button and an "Ignore" button. The card starts a countdown of `dismissDuration` and fades out when the countdown ends. Pointing at the card pauses the countdown and leaving the card resumes it. Only "Add" or "Ignore" suppresses the pair later, so a countdown that ends does not.

### The review queue

The "To review" view lists the stored `dictionarySuggestions` that stand today, newest first. Each row shows the heard word, an arrow and the written word. A badge says "New word" when no word has that written form yet. Other rows say "Add variant". Under the pair stand the meeting or app name and the day. The first suggestion is open on entry. The bar counts the answers given today.

The open suggestion shows the meeting title, its day and the time into the meeting. The sentence stands under it with the heard word marked. The stretch of the kept recording that the line speaks in plays from the line time to the next line. Its wave is the slice of the recording peaks for that stretch. Where no recording is kept, a line says the recording for this place is not kept. Where no saved meeting holds the heard word, the view shows the app name and the count, with no sentence, sound or fix box. A line without clock times counts its place from the words before it.

Under the sentence stand the field "Should be" with "Heard n times", the category chips "Company", "Person", "Product" and "Term", the fix box and the three answers. No category is chosen at first for a new word. For a variant the category of the word it joins is chosen. No model guesses a correction or a category.

"Add word" stores the entry or the variant under the existing word, with the chosen category. It removes the suggestion and counts as reviewed today. "Not a mistake" records the pair as dismissed, as "Ignore" does on the floating card. "Later" hides the suggestion until the next day and changes nothing else. Arrows move in the queue. Return adds. Delete says not a mistake. Space plays or stops. While the "Should be" field holds the keyboard, Delete and Space type in it. Focus goes to the next suggestion after each answer. In a narrow window the queue leaves and the open suggestion fills the page, with previous and next buttons.

With nothing to review, the view says so. With both switches off it also offers "Turn suggestions on", which keeps the permission prompt, and "Suggest near matches", which asks for no permission.

### Fixing saved meetings

The fix box names the count first, such as "Fix all 4 matches across 3 meetings". It stands ticked as drawn and can be unticked. With the box ticked, "Add word" replaces the heard word as whole words in the transcript body of every listed meeting. Clock times and speaker names never change. Each meeting keeps a `transcript-backup-` copy first. A meeting is written only while its text is still the text that was read. A meeting that changed in between, or that records or processes, is skipped. The answer says how many matches were changed and how many meetings were skipped. "Undo fix" then restores a meeting only while its text is still the text the fix wrote. Clearing meetings removes the copies, as it removes every transcript copy. Summaries and notes are not rewritten. Dictation history is not fixed.

Nothing is sent off this Mac for the review. No sentence stands in the config or in a log. The suggestion holds only the heard word, the correction, the app, a count, dates, its source and the day it was put aside until.

### Near matches

"Suggest near matches" is a switch of its own. It stands off at first and needs no Accessibility permission. After a meeting transcript is saved, the matcher runs off the main thread with each word strength lowered by 0.10 to a floor of 0.70. A match under the real strength becomes a suggestion. The pass never changes text and never opens the floating card. It respects dismissed pairs, the cap of 50 and private mode. It runs only while its switch stands on.

`addDictionarySuggestion` stores a new pair at the front of the list or increments the count of an existing pair. `acceptDictionarySuggestion` stores the observed-to-replacement pair at 92% Strict with an added date, removes that pair from `dictionarySuggestions` and clears its dismissed key. If the pair already exists, it adds no duplicate. A dismissed pair goes to `dismissedDictionarySuggestionKeys` and is not offered again while it is among the newest `maxDismissedDictionarySuggestionKeys` keys. The stored list is cut to `maxDictionarySuggestions` entries.

The empty dictionary centers in the All words view. Add word leads in the action bar as its primary action with Shift-Command-N on the words page. Import dictionary is the one button in the group, bordered, with Shift-Command-I and a visible focus ring. Cancelling the file panel returns focus to Import dictionary.

---

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/dictionary-suggestion-prompt-controller.swift` | Handler | line 12: DictionarySuggestionPromptController shows the floating card and runs its countdown |
| `native/sources/native-app/dictation-correction-monitor.swift` | Handler | line 976: DictationCorrectionMonitor polls focused text and emits suggestions |
| `native/sources/native-app/dictation-correction-monitor.swift` | Handler | line 31: DictionaryCorrectionDetector selects the correction pairs |
| `native/sources/native-app/dictionary-view.swift` | Handler | line 753: handleDictionaryCorrectionPromptsToggle routes the switch through the controller |
| `native/sources/native-app/controller.swift` | Handler | line 5863: addDictionarySuggestion stores a suggestion and queues the prompt |
| `native/sources/native-app/models.swift` | Shared | line 1708: DictionarySuggestion carries the observed and replacement text |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/dictionary-suggestion-prompt-controller-tests.swift` | Automated test | Checks the auto-dismiss decisions at timer fire and after the fade |
| `native/tests/transcriber-tests/dictionary-correction-detector-tests.swift` | Automated test | Checks which edit shapes become suggestions |
| `native/tests/transcriber-tests/dictionary-browser-tests.swift` | Automated test | Checks that an accepted suggestion gets an added date |
| `native/tests/transcriber-tests/dictionary-review-tests.swift` | Automated test | Checks evidence, the fix and its undo on a synthetic store, near matches, the config and the review words and keys |
| `native/tests/transcriber-tests/design-review-experimental-tests.swift` | Automated test | DesignReviewExperimentalTests covers the suggestions description, the combined VoiceOver label and value and the empty dictionary shortcuts |

---

## 4. SOURCE METADATA

- Group: Dictionary
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `dictionary/dictionary-suggestions.md`
- Origin: fork-changed (dictionary-sort-filter-tags)

Related references:
- [dictionary-screen.md](dictionary-screen.md) - The Dictionary screen
- [word-matching.md](word-matching.md) - Custom word matching
