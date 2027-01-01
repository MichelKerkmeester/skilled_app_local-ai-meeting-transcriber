---
title: "Skilled Transcriber app: Command line, speakers"
description: "Feature catalog for the command line category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "list people for speaker naming"
  - "transcriber-cli speakers people"
  - "find a person id"
  - "people with voice samples"
  - "show the speakers of a meeting"
  - "transcriber-cli speakers show"
  - "speaker labels of a meeting"
  - "speaker suggestions with confidence"
  - "name a speaker label"
  - "transcriber-cli speakers assign"
  - "assign a person to a speaker"
  - "name a speaker from the command line"
  - "rename a speaker label"
  - "transcriber-cli speakers rename"
  - "change the person on a speaker"
  - "wrong speaker name"
---

# Skilled Transcriber app: Command line, speakers

[All features](feature-catalog.md) · [List people for speaker naming](#list-people-for-speaker-naming) · [Show the speakers of a meeting](#show-the-speakers-of-a-meeting) · [Name a speaker label](#name-a-speaker-label) · [Rename a speaker label](#rename-a-speaker-label)

---

## List people for speaker naming

Use this before a speaker write to find the person id that `--person` takes. The command is read-only and writes nothing.

**Example:** `transcriber-cli speakers people --query "Ada"`

### How it works

#### The list

- The command lists the people of the meeting library with their person id, their display name and the count of their confirmed voice samples.
- An agent runs it before a speaker write to find the id that `speakers assign`, `rename`, `accept` and `reject` take with `--person`.
- `transcriber-cli speakers people` takes `--query` and `--limit`. `--limit` defaults to 50.
- `--query` keeps people whose name or email holds a word that starts with the given letters, and a query with no letter or digit returns no row.
- The command calls `ensureDatabaseAvailable` and then `searchMeetingPeople`, which returns the people who take part in at least one meeting that is not deleted, sorted by name without regard to case.
- `peopleWithVoices` supplies the count of confirmed voice samples per person, and a person with none prints 0.
- The global `--db-path` or `--support-dir` option selects the database.

#### Each row

- Each `SpeakerPersonRow` carries `personID`, `displayName`, `identifierOnly` and `voiceSamples`.
- When the stored name of a person is only an address or a phone number, `displayName` is left out and `identifierOnly` is `true`, so the row never prints the address or the number, and the id still selects that person.
- A row carries no address field, no voice print and no vector.

### Limits

- `SpeakerCLI.people` refuses a `--limit` outside 1 to 100 with `invalid_input` and "--limit must be between 1 and 100."
- A failure of the store read exits 6 with `database_error`.
- Every refusal prints the JSON failure envelope on stdout with `ok` `false`: the `--limit` refusal exits 4, no database at the path exits 5 with `database_unavailable`, and a call the parser refuses exits 4 with `invalid_input` and the fix "Run `transcriber-cli spec` for valid usage."
- The envelope's `command` reads `transcriber-cli speakers people`, and the message never repeats a `--query` value or an address.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-cli/speakers-command.swift` | Code | line 994: SpeakersPeopleCommand declares the command with its query and limit options and emits the rows |
| `native/sources/transcriber-cli/speakers-command.swift` | Code | line 86: people checks the limit, reads the people and their sample counts and builds each `SpeakerPersonRow` |
| `native/sources/transcriber-core/dictation-store.swift` | Code | line 2050: searchMeetingPeople reads the people who take part in a meeting that is not deleted |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Code | line 1178: peopleWithVoices counts the confirmed voice samples of each person |
| `native/tests/transcriber-tests/speaker-cli-read-tests.swift` | Test | `SpeakerCLIReadTests` checks the sample count, that a person named by an address prints no name and no `@`, the query filter and the refused limits 0 and 101 |
| `manual-testing-playbook/command-line/speakers-people.md` | Playbook | Tries the people list, a narrowing query and a refused limit |

Origin: fork-added (cli-speaker-assignment)

### Related

- [Show the speakers of a meeting](#show-the-speakers-of-a-meeting) - Shows the speaker labels of one meeting
- [Name a speaker label](#name-a-speaker-label) - Names a speaker label with a person from this list
- [People page](features--meetings-library-people-page.md#people-page) - The People page of the app

---

## Show the speakers of a meeting

Use this to read the labels of one meeting before you name, clear, accept or reject a label, and again after a write to check the result. The command is read-only and writes nothing.

**Example:** `transcriber-cli speakers show <id>`

### How it works

#### Meeting and roster

- `transcriber-cli speakers show <meeting-id>` takes one meeting ID.
- The command reads the speaker keys of the config file in the support directory through `SpeakerIdentitySettings.load`, and a missing file or key keeps the app's default for that value. No other key of the file is read.
- `SpeakerRoster.build` lists a label when the transcript shows it or a stored voice print or name carries it, and leaves out the reserved labels that stand for a channel or a group.
- The labels sort in natural order, so `Speaker 2` comes before `Speaker 10`.
- The route of a label is the route of its applied name, else of a print or a suggestion, else `microphone` for a `Local speaker` label and `system` for any other.

#### Rows and confidence

- Each `SpeakerLabelRow` carries `label`, `route`, `lineCount`, the applied `personID` and `name`, `nameIsIdentifier`, `source` (`user` or `voice`), `locked`, `hasVoiceprint`, `voiceSampleConfirmed`, `suggestions` and `rejected`.
- A suggestion carries `personID`, `name`, `identifierOnly`, `score`, `confidence` and `batchID`, and a rejected person carries `personID`, `name` and `identifierOnly`.
- `SpeakerShowPayload` adds the `meetingID` and the `title`.
- `SpeakerRoster.confidence` reads `high` at or above the automatic floor, `medium` at or above the suggest floor and `low` below it. The floors are the config keys `speaker_auto_name_similarity` and `speaker_suggest_similarity`.
- A name that is only an address or a number is left out of the JSON, and so is any other field with no value. The output holds no vector, no voice print, no address and no audio path.

### Limits

- An unknown ID fails with `not_found` and "No meeting exists with id ...", and the fix names `transcriber-cli meetings list`.
- A failure of the store read exits 6 with `database_error`.
- Every refusal prints the JSON failure envelope on stdout with `ok` `false`: an unknown ID exits 3, no database at the path exits 5 with `database_unavailable`, and a call the parser refuses, such as one without a meeting ID, exits 4 with `invalid_input` and the fix "Run `transcriber-cli spec` for valid usage."
- The envelope's `command` reads `transcriber-cli speakers show` and never repeats the arguments, and `meta.dbPath` is the database path the call resolved.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-cli/speakers-command.swift` | Code | line 1012: SpeakersShowCommand declares the command and its meeting ID argument and emits the payload |
| `native/sources/transcriber-cli/speakers-command.swift` | Code | line 35: SpeakerLabelRow maps one roster label to the printed fields |
| `native/sources/transcriber-core/speaker-roster.swift` | Code | line 55: build lists the labels of the meeting with their names, suggestions and rejections |
| `native/sources/transcriber-core/speaker-roster.swift` | Code | line 122: confidence turns a score into `high`, `medium` or `low` by the two floors |
| `native/sources/transcriber-core/speaker-identity-settings.swift` | Code | line 28: load reads only the named speaker keys of the config file |
| `native/tests/transcriber-tests/speaker-roster-tests.swift` | Test | `SpeakerRosterTests` checks the labels and line counts, the reserved labels left out, an applied name with its source and lock, the confidence at and around each floor and a rejected person |
| `native/tests/transcriber-tests/speaker-cli-read-tests.swift` | Test | `SpeakerCLIReadTests` checks the floors read from the config file, that no vector, address or audio path is printed, and the missing meeting and the missing database |
| `manual-testing-playbook/command-line/speakers-show.md` | Playbook | Tries the labels of one meeting with their line counts and a refused unknown meeting |

Origin: fork-added (cli-speaker-assignment)

### Related

- [List people for speaker naming](#list-people-for-speaker-naming) - Lists the people a label can take
- [Name a speaker label](#name-a-speaker-label) - Names a label that has no name yet
- [Speaker name suggestions](features--meetings-library-speaker-names.md#speaker-name-suggestions) - The suggestions as the app shows them

---

## Name a speaker label

Use this to put a person on a `Speaker N` or `Local speaker N` label of a past meeting. The saved transcript keeps its labels and the name applies at read time, so every surface that resolves names shows it.

**Example:** `transcriber-cli speakers assign <id> --label "Speaker 1" --person "Captain Teasel"`

### How it works

#### Assignment and person lookup

- The command names a speaker label of one meeting that has no name yet, locks it and makes its voice teaching evidence, as the label menu of the app does. With `--create` it first adds a person for a name nobody has.
- The caller passes the meeting ID, `--label` and `--person`, and may pass `--create`, `--route` and `--dry-run`.
- `SpeakerCLI.runWrite` checks the database and parses `--route`, which takes `system`, `microphone` or `mixed` and defaults to the route the label already has.
- `resolvePerson` takes a person id first and otherwise one exact display name compared without case or accents.

#### The create order

- With `--create`, `resolvePersonOrNew` reads `--person` in this order.
1. An exact person id uses that person.
2. A value with the shape of a person id that names nobody, such as an id a printed undo deleted, fails with `not_found`, exit status 3, `No person is called "<value>".` (or "No person has that name or address." when the value also holds an address, which is then not printed back) and the fix "--create takes a name, never a person id. Run `transcriber-cli speakers people` to find the id.", with the call's `--db-path` and `--support-dir` after `people`, so an id is never made into a display name.
3. A value that is an address or a phone number fails with `invalid_input`, exit status 4, "--create takes a name, never an address or a phone number." and a fix that names `speakers people`, and the value is never printed back.
4. A value nobody has that is a numbered speaker label, such as `Speaker 2` or `Local speaker 3`, or a reserved label (`You`, `Others`, `Local speaker`, `Multiple speakers` or `Unknown speaker`), matched exactly after trimming, case included, fails with `invalid_input`, exit status 4.
5. The message reads `--create takes a person's name, never a speaker label such as "<value>".` and the fix reads ``Pass the person's real name, or an id from `transcriber-cli speakers people`.``, with the call's `--db-path` and `--support-dir` after `people`. The refusal comes before anything is written, so a transcript never shows another speaker's lines under a person named after a label. A person who already has such a name is still found by it and used.
6. One person with that name, compared without case or accents, uses that person and nothing is created, and two or more fail with the same `invalid_input` and their ids as without `--create`.
7. Only a name nobody has makes a new person, with the trimmed name.
- The write then goes through `DictationStore.confirmSpeakerAsNewPerson`, which in one transaction adds the person to the meeting's people as a manual participant, the rows the app's **Add person** makes for a typed name, and names the label after them as below.
- When the name write fails, for example because the label changed meanwhile, the person and the participant are taken back with it and nothing is written.
- Inside the same transaction, before it makes the person, `confirmSpeakerAsNewPerson` checks the name again against every person's display name, compared without case or accents.

#### What the app sees

- Adding the person to the meeting's people, and taking them out again with the printed undo below, writes the same participant rows the app's own **Add person** and remove write.
- Those rows fire the app's chat triggers: a chat whose title was made automatically from an answer that cites the meeting has its title reset to "New chat", and a chat whose rolling summary draws on the meeting loses that summary.
- The app's **Add person** has the same effect, and the printed undo does not bring the title or the summary back.
- The running app learns of the write only through the speaker names notice below.
- An open meeting's list of people listens for another notice, so it may show the new person only after the meeting is opened again.

#### The write and its payload

- Any other assign goes through `SpeakerAssignmentService.assign` to `confirmSpeaker`, and a create runs the same name write.
- One transaction writes a locked user name, marks the label's voice print on that route as confirmed so it teaches, removes a name the label holds on another route and removes an earlier rejection of that person on the label.
- The store waits up to 5 seconds for a lock another connection holds, so the write is safe while Skilled Transcriber runs.
- After the write `SpeakerNameChanges.postAcrossProcesses` posts `com.skilled.transcriber.speakerNamesChanged`, and the running app relays it so an open meeting view and the People page read again.
- The `SpeakerWritePayload` carries `action`, `meetingID`, `label`, `route`, `dryRun`, `changed`, `before`, `after`, `undo`, `undoNote`, `createdPerson` and `removedPerson`.
- `createdPerson` holds the `personID` and `name` of the person `--create` makes, with `personID` `null` in a dry run, and is `null` when the write makes nobody. `removedPerson` is always `null` for an assign, which takes no `--remove-person`.
- `before` and `after` each hold `personID`, `name`, `state` (`applied` or `suggested`), `locked` and `source`, and `after` is read back from the store.
- A field of `before` or `after` with no value, such as the `state` of a label with no name, is left out of the JSON, while `undo`, `undoNote`, `createdPerson` and `removedPerson` always print, as `null` when they hold nothing.
- The write carries the name the command read on the label, with its source and lock, and the store compares all three inside the transaction.
- When the write landed but the label cannot be read back, the command still reports success: `after` shows the predicted label and `meta.warnings` holds "The write was made, but the label could not be read back, so after shows the predicted label." with a pointer to `speakers show`.

#### The printed undo

- `undo` is printed only when running it puts the label back exactly: its person, state, lock, source, suggestions, rejections and confirmed voice samples.
- For an assign that is `transcriber-cli speakers clear <id> --label '<label>'`, followed by the `--db-path` and `--support-dir` the call was given, so it reaches the same database.
- It is printed only on a label that held nothing the assign removes or changes: no suggestion, no rejection of that person, no voice sample tied to a person or confirmed, and the person was not among the names the meeting could not place, counting the entries the meeting's list hides.
- Otherwise `undo` is `null` and `undoNote` says in one sentence what no command restores, such as:

```
No command restores a suggestion; run `transcriber-cli speakers review run` again to propose names.
```

- After an assign that created a person, `undo` is `transcriber-cli speakers clear <id> --label '<label>' --remove-person '<new person id>'`, followed by the same `--db-path` and `--support-dir`, so running it clears the label and deletes the person it made when nothing else uses them.
- When something else uses them by then, such as another label the operator named after them, the clear still goes ahead and keeps the person, as [Clear a speaker name](features--command-line-speaker-suggestions.md#clear-a-speaker-name) describes. It is printed under the same rule.
- When the label part has no exact undo, `undo` is `null` and `undoNote` adds "The person this write creates is kept, because no command takes the rest of the write back."
- A dry run of a create prints `undo` `null`, because the person has no id yet, and an `undoNote` that says the real run prints an undo that also removes that person.

#### Dry run

- With `--dry-run` the command opens the database read-only, prints `before`, the predicted `after`, `undo` and `undoNote`, and writes and posts nothing, the person a `--create` would make included. The predicted `after` of a create holds the typed name and no `personID`.

### Limits

- `SpeakerCLI.write` refuses an unknown meeting with `not_found`, a label that is not a numbered speaker label with `invalid_input` and "... is not a speaker label that can carry a person.", and a label the meeting does not have with `not_found` and a fix that lists the labels it has.
- No match in `resolvePerson` fails with `not_found`, `No person is called "<name>".`, and a fix that names `speakers people --query` with the query quoted as one shell word and the `--db-path` and `--support-dir` the call was given, and adds "or pass --create to add a person with this name" unless the value has the shape of a person id (it starts with `person:`, `manual:`, `contact:`, `calendar:` or `email:`).
- Two people with that name fail with `invalid_input` and their ids.
- When `--person` is an address or a number, neither the message nor the fix repeats it: no match reads "No person has that name or address." with a fix that names `speakers people`.
- A label that already holds a name fails with `invalid_input`, "... is already named (person ...).", and a fix that names `speakers rename` or `speakers clear`.
- `--create` does not loosen the label checks: a named label is still refused.
- A person of that name the app added after the command read the people makes the write fail with `invalid_input`, exit status 4, "A person with that name was added while the command ran, so nothing was written." and the fix "Run the command again: with --create it then names the label after that person.", so no second person is made, and the message does not repeat the name.
- A name another writer put on the label after the read, or a voice name of the same person confirmed by hand meanwhile, fails the write with `invalid_input` and "The name on ... changed while the command ran, so nothing was written."
- A dry run does not upgrade the schema, so against an older schema, where a table or a column is missing, it fails with `database_error`, exit status 6, and the fix "A dry run does not upgrade the schema. Run the command once without --dry-run, or open Skilled Transcriber, then try again."
- Any other store failure, such as a busy store or a file that is not a database, also exits 6 with `database_error` and without that fix.
- Every refusal prints the JSON failure envelope on stdout with `ok` `false` and exits with the status of its code: 3 for `not_found`, 4 for `invalid_input`, 5 for `database_unavailable` when no database is at the path and 6 for `database_error`.
- The envelope's `command` names only the subcommand, `transcriber-cli speakers assign`, and never repeats the arguments.
- A call the parser refuses, such as one without `--label`, is `invalid_input` with exit status 4 and the fix "Run `transcriber-cli spec` for valid usage.", and its message never repeats a `--person` value or an address.
- An assign takes no `--remove-person`, so the parser refuses it. `--help` prints the usage text as before.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-cli/speakers-command.swift` | Code | line 1097: SpeakersAssignCommand declares the command, its label, person and route options and the dry run flag |
| `native/sources/transcriber-cli/speakers-command.swift` | Code | line 399: write checks the meeting, the label and the person, predicts or writes the change and builds the payload |
| `native/sources/transcriber-cli/speakers-command.swift` | Code | line 839: resolvePerson turns a person id or an exact name into one id |
| `native/sources/transcriber-core/speaker-assignment-service.swift` | Code | line 32: assign refuses a reserved label and confirms the person |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Code | line 887: confirmSpeaker writes the locked name, confirms the print and drops the rejection in one transaction |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Code | line 161: postAcrossProcesses posts the notice the running app relays |
| `native/sources/native-app/speaker-name-change-relay.swift` | Code | line 11: SpeakerNameChangeRelay turns the notice from the command line into the in-process name change |
| `native/tests/transcriber-tests/speaker-cli-write-tests.swift` | Test | `SpeakerCLIWriteTests` checks the lock, the teaching print and the one notice of an assign, the refusal of a named label, the dry run against the real run, the person lookup, the refused labels and the printed undo, and "--create refuses a speaker label or a reserved label nobody has as a name, writes nothing, and still makes a person from a name" |
| `native/tests/transcriber-tests/speaker-cross-process-tests.swift` | Test | `SpeakerCrossProcessTests` checks that the relay passes the notice on and that a write waits for a lock another connection holds and then lands |
| `manual-testing-playbook/command-line/speakers-assign.md` | Playbook | Tries a dry run, the write, the printed undo and a create that adds a person |

Origin: fork-added (cli-speaker-assignment)

### Related

- [Rename a speaker label](#rename-a-speaker-label) - Changes the person on a named label
- [Clear a speaker name](features--command-line-speaker-suggestions.md#clear-a-speaker-name) - Removes the name, the undo of this command
- [Name a speaker](features--meetings-library-speaker-names.md#name-a-speaker) - Naming a speaker in the app

---

## Rename a speaker label

Use this when a label carries the wrong person. A label with no name takes `speakers assign` instead, so a rename never names a label by accident.

**Example:** `transcriber-cli speakers rename <id> --label "Speaker 1" --person "Doctor Bramble"`

### How it works

#### Rename and person selection

- The command moves a speaker label of one meeting that already holds a name to another person, with the same lock and teaching rules as a first name. `--create` adds a person for a name nobody has, and `--remove-person` deletes the person the label leaves when nothing else uses them.
- The caller passes the meeting ID, `--label` and `--person`, and may pass `--create`, `--remove-person`, `--route` and `--dry-run`.
- The checks are those of `speakers assign`: the meeting, a numbered speaker label the meeting has, a `--route` of `system`, `microphone` or `mixed`, and a person found by id or by one exact name, whose `not_found` fix also offers `--create` unless the value has the shape of a person id.
- `--create` works as `speakers assign` describes: an id or the one person with that name is used, an id-shaped value that names nobody is `not_found`, an address or a phone number is refused without being printed back, and a numbered speaker label or a reserved label nobody has is refused with `invalid_input`, exit status 4.
- The refusal message reads `--create takes a person's name, never a speaker label such as "<value>".` This check runs before anything is written. Only a name nobody has makes a new person, added to the meeting's people and named on the label in one transaction through `DictationStore.confirmSpeakerAsNewPerson`.
- An open meeting's list of people may show the new person only after the meeting is opened again.
- The create and its undo touch the meeting's people, which fires the app's chat triggers, as `speakers assign` describes.

#### Removal

- `--remove-person <person-id>` takes the id of the person the label has now.
- In the same transaction, after the rename, the store removes that person from the meeting's people, every row of theirs in this meeting, and deletes them, but only when nothing else refers to them: no participant row in another meeting, no calendar attendee row in this one, no address, no contact or calendar identifier, no name or suggestion on another label or route, no voice print, rejection or unplaced name and no people merge.
- A person who came from a contact or a calendar is never deleted.
- The check is the one `speakers remove-person` makes, with the rows of this meeting's people that are not a calendar attendee's left out, and what it does here is unchanged.
- When anything still uses the person, the rename goes ahead all the same and the person is kept, with their place in the meeting's people: `removedPerson` is `null`, `changed` is `true`, and `meta.warnings` holds "Person <id> was kept, because something else still uses them: another meeting, another label or route of this meeting, a voice print, a rejection, an unplaced name, an address or contact link, or a people merge. The label was changed all the same, and the person keeps their place in this meeting's people."
- A name the app changed on the label meanwhile still fails the write as below, and the person is not touched.
- This option is how the printed undo of a `rename --create` takes the created person back.

#### The write and its payload

- When the label already holds that person, `changed` is `false`, nothing is written, `after` equals `before`, `undo` and `undoNote` are `null`, and `route` is the route the name is on, whatever `--route` asked for.
- Otherwise `SpeakerAssignmentService.assign` calls `confirmSpeaker` in one transaction, and a create or a `--remove-person` goes to the store directly so the person change shares that transaction: the label gets the new person as a locked user name, its voice print on that route is confirmed for that person and an earlier rejection of that person on the label goes.
- When the write landed but the label cannot be read back, the command still reports success, with the predicted `after` and a warning in `meta.warnings` that points at `speakers show`.
- The store waits up to 5 seconds for a lock another connection holds.
- After the write the command posts `com.skilled.transcriber.speakerNamesChanged`, which the running app relays to its open views.
- The payload carries `action`, `meetingID`, `label`, `route`, `dryRun`, `changed`, `before`, `after`, `undo`, `undoNote`, `createdPerson` and `removedPerson`, and the last four print as `null` when they hold nothing.
- `createdPerson` holds the `personID`, `null` in a dry run, and the `name` of the person `--create` makes.
- `removedPerson` holds the `personID` and the `name` of the person `--remove-person` deletes, or would delete in a dry run, with `name` `null` when the stored name is an address or a number, and is `null` when the real run kept the person.
- `before` holds the person the label had.

#### The printed undo

- `undo` is printed only when running it puts the label back exactly, which holds for a name set by hand, locked, outside any review and alone on its label, renamed on its own route.
- It is then `transcriber-cli speakers rename <id> --label '<label>' --person '<previous id>' --route <route>`, followed by the `--db-path` and `--support-dir` the call was given.
- A voice (automatic) name, a name accepted from a review, a label with rows on another route, a move to another route, a rejection or unplaced name of the new person that the rename removes, a rejection of the first person on that route or an unplaced-name entry of the first person, which the undo would remove, or a voice sample not confirmed for the first person, each leaves `undo` `null` with an `undoNote` that says what no command restores.
- The unplaced names count the entries the meeting's list hides.
- After a rename that created a person, the printed `undo` is the rename back with `--remove-person '<new person id>'` added before the `--db-path` and `--support-dir`, so it also deletes the person.
- When the label part has no exact undo, `undoNote` adds "The person this write creates is kept, because no command takes the rest of the write back.", and a dry run of a create prints `undo` `null` with an `undoNote` that says the real run prints one.
- A rename that removed a person prints `undo` `null` and an `undoNote` that says no command brings back a removed person.
- When the label change itself has no exact undo, its own note comes first, followed by one space and the removed-person note, so the note still names what the rename loses on the label, such as:

```
No command restores the voice samples of this label to how they were. No command brings back a removed person; `--create` makes a new person with another id.
```

- A rename that kept the person prints the undo the same rename would print without `--remove-person`, under the same exactness rules, so `null` with its usual `undoNote` when it would not be exact.
- A dry run with `--remove-person` prints `undo` `null` and the same `undoNote` as the real run that removes the person.

#### Dry run

- With `--dry-run` the command opens the database read-only, prints `before`, the predicted `after`, `undo` and `undoNote`, and writes and posts nothing, a created or removed person included.
- A dry run with `--remove-person` does not check whether anything else uses the person, and `meta.warnings` says so and that the real run removes them only when nothing else does, and otherwise keeps them, still changes the label and prints the undo of that label change.

### Limits

- A label with no name fails with `invalid_input`, "... has no name to rename.", and a fix that names `speakers assign`.
- The create transaction checks the name again, so a person of the same name the app adds between the read and the write makes the write fail with `invalid_input` and "A person with that name was added while the command ran, so nothing was written.", and nothing is written.
- The write carries the name the command read, with its source and lock, so a name another writer put on the label after the read, or the same person's voice name confirmed by hand meanwhile, fails the write with `invalid_input`, and nothing is written.
- An id other than the label's person fails with `invalid_input` and "--remove-person must be the id of the person <label> is named after.", with a fix that names `speakers show`, and the value is never printed back.
- With `--create` it fails with "--remove-person cannot be combined with --create." and the fix "Make the two writes one after the other.", a check made after the id check.
- A rename to the person the label already has fails with "--remove-person cannot name the person the label keeps."
- A store failure exits 6 with `database_error`.
- A dry run against an older schema, where a table or a column is missing, fails the same way with a fix that says a dry run does not upgrade the schema, and a busy store or a broken file gets no such fix.
- A refusal prints the JSON failure envelope with exit status 3, 4, 5 or 6, as `speakers assign` describes, and its `command` reads `transcriber-cli speakers rename`.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-cli/speakers-command.swift` | Code | line 1115: SpeakersRenameCommand declares the command, its label, person and route options and the dry run flag |
| `native/sources/transcriber-cli/speakers-command.swift` | Code | line 399: write refuses a label with no name, skips a rename to the same person and prints the undo to the previous person |
| `native/sources/transcriber-core/speaker-assignment-service.swift` | Code | line 32: assign confirms the new person on the label |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Code | line 887: confirmSpeaker replaces the name and confirms the print in one transaction |
| `native/tests/transcriber-tests/speaker-cli-write-tests.swift` | Test | `SpeakerCLIWriteTests` checks that a rename moves the label and prints the command that puts the first person back, and that a label with no name is refused, and "--create refuses a speaker label or a reserved label nobody has as a name, writes nothing, and still makes a person from a name" and "--remove-person keeps the note of a label change no command takes back, ahead of the removed-person note, in a dry run and a real one" |
| `manual-testing-playbook/command-line/speakers-rename.md` | Playbook | Tries a rename, a refused unnamed label, the printed undo and the refusal of `--create` with `--remove-person` |

Origin: fork-added (cli-speaker-assignment)

### Related

- [Name a speaker label](#name-a-speaker-label) - Names a label that has no name yet
- [Show the speakers of a meeting](#show-the-speakers-of-a-meeting) - Shows the name a label holds
