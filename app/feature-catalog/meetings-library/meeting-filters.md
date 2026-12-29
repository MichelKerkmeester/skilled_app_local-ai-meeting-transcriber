---
title: "Meeting list filters"
description: "The meeting list filters meetings by sort key and order, date range, scope, source and Privacy."
trigger_phrases:
  - "meeting list filters"
  - "filter meetings by date"
  - "sort meetings"
  - "meeting source filter"
version: 1.0.0.0
---

# Meeting list filters

## 1. OVERVIEW

The meeting list filters meetings by sort key and order, date range, scope, source and Privacy.

The search field and the Filter menu sit in the page bar of the "Meetings" list. The Filter menu holds Sort by, Order, the date range, the scope, the sources and Privacy.

---

## 2. HOW IT WORKS

`FolderSortKey` offers "Name", "Last meeting", "Recorded time", "Meetings" and "People". Each key sorts in both directions through `FolderSort`, with folders first and empty folders last. `MeetingsFolderBrowserMemory` stores the sort per place and the sort of the one page under `meetings.folderBrowser.v1`. A stored view name of the old views reads as nothing and keeps the sort. The Date and time head sorts meetings by their day.

`MeetingBrowserFilter` offers "All time", "Last 2 days", "Last week", "Last 2 weeks", "Last month" and "Last 3 months". `availableFilters` always starts with `.all` and adds an option based on how far back the oldest meeting of the full folders list starts, also past the loaded rows. "Date range" in the Filter menu and in the action panel lists them, with a checkmark next to the active option. "Pick dates…" at the end of that list turns the same panel into a calendar with a back row. The first and last day both count, a later first pick swaps them and one day is a range too. The chip names the days, its cross clears them and the week strip opens on the first one. The arrows move a day, Page Up and Page Down a month, Return picks and Escape goes back. The Filter menu also holds Privacy, which toggles `private_mode`.

The scope section lists "All meetings", "Unfiled" and each folder, then the activity scopes. All meetings also clears a person filter. When `showsDeviceOriginFilter` is true the sources section lists "All sources", "This Mac" and "From iPhone". The source calls `filterMeetings`, which stores the choice in `meetingOriginFilter` and reloads the rows through `recentMeetings`.

The search field, "Search meetings…", narrows the rows through `titleQuery`, matching titles without regard to case or accents, and it works beside the date range and the source. A date range, a person and a source stand as chips in the page bar, each with a cross that removes it. When filters hide every meeting, `MeetingsEmptyCause.actions` returns `.clearFilters`, and the empty state's "Clear filters" button resets the date range to "All time", the source to "All" and the person filter, while keeping the typed words. The Command-K "Clear filters" action also empties the title field.

---

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/meetings-view.swift` | Handler | line 47: MeetingBrowserFilter declares the date choices and their labels |
| `native/sources/native-app/sync-origin-display.swift` | Handler | `RecordOriginFilter.label` names each source in the scope menu |
| `native/sources/native-app/folders-page.swift` | Handler | line 2419: foldersActionSections holds the sort field and direction under "Sort by" and "Order" |
| `native/sources/native-app/meetings-list-layout.swift` | Shared | line 1700: FolderSortKey and FolderSort define the five sort keys and both directions |
| `native/sources/native-app/folders-page.swift` | Handler | line 1675: foldersFilterSections builds the Filter menu sections for Sort by, Order, Date, scope, Sources and Privacy |
| `native/sources/native-app/controller.swift` | Handler | `filterMeetings` stores the origin and refreshes the meeting rows |
| `native/sources/native-app/app-state.swift` | Shared | `meetingOriginFilter` holds the selected source |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meetings-navigation-tests.swift` | Automated test | Exercises filter availability, date filtering, sorting, invalid dates, the title filter and the empty state actions |

---

## 4. SOURCE METADATA

- Group: Meetings library
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `meetings-library/meeting-filters.md`
- Origin: fork-changed (meetings-list-review)

Related references:
- [meetings-screen.md](meetings-screen.md) - Lists meetings and opens one
- [meeting-folders.md](meeting-folders.md) - Groups meetings into nested folders
