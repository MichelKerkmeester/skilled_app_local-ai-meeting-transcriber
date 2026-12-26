---
title: "Feature Specification: Phase 9: Folders drag target"
description: "Dragging a meeting or a folder shows a faint source, a plate under the pointer, one clear target, spring opening, Escape and a closed hand."
trigger_phrases:
  - "folders drag target"
  - "phase 9 folders drag target"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Phase 9: Folders drag target

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, operator note of round 4 |
| **Status** | In Progress |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 9 of 33 |
| **Predecessor** | 008-folders-in-one-list |
| **Successor** | 010-search-panel |
| **Handoff Criteria** | A drag in the tree ends in the same stored result as before and leaves no state behind |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 9** of the Build the approved page layouts specification.

**Scope Boundary**: Dragging meetings and folders in the tree of phase 8 and onto the sidebar folders. It does not change what a drop stores.

**Dependencies**:
- Phase `008-folders-in-one-list` is built
- The hand cursor owner of packet `140-drag-hand-cursor`

**Deliverables**:
- A faint source row and a plate under the pointer
- One lit target with words for what a drop does
- Spring opening of a closed folder and a clean Escape
- A closed hand for the whole drag
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The operator wrote in round 4 of the layout proposals: "Make sure during draggin os cursor shows closed hand". Round 5 approved Folders without a note on 2026-12-26.

### Problem Statement
On the Meetings page a meeting row and a folder row start a drag, but no row of the page lights up as the target, nothing says what a drop will do, a closed folder does not open under a held drag and the pointer stays as macOS draws it. Only the sidebar rows publish a target and only the folder grip of the sidebar claims the closed hand.

### Purpose
A person who drags sees what is held, where it goes and what will happen, and the pointer is a closed hand until the drag ends.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Run from the repository root at `52b693e8a`.

```text
$ grep -n 'sidebar { drag.target' app/native/sources/native-app/design-system/organisms/sidebar-view.swift
2327:        if sidebar { drag.target = folderID }

$ grep -n 'cursorHandle: cursorHandle' app/native/sources/native-app/design-system/organisms/sidebar-view.swift
1316:                        appState.folderDrag.begin(.folder(folder.id), cursorHandle: cursorHandle)

$ grep -c 'dragHandCursor\|beginSystemDrag\|cursorHandle' app/native/sources/native-app/meetings-view.swift app/native/sources/native-app/meetings-row-shell.swift
app/native/sources/native-app/meetings-view.swift:0
app/native/sources/native-app/meetings-row-shell.swift:0

$ grep -rn 'springLoad\|spring-load\|springOpen' app/native/sources/native-app | wc -l | tr -d ' '
0

$ grep -n 'activeHandle == identifier, systemDragHandle == nil' app/native/sources/native-app/design-system/atoms/drag-hand-cursor.swift
159:        guard activeHandle == identifier, systemDragHandle == nil else { return }
```

Only the sidebar sets a drop target. The two page files never claim the hand. No spring opening exists. The hand cursor owner does not set the pointer again during a system drag, so macOS may replace the hand.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Dim the source row while it is dragged and show a plate with its glyph and name at the pointer
- Light exactly one target: an outline for a meeting and a line between rows for a folder
- Open a closed folder that the pointer rests on during a drag
- End cleanly on Escape, on a drop outside and on a lost window
- Show the closed hand for the whole drag from the page and from the sidebar

### What changes for the person
- A drag on the page now shows its target, where nothing showed before.
- The pointer becomes a closed hand during a drag. Rows show no open hand at rest, as packet `140-drag-hand-cursor` decided.
- The plate loses the grip dots and shows the glyph of what is held.
- The action bar says Drop to move and Cancel with esc while a drag runs, then returns.

### Where every present feature lives

| Feature today | Place in the new layout |
|---|---|
| Drag a meeting onto a folder or onto Unfiled | Same result, now with a lit target |
| Drag a folder onto a sibling to reorder | Same result and same rule, shown as a line between rows |
| Drag a folder onto a folder at another level | Refused as today, with the reason in words |
| Drag a meeting or folder onto the sidebar tree | Unchanged, the same drag |
| Drag an empty folder state target for a meeting | Unchanged |
| Move to folder, Move up and Move down without a pointer | Unchanged in the menus and Actions |
| Undo of a move with its notice and Command Z | Unchanged |
| Drop an audio file onto the page | Unchanged |

### Out of Scope
- A new move of a folder into a folder by drag, because today's rule orders siblings
- Dragging several meetings at once, because the browser has no multiple choice
- Dragging out of the app
- An open hand on rows at rest

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/meetings-view.swift` | Modify | Target on page rows, spring opening, the drag words in the action bar |
| `app/native/sources/native-app/design-system/organisms/sidebar-view.swift` | Modify | The drag session, the drop delegate, the plate and the words of a target |
| `app/native/sources/native-app/meetings-row-shell.swift` | Modify | A meeting row starts the drag with its hand claim and dims |
| `app/native/sources/native-app/design-system/atoms/drag-hand-cursor.swift` | Modify | Keep the closed hand during a system drag |
| `app/native/tests/transcriber-tests/meetings-folder-browser-tests.swift` | Modify | Target, words, spring and end of drag |
| `app/native/tests/transcriber-tests/drag-hand-cursor-tests.swift` | Modify | The system drag keeps the closed hand |
| `app/native/tests/transcriber-tests/meetings-state-shots.swift` | Modify | Pictures of a drag |
| `app/design-system/README.md` | Modify | The drag state of the tree |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/design-system/organisms/sidebar-view.swift
app/native/sources/native-app/design-system/atoms/drag-hand-cursor.swift
app/native/sources/native-app/meetings-row-shell.swift
app/native/sources/native-app/meetings-view.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables. A new requirement takes the highest REQ id plus one. The criteria that decide closing stand in `acceptance-criteria.md`.

### What the Drawing Shows

- The dragged meeting stays in its place at a lower strength.
- A plate with the waveform glyph and the title hangs at the pointer.
- One folder row has an outline in the info blue and a faint fill, and its date cells read Drop here to move. A dragged folder shows a line between rows in place of the outline.
- The pointer is a closed hand.
- The top bar reads Drop to move and Cancel with esc.
- The preview shows the dragged meeting.

### P0 - Blockers (MUST complete)

| ID | Requirement | Check |
|---|---|---|
| REQ-001 | From the start of a drag of a meeting or folder to its end, the source row shows at `opacityMedium` and a plate with the glyph and name follows the pointer. A long name ends in dots inside the plate. | Picture run and `FolderBrowserTests` print `issues 0` |
| REQ-002 | Exactly one target shows. A meeting over a folder or Unfiled lights that row with an info blue outline and its date and time cells read "Drop here to move". A folder over a sibling keeps today's rule of order among siblings and shows a line between rows where it will land, with no outline and no move inside. A row that refuses shows neither and says why in the same cells, such as "Already in this folder". | `FolderBrowserTests` and `FolderMenuTests` print `issues 0` |
| REQ-003 | The pointer is a closed hand for the whole drag from a page row, a page folder or a sidebar row, also over targets and refusals. The arrow returns after a drop, Escape, a drop outside, a lost window or a view that goes away. | `DragHandCursorTests` prints `issues 0`, and the operator sees the hand in the installed app |
| REQ-004 | A drop stores exactly what it stores today. A refused drop stores nothing. The undo notice and Command Z work as today. | `FolderBrowserTests` prints `issues 0` with a store of its own |
| REQ-005 | Escape during a drag cancels it, gives back the rows at full strength, clears the target and the bar words and does not also run the page Escape. | `FolderBrowserTests` prints `issues 0`, tried by the operator |
| REQ-012 | The first step is a trial of the system drag under a real pointer. If the closed hand does not hold, the page runs a drag of its own with the same drops, the sidebar drop included. | The result of the trial stands in `implementation-summary.md` |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Check |
|---|---|---|
| REQ-006 | A closed folder that holds the pointer for `TranscriberBrowserMetrics.hoverDelay` opens. A folder opened this way closes again after the drop unless the drop went into it or into a folder inside it. Leaving the row before the delay does nothing. | `FolderBrowserTests` prints `issues 0` |
| REQ-007 | While a drag runs the action bar reads "Drop to move" and "Cancel" with the esc key cap, and returns to its normal words after. | Picture run prints `issues 0` |
| REQ-008 | Keyboard and VoiceOver move without a drag through Move to folder, Move folder, Move up and Move down, and each result is announced. A drag target is announced too, such as Place before a folder. | `FolderBrowserTests` prints `issues 0`, tried with VoiceOver |
| REQ-009 | Reduce Motion: a folder opens and the target lights with no animation. With motion on, opening uses the reveal duration of the motion tokens. | `FolderBrowserTests` prints `issues 0` |
| REQ-010 | Fluid scale: outline, words, plate and indent use rem tokens and ladder steps and follow the window width. The words stay readable from 520 to 1920 points at 100, 150 and 200 percent. Where the date and time cells are folded, the words stand after the folder name. | `FolderBrowserTests` sweeps the widths and prints `issues 0`, pictures at three zoom steps |
| REQ-011 | A drag redraws only the source row, the target row and the bar. Scrolling while dragging near an edge costs no more than a scroll today. | `PerformanceBudgetTests` prints `issues 0` and a counter test shows the rows redrawn |
| REQ-013 | The sidebar uses the same plate, as the drag preview and as its destination chip. | Picture run prints `issues 0` |
| REQ-014 | Pictures, the design system page, the catalog, the playbook and the changelog are true. | The picture run writes the new names and the checkers print `violations=0` |
| REQ-015 | Blocks the phase: the built page matches its approved drawings `folders-2` in `../mockups/approved/`. Each state is drawn from the app at the size of the drawing with the same invented content, laid beside the drawing and judged by a reviewer who did not build it. A difference is repaired and drawn again, or accepted with a reason and its source. The operator sees the pairs and answers. | `python3 ../scripts/drawing-check.py check 009` prints `RESULT: PASSED` |
| REQ-016 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: A drag from the page shows the plate, one target and the closed hand, and ends with no state left.
- **SC-002**: Every drop rule of today passes unchanged.
- **SC-003**: The operator sees the closed hand in the installed version.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | macOS replaces the pointer during a system drag | High | Try first under a real pointer. If the hand does not hold, the page runs its own drag and the sidebar drop is rebuilt on it |
| Risk | An own drag loses the drop onto the sidebar | High | Keep the system drag unless the trial fails, then hit test the sidebar rows too |
| Risk | A stuck target or hand after an odd ending | Medium | One owner clears both and each ending has a test |
| Dependency | Phase `008-folders-in-one-list` | High | Build it first |
| Dependency | Packet `140-drag-hand-cursor` | Low | Its owner is reused |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: A change of target redraws at most the old and the new row and the bar.

### Security

- **NFR-S01**: The drag carries no title or text outside the app. The provider stays visible to the own process only.

### Reliability

- **NFR-R01**: Every ending clears source, target, hand claim and spring timers.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- A drop on the folder the meeting is already in does nothing and says so.
- A target folder deleted during the drag asks for another folder as today.
- A drag that leaves the window and comes back keeps one target.
- A window that loses the keyboard ends the hand claim.
- The list scrolls under a drag at its edges and the target follows the row under the pointer.
- A meeting that records can be moved as today.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 15/25 | Target, plate, spring and cursor |
| Risk | 18/25 | Pointer control during a system drag |
| Research | 9/20 | What the system allows for the hand |
| **Total** | **42/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

None. No question of this phase is open.

### Decisions of the Planner

- The trial under a real pointer comes first and a drag of its own is the fallback, because only a person can see whether macOS keeps the hand.
- A folder dropped on a folder keeps today's rule of order among siblings and a line between rows shows it, so feedback changes and the stored result does not. No move inside is added.
- Folders that sprang open close after the drop unless the drop went into them, so the list goes back to how the person left it.
- The sidebar uses the same plate, so one drag looks the same everywhere.
<!-- /ANCHOR:questions -->

---
