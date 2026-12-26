---
title: "Feature Specification: Models arranged by the four jobs they do"
description: "The Models section shows meetings, dictation, summaries and live captions, each with the model in use and the choices for it."
trigger_phrases:
  - "models jobs"
  - "phase 24 models jobs"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Models arranged by the four jobs they do

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, approved layout |
| **Status** | Planned |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 24 of 33 |
| **Predecessor** | 023-settings-grouped-cards |
| **Successor** | 025-models-compare |
| **Handoff Criteria** | Each job card shows the stored model and Use changes only that job |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 24** of the Build the approved page layouts specification.

**Scope Boundary**: The Models section of Settings and its details pane. The side by side comparison belongs to phase 025.

**Dependencies**:
- Phase `001-shared-page-parts`
- Phase `023-settings-grouped-cards` for the section list around the page

**Deliverables**:
- Four job cards with the model in use
- A table of choices for the open job with its actions
- The details pane beside it and the way to all models
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

Round 1: "I like a but also want features of b and c". Round 4, for all pages: "Improve design make more consistent and balanced, details etc Check sk code frontend and apply good design principles". Approved without a note in round 5.

### Problem Statement
Models is one long list grouped into Transcription, Live meetings, Cleanup, Quill and Cotypist. A meeting, a dictation and a summary each take their model from another place, and summaries are not chosen on this page at all. A person cannot see on one screen which model does what.

### Purpose
A person sees which model does each of four jobs and changes one job without changing another.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Run from the repository root.

```text
$ grep -n 'case dictation$\|case streaming$\|case postProcessing$\|case quill$\|case cotypist$' app/native/sources/native-app/app-state.swift
71:    case cotypist

$ grep -rniwE 'speedScore|accuracyScore|speedRating|accuracyRating|wer' app/native/sources/native-app/models.swift app/native/sources/native-app/models-list-layout.swift app/native/sources/native-app/models-view.swift || echo 'no match'
no match

$ wc -l app/native/sources/native-app/models-view.swift app/native/sources/native-app/models-list-layout.swift
    3771 app/native/sources/native-app/models-view.swift
    2013 app/native/sources/native-app/models-list-layout.swift
    5784 total

$ grep -rn 'Apple Intelligence' app/native/sources || echo 'no match'
no match
```

The app holds no speed score and no accuracy score for any model. The descriptions in `models.swift` are words only. The drawn name "Apple Intelligence" exists nowhere in the app.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Draw four job cards: Meetings, Dictation, Summaries and Live captions, one open at a time with Meetings open first
- Show the model in use on each card and the choices of the open job in a table
- Offer In use, Use, Download and Connect in the last column of the table
- Keep the details pane beside the cards with status, size, use, variant, delete and the use button
- Keep every other model and command reachable through "All models"
- Measure the speed of each model on this Mac from real runs
- Keep a published accuracy figure with its named source for each model that has one

### Out of Scope
- Any speed that was not measured on this Mac and any accuracy without a named source
- Test runs that the person did not ask for, to fill in a speed
- The comparison of two models, which phase 025 plans
- New models, new providers or Apple Intelligence as a summary service
- Changing which model the app chooses by default

### What changes for the person
- The first view of Models is four job cards, not the full list. The full list is one press on "All models".
- The search field and the category chip of the list work in "All models". A search typed on the job page opens the full list with the results.
- Cleanup, Quill and Cotypist models are not on the job page and are reached through "All models".
- The status words of a row become the last column: In use, Use, Download, Connect, Update, a percent, Paused or Failed.
- The setting chips of a list row stand in the details pane on the job page and stay on the rows in "All models".

### The page, as drawn

Each card has its name, one line of help, the model in use at the right and a chevron. The help lines are "Transcribe recorded meetings", "Type as you speak", "Write notes after each meeting" and "Show words as people speak". The open card holds a table with the columns Model, Speed, Accuracy and "For meetings" (or the name of the job). A row has the model name and under it the maker with "Built in", "On this Mac", the download size or "Sends audio to Mistral". On the Meetings card, below the table, stands "Compare two on my recording" (drawn once phase 025 is built). Every card has "N more models", where N counts the models of this job that the table does not show. The table shows at most four rows and the chosen one is always among them: the one in use first, then downloaded ones, then the recommended one, then the rest in catalog order. A hosted row says where the text or audio goes in place of a size. The Summaries card lists the summary services the app has. "N more models" shows the rest in the same table.

The details pane shows the name, the maker, the description, Status, Size, Used for, Variant, the line that says what a switch changes, the button "Use for meetings" and the button "Delete".

| Job | Stored choice it reads and writes |
|---|---|
| Meetings | The final transcript model, on this Mac or Mistral |
| Dictation | The dictation provider and its model, with the local fallback in the pane |
| Summaries | The summary provider and its model |
| Live captions | The live transcript model, also Off |

### Decisions of the planner

- Speed is measured on this Mac from real runs and accuracy is a published figure with its source named. A model without a source shows no bar. The operator chose this on 2026-12-26 as "Measured and sourced". Reason: no number may be invented.
- A speed shows after 5 runs of at least 3 seconds with 2 minutes of audio together. Reason: fewer or shorter runs swing too much to compare.
- Accuracy bars are drawn only within one reference test set per language. Reason: figures from different test sets do not compare.
- Cleanup, Quill and Cotypist stay under "All models" and open from there. Reason: the drawing has four jobs and these three keep their present rows.
- The Summaries card lists the summary services the app has, not "Apple Intelligence". Reason: the app has no such service.
- A hosted row says where the text or audio goes in place of a download size. Reason: it has no size and a person needs to know what leaves the Mac.
- The table shows at most four rows and the chosen one is always among them. Reason: the card stays short and never hides what is in use.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/model-speed-store.swift` | Create | Keeps the measured run times per model on this Mac |
| `app/native/sources/native-app/model-accuracy-records.swift` | Create | The published figures, each with its source |
| `app/native/sources/native-app/transcription-runtime.swift` | Modify | Times each real transcription and reports it |
| `app/native/tests/transcriber-tests/model-scores-tests.swift` | Create | Run counts, records and drawing rules |
| `app/native/sources/native-app/models-view.swift` | Modify | Job cards, table, pane and All models |
| `app/native/sources/native-app/models-list-layout.swift` | Modify | Which rows a job lists and in what order |
| `app/native/sources/native-app/models-jobs.swift` | Create | The four jobs, the model in use and the effect line, as plain values |
| `app/native/sources/native-app/meeting-model-controller.swift` | Modify | Set the final or live model from a job card |
| `app/native/sources/native-app/settings-page.swift` | Modify | All models in the page bar |
| `app/native/sources/native-app/settings-section-list.swift` | Modify | Search entries and links into Models |
| `app/native/tests/transcriber-tests/models-jobs-tests.swift` | Create | Jobs, order, buttons, effects |
| `app/native/tests/transcriber-tests/models-list-layout-tests.swift` | Modify | List behind All models |
| `app/native/tests/transcriber-tests/models-state-shots.swift` | Modify | Pictures |
| `app/design-system/README.md` | Modify | Job card and table |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/models-view.swift
app/native/sources/native-app/models-list-layout.swift
app/native/sources/native-app/meeting-model-controller.swift
app/native/sources/native-app/meeting-model-choice.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement | Check that can be run |
|---|---|---|
| REQ-001 | The page shows the four cards in the drawn order with their help lines and the stored model of each. Meetings is open. Opening another card closes it. | `swift test --package-path app/native --filter ModelsJobs` prints `issues 0` |
| REQ-002 | Use changes the one job of the card. The line under the pane says what changes and what stays, such as "Switching to Parakeet changes Meetings only. Dictation already uses Parakeet.". It is worked out from the config. | `--filter ModelsJobs` compares every other stored key before and after and prints `issues 0` |
| REQ-003 | When live captions also write the final transcript, the Meetings card says "Same model as live captions", its Use buttons are disabled and the line says to change Live captions first. | `--filter ModelsJobs` prints `issues 0` |
| REQ-004 | Download, pause, resume, cancel, retry, update, connect, delete and their confirmations work as on the present page. Delete shows only for a model that can be removed. Connect never sends audio before the present consent question is answered. | `--filter Models` prints `issues 0` |
| REQ-005 | Speed comes only from real runs on this Mac: the seconds of audio divided by the seconds of transcription, without model loading or waiting. It shows after 5 runs of at least 3 seconds each that hold at least 2 minutes of audio together. It is worked out over the last 50 such runs. Below that the row has no speed bar and the pane says "Not measured yet" with the runs so far. | `swift test --package-path app/native --filter ModelScores` feeds run lists to the store and prints `issues 0` |
| REQ-006 | An accuracy record holds the model and its variant, the published figure, what the figure measures, the test set, the language, the name of the source, its public address and the date it was read. A record with an empty field is not used. A model without a record shows no accuracy bar and no number. | `--filter ModelScores` walks every record, checks each field and that the model exists in the catalog and prints `issues 0` |
| REQ-007 | No number is invented, estimated or copied from a similar model. A speed bar is the measured speed against the fastest measured model on this Mac. An accuracy bar is 100 minus the published word error rate and is drawn only for records of the one reference test set of that language. Any other record shows as text with its source. | `--filter ModelScores` asserts that each drawn value follows from a run list or a record and prints `issues 0` |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Check that can be run |
|---|---|---|
| REQ-008 | "All models" in the page bar and "N more models" reach every model of the present list, with variants, language and precision choices, Cleanup, Quill, Cotypist, coming soon and unavailable downloads. | `--filter ModelsJobs` compares the reachable entries with the present list and prints `issues 0` |
| REQ-009 | The table columns are Model, Speed, Accuracy and the job name, in that order. A long name wraps to two lines and stays whole in the help tag. The table has at most four rows with the one in use among them, and a hosted row says where text or audio goes. A job with no choice shows "No model for this job yet" with a way to All models. | `--filter ModelsJobs` prints `issues 0` |
| REQ-010 | The page follows the window width. Lengths are rem tokens, size ladder steps or named constants of their component. Page lengths use `TranscriberFluidLength`. It holds from the smallest window to 1920 points at 100, 150 and 200 percent. When the pane does not fit beside 400 points of list the details take the place of the cards with a way back, as today. Below the two column breakpoint the maker line moves under the name and the score columns fold under it. | `swift test --package-path app/native --filter Models` sweeps window widths and prints `issues 0`. `python3 scripts/checks/convention_check.py app` prints `violations=0` |
| REQ-011 | Every control can be reached and used from the keyboard. Up and Down move through rows, Return runs the main button of the row, Command-Return is Use, the delete shortcut deletes, Right and Left open and close the details and Command-K lists every action. A card title opens with Space or Return. | `swift test --package-path app/native --filter Models` prints `issues 0`, then the operator tries it |
| REQ-012 | VoiceOver reads every control with its name, value and state. A card says its job, its model and whether it is open. A row says name, place, state and its button. | Accessibility expectations in `app/native/tests/transcriber-tests/models-jobs-tests.swift` print `issues 0`, then one pass with VoiceOver |
| REQ-013 | With Reduce Motion on, a card opens and closes without movement and no progress bar pulses. | `app/native/tests/transcriber-tests/models-jobs-tests.swift` checks the reduced motion path and prints `issues 0` |
| REQ-014 | No search, scroll or resize step is slower than before this phase. | `swift test --package-path app/native --filter PerformanceBudgetTests` and `--filter WindowResize` print `issues 0`, with numbers before and after |
| REQ-015 | The picture run holds these states: Meetings open with a chosen row, each other card open, a download running, a failed download, Privacy mode, unified live captions, the empty job, All models and the narrow details view. | The screenshot reference run writes one picture per state from `app/native/tests/transcriber-tests/models-state-shots.swift` |
| REQ-016 | Documents and the changelog say what was built and nothing more: `app/design-system/README.md`, `app/feature-catalog/transcription-models/models-page.md`, its playbook file and `app/changelog/`. | `python3 scripts/checks/convention_check.py app`, `check_catalog_anchors.py` and `check_playbook_scenarios.py` print no violation and the changelog shape check passes |
| REQ-017 | Blocks the phase: the built page matches its approved drawings `models-1` in `../mockups/approved/`. Each state is drawn from the app at the size of the drawing with the same invented content, laid beside the drawing and judged by a reviewer who did not build it. A difference is repaired and drawn again, or accepted with a reason and its source. The operator sees the pairs and answers. | `python3 ../scripts/drawing-check.py check 024` prints `RESULT: PASSED` |
| REQ-018 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: A speed appears only after enough real runs and every accuracy names its source.
- **SC-002**: Each of the four jobs is changed from its card with the others left alone.
- **SC-003**: Every entry of the present list is still reachable.
- **SC-004**: No number on the page lacks a measurement or a source.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | Published figures come from different test sets and do not compare | High | Bars only for the one reference set, the source named beside each figure |
| Risk | Most models have no usable figure, so few bars show | Medium | The row stays clean and the pane says that no source is known |
| Risk | `models-view.swift` is large and holds download state | High | The job page reads the present list entries and calls the present actions |
| Risk | A shared download is removed for one job while another uses it | Medium | Keep the present removal policy and its confirmation |
| Dependency | Phases 001 and 023 | High | Build after them |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: A resize step of the page builds no more rows than the list does today.

### Security

- **NFR-S01**: Run times stay on this Mac and hold no text, title or path. No key and no audio leaves the Mac from this page without the present consent.

### Reliability

- **NFR-R01**: A stored model that is gone from the catalog shows under its stored name.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- Privacy mode on, so hosted models cannot be used and say why.
- No model downloaded for a job.
- Live captions Off.
- A download that fails while its card is closed still shows Failed on the card.
- A model that needs a newer macOS.
- MedASR asks for its licence before the download.
- A hosted model gets no measured speed, because the network decides it.
- A speed file that is missing or broken starts empty.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 19/25 | A new view over the present entries and actions |
| Risk | 17/25 | Four stored choices with different paths |
| Research | 8/20 | Where each job reads its model |
| **Total** | **44/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

None. Each question is settled under Decisions of the planner.
<!-- /ANCHOR:questions -->

---
