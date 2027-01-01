---
title: "Skilled Transcriber app: Transcription models, models page"
description: "Feature catalog for the transcription models category of the app skill."
version: 1.2.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "models page"
  - "models screen"
  - "download a speech model"
  - "set active model"
  - "delete a model"
  - "model downloads"
  - "download progress"
  - "pause a model download"
  - "resume a model download"
  - "model download failed"
---

# Skilled Transcriber app: Transcription models, models page

[All features](feature-catalog.md) · [Models page](#models-page) · [Model downloads](#model-downloads)

---

## Models page

Use this page to choose the model that meetings, dictation, summaries and live captions run on, to install a model and to compare two models on one minute of a saved recording. It is the "Models" tab of the Settings page. You also open it from a "View cleanup models" or "Choose Model…" link, or from the sidebar's Settings row while a cleanup model has an update.

### How it works

#### The four job cards

- The screen opens with four job cards: Meetings, Dictation, Summaries and Live captions. They stand one under the other under the Models page bar, with Meetings open first.
- Each card names its job, one line of help, the stored model at the right and a chevron. It opens to a table of its choices with their actions.
- A card with a failed download names it under the help, such as "Whisper download failed", because the model in use can be another one.
- The open card's table has the columns Model, Speed, Accuracy and the job name. The Speed and Accuracy columns each stand only where one visible row has a figure.
- The action column is the last column and is as wide as its widest button. It reads In use, Use, Download, Connect, Update, a percent while a download runs, Resume or Retry.
- A row names the model and under it the maker with Built in, On this Mac, the size or where the audio goes. A hosted row says where the text or audio goes in place of a size.
- A name or line that does not fit ends in an ellipsis, with its whole text in the tooltip.
- The table shows at most four rows, with the model in use among them: in use first, then downloaded models, then the recommended one, then the rest in catalog order.
- The more models row shows the rest in the same table.
- The Summaries card lists the summary services the app has.
- All models in the page bar opens the full searchable list, grouped by category, with a fixed status column and setting chips per row.
- The selected model's options and actions stand in a pane on the right, and every model stays in this one list under All models.
- The pane beside the cards shows the chosen row with its scores and the line that says what a switch changes.

#### Use and the effect line

- Use changes the one job of its card. Meetings writes the final transcript model, Dictation the dictation backend or provider, Summaries the summary provider and Live captions the live model, including Off.
- The pane shows the facts in two columns. Status reads In use for the model of this job, Downloaded for a model on this Mac that serves another job, or the word of its download state.
- Used for names the jobs the model now does.
- The pane line says what changes, worked out from the stored choices, such as that Dictation already uses the model.
- It stands directly over the buttons of this job at the foot of the pane, side by side at one width.
- When live captions also write the final transcript, the Meetings card reads "Same model as live captions", its Use buttons stand disabled and the line says to change Live captions first.
- A search typed on the job page opens the full list with its results. Cleanup models stay in the full list. Links and tour steps that name a model open the full list on its row.

#### Speed and accuracy

- A speed comes only from real runs on this Mac. The transcription runtime records the seconds of audio and of transcription for each finished run, without model loading or waiting, and holds no text, title or path.
- A speed stands after five runs of at least three seconds, with two minutes of audio together, worked out over the last fifty such runs. A bar is that speed against the fastest measured model on this Mac.
- Below the limit the row has no speed bar and the pane says "Not measured yet" with the runs so far.
- An accuracy bar comes only from a published record that holds the model and its variant, the figure, what the figure measures, the test set, the language, the source name, its public address and the date it was read.
- Bars draw only within the one reference test set of a language. Any other record stands as text with its source in the pane.
- Where no visible row has a record, the Accuracy column leaves the table.
- No shipped record stands until a figure is collected with its source read and named, so a person sees no Accuracy column and the pane says that no published figure is known.

#### Compare two on one minute

- The Meetings card holds a "Compare two on my recording" button at the left of its footer row. It opens a comparison over the job cards.
- The player plays one minute of the newest meeting with a saved recording, starting at the first minute with speech. The title menu picks another meeting with a recording.
- "Other minute" moves to the next minute with speech and wraps at the end. Space plays or pauses, and the side arrows move inside the minute.
- Each column transcribes the minute with one downloaded model of this Mac. A menu over each column picks its model, and the passes run one after the other.
- The seconds under a column measure its pass without loading.
- Words that differ stand on the neutral plate under a single underline in both columns, with neighbouring differing words under one mark.
- A name from the dictionary that one text has and the other lacks is named under the count.
- The two cards stand at one height, with their seconds, counts and buttons on shared lines. Under both columns the effect line of the jobs says what a switch changes.
- "Use for meetings" writes the final model of Meetings only. Keep changes nothing.
- Choosing another model, meeting or minute cancels the run in flight, waits for its end and starts again, and the old texts leave as soon as the choice is made.
- When the comparison ends, the models in use load again. Escape goes back to the job cards.

#### Search, categories and grouping

- The Settings page's one search field, "Search settings and models…", filters the list. A category menu stands above the list as a chip: "All categories" or one of the categories `ModelsCategory` defines, "Transcription", "Live meetings" and "Cleanup".
- With words in the field, the matching models stay the list's own rows with their buttons and selection, and the matching settings and shortcuts follow them in the same list.
- When no model matches and a setting or shortcut does, the settings results take the list's place.
- While a model is open in one column, the category chip stands at the far end of the All models line. A section drawn on its own brings its own "Search models…" field.
- Category headings use the shared settings heading, gray capitals in the row name style on the form's heading line, with a hairline between sections and between rows.
- Each heading and its rule leave with the first row when the list is short.
- The list groups the rows by category, with the experimental dictation models under "Transcription · Experimental" and installed models this macOS cannot run under "Unavailable on this Mac".
- A search keeps the rows whose name, company, description, size or category holds every word. A Gemma 4 download shows under Cleanup once.

#### The company on every row

- Every row names the company that made the model, from one source, `ModelMaker`: the original maker, never the runtime and never who converted it, so a fine-tune names the company of its base.
- A list of 560 points or wider gives the company a column of its own before the size. A narrower list sets it under the name.
- Model menus in Settings, the meeting model list, the chat and summary model lists and the menu bar's dictation list carry it on each model row's second line.

#### Hosted Mistral models

- The two Mistral models are listed as hosted models: Voxtral Small 3.1 with the dictation and meeting models, Voxtral Realtime 3.1 with the live meeting models.
- They say "Sends audio to Mistral" under the name and read "Not connected", "Connected", "Active" or "Off in Privacy mode".
- Their one main button is "Connect", which opens the Mistral connection in Settings, or "Use", which sets the model for final transcripts, or for live text with "Use for dictation" beside it.
- The first use asks in the pane before any audio leaves this Mac.

#### Rows, the status column, chips and the pane

- Each row of a model on this Mac is one 36 point line at every width, 44 where the company stands under the name, and taller where a row runs to three lines.
- The row holds the state as plain text in a column as wide as its widest word, then the model's glyph and its name.
- Its Language and Precision values stand as chips after the name when the model exposes them, and its size in gray at the right edge. The size always stands whole.
- A scrolled list says More above. The chips step down to the first one and then to none, and only then does the name lose its end. A chip value longer than 110 points truncates.
- A narrow list takes a narrower state column, where a two word state takes two lines.
- The status word comes from `ModelsListLogic.status`: "Active" in green and "Update" in blue, both with a green dot when the model is in use and "Active, update available" in the pane.
- "Downloaded" and "Available" (a model macOS provides) stand in gray, "Not downloaded" in tertiary ink, the percent while files arrive, "Paused" in amber, "Failed" in coral, "Not supported" or "Unavailable".
- A family row names the variant in use, so the list always marks the active dictation model while the pane browses another variant.
- `ModelsRowChipResolver` decides which chips the row draws from the model's backend, variant and status.
- A chip shows the value and a chevron without a border, so it does not read as the category filter, and opens the app's own Menu panel with the current value checked.
- A Language chip writes the model's existing language setting through `setSettingFromUI`.
- A Bodhan Precision chip selects an on-disk variant from the same table the pane uses and asks before downloading a variant that is not on disk.
- A Bodhan Flex Output chip opens the output setting.
- A one-value setting draws its chip disabled with its value. An incompatible model draws its chips disabled with the reason. A model with no setting draws no chip.
- A chip consumes its own click and never selects or opens the model.
- The row is one labelled accessibility element that names its status, name, company and size, and each chip is a reachable button read once with its setting name and value.
- The pane on the right shows the selected model: the glyph and name with the category line, the description, the size and state, the download progress and an update notice.
- It holds the "Variant" menu of the Parakeet, Whisper and Bodhan families, the "Language" menus, and the "Precision" menu on its own line under Language in the same 80 point label column.
- Every language menu uses the shared `TranscriberPopUpButton` language contract through `TranscriberSettingControl`, so Settings and Models draw the same `TranscriberLanguageMenuLogic` panel.
- It opens focused on the checked language, shows eight whole rows, indicates when more languages scroll and keeps focus inside until a choice or Escape.
- The Apple Speech System Language row reads "System", and the pane adds the full resolved language line with the built-in status and saved speech explanation.
- A recommended model repeats its Recommended badge in the row when the row is wide enough.
- The switching controls sit in the action group, and "Delete" in coral sits in its own destructive group below them, each at rem(28) high including "Download".
- The download progress comes from `ModelsDownloadLogic`. The list row shows its percent, the pane shows the bar and transferred size, and the disabled precision chip names when it unlocks.
- The language and output fields and row chips dim with "Settings unlock when the download finishes."
- The Variant menu of a family stays enabled because it only browses, and Pause stays on Return.
- A cleanup model update notice comes from `ModelsUpdateNoticeLogic`, names the installed build as the alternative and says whether updating switches the active feature.
- The pane also shows a notice on the Nemotron 3.5 card when a newer build is available.
- Every delete and update asks first.
- The shared confirmation names the shared file, affected features and disk space for a shared Gemma download, and a plain delete shows the text "The downloaded model files will be removed from this Mac. You can download the model again later."
- The shared-use card draws its uses and the removal block through `ModelsUseLogic` and `ModelsRemovalPolicy`.
- On a page too narrow for the pane, a row's caret or the Right arrow opens the details in the list's place under an "All models" row, and Left arrow or Escape goes back.

#### The action bar, keyboard and availability scans

- The action bar counts the listed models and the downloaded ones. It reads a count such as "0 of 26 models" while a search or a category is on, and "Downloading 1 model" while files arrive.
- Return runs the selected model's main action, the first of update, set active, connect, download and pause it offers. The bar names it.
- Command Return sets the model active when Return updates it. Control X deletes after the confirmation.
- Command K, or Actions in the Settings header, opens every action ahead of the Settings page's own commands, with "Choose variant…", "Ask about meetings" (Command J), "Show category…" and "Check for model updates".
- The rows and the pane read the model library and `settingsModelAvailability`.
- The availability is scanned at launch, when the Models section opens, when a Settings pane opens, and after every model file change the app makes itself.
- On a return to the app it is scanned again only when the Models section is showing or a known model folder moved since the last scan.
- That check is one stat per folder off the main thread rather than a read of every model file, so a model downloaded or deleted from outside the app is still seen.
- A Settings search result or a tour step that names a category or a model selects its row.

#### Idle release

- Speech models leave memory after thirty minutes without use.
- The transcription coordinator counts every entry that loads, holds or uses a model.
- After half an hour without one it asks whether the app is in the foreground, meaning a dictation, a meeting or another audio session is running.
- Only when the app is quiet and no use began meanwhile does it let go of the loaded speech engines, the cleanup engine, the voice detector and the speaker model.
- No file and no setting is touched, so the status column keeps reading "Active" or "Downloaded" for a downloaded model, never "Not downloaded".
- The first dictation after such a pause starts loading the moment its key goes down. The microphone starts at once and the text can follow a few seconds later.
- Every path loads its model again by itself: dictation, the live preview, a meeting with its live text, voice detection and speakers, the final pass, an import and Computer Use.
- The idle release lets go of the shared Gemma engines as well, unless the dictation or writing preparation plan names Gemma or an entry outside the coordinator runs on a shared engine, and the recording gate then forgets the Gemma plans.
- A busy app at the end of the pause is asked again later with a growing wait, and a sleeping Mac counts the pause by the wall clock.

### Limits

- A hosted model has no measured speed.
- A record with an empty field is not used, and a variant never borrows a sibling figure. A model without a record shows no bar and no number.
- The two Mistral models have no size and no files, and they never count as downloaded.
- A company name is never cut.
- The comparison menu never offers the other column's model or a hosted model, and no line says a text is right or wrong.
- A comparison stores nothing. The minute is a temporary mono file under a name of its own that goes away when the view closes, on cancel and on failure.
- The pass counts no meeting transcription and records no speed.
- The comparison does not start during a recording, a re-transcription, an import or a model change. A meeting or dictation start cancels it and silences the player first.
- While a comparison runs, re-transcription, import and model changes wait, through the reload at its end.
- A run that a meeting or dictation stopped leaves both columns stopped with "Run again".
- Without a saved recording, with fewer than two downloaded models or without a minute of speech, the page names what is missing.
- While another transcription uses the models, when the recording is no longer there or when the minute cannot be read, the page says so over the player and columns with "Try again".
- Nothing in the view reads model files.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/models-view.swift` | Code | line 46: ModelsView declares the Models screen, its list entries, actions and pane cards |
| `native/sources/native-app/models-list-layout.swift` | Code | ModelsListLogic groups, searches and labels the rows. ModelsRowChipResolver picks the row chips. ModelsListRow draws the fixed status column, glyph, name, chips and size |
| `native/sources/native-app/app-state.swift` | Code | line 74: ModelsCategory declares the category titles and their order |
| `native/sources/native-app/models.swift` | Code | BackendOption holds the label, the size label, the description, the installed check and the compatibility check for each model |
| `native/sources/native-app/models-jobs.swift` | Code | ModelsJob and ModelsJobsLogic hold the four jobs, their rows and order, the stored choices and the effect line |
| `native/sources/native-app/models-compare-view.swift` | Code | ModelsCompareView draws the comparison page, its player and its two columns, and wires Use for meetings to the Meetings setter |
| `native/sources/native-app/models-compare-run.swift` | Code | ModelsCompareRunner runs two passes in one task from handed in steps, with order, release, cancel, cleanup and reload. ModelsCompareOwner holds the current choice of meeting, minute and models with its clip in one task from handed in steps, so the newest choice always wins and closing the page starts nothing |
| `native/sources/native-app/models-compare-diff.swift` | Code | ModelsCompareDiff aligns the words of both texts and marks differing words and dictionary names |
| `native/sources/native-app/models-compare-clip.swift` | Code | ModelsCompareMinutes finds the minutes with speech and ModelsCompareClipStore writes the temporary mono minute and takes no new clip after its folder was cleaned up |
| `native/sources/native-app/model-speed-store.swift` | Code | ModelSpeedStore keeps the measured run times per model on this Mac and ModelSpeedLogic works out when a speed shows |
| `native/sources/native-app/model-accuracy-records.swift` | Code | ModelAccuracyRecord holds one published figure with its source and ModelAccuracyLogic decides which records draw a bar |
| `native/sources/native-app/model-availability-folders.swift` | Code | line 12: ModelAvailabilityFolders holds the known model folders and the cheap look at their modification dates |
| `native/sources/native-app/settings-page.swift` | Code | line 1136: modelsSection draws ModelsView (line 1113) for the models tab that case .models (line 1091) routes to |
| `native/tests/transcriber-tests/design-system-molecule-tests.swift` | Test | Checks the prominent heading's bright pixels, type role, spacing and divider |
| `native/tests/transcriber-tests/models-tests.swift` | Test | Suite "BackendOption" checks that BackendOption.compatibleOptions keeps only the options the running macOS supports |
| `native/tests/transcriber-tests/models-list-layout-tests.swift` | Test | Suites "Models list layout", "Models row chip resolver", "Models list row layout", "Models row chip actions" and "Models list row accessibility" check the status chips, grouping, search, resolver chip rules, fixed status column, row order, chip click routing, Language readback and row accessibility labels |
| `native/tests/transcriber-tests/model-maker-tests.swift` | Test | Suites "Model maker" and "Models hosted rows" check that every model names a company, the menus carry it and the hosted rows have their categories, states and buttons |
| `native/tests/transcriber-tests/model-availability-return-tests.swift` | Test | Suites "Model availability on return" and "Model availability folders" count the scans over ten returns, with none when nothing moved, one after a changed folder and one when Models is open, and check the folder look and its change detection |
| `native/tests/transcriber-tests/models-jobs-tests.swift` | Test | Suite "Models jobs" checks the card order and stored models, the effect lines, the row order and reachability and that Use changes one job only |
| `native/tests/transcriber-tests/model-scores-tests.swift` | Test | Suite "Model scores" checks the speed limits, the last fifty runs, the store file and the accuracy record rules |
| `native/tests/transcriber-tests/models-compare-tests.swift` | Test | Suite "Models compare" checks the word alignment, the minutes with speech, the run order and every way the run stops, the offered models and Use for meetings |
| `manual-testing-playbook/transcription-models/models-page.md` | Playbook | Tries the job cards, the list search and categories, the status column and chips, the pane actions, the comparison and idle release |

Origin: upstream

### Related

- [Model downloads](#model-downloads) - Transfers the files a card installs
- [MedASR license terms](features--transcription-models-local-backends.md#medasr-license-terms) - Asks for terms before the MedASR download starts

---

## Model downloads

This is the coordinator that downloads a model's files and validates each one. You meet it on the "Models" screen, where a model card shows the progress bar, the current file and the remaining time.

### How it works

#### The transfer

- The `download` method on `ModelDownloadCoordinator` takes a `ModelDownloadManifest` and a destination directory.
- Requests that name the same model, the same destination and the same manifest contents share one job, and each caller still receives its own progress callback.
- A caller can pass `cancelWhenUnobserved` so the transfer stops when its last waiting caller cancels. `cancel` and `cancelAndWait` stop transfers by model, and `removeDownload` deletes the finished files, the partial files and the saved state.
- `ModelDownloadManifest` holds the files for one model revision. Each `ModelDownloadFile` carries a relative path, a remote URL, an optional expected size and an optional SHA-256 digest.
- The coordinator checks free disk space before the transfer starts when every file states its size.
- It asks for the bytes that are still missing plus 512 MB, so a paused download needs no room for what it already has.
- It writes each file to a partial file and moves the partial file into place with `moveAtomically` when it is complete. A transient failure is retried with a growing pause.
- `ModelDownloadError` reports a stalled transfer, a size or checksum mismatch, a changed ETag and a conflicting in-flight download as readable text.

#### Progress

- Progress arrives as `ModelDownloadProgress` snapshots. `ModelDownloadPhase` runs through `downloading`, `preparing`, `ready`, `paused` and `failed`.
- A snapshot carries the current file, `completedBytes`, `totalBytes`, `bytesPerSecond`, `estimatedSecondsRemaining` and `retryCount`.
- In the "Models" screen the card shows a progress bar, a phase label such as "Downloading" or "Preparing", the current file name and the byte and time detail. A "Pause download" button stops the transfer.

#### The pane and other callers

- Speech backends that download their files through the coordinator also reach it when they prepare a model for dictation or a meeting.
- On the Models page the details pane has a draggable leading edge between 240 and 480 points. A pull previews the pane and the list beside it, and the release stores the width in unzoomed points.
- A double click forgets the stored width and the fluid side panel width returns. Where the wider pane would take the list under 400 points, the pane replaces the list instead of standing beside it.

### Limits

- A path that would leave the destination directory is rejected.
- `fractionCompleted` returns a value between zero and one, or nil when no total is known.
- Apple Speech installs its assets through the system instead.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-core/model-download-coordinator.swift` | Code | line 288: ModelDownloadCoordinator runs one shared job per model and destination, resumes partial files and reports progress |
| `native/sources/transcriber-core/managed-asr-model-downloads.swift` | Code | ManagedASRModelDownloader resolves the manifest and passes the destination and the progress handlers to the coordinator |
| `native/sources/transcriber-core/hugging-face-model-manifest-resolver.swift` | Code | HuggingFaceModelManifestResolver turns a repository tree into a size-aware manifest |
| `native/sources/native-app/models-view.swift` | Code | The model card shows the progress bar, the phase label and the "Pause download" button |
| `native/tests/transcriber-tests/model-download-coordinator-tests.swift` | Test | Suite "ModelDownloadCoordinator" checks manifest totals, path confinement, readable errors, resume and cancel behavior |
| `manual-testing-playbook/transcription-models/model-downloads.md` | Playbook | Tries one Whisper download with live progress, a pause and a resume |

Origin: upstream

### Related

- [Models page](#models-page) - The screen that starts and shows a download
- [Parakeet speech backend](features--transcription-models-local-backends.md#parakeet-speech-backend) - A backend that prepares its files through this coordinator
