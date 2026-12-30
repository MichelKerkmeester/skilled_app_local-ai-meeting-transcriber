---
title: "Implementation Summary"
description: "Every sidebar count stands beside its word in the quiet tertiary ink, folder rows draw none, the arrows stand at the right end, and a count gives way only when word, gap and count really do not fit."
trigger_phrases:
  - "sidebar counts implementation summary"
importance_tier: "normal"
contextType: "general"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/159-everyday-use/004-sidebar-counts"
    last_updated_at: "2026-12-30T15:30:00Z"
    last_updated_by: "layout-side"
    recent_action: "Repairs built and proven"
    next_safe_action: "Main session reviews the after2 pictures"
    blockers: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: impl-summary-core | v2.4 -->
# Implementation Summary

<!-- SPECKIT_LEVEL: 1 -->

---

<!-- ANCHOR:metadata -->
## Metadata

| Field | Value |
|-------|-------|
| **Spec Folder** | 004-sidebar-counts |
| **Completed** | Built and proven 2026-12-30 on branch `layout-side`, head `9fa8ad2a2` plus the spec commit; runs `s3b-repairs` and `joined-side-4` |
| **Level** | 1 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

The sidebar names carry their counts. Folder rows under Meetings draw no count at any depth, and VoiceOver still reads it. The Meetings count and every page count stand directly right of their word in the one shared `SidebarCount` part, 4 points after it, in the quiet `textTertiary` ink. The disclosure arrows stand at the right end of their rows, with the new folder button before the Meetings arrow. The mark at the right of a page row (key sign on hover or focus, New tag) takes the room it draws and keeps none while nothing shows, so a count gives way only when word, gap and count do not fit beside what the row really draws there.

### First round (commits `3e7c66527`, `a6502eb6e`, `cffc05b3d`)

The count order itself: counts off the folders, every page count beside its word, arrows at the right end, dead count-column code removed, design-system and catalog pages corrected.

### Second round (commits `379920899`, `ad86d528f`, `b48d28cc7`, `9fa8ad2a2`, merge `edbe832a4`)

Two repairs after the main session looked at the first round's pictures and code:

1. **Quiet ink.** `SidebarCount` drew the white reading ink `textRow`; it now draws `textTertiary`, Meetings included. Measured with `TranscriberContrast`: 5.83:1 on the column, 5.26:1 on the hover plate, 4.74:1 on the selected plate, 4.59:1 under the faint press overlay — all at least 4.5:1. The next quieter gray (`smoke`) measures 2.95:1 on the selected plate, so tertiary is the quietest ink that does. One transient state stays below 4.5:1: a pressed selected row (the faint white press overlay lifts the plate, 4.10:1 measured as an encoded composite), the same transient state the key-cap glyph already sits in; no fallback ink is plumbed because the pressed state lives inside the button style.
2. **The narrow count.** Cause found: the fixed 28-point trailing column, sized to the inline key cap, kept room for the key sign even when nothing was drawn there, so the `ViewThatFits` pair measured against 28 points less room than was really free (64 against a pair of 73.5 at 168 points). Repair: the accessory takes the room it draws, the empty mark stays rigid at no width, and the `trailingColumnWidth` constant is retired. At 168 points Dictionary and Dictations show their counts again; a key sign really on show still takes its room first and the count gives way to it, the word never cut. Meetings keeps the room of its button and arrow, as ordered.

### Files Changed

| File | Action | Purpose |
|------|--------|---------|
| `app/native/sources/native-app/design-system/organisms/sidebar-view.swift` | Modified | Count ink, count pair, accessory room, arrows |
| `app/native/sources/native-app/sidebar-order.swift` | Modified | `SidebarRowAccessory` mark rule, retired column constant |
| `app/native/tests/transcriber-tests/sidebar-counts-tests.swift` | Modified | Two new tests, both failed first on the old code |
| `app/native/tests/transcriber-tests/design-review-experimental-tests.swift` | Modified | The mark test now guards the room-the-mark-draws rule |
| `app/native/tests/transcriber-tests/sidebar-state-shots.swift` | Modified | One more state picture, narrow with the pointer on a count row |
| `app/design-system/DESIGN.md`, `components/organisms/sidebar/README.md`, `pages/sidebar/README.md` | Modified | Quiet ink and the room the mark draws |
| `app/feature-catalog/app-shell/sidebar.md`, `dictionary/dictionary-screen.md` | Modified | Catalog prose and the moved Dictionary anchor |
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

Two rounds on lane `side`. Each fault was shown with a test that failed on the old code before the repair: the second round's proof stands in `L/live/side/failing-first-2.txt` (5 failing assertions on the old sources, 0 on the repaired), and the first round's new suite failed with 10 issues on the old build (run `joined-side-2`). `join-1225` was merged before the build (merge `edbe832a4`, one catalog conflict resolved to the merged file's line numbers). One build through `lane.sh` (run `s3b-repairs`): the first attempt failed on a missing argument label in the new test, repaired within the kept turn and retried (`build 2 exit 0`), then five pictures drawn, `RESULT PASSED`. The named suites ran in `joined-side-4`: 33 suites, 482 tests, rc=0, `RESULT PASSED`, including both new tests.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|----------|-----|
| One shared `SidebarCount` part for every count | One rule and one place for the ink, the gap and the shortening of large counts |
| The count yields before the word is cut | A page name is never cut for its count; the count goes first |
| The mark at the right keeps no fixed column | No fixed room for what is empty or off; the count measures against the room really free |
| The count gives way to a key sign really on show | At 168 points word, gap, count and key cap do not fit together; the word and the key sign outrank the quiet count |
| `textTertiary` for every count, no per-state ink | It keeps at least 4.5:1 on every plate a row rests on; only the transient pressed-selected plate falls below, as the key-cap glyph already does |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

- Failing first: `L/live/side/failing-first-2.txt` (old sources 5 failing assertions, repaired 0); first round run `joined-side-2` (10 issues on the old build).
- Build and pictures: run `s3b-repairs`, `build 2 exit 0`, five shots, `RESULT PASSED`.
- Suites: run `joined-side-4`, 33 suites, 482 tests, rc=0, `RESULT PASSED`; both new tests passed (`tests-4.log`).
- Pictures judged by the worker: `L/live/side/shots/after2-23sd-counts-wide.png`, `after2-23sd-counts-narrow.png`, `after2-23sd-counts-selected.png`, `after2-23sd-counts-hover.png`, `after2-23sd-counts-narrow-hover.png`.
- Design-system checks: `component-pages.py --check` and `check-readme-shape.py` both print `issues 0`.
- Contrast measured, not assumed: 5.83 / 5.26 / 4.74 / 4.59 on column, hover, selected, pressed-over-hover; smoke 2.95 on selected; pressed-selected 4.10 disclosed above.
<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. **Speed groups not run in the lane.** The joined version runs them; the lane ran the 33 named suites only.
2. **VoiceOver not heard.** The folder count is read in code and proven by a source-reading test, not by listening.
3. **Pressed-selected contrast below 4.5:1.** The transient pressed selected plate measures 4.10:1 as an encoded composite for the quiet ink, the same state the key-cap glyph already sits in; no fallback ink is plumbed because the pressed state lives inside the button style. Workaround if the owner wants it covered: pass the row state into `SidebarCount` and step the ink up to `textRow` there.
4. **Checked-in sidebar screenshot still old.** The design-system picture of the sidebar still shows the previous count order; the new state pictures stand in `L/live/side/shots/after2-*.png`.
<!-- /ANCHOR:limitations -->
