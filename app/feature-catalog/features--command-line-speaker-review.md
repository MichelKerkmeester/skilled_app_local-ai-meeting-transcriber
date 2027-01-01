---
title: "Skilled Transcriber app: COMMAND LINE"
description: "Feature catalog for the COMMAND LINE category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "run the older meetings speaker review"
  - "transcriber-cli speakers review run"
  - "suggest speakers for past meetings"
  - "review older meetings from the command line"
  - "list speaker review batches"
  - "transcriber-cli speakers review list"
  - "find a review batch id"
  - "older meetings reviews"
  - "show a speaker review batch"
  - "transcriber-cli speakers review show"
  - "suggestions of a review"
  - "what did the speaker review find"
  - "accept a speaker review batch"
  - "transcriber-cli speakers review accept"
  - "accept all speaker suggestions"
  - "apply a speaker review"
  - "reject a speaker review batch"
  - "transcriber-cli speakers review reject"
  - "reject all speaker suggestions"
  - "discard a speaker review"
  - "undo a speaker review batch"
  - "transcriber-cli speakers review undo"
  - "take back a speaker review"
  - "undo this review"
---

# Skilled Transcriber app: COMMAND LINE

## Run the older meetings speaker review

**Run the older meetings speaker review (transcriber-cli speakers review run)**

The speakers review run command listens again to the kept recordings of older meetings and stores name suggestions from stored voices as one review batch. It names nothing.

It is the command line form of **Review older meetings** on the People page. Every row it writes is a suggestion that `speakers review accept`, `reject` or `undo` decides later, by its batch id.

### How It Works

#### Candidates and model

`transcriber-cli speakers review run` takes `--limit`, `--allow-download` and `--dry-run`. A `--limit` under 1 fails with `invalid_input`, exit status 4 and "--limit must be 1 or more." before the database is looked at, so a missing database cannot hide a wrong call. The command reads the speaker keys of the config file, and when voice memory is off it fails with `invalid_input` and "Voice memory is off, so a review has nothing to match against." `SpeakerBackfillService.candidates` offers each completed meeting with a saved recording path, a transcript and no stored voice print, newest first, and `--limit N` keeps the newest N. `audioSeconds` sums the stored durations of only the kept meetings a real run would listen to. `SpeakerBackfillService.readable`, the check the run itself makes before it reads a meeting, leaves out a meeting whose recording is no longer on disk, whose meeting row is gone, whose start time cannot be read, whose transcript has no timed `[HH:mm:ss]` speaker line or whose times do not fit the recording, so a dry run never counts audio the run would skip.

`--dry-run` stops there: it prints the counts, says in `notes` when the speaker model is not on this Mac, loads no model, reads no audio and writes nothing. A dry run opens the database read-only and does not upgrade the schema, so against a database without the speaker tables or columns it fails with `database_error` and the fix "A dry run does not upgrade the schema. Run the command once without --dry-run, or open Skilled Transcriber, then try again." A real run needs the speaker model in the local cache, which `NativeRecordingDiarizer.modelsAreCached` checks. Without it the command fails with `not_found` and the fix "Open Skilled Transcriber once so it downloads the speaker model, or pass --allow-download to let this command download it. The download carries no meeting content." Only `--allow-download` lets the command download the model.

#### Run and interruption

The run takes a new batch id from `SpeakerBackfillService.newReviewBatchID`, which starts with `review-` so the review commands can tell a review from an audio import, and passes the service one diarizer from `NativeRecordingDiarizer.makeDiarize`, which loads the model on the first recording and keeps it for the run. The service matches with automatic naming off, so every row it stores is `suggested`. stdout holds one JSON envelope, and stderr holds one line per meeting, `speakers review: meeting <n> of <total> (id <id>)`. A store failure while the meetings are read stops the run with `database_error`, exit status 6. The service removes the rows of the batch before it gives up. The command then posts `com.skilled.transcriber.speakerNamesChanged`, so the running app reads again, whether the rows remain or were removed, because an app window may have read rows stored before the failure. It then reads the store again rather than assume the rows went. When no row is left, the message reads "The review stopped on a store failure and left no row behind: ..." with no fix. When rows remain it reads "The review stopped on a store failure and its rows could not be removed: ...", and when the store cannot tell it reads "The review stopped on a store failure and whether its rows were removed could not be checked: ...", both with the fix "Run `transcriber-cli speakers review undo <batch>`." followed by the `--db-path` and `--support-dir` the call was given.

The command starts watching for Ctrl-C before it opens the database, and from then on SIGINT stays ignored until the process exits, so a Ctrl-C never kills it halfway. A Ctrl-C that arrives before the review starts its work cancels the run before anything is written, with the note "The review was cancelled before it wrote anything." Ctrl-C during the review cancels the run task through `runUntilInterrupted`. When the service sees the cancel, it removes every row of the batch. An interrupt that lands after the service's last check is settled the same way by `settleInterruptedRun`, which removes the rows the run wrote. In each case the envelope carries `cancelled: true`, `interrupted: true` and `batchID` `null`, and the command exits 130 after it printed the envelope, so exit 130 always means nothing was kept. A run cancelled after its work began, with the note "The review was cancelled and every row it wrote was removed.", posts `com.skilled.transcriber.speakerNamesChanged` once the rows are gone, so an app window that showed a suggestion from the run reads again and stops showing it. A run cancelled before its work began posts nothing. When those rows cannot be removed, the command posts `com.skilled.transcriber.speakerNamesChanged` and fails with `database_error`, "The review was interrupted but its rows could not be removed: ...", and a fix that names `speakers review undo <batch>` with the same `--db-path` and `--support-dir`. Once the review itself has finished, a Ctrl-C changes nothing, so the command prints the envelope with the batch and exits 0. A dry run ignores Ctrl-C too, and it writes nothing either way.

When the run stored its suggestions but a later read fails, the command still tells the running app, and fails with `database_error`, "The review stored its suggestions but could not read them back: ...", and a fix that names `transcriber-cli speakers review show <batch>` to see them and `transcriber-cli speakers review undo <batch>` to remove them, each with the same `--db-path` and `--support-dir`. Any other store failure exits 6 with `database_error`. When the schema upgrade at the start failed, that failure is the fix of such an error, as it is for the other review commands.

#### Payload and refusals

The `SpeakerReviewRunPayload` carries `dryRun`, `batchID`, `speakerModelCached`, `candidateCount`, `selectedCount`, `audioSeconds`, `limit`, `reviewedMeetings`, `skippedMeetings`, `suggestions`, `cancelled`, `interrupted`, `notes`, `undo` and `undoNote`. A suggestion row carries `meetingID`, `meetingTitle`, `label`, `route`, `state`, `personID`, `name`, `identifierOnly`, `score` and `confidence`. `undo` is `transcriber-cli speakers review undo <batch>`, followed by the `--db-path` and `--support-dir` the call was given, so it reaches the same database. `batchID`, `undo` and `undoNote` always print, as `null` when they hold nothing. A run that stored no row, such as a dry run, a run with no meeting waiting, a cancelled run or a run that could read none of its meetings, has `batchID` and `undo` `null`, since there is nothing to undo. `undoNote` then reads "A dry run writes nothing, so there is nothing to undo." for a dry run and "The review kept no row, so there is nothing to undo." otherwise. A run that ends normally posts `com.skilled.transcriber.speakerNamesChanged` for the running app only when it stored its batch. A run cancelled after its work began and a run stopped by a store failure post it too, as described above. A refusal prints the JSON failure envelope with exit status 3, 4, 5 or 6, and its `command` reads `transcriber-cli speakers review run`.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-cli/speakers-review-command.swift` | Handler | line 716: SpeakersReviewRunCommand declares the limit, download and dry run options, emits the envelope and exits 130 after an interrupt |
| `native/sources/transcriber-cli/speakers-review-command.swift` | Shared | line 259: reviewRun checks voice memory and the model, counts the candidates and the audio, runs the batch and builds the payload |
| `native/sources/transcriber-cli/speakers-review-command.swift` | Shared | line 232: runUntilInterrupted runs the review as a task that a SIGINT cancels |
| `native/sources/transcriber-cli/speakers-review-command.swift` | Shared | line 32: SpeakerReviewRunPayload shapes the printed result |
| `native/sources/transcriber-core/speaker-backfill-service.swift` | Shared | line 134: candidates lists the completed meetings with a recording, a transcript and no stored print |
| `native/sources/transcriber-core/speaker-backfill-service.swift` | Shared | line 245: run diarizes each recording, stores suggestions under the batch and removes them on a cancel |
| `native/sources/transcriber-core/speaker-backfill-service.swift` | Shared | line 217: readable is the one check of whether the run would read a meeting, which the run and the dry run audio count share |
| `native/sources/native-app/native-recording-diarizer.swift` | Shared | line 20: NativeRecordingDiarizer exposes the model cache check and one diarizer per run |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/speaker-cli-review-tests.swift` | Automated test | `SpeakerCLIReviewTests` checks a suggestion from a stored voice with no name applied and one progress line per meeting, a dry run that never diarizes or writes, the limit, the missing model, voice memory off and an interrupt that removes every row of the run, and "a dry run counts only the audio a real run reads, leaving out a kept recording whose transcript has no timed line or whose start cannot be read" |

### Related

- Origin: fork-added (cli-speaker-assignment)
- [List speaker review batches](#list-speaker-review-batches) - Lists the review batches
- [Undo a speaker review batch](#undo-a-speaker-review-batch) - Undoes a review batch
- [Review older meetings for speaker names](features--meetings-library-speaker-names.md#review-older-meetings-for-speaker-names) - The same review on the People page

## List speaker review batches

**List speaker review batches (transcriber-cli speakers review list)**

The speakers review list command lists the review batches of the library, newest first, with their start time, meetings and counts.

An agent reads it to find the batch id that `speakers review show`, `accept`, `reject` and `undo` take. The app keeps its own review report in memory only, so this list reads each batch back from the store. The command is read-only.

### How It Works

`transcriber-cli speakers review list` takes no argument besides the global `--db-path` and `--support-dir`. `SpeakerCLI.reviewList` calls `speakerReviewBatches`, which groups the stored voice prints by batch id and keeps a batch only when its id starts with `review-` and every one of its prints is on the `mixed` route. That is what a review of a kept recording from the command line stores. An audio import also stores mixed prints under a batch id, without that prefix, so it is not mistaken for a review. A capture at the end of a live meeting stores system or microphone prints, so it never appears here either. Its cost: the older meetings review of the People page in the Skilled Transcriber app still takes a plain batch id, so this list does not show a review run in the app. A failure of the store read exits 6 with `database_error`, and when the schema upgrade at the start failed, that failure is its fix. A refusal prints the JSON failure envelope, such as exit status 5 with `database_unavailable` when no database is at the path, and its `command` reads `transcriber-cli speakers review list`.

Each `SpeakerReviewBatchRow` carries `batchID`, `startedAt`, `meetingIDs`, `voicePrints`, `suggested` and `applied`. `startedAt` is the time of the first print of the batch as an ISO 8601 string. `suggested` and `applied` count the name rows that still carry the batch id: an accepted suggestion keeps it and counts as applied, and a rejected one is gone.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-cli/speakers-review-command.swift` | Handler | line 760: SpeakersReviewListCommand declares the command and emits the rows |
| `native/sources/transcriber-cli/speakers-review-command.swift` | Shared | line 521: reviewList maps each stored batch to a `SpeakerReviewBatchRow` |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Shared | line 2382: speakerReviewBatches reads the batches of mixed route prints with their meetings and counts |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/speaker-roster-tests.swift` | Automated test | `SpeakerReviewStoreReadTests` checks that only mixed route prints form a batch, with its counts and start |
| `native/tests/transcriber-tests/speaker-cli-review-tests.swift` | Automated test | `SpeakerCLIReviewTests` checks that list and show read a review back from the store |

### Related

- Origin: fork-added (cli-speaker-assignment)
- [Run the older meetings speaker review](#run-the-older-meetings-speaker-review) - Makes a review batch
- [Show a speaker review batch](#show-a-speaker-review-batch) - Shows the suggestions of one batch

## Show a speaker review batch

**Show a speaker review batch (transcriber-cli speakers review show)**

The speakers review show command lists the name rows of one review batch with the meeting, the label, the person, the state and how sure each suggestion is.

An agent reads it before it accepts or rejects a batch, so the operator sees every proposed name first. The command is read-only.

### How It Works

`transcriber-cli speakers review show <batch>` takes a batch id from `speakers review list`. An unknown id fails with `not_found`, "No review batch has the id ...", and a fix that names `speakers review list`. Only a batch that `speakers review list` shows is found, so an id without the `review-` prefix, such as that of an audio import or of a review run in the app, fails the same way. The fix does not carry `--db-path` or `--support-dir`, so add them when the call used them. A failure of the store read exits 6 with `database_error`, and when the schema upgrade at the start failed, that failure is its fix. Every refusal prints the JSON failure envelope with its exit status, 3 for `not_found`, and its `command` reads `transcriber-cli speakers review show`. A call without a batch id exits 4 with `invalid_input` and the fix "Run `transcriber-cli spec` for valid usage.". The command reads the speaker keys of the config file for the confidence floors.

`speakerBatchAssignments` returns every name row that carries the batch id: the suggestions still waiting with `state` `suggested` and the accepted ones with `state` `applied`. A rejected suggestion is gone from the store and does not show. Each `SpeakerReviewSuggestionRow` carries `meetingID`, `meetingTitle`, `label`, `route`, `state`, `personID`, `name`, `identifierOnly`, `score` and `confidence`, which reads `high`, `medium` or `low` by the same two floors as `speakers show`. `SpeakerReviewShowPayload` adds `batchID`, `startedAt` and `meetingIDs`. A name that is only an address or a number is left out, and `identifierOnly` reads `true`.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-cli/speakers-review-command.swift` | Handler | line 773: SpeakersReviewShowCommand declares the command and its batch argument and emits the payload |
| `native/sources/transcriber-cli/speakers-review-command.swift` | Shared | line 564: reviewShow finds the batch and builds its rows with their confidence |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Shared | line 2429: speakerBatchAssignments reads the name rows of one batch |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/speaker-roster-tests.swift` | Automated test | `SpeakerReviewStoreReadTests` checks that a batch lists its rows with their state |
| `native/tests/transcriber-tests/speaker-cli-review-tests.swift` | Automated test | `SpeakerCLIReviewTests` checks that list and show read a review back from the store |

### Related

- Origin: fork-added (cli-speaker-assignment)
- [List speaker review batches](#list-speaker-review-batches) - Lists the batch ids
- [Accept a speaker review batch](#accept-a-speaker-review-batch) - Accepts the waiting suggestions of a batch
- [Reject a speaker review batch](#reject-a-speaker-review-batch) - Rejects the waiting suggestions of a batch

## Accept a speaker review batch

**Accept a speaker review batch (transcriber-cli speakers review accept)**

The speakers review accept command accepts every suggestion of one review batch that nobody decided yet, one by one, as Accept all on the review sheet of the app does.

The speakers review accept command accepts every suggestion of one review batch that nobody decided yet, one by one, as **Accept all** on the review sheet of the app does.

An agent uses it after the operator read `speakers review show` and said yes to the whole batch. One label at a time takes `speakers accept` instead.

### How It Works

`transcriber-cli speakers review accept <batch>` takes a batch id from `speakers review list` and may take `--dry-run`. An unknown id fails with `not_found`. `SpeakerCLI.reviewDecide` reads the rows of the batch and takes each one in state `suggested`. For each it calls `SpeakerAssignmentService.accept` with the meeting, the route, the label and the person, so the label holds a locked user name that keeps the batch id and its print teaches. The accept checks inside its own transaction that the suggestion is still there, so a suggestion that was rejected or otherwise changed after the batch was read is kept as it is and named with the result `skipped: the suggestion changed`. Just before each decision the command reads the name the label holds, with its source and lock, and carries it into the write, so a label that another writer named in between, or whose voice name of the same person was confirmed by hand in between, is left alone and named with the result `skipped: the label was named meanwhile`. When the person already holds the label, nothing is written and the item reads `skipped: already named`.

The `SpeakerReviewDecisionPayload` carries `action`, `batchID`, `dryRun`, `changed`, `items`, `undo` and `undoNote`. Each item carries `meetingID`, `label`, `personID`, `name` and `result`, which reads `accepted`, `would accept` in a dry run or one of the skip results. `changed` counts the accepted items, and in a dry run the items it would take. A skipped item is not counted. `undo` is `transcriber-cli speakers review undo <batch>`, followed by the `--db-path` and `--support-dir` the call was given, which removes the whole batch with the names it applied rather than bringing the suggestions back. `undo` and `undoNote` always print, as `null` when they hold nothing. `undo` is printed only when the accept changed something. A dry run has `undo` `null` and the `undoNote` "A dry run writes nothing, so there is nothing to undo.", and a run that changed nothing, such as one where every item was skipped, has `undo` `null` and "Nothing changed, so there is nothing to undo."

Each accept is its own store transaction, and the command posts `com.skilled.transcriber.speakerNamesChanged` once when it changed anything, also when a later row fails and ends the command. A store failure after at least one accept fails with `database_error`, "<n> suggestion(s) was/were accepted before a store failure stopped the rest: ...", and a fix that names `transcriber-cli speakers review show <batch>` to see what is left and `transcriber-cli speakers review undo <batch>` to remove the whole review, each with the same `--db-path` and `--support-dir`. Any other store failure exits 6 with `database_error`, and when the schema upgrade at the start failed, that failure is its fix. With `--dry-run` the command opens the database read-only, does not upgrade the schema and writes and posts nothing. Against a database without the speaker tables or columns a dry run fails with `database_error` and the fix "A dry run does not upgrade the schema. Run the command once without --dry-run, or open Skilled Transcriber, then try again." A refusal prints the JSON failure envelope with exit status 3, 4, 5 or 6, and its `command` reads `transcriber-cli speakers review accept`.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-cli/speakers-review-command.swift` | Handler | line 787: SpeakersReviewAcceptCommand declares the command, its batch argument and the dry run flag |
| `native/sources/transcriber-cli/speakers-review-command.swift` | Shared | line 578: reviewDecide accepts each undecided suggestion of the batch and reports each result |
| `native/sources/transcriber-core/speaker-assignment-service.swift` | Shared | line 60: accept confirms one suggested person and keeps its batch |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Shared | line 2429: speakerBatchAssignments reads the rows of the batch |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/speaker-cli-review-tests.swift` | Automated test | `SpeakerCLIReviewTests` checks that accepting a review applies each suggestion, that a dry run changes nothing and that the batch id stays on the accepted rows |

### Related

- Origin: fork-added (cli-speaker-assignment)
- [Show a speaker review batch](#show-a-speaker-review-batch) - Shows the suggestions before a decision
- [Undo a speaker review batch](#undo-a-speaker-review-batch) - Undoes the batch with its accepted names
- [Accept a speaker suggestion](features--command-line-speaker-suggestions.md#accept-a-speaker-suggestion) - Accepts the suggestion of one label

## Reject a speaker review batch

**Reject a speaker review batch (transcriber-cli speakers review reject)**

The speakers review reject command rejects every suggestion of one review batch that nobody decided yet, so the matcher stops proposing those people on those labels.

An agent uses it when the operator says no to a whole batch. One label at a time takes `speakers reject` instead, and taking the whole batch back takes `speakers review undo`.

### How It Works

`transcriber-cli speakers review reject <batch>` takes a batch id from `speakers review list` and may take `--dry-run`. An unknown id fails with `not_found`. `SpeakerCLI.reviewDecide` reads the rows of the batch and takes each one in state `suggested`. For each it calls `SpeakerAssignmentService.reject`, which records a rejection with its time on that label and removes the suggestion. The reject checks inside its own transaction that the suggestion is still there, so a suggestion that the app accepted or rejected after the batch was read is kept as it is, not counted, and named with the result `skipped: the suggestion changed`. Just before each decision the command reads the name the label holds, with its source and lock, and carries it into the write, so a label that another writer named in between, or whose voice name of the same person was confirmed by hand in between, is left alone and named with the result `skipped: the label was named meanwhile`.

The `SpeakerReviewDecisionPayload` carries `action`, `batchID`, `dryRun`, `changed`, `items`, `undo` and `undoNote`. Each item carries `meetingID`, `label`, `personID`, `name` and `result`, which reads `rejected`, `would reject` in a dry run or one of the skip results. `changed` counts the rejected items, and in a dry run the items it would take. `undo` is `transcriber-cli speakers review undo <batch>`, followed by the `--db-path` and `--support-dir` the call was given. That undo removes the rejections made on the labels of the batch since it began, and also the rest of the batch, including any names accepted from it. `undo` and `undoNote` always print, as `null` when they hold nothing. `undo` is printed only when the reject changed something. A dry run has `undo` `null` and the `undoNote` "A dry run writes nothing, so there is nothing to undo.", and a run that changed nothing has `undo` `null` and "Nothing changed, so there is nothing to undo."

Each rejection is its own store transaction, and the command posts `com.skilled.transcriber.speakerNamesChanged` once when it changed anything, also when a later row fails and ends the command. A store failure after at least one rejection fails with `database_error`, "<n> suggestion(s) was/were rejected before a store failure stopped the rest: ...", and a fix that names `transcriber-cli speakers review show <batch>` and `transcriber-cli speakers review undo <batch>`, each with the same `--db-path` and `--support-dir`. Any other store failure exits 6 with `database_error`, and when the schema upgrade at the start failed, that failure is its fix. With `--dry-run` the command opens the database read-only, does not upgrade the schema and writes and posts nothing. Against a database without the speaker tables or columns a dry run fails with `database_error` and the fix that says a dry run does not upgrade the schema. A refusal prints the JSON failure envelope with exit status 3, 4, 5 or 6, and its `command` reads `transcriber-cli speakers review reject`.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-cli/speakers-review-command.swift` | Handler | line 805: SpeakersReviewRejectCommand declares the command, its batch argument and the dry run flag |
| `native/sources/transcriber-cli/speakers-review-command.swift` | Shared | line 578: reviewDecide rejects each undecided suggestion of the batch and reports each result |
| `native/sources/transcriber-core/speaker-assignment-service.swift` | Shared | line 95: reject records one rejection |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Shared | line 761: rejectSpeaker records the rejection with its time and removes the suggestion in one transaction |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/speaker-cli-review-tests.swift` | Automated test | `SpeakerCLIReviewTests` checks that rejecting a review records a rejection, so the person is not proposed again |

### Related

- Origin: fork-added (cli-speaker-assignment)
- [Show a speaker review batch](#show-a-speaker-review-batch) - Shows the suggestions before a decision
- [Undo a speaker review batch](#undo-a-speaker-review-batch) - Undoes the batch with its rejections
- [Reject a speaker suggestion](features--command-line-speaker-suggestions.md#reject-a-speaker-suggestion) - Rejects the suggestion of one label

## Undo a speaker review batch

**Undo a speaker review batch (transcriber-cli speakers review undo)**

The speakers review undo command removes one review batch: its voice prints, the names it suggested or applied and the rejections made on its labels since it began.

It does what **Undo this review** does on the review sheet of the app, from a batch id read back from the store. This undo has no undo of its own.

### How It Works

`transcriber-cli speakers review undo <batch>` takes a batch id from `speakers review list` and may take `--dry-run`. An unknown id fails with `not_found`, and so does an id that `speakers review list` does not show, such as that of an audio import or of a review run in the app, whose ids lack the `review-` prefix. `SpeakerCLI.reviewUndo` collects, for each meeting of the batch, the labels that hold a print of the batch, and the rejection records on those labels made at or after the batch's first print time.

A rejection row carries no batch id, so that time rule stands in for the list the app keeps in memory. Its cost: a rejection the operator made later, in the app or with `speakers reject`, on one of those labels is removed too. That only lets the matcher propose that person on that label again, and no name is written.

`deleteSpeakerRows` then removes, in one transaction, the prints of the batch, every name row that carries its batch id, which includes the names accepted from it, and the collected rejections. The meetings of the batch then hold no print of it and are offered to the next review again. The command posts `com.skilled.transcriber.speakerNamesChanged` for the running app. The `SpeakerReviewUndoPayload` carries `batchID` and `dryRun`. It carries the integer counts `removedVoicePrints` and `removedAssignments`. Its `removedRejections` rows carry `meetingID`, `label`, `personID` and `name`. A `name` that is only an address or a number is left out. With `--dry-run` it opens the database read-only, does not upgrade the schema, prints what it would remove and writes and posts nothing. Against a database without the speaker tables or columns a dry run fails with `database_error` and the fix that says a dry run does not upgrade the schema. A store failure exits 6 with `database_error`, and when the schema upgrade at the start failed, that failure is its fix. A refusal prints the JSON failure envelope with exit status 3, 4, 5 or 6, and its `command` reads `transcriber-cli speakers review undo`.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-cli/speakers-review-command.swift` | Handler | line 823: SpeakersReviewUndoCommand declares the command, its batch argument and the dry run flag |
| `native/sources/transcriber-cli/speakers-review-command.swift` | Shared | line 675: reviewUndo collects the batch's labels and the rejections the time rule covers and removes them |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Shared | line 2445: speakerRejectionRecords reads the rejections of a meeting with the time each was made |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Shared | line 1624: deleteSpeakerRows removes the batch rows and the given rejections in one transaction |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/speaker-cli-review-tests.swift` | Automated test | `SpeakerCLIReviewTests` checks that undo removes the batch, the names it applied and the rejections made since it began, and keeps older rejections |
| `native/tests/transcriber-tests/speaker-roster-tests.swift` | Automated test | `SpeakerReviewStoreReadTests` checks that rejection records carry the time they were made |

### Related

- Origin: fork-added (cli-speaker-assignment)
- [Run the older meetings speaker review](#run-the-older-meetings-speaker-review) - Makes a review batch
- [List speaker review batches](#list-speaker-review-batches) - Lists the batch ids
- [Review older meetings for speaker names](features--meetings-library-speaker-names.md#review-older-meetings-for-speaker-names) - The undo on the review sheet of the app
