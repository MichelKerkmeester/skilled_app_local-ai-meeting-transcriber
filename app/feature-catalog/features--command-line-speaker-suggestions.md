---
title: "Skilled Transcriber app: COMMAND LINE"
description: "Feature catalog for the COMMAND LINE category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "clear a speaker name"
  - "transcriber-cli speakers clear"
  - "remove a speaker name"
  - "undo a speaker assign"
  - "accept a speaker suggestion"
  - "transcriber-cli speakers accept"
  - "confirm a suggested speaker name"
  - "use this name from the command line"
  - "reject a speaker suggestion"
  - "transcriber-cli speakers reject"
  - "not this person"
  - "speaker is not that person"
  - "remove an unused person"
  - "transcriber-cli speakers remove-person"
  - "delete a person"
  - "remove a leftover person"
---

# Skilled Transcriber app: COMMAND LINE

## Clear a speaker name

**Clear a speaker name (transcriber-cli speakers clear)**

The speakers clear command removes the name from a speaker label of one meeting, and the label's voice print stops teaching. It is the printed undo of an assign on a label that held nothing else, and with --remove-person the undo of an assign --create.

The speakers clear command removes the name from a speaker label of one meeting, and the label's voice print stops teaching. It is the printed undo of a `speakers assign` on a label that held nothing else, and with `--remove-person` the undo of a `speakers assign --create`.

An agent uses it to take back a name, or runs it as the `undo` line that such an assign printed. The label then reads its generic `Speaker N` again.

### How It Works

#### Clear behavior

The caller passes the meeting ID and `--label`, and may pass `--remove-person`, `--route` and `--dry-run`. The command takes no `--person`. The checks are those of the other write commands: the meeting, a numbered speaker label the meeting has and a `--route` of `system`, `microphone` or `mixed`, which defaults to the route the label has.

`changed` is `true` when the label holds an applied name, and `false` otherwise, and then nothing is written. A label with only a suggestion therefore keeps its suggestion: `changed` is `false`, `after` equals `before` and `undo` and `undoNote` are `null`. `SpeakerAssignmentService.clear` calls `clearSpeakerName`, which in one transaction removes the applied name of the label on every route and the suggestions of the label on the chosen route, and turns a confirmed voice print of the label back to unconfirmed, so the next match cannot put the name back from it. A suggestion on another route stays, and the label then shows it. The write carries the name the command read, with its source and lock, so a name another writer put on the label after the read, or the same person's voice name confirmed by hand meanwhile, fails the write with `invalid_input`, and nothing is written. When the write landed but the label cannot be read back, the command still reports success, with the predicted `after` and a warning in `meta.warnings` that points at `speakers show`. The store waits up to 5 seconds for a lock another connection holds. After the write the command posts `com.skilled.transcriber.speakerNamesChanged`, which the running app relays to its open views.

#### Person removal and undo

`--remove-person <person-id>` takes the id of the person the label is named after, and the printed undo of an `assign --create` passes the person that assign made. The clear then calls `clearSpeakerName` on the store directly, and the same transaction, after the clear, removes that person from the meeting's people, every row of theirs in this meeting, and deletes them, but only when nothing else refers to them: no participant row in another meeting, no calendar attendee row in this one, no address, no contact or calendar identifier, no name or suggestion on another label or route, no voice print, rejection or unplaced name and no people merge. A person who came from a contact or a calendar is never deleted. The check is the one `speakers remove-person` makes, with the rows of this meeting's people that are not a calendar attendee's left out, and what it does here is unchanged. When anything still uses the person, the clear goes ahead all the same and the person is kept, with their place in the meeting's people: `removedPerson` is `null`, `changed` is `true`, and `meta.warnings` holds "Person <id> was kept, because something else still uses them: another meeting, another label or route of this meeting, a voice print, a rejection, an unplaced name, an address or contact link, or a people merge. The label was changed all the same, and the person keeps their place in this meeting's people." A name the app changed on the label meanwhile still fails the write, and the person is not touched. Taking the person out of the meeting's people fires the app's chat triggers, as `speakers assign` describes. An id other than the label's person, or a label with no name, fails with `invalid_input` and "--remove-person must be the id of the person <label> is named after.", with a fix that names `speakers show`, and the value is never printed back. The payload's `removedPerson` holds the `personID` and the `name`, `null` when the stored name is an address or a number, and is `null` when the real run kept the person. `createdPerson` is always `null` for a clear.

`undo`, `undoNote`, `createdPerson` and `removedPerson` print as `null` when they hold nothing. `undo` is printed only when running it puts the label back exactly, which holds for a name set by hand, locked, outside any review and alone on its label, with no rejection of that person on its route, no entry of that person among the names the meeting could not place, counting the entries the meeting's list hides, its voice samples on that route confirmed for that person and none confirmed on another route. Otherwise naming the person again would not bring the samples, the rejection or the unplaced-name entry back as they were. It is then `transcriber-cli speakers assign <id> --label '<label>' --person '<previous id>' --route <route>`, the route the name was on whatever route the clear named, followed by the `--db-path` and `--support-dir` the call was given. It locks and confirms the name again. A voice (automatic) name, a name accepted from a review or a label with rows on another route leaves `undo` `null`, and `undoNote` says in one sentence what no command restores. A clear that removed a person prints `undo` `null` and an `undoNote` that says no command brings back a removed person and that `--create` makes a new person with another id. When the clear itself has no exact undo, its own note comes first, followed by one space and the removed-person note, such as "No command restores the voice samples of this label to how they were. No command brings back a removed person; `--create` makes a new person with another id." A clear that kept the person prints the undo the same clear would print without `--remove-person`, under the rules above, so `null` with its usual `undoNote` when it would not be exact. With `--dry-run` the command opens the database read-only, prints `before`, the predicted `after`, `undo` and `undoNote`, and writes and posts nothing. The predicted `after` is empty, or shows the suggestion on another route that the clear leaves, as the read-back of a real clear would. A dry run with `--remove-person` sets `removedPerson`, prints `undo` `null` with the same `undoNote` as the real run that removes the person, and does not check whether anything else uses the person. `meta.warnings` says so, and that the real run removes them only when nothing else does, and otherwise keeps them, still changes the label and prints the undo of that label change. A store failure exits 6 with `database_error`. A dry run against an older schema, where a table or a column is missing, fails the same way with a fix that says a dry run does not upgrade the schema, and a busy store or a broken file gets no such fix. A refusal prints the JSON failure envelope with exit status 3, 4, 5 or 6, as `speakers assign` describes, and its `command` reads `transcriber-cli speakers clear`.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-cli/speakers-command.swift` | Handler | line 1134: SpeakersClearCommand declares the command, its label and route options and the dry run flag |
| `native/sources/transcriber-cli/speakers-command.swift` | Shared | line 399: write decides whether the label changes and prints the assign that puts a cleared name back |
| `native/sources/transcriber-core/speaker-assignment-service.swift` | Shared | line 117: clear removes the name of one label |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Shared | line 834: clearSpeakerName removes the names, unconfirms the print and runs as one transaction |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/speaker-cli-write-tests.swift` | Automated test | `SpeakerCLIWriteTests` checks that clear removes the name and stops the print teaching, that clearing an unnamed label changes nothing and that the printed undo of an assign returns the label to how it was, and "--remove-person keeps the note of a label change no command takes back, ahead of the removed-person note, in a dry run and a real one" |

### Related

- Origin: fork-added (cli-speaker-assignment)
- [Name a speaker label](features--command-line-speakers.md#name-a-speaker-label) - Names a label, the command this one undoes
- [Rename a speaker label](features--command-line-speakers.md#rename-a-speaker-label) - Changes the person on a named label

## Accept a speaker suggestion

**Accept a speaker suggestion (transcriber-cli speakers accept)**

The speakers accept command turns the name suggestion on one speaker label into a locked user name and keeps the review batch of that suggestion.

It does what the checkmark of a suggestion chip does in the app. An agent uses it after `speakers show` lists a suggestion that the operator confirmed.

### How It Works

The caller passes the meeting ID and `--label`, and may pass `--person`, `--route` and `--dry-run`. Without `--person` the command takes the one suggestion of the label. A label with several suggestions fails with `invalid_input` and "... has several suggestions.", and a label with none fails with "... has no suggestion to accept.". Both fixes ask for `--person` with an id from `speakers show`. A given person who is not a suggestion of the label fails with "... has no suggestion for that person.", unless the label already holds that person, and then `changed` is `false`, nothing is written, `after` equals `before` and `route` is the route that name is on, whatever `--route` asked for.

The route is the route of the chosen suggestion. A `--route` that names another route fails with `invalid_input`, "The suggestion on ... is on the ... route, not ....", and a fix that says to leave `--route` out or pass the suggestion's route. `SpeakerAssignmentService.accept` finds the suggestion again in the store and calls `confirmSpeaker` with its batch id, so the label holds a locked user name, its print teaches and a later `speakers review undo` of that batch removes the accept too. A suggestion that changed while the command ran fails with `invalid_input` and "The suggestion on ... changed while the command ran.", and a name another writer put on the label meanwhile fails with `invalid_input` and "The name on ... changed while the command ran, so nothing was written." That check compares the person, the source and the lock of the name the command read, so the same person's voice name confirmed by hand meanwhile also counts as a change. The store waits up to 5 seconds for a lock another connection holds, and after the write the command posts `com.skilled.transcriber.speakerNamesChanged` for the running app.

The payload carries `action`, `meetingID`, `label`, `route`, `dryRun`, `changed`, `before`, `after`, `undo` and `undoNote`. `before` shows the suggestion with `state` `suggested`. No command brings a suggestion back, so `undo` is `null` and `undoNote` reads "No command restores a suggestion; run `transcriber-cli speakers review run` again to propose names." `speakers clear` removes the accepted name but leaves the label without the suggestion. On a no-op both `undo` and `undoNote` are `null`. When the write landed but the label cannot be read back, the command still reports success, with the predicted `after` and a warning in `meta.warnings` that points at `speakers show`. With `--dry-run` the command opens the database read-only, prints `before`, the predicted `after`, `undo` and `undoNote`, and writes and posts nothing. A store failure exits 6 with `database_error`. A dry run against an older schema, where a table or a column is missing, fails the same way with a fix that says a dry run does not upgrade the schema, and a busy store or a broken file gets no such fix. A refusal prints the JSON failure envelope with exit status 3, 4, 5 or 6, as `speakers assign` describes, and its `command` reads `transcriber-cli speakers accept`.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-cli/speakers-command.swift` | Handler | line 1151: SpeakersAcceptCommand declares the command, its label, person and route options and the dry run flag |
| `native/sources/transcriber-cli/speakers-command.swift` | Shared | line 399: write picks the suggestion, refuses an ambiguous or missing one and predicts or writes the accept |
| `native/sources/transcriber-core/speaker-assignment-service.swift` | Shared | line 60: accept confirms the suggested person and keeps the batch of the suggestion |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Shared | line 887: confirmSpeaker writes the locked name with its batch id in one transaction |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/speaker-cli-write-tests.swift` | Automated test | `SpeakerCLIWriteTests` checks that accept makes a locked user name and keeps the batch, that a second accept changes nothing and that a person who is not the suggestion is refused |

### Related

- Origin: fork-added (cli-speaker-assignment)
- [Reject a speaker suggestion](#reject-a-speaker-suggestion) - Says a label is not the suggested person
- [Accept a speaker review batch](features--command-line-speaker-review.md#accept-a-speaker-review-batch) - Accepts every suggestion of a review batch
- [Speaker name suggestions](features--meetings-library-speaker-names.md#speaker-name-suggestions) - The suggestion chips of the app

## Reject a speaker suggestion

**Reject a speaker suggestion (transcriber-cli speakers reject)**

The speakers reject command records that a speaker label of one meeting is not a given person, removes that person's suggestion or name from the label and stops the matcher proposing them there.

It does what the xmark of a suggestion chip does in the app. The command has no undo command of its own. It prints a `speakers assign` to the same person as its `undo` only when it took a name set by hand off the label, since that assign clears the rejection and puts the name back exactly.

### How It Works

The caller passes the meeting ID and `--label`, and may pass `--person`, `--route` and `--dry-run`. Without `--person` the command takes the one suggestion of the label, and otherwise the person whose name the label holds. A label with neither fails with `invalid_input`, "... has no suggestion or name to reject.", and a fix that asks for `--person`.

Without `--route` the rejection is recorded on the route of that person's own row on the label: the route of their name when they hold the name, and otherwise the route of their suggestion, as `speakers accept` takes the suggestion's route. A person with no row on the label is rejected on the label's route, and a `--route` the caller passes always wins. A reject is a change whenever the person still has a row on the label, a name or a suggestion on any route, even when they are already rejected on the route used, because the write removes their rows on every route. `changed` is `false` only when the person has no row on the label and is already rejected on the route used, and then nothing is written and `undo` and `undoNote` are `null`. Otherwise `SpeakerAssignmentService.reject` calls `rejectSpeaker`, which in one transaction records the rejection with its time, removes that person's suggestion or name from the label and turns the label's confirmed print for that person back to unconfirmed. A reserved label fails with `invalid_input`. Like the other write commands, a reject carries the name it read on the label, with its source and lock, into the write, so a name another writer put there meanwhile, or the same person's voice name confirmed by hand meanwhile, fails with `invalid_input` and "The name on ... changed while the command ran, so nothing was written." The store waits up to 5 seconds for a lock another connection holds, and after the write the command posts `com.skilled.transcriber.speakerNamesChanged` for the running app.

When the rejected person was the one the label showed, `after` shows what the label keeps: another person's suggestion when one stays, and otherwise nothing. `after` equals `before` when the label shows someone else or nothing changed. A dry run predicts the same `after` the real reject reads back. When the write landed but the label cannot be read back, the command still reports success, with the predicted `after` and a warning in `meta.warnings` that points at `speakers show`. `undo` and `undoNote` print as `null` when they hold nothing. `undo` is printed only when running it puts the label back exactly, which holds for the rejection of a name set by hand, locked, outside any review and alone on its label, rejected on its own route, with no earlier rejection of that person there, no entry of that person among the names the meeting could not place, counting the entries the meeting's list hides, and its voice samples confirmed for that person on that route. It is then `transcriber-cli speakers assign <id> --label '<label>' --person '<id>' --route <route>`, followed by the `--db-path` and `--support-dir` the call was given: `confirmSpeaker` drops the rejection and names the label again. Every other case leaves `undo` `null`, and `undoNote` says in one sentence what no command restores. A rejected suggestion reads "No command removes a rejection once it is recorded or restores the suggestion it retracted.", and a rejection of a person the label does not show reads "No command removes a rejection once it is recorded." A voice (automatic) name gets its own note. With `--dry-run` the command opens the database read-only, prints `before`, the predicted `after`, `undo` and `undoNote`, and writes and posts nothing. A store failure exits 6 with `database_error`. A dry run against an older schema, where a table or a column is missing, fails the same way with a fix that says a dry run does not upgrade the schema, and a busy store or a broken file gets no such fix. A refusal prints the JSON failure envelope with exit status 3, 4, 5 or 6, as `speakers assign` describes, and its `command` reads `transcriber-cli speakers reject`.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-cli/speakers-command.swift` | Handler | line 1168: SpeakersRejectCommand declares the command, its label, person and route options and the dry run flag |
| `native/sources/transcriber-cli/speakers-command.swift` | Shared | line 399: write picks the person to reject, decides whether the label changes and prints the assign that undoes it |
| `native/sources/transcriber-core/speaker-assignment-service.swift` | Shared | line 95: reject refuses a reserved label and records the rejection |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Shared | line 761: rejectSpeaker records the rejection and removes the person's row from the label in one transaction |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/speaker-cli-write-tests.swift` | Automated test | `SpeakerCLIWriteTests` checks that reject retracts the suggestion, remembers the rejection and defaults to the suggested person, and that a dry run predicts the real run, and "reject without --route takes the route of the person's own row on the label, and a person with a row is always a change" |

### Related

- Origin: fork-added (cli-speaker-assignment)
- [Accept a speaker suggestion](#accept-a-speaker-suggestion) - Accepts the suggestion instead
- [Name a speaker label](features--command-line-speakers.md#name-a-speaker-label) - Names the label and clears the rejection
- [Reject a speaker review batch](features--command-line-speaker-review.md#reject-a-speaker-review-batch) - Rejects every suggestion of a review batch

## Remove an unused person

**Remove an unused person (transcriber-cli speakers remove-person)**

The speakers remove-person command deletes a person nothing in the library refers to, given by id or exact name. When anything still refers to them it refuses, writes nothing and lists what does by kind, count and meeting.

An agent uses it to take away a person that is left over, such as a typed name that was removed from a meeting's people in the app and is no longer in any meeting. A person in use stays, and the refusal says what to do first or why removing them would not hold.

### How It Works

#### Person lookup and uses

`transcriber-cli speakers remove-person <person>` takes the person as its one argument, and may take `--dry-run` and the global `--db-path` and `--support-dir`. `<person>` is found as `--person` is in the other speakers writes: an exact person id, or else the one person with that exact name, compared without regard to case or accents. A name several people share fails with `invalid_input` and "More than one person is called \"<name>\": <id>, <id>.", and an id or a name that matches nobody exits 3 with `not_found` and "No person is called \"<name>\"." A value that is an address or a phone number is never printed back, and when it matches nobody the message reads "No person has that name or address." A blank value fails with `invalid_input` and "remove-person needs a person id or an exact name." `speakers people` lists only people with a place in a meeting that is not deleted, so a person this command can remove is not in that list: pass their exact name, or the id an earlier command printed.

`personRemovalCheck` reads whether the person exists and everything that refers to them, through `personUses`, the one in-use query that `--remove-person` of `speakers clear` and `speakers rename` shares. It counts, by kind: `meetingPeople`, a place in any meeting's people as a typed name or a contact, `calendarAttendee`, a calendar attendee's row, the hidden row of an attendee removed from a meeting's list included, `address`, `contactIdentifier`, `calendarIdentifier`, `emailIdentifier` and `otherIdentifier`, a link to a source other than a typed name, `appliedName` and `suggestion` on a speaker label, `voicePrint`, `rejection`, `unplacedName` and `peopleMerge`, a people merge as its target or its source or a row its undo keeps. A kind the code does not know counts as `otherIdentifier`, so the check never lets a person go by mistake. When any kind is found, the command fails with `invalid_input`, exit 4, writes nothing and reads "Person <id> is still in use, so nothing was removed: <kind> <count> (meeting <id> | meetings <id>, <id>), ...", with the meeting ids for each kind that belongs to a meeting, for example "meetingPeople 1 (meeting 42), contactIdentifier 1." The fix joins one sentence per kind found. A place in a meeting's people gets "Remove them from the people of meeting <id> in the app first, then run the command again." A calendar attendee or a calendar or email link is refused because the next calendar sync of the meeting adds the attendee to its people again as a new person, and the hidden row of a removed attendee is what keeps them out. A contact link is refused because adding the contact again would make a new person, and an address because the address and where it came from would be lost. A speaker use points at `speakers show <meeting-id>`, and a people merge is refused because its record, kept even after an undo, needs the person. When nothing refers to the person, `removeUnusedPerson` deletes them together with their typed-name identifiers, through the same removal the undo of an `assign --create` uses, with no meeting left out of the check.

#### Payload and refusals

The payload's `data` carries `action` (`remove-person`), `dryRun`, `changed`, always `true`, `removedPerson` with the `personID` and the `name`, `nameIsIdentifier`, `identifiersRemoved`, `undo` and `undoNote`. `name` is `null` and `nameIsIdentifier` is `true` when the stored name is only an address or a phone number. `identifiersRemoved` is `[{"kind": "typedName", "count": <n>}]`, or `[]` when the person has no typed-name identifier, and no other kind can appear, since any other identifier refuses. `undo` is always `null`. `undoNote` reads "No command brings back a removed person; `--create` makes a new person with another id. Skilled Transcriber keeps no backup of its own: to keep a way back, copy the database named in meta.dbPath before the real run with `sqlite3 <db> '.backup <copy>'`." With `--dry-run` the command opens the database read-only, does not upgrade the schema, runs the full check and prints the same fields with `dryRun` `true`, and writes and posts nothing. A dry run against an older schema, where a table or a column is missing, exits 6 with a fix that says a dry run does not upgrade the schema. `meta.warnings` holds only the schema upgrade warnings of a real run.

Exit codes: 0 when the person was removed or a dry run would remove them, 3 `not_found` when no person matches or the person was removed while the command ran ("Person <id> was removed while the command ran.", with the fix ``Run `transcriber-cli speakers people` to see who is left.`` and the call's `--db-path` and `--support-dir` after `people`, and no notice posted), 4 `invalid_input` for a person in use, a shared name, a blank person and a call the parser refuses, 5 `database_unavailable` when no database is at the path and 6 `database_error` for a store failure. Every refusal prints the JSON failure envelope on stdout with `ok` `false`, and its `command` reads `transcriber-cli speakers remove-person`.

The refusal names the person by id only, and never prints the stored name, an address, an identifier value, a voice print or a vector. A parse error never repeats the person it was given, the positional value included, because `withoutPrivateValues` hides every word after `remove-person` that is no option and no store path.

#### Concurrent writes

The command is safe while Skilled Transcriber runs. `removeUnusedPerson` runs in one transaction that waits up to 5 seconds for a lock another connection holds, and runs the check again inside it, so a use the app adds after the read makes the command refuse with "Person <id> came into use while the command ran, so nothing was removed: ..." and write nothing, and a person another process removed after the read exits 3 with `not_found`, as above, and posts nothing. Only after a removal does the command post `com.skilled.transcriber.speakerNamesChanged`, which the running app relays, so the People page and an open meeting view read again. A dry run and a refusal post nothing.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-cli/speakers-command.swift` | Handler | line 1185: SpeakersRemovePersonCommand declares the command, its person argument and the dry run flag |
| `native/sources/transcriber-cli/speakers-command.swift` | Handler | line 377: runRemovePerson opens the store read-only for a dry run, skips the schema upgrade then and posts the notice after a removal |
| `native/sources/transcriber-cli/speakers-command.swift` | Shared | line 326: removePerson finds the person, checks, predicts, removes and checks again for a use added meanwhile |
| `native/sources/transcriber-cli/speakers-command.swift` | Shared | line 297: personInUse builds the refusal from kinds, counts and meeting ids |
| `native/sources/transcriber-cli/speakers-command.swift` | Shared | line 308: removalFix joins one sentence per kind of use |
| `native/sources/transcriber-cli/speakers-command.swift` | Shared | line 245: SpeakerRemovePersonPayload prints the removed person, the identifiers and the null undo |
| `native/sources/transcriber-cli/speakers-command.swift` | Shared | line 971: withoutPrivateValues hides the person of a parse error |
| `native/sources/transcriber-core/dictation-store.swift` | Shared | line 2453: personRemovalCheck reads whether the person exists, their uses and their typed-name identifiers |
| `native/sources/transcriber-core/dictation-store.swift` | Shared | line 2441: removeUnusedPerson checks again and removes in one transaction |
| `native/sources/transcriber-core/dictation-store.swift` | Shared | line 2469: personUses is the one query of everything that refers to a person |
| `native/sources/transcriber-core/dictation-store.swift` | Shared | line 2520: removeTypedNamePerson deletes the person and their identifiers when nothing refers to them |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/speaker-cli-remove-person-tests.swift` | Automated test | `SpeakerCLIWriteTests` checks "remove-person removes an unused person by id or by exact name, with their typed-name identifier, and tells the app once", "a dry run of remove-person writes nothing, byte for byte, tells nobody and predicts the real run", "remove-person refuses a person any one use still refers to, writes nothing, and names the kind, the count and the meeting but nothing private", "a person in another meeting's people is refused with every meeting id and the fix to remove them there first", "a calendar attendee, a contact and an address are refused with the reason removing them would not hold or would lose data", "remove-person refuses a name several people share with their ids, and never echoes an address or a number", "a use another process adds between the read and the write makes remove-person refuse and write nothing", "a person another process removes between the read and the write is not found, and remove-person tells nobody", "remove-person parses its person and --dry-run, is registered under speakers and is listed in the spec", "a parse failure of remove-person never repeats the person it was given" and "the undo note of remove-person reads as written" |
| `native/tests/transcriber-tests/speaker-cli-binary-tests.swift` | Automated test | `SpeakerCLIBinaryTests` checks "remove-person runs as a command: a dry run, a refusal, not found and the real run each with their exit status and envelope, and no address is echoed" |

### Related

- Origin: fork-added (cli-speaker-assignment)
- [List people for speaker naming](features--command-line-speakers.md#list-people-for-speaker-naming) - Lists the people who have a place in a meeting
- [Clear a speaker name](#clear-a-speaker-name) - Its `--remove-person` shares this command's in-use check
- [Rename a speaker label](features--command-line-speakers.md#rename-a-speaker-label) - Its `--remove-person` shares this command's in-use check
