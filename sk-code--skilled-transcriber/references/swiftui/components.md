---
title: "Skilled Transcriber Components"
description: "The shared component tiers, rows, action panel, list components and native UI rules of the Skilled Transcriber app."
trigger_phrases:
  - "skilled transcriber components"
  - "TranscriberActionPanel dropdown rule"
  - "settings row and list rows"
  - "component library tiers"
importance_tier: important
contextType: implementation
version: 1.0.0.0
---

# Skilled Transcriber Components

Open this when building or changing a view, row, menu or shared component. Start from the recipe that matches the change in `sk-code--skilled-transcriber/recipes/` and the part page beside its Swift file. Read `app/design-system/DESIGN.md` when you pick a token. The visual reference stays in `app/design-system/README.md` and its guides under `app/design-system/guides/`.

---

## 1. OVERVIEW

### Purpose

Summarise the app component tiers and the native UI rules: the shared rows and controls, the one action panel, the inline tables and the recording interactions.

### When to Use

- Adding a new shared component or a row, menu, badge, callout or table.
- Replacing a native menu or picker with the design-system menu.
- Reviewing a view for focus, hit testing, dictation, IME and undo.

### Source

Distilled from `app/AGENTS.md` lines 145-227 before the app contract became a pointer, `app/design-system/components/` folder READMEs and the guides under `app/design-system/guides/`, `specs/system/010-app-fork-improvements/061-component-library/spec.md` and `app/design-system/styles/mapping.md` section 8.

---

## 2. COMPONENT TIERS

- The component library files shared components as atoms, molecules and organisms under `app/native/sources/native-app/design-system/`, with shared non-component helpers outside those folders. The manifest in `app/design-system/components.json` classifies each component as tier 1 or tier 2. Tier 1 is a single configurable component whose enums are its variants. Tier 2 is a collection or overlay: a tested behaviour model plus a data-driven Root with named slots. The theme's own three tiers are separate: `TranscriberPalette` primitives, `TranscriberTheme` roles and each component's `Tokens` or `Metrics` enum. Reuse `TranscriberPaneHeader`, `TranscriberPathBar`, `TranscriberActionBar`, `TranscriberListSectionHeader`, `TranscriberBadge`, `TranscriberEmptyState`, `TranscriberCallout`, `TranscriberTagGroup`, `TranscriberSidePanel`, `TranscriberPageBar`, `TranscriberDetailPane` with `TranscriberDetailSection`, `TranscriberSwitchStyle` and the shared inline-table components before adding a new view. The list names examples, not every shared type the app already uses. The manifest in `app/design-system/components.json` is the canonical set to check first.
- Read the component page beside its Swift file before using it. The manifest in `app/design-system/components.json` names the page field for each component. The folder README of its tier lists it. The page describes anatomy, variants, sizes, states and usage rules, with its generated properties, tokens and where it is used.
- `app/design-system/components/` holds one folder per part with its README, its picture and its Swift code, and `app/design-system/pages/` does the same for every app page. The README and the picture are the real files there. The page beside the Swift file and the picture in `app/assets/screenshots/` are links to them. The Swift code is the other way round and stays in `app/native/`. GitHub shows no picture through a link, so a README names the real file. The two commands below file new pictures, repair links and check both.
- Every README of the design system follows `sk-code--skilled-transcriber/assets/templates/design-system-readme-template.md`. Run `python3 app/design-system/scripts/check-readme-shape.py` after a change of its words, and keep the printed `issues 0` for the files you touched.
- A changed part changes its page in the same commit, with a changelog entry. The generated blocks between the component-pages markers are never edited by hand. Run `python3 app/design-system/scripts/component-pages.py --apply` from the repository root, then the same command with `--check`, and keep the printed `issues 0`.
- Each component keeps its local sizes in a `Tokens` or `Metrics` enum. A screen reads `TranscriberTheme` roles and component enums, never raw values.
- A date in a list row comes from `TranscriberDateFormatting.listDate`, such as `25.12.2026`, or `listDateTime` where date and clock share one value. A trailing date uses the `.date` column. In a compact meeting row, put that text below the title instead of in the trailing accessories. That text is `Today`, `Yesterday` or the `TranscriberDateFormatting.listDate` value supplied by `FolderBrowserLogic.shortDate`. Never format a list date in the view.
- Settings rows use `SettingsRow`, `SettingsSectionHeading` and `SettingsNote`. Align control columns and stack them at narrow widths.
- Editable tables use the shared inline-table component. Every editable cell is a native field so dictation, paste, input methods and undo work.
- Menus and panels use the component family: `TranscriberMenuPanelLayout`, `TranscriberListMetrics`, `TranscriberMenuTriggerLayout`, `TranscriberPopUpButton`, `TranscriberMenuButton` and `TranscriberMenuTrigger`. Read the numbers from the component tier, never a raw hex. A trigger a fitting row measures passes `sectionsProvider`, so the menu builds on open instead of on every redraw.
- A cache key holds every live value its stored text reads. That includes the zoom factor and step for its fonts and the contrast setting for its colours, or a kept answer goes stale.

### Page bar and detail pane

- A page places `TranscriberPageBar` once, under the window title, in its title, search or tabs form. It may take a lower step through `height` when its controls fit that step. It draws no rule of its own.
- A page that shows the chosen item beside a list places `TranscriberDetailPane`. The host owns the selection, Escape and the moment the pane folds away. It passes a stored width in points on screen, or none for the fluid width.
- A pane whose main action belongs at the top passes `actionsAtTop: true`. Its actions stand under the facts in the head at their own widths, and no foot stands at the pane end. The close button of every pane is `TranscriberCloseButton` on the title line: the glyph alone at rest, a quiet plate under the pointer or on the keyboard. The facts under the title take the full width.
- A pane that opens for a chosen item stands closed until the item is chosen, with no fallback choice. Escape closes it at every width, and the host clears the choice with it.
- Tabs inside a page bar take `barHeight` and draw no rule. The bar lets them scroll once they are wider than it, so a page adds no scroller and no shorter names of its own. The facts of a group heading go through `facts` on `TranscriberListSectionHeader`.
- Which row and which tab a detail pane shows is one small value type of the page. It keys on ids, never on names.
- A list page lets its pane cover the page when less than 400 points of list are left beside it. One pure function decides this from the page width.
- Read the data of a pane off the main thread for the one chosen item. The newest request wins. Page a long list in steps of twenty.
- A heading inside a table with row hairlines uses `TranscriberTableGroupHeader` with the style `.plain`.
- A page that sets `askLabel` on the action bar answers Command-J itself. The dashboard bar raises that request in place of opening Chat.

### Meeting notes

- A finished meeting places its title row and its tabs with `TranscriberPageBar`. `MeetingNotesOutlinePane` stands before the editor. `MeetingNotesProofPane` takes the place of the details pane while a time is open.
- A pressed time in the editor reaches the page through the editor delegate as seconds, never through a stored link table.
- `MeetingSummaryClient.keepingValidSourceTimes` keeps a time in a generated note only where a transcript line starts.
- A side panel keeps its main action at the head through `headAccessory`, before Close: Edit at rest, Cancel and Save while its form is open. Nothing stands pinned at the foot. The page that holds the panel answers Escape for the panel and for its form.
- A panel that edits one field in place puts Cancel and Save under that field. The page bar shows no second pair while a panel edits.
- Trailing controls of a pane head take their own line under a title that does not fit beside them, so a field in the title place never shows a cut word. A title on the larger step takes as many lines as it needs.
- The badge and the trailing controls of `TranscriberPaneHeader` each stand in a container that always exists, because its title row layout expects its four places.
- A panel that a person can resize takes an id in `TranscriberPanelWidthID` and the shared divider, which remembers the width.
- A tab that sets a line of words beside its button passes `ownFoot` in place of the actions. The foot stays in sight under the scrolled content. A focus state for its button belongs to the host of the pane.
- An edit session of the action bar may name its own save key through `saveShortcut` and stand Save first through `saveFirst`. The defaults are Command-S and Cancel first.
- Words and faces in a pane stand on the line of its headings. Only the plate of a row reaches out.

### Meeting transcript

- A finished meeting places its player at the foot of the transcript with `MeetingTranscriptPlayerView`. A live or unfinished meeting has no foot player.
- The transcript has no side column at any width. `MeetingDocumentColumn` takes `isTranscript` and gives it `MeetingPageLayout.transcriptColumnWidth`. People, chapters and related meetings stand in `transcriptRelatedMenu` at the end of the tab line.
- Following playback is one value of the page. `MeetingTranscriptView` takes it as the `following` binding and the Actions panel turns it on or off.
- `MeetingSpeakerLanes` and `MeetingSpeakerLanesView` are parts of this page only, so they stand in no manifest. A bar runs from one line start to the next. The time in a lane label is the stored speech time.
- `MeetingPlaybackPreferences` keeps the speed, the open lanes and the silence choice. The playback model reads its first speed from it.
- Playback passes over the spans set with `setSkipSpans`. The foot player sets them while the transcript is on screen and clears them when it is not.
- `MeetingSilencePlaybackCache` holds the quiet runs of two seconds or more. The ninety second floor for splitting a recording stays apart from it.
- The player holds the audio of its meeting while it reads or plays, so a clean up never deletes the file under it.

### Today strip

- `TranscriberEventCard` is the one card of an event on a timeline. The host lays out its start and lanes and composes its words. A meeting still to come takes the tone `.upcoming`, never `info`. Its action shows as a word alone, and only Stop carries a glyph.
- `TranscriberEventCard` also takes a grid form at the height of its time in a calendar grid and a row form on one line, with plain values and a coloured leading line. Its cap of two title lines and its length bar belong to the card form alone.
- `TranscriberPaneDivider` is the one resize edge with named stops. It previews the stop while held and writes it on release. The host names a coordinate space over the pane, so the pull tracks the pointer while the pane changes height.
- `TranscriberPanelWidthDivider` is the one vertical edge that pulls freely between named limits. It reads its pointer in global space, previews through `onPreview` and commits on release. A shared width behind several growing columns names their count in `growingCount`.
- `TranscriberPanelWidthStore` keeps the chosen widths in unzoomed points. It reads each number once and moves every reader at a write, so a drag step writes nothing.
- A page with a key monitor leaves the side arrows to a focused edge through `onFocusChange`. The resize pointer comes from `DragHandCursorOwner`, never from a view beside a hand handle.
- A focusable part that answers arrow keys, Delete or Return uses `transcriberPersonGivenFocus`, so it takes the keyboard only by Tab, by press or by assistive focus. Code that moves the focus on purpose sets `codeGaveFocus` first.
- Never take the height of a one-line text field from its intrinsic size. The field chrome frames it at the control height. A field without chrome takes `TranscriberFieldStyle.singleLineHeight(for:)`. SwiftUI can measure the intrinsic height at another zoom and keep it.
- The edge of the meeting rail stands over the page and the rail does not, so menus of the note still draw over the rail. `MeetingPageLayout.railRoom` caps a pulled rail, so the note keeps its least width beside it and beside an open chat.
- `MeetingsWeekLogic` holds the Monday week, the opening week, the day blocks and the month grid with no view. `MeetingsWeekTimeline` in `meetings-week-view.swift` draws them.
- A hidden meeting carries no second list of actions. `TodayOverflowLogic` builds the "+N" panel from the card menus of the host.

### Calendar page

- The page the app shows by default is `CalendarScreen` in `calendar-screen.swift`. `CalendarScreenPreference.isOn()` in `calendar-screen-seams.swift` answers true while its key is absent, and `dashboard-root-view.swift` draws `CalendarScreen` when `usesCalendarScreen` holds. `CalendarScreenLayout` in `calendar-screen.swift` holds its widths and heights, and its words stand in the `calendar-screen-*` copy files beside it. The `CalendarPageModel`, `CalendarPageKeyLogic` and `CalendarPageLayout` types below are the fallback page that a stored false brings back.
- The page keeps its own range answers from `CalendarRangeMerger`. It never writes `calendarAnswers` or the upcoming lists, so reminders and automatic recording cannot see a wider read.
- A sidebar page can stand outside the row count with a fixed key. `SidebarShortcuts.destinations(in:)` numbers the other rows and puts Calendar last on Command-8.
- A title that opens a picker takes `TranscriberPageBar(measureTitle:leading:controls:)`. `TranscriberMonthPickerView` commits on a day press and leaves the arrow keys to its host.
- `TranscriberCalendarLogic.weekNumber` is the one rule for a week number: ISO 8601.
- `TranscriberSegmentedControl` is one joined bar. Its chosen button takes `surfaceSelected`. The solid gray face belongs to the main action.
- Cards that fill the page width set `horizontalInset` of `TranscriberListSectionHeader` to zero, so heading and cards share their edges.
- The hours scroll by themselves beside the cards and stand in the outer scroll when stacked.
- `ScrollViewProxy.scrollTo` ignores a place set with `.offset` or `.position`. Content drawn that way gets a `ScrollPlaceAnchor` for every place a scroll aims at.
- A meeting still to come reads `TranscriberTheme.upcoming`. Never use `info` for it.
- Week and month build from the day snapshots of `CalendarPageModel`. A recording that runs past midnight stands only on its start day, so no view counts it twice.
- Every key of the page goes through `CalendarPageKeyLogic.action(command:segment:pickerOpen:paneOpen:)`. Add a key there and never in a view.
- `loadRangeData` reads off the main thread and caches its answer under a key that holds the segment. A new segment needs its own key.
- `CalendarPageLayout` holds every width and height rule of the week and the month, such as `paneCovers`, `equalWeekendColumns` and `weekBlockHeight`. `CalendarPageMetrics` holds the sizes that the day and the week share.
- `TranscriberEventCard` is the one meeting line part of day, week and month. A host passes plain values and the width it measured in unzoomed points, and `TranscriberEventCardLineLayout` fits the time, the title and the people whole.
- A row title ends at the last letter that fits in the room its time and its trailing action leave. That room is the same at rest and under the pointer, so the pointer never moves a title. A grid title breaks between whole words only.
- A pane that covers passes `covers: true` to its host pane builder, so the pane takes the whole page width and closing it brings the same place back.
- In the month a press on a meeting line chooses that meeting for the pane beside the grid. Only the more line, a double press on a day and Return open the day.
- `CalendarMeetingPaneData` and `CalendarDayPaneData` hold what the pane shows. The pane decides nothing itself.

### Templates page

- `TemplateBlockDocument` reads a template string as a lead part and heading blocks by range. The parts join back byte for byte, and an edit touches only its own range. `TemplateBlockDocumentTests` pins the round trip.
- The pure rules of the three panels stand in `TemplateBlocksLogic`. `TemplateBlockTextEditor` is a plain text view without inset or fragment padding, so card text starts at the edge of its heading. A card shows its text without the breaks it ends with and every write puts them back. A break typed at the end stands until the keyboard leaves the card.
- A card is as high as its wrapped lines. Change the line allowance in `TemplateBlocksMetrics` and never the height of one card.
- The example reads a saved meeting once. It runs no model and writes nothing into a template.
- A section that a drag previews and the drop slot take the neutral accent.

### First start

- Setup is one page of `TranscriberSetupChecklistRow` rows. `SetupChecklistLogic` decides which steps a use case lists, which are done and which opens next. It holds no view, so each rule is tested without a window.
- A step counts as done from live facts. A stored mark helps only where a fact cannot prove it, such as a practice dictation before a restart. A skipped step never counts as done.
- A reopened setup reads the live config and takes only done and skipped steps from the progress file. Each step writes its own change through `applyReopenedOnboardingModel` or `applyReopenedOnboardingHotkey`. `completeOnboarding` runs once, on the first run.
- Opening a step of a reopened setup starts no download. `SetupChecklistLogic.autoStartsModelDownload` decides that.
- The restart before the practice is offered only after a permission granted in this sitting.
- `VoiceTestSession` in `voice-test-session.swift` owns the capture and the model session of one attempt. Capture, clock, model session and folder are handed in, so no test opens a microphone. Every callback carries the generation of its attempt, and each attempt removes only its own folder.
- `VoiceTestJudge` holds the level and match rules as pure functions, and `VoiceTestThresholds` every limit in one place. A verdict that is no match waits `finishSeconds` for late words.
- A new way to start recording calls `stopVoiceTestForMicrophoneUse` first and gets its reason in `voiceTestMicrophoneBlockReason`, so the voice test never records beside another owner.
- A key name inside a sentence comes from `OnboardingSetupState.sentenceShortcutName`. A key cap keeps its standing name.
- Every dashboard page passes `setUpAgain` to `DashboardSidebarCommand.panelSections`, so Command-K offers it everywhere.
- No test asks macOS for a permission.

### Terminal page

- A page tab that holds a process keeps its session in the tab model, `TerminalTabStore` on `AppState`. The chat window reads the same Agent session through `terminalTabs.windowAgentSession`, so a page and a window never start two shells for one tab.
- One terminal view stands in one place. `AgentTerminalView` names its surface, the first surface keeps the view and the other says where the shell is. `dismantleNSView` gives it back.
- Text that the app puts into a shell goes through `TerminalDropText`. Control characters become spaces, a title is one quoted word, and bracketed paste is used only when the program asked for it. Nothing ends with a newline.
- A search over loaded titles folds each title once at load and the query once for each letter, and compares bytes. A text search for each title goes over the stored budget.
- A recorded meeting has a length or stored audio. `FolderMeetingRow.hasRecording` names the stored audio alone.
- No test starts a shell to prove an insert. The rule is tested as bytes, and a quoted title is read back with `printf` in a temporary home.
- `TranscriberUnderlineTabs` takes an `accessibilityTitle` for a tab whose spoken name differs from the drawn one.

### Dictations feed

- `TranscriberSearchBar` takes `chrome`, bare by default so a list bar keeps its form. A page whose field stands in the page passes the shared search chrome.
- The figures of a day heading come from `DictationStore.dictationDayFigures` under the filters and the search of the page, so they also count rows that are not loaded.
- `DictationImproveRoute` picks the model of Improve: one on this Mac by default, a hosted one only after a yes that names the provider. The proposal uses `NotesSuggestionCard`.
- `replaceDictationText` guards on the text that was read, keeps the first original in `original_text` and leaves the stored word count. Undo restores the original and clears the column.

### Floating recorder

- `MeetingRecorderView` and `MeetingRecorderModel` draw a recording meeting for both places. `FloatingIndicatorController` hosts them in a `MeetingRecorderPanel`. The controller owns the panel, so a close never releases it.
- The recorder stays at actual size through `TranscriberTheme.fixed` and `transcriberZoomExempt` on its host. Its panel takes the keyboard only while the note field is open.
- Pause, Stop and Discard call the same controller functions as the menu bar. Discard always goes through `discardMeetingWithConfirmation`.
- A menu of a floating surface sets `takesKeyboard` to false on `TranscriberMenuPanelRequest`, so the app in front keeps the keyboard.

### Dictionary page

- One row stands for one written word. `DictionaryGroups` in TranscriberCore groups the stored entries when they are shown. An entry keeps its id, strength, tags and date, so the command line and older settings files keep working. Every count of words in the app goes through `DictionaryGroups.wordCount(of:)`.
- `CustomWord.category` is optional. An unknown or missing value reads as nil.
- `DictionaryCorrectionWriter` records what the dictionary replaced, once for each saved source, off the main thread and in one transaction. A row holds the place of a correction and never its sentence. Private mode records nothing. A failed record never fails a transcription.
- `DictionaryPageModel` builds groups, counts and search text once for each change. A keystroke only filters.
- `TranscriberChoiceChip` is the one pill for a filter with its count, a category or a heard spelling. A switch between views stays `TranscriberSegmentedControl`. A capsule is drawn with `TranscriberControlShape.capsule`, never with the SwiftUI `Capsule`.
- A page bar whose left part holds more than the search field passes `least`, and one with another side margin passes `inset`. The title form takes `inset` too, for a page whose content column is centred. A detail pane takes a `badge`, and `titleFont` with `titleSize` for a title one step larger.
- `DictionaryReviewLogic` reads the badge and the first category of a suggestion from the stored words. A variant starts with the category of the word it joins. A new word has none and is never guessed.
- `DictionarySuggestionEvidenceSearch` finds the sentence when a suggestion opens, off the main thread and in line bodies only. Sound is offered only from a recording that is still there. The peaks come from that file, and `RecordingWaveformData` slices them for one line.
- `DictionaryWordFixer` writes a copy of a meeting and reads it back before it changes the text. A copy that fails stops the change of that meeting. The store refuses a meeting that records or whose text changed. Undo restores only text the fix wrote.
- A near match runs after a meeting is saved and only while `enableNearMatchSuggestions` is on. It never changes text and opens no card. Reports and logs carry counts, never words or sentences.
- Later stands in `DictionarySuggestion.snoozedUntilDay`. The page holds the shown day and moves it at midnight, so the suggestion returns while the page stands open.
- The review queue takes the side panel length held at `DictionaryReviewMetrics.queueLeastWidth`, on the page background with one hairline.

### Meetings as one page

- `FoldersPageState` in `folders-tree.swift` holds the open folders, the scope and the panel state. `FolderBrowserSettings` holds only the sort per place. A stored view name of a removed view reads as nothing and keeps the sort.
- `MeetingsPaneMetrics` in `meetings-pane-metrics.swift` holds the width rules of list and panel. On a narrow page `panelCovers` puts the panel over the search and the list, under the week.
- The week stands on `TranscriberEventCard` in its row form, coloured by `CalendarFolderColour`. `MeetingsWeekLogic.isPast` reads past from the end time for every block, also an event with no recording.
- A coming event opens its panel in `folders-page.swift` with the join action at the top. People, folder, last time and open tasks come from the parts of `CalendarPageModel`, as in Calendar.
- `TranscriberActionBar` draws the way back of a scoped page from `backLabel` and `onBack`, before its glyph. `TranscriberFolderTreeRow` stands at the row step of the sidebar.
- `FoldersLibraryWelcomeLogic` decides the welcome: no meeting, no folder, the whole page and no search. `MeetingsWeekLogic.showsCalendarAccessLine` puts the calendar notice under the unfolded week, with the words and the action of the Calendar page.
- `FolderPanelLogic.stats` reads the next meeting of a folder also from the calendar, by the folder of the last meeting of each series. Its week bars are `TranscriberChartBar`, the bar of `TranscriberBarChart`.
- `TranscriberCloseButton` is the one transparent close cross, with a quiet plate under the pointer.
- `MeetingsReadingMemory` reads the notes of a row off the main thread in batches, with the rows ahead queued. A row draws at once and its open count lands with the batch. Its caches stay out of observation, because a refresh during a draw would redraw without end.
- A tick in the reading area saves only while the notes are still the text that was read.
- `TranscriberActionItemRow` has the layout `.faces` for a reading area beside a list. `TranscriberDecisionRow(showsRule: false)` is a plain bulleted list. Both stand at the callout step.
- A part that stays pinned while the grid scrolls takes the scroll as its own offset. A line drawn in the grid's coordinates must not subtract it again.

### Folders page

- `TranscriberFolderTreeRow` in `design-system/organisms/folder-tree-row.swift` draws one folder, meeting or older row over `FoldersTree`.
- `folders-page.swift` holds the page as an extension of `MeetingsView`. `folders-tree.swift` holds its pure rules.
- `FolderDragSession` in `folder-drag-session.swift` is the app's own drag for filing. A source takes `folderDragSource` and a drop place takes `folderDropPlate`. Every ending goes through one function. Never start a system drag for filing, since macOS then chooses the pointer.
- `TranscriberDragPlate` and `TranscriberDropOutline` in `design-system/molecules/drag-feedback.swift` draw the held row and the place that takes it. `TranscriberDropLine` draws a new order.
- A surface that floats over the page passes `covers: true` in its plate, so nothing behind it takes a drop.
- A view that does not clip reports a `visibleRect` past its own edges. Intersect it with `bounds` before you use it as a frame.
- `meetings-task-tick.swift` is the one guarded tick of an action item from a list page.
- Every question and message uses the one shared dialog, `TranscriberConfirmationCard` in `design-system/organisms/dialog.swift`, reached through `transcriberDialog` or `transcriberDeleteDialog`. `meetings-page-alerts.swift` applies them and holds the audio drop that the meeting list and the Folders page share.
- Timeline and Folders share one stored preview width between 240 and 560 points at the side panel standard. Desk stores the list width under its own name, because the stored value names the leading list there and the trailing pane in the other two. The Folders plan folds the preview at the standard width, so a chosen width never folds it away and never brings it back, and the drawn preview fits beside 400 points of list and the room the shown columns need.
- `MeetingsReadingMemory.loadedEntry` and its `recordLoader` read a record past the loaded rows off the main thread. `MeetingsReadingLayout.factsLine` keeps each middle dot on the line of the word before it.

### Chat page

- `chat-page-view.swift` hosts `MeetingChatView` with the surface `.page`. The page, the separate window and the floating panel share one coordinator. The sidebar row and the View menu open the page. `showMeetingChatWindowIndex()` opens the window for Settings, Models and Shortcuts.
- `ChatComposerCard` is the one framed composer of every surface. `ChatStepListView`, `ChatAnswerActionsView`, `ChatFollowUpsView` and `ChatSourcePane` are shared parts for a docked chat.
- A turn stores optional `followUps`, `steps`, `askedAt` and `answeredAt`. Each reads as nil on an older chat, and missing follow-ups never fail an answer.
- `ChatPageStepLogic.readCitations(addedBy:before:recorded:)` is the one rule for the meetings an answer really read. The pane never guesses one.
- `chatLastScope` keeps the scope used last. A range of the last 30 days moves with the day.
- A citation plate has square corners, because a text run takes a fill and no rounding. It has no spoken label of its own, so the source card carries the words.

### Chat beside a meeting

- `ChatDockedColumnView` hosts `MeetingChatView` with the surface `.docked` beside a finished meeting. `ChatBesideMeetingLayout.route(entry:status:pageWidth:factor:)` decides between the column and the floating panel. The menu entry Ask about this meeting still opens the window.
- The column takes the upper bound of the side panel width while the note keeps its least width, and shrinks to the lower bound below that. It never reads a share of the page width.
- A turn stores an optional `suggestion` and an optional `answerKind`. Both read as nil on an older chat, and a wrong kind never fails an answer.
- `MeetingChatStore.setSuggestion` keeps one waiting line per finished turn. The line belongs to no note text, so copy, export and search never hold it.
- Keep writes My notes through the open editor as one undo step, or through the store where no editor stands. The card leaves only after `hasPersistedMeetingManualNotes` reads the line back. `ChatNoteSuggestionLogic.alreadyInNotes` keeps a second Keep from adding it again.
- Keep, Discard and a reload act on the meeting the line itself names. A reload that lands after a change of meeting writes nothing.
- A narrow finished page scrolls as a whole while a line waits, by `MeetingPageLayout.pageScrolls`. The rule reads no measured height, so it can not swing. The editor sets no least height there, because a flexible frame would shrink it and the cards would cover the note.

### Models by job

- `ModelsJob` in `models-jobs.swift` names the four jobs. A job reads and writes its own stored choice, so Use never moves another job. All models and a search open the full list, and so does a page that points at one model.
- `ModelSpeedStore` keeps the audio and processing seconds of finished runs and nothing else. A speed stands after five runs of at least three seconds with two minutes of audio together.
- `ModelAccuracyRecord` needs its source, test set, language and date. A record with an empty field is not used. The shipped list is empty.
- A score column stands only where a visible row has a figure. `ModelsJobsLogic.statusWord` gives the state for one job, so a model that serves another job reads Downloaded.
- `ModelsCompareView` writes one minute of a recording with two models. `ModelsCompareOwner` holds the meeting, the minute and both models as one choice with one task. Every change goes through it, only the newest choice starts a run and closing it ends all work. `ModelsCompareRunner` takes every step handed in, so its tests load no model.
- `isModelsComparing` stays true until the models in use are loaded again, also after the page closed. Work on models and an import wait for it. A meeting or a dictation calls `cancelActiveModelsCompare` and goes on.

### Global search panel

- The dashboard hands `DashboardSidebarPresentation` to `GlobalSearchOverlay`. An overlay beside the page views gets nothing from their environment, and an optional read there fails without a word.
- `GlobalSearchTransition.panelLeading` places the panel over the content. The sidebar width comes from `DashboardWindowLayout.inlineWidth(for:)`, never from a number of its own.
- `GlobalSearchRecentsStore` keeps search words, meeting ids and times, never titles or note text. Privacy mode records and shows nothing. Titles are read back by id in one query off the main thread.
- A list that is read late reserves its rows from the stored count, so the panel takes its height once.
- `TranscriberActionBar`, `TranscriberSearchBar` and `TranscriberListRow` have options for this panel: `leadingInset`, `showsQuietLeadingLabel`, `separatesSharedActions`, `leadingSymbolSize`, `showsPlainClearButton` and `belowLineSize`. Their defaults leave every other page as it is.

### Buttons and check boxes in a dialog

- A filled or bordered button takes `TranscriberButtonLabel`, also when its words come with a glyph. The style fills at the bounds of the label, so a plain `Label` stands against the edge.
- A check box takes `ZoomedCheckboxStyle`. The system box draws dark on dark in a dark sheet.
- In a dialog that deletes, Cancel answers Return and Escape and the confirm button carries no shortcut.

---

## 3. ONE ACTION PANEL, NO NATIVE DROPDOWN MENUS

- Never add a native `Menu`, menu-style `Picker`, `NSPopUpButton`, `NSMenu`, `.contextMenu` or `.popover` for a dropdown or choice list. Use `TranscriberActionPanel` for a menu. Native popovers remain for cards and editors, such as the meeting-chat citation, not for choice lists.
- Every item with item actions opens the shared action panel: right click, Control-click, Shift-F10 or the context-menu key shows only that item's actions in the floating Menu panel window. A pointer-opened context request uses the press x and the item's top in screen coordinates. Keyboard opening uses the focused item's leading-top anchor. The panel can cross window edges and flips and clamps to the visible screen frame. Command-K remains an in-window overlay.
- Command-K opens a panel that filters by typing and never takes a key a menu item owns. Label the item group with the item's title and the global group with the page name.
- A menu trigger shows the shared menu label and optional caretDown indicator. Do not add a second menu path beside the action panel.

---

## 4. PAGE-LOCAL EDITABLE CARDS

Insights composes its existing `TranscriberCard` content with the page-local `InsightsEditableCard`. Use `TranscriberGripDots` for the grip and `TranscriberRevealedButtonStyle(base:isVisible:)` for the grip and Hide. The grip uses base `.transcriber(.quiet, compresses: false)` with `isVisible: true` and a light label at rest that turns clear with `showsControls`. Hide uses base `.transcriber(.secondary)` with `isVisible: showsControls`, where `showsControls == hovering || restingHover || focused || hideFocused || dragging`. Use `TranscriberMenuTrigger` for Cards and `.transcriberItemContextMenu` for Move earlier, Move later and Hide. The control stack applies `.allowsHitTesting(showsControls)`, so a resting grip takes no press from the card. Never add a native menu or a second card chrome for this pattern.

`insights-layout.swift` owns the card names, pure packing, preference store and undo session. `insights-card-editing.swift` owns the direct-child flow layout and drag state. Layout, keyboard focus and the drag target join `InsightsCardsInputs`. Drag offset and pointer hover stay outside it, so continuous movement does not describe the cards again. Fields, charts and open panels keep their own Escape, arrow and Command-Z behavior. A new shared view still needs the `Transcriber` prefix, a manifest entry and its component page, while these page-local Insights types stay out of the shared component tiers.

### Insights figures and charts

- `TranscriberLineChart` draws recorded time per week or month. `TranscriberLineChartLogic` owns its axis, its resampling and the spacing of its labels.
- A bar chart with one solid ramp and `showsAxis` false suits a card whose footer names the figures. The calendar heatmap takes `coloring`, by words or by streak.
- A trend whose steadiness is the message draws straight from zero without a fill: `straight`, `showsArea: false` and `fromZero: true` on `TranscriberSparkline`.
- The ranking of people, folders and templates stays outside the Insights snapshot. Save image, Copy image and Copy summary read the snapshot alone, so no name can reach them.
- A card a person adds by hand stands in `InsightsCardLayout.addedByHand` and starts hidden in every saved order.
- `InsightsPageLogic.columnCount(detailWidth:factor:)` gives the card columns: one under the narrow breakpoint, then `TranscriberFluidLength.columns` for the content width with `InsightsPageMetrics.columnMinimum`, at most `columnMaximum`. Widths compare in points at actual size, so a larger zoom holds fewer columns in the same window.
- `InsightsCardLayout.packing(_:columns:)` fills rows in the saved order by `InsightsCard.span(columns:)`. `InsightsCardFlowLayout` divides each row by the same spans, so a row that cannot be filled shares its width among its cards. The count stands in `InsightsCardsInputs`, so a resize step that keeps it describes no card again.
- `InsightsPageMetrics.cardGap` is the one gap between cards. A chart over two lines of text takes `TranscriberChartMetrics.plotHeightStory`.
- A page inside a page steps back with `TranscriberPageBar(back:title:onBack:controls:)`.

### Menus, pointers and cut text

- A dropdown is as wide as the longest row of the page it shows, measured from the drawn rows, with 16 points at each side. A submenu takes its own width. A name stops at 440 and a description wraps at 330. Never guess a width from a letter count and never fix one without a reason.
- Open a dropdown from `TranscriberMenuAnchorModel.listAnchor()`. It gives 8 points under a filled or edged control and 0 under a clear one, as the trigger's style reports, and it turns `TranscriberTriggerCaret` up while the panel is open.
- A tick stands at the right of its row. No dropdown row shows a Return key cap.
- A clickable part takes `transcriberClickable()` from its shared style, or `.buttonStyle(.transcriberPlain)`. A tap gesture that opens or picks takes `transcriberPointer()`. A field takes the text cursor over all of itself. Drag grips keep `DragHandCursorOwner`.
- The pointer of a control comes from `TranscriberPointerKind` in `design-system/atoms/pointer-and-cut.swift`: hand, text and arrow, and a disabled control shows the arrow whatever it would show otherwise. Its tooltip is the app own tip of `design-system/atoms/hover-tip.swift`, because the system tip never showed in the main window.
- A heading or a dialog text that wraps uses the shared wrap part `TranscriberTextWrap` in `design-system/atoms/text-wrap.swift`, with its `balance` mode for even lines or its `pretty` mode to join a lonely last word, never a hand-set width.
- A text that may be cut uses `transcriberCut(_:lines:)` in place of `lineLimit` and `truncationMode`. A control with an explanation uses `transcriberHelp(_:)`, so the whole text comes first.

### Drag hand cursor

`TranscriberDragHandCursorModifier` and `DragHandCursorOwner` in `design-system/atoms/drag-hand-cursor.swift` own the open hand, closed hand and arrow for dedicated drag grips and headings. Apply `.dragHandCursor(isDragging:)` only where dragging is the direct action. Click-first rows, the notes plus and the Curiosities disclosure keep the arrow. Hover stays inside the modifier and its hit-test-transparent AppKit tracking view, so it does not redraw the page or change focus, help or VoiceOver.

Notes blocks and Insights cards own their drag gestures. Their tracking view reasserts the closed hand after mouse events and releases it on release, Escape, disappearance, hiding and key-window loss. Folder grips and sidebar section headings use system drags. `FolderDragSession` and `SidebarDragSession` request the closed hand only at their existing boundaries and clear it with the provider, because macOS owns the pointer during those drags. `DragHandCursorTests` covers the owner with an injected setter and reads the integration sources. It uses no preference domain, library or notification bus. A person still needs to see the actual pointer, especially during a system drag.

### Whole names of cut sidebar rows

`SidebarNameProbe`, `SidebarNameTipKey` and `SidebarNameTipOverlay` in `design-system/organisms/sidebar-view.swift` show a cut folder name or running meeting title whole. The probe stands only behind the name under the pointer, because measuring every row would cost each step of a window resize. The window draws the name from an anchor preference, so the narrow column never clips it. Leave the system `.help` empty while the name is cut, or two tooltips show.

## 5. NATIVE UI, INPUT AND RECORDING LIFECYCLE

- Reuse the design system in `app/native/sources/native-app/design-system/` for chat presentation and icons. Keep provider, settings and persistence policy in Skilled Transcriber. Preserve upstream credits and licences and update the component documentation when adding adapted components.
- Use `TranscriberRevealedButtonStyle(base:isVisible:)` when a shared button hides its drawing at rest. Hidden drawing leaves these buttons keyboard- and VoiceOver-reachable.
- Show actual tool operations and provider-designated reasoning summaries only. Never label generic progress as model reasoning or expose encrypted or raw reasoning. Use one active thinking indicator with Reduce Motion support.
- Native text inputs must accept dictation, paste, IME composition, selection and undo. Test pointer clicks as well as accessibility actions. Decorative borders and overlays must not intercept controls, and clipped content must not cover adjacent headers.
- Verify composer focus after mounting, collapse and reopen, New chat and index navigation. Copy copies the answer with visible confirmation. Full provenance and model metadata belong in export, not the ordinary clipboard.
- Keep notch and floating indicators consistent with the same recording or request state. Dismissing UI or pressing Escape must not stop an established meeting. Meeting stop actions remain explicit.
- For affected behaviour, run the relevant navigation, presentation, storage, transport or recording lifecycle regressions. Use manual native checks for focus, hit testing, dictation and undo. Unit tests alone do not establish those interactions.
- Documentation-only changes do not require an app rebuild. Report validation against the actual tested commit and app lane, and distinguish pending or skipped review checks from approvals.
