# Speed run

Bundle `Transcriber Speed` with id `com.skilled.transcriber.speed`.

Mac: load 6.33 (5m 6.02, 15m 6.33), power AC Power, builds 0, state ok.

Hidden: visible windows on screen 0, window visible no, app active no, frontmost self no, pointer moved yes.

Fixture: 320 meetings, 40 folders, 240 dictations, 200 chats, one 140000 character meeting.

| Action | Goal ms | Median ms | p95 ms | Worst ms | Median frames | p95 frames | Worst frames | Visible p95 ms | Gap ms |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| go to Meetings | 50.0 | 64.1 | 85.2 | 87.9 | 10 | 13 | 13 | 85.2 | 35.2 |
| back to the list | 50.0 | 92.5 | 136.8 | 143.0 | 14 | 20 | 21 | 136.7 | 86.8 |
| open a folder | 50.0 | 52.6 | 70.4 | 91.2 | 8 | 11 | 14 | 70.4 | 20.4 |
| open a meeting | 100.0 | 82.2 | 112.8 | 139.5 | 12 | 17 | 21 | 112.8 | 62.8 |
| open the longest meeting | 100.0 | 79.3 | 95.2 | 108.9 | 12 | 14 | 16 | 95.2 | 45.2 |
| open Chat | 100.0 | 75.1 | 142.9 | 166.7 | 11 | 21 | 25 | 142.9 | 92.9 |
| open a long chat | 100.0 | 106.1 | 133.5 | 137.8 | 16 | 20 | 20 | 61.7 | 33.5 |
| a letter in the list search | 33.0 | 72.6 | 128.8 | 150.9 | 11 | 19 | 22 | 128.8 | 95.8 |
| one step of dragging a panel edge | 6.9 | 35.8 | 39.6 | 39.9 | 6 | 6 | 6 | 39.6 | 32.7 |
| one step of resizing the window | 6.9 | 35.7 | 42.8 | 48.6 | 6 | 7 | 7 | 42.6 | 35.8 |

| Memory point | Footprint MB | Leaks | Leaked bytes |
|---|---:|---:|---:|
| start | 77.939 | 0 | 0 |
| after_walk | 117.157 | 0 | 0 |
| after_50_meetings | 110.126 | 0 | 0 |

## Largest gaps to the goal

The goal is the larger of the ready p95 over its goal and the first-frame p95 over its visible goal. The one-frame steps use this run's 144 Hz frame period, 6.94 ms, with a 16.7 ms visible goal.

| Rank | Action | p95 ms | Goal ms | Gap ms |
|---|---|---:|---:|---:|
| 1 | a letter in the list search | 128.8 | 33.0 | 95.8 |
| 2 | open Chat | 142.9 | 100.0 | 92.9 |
| 3 | back to the list | 136.8 | 50.0 | 86.8 |

## Time profile of the three actions

Apple's `sample` captured the hidden release app in a tight loop for each action for four seconds. The profile files stay under `L/runs/marks/profile-letter-2`, `profile-chat` and `profile-back`. On the main thread all three actions are dominated by SwiftUI `NSHostingView.layout`, `ViewGraphRootValueUpdater.render`, `GraphHost.flushTransactions`, `AG::Subgraph::update` and `AG::Graph::UpdateStack::update`. The top app functions were:

- **a letter in the list search**: `FeatureTourTargetPreferenceKey.reduce` (67 samples), `MeetingsView.foldersContent` and `makeFoldersContext` (29 and 28), `FoldersTree.rows` (6), and `MeetingsWeekTimeline.body` and `header` (6, including `NSDateFormatter` through `MeetingsWeekLogic.rangeTitle`).
- **open Chat**: `FeatureTourTargetPreferenceKey.reduce` (279), `PickerFieldBridge.updateNSView` and `makeNSView` (33), `MeetingsView.foldersPage` and `foldersContent` (23 and 20), `ChatTwoColumnLayout.sizeThatFits` (10), `MeetingChatView.body` (6) and `ChatHistorySidebar.body` (5). A utility task also spent samples in `MeetingChatCoordinator.refreshChoices`, `MeetingChatStore.sourceChoices` and `MeetingHistoryDateParser.date`.
- **back to the list**: `FeatureTourTargetPreferenceKey.reduce` (226), `MeetingDetailView.loadContextRail` and `ContextRailModel.relatedRows` (34 and 23), `NotesBlockEditor.init` (14) and `TranscriberPageBarLayout.sizeThatFits` (14).

The pointer position changed during the walk because another app was in use on the shared Mac. The hidden app posted no pointer events, never activated, ordered no window in and counted zero visible windows on screen.
