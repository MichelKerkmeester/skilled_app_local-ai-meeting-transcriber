---
title: "Implementation Summary"
description: "Planned only. A meeting is still asked about in a floating panel."
trigger_phrases:
  - "chat beside a meeting implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/021-chat-beside-a-meeting"
    last_updated_at: "2026-12-28T07:00:00Z"
    last_updated_by: "claude-session"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "Operator try and drawing review stay open. The budget box waits for a budget run"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-021-chat-beside-a-meeting"
      parent_session_id: null
    completion_pct: 85
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: impl-summary-core | v2.4 -->
# Implementation Summary

<!-- SPECKIT_LEVEL: 2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

---

<!-- ANCHOR:metadata -->
## Metadata

| Field | Value |
|---|---|
| **Spec Folder** | 021-chat-beside-a-meeting |
| **Completed** | Built and joined. The operator try, the drawing review and the budget box stay open |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

The chat column beside a finished meeting and the pending suggestion in its note, from the approved drawing `chat-4`.

- `chat-docked-column.swift` draws the column with its Ask head, Open in Chat and close cross. It hosts `MeetingChatView` with the new surface `.docked` and holds the placement rules: the side panel width, the rail fold, and the panel fallback. The quoted source under the newest answer stands in `ChatDockedQuoteView` in the same file.
- `chat-note-suggestion.swift` holds the pure suggestion rules, the Into a note button with its Pending review pill, the card that waits below the notes editor, and the stack of waiting cards.
- A turn stores one optional suggestion with its meeting, text, kind, source time and state, and one optional answer kind. Both decode as missing on turns stored before them. The store makes, decides and reads pending suggestions by meeting. A retry, a deleted chat and a deleted meeting each take the pending line away.
- The answer schema carries one optional kind beside the optional follow-ups. It never fails an answer, on the text path and in the native response schema alike.
- Ask and Command-J on a finished meeting open the column where it fits and the floating panel where it does not. Ask about a block opens the column with the quote chip. The menu entry Ask about this meeting still opens the window. A live meeting keeps the paths it has today. Open in Chat opens the Chat page on the same conversation with its draft kept.
- Into a note also stands under a finished answer on the Chat page. One cited meeting takes the press. Several open the shared menu panel. None shows no button.
- Keep appends the line with its time to My notes once, through the open My notes editor as one undo step where there is one, and through the controller's newest typed notes where there is not. A draft that is not saved yet is the base in both paths, so it is never overwritten. A failed save keeps the card and says so under its line. Discard removes the card and changes no note.

### Writers of My notes

Every path that writes the manual notes of a meeting, read before the keep path was built:

| Writer | Place |
|---|---|
| The notes editor save of a finished page | `MeetingNotesEdit.save` with source manual in `meeting-detail-view.swift`, through `commitNotesSave` |
| The live and processing manual notes editor | `saveManualNotes` in `meeting-detail-view.swift`, through `cacheMeetingManualNotes` in `controller.swift` |
| Add to notes from the transcript | `addToNotes` in `meeting-detail-view.swift` |
| Recorder marks and notes | `addRecordingNote` and the page note writer in `controller.swift`, `insertRecordingMark` and `takeRecorderNotes` in `meeting-detail-view.swift` |
| Keep of a chat suggestion | `keepSuggestion` in `meeting-detail-view.swift`, through the open editor session or `updateMeetingManualNotes` in `controller.swift` |

The keep path reads the newest typed notes first, through the open editor when My notes stands open and through `typedManualNotes` otherwise. It writes only after that read, and it marks the suggestion kept only once the store reads the appended notes back.
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

Built on the joined `layout-021` branch over the finished chat page and the finished meeting notes page. Five lane builds ran, `build-1` to `build-5`, each printing `RESULT BUILT AND DRAWN, NO TESTS` on its last try. A later repair round on the joined branch, over the transcript player merge, repaired the column width, the one message type, the quote play and pause with its audio hold, the whole-line keep check for editor write-back shapes, the reload race across a meeting change and the transcript page beside the column, and drew those states again. Three compile faults were repaired inside held turns: an editor session member, a public choice initializer, and a stamp seconds type. Pictures were drawn in rounds 1 to 5 and read beside the drawing after each round. No test ran in this phase, under the code first rule of 26 December 2026. The suite `ChatBesideMeetingTests` stands in the gate filter and in one CI shard for the joined run.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| The suggestion stays outside the note text until Keep | Export, copy and search stay true |
| It is stored on the chat turn | No new table and it goes away with its chat |
| A narrow window uses the floating panel | The note keeps its least width |
| Keep writes to My notes, the person's own notes of the meeting | A regenerated summary can then not remove the line |
| A kind such as Risk stands before the line only when the answer has one | The app must not invent a label the answer did not give |
| The app never suggests a line by itself | Only a press of "Into a note" shows that the person wants it |
| A live recording keeps what it has today | The recording page is already full and its floating panel works |
| The menu entry "Ask about this meeting" can still open the window | The window stays reachable from the meeting |
| The column fits where the page passes the narrow breakpoint and the room beside the column keeps the note at its least width | The drawing frame holds the column at 1120 points with the note beside it, and the least width is the rule the outline already keeps. The narrow breakpoint of 760 points stays the page rule it is today |
| After a keep or a discard the answer offers its line again | The press is a fresh choice each time, and the store replaces a decided line only through a new pending one. Keeping twice in a row still writes once, because the kept line already stands in the notes |
| The column draws no day divider and no search note | The drawing dock carries neither at its width, and both would crowd the quoted source out of the first screen |
| The answer actions wrap under the waiting pill where one row does not hold | At the widest column the pill with Copy and Try again beside the assistant mark still passes the row width by a few points, so the pill takes its own row over the two buttons instead of clipping their words |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| App code of today | Read at `52b693e8a`, commands in `spec.md` |
| Strict validation of this packet | `RESULT: PASSED` at planning. Revalidation stands in the live report |
| Lane builds | `build-1` to `build-5` in `runs/021/`, each `RESULT BUILT AND DRAWN, NO TESTS` on its last try. `build-1` needed two held-turn repairs, found in its `build.log` |
| Tests | Not run. Code first sends every test to the joined run. The suite stands compiled in every build |
| Budget before | From the shared base log `runs/002/base/PerformanceBudgetTests.log`: open a middle meeting 679.4 million instructions against a stored 949.0, and open the longest meeting 759.1 against 1038.0, with 0 transcript builds in both |
| Budget after | Not measured in this phase. Code first forbids a budget-only run, so the after numbers wait for the joined run |
| Pictures | `chat-4`, `chat-4-empty`, `chat-4-many`, `chat-4-narrow` and `chat-4-wide` at 100 percent, plus `chat-4` at 1000 points and at 150 and 200 percent, the transcript tab with the column open at 1000, 1120, 1440 and 1920 points, `chat-1` of the Chat page and `04-meeting-notes`. The repair round pictures stand in the live folder. Each round was read beside the drawing before the next repair |
| Convention check | `python3 -I scripts/checks/convention_check.py app` prints `violations=0` |
| Catalog anchors | `check_catalog_anchors.py` prints `violations=0` after the anchors moved by this phase were refreshed. `check_playbook_scenarios.py` prints `violations=0` |
| Screenshot set check | `check_set.py` fails at baseline on 42 sheets of parallel phases that are not filed yet. No finding names this phase |

Paperwork pass on 2026-12-28 against the current tree and the joined runs joined-36 (10,046 tests at 24a7e1c93) and joined-34 (at d994873de).

- ChatBesideMeetingTests passed in joined-36 (tests-54.log rc=0), app/native/tests/transcriber-tests/chat-beside-meeting-tests.swift:15.
- Budget boxes stay open. PerformanceBudgetTests stands in neither joined run.
- Boxes that need a person stay open. They name the operator try, the drawing review, a keyboard try, a VoiceOver pass or a real device, as the row says.
- Strict validation ran in this pass with the strict validate script. Its result stands in the phase commit.

<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. The app makes no suggestion on its own.
2. A live recording keeps the floating panel.
3. On a narrow finished page, where the details pane stands below the notes, the page scrolls as a whole while a line from chat waits in the note, at every window height and zoom step. The waiting cards take their natural height in the page there, the editor keeps at least four lines, and the pane below stands under the cards. On a wide page the cards keep their bounded cage.
4. At 660 points of window height the whole exchange stands in view at the drawing size: question, answer, quoted source, the action row on one line, the two follow-ups and the composer, with the same margin below the composer card as at its sides. Below that height the thread scrolls as the page thread does.
<!-- /ANCHOR:limitations -->

---
