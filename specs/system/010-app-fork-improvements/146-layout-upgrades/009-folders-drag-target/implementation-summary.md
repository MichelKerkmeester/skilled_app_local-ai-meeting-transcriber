---
title: "Implementation Summary"
description: "Planned only. A drag on the page shows no target and no closed hand yet."
trigger_phrases:
  - "folders drag target implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/009-folders-drag-target"
    last_updated_at: "2026-12-28T05:53:00Z"
    last_updated_by: "claude-session"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "Real pointer tries and VoiceOver try by the operator stay open"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-009-folders-drag-target"
      parent_session_id: null
    completion_pct: 80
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
| **Spec Folder** | 009-folders-drag-target |
| **Completed** | Built and drawn. Open: the real pointer tries, the VoiceOver try, the budget rerun, AC-011, the drawing review and the operator answer |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

A drag of the app's own for meetings and folders. The held row is faint, a plate follows the pointer, one folder is outlined with "Drop here to move", a folder over a sibling shows a line between rows and a refusal says why. A closed folder springs open under a meeting. A list scrolls at its edges. The bar reads Drop to move and Cancel. Escape, a release outside, a lost window, a page that goes away and a held row that is deleted all end in one function.

### Why the app runs its own drag

The spec asks for a trial of the system drag under a real pointer first. Nobody could do that, and no worker may move the pointer. Packet 140 had already recorded that macOS may replace the pointer during a system drag, and the operator asked for a closed hand for the whole drag. So the own drag was built. The row about the hand in the installed app stays open for the operator.

### Where each source and target stands

The undo is the same in every row: the notice with Undo and the Command-Z entry that `controller.moveMeeting` and `controller.reorderFolders` write. Neither function changed.

| Source or target | Stored result and notice | Before (file:line) | After |
|---|---|---|---|
| Meeting row, Folders page | moveMeeting, "Moved to X" | folders-page.swift:450 | folders-page.swift:455 |
| Folder row, Folders page | reorderFolders, "Moved X" | meetings-view.swift:2560 | meetings-view.swift:2557 |
| Meeting on Desk and Cards | moveMeeting | meetings-desk-view.swift:72, meetings-view.swift:2714 | meetings-desk-view.swift:72 |
| Meeting row shell (no caller today) | moveMeeting | meetings-row-shell.swift:93 | meetings-row-shell.swift:93 |
| Folder row, sidebar | reorderFolders | sidebar-view.swift:1032 | sidebar-view.swift:1017 |
| Folder grip, sidebar | reorderFolders | sidebar-view.swift:1316 | the row's drag, the grip lies on the row |
| Target folder and Unfiled, Folders page | moveMeeting or reorderFolders | meetings-view.swift:2565, 2569 | folders-page.swift:403 |
| Target folder row, sidebar | moveMeeting or reorderFolders | sidebar-view.swift:1039 | sidebar-view.swift:1024 |
| Target empty folder state | moveMeeting | meetings-view.swift:1758 | meetings-view.swift:1761 |
| Unfiled in the sidebar | none exists, the sidebar has no Unfiled row | - | - |
| Audio file from the Finder | import, system drop | meetings-page-alerts.swift:12 | unchanged |
| Meeting onto a Terminal tab | inserts the meeting, system drag | terminal-meeting-list.swift:421 | unchanged, not a filing drag |
| Sidebar tabs and section headings | saved order, system drag | sidebar-order.swift | unchanged |
| Move to folder, Move folder, Move up, Move down | as above | menus | unchanged, Move folder now speaks its result |
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

Pure rules in `folder-drag-rules.swift`, one session in `folder-drag-session.swift`, the views in `folder-drag-views.swift`, the shared plate and outline in `design-system/molecules/drag-feedback.swift`. Rows register their frame through one anchor view that exists only while a drag runs. Built and drawn through the phase build lane.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| Own drag in place of the system drag | The closed hand has to stay until the drag ends |
| Neutral accent outline, not info blue | The operator found blue random |
| Short words in the cells, whole sentence spoken | The cells hold short words without being cut |
| The plate with words hangs under the pointer | It would hide the sidebar row it names |
| Only a meeting drag springs a folder open | A folder moves among siblings only |
| The preview shows the dragged meeting | The drawing does, and the choice of rows stays untouched |

No new drop rule and no open hand on rows at rest.
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| Build and pictures | Proof run `runs/joined/joined-mtg-proof2` compiled with no error and drew `31e-folders-drag-150.png`. Run `runs/mtg/proof3` drew `31e-folders-drag-200.png`, then filed as `31e-folders-drag-200.png` |
| Test suites | Proof run `runs/joined/joined-mtg-proof2`: 52 suites, 887 tests, 0 issues. PerformanceBudgetTests was not selected, so T012 stays open |
| Reduce Motion and drag words | `FolderDragRulesTests.reduceMotionReveal` and `FolderBrowserTests.dragWordsStayWholeAcrossWidths` passed in the proof run |
| Convention, catalog anchor and playbook checkers | violations=0 |
| Checker unit tests | 129 tests OK |
| Trial under a real pointer, VoiceOver, operator answer | Open |
<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:feature-map -->
## Feature Table Map

| Feature today | Test or trial |
|---|---|
| Drag a meeting onto a folder or onto Unfiled | `FolderDragRulesTests.verdicts`, `FolderDragRulesTests.words`, `FolderDragSessionTests.dropAndUndo`, `FolderDragSessionTests.unfiledDrop` |
| Drag a folder onto a sibling to reorder | `FolderDragRulesTests.verdicts`, `FolderDragRulesTests.words`, `FolderDragSessionTests.reorder` |
| Drag a folder onto a folder at another level | `FolderDragRulesTests.verdicts`, `FolderDragRulesTests.words`, `FolderDragSessionTests.folderOtherLevel` |
| Drag a meeting or folder onto the sidebar tree | `FolderDragRulesTests.targetOfAPoint`, `FolderDragSessionTests.sidebarDrop` |
| Drag an empty folder state target for a meeting | `FolderDragRulesTests.targetOfAPoint`, `FolderDragRulesTests.verdicts`, `FolderDragSessionTests.emptyFolderDrop` |
| Move to folder, Move up and Move down without a pointer | `FolderMenuTests.theMenuListsItsRowsInOneOrderWithDeleteLast`, `FolderMenuTests.theMenuRowsRunTheirCommands`, `MeetingsAreaDesignTests.moveAndAskShowOnce` |
| Undo of a move with its notice and Command Z | `FolderDragSessionTests.dropAndUndo`, `FolderDragSessionTests.reorder`, `FolderSectionsTests.undoFiling` |
| Drop an audio file onto the page | `FoldersOnePageTreeTests.pageOffersTheFunctionsWithoutTheOldViews`, `FolderSectionsTests.dragTypesAreDeclared` |
<!-- /ANCHOR:feature-map -->

Zoom evidence for the drag words: pictures `31e-folders-drag-150.png` and `31e-folders-drag-200.png` stand in `app/design-system/pages/folders/screenshots/` with the filed `31e-folders-drag.png`. The width sweep `FolderBrowserTests.dragWordsStayWholeAcrossWidths` checks the words across effective page widths 260 to 1920 points. That range covers 520 to 1920 point windows at 100, 150 and 200 percent. The same test renders the row at five widths, finds the words node inside the row, and checks that the words stand after the name once the date and time and the length cells fold.

Reduce Motion: `FolderDragRulesTests.reduceMotionReveal` checks that `FolderDropReveal.animation(reduceMotion: true)` is nil, that motion on uses the reveal token, that the page uses that choice and that the target light has no animation.

---

Paperwork pass, 2026-12-28: FolderBrowserTests, FolderMenuTests, DragHandCursorTests, FolderDragRulesTests and FolderDragSessionTests passed in joined-36. Drag pictures 31e to 31g stand in app/design-system/pages/folders/screenshots/. PerformanceBudgetTests failed in joined-36-speed, so T012 stays open. The closed hand under a real pointer, every ending and the VoiceOver announcement still wait for the operator. `drawing-check.py check 009` printed no check yet, RESULT: FAILED.

Proof pass, 2026-12-28: the proof suite run in `runs/joined/joined-mtg-proof2` passed for the Folder, Meetings, Calendar, Week, Drag, DesignSystem and Convention suites. The reduce motion test, the drag word sweep, the feature table map and the two zoom pictures close AC-009, AC-010 and CHK-025. The earlier real pointer tries, the VoiceOver try, the budget rerun and the drawing review stay open.

Strict validation, paperwork pass 2026-12-28: `validate.sh --strict --quiet` prints RESULT: PASSED after repair-derived.

<!-- ANCHOR:limitations -->
## Known Limitations

1. The closed hand is not seen in the installed app yet.
2. The pictures place the pointer by the frame of a row. No real pointer moved.
3. The preview takes the reading area of phase 008 and 030, which differs from the drawing.
<!-- /ANCHOR:limitations -->

---
