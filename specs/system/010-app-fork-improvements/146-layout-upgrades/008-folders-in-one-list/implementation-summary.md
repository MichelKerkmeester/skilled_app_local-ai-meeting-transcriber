---
title: "Implementation Summary"
description: "The Folders page is built and the three old views are removed. Tests did not run."
trigger_phrases:
  - "folders in one list implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/008-folders-in-one-list"
    last_updated_at: "2026-12-28T05:53:00Z"
    last_updated_by: "claude-session"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "VoiceOver try, budget rerun and the open CHK rows stay open"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-008-folders-in-one-list"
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
| **Spec Folder** | 008-folders-in-one-list |
| **Completed** | Built and drawn. The page is the Meetings page since 037-meetings-one-view. Open: the VoiceOver try, the budget rerun, T002, T016 and CHK-020 in tasks.md |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

The Folders page (`folders-page.swift`, `folders-tree.swift`) with its shared row (`folder-tree-row.swift`), the entry All folders, the sidebar way in, the page history state, the preview with ticking and Open meeting, the guarded tick (`meetings-task-tick.swift`) and the shared dialogs (`meetings-page-alerts.swift`). New suite `FoldersTreeTests`.

In a last commit of its own the Icons, List and Columns views are gone with the columns folder browser, their tests and their design entries (tile grid and columns browser). `FolderTile` stays because the folder summary uses it. The place row of the empty library went with its column in the repair round.
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

Built on the unfinished branch of phase 030. Builds and pictures ran through the shared lane. The operator asked for code first, so no test ran.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| A page of its own | The drawing shows one |
| Remove Icons, List and Columns | The answer of the operator on 2026-12-26 |
| Removal last and alone | It can be held back on its own |
| Count and tick from phase 030 | One number and one safe write |
| Built after phases 030 and 003 | It needs both |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| Build of app and tests | Passed with the removal and the proof pass |
| Pictures of the Folders states at 520, 1000, 1120 and 1920 points | Drawn and looked at |
| Test suites | Proof run `runs/joined/joined-mtg-proof2`: 52 suites, 887 tests, 0 issues. PerformanceBudgetTests was not selected, so T002 and T016 stay open |
| Feature table and edge cases | The Feature Table Map and the edge case tests passed in the proof run |
| Tries in the running app and the operator's answer | Open |
<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:feature-map -->
## Feature Table Map

| Feature today | Test or trial |
|---|---|
| Icon grid, folder tiles and icon size slider | Removed. `FoldersOnePageTreeTests.pageOffersTheFunctionsWithoutTheOldViews` and `FoldersTreeTests.storedValues` |
| Columns folder browser and the folder column beside a list | Removed. `FoldersOnePageTreeTests.pageOffersTheFunctionsWithoutTheOldViews`, `FoldersTreeTests.closed`, `FoldersTreeTests.open`, `FoldersTreeTests.search` |
| View menu entries Icons, List and Columns and their keys | Removed. `MeetingsOnePageNavigationTests.oldSettingsDecode`, `FoldersTreeTests.storedValues`, `FoldersOnePageTreeTests.pageOffersTheFunctionsWithoutTheOldViews` |
| Search row and search field | `FoldersTreeTests.search`, `MeetingsAreaDesignTests.theSortKeepsItsNameBesideBothFilters`, `MeetingsAreaDesignTests.aNarrowSearchWithoutAMatchSaysSo` |
| Date range | `MeetingsAreaDesignTests.theSortKeepsItsNameBesideBothFilters`, `MeetingsAreaDesignTests.privacyAndDatesStandInTheSearchRow` |
| Person filter | `MeetingsAreaDesignTests.theSortKeepsItsNameBesideBothFilters`, `MergedMeetingsBrowserTests.personFilterByIdentity`, `MeetingsAreaDesignTests.editPeopleOpensTheMeetingWithItsPeople` |
| Sort chip, sort by and order | `FolderBrowserTests.sortsAllKeysBothWays`, `FolderBrowserTests.headerClicks`, `FoldersOnePageTreeTests.dateSort`, `FoldersOnePageTreeTests.pageOffersTheFunctionsWithoutTheOldViews` |
| Meeting model control | `FoldersOnePageTreeTests.pageOffersTheFunctionsWithoutTheOldViews`, `MeetingModelControllerTests` model menu tests, picture meetings-6 |
| Scope menu and Privacy switch | `FoldersOnePageTreeTests.pageOffersTheFunctionsWithoutTheOldViews`, `MeetingsAreaDesignTests.privacyAndDatesStandInTheSearchRow`, `MeetingsAreaDesignTests.privacyExplainsBeforeToggle` |
| All meetings row | `MeetingsOnePageNavigationTests.meetingsHomeOpensOnePage`, `FoldersOnePageTreeTests.pageOffersTheFunctionsWithoutTheOldViews` |
| Unfiled row | `FoldersTreeTests.closed`, `FoldersOnePageTreeTests.firstUse`, `FoldersOnePageTreeTests.pageOffersTheFunctionsWithoutTheOldViews` |
| New folder, New subfolder and folder menu entries | `FolderMenuTests.theMenuListsItsRowsInOneOrderWithDeleteLast`, `FolderMenuTests.theMenuRowsRunTheirCommands`, `FoldersCommandTests.create predicts then writes one folder with a private dated backup and refuses bad names and parents` |
| Rename folder, Move folder, Move up, Move down and Delete folder | `FolderMenuTests.aFolderCannotMoveIntoItselfOrBelowItself`, `FolderMenuTests.theMenuRowsRunTheirCommands`, `FoldersCommandTests.rename warns with only the filing rule number and refuses a sibling name`, `FoldersCommandTests.delete lists first and confirmation preserves every meeting and recording`, `FoldersCommandTests.reorder changes only folder_order and retries one overwritten write with both backups` |
| Drag a meeting onto a folder or Unfiled, drag a folder to order it | `FolderDragSessionTests.dropAndUndo`, `FolderDragSessionTests.unfiledDrop`, `FolderDragSessionTests.reorder`, `FolderDragSessionTests.sidebarDrop`, `FolderDragSessionTests.emptyFolderDrop` |
| Folder summary with tile, facts, people and newest meetings | `FolderPanelFactsTests.statsFromRows`, `FolderPanelFactsTests.nextFromComingEvent`, `FolderPanelFactsTests.emptyFolderLeavesLinesOut`, `FolderSummaryTests.rollsUpSubfolders`, picture meetings-3 |
| Folder columns Latest, Last meeting, Meetings and Recorded | `FoldersTreeTests.open`, `FoldersTreeTests.showsAll`, `FolderBrowserTests.labels`, `FolderSummaryTests.rollsUpSubfolders` |
| Move, Copy notes, Export and Ask | `MeetingsAreaDesignTests.moveAndAskShowOnce`, `MeetingsAreaDesignTests.askAndItsKeyOpenOneChat`, `MeetingsAreaDesignTests.exportOffersTheFourDocuments`, `FolderMenuTests.theMenuRowsRunTheirCommands` |
| Meeting menu with Open, Copy summary, Rename, Move, Edit people, Delete, Stop, Pause and Discard | `FoldersOnePageTreeTests.pageOffersTheFunctionsWithoutTheOldViews`, `MeetingsAreaDesignTests.keysWorkAtEveryWidth`, `ActionCopyOrderTests.meetingsListOrder` |
| Person faces with card, filter and rename | `MeetingsAreaDesignTests.avatarStackCollapsesToCountUnderWidthPressure`, `MeetingsAreaDesignTests.personCardFocusReturnsToSource`, `MeetingsAreaDesignTests.theSortKeepsItsNameBesideBothFilters`, `MeetingsAreaDesignTests.editPeopleOpensTheMeetingWithItsPeople` |
| State glyphs, badges and match counts of a meeting row | `MeetingsAreaDesignTests.namedMeetingsCarryTheirState`, `MeetingsAreaDesignTests.meetingSearchKeepsBothTotalsAndFocus`, `FoldersOnePageTreeTests.liveGlyphInTree` |
| Path bar, Back, Forward and type to select | `MeetingsOnePageNavigationTests.meetingsHomeOpensOnePage`, `MeetingsOnePageNavigationTests.folderWayInScopes`, `DesignReviewExperimentalTests.compactColumnsTypeSelect`, `PathBarNavigationTests` on the meeting and activity pages |
| Today band, Drop an audio file, Import, templates and iCloud sync | `MeetingsWeekTests` covers the week timeline. `FoldersOnePageTreeTests.pageOffersTheFunctionsWithoutTheOldViews`, `MeetingsAreaDesignTests.emptyLibraryWelcomeStartsAndImports`, `MeetingsListLayoutTests` iCloud sync panel command |
| Multiple choice | `FoldersOnePageTreeTests.pageOffersTheFunctionsWithoutTheOldViews` proves the one page keeps one chosen item |
<!-- /ANCHOR:feature-map -->

Edge case tests for `spec.md`: `FoldersOnePageTreeTests.emptyLibraryWelcomes` for the empty library, `FoldersTreeTests.emptyFolderOpensToNothing` for an empty folder, `FoldersOnePageTreeTests.longFolderNameCutWithTooltip` for a 200 character name, `FoldersTreeTests.manyMeetings` for 2000 meetings, `FoldersTreeTests.deletedOpenFolder` for a deleted open folder, `FoldersOnePageTreeTests.liveGlyphInTree` for a recording meeting, `FoldersTreeTests.storedValues` and `MeetingsOnePageNavigationTests.oldSettingsDecode` for old stored views, `FolderBrowserTests.perFolderMemory` for unreadable stored text and `FoldersOnePageTreeTests.tickRefusedWhenNotesChanged` for a refused tick.

---

Paperwork pass, 2026-12-28: FolderBrowserTests passed in joined-36 tests-72.log, FolderMenuTests in tests-76.log, MeetingsNavigationTests in tests-51.log, MergedMeetingsBrowserTests in tests-62.log and FoldersTreeTests in tests-82.log. The separate Folders page, its Back and All folders way in and the folders-1 drawing are superseded by 037-meetings-one-view, which made this page the Meetings page. PerformanceBudgetTests failed in joined-36-speed, so no budget numbers stand here for T002 or T016. `drawing-check.py check 008` printed no check yet, RESULT: FAILED.

Proof pass, 2026-12-28: the proof suite run in `runs/joined/joined-mtg-proof2` passed for the Folder, Meetings, Calendar, Week, Drag, DesignSystem and Convention suites. The function table map closes T012 and CHK-025. The edge case tests close CHK-022. T002, T016, CHK-020 and the VoiceOver try stay open.

Strict validation, paperwork pass 2026-12-28: `validate.sh --strict --quiet` prints RESULT: PASSED after repair-derived.

<!-- ANCHOR:limitations -->
## Known Limitations

1. The folders keep the sidebar order until a sort is picked, so the drawn order shows.
2. At 1120 points wide the preview is the fluid 284 point panel, so the title and the facts line each take two lines there. The faces stand under the facts and the facts dots end their lines.
3. Phase 003 is not built.
4. The removal did not wait for passing suites. No suite ran.
5. The empty library on Desk draws the merged pane without a folder column. Folder creation stays in the actions and folder choice in the sidebar and the path. The Folders page shows its tree in an empty library.
<!-- /ANCHOR:limitations -->

---
