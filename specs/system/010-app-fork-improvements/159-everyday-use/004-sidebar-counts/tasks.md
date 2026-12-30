---
title: "Tasks: Counts beside the page names in the sidebar"
description: "Ordered tasks so that the names carry their count, and the arrows stand on one line at the right edge."
trigger_phrases:
  - "counts beside the page names in the sidebar tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Counts beside the page names in the sidebar

<!-- SPECKIT_LEVEL: 1 -->
---

<!-- ANCHOR:notation -->
## Task Notation

| Prefix | Meaning |
|--------|---------|
| `[ ]` | Pending |
| `[x]` | Completed |

**Task Format**: `T### Description (file path). Verify: <check>`.
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 Read the present behaviour and draw it (`app/native/sources/native-app/design-system/organisms/sidebar-view.swift`). Verify: a test or a picture shows it. Proof: before pictures `L/live/side/shots/before-*.png` drawn by run `s1b-before` on the old code; both repairs of the second round failed first on the old sources (`L/live/side/failing-first-2.txt`: 5 failing assertions on the old code, 0 on the repaired code).
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T002 REQ-001: No folder under Meetings shows a count, at any depth (`app/native/sources/native-app/design-system/organisms/sidebar-view.swift`). Verify: A test over folders with subfolders. Proof: `SidebarCountsTests.folderRowsDrawNoCount` reads the folder row source over the tree and passed in run `joined-side-4` (33 suites, 482 tests, rc=0); pictures `23sd-counts-tree-open`/`tree-closed` show no folder count.
- [x] T003 REQ-002: Calendar, Meetings, People, Dictionary, Templates and Dictations show an existing count directly after the name (`app/native/tests/transcriber-tests/sidebar-layout-tests.swift`). Verify: A test measures the gap from the word to the count. Proof: `SidebarCountsTests.meetingsCountBesideItsWord` and `pageCountsBesideTheirWords` assert the pair stands in `HStack(spacing: TranscriberTheme.spacing4)`, 4 points; pictures `after2-23sd-counts-wide.png` show every count directly right of its word.
- [x] T004 REQ-003: The arrows of Meetings and of folders end on one line at the right edge (`app/native/tests/transcriber-tests/sidebar-layout-tests.swift`). Verify: A test compares their places. Proof: `folderRowsDrawNoCount` asserts the disclosure action in the row's trailing overlay; pictures `after2-23sd-counts-wide.png` and the tree pictures show the arrows on one line at the right end.
- [x] T005 REQ-004: A page name is never cut for its count: on a narrow sidebar the count goes first (`app/native/tests/transcriber-tests/sidebar-layout-tests.swift`). Verify: A test at the narrowest width. Proof: `SidebarCountsTests.countYieldsOnlyToRealRoom` measures word, gap and count against the room really free at 168 points (Dictionary pair 73.5 fits the free 92; with the key cap 28.1 on show the pair yields and the word 62.5 stays whole in 63.9); pictures `after2-23sd-counts-narrow.png` (Dictionary 6, Dictations 8 whole with their counts) and `after2-23sd-counts-narrow-hover.png` (count yields to the key sign, word whole).
- [x] T006 REQ-005: VoiceOver still says how many meetings a folder holds (`app/native/tests/transcriber-tests/sidebar-layout-tests.swift`). Verify: A test reads the spoken label. Proof: `folderRowsDrawNoCount` asserts the spoken label `count == 1 ? "meeting"` in the row source; passed in `joined-side-4`.
- [x] T007 REQ-006: Nothing moves on hover, selection or a drag (`app/native/tests/transcriber-tests/sidebar-layout-tests.swift`). Verify: The sidebar suites pass. Proof: all 33 suites passed in `joined-side-4`; at the standard width the pair plus key cap (101.6) fits the room (120), so `after2-23sd-counts-hover.png` shows the count unmoved beside its word with the key at the right. At 168 points a key sign really on show takes its room and the count gives way to it (`after2-23sd-counts-narrow-hover.png`), the word whole; this yield is the ordered rule, not a shift of word or icon.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T008 Run the named suites and look at the pictures (`app/native/tests/transcriber-tests/sidebar-layout-tests.swift`). Verify: `RESULT PASSED` in the run's `out.txt`. Proof: build and pictures run `s3b-repairs` (`build 2 exit 0`, five shots drawn, `RESULT PASSED`); suite run `joined-side-4` (`33 suites`, `RESULT PASSED`, rc=0, 482 tests); both new tests of the second round passed in `joined-side-4` (`tests-4.log`); pictures `L/live/side/shots/after2-*.png` looked at and judged by the worker.
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [x] All tasks marked `[x]`
- [x] No `[B]` blocked tasks remaining
- [x] The joined round passes — the lane's joined run `joined-side-4` passed on the merged tree (join-1225 merged in `edbe832a4`); the main session runs every test on each joined version.
<!-- /ANCHOR:completion -->

---

<!-- ANCHOR:cross-refs -->
## Cross-References

- **Specification**: See `spec.md`
- **Plan**: See `plan.md`
<!-- /ANCHOR:cross-refs -->
