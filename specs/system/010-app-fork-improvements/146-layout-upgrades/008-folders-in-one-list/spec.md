---
title: "Feature Specification: Phase 8: Folders in one list"
description: "A Folders page in which folders open in place in one list, and then the removal of the Icons, List and Columns views of Meetings as the last step."
trigger_phrases:
  - "folders in one list"
  - "phase 8 folders in one list"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Phase 8: Folders in one list

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, approved drawing of the operator |
| **Status** | Planned |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 8 of 33 |
| **Predecessor** | 007-calendar-week-and-month by number. Built after 030-meetings-desk-and-cards and 003-meetings-timeline-view |
| **Successor** | 009-folders-drag-target |
| **Handoff Criteria** | The Folders page works, Icons, List and Columns are gone and every other function has its place, so phase 9 can improve the drag |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 8** of the Build the approved page layouts specification.

**Scope Boundary**: A new Folders page, reached from the Meetings page and from a folder in the sidebar. As the last step the Icons, List and Columns views of Meetings are removed with the columns folder browser and the All meetings row. The drop target and the closed hand belong to phase 9.

**Dependencies**:
- Phase `001-shared-page-parts` is built
- Phase `030-meetings-desk-and-cards` is built before this one. It gives Desk and Cards, the open task count per meeting and the safe write for ticking a task
- Phase `003-meetings-timeline-view` is built before this one, so the views that stay are all there before the old ones go

**Deliverables**:
- A Folders page in which folders open in place with their folders and meetings
- A labelled entry All folders on the Meetings page and a sidebar folder that opens the page
- Columns for tasks, people, date, time and length
- A preview in which a task can be ticked and an Open meeting button
- A Meetings page with Desk, Cards and Timeline and no Icons, List or Columns
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The operator first asked for better proposals for folders (round 1: "Need new better proposals"). Round 2 chose proposal A. Round 4 noted "Improve design make more consistent and balanced, details etc Check sk code frontend and apply good design principles". Round 5 approved Folders without a note on 2026-12-26. Asked on 2026-12-26 what happens to Icons, List and Columns of Meetings, the operator answered "Remove them" ("They go once the new views and the Folders page work. You lose the icon grid and browsing folders in columns.").

### Problem Statement
Today a person sees folders in three views. The list view unfolds only folders, so the meetings of a folder stay out of sight until the folder is opened as its own place. The columns view shows them but moves sideways with each level. No view has a column for open tasks. Once Desk, Cards, Timeline and a Folders page exist, the three old views do the same work a second time.

### Purpose
A person opens folders where they stand and reads the folders and meetings of all of them in one list with the same columns, with the chosen meeting beside it. Meetings then has one set of views and nothing else is lost but the icon grid and browsing in columns.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Run from the repository root at `89cbdfb1f`.

```text
$ grep -n 'case icons, list, columns' app/native/sources/native-app/meetings-list-layout.swift
1718:    case icons, list, columns

$ grep -n 'case name, latest, lastMeeting, meetings, recorded, people' app/native/sources/native-app/meetings-list-layout.swift
2058:    case name, latest, lastMeeting, meetings, recorded, people

$ grep -n '@State private var folderExpanded' app/native/sources/native-app/meetings-view.swift
432:    @State private var folderExpanded: Set<Int64> = []

$ grep -c 'folderExpanded = \[\]' app/native/sources/native-app/meetings-view.swift
4

$ sed -n '/struct FolderMeetingRow/,/^}/p' app/native/sources/transcriber-core/storage-models.swift | grep 'public let'
    public let id: Int64
    public let title: String
    public let startTime: String
    public let durationSeconds: Double
    public let folderID: Int64?

$ grep -n 'controller.openFolderBrowser(.folder(folder.id))' app/native/sources/native-app/design-system/organisms/sidebar-view.swift
1019:                                controller.openFolderBrowser(.folder(folder.id))

$ grep -rn 'All folders' app/native/sources/native-app | wc -l | tr -d ' '
0

$ grep -n 'static let storageKey = "meetings.folderBrowser' app/native/sources/native-app/meetings-list-layout.swift
1846:    static let storageKey = "meetings.folderBrowser.v1"

$ grep -n 'TranscriberShortcut("[123]", \[.control, .command\])' app/native/sources/native-app/meetings-list-layout.swift
1739:        case .icons: return TranscriberShortcut("1", [.control, .command])
1740:        case .list: return TranscriberShortcut("2", [.control, .command])
1741:        case .columns: return TranscriberShortcut("3", [.control, .command])

$ grep -n 'onDrag {\|onDrop(of: \[FolderDragSession' app/native/sources/native-app/meetings-view.swift
2251:                .onDrop(of: [FolderDragSession.type], isTargeted: nil) { _ in
3721:                    .onDrag {
3726:                    .onDrop(of: [FolderDragSession.type], delegate: FolderDropDelegate(
3730:            content().onDrop(of: [FolderDragSession.type], delegate: FolderDropDelegate(

$ grep -rlw 'TranscriberTileGrid' app/native/sources/native-app
app/native/sources/native-app/meetings-view.swift
app/native/sources/native-app/design-system/organisms/tile-grid.swift

$ ls app/design-system/components/columns-browser app/design-system/components/folder-tile app/design-system/components/tile-grid
app/design-system/components/columns-browser:
columns-browser.png
meetings-folder-browser.swift
README.md

app/design-system/components/folder-tile:
folder-tile.png
meetings-folder-browser.swift
README.md

app/design-system/components/tile-grid:
README.md
tile-grid.png
tile-grid.swift
```

There are three views. The list columns are Name, Latest, Last meeting, Meetings, Recorded and People. Open folders are view state and four places of the code empty it. A meeting row carries no open task count. A sidebar folder opens the present browser and nothing is named All folders. The picked view, sort and icon size of each place are stored as one JSON text under one key. Control Command 1, 2 and 3 pick the three views. The present page starts the drag of a meeting or a folder and takes the drop. Only the Meetings view uses the tile grid.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Add a Folders page titled All folders with a Back link to Meetings
- Reach it from a labelled entry All folders on the Meetings page and from a folder in the sidebar
- Show folders and meetings in one tree with guide lines and one step of indent per level
- Draw the columns Name, Tasks, People, Date, Time and Length, the same at every depth
- Show the two newest meetings of an open folder and a row that shows the older ones
- Draw the preview with its sections, ticking of tasks and an Open meeting button, and keep the folder summary for a chosen folder
- Carry the present drag and drop of meetings and folders onto the Folders page
- As the last step, after phases 030 and 003 and the Folders page work, remove Icons, List and Columns, the columns folder browser and the All meetings row and delete the code, tests and design entries only they used

### What changes for the person
- The icon grid goes, with its folder tiles and its icon size slider.
- Browsing folders in columns goes. Folders open in place on the Folders page.
- A person who had picked Icons, List or Columns for a place sees Desk there. The stored sort is kept.
- Control Command 1, 2 and 3 do nothing. Desk, Cards and Timeline keep Control Command 4, 5 and 6.
- The list view goes, with its columns Latest, Meetings and Recorded. A folder row of the Folders page shows count and total length and its newest meetings show when it opens.
- The All meetings row goes. The Meetings page itself shows all meetings.
- The search row, sort chip, scope menu, Privacy switch, date menu and model control of the old views are reached at the places in the table.
- A folder in the sidebar opens the Folders page with that folder open, where it opened the browser at that folder before.
- The Meetings page gets an entry All folders.
- On the Folders page a double click or Return on a folder opens it in place. Open folder in its menu still opens it as its own place.

### Where every present feature lives

| Feature today | Place in the new layout |
|---|---|
| Icon grid, folder tiles and icon size slider | Removed, accepted by the operator |
| Columns folder browser and the folder column beside a list | Removed, accepted by the operator. The Folders page opens folders in place |
| View menu entries Icons, List and Columns, in the Views button of the switch and in Actions, and Control Command 1, 2 and 3 | Removed. Desk, Cards and Timeline stay in the switch and in Actions with Control Command 4, 5 and 6. The keys 1, 2 and 3 are not given a new use. The menu bar of the app has no view entry |
| Search row and search field | Search field of the page bar in Desk, Cards and Timeline. Search row of the Folders page |
| Date range | Filter button of the page bar and Actions, with a chip with a cross |
| Person filter | Chip with a cross in the page bar, set from a face |
| Sort chip, sort by and order | Filter menu and Actions on Meetings. Name, People, Date and Length heads and Actions on the Folders page. Every present sort key stays, Meetings and Recorded too |
| Meeting model control | Actions row Transcription models and the folded strip line, both on Meetings |
| Scope menu and Privacy switch | Filter menu. While Privacy is on a Privacy chip stands in the page bar |
| All meetings row | The Meetings page and All meetings in the Filter menu |
| Unfiled row | Unfiled on the Folders page and in the Filter menu |
| New folder (button, Actions, folder menu New folder and New subfolder) | Button at the top right of the Folders page, its Actions, the folder menu and Actions on Meetings |
| Rename folder, Move folder, Move up, Move down, Delete folder with its confirmation | Folder menu on the Folders page and in the sidebar |
| Drag a meeting onto a folder or Unfiled, drag a folder to order it | Folders page and sidebar, with the present rules. Rows and cards of Desk and Cards drag too |
| Folder summary with tile, facts, people and newest meetings | Preview of the Folders page, when a folder row is chosen |
| Folder columns Latest, Last meeting, Meetings and Recorded of the list view | Newest meetings of an open folder and of its preview, Date and Time, the count beside the name and Length |
| Move, Copy notes, Export and Ask | Actions, right click and their keys on both pages |
| Meeting menu with Open, Copy summary, Rename, Move to folder, Edit people, Delete, Stop, Pause and Discard | Right click and Actions, unchanged |
| Person faces with card, filter and rename | People column, the Desk reading area and cards |
| State glyphs, badges and match counts of a meeting row | Name column, Desk rows and cards |
| Path bar, Back, Forward, type to select | Unchanged, Back returns to the page before |
| Today band, Drop an audio file, Import, templates, iCloud sync | Unchanged on Meetings. A file can also be dropped on the Folders page |
| Multiple choice | The browser has none today and this phase adds none |

### Out of Scope
- Changing how Desk, Cards or Timeline work
- A new drop target, spring opening and the closed hand, which are phase 9
- New folder kinds, colors or icons
- Folder information beyond the present summary

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/folders-page.swift` | Create | The Folders page: header, search row, tree, preview, keys and the present drag and drop |
| `app/native/sources/native-app/meetings-list-layout.swift` | Modify | Tree rows and columns. Then removal of the modes icons, list and columns, of FolderIconSize, FolderTileTier, FolderGridFit, FolderBrowserColumn, FolderListColumn, the grid keys, the width default and the column widths |
| `app/native/sources/native-app/meetings-view.swift` | Modify | The entry All folders. Then removal of the icon grid, the list and columns panes, the Views button, the icon size control, the view actions and the All meetings row |
| `app/native/sources/native-app/meetings-page-shells.swift` | Modify | Removal of the column and grid shells and the icon size input |
| `app/native/sources/native-app/app-state.swift` | Modify | The Folders page as a navigation state with its open folders |
| `app/native/sources/native-app/controller.swift` | Modify | Open the Folders page and keep it in the page history |
| `app/native/sources/native-app/design-system/organisms/meetings-folder-browser.swift` | Modify | Tree row with guide lines. Then removal of FolderTile, FolderTileLabel, FolderTileMeta, FolderBrowserListRowView, FolderBrowserColumnRow, TranscriberBrowserColumns and TranscriberBrowserPanes |
| `app/native/sources/native-app/design-system/molecules/browser-metrics.swift` | Modify | Removal of the widths that only the columns and the list used |
| `app/native/sources/native-app/design-system/organisms/sidebar-view.swift` | Modify | A folder opens the Folders page |
| `app/native/sources/native-app/design-system/organisms/tile-grid.swift` | Delete | The tile grid. If the Cards view of phase 030 uses its direction or layout type, those move to its layout file first |
| `app/design-system/components/columns-browser/README.md` | Delete | The whole folder with its picture and source copy |
| `app/design-system/components/folder-tile/README.md` | Delete | The whole folder with its picture and source copy |
| `app/design-system/components/tile-grid/README.md` | Delete | The whole folder with its picture and source copy |
| `app/design-system/components.json` | Modify | Drop the three entries and regenerate the design page |
| `app/design-system/README.md` | Modify | The tree row. Drop the removed parts |
| `app/design-system/DESIGN.md` | Modify | Drop the removed parts |
| `app/design-system/components/avatar-stack/README.md` | Modify | Drop the mentions of the old views |
| `app/design-system/components/path-bar/README.md` | Modify | Drop the mentions of the old views |
| `app/design-system/components/slider/README.md` | Modify | The slider stays for the Dictionary page |
| `app/feature-catalog/meetings-library/folder-browser.md` | Modify | The Folders page and the views that stay |
| `app/feature-catalog/meetings-library/meetings-screen.md` | Modify | The views that stay |
| `app/manual-testing-playbook/meetings-library/folder-browser.md` | Modify | Steps |
| `app/manual-testing-playbook/meetings-library/meeting-folders.md` | Modify | Steps |
| `app/native/tests/transcriber-tests/meetings-folder-browser-tests.swift` | Modify | Rows, columns and keys. Old stored values. Tests of the removed views go |
| `app/native/tests/transcriber-tests/meetings-navigation-tests.swift` | Modify | The ways into the page and back |
| `app/native/tests/transcriber-tests/path-bar-navigation-tests.swift` | Modify | No icon, list or column view |
| `app/native/tests/transcriber-tests/meetings-area-design-tests.swift` | Modify | Tests of the removed rows go |
| `app/native/tests/transcriber-tests/today-band-tests.swift` | Modify | No removed view mode |
| `app/native/tests/transcriber-tests/meetings-list-layout-tests.swift` | Modify | Tests of tiles and column panes go |
| `app/native/tests/transcriber-tests/window-resize-meetings-lists-tests.swift` | Modify | The views that stay |
| `app/native/tests/transcriber-tests/design-review-experimental-tests.swift` | Modify | No removed view mode |
| `app/native/tests/transcriber-tests/inline-table-tests.swift` | Modify | Cases on the old folder list columns go |
| `app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift` | Modify | Renders of the removed parts go |
| `app/native/tests/transcriber-tests/meetings-state-shots.swift` | Modify | Pictures of the states |
| `app/native/tests/transcriber-tests/performance-budget-tests.swift` | Modify | A step that opens a folder in place. Steps of removed views go |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/meetings-list-layout.swift
app/native/sources/native-app/meetings-view.swift
app/native/sources/native-app/design-system/organisms/meetings-folder-browser.swift
app/native/sources/native-app/design-system/organisms/sidebar-view.swift
app/native/sources/native-app/controller.swift
app/native/sources/native-app/meetings-page-shells.swift
app/native/sources/native-app/design-system/organisms/tile-grid.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables. A new requirement takes the highest REQ id plus one. The criteria that decide closing stand in `acceptance-criteria.md`.

### What the Drawing Shows

- A header with a Back link to Meetings, the title All folders, the count of meetings with their total length and a New folder button at the right.
- A column head with Name at the left and Tasks, People, Date, Time and Length at the right.
- Rows in this order at the top level: Unfiled, then the folders in the sort order. A folder row has an arrow, a folder glyph, the name, its count and the date and time of its newest meeting.
- Under an open folder: its folders, then its meetings newest first, then a row "Show 4 older meetings" when more exist. Each level steps in and has a guide line.
- A meeting row has the waveform glyph, the title, a tag such as "2 open", up to three faces, the date, the time and the length.
- The chosen row has a plate. The preview at the right shows the title, one line of date, time, length and folder and the faces. Below stand Summary, Decisions and Action items with checkboxes, due dates and owners. An Open meeting button stands at the foot.
- The top bar says Folders and offers Open meeting with Return and Actions with Command K.

### P0 - Blockers (MUST complete)

| ID | Requirement | Check |
|---|---|---|
| REQ-001 | The Meetings page shows a labelled entry All folders in every view that opens the Folders page. A folder in the sidebar opens the same page with that folder and the folders above it open, the folder chosen and in view. The Back link Meetings and Command Left bracket return. | `MeetingsNavigationTests` prints `issues 0` |
| REQ-002 | A folder opens in place. Its arrow shows right when closed and down when open. An open folder shows its folders, then its meetings newest first, one indent step deeper with a guide line per level. Several folders can be open at once. | `FolderBrowserTests` prints `issues 0` for the rows of an invented tree |
| REQ-003 | The top level lists Unfiled first and then the folders in the sort order. A search shows matches in the same tree and opens the folders that hold them. | `FolderBrowserTests` prints `issues 0` |
| REQ-004 | Name, Tasks, People, Date, Time and Length stand in the same columns at every depth. A folder row shows name, count, date, time and total recorded length. A meeting row shows every column it has a value for. | Picture run and `FolderBrowserTests` print `issues 0` |
| REQ-005 | An open folder shows its two newest meetings and a row that reads "Show N older meetings" (singular for one). Pressing it shows all of them. The count of the folder row is unchanged. | `FolderBrowserTests` prints `issues 0` |
| REQ-006 | Tasks shows the open tasks of a meeting as a tag such as "2 open" and nothing when there are none or the count is not yet read. The number comes from the open count of phase 030, so Desk, Cards and this page agree. The list never waits for it and no read runs on the main thread. | `FolderBrowserTests` prints `issues 0` and `PerformanceBudgetTests` prints `issues 0` |
| REQ-007 | The removal is the last step and its own commit. It starts only when the suites of phases 030 and 003 and of the Folders page pass. After it Meetings offers Desk, Cards and Timeline, and no Icons, List, Columns, columns folder browser, folder column or All meetings row. | `FolderBrowserTests` prints `issues 0` and `grep -rnw TranscriberBrowserColumns app/native/sources` finds nothing |
| REQ-008 | Every function of the old views except the icon grid and column browsing stands where the table in Scope says. | `FolderBrowserTests` and `FolderMenuTests` print `issues 0` |
| REQ-009 | A task can be ticked in the preview. It uses the safe write of phase 030: `MeetingNotesCheckbox.toggled` saved through `updateMeetingNotes` with the earlier text as guard. A refused save keeps the stored text and says so. The row count follows at once. | Tests with a store of their own print `issues 0` |
| REQ-018 | A stored pick of Icons, List or Columns is read as no pick. The place opens in Desk, its stored sort is kept, the stored icon size is ignored and nothing is reset. | `FolderBrowserTests` prints `issues 0` with a stored text that holds all three old values |
| REQ-019 | No Actions row, button or key leads to a removed view. Control Command 1, 2 and 3 do nothing and Control Command 4, 5 and 6 open Desk, Cards and Timeline. | `FolderBrowserTests` and `TranscriberActionPanelTests` print `issues 0` |
| REQ-020 | The Folders page takes the present drag and drop before anything is removed: a meeting onto a folder or Unfiled and a folder onto a sibling to order it. | `FolderBrowserTests` and `FolderMenuTests` print `issues 0` |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Check |
|---|---|---|
| REQ-021 | Every file and part named in Files to Change as removed is gone and nothing refers to it. | The build passes and the checkers print `violations=0` |
| REQ-010 | The preview of a meeting shows title, the line of date, time, length, folder and template, faces and the notes as the reading area of phase 030 draws them, and an Open meeting button at its foot. A copy button stays beside the title. A chosen folder shows the folder summary. | Picture run and `FolderBrowserTests` print `issues 0` |
| REQ-011 | A double click on a folder opens or closes it in place. Open folders stay open when the person leaves the page and comes back while the app runs. | `FolderBrowserTests` prints `issues 0` |
| REQ-012 | Keyboard: Up and Down walk every row, Right opens a folder, Left closes it or goes to its folder, Return opens a meeting or opens and closes a folder, Command Left bracket and Right bracket step history, type to select and every shortcut of a meeting work. A choice inside a closed folder moves to the folder. | `FolderBrowserTests` prints `issues 0` |
| REQ-013 | VoiceOver reads a folder as name, count, newest date and open or closed, and a meeting as title, open tasks, people, date, time and length with its depth. The arrow, the checkboxes and Open meeting are named. | `FolderBrowserTests` prints `issues 0` for the labels, tried by the operator with VoiceOver |
| REQ-014 | Fluid scale: the page follows the window width with rem tokens, the size ladder and `TranscriberFluidLength`. Nothing is cut from 520 by 600 to 1920 points wide at 100, 150 and 200 percent. In a narrow window the preview leaves first, then the columns fold in this order: Tasks, People, Length, Time, Date. The name and the tree stay. | `FolderBrowserTests` sweeps the widths and prints `issues 0`, pictures at three zoom steps |
| REQ-015 | Opening a folder, typing in the search and scrolling cost no more than the same steps in the list view today. Opening a folder in place reads nothing from the store. | `PerformanceBudgetTests` prints `issues 0` with the numbers before and after |
| REQ-016 | The empty library, an empty folder, a search with no result and long names each have their state. A long name ends in dots and its full text shows in a tooltip. | Picture run prints `issues 0` |
| REQ-017 | Pictures of the states, the design system page, the catalog, the playbook and the changelog are true. | The picture run writes the new names and the checkers print `violations=0` |
| REQ-022 | Blocks the phase: the built page matches its approved drawings `folders-1` in `../mockups/approved/`. Each state is drawn from the app at the size of the drawing with the same invented content, laid beside the drawing and judged by a reviewer who did not build it. A difference is repaired and drawn again, or accepted with a reason and its source. The operator sees the pairs and answers. | `python3 ../scripts/drawing-check.py check 008` prints `RESULT: PASSED` |
| REQ-023 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: Three folders open at once show their meetings in one list without a sideways move.
- **SC-002**: Every row of the feature table in Scope works.
- **SC-003**: The budget numbers before and after stand in the implementation summary.
- **SC-004**: The operator ticks a task in the preview in the next installed version.
- **SC-005**: Meetings shows Desk, Cards and Timeline only and every row of the table has a passing test or trial.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | A function goes with the old views unnoticed | High | Removal is last, is its own commit and each row of the table is tested first |
| Risk | Removed code is still used by a new view | Medium | The build and a search of each name prove it |
| Risk | Ticking overwrites notes edited meanwhile | High | Save only against the earlier text |
| Risk | Meetings inside many open folders make a long list | Medium | Two per folder and lazy rows |
| Dependency | Phase `030-meetings-desk-and-cards` | High | Build it first. It gives Desk, Cards, the open count and the safe write |
| Dependency | Phase `003-meetings-timeline-view` | High | Build it before the removal |
| Dependency | Phase `001-shared-page-parts` | High | Build it first and use its tag, face and column parts |
| Dependency | Packet `144-resizable-panels` | Low | The preview takes a chosen width if that packet is built |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: Opening a folder in place builds only the rows of that folder and redraws no other row.

### Security

- **NFR-S01**: A tick writes to the local library only. No note text is logged.

### Reliability

- **NFR-R01**: A stored sort that is missing or unknown gives the default sort.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- An empty library shows the present first state.
- A folder with no meetings and no folders opens to nothing and keeps its count of 0.
- A folder name of 200 characters is cut with a tooltip.
- 2000 meetings in one folder show two until the older row is pressed, and then only visible rows are drawn.
- A folder deleted while it is open leaves the list and its meetings appear under Unfiled.
- A meeting that records shows its live glyph in the tree.
- A place stored as Columns opens in Desk with the stored sort.
- A stored text that cannot be read gives the defaults, as today.
- A tick while the meeting page of the same meeting is open is refused if the text changed.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 23/25 | A new page and the removal of three views |
| Risk | 20/25 | Lost functions, a write path, navigation and speed |
| Research | 6/20 | Read in the code |
| **Total** | **49/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

None. No question of this phase is open.

### Decisions of the Planner

- This is the Folders page. It is reached by the entry All folders on the Meetings page and by a folder in the sidebar, because the drawing shows a page of its own with a way back to Meetings.
- Icons, List and Columns are removed, the answer of the operator to the structured question of 2026-12-26. The All meetings row goes with them because it is a row of those views.
- The removal is the last step and its own commit, so a missing function can be found while the old view still stands and the removal can be taken back alone.
- Control Command 1, 2 and 3 get no new use, so a learned key never opens something unexpected.
- A folder row shows its total length in the Length column although the drawing leaves it empty, because the list view shows that figure today and it must not be lost.
- The present drag and drop moves to the Folders page in this phase, because the old views carry it and phase 9 comes later.
- The search row of the Folders page stays although the drawing does not show it, because a drawing that leaves a function out does not remove it.
- An open folder shows two meetings before "Show older", as drawn.
- Open folders stay open, so a person who comes back finds the page as they left it.
- A double click opens a folder in place, because the page exists to open folders where they stand. Return does the same so keyboard and pointer agree.
- The open task count and the ticking come from phase 030, so two pages never disagree and notes have one safe write.
<!-- /ANCHOR:questions -->

---
