---
title: "Do not share"
description: "Mark a meeting so the app refuses or asks on every way out and every AI that reads it gets the rule with the text."
trigger_phrases:
  - "do not share"
  - "mark a meeting do not export"
  - "keep a meeting out of clickup or notion"
version: 1.0.0.0
---

# Do not share

## 1. OVERVIEW

A meeting can be marked **Do not share** in the Export menu or the Actions panel of its page, in the Copy group of its row menu or with `transcriber-cli meetings do-not-share`. The item carries a check while the mark is on, and the export rows above it are off. A badge stands at the right end of the page header, a Sharing line in the Details facts and a sign after the name in the list. Only a person removes the mark, in the app, after a question. Setting it offers Undo. A refused export says so in a notice with "Allow sharing…".

Export, the automatic export, the post-meeting hook, the export of a chat answer that used the meeting and UI inspection refuse. A copy and "Show recording in Finder" ask each time. A file the automatic export wrote before the mark stays, and the app says where it is.

The mark is not encryption and does not hide the meeting. The chosen summary service still receives its text. An AI may read a marked meeting. The rule comes before the text, and the app cannot force an outside AI that has read it to follow the rule.

## 2. HOW IT WORKS

`MeetingSharing.decide` answers allow, ask or refuse for a way out and a state: open, marked or unknown. A meeting that cannot be read is unknown and is treated as marked. The mark is stored in `meetings.do_not_share` with its own time, so sync never takes it off for an edit that did not see it. A split keeps it on both parts.

Every command line answer that holds a marked meeting carries `"sharing": {"allowed": false, "rule": "..."}` before the text. Chat, the terminal, the repository scripts, the commands and the skills pass the same rule on.

A test reads the sources and fails when a new way out appears that does not ask the rule.

---

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-core/meeting-sharing.swift` | Shared | line 43: decide answers for each way out. The states, the ways out, `MeetingSharing.decide`, the store reads and the set of the mark |
| `native/sources/native-app/meeting-sharing-actions.swift` | Handler | line 220: toggleDoNotShare sets the mark or asks before it goes. The questions and refusals, the copy gate, set, remove and Undo |
| `native/sources/transcriber-cli/sharing-command.swift` | Handler | line 57: MeetingsDoNotShareCommand sets the mark. The mark in front of answers and `meetings do-not-share` |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meeting-sharing-tests.swift` | Automated test | Rule, upgrade, sync, chat, command line, app refusals and questions |
| `native/tests/transcriber-tests/meeting-sharing-ways-out-tests.swift` | Automated test | Every way out of the sources asks the rule or is named with its reason |

---

## 4. SOURCE METADATA

- Group: Meetings library
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `meetings-library/do-not-share.md`
- Origin: fork-added (do-not-share)

Related references:
- [meeting-export.md](../export-and-hooks/meeting-export.md) - The export a marked meeting refuses
