---
title: "Feature Specification: Show every dictionary word with its category, what it was heard as and its corrections"
description: "The Dictionary lists one row per written word with category, heard forms and a correction count, and a pane shows sentences from meetings."
trigger_phrases:
  - "dictionary words page"
  - "dictionary categories"
  - "heard as corrections"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Show every dictionary word with its category, what it was heard as and its corrections

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, operator pick of 2026-12-26 |
| **Status** | In Progress |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 13 of 33 |
| **Predecessor** | 012-people-personal-details |
| **Successor** | 014-dictionary-review |
| **Handoff Criteria** | Every row of `acceptance-criteria.md` is closed and strict validation passes |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 13** of the Build the approved page layouts specification.

**Scope Boundary**: The All words view and its pane. The review view is the next phase.

**Dependencies**:
- `001-shared-page-parts`
- The dictionary in `config.json` and the matcher report

**Deliverables**:
- Grouped word table with categories
- Detail pane with sentences
- Local correction record
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The operator wrote on Dictionary in round 1: "Combines a with c both features".

The round 5 drawing was approved without a note. Its drawing says: "Edits move from the row to the side panel. Sentences stay in the review list until you decide what to do."

### Problem Statement
The Dictionary lists each heard form as its own row with a match strength, tags and a date. It cannot say what kind of word it is, how often it corrected something or where.

### Purpose
A person sees each word once, what the app mishears it as, how often it fixed it and in which sentences.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

```text
$ git grep -n 'case word, replacement, threshold, tags, addedAt' 52b693e8a -- app/native/sources/transcriber-core/dictionary-browser.swift
52b693e8a:app/native/sources/transcriber-core/dictionary-browser.swift:11:    case word, replacement, threshold, tags, addedAt

$ git grep -n -A8 'public struct CustomWord: Codable' 52b693e8a -- app/native/sources/transcriber-core/custom-word-matcher.swift
52b693e8a:app/native/sources/transcriber-core/custom-word-matcher.swift:9:public struct CustomWord: Codable, Equatable, Identifiable, Sendable {
52b693e8a:app/native/sources/transcriber-core/custom-word-matcher.swift-10-    public var id = UUID()
52b693e8a:app/native/sources/transcriber-core/custom-word-matcher.swift-11-    public var word: String
52b693e8a:app/native/sources/transcriber-core/custom-word-matcher.swift-12-    public var replacement: String?
52b693e8a:app/native/sources/transcriber-core/custom-word-matcher.swift-13-    public var matchingThreshold: Double = 0.85
52b693e8a:app/native/sources/transcriber-core/custom-word-matcher.swift-14-    public var addedAt: Date?
52b693e8a:app/native/sources/transcriber-core/custom-word-matcher.swift-15-    public var tags: [String] = []
52b693e8a:app/native/sources/transcriber-core/custom-word-matcher.swift-16-
52b693e8a:app/native/sources/transcriber-core/custom-word-matcher.swift-17-    enum CodingKeys: String, CodingKey {

$ git grep -n 'CustomWordMatcher.apply(\|MeetingVocabulary.apply(\|MeetingVocabulary.applyOffMain(' 52b693e8a -- app/native/sources/native-app || echo 'no match'
52b693e8a:app/native/sources/native-app/audio-file-import-controller.swift:225:        diarizedTranscript = MeetingVocabulary.apply(to: diarizedTranscript, customWords: config.customWords).text
52b693e8a:app/native/sources/native-app/controller.swift:8274:                    rawTranscript = await MeetingVocabulary.applyOffMain(to: outcome.transcript, customWords: snapshot.customWords).text
52b693e8a:app/native/sources/native-app/controller.swift:8326:                    rawTranscript = await MeetingVocabulary.applyOffMain(to: diarization.outcome.transcript, customWords: snapshot.customWords).text
52b693e8a:app/native/sources/native-app/meeting-session.swift:1558:        let vocabulary = MeetingVocabulary.apply(to: stitchedTranscript, customWords: config.customWords)
52b693e8a:app/native/sources/native-app/transcription-runtime.swift:2348:        let correctedText = CustomWordMatcher.apply(text: result.text, customWords: entries)

$ git grep -n -i 'category\|correctionCount\|lastUsed' 52b693e8a -- app/native/sources/transcriber-core/custom-word-matcher.swift app/native/sources/transcriber-core/custom-word-metadata.swift || echo 'no match'
no match
```

A word stores a heard form, an optional written form, a match strength, a date and tags. It has no category, use count or last use. The app replaces words in dictations and meetings and keeps no record of the replacements.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- One row per written word with Word, Category, Heard as and Corrections
- The views All words and To review, search, category filters and a footer with totals
- A detail pane with heard forms, sentences from meetings and editing
- A category per word and a local record of corrections

### What changes for the person
- Heard forms of one written word stand in one row. Each form keeps its own match strength, tags and date.
- The columns Match, Tags and Added leave the table. The pane shows them per heard form.
- Edits move from the row to the side panel. The drawing approved this.
- The column headings sort. The sort button moves into the Actions panel.
- Suggestions leave the top of the list and stand in To review, which phase `014-dictionary-review` builds.
- Corrections count from the day this ships and the page says since when. Older meetings have no count.

### What stays and where it lives
- Tag, replacement and match filters stay in the Actions panel with Clear filters.
- Select, bulk threshold, bulk tag, bulk delete, Duplicate, Delete, Import, Export and the suggestion switch stay in the Actions panel and right click menu.
- Add word stays on Shift-Command-N with its new row, as the app has it today because Command-N starts a meeting. The floating suggestion card with Add and Ignore stays.
- The Accessibility permission prompt and the empty and nothing found states stay.
- The command line keeps its commands and fields.

### Out of Scope
- The review view itself. Phase `014-dictionary-review` builds it.
- Changing how words are matched.
- Guessing a category with a model.
- A new command line option for the category.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/dictionary-view.swift` | Modify | Table of grouped words, filters, pane, actions |
| `app/native/sources/native-app/dictionary-list-layout.swift` | Modify | Columns, sort, widths |
| `app/native/sources/native-app/dictionary-browser-views.swift` | Modify | Tag editor used from the pane |
| `app/native/sources/native-app/dictionary-word-detail-view.swift` | Create | Detail pane |
| `app/native/sources/transcriber-core/custom-word-matcher.swift` | Modify | Optional category on a word |
| `app/native/sources/transcriber-core/custom-word-dictionary.swift` | Modify | Category in import and export |
| `app/native/sources/transcriber-core/dictionary-browser.swift` | Modify | Grouping by written form, category filter and sorts |
| `app/native/sources/transcriber-core/dictionary-correction-log.swift` | Create | Local record of corrections |
| `app/native/sources/transcriber-core/dictation-store.swift` | Modify | Migration and clearing of the record |
| `app/native/sources/native-app/controller.swift` | Modify | Record corrections of saved meetings |
| `app/native/sources/native-app/transcription-runtime.swift` | Modify | Record corrections of dictations with the word id |
| `app/native/sources/native-app/audio-file-import-controller.swift` | Modify | Record corrections of imports |
| `app/native/sources/native-app/meeting-session.swift` | Modify | Record corrections of the stitched meeting transcript |
| `app/native/tests/transcriber-tests` | Modify | Dictionary suites and pictures |
| `app/database-schema.md` | Modify | The new table and its local only rule |
| `app/feature-catalog/dictionary/dictionary-screen.md` | Modify | Page as built |
| `app/manual-testing-playbook/dictionary/dictionary-screen.md` | Modify | Scenario |
| `app/changelog` | Modify | Entry of the version that ships it |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/dictionary-view.swift
app/native/sources/native-app/dictionary-list-layout.swift
app/native/sources/transcriber-core/custom-word-matcher.swift
app/native/sources/transcriber-core/dictionary-browser.swift
app/native/sources/transcriber-core/dictionary-config-file.swift
app/native/sources/native-app/controller.swift
app/native/sources/native-app/meeting-session.swift
app/native/sources/native-app/transcription-runtime.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-001 | The table lists one row per written form, matched without case, with the columns Word, Category, Heard as and Corrections. Heard as lists the forms with commas and is empty for a plain word. The headings sort. The chosen row is lit and the pane follows it. | Dictionary browser and table suites print `issues 0` |
| REQ-002 | The bar holds the views All words and To review with their counts, the search field and the chips All, Company, Person, Product and Term with counts, plus No category when such a word exists. One chip is chosen. Search matches the word and every heard form. The foot says the count of words and of corrections and since which day they are counted, as in `7 words · 98 corrections since 26.12.2026`. The pane says the same day beside its count. A new table starts with the newest word first, by the newest of its forms. | Dictionary browser suite prints `issues 0` |
| REQ-003 | A word has an optional category, one of Company, Person, Product and Term. The person chooses it and no model does. It is written to `config.json`, to export and import and survives an edit by the command line. A config without it opens unchanged. | Config file, import and command line tests print `issues 0` |
| REQ-004 | The pane shows the word, its category, `n corrections` and the last use, Heard as as chips with an add chip, In your meetings with up to five sentences, and Edit at the foot. Each sentence shows the meeting title, its date, the sentence with the word marked and below it the heard form struck through. A click on the title opens the meeting at that line. | Pane tests print `issues 0` |
| REQ-005 | Edit changes the written form, the category and per heard form its spelling, match strength and tags, adds or removes a form and saves in one change. Deleting a word removes all its forms and the confirmation names their count. Editing keeps the ids of the forms. | Dictionary edit tests print `issues 0` |
| REQ-006 | A local table records each replacement of a saved dictation or meeting transcript with the word id, heard form, written form, source id and line time. It stores no sentence. A retranscription replaces the rows of its meeting. Private mode records nothing. Deleting a meeting or dictation removes its rows from counts, and Clear empties them. Live drafts and the command line preview are not counted. | Correction log tests print `issues 0` |
| REQ-007 | The page follows the window width. Row height is `TranscriberRowHeight.twoLine` (44), column widths come from measured cells, the pane is `TranscriberFluidLength.sidePanel` for the 300 of the drawing, chips use `TranscriberControlSize.compact` (22) for the 24 of the drawing, the view switch and search use `regular` (28), the page inset is `pageGutter` and gaps are spacing tokens. It holds from the smallest window to 1920 points at 100, 150 and 200 percent. Narrow: the chips wrap below the search, then the view switch takes its own line, Heard as leaves before Category and Corrections stays last. When less than 400 points are left beside the pane it covers the list. | Layout tests sweep widths and zoom steps and print `issues 0`, `scripts/checks/convention_check.py app` prints `violations=0` |
| REQ-008 | Search and scroll are no slower than before. Groups and counts are worked out when words or the log change, never per keystroke or resize step. | `PerformanceBudgetTests` and `custom-word-matcher-perf-tests.swift` print `issues 0` with numbers before and after |
| REQ-009 | No path that works today is lost: add, edit, duplicate, delete, bulk actions, import, export, filters, suggestions switch and the command line. | An action id test and the dictionary CLI suites print `issues 0` |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-010 | Arrows move rows, Return opens editing in the pane, Shift-Command-N adds, Command-K opens Actions, Escape leaves editing before it clears the search. Tab reaches the chips, the pane and its forms. | Key outcome tests print `issues 0` |
| REQ-011 | VoiceOver reads a row as word, category, heard forms and corrections, chips as chosen or not and the struck line as heard as. | Accessibility tests print `issues 0` |
| REQ-012 | The pane appears without motion when Reduce Motion is on. | A render test prints `issues 0` |
| REQ-013 | The picture run holds the list, the pane with sentences, a word with no corrections, edit mode, no words, no search hit, long words, 500 words and a narrow window. | `screenshot-reference-render-tests.swift` writes the pictures and prints `issues 0` |
| REQ-014 | Schema guide, catalog, playbook and changelog are true. | All checkers print `violations=0` |
| REQ-015 | Blocks the phase: the built page matches its approved drawings `dictionary-1` in `../mockups/approved/`. Each state is drawn from the app at the size of the drawing with the same invented content, laid beside the drawing and judged by a reviewer who did not build it. A difference is repaired and drawn again, or accepted with a reason and its source. The operator sees the pairs and answers. | `python3 ../scripts/drawing-check.py check 013` prints `RESULT: PASSED` |
| REQ-016 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: Each written word stands once with its heard forms.
- **SC-002**: A correction made after the change can be seen in its sentence.
- **SC-003**: The operator finds every old action.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | Grouping hides that two forms have different match strengths | Medium | The pane shows strength and tags per form |
| Risk | An older app version that saves the config drops the category | Low | Say it in the changelog |
| Risk | Recording slows the end of a meeting | Low | Insert in one transaction off the main thread |
| Dependency | Phase `001-shared-page-parts` | High | It comes first |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: Counts are read in one grouped query.

### Security

- **NFR-S01**: The record stays in the local database and holds no sentence.

### Reliability

- **NFR-R01**: A failed record never fails a transcription.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- No words: the present empty state stays.
- A word with no corrections: the pane says No corrections counted yet and since which day counting runs.
- A very long word or twenty heard forms: the cell ends in an ellipsis and the pane wraps the chips.
- A transcript line was edited after a correction: the sentence is left out when the written word is no longer on that line.
- The meeting has no line times: the title shows without a sentence link.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 20/25 | Grouped table, pane, category and a record |
| Risk | 15/25 | Config format and every transcription path |
| Research | 8/20 | Matcher reports read |
| **Total** | **43/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

None.

### Decided by the planner
- Counts start on the day this ships and the page says since when. Reason: no record of older replacements exists.
- Corrections of dictations count without a sentence. Reason: they happened and the drawing shows sentences of meetings only.
- No new command line option. Reason: the commands keep the category they find and no one asked to set it there.
- Tags stay beside categories. Reason: tags are free words a person already uses.
- Newest first stays. Reason: it is the order of today and the drawing shows no other.
<!-- /ANCHOR:questions -->

---

