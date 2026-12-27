---
title: "Implementation Summary"
description: "Every meeting row names its day and its clock time in one value. Tests did not run under code first."
trigger_phrases:
  - "list date beside time implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/143-list-date-beside-time"
    last_updated_at: "2026-12-27T12:00:00Z"
    last_updated_by: "claude-session"
    recent_action: "Built the date beside the time in every meeting row and drew each list"
    next_safe_action: "Run suites on joined version"
    blockers: []
    key_files:
      - "app/native/sources/native-app/meetings-list-layout.swift"
      - "app/native/sources/native-app/design-system/molecules/list-row.swift"
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-143-list-date-beside-time"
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
| **Spec Folder** | 143-list-date-beside-time |
| **Completed** | Built. The suites run once on the joined version. |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

Every meeting row now reads one value from `TranscriberDateFormatting.listDateTime`, such as
"13.11.2026 16:45". The date is day, month and year in numbers. The clock follows the region
of the Mac, so a 12 hour region reads "12:00 AM" at midnight and a 24 hour region reads
"00:00". The shared list row has one column kind for the value, `.dateTime`, at one fixed
width for every row of a list.

### Places found, and what each showed before this change

| Place | Before | After |
|---|---|---|
| Meetings page in Desk | Second line under the title with "Today 9:53" or a date and time and the length | Second line with the numeric day and time and the length, from `listDateTime` |
| Meetings page in Cards | Card header with the day word or date and time and the length at the right | Unchanged. A card is no row. |
| Meetings page in Timeline | Blocks on the hour axis with start time alone in the card meta, day names and axis hours | Unchanged. A block on a time axis is no row. |
| Meetings in a folder | Desk rows filtered by the folder, with the same second line as Desk at the root | The Desk row value, day and time under the title |
| Folders page | Separate Date and Time columns. Time folded away before Date in a narrow window. | One Date and time column with `listDateTime` for meeting rows and for the newest meeting of a folder row |
| Activity list meeting rows | Time column and length column, from `MeetingsListLogic.accessories` | Day and time column and length column, from the same builder |
| Activity list rows of other kinds | Time column, and a leading time on the Dictations list | Unchanged. They are no meetings. |
| Search results in the global panel | Meeting results with the day alone in a date column and the count before it | Meeting results with day and time in the date and time column. Other kinds keep the day alone. In a narrow panel the value moves to the second line. |
| Recent meetings in the global panel | Day alone in a date column | Day and time in the date and time column |
| Meetings of a person in the Meetings page | Desk rows, Cards blocks or Timeline blocks, as the view stands | Desk rows carry the new value. Blocks stay blocks. |
| Meetings of a person in the person panel | A stamp over the title with "Today 11:03" or a date and time | The numeric day and time over the title |
| Meetings of a person in the People table | A Last met day alone in its column | Unchanged. The row stands for a person and not for a meeting. |
| Meetings list in the people picker | `listDateTime` under the title | Unchanged. It already used the one function. |
| List beside the Terminal | `listDateTime` under the title with the meeting number at the end | Unchanged. It already used the one function and VoiceOver already read title and day and time and number. The Terminal lane owns that file. |
| Today band finished rows | Time column and length column in the shared list row | Unchanged. The Today band stays as it is. |
| Day headings and week headings | Day words and week facts | Unchanged |
| Folder tiles and folder summaries | The newest day as a word or a date, with no time | Unchanged. A tile stands for a folder and not for a meeting. |
| Context rail related meetings on a meeting page | Date alone as a text accessory beside the length | Unchanged and named in the report. The meeting page belongs to other lanes in this wave. |
| Legacy tabbed search and the old meeting list item view | A medium date and time from `formatStartTime` | Unchanged. No code draws either view today. |

### Tests that pin a time or a day in a row

- `MeetingsListLayoutTests` row accessories. They now expect the day and time text, the fixed
  day and time column, an empty start in the same column and midnight in a 24 hour region
  and in a 12 hour region.
- `MeetingsAreaDesignTests` tight rows, badge room, faces at the Columns width and the fixed
  column kinds. Their fixtures now carry the day and time column.
- `ActivityRowTests` meeting rows in the feed. Dictation and Cotypist and Quill rows keep
  their time column expectations.
- `TranscriberSearchBarTests` and `GlobalSearchRowTests`. Meeting results now expect the day
  and time column, the value on the second line in a narrow panel and midnight in both clock
  regions. Results of other kinds keep the day alone.
- `DesignSystemMoleculeTests` column widths. The day and time column must hold every clock
  of a 12 hour region and of a 24 hour region, midnight included.
- `FoldersTreeTests`, `PanelWidthTests` and the folder tree shots. The Date and Time columns
  are one Date and time column in the widths, the fold order and the spoken label.
- `TodayFinishedGroupLogic` tests in `MeetingsListLayoutTests` and `TodayBandTests`. They
  keep the time column, because the Today band stays as it is.
- Screenshot scenes for Desk and Folders and Activity and global search and the person
  timeline draw the new words in their fixtures through the same builders.

### Drawings of packet 146 that differ on purpose

The approved drawings were made before this wish. Where a drawing shows the time alone or
the day alone in a meeting row, the wish of the operator wins and the picture differs there.

- `meetings-1`, `meetings-2`, `meetings-3` and `meetings-5`: Desk rows for today read the
  numeric day in place of the word Today.
- `folders-1` and `folders-2`: the Folders page drawing shows separate Date and Time
  columns. The page now has one Date and time column.
- `search-1`: meeting results in the drawing carry the day alone. They now carry day and time.
- `search-2`: last opened meetings in the drawing carry the day alone. They now carry day and time.
- `people-2` and `people-5`: recent meetings and the timeline read the numeric day in place
  of the word Today.

`meetings-4` Cards and `meetings-6` and `meetings-7` Timeline stay blocks and their pictures
do not differ for this packet. `terminal-1` already showed day and time and does not differ.

<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

Built in the `layout-date` worktree on the code of 27 December 2026. The packet named
`includesDay` and `datedStart` in `meetings-list-layout.swift` and a folder row swap in
`meetings-view.swift`. No caller turned `includesDay` on and the swap stands in no file
today, so the option and `datedStart` went away with the time column they fed. The folder
rows of the Folders page fold Time before Date today, so the two columns became one.

Words a person reads stand in `meetings-copy.swift` where this packet added them. The
column head "Date and time" and the fallback "No date" stand there.

<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| One value from `listDateTime` in one column kind | A row taken alone says when the meeting was and every list lines up at one x |
| The numeric day stands in place of Today and Yesterday in meeting rows | One form at one length needs no word of a different length in the column |
| Desk keeps the value under the title | The Desk row is a two line row and a trailing column would take the title's first line |
| Cards and Timeline blocks and the Today band stay | The order names them as no rows or as parts to leave |
| The Folders page has one Date and time column | Two columns fold apart in a narrow window and then a row loses its time or its day |

<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| Places in the code | Listed above from the code of 27 December 2026 |
| Build and pictures through the lane | `bash L/lane.sh start date date-1 - <shots>` ends with the build line `build 1 exit 0` and `RESULT PASSED` with every picture drawn. The log stands in `runs/date/date-1/build.log` and the result in `runs/date/date-1/result.txt`. |
| Suites of the changed files | Did not run. Code first builds and draws only. The full run stands on the joined version. |
| Pictures at opening size and at the narrowest window and at 150 percent | 23 pictures drawn and looked at. They stand in `live/date/round-1/` beside the lane. No day and time is cut. Titles give way first at 150 percent and at 200 percent. |
| Strict validation of this packet | `bash .skilled/skills/system-spec-kit/runtime/cli/spec/validate.sh specs/system/010-app-fork-improvements/143-list-date-beside-time --strict --quiet` prints `RESULT: PASSED` |
| All checkers | `bash L/check.sh <worktree> 6` prints `violations=0` in the convention checker and in the catalog anchor checker and in the playbook checker |

<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. The suites did not run on this branch. No criterion that rests on a suite is marked met.
2. The related meetings in the context rail of a meeting page still show the day alone.
   That rail belongs to the meeting page lanes of this wave.
3. The operator answer on the rows in the next installed version stands open in task T010.

<!-- /ANCHOR:limitations -->
