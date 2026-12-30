// ───────────────────────────────────────────────────────────────
// MODULE: Meetings State Shots
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The pictures of the states of Meetings and its activity feed, for the screenshot reference. Every
// name, title and address in them is invented.
import AppKit
import EventKit
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

@MainActor
enum MeetingsStateShots {
    typealias Shot = ScreenshotReferenceRenderTests.Shot

    private static let window = NSSize(width: 1225, height: 800)
    private static let missing = "Zorvanex"
    private static let now = SampleLibrary.base.addingTimeInterval(1_800)

    static func screens() -> [Shot] {
        [
            page("60a-meetings-search-empty-unfiled", "The same search inside Unfiled, with Clear search and Search all meetings") { fixture in
                fixture.showFolderBrowser(folder: "Unfiled", query: missing)
            },
            page("60a2-meetings-folder-search-miss", "A search inside Client projects for a word no meeting there holds: No matches for the word, searched in Client projects, with Clear search and Search all meetings") { fixture in
                fixture.showFolderBrowser(folder: "Client projects", query: missing)
            },
            page("60b-meetings-folder-empty", "An empty folder: Empty folder with Drag a meeting here or start one in this folder, and Start meeting and Import audio under it") { fixture in
                fixture.showFolderBrowser(folder: "Archive")
            },
            own("60c-meetings-unfiled-empty", "Unfiled when every meeting is in a folder: Everything is filed, without a button") { fixture in
                seedFiledMeeting(fixture)
                fixture.controller.openFolderBrowser(.unfiled)
            },
            own("60d-meetings-filters-empty", "A date range that holds no meeting: No meetings match these filters with Clear filters, and the range as a chip in the page bar") { fixture in
                seedFiledMeeting(fixture)
                fixture.controller.openFolderBrowser(.all)
            }.opening { _, window in pickLastWeek(in: window) },
            page("60y-meetings-rest-coming", "The Meetings page at rest: the week over the grouped folders with no panel open and no keyboard mark on a row") { fixture in
                fixture.showFolderBrowser()
                fixture.seedTodayEvents()
            },
            page("60y3-meetings-first-arrow", "The Meetings page after one arrow down: the first row on its plate") { fixture in
                fixture.showFolderBrowser()
                fixture.seedTodayEvents()
            }.opening { _, window in pressDown(in: window) },
            page("60x-meetings-folder-menu", "The right click menu of a folder on the Folders page: open, the two ways to add a folder, rename, move, the steps and delete last") { fixture in
                fixture.showFolderBrowser(folder: "Client projects")
                fixture.controller.openFoldersPage()
            }.opening { fixture, _ in openFolderMenu(of: fixture) },
            page("60f-meetings-date-range", "Meetings of the last week: the Last week chip with its cross in the tools row") { $0.showToday() }
                .opening { _, window in pickLastWeek(in: window) },
            page("60g-meetings-privacy-narrow", "Privacy on in a narrow page: the field on the first line, its controls in one group under it, and the note below", size: narrow) { fixture in
                fixture.showToday()
                fixture.appState.privateMode = true
            },
            page("60h-meetings-narrow-search", "A narrow page searched for \"launch\": the rows of the wide page with their match counts, and Open meeting, Move and Actions in the bar", size: narrow) { fixture in
                fixture.showToday()
                fixture.listSearch = "launch"
            },
            keepsSeeded(page("60i-meetings-narrow-search-empty", "A narrow search without a match, across the whole width", size: narrow) { fixture in
                fixture.showToday()
                fixture.listSearch = missing
            }),
            page("60j-meetings-150", "Meetings in the 1225 point window at 150 percent: the Today band, one list level under the page bar and Open meeting, Move and Actions in the bar", zoom: .percent150) { $0.showToday() },
            page("60l-meetings-1500-150", "Meetings in a 1500 point window at 150 percent: the list beside the reading area under the Today band and the page bar", size: NSSize(width: 1500, height: 900), zoom: .percent150) { $0.showToday() },
            page("60m-meetings-1120", "Meetings at the size the app opens in: the list beside the reading area under the Today band and the page bar", size: NSSize(width: 1120, height: 790)) { $0.showToday() },
            page("60n-meetings-1029", "Meetings in a 1029 point window: the list beside the small reading area under the Today band and the page bar", size: NSSize(width: 1029, height: 790)) { $0.showToday() },
            page("60o-meetings-1920", "Meetings in a large window: the preview grows with it", size: NSSize(width: 1920, height: 1080)) { $0.showToday() },
            page("60p-meetings-interrupted", "A meeting whose recording stopped without an end, while nothing records: Interrupted in its row, its week block and its panel") { fixture in
                fixture.showToday()
                let id = fixture.seedTodayMeeting("Halvik handover", start: SampleLibrary.base.addingTimeInterval(-3_600), status: .recording)
                fixture.appState.isMeetingRecording = false
                fixture.renderSelection = .meeting(id)
            },
            page("60q-activity-search-empty", "Activity searched for a word it does not hold: No activity matches with Clear search, under the path Meetings and All activity") { fixture in
                fixture.show(.meetings)
                fixture.appState.meetingsActivity = .all
                fixture.listSearch = missing
            },
            own("60r-activity-empty", "Activity with nothing in it yet: No activity yet, and what appears here") { fixture in
                fixture.appState.meetingsActivity = .all
            },
            page("60s-activity-150", "Activity at 150 percent: the path back to Meetings, the figures and the rows", zoom: .percent150) { fixture in
                fixture.show(.meetings)
                fixture.appState.meetingsActivity = .all
            },
            own("60t-meetings-957", "The smallest wide page, a pane of 760 points: long titles cut in the list with their date and length under them, the chosen meeting read whole beside the list with its faces under the facts, and the live meeting in the Today band", size: NSSize(width: 957, height: 790), prepare: seedLongRows),
            own("60u-meetings-long-rows-150", "The same rows in a 1500 point window at 150 percent, with one live and one interrupted recording", size: NSSize(width: 1500, height: 900), zoom: .percent150, prepare: seedLongRows),
            own("60v-activity-live-and-interrupted", "Activity while a meeting records: Recording on that one and Interrupted on the older one, badge and glyph alike") { fixture in
                seedLongRows(fixture)
                fixture.appState.meetingsActivity = .all
            },
            page("60f-person", "Cards with one person in the last week: the person and the range as chips with crosses in the page bar") { fixture in
                fixture.showFolderBrowser(folder: "Workshops")
            }
                .opening { _, window in
                    pickLastWeekAndFirstPerson(in: window)
                },
            page("60w-meetings-1410x690", "Meetings in a low window at 150 percent: the Today band and one list level under the page bar, with no preview pane", size: NSSize(width: 1410, height: 690), zoom: .percent150) { $0.showToday() },
            page("60w2-meetings-1440x900", "The tightest wide page, 1440 points at 150 percent: the list beside the reading area under the Today band and the page bar, with the list as the widest pane", size: NSSize(width: 1440, height: 900), zoom: .percent150) { $0.showToday() },
            own("60y4-meetings-preview-narrow-people", "Desk on the smallest wide page with one meeting and four people chosen: the narrowest preview, its People row naming every person whole beside the list", size: NSSize(width: 957, height: 790), prepare: seedFourPeople),
            own("60y-path-deep", "A folder four levels down on a narrow page: the middle of the path folds and the last part stands whole", size: narrow) { fixture in
                seedDeepFolder(fixture)
            },
            own("60y-path-deep-150", "The same path at 150 percent", zoom: .percent150) { fixture in
                seedDeepFolder(fixture)
            },
            // The 150 run draws the 150 form of this shot; a second name pinned at 150 would
            // repeat its bytes, so the base alone carries both zooms.
            own("60z-many-rows", "A library of 200 meetings: the newest two rows in Unfiled with the rest folded behind Show older meetings", zoom: .percent100, prepare: seedManyRows),
            page("60z1-meeting-starting", "A meeting on its way: the Starting banner with Cancel over the list") { fixture in
                fixture.showToday()
                fixture.appState.isMeetingStarting = true
            },
            page("60z2-meeting-failed", "A meeting that did not start: the cause and the way to try again over the list") { fixture in
                fixture.showToday()
                fixture.appState.meetingStartFailure = MeetingStartFailure(cause: "The audio device did not finish starting.")
            },
            own("meetings-1", "Meetings: the week timeline over the folders, no panel", size: NSSize(width: 1440, height: 900)) { fixture in
                seedDrawingMeetings(fixture)
            },
            own("meetings-2", "Meetings: a meeting chosen, its panel open with Open meeting at the top", size: NSSize(width: 1440, height: 900)) { fixture in
                seedDrawingMeetings(fixture)
                chooseDrawingMeeting(fixture, "Zorvane quarterly planning")
            },
            own("meetings-3", "Meetings: Client projects chosen, its folder panel open", size: NSSize(width: 1440, height: 900)) { fixture in
                seedDrawingMeetings(fixture)
                chooseDrawingFolder(fixture, "Client projects")
            },
            own("meetings-4", "Meetings scoped to Client projects, with the way back", size: NSSize(width: 1440, height: 900)) { fixture in
                seedDrawingMeetings(fixture)
                if let id = fixture.appState.folders.first(where: { $0.name == "Client projects" })?.id {
                    fixture.controller.openFoldersPage(scopedTo: id)
                }
            },
            own("meetings-5", "Meetings: next week with meetings, its first busy day ringed, the month picker open", size: NSSize(width: 1440, height: 900)) { fixture in
                seedDrawingMeetings(fixture)
                let calendar = Calendar.current
                fixture.weekRender = MeetingsWeekRenderState(
                    weekStart: calendar.date(from: DateComponents(year: 2026, month: 12, day: 14)),
                    pickerOpen: true)
            },
            own("meetings-1-150", "Meetings at 150 percent: the week timeline over the folders", size: NSSize(width: 1440, height: 900), zoom: .percent150) { fixture in
                seedDrawingMeetings(fixture)
            },
            own("meetings-3-150", "Meetings at 150 percent: the folder panel covering the search and list under the week", size: NSSize(width: 1440, height: 900), zoom: .percent150) { fixture in
                seedDrawingMeetings(fixture)
                chooseDrawingFolder(fixture, "Client projects")
            },
            own("meetings-3-hover", "Meetings: Client projects chosen, its folder panel open with the close cross under the pointer", size: NSSize(width: 1440, height: 900)) { fixture in
                seedDrawingMeetings(fixture)
                chooseDrawingFolder(fixture, "Client projects")
                fixture.browserRender = MeetingsFolderBrowserRenderState(panelCloseHovered: true)
            },
            own("meetings-1-small", "Meetings in the smallest wide window: the week timeline over the folders", size: NSSize(width: 957, height: 790)) { fixture in
                seedDrawingMeetings(fixture)
            },
            own("meetings-1-1920", "Meetings in a 1920 point window: the week timeline over the folders", size: NSSize(width: 1920, height: 1080)) { fixture in
                seedDrawingMeetings(fixture)
            },
            own("meetings-6", "Meetings: a coming meeting chosen on the timeline, its panel open with Join and transcribe at the top, the capture mode and models under it, and the people, folder, last time and open tasks of its series", size: NSSize(width: 1440, height: 900)) { fixture in
                seedDrawingMeetings(fixture)
                // The last meeting of the Quillet series stands in the store with its
                // summary and open tasks, and the coming event carries its people.
                let lastStart = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 3, hour: 14)) ?? now
                _ = try? fixture.store.insertMeeting(
                    title: "Quillet sync", calendarEventID: nil,
                    startTime: lastStart, endTime: lastStart.addingTimeInterval(30 * 60),
                    rawTranscript: "",
                    formattedNotes: "## Summary\nThe sync kept the shorter header and moved the launch check to Friday.\n\n## Action items\n- [ ] Send the Quillet notes {owner=Sam Ortiz, due=2026-12-12}\n- [ ] Check the partner list {owner=Avery Quinn}",
                    micAudioPath: nil, systemAudioPath: nil,
                    calendarOccurrence: CalendarOccurrenceReference(
                        provider: .eventKit, calendarID: nil, eventID: "drawing-thu-quillet-last",
                        seriesID: "drawing-quillet-series", originalStartTime: lastStart),
                    folderID: fixture.appState.folders.first { $0.name == "Product" }?.id)
                fixture.controller.syncAppState()
                if let index = fixture.appState.upcomingCalendarEvents.firstIndex(where: { $0.id == "drawing-thu-quillet" }) {
                    fixture.appState.upcomingCalendarEvents[index].calendarOccurrence = CalendarOccurrenceReference(
                        provider: .eventKit, calendarID: nil, eventID: "drawing-thu-quillet",
                        seriesID: "drawing-quillet-series",
                        originalStartTime: fixture.appState.upcomingCalendarEvents[index].startDate)
                    fixture.appState.upcomingCalendarEvents[index].attendees = [
                        CalendarAttendee(identifier: "avery.quinn@example.com", displayName: "Avery Quinn", emailAddress: "avery.quinn@example.com"),
                        CalendarAttendee(identifier: "jordan.vale@example.com", displayName: "Jordan Vale", emailAddress: "jordan.vale@example.com"),
                    ].compactMap { $0 }
                }
                fixture.appState.isMeetingRecording = false
                fixture.appState.foldersPage.chosenWeekEvent = "drawing-thu-quillet"
                fixture.appState.foldersPage.panelOpen = true
            },
            own("meetings-7", "Meetings: the live recording chosen, its panel open under the week timeline", size: NSSize(width: 1440, height: 900)) { fixture in
                seedDrawingMeetings(fixture)
                chooseDrawingMeeting(fixture, "Team standup")
            },
            own("meetings-8", "Meetings: the coming Quillet sync line under the pointer on the week timeline", size: NSSize(width: 1440, height: 900)) { fixture in
                seedDrawingMeetings(fixture)
                fixture.weekRender = MeetingsWeekRenderState(
                    weekStart: nil, pickerOpen: false, hoveredCard: .event("drawing-thu-quillet"))
            },
            own("meetings-9", "Meetings: the Zorvane quarterly planning row under the pointer in the list", size: NSSize(width: 1440, height: 900)) { fixture in
                seedDrawingMeetings(fixture)
                if let folderID = fixture.appState.folders.first(where: { $0.name == "Client projects" })?.id {
                    fixture.appState.foldersPage.open.insert(folderID)
                }
                if let id = fixture.appState.folderBrowserMeetings.first(where: { $0.title == "Zorvane quarterly planning" })?.id {
                    fixture.browserRender = MeetingsFolderBrowserRenderState(hoveredItem: .meeting(id))
                }
            },
            own("meetings-10", "Meetings: an empty week, the strip keeps its shape with no blocks", size: NSSize(width: 1440, height: 900)) { fixture in
                seedDrawingMeetings(fixture)
                fixture.weekRender = MeetingsWeekRenderState(
                    weekStart: Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 21)),
                    pickerOpen: false)
            },
            own("meetings-12", "Meetings on first use: the week timeline over an empty library, the welcome with Start meeting and Import audio under it, and no search row or column heads", size: NSSize(width: 1440, height: 900)) { fixture in
                fixture.todayNow = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 10, hour: 13, minute: 35))
                fixture.controller.updateConfig { $0.meetingsTodayFolded = false }
                fixture.appState.calendarAccess = CalendarAccessSnapshot(status: .fullAccess, accountReadable: false)
            },
            own("meetings-12-150", "Meetings on first use at 150 percent: the week timeline over an empty library, the welcome with Start meeting and Import audio under it, and no search row or column heads", size: NSSize(width: 1440, height: 900), zoom: .percent150) { fixture in
                fixture.todayNow = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 10, hour: 13, minute: 35))
                fixture.controller.updateConfig { $0.meetingsTodayFolded = false }
                fixture.appState.calendarAccess = CalendarAccessSnapshot(status: .fullAccess, accountReadable: false)
            },
            own("meetings-12-small", "Meetings on first use in the smallest wide window: the week timeline over an empty library, the welcome with Start meeting and Import audio under it, and no search row or column heads", size: NSSize(width: 957, height: 790)) { fixture in
                fixture.todayNow = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 10, hour: 13, minute: 35))
                fixture.controller.updateConfig { $0.meetingsTodayFolded = false }
                fixture.appState.calendarAccess = CalendarAccessSnapshot(status: .fullAccess, accountReadable: false)
            },
            own("meetings-13", "Meetings without calendar access: the week holds the recorded meetings only and stands unfolded, with one quiet line under it naming the missing access with its button", size: NSSize(width: 1440, height: 900)) { fixture in
                seedDrawingMeetings(fixture)
                fixture.controller.updateConfig {
                    $0.meetingsTodayFolded = false
                    $0.onboardingUseCase = OnboardingUseCase.meetings.rawValue
                    $0.showCalendarAccessRow = true
                }
                fixture.appState.upcomingCalendarEvents = []
                fixture.appState.laterCalendarEvents = []
                fixture.appState.calendarAccess = CalendarAccessSnapshot(status: .denied, accountReadable: false)
            },
            own("meetings-13-150", "Meetings without calendar access at 150 percent: the week holds the recorded meetings only and stands unfolded, with one quiet line under it naming the missing access with its button", size: NSSize(width: 1440, height: 900), zoom: .percent150) { fixture in
                seedDrawingMeetings(fixture)
                fixture.controller.updateConfig {
                    $0.meetingsTodayFolded = false
                    $0.onboardingUseCase = OnboardingUseCase.meetings.rawValue
                    $0.showCalendarAccessRow = true
                }
                fixture.appState.upcomingCalendarEvents = []
                fixture.appState.laterCalendarEvents = []
                fixture.appState.calendarAccess = CalendarAccessSnapshot(status: .denied, accountReadable: false)
            },
            own("meetings-13-small", "Meetings without calendar access in the smallest wide window: the week holds the recorded meetings only and stands unfolded, with one quiet line under it naming the missing access with its button", size: NSSize(width: 957, height: 790)) { fixture in
                seedDrawingMeetings(fixture)
                fixture.controller.updateConfig {
                    $0.meetingsTodayFolded = false
                    $0.onboardingUseCase = OnboardingUseCase.meetings.rawValue
                    $0.showCalendarAccessRow = true
                }
                fixture.appState.upcomingCalendarEvents = []
                fixture.appState.laterCalendarEvents = []
                fixture.appState.calendarAccess = CalendarAccessSnapshot(status: .denied, accountReadable: false)
            },
            own("meetings-3-small", "Meetings in the smallest wide window with the folder panel covering the search and list under the week", size: NSSize(width: 957, height: 790)) { fixture in
                seedDrawingMeetings(fixture)
                chooseDrawingFolder(fixture, "Client projects")
            },
            own("meetings-2-150", "Meetings at 150 percent with the meeting panel covering the search and list under the week", size: NSSize(width: 1440, height: 900), zoom: .percent150) { fixture in
                seedDrawingMeetings(fixture)
                chooseDrawingMeeting(fixture, "Zorvane quarterly planning")
            },
            own("meetings-week-all-days", "Meetings with all days shown: Saturday and Sunday stand empty beside the busy days", size: NSSize(width: 1440, height: 900)) { fixture in
                seedDrawingMeetings(fixture)
                fixture.weekRender = MeetingsWeekRenderState(hideEmptyDays: false)
            },
            own("meetings-week-hide-on", "Meetings with empty days hidden: Monday to Friday stand and share the width", size: NSSize(width: 1440, height: 900)) { fixture in
                seedDrawingMeetings(fixture)
                fixture.weekRender = MeetingsWeekRenderState(hideEmptyDays: true)
            },
            own("meetings-week-three-days", "Meetings with empty days hidden in the next week: Monday, Tuesday and Wednesday stand", size: NSSize(width: 1440, height: 900)) { fixture in
                seedDrawingMeetings(fixture)
                fixture.weekRender = MeetingsWeekRenderState(
                    weekStart: Calendar.current.date(
                        from: DateComponents(year: 2026, month: 12, day: 14)),
                    hideEmptyDays: true)
            },
            own("meetings-week-one-day", "Meetings with one busy day hidden to it: the block stands as a capped card", size: NSSize(width: 1440, height: 900)) { fixture in
                seedDrawingMeetings(fixture)
                let start = Calendar.current.date(
                    from: DateComponents(year: 2026, month: 12, day: 16, hour: 10)) ?? now
                fixture.appState.upcomingCalendarEvents = [
                    UnifiedCalendarEvent(
                        id: "only-sync", title: "Only sync", startDate: start,
                        endDate: start.addingTimeInterval(1_800), isAllDay: false,
                        source: .eventKit,
                        meetingURL: URL(string: "https://meet.example.com/abc-defg-hij"))
                ]
                fixture.weekRender = MeetingsWeekRenderState(
                    weekStart: Calendar.current.date(
                        from: DateComponents(year: 2026, month: 12, day: 14)),
                    hideEmptyDays: true)
            },
            own("meetings-week-none-hide-on", "Meetings with empty days hidden in an empty week: all seven days stand", size: NSSize(width: 1440, height: 900)) { fixture in
                seedDrawingMeetings(fixture)
                fixture.weekRender = MeetingsWeekRenderState(
                    weekStart: Calendar.current.date(
                        from: DateComponents(year: 2026, month: 12, day: 21)),
                    hideEmptyDays: true)
            },
            own("meetings-week-hide-on-150", "Meetings at 150 percent with empty days hidden", size: NSSize(width: 1440, height: 900), zoom: .percent150) { fixture in
                seedDrawingMeetings(fixture)
                fixture.weekRender = MeetingsWeekRenderState(hideEmptyDays: true)
            },
            own("meetings-week-hide-on-small", "Meetings in the smallest wide window with empty days hidden", size: NSSize(width: 957, height: 790)) { fixture in
                seedDrawingMeetings(fixture)
                fixture.weekRender = MeetingsWeekRenderState(hideEmptyDays: true)
            },
            own("meetings-week-hide-on-panel", "Meetings with empty days hidden and a meeting panel open", size: NSSize(width: 1440, height: 900)) { fixture in
                seedDrawingMeetings(fixture)
                fixture.weekRender = MeetingsWeekRenderState(hideEmptyDays: true)
                chooseDrawingMeeting(fixture, "Zorvane quarterly planning")
            },
            own("meetings-week-hide-past-on", "Meetings with past days hidden: the strip starts at today, Thursday, and the days after it share the width", size: NSSize(width: 1440, height: 900)) { fixture in
                seedDrawingMeetings(fixture)
                fixture.weekRender = MeetingsWeekRenderState(hideEmptyDays: false, hidePastDays: true)
            },
            own("meetings-week-hide-past-on-small", "Meetings in the smallest wide window with past days hidden: the strip starts at today, Thursday", size: NSSize(width: 957, height: 790)) { fixture in
                seedDrawingMeetings(fixture)
                fixture.weekRender = MeetingsWeekRenderState(hideEmptyDays: false, hidePastDays: true)
            },
            own("meetings-week-hide-past-empty-on", "Meetings with past days and empty days hidden together: today and the busy days after it stand and share the width", size: NSSize(width: 1440, height: 900)) { fixture in
                seedDrawingMeetings(fixture)
                fixture.weekRender = MeetingsWeekRenderState(hideEmptyDays: true, hidePastDays: true)
            },
            own("meetings-week-past-kinds", "The week with every kind of block: a past recorded meeting grey in its words beside its folder bar, a past event never recorded in white words, a live recording in coral and a coming event in white", size: NSSize(width: 1440, height: 900)) { fixture in
                seedWeekKinds(fixture)
                fixture.weekRender = MeetingsWeekRenderState(hideEmptyDays: false)
            },
            own("meetings-week-folded-new", "Meetings with the week folded: the header title left, Calendar and Timeline right", size: NSSize(width: 1440, height: 900)) { fixture in
                seedDrawingMeetings(fixture)
                fixture.controller.updateConfig { $0.meetingsTodayFolded = true }
            },
            own("meetings-week-long-title-hover", "Meetings: a long coming title under the pointer with Join over its end", size: NSSize(width: 1440, height: 900)) { fixture in
                seedDrawingMeetings(fixture)
                let start = Calendar.current.date(
                    from: DateComponents(year: 2026, month: 12, day: 11, hour: 16, minute: 30)) ?? now
                fixture.appState.upcomingCalendarEvents.append(UnifiedCalendarEvent(
                    id: "long-title", title: "Regional partner launch alignment discussion",
                    startDate: start, endDate: start.addingTimeInterval(1_800),
                    isAllDay: false, source: .eventKit,
                    meetingURL: URL(string: "https://meet.example.com/abc-defg-hij")))
                fixture.weekRender = MeetingsWeekRenderState(hoveredCard: .event("long-title"))
            },
            own("meetings-privacy-list", "Meetings with Privacy on: its note stands inside the list over the top folder", size: NSSize(width: 1440, height: 900)) { fixture in
                seedDrawingMeetings(fixture)
                fixture.appState.privateMode = true
            },
            own("meetings-privacy-scrolled", "Meetings with Privacy on, the list scrolled: the note has scrolled away with the rows") { fixture in
                seedDrawingMeetings(fixture)
                fixture.appState.privateMode = true
            }.opening { _, window in scrollListDown(in: window) },
            own("meetings-panel-recording", "Meetings: a chosen meeting with a saved recording, its fact line says Recording saved", size: NSSize(width: 1440, height: 900)) { fixture in
                seedDrawingMeetings(fixture)
                let start = Calendar.current.date(
                    from: DateComponents(year: 2026, month: 12, day: 9, hour: 10)) ?? now
                _ = try? fixture.store.insertMeeting(
                    title: "Recorded planning", calendarEventID: nil, startTime: start,
                    endTime: start.addingTimeInterval(1_800), rawTranscript: "",
                    formattedNotes: "## Summary\nThe recorded plan stands.\n\n## Action items\n- [ ] Send the plan",
                    micAudioPath: nil, systemAudioPath: nil,
                    savedRecordingPath: "synthetic-recording.m4a",
                    folderID: fixture.appState.folders.first { $0.name == "Client projects" }?.id)
                fixture.controller.syncAppState()
                chooseDrawingMeeting(fixture, "Recorded planning")
            },
        ]
    }

    static func components() -> [Shot] {
        [
            Shot(name: "folder-tree-row", state: "An open folder, a chosen meeting under it and the row for older meetings", fitWidth: 640, view: { _ in
                let keys: [FoldersColumn] = [.name, .tasks, .dateTime, .length]
                let layout = TranscriberTableColumnLayout(
                    columns: keys.map { TranscriberTableColumn(key: $0, title: $0.title, alignsTrailing: $0 != .name) },
                    widths: [.name: rem(320), .tasks: rem(72), .dateTime: rem(140), .length: rem(56)])
                func row(_ content: TranscriberFolderTreeRowContent, chosen: Bool = false) -> some View {
                    TranscriberFolderTreeRow(content: content, layout: layout, isSelected: chosen,
                                             onSelect: {}, onOpen: {}, onToggle: {}, marks: { EmptyView() },
                                             people: { EmptyView() }, editor: EmptyView?.none)
                }
                return AnyView(VStack(spacing: 0) {
                    row(TranscriberFolderTreeRowContent(kind: .folder(isOpen: true, symbol: .folderSimple), depth: 0,
                                                        name: "Client projects", count: 6, dateTime: "09.12.2026 9:53",
                                                        length: "7h 26m", spoken: "Client projects"))
                    row(TranscriberFolderTreeRowContent(kind: .meeting(glyph: .symbol("waveform")), depth: 1,
                                                        name: "Zorvane quarterly planning", dateTime: "09.12.2026 9:53",
                                                        length: "25m", openTasks: 2, spoken: "Zorvane"), chosen: true)
                    row(TranscriberFolderTreeRowContent(kind: .more, depth: 1, name: "Show 4 older meetings",
                                                        spoken: "Show 4 older meetings"))
                }
                .padding(TranscriberTheme.spacing12)
                .background(TranscriberTheme.backgroundBase))
            }),
            Shot(name: "drag-plate", state: "The plate under the pointer for a meeting, for a folder with the words of a target, and for a name too long for it", fitWidth: 360, view: { _ in
                AnyView(VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
                    TranscriberDragPlate(title: "Halvik launch standup", glyph: .waveform)
                    TranscriberDragPlate(title: "Workshops", glyph: .folderSimple, detail: "Place before Product")
                    TranscriberDragPlate(title: "Zorvane quarterly planning and partner intake review across every team",
                                         glyph: .waveform)
                }
                .padding(TranscriberTheme.spacing12)
                .background(TranscriberTheme.backgroundBase))
            }),
            Shot(name: "drop-outline", state: "A folder row that takes a drop with its outline and words, and one that refuses with words alone", fitWidth: 640, view: { _ in
                let keys: [FoldersColumn] = [.name, .dateTime, .length]
                let layout = TranscriberTableColumnLayout(
                    columns: keys.map { TranscriberTableColumn(key: $0, title: $0.title, alignsTrailing: $0 != .name) },
                    widths: [.name: rem(360), .dateTime: rem(140), .length: rem(56)])
                func row(_ name: String, _ light: TranscriberDropLight) -> some View {
                    // Pictures are drawn on the main thread.
                    let mark = MainActor.assumeIsolated {
                        let mark = TranscriberDragMark()
                        mark.light = light
                        return mark
                    }
                    return TranscriberFolderTreeRow(
                        content: TranscriberFolderTreeRowContent(kind: .folder(isOpen: false, symbol: .folderSimple),
                                                                 depth: 0, name: name, count: 5, dateTime: "09.12.2026 9:53",
                                                                 spoken: name),
                        layout: layout, isSelected: false, onSelect: {}, onOpen: {}, onToggle: {},
                        marks: { EmptyView() }, people: { EmptyView() }, editor: EmptyView?.none, drop: mark)
                }
                return AnyView(VStack(spacing: TranscriberTheme.spacing4) {
                    row("Halvik", .takes("Drop here to move"))
                    row("Unfiled", .refuses("Already in this folder"))
                }
                .padding(TranscriberTheme.spacing12)
                .background(TranscriberTheme.backgroundBase))
            }),
            Shot(name: "privacy-control-forms", state: "The Privacy switch with its word and with the glyph alone, at rest and then under the pointer with its explanation", fitWidth: 340, view: { fixture in
                let forms: (TranscriberPictureState?) -> AnyView = { state in
                    // An open explanation stands about 100 points under its control.
                    AnyView(VStack(alignment: .trailing, spacing: rem(state == nil ? 12 : 112)) {
                        TranscriberPrivacyControl(appState: fixture.appState, controller: fixture.controller)
                        TranscriberPrivacyControl(appState: fixture.appState, controller: fixture.controller,
                                                  showsTitle: false)
                    }
                    .transcriberPictureState(state))
                }
                // The explanation grows to the left and down, so the controls end the row and have room under them.
                return AnyView(VStack(alignment: .trailing, spacing: TranscriberTheme.spacing24) {
                    forms(nil)
                    forms(.hover)
                }
                .padding(TranscriberTheme.spacing16)
                .padding(.bottom, rem(112))
                .frame(width: rem(340), alignment: .trailing)
                .background(TranscriberTheme.backgroundBase))
            }),
        ]
    }

    // MARK: - PAGES

    private static let narrow = NSSize(width: 860, height: 760)

    private static func page(_ name: String, _ state: String, size: NSSize = window, zoom: TranscriberZoomStep? = nil,
                             prepare: @escaping (Fixture) -> Void) -> Shot {
        Shot(name: name, state: state, size: size, zoom: zoom, prepare: { fixture in
            prepare(fixture)
            keepFolderView(fixture, size: size, zoom: zoom)
        }, view: { $0.dashboard })
    }

    /// These pictures read the folder views, which a place opens only after a pick.
    private static func keepFolderView(_ fixture: Fixture, size: NSSize, zoom: TranscriberZoomStep?) {
        guard fixture.browserRender == nil else { return }
        let isNarrow = size.width < 960 || (zoom == .percent150 && size.width < 1440)
        fixture.browserRender = MeetingsFolderBrowserRenderState()
    }

    /// Keeps the seeded library for a search miss that must show the library it searched.
    private static func keepsSeeded(_ shot: Shot) -> Shot {
        var shot = shot
        shot.keepsSeededFixture = true
        return shot
    }

    /// A page on an empty library of its own, so what it adds never reaches another picture.
    /// The front page picture of Meetings: the week over the folder tree, with the panel of a folder open.
    static func readmeFolderPanel(_ name: String, _ state: String) -> Shot {
        own(name, state, size: NSSize(width: 1440, height: 900)) { fixture in
            seedDrawingMeetings(fixture)
            chooseDrawingFolder(fixture, "Client projects")
        }
    }

    private static func own(_ name: String, _ state: String, size: NSSize = window, zoom: TranscriberZoomStep? = nil,
                            prepare: @escaping (Fixture) -> Void) -> Shot {
        Shot(name: name, state: state, size: size, zoom: zoom, view: { _ in
            guard let fixture = try? Fixture.make(empty: true) else {
                Issue.record("\(name) has no library")
                return AnyView(EmptyView())
            }
            fixture.show(.meetings)
            // One fixed day, so the day headers and dates of two runs read the same.
            fixture.todayNow = now
            prepare(fixture)
            keepFolderView(fixture, size: size, zoom: zoom)
            return fixture.dashboard
        })
    }

    /// One meeting of 40 days ago in a folder, so Unfiled and every short date range are empty.
    private static func seedFiledMeeting(_ fixture: Fixture) {
        let start = now.addingTimeInterval(-40 * 86_400)
        guard let folder = try? fixture.store.createFolder(name: "Client projects"),
              (try? fixture.store.insertMeeting(
                title: "Quillet weekly sync", calendarEventID: nil, startTime: start, endTime: start.addingTimeInterval(1_800),
                rawTranscript: "", formattedNotes: SampleLibrary.notes, micAudioPath: nil, systemAudioPath: nil,
                savedRecordingPath: nil, folderID: folder)) != nil else {
            Issue.record("the filed meeting was not saved")
            return
        }
        fixture.controller.syncAppState()
    }

    /// Four meetings with long titles and one to three people. The newest records, the second one
    /// stopped without an end. The live one started ten minutes ago, so the Today band draws its
    /// card, and the others are older than a day.
    private static func seedLongRows(_ fixture: Fixture) {
        let rows: [(title: String, people: Int, status: MeetingStatus)] = [
            ("Halvik launch standup with the regional partners", 2, .recording),
            ("Quillet design review of the second prototype", 3, .recording),
            ("Brennix Labs onboarding and first questions", 1, .completed),
            ("Quillet weekly sync about the store page", 3, .completed),
        ]
        do {
            var ids: [Int64] = []
            for (index, row) in rows.enumerated() {
                let start = now.addingTimeInterval(index == 0 ? -600 : -Double(index + 2) * 86_400)
                let end = index == 0 ? now : start.addingTimeInterval(3_120)
                let id = try fixture.store.insertMeeting(
                    title: row.title, calendarEventID: nil, startTime: start, endTime: end,
                    rawTranscript: "", formattedNotes: SampleLibrary.notes, micAudioPath: nil, systemAudioPath: nil,
                    savedRecordingPath: nil, folderID: nil)
                for name in SampleLibrary.people.prefix(row.people) {
                    let address = name.lowercased().replacingOccurrences(of: " ", with: ".") + "@example.com"
                    try fixture.store.attachMeetingParticipant(meetingID: id, participant: MeetingParticipantDraft(
                        participantIdentifier: "email:" + address, displayName: name, emailAddress: address))
                }
                if row.status != .completed { try fixture.store.updateMeetingStatus(id: id, status: row.status) }
                ids.append(id)
            }
            fixture.controller.syncAppState()
            fixture.controller.openFolderBrowser(.all)
            fixture.appState.isMeetingRecording = true
            fixture.appState.activeMeetingCaptureMode = .call
            fixture.appState.activeMeetingCaptureID = ids.first
        } catch {
            Issue.record("the long rows were not saved: \(error)")
        }
    }

    /// One meeting with four people, chosen, where the preview gives up the most room. Its
    /// notes hold an agenda only, so the preview is the detail pane with its People row.
    private static func seedFourPeople(_ fixture: Fixture) {
        do {
            let start = now.addingTimeInterval(-2 * 86_400)
            let id = try fixture.store.insertMeeting(
                title: "Quillet design review", calendarEventID: nil, startTime: start, endTime: start.addingTimeInterval(1_920),
                rawTranscript: "", formattedNotes: "## Agenda\nLaunch checklist\n\n- Store page copy\n- Screenshots", micAudioPath: nil, systemAudioPath: nil,
                savedRecordingPath: nil, folderID: nil)
            for name in SampleLibrary.people + ["Riley Park"] {
                let address = name.lowercased().replacingOccurrences(of: " ", with: ".") + "@example.com"
                try fixture.store.attachMeetingParticipant(meetingID: id, participant: MeetingParticipantDraft(
                    participantIdentifier: "email:" + address, displayName: name, emailAddress: address))
            }
            fixture.controller.syncAppState()
            fixture.controller.openFolderBrowser(.all)
            fixture.browserRender = MeetingsFolderBrowserRenderState()
            fixture.renderSelection = .meeting(id)
        } catch {
            Issue.record("the meeting with four people was not saved: \(error)")
        }
    }

    /// Four folders inside each other with one meeting in the last.
    private static func seedDeepFolder(_ fixture: Fixture) {
        do {
            var parent: Int64?
            for name in ["Client projects", "Quillet redesign", "Regional workshops", "Prototype reviews"] {
                parent = try fixture.store.createFolder(name: name, parentID: parent)
            }
            let start = now.addingTimeInterval(-3 * 86_400)
            try fixture.store.insertMeeting(
                title: "Quillet prototype review", calendarEventID: nil, startTime: start, endTime: start.addingTimeInterval(1_920),
                rawTranscript: "", formattedNotes: SampleLibrary.notes, micAudioPath: nil, systemAudioPath: nil,
                savedRecordingPath: nil, folderID: parent)
            fixture.controller.syncAppState()
            if let parent { fixture.controller.openFolderBrowser(.folder(parent)) }
        } catch {
            Issue.record("the deep folder was not saved: \(error)")
        }
    }

    /// 200 meetings over 100 days, with lengths of one, two and four figures.
    private static func seedManyRows(_ fixture: Fixture) {
        let titles = ["Quillet weekly sync", "Halvik launch standup", "Brennix Labs onboarding", "Settings walkthrough"]
        let minutes = [32, 7, 125, 51]
        do {
            for index in 0..<200 {
                let start = now.addingTimeInterval(-Double(index / 2 + 1) * 86_400 - Double(index % 2) * 5_400)
                try fixture.store.insertMeeting(
                    title: titles[index % titles.count], calendarEventID: nil, startTime: start,
                    endTime: start.addingTimeInterval(Double(minutes[index % minutes.count]) * 60),
                    rawTranscript: "", formattedNotes: SampleLibrary.notes, micAudioPath: nil, systemAudioPath: nil,
                    savedRecordingPath: nil, folderID: nil)
            }
            fixture.controller.syncAppState()
            fixture.controller.openFolderBrowser(.all)
        } catch {
            Issue.record("the many rows were not saved: \(error)")
        }
    }


    // MARK: - THE DRAWN LIBRARY

    /// The week with every kind of block, on invented names: a past recorded meeting whose
    /// transcript the app holds, a past event no meeting stands for, a live recording and a
    /// coming event. Every name is invented.
    private static func seedWeekKinds(_ fixture: Fixture) {
        fixture.controller.updateConfig { $0.calendarMeetingLinksOnly = false }
        let folderID = try? fixture.store.createFolder(name: "Client projects")
        // A past recorded meeting: the app holds its transcript, so its block reads grey.
        let recordedStart = now.addingTimeInterval(-26 * 3_600)
        _ = try? fixture.store.insertMeeting(
            title: "Zorvane quarterly planning", calendarEventID: nil, startTime: recordedStart,
            endTime: recordedStart.addingTimeInterval(1_800), rawTranscript: "Invented transcript words.",
            formattedNotes: "", micAudioPath: nil, systemAudioPath: nil, savedRecordingPath: nil,
            folderID: folderID)
        // A live recording that started five minutes ago.
        let liveStart = now.addingTimeInterval(-300)
        let liveID = try? fixture.store.insertMeeting(
            title: "Team standup", calendarEventID: nil, startTime: liveStart,
            endTime: liveStart.addingTimeInterval(300), rawTranscript: "",
            formattedNotes: "", micAudioPath: nil, systemAudioPath: nil, savedRecordingPath: nil,
            folderID: folderID)
        if let liveID { try? fixture.store.updateMeetingStatus(id: liveID, status: .recording) }
        // A past event and a coming event no meeting stands for.
        fixture.appState.upcomingCalendarEvents = [
            UnifiedCalendarEvent(id: "kind-past-event", title: "Orvel partner check-in",
                                 startDate: now.addingTimeInterval(-25 * 3_600),
                                 endDate: now.addingTimeInterval(-25 * 3_600 + 1_800),
                                 isAllDay: false, source: .eventKit),
            UnifiedCalendarEvent(id: "kind-coming-event", title: "Quillet sync",
                                 startDate: now.addingTimeInterval(3_600),
                                 endDate: now.addingTimeInterval(3_600 + 1_800),
                                 isAllDay: false, source: .eventKit,
                                 meetingURL: URL(string: "https://meet.example.com/abc-defg-hij")),
        ]
        fixture.controller.syncAppState()
        // The recording flags stand after the sync, which answers the controller's own state.
        fixture.appState.isMeetingRecording = true
        fixture.appState.isMeetingRecordingPaused = false
        fixture.appState.activeMeetingCaptureID = liveID
        fixture.appState.activeMeetingCaptureMode = .call
        fixture.appState.calendarAccess = CalendarAccessSnapshot(status: .fullAccess, accountReadable: false)
    }

    /// The library of the approved Meetings drawing under Thursday 10 December 2026 at
    /// 13:35: five top folders, three under Client projects, thirty-eight meetings with
    /// their people and tasks, one recording, and the two weeks of calendar events the
    /// strip draws. Every name and title is invented.
    private static func seedDrawingMeetings(_ fixture: Fixture) {
        let calendar = Calendar.current
        func date(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
            calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute)) ?? now
        }
        func november(_ day: Int, _ hour: Int = 10) -> Date {
            calendar.date(from: DateComponents(year: 2026, month: 11, day: day, hour: hour)) ?? now
        }
        func october(_ day: Int, _ hour: Int = 10) -> Date {
            calendar.date(from: DateComponents(year: 2026, month: 10, day: day, hour: hour)) ?? now
        }
        fixture.todayNow = date(10, 13, 35)
        fixture.controller.updateConfig { $0.calendarMeetingLinksOnly = false }
        let aq = "Avery Quinn", jv = "Jordan Vale", so = "Sam Ortiz"
        var folders: [String: Int64] = [:]
        func folder(_ name: String, _ parent: String? = nil) -> Int64? {
            let id = try? fixture.store.createFolder(name: name, parentID: parent.flatMap { folders[$0] })
            if let id { folders[name] = id }
            return id
        }
        _ = folder("Client projects")
        _ = folder("Brennix Labs", "Client projects")
        _ = folder("Halvik", "Client projects")
        _ = folder("Orvel", "Client projects")
        _ = folder("Hiring")
        _ = folder("Product")
        _ = folder("Workshops")
        func notes(_ summary: String, decisions: [String] = [], tasks: [String] = []) -> String {
            var lines = ["## Summary", summary]
            if !decisions.isEmpty { lines += ["", "## Decisions"] + decisions.map { "- \($0)" } }
            if !tasks.isEmpty { lines += ["", "## Action items"] + tasks }
            return lines.joined(separator: "\n")
        }
        var followUps = 0
        func open(_ count: Int) -> [String] {
            (0..<count).map { _ in followUps += 1; return "- [ ] Follow up point \(followUps)" }
        }
        @discardableResult
        func add(_ title: String, _ start: Date, minutes: Double, folder name: String? = nil,
                 people: [String] = [], text: String = "", status: MeetingStatus = .completed,
                 occurrence: CalendarOccurrenceReference? = nil) -> Int64 {
            guard let id = try? fixture.store.insertMeeting(
                title: title, calendarEventID: nil, startTime: start,
                endTime: start.addingTimeInterval(minutes * 60), rawTranscript: "",
                formattedNotes: text, micAudioPath: nil, systemAudioPath: nil,
                savedRecordingPath: nil, calendarOccurrence: occurrence,
                folderID: name.flatMap { folders[$0] }) else { return 0 }
            if status != .completed { try? fixture.store.updateMeetingStatus(id: id, status: status) }
            for person in people {
                let address = person.lowercased().replacingOccurrences(of: " ", with: ".") + "@example.com"
                try? fixture.store.attachMeetingParticipant(meetingID: id, participant: MeetingParticipantDraft(
                    participantIdentifier: "email:" + address, displayName: person, emailAddress: address))
            }
            return id
        }
        // Client projects, direct.
        add("Zorvane quarterly planning", date(10, 9, 53), minutes: 25, folder: "Client projects",
            people: [aq, jv, so], text: notes(
                "The team ships the beta on Friday and collects feedback for two weeks.",
                decisions: ["Ship to the design partners first.", "Keep the old export path until the migration finishes."],
                tasks: ["- [ ] Draft the release note {owner=Sam Ortiz, due=2026-12-11}",
                        "- [ ] Final check of the partner list {owner=Avery Quinn}"]))
        add("Fen-Karu launch retro", date(4, 15, 15), minutes: 45, folder: "Client projects",
            people: [aq, jv, so], text: notes("The launch went smoothly.", tasks: open(1)))
        add("Quillet partner review", october(20, 10), minutes: 25, folder: "Client projects", people: [jv, aq])
        add("Telodo intake", october(25, 11), minutes: 30, folder: "Client projects", people: [jv, so])
        add("Vantor scope check", november(3, 10), minutes: 30, folder: "Client projects", people: [jv, aq, so])
        add("Silparth roadmap", november(10, 14), minutes: 35, folder: "Client projects", people: [jv, aq])
        // Brennix Labs, Halvik and Orvel.
        add("Brennix Labs onboarding", date(8, 10, 30), minutes: 35, folder: "Brennix Labs",
            people: [jv, so], text: notes("Accounts are ready for training on Friday.", tasks: open(1)),
            occurrence: CalendarOccurrenceReference(
                provider: .eventKit, calendarID: nil, eventID: "drawing-brennix-onboarding",
                seriesID: "drawing-brennix-series", originalStartTime: date(8, 10, 30)))
        add("Halvik kickoff", november(27, 11), minutes: 65, folder: "Halvik", people: [jv, aq],
            text: notes("Kickoff decisions stand.", tasks: ["- [ ] Send the budget to Orvel {owner=Jordan Vale, due=2026-12-14}"]))
        add("Halvik design pass", october(22, 10), minutes: 30, folder: "Halvik", people: [jv])
        add("Halvik content review", november(5, 13), minutes: 25, folder: "Halvik", people: [jv, aq])
        add("Halvik handover", november(18, 10), minutes: 30, folder: "Halvik", people: [aq])
        add("Orvel budget review", date(9, 14), minutes: 41, folder: "Orvel", people: [jv, so])
        add("Orvel intake review", date(5, 10), minutes: 30, folder: "Orvel", people: [aq])
        // Hiring, Product and Workshops.
        add("Silparth hiring loop", date(3, 11), minutes: 50, folder: "Hiring", people: [jv],
            text: notes("Two people go on to the next round.", tasks: open(1)))
        add("Hiring plan", date(1, 14, 30), minutes: 20, folder: "Hiring", people: [aq, jv])
        for index in 0..<4 {
            add("Hiring round \(index + 1)", october(12 + index * 7, 10), minutes: 20, folder: "Hiring")
        }
        add("Quillet design review", date(9, 9, 53), minutes: 30, folder: "Product", people: [so, jv],
            text: notes("The team chose the second layout with a shorter header.", tasks: open(3)))
        add("Telodo roadmap sync", date(7, 16, 45), minutes: 40, folder: "Product", people: [aq, so],
            text: notes("Search comes before sharing. Export waits for spring.", tasks: open(1)))
        for index in 0..<4 {
            add("Product round \(index + 1)", october(14 + index * 7, 10), minutes: 30, folder: "Product")
        }
        add("Research workshop", november(9, 13), minutes: 45, folder: "Workshops", people: [aq, so])
        add("Writing workshop", november(5, 10), minutes: 30, folder: "Workshops", people: [jv],
            text: notes("Workshop draft.", tasks: open(1)))
        for index in 0..<4 {
            add("Workshop round \(index + 1)", october(8 + index * 7, 10), minutes: 26.25, folder: "Workshops")
        }
        // Unfiled, with the recording standup among them.
        add("Halvik launch standup", date(9, 11, 3), minutes: 24, people: [aq, jv],
            text: notes("The store page copy is ready.", tasks: open(2)))
        add("Orvel partner check-in", date(8, 15), minutes: 30, people: [so],
            text: notes("Partner check-in.", tasks: open(1)))
        add("Planning round one", november(20, 9), minutes: 40)
        add("Planning round two", november(13, 9), minutes: 45)
        add("Planning round three", october(30, 9), minutes: 50)
        let liveID = add("Team standup", date(10, 13, 30), minutes: 5, status: .recording)
        func event(_ id: String, _ title: String, _ start: Date, minutes: Double, join: Bool = false,
                   series: String? = nil) -> UnifiedCalendarEvent {
            UnifiedCalendarEvent(id: id, title: title, startDate: start,
                                 endDate: start.addingTimeInterval(minutes * 60), isAllDay: false,
                                 source: .eventKit,
                                 calendarOccurrence: series.map {
                                     CalendarOccurrenceReference(
                                         provider: .eventKit, calendarID: nil, eventID: id,
                                         seriesID: $0, originalStartTime: start)
                                 },
                                 meetingURL: join ? URL(string: "https://meet.example.com/abc-defg-hij") : nil)
        }
        fixture.appState.upcomingCalendarEvents = [
            event("drawing-mon-product", "Product planning", date(7, 10), minutes: 60),
            event("drawing-thu-quillet", "Quillet sync", date(10, 14), minutes: 30, join: true),
            event("drawing-thu-extra-1", "Vantor review", date(10, 15), minutes: 30),
            event("drawing-thu-extra-2", "Fen-Karu sync", date(10, 16), minutes: 30),
            event("drawing-fri-training", "Brennix Labs training", date(11, 10), minutes: 60,
                  series: "drawing-brennix-series"),
            event("drawing-fri-beta", "Beta release check", date(11, 15), minutes: 30),
            event("drawing-next-team", "Team sync", date(16, 9, 30), minutes: 30, join: true),
            event("drawing-next-halvik", "Halvik launch", date(16, 11), minutes: 45),
            event("drawing-next-hiring", "Hiring plan", date(16, 14), minutes: 40),
            event("drawing-next-extra-1", "Orvel review", date(16, 15), minutes: 30),
            event("drawing-next-extra-2", "Vantor sync", date(16, 16), minutes: 30),
            event("drawing-next-quillet", "Quillet review", date(17, 10, 30), minutes: 45),
            event("drawing-next-product", "Product planning", date(17, 15), minutes: 30),
            event("drawing-next-weekly", "Weekly review", date(18, 9), minutes: 30),
        ]
        fixture.controller.syncAppState()
        fixture.appState.isMeetingRecording = true
        fixture.appState.isMeetingRecordingPaused = false
        fixture.appState.activeMeetingCaptureID = liveID
        fixture.appState.activeMeetingCaptureMode = .call
        // The drawn week holds calendar events, so its calendar reads as given. A shot that
        // draws the missing access sets its own snapshot over this one.
        fixture.appState.calendarAccess = CalendarAccessSnapshot(status: .fullAccess, accountReadable: false)
    }

    private static func chooseDrawingMeeting(_ fixture: Fixture, _ title: String) {
        guard let row = fixture.appState.folderBrowserMeetings.first(where: { $0.title == title }) else {
            Issue.record("the drawn meeting \(title) was not seeded")
            return
        }
        if let folderID = row.folderID {
            fixture.appState.foldersPage.reveal(folderID, folders: fixture.appState.folders)
        }
        fixture.appState.foldersPage.chosen = .meeting(row.id)
        fixture.appState.foldersPage.panelOpen = true
    }

    private static func chooseDrawingFolder(_ fixture: Fixture, _ name: String) {
        guard let folder = fixture.appState.folders.first(where: { $0.name == name }) else {
            Issue.record("the drawn folder \(name) was not seeded")
            return
        }
        fixture.appState.foldersPage.reveal(folder.id, folders: fixture.appState.folders)
        fixture.appState.foldersPage.chosen = .folder(folder.id)
        fixture.appState.foldersPage.panelOpen = true
    }

    // MARK: - STEPS IN THE WINDOW

    /// The menu of the first folder of the library, by the route the menu key takes.
    private static func openFolderMenu(of fixture: Fixture) {
        guard let folder = fixture.appState.folders.first,
              TranscriberSecondaryClickRegistry.shared.trigger(itemID: "folder-\(folder.id)") else {
            Issue.record("the page has no folder row with a menu")
            return
        }
    }

    /// One press of the down arrow, through the application so the page's own key monitor reads it.
    private static func pressDown(in window: NSWindow) {
        guard let event = NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: [], timestamp: 0,
                                           windowNumber: window.windowNumber, context: nil, characters: "\u{F701}",
                                           charactersIgnoringModifiers: "\u{F701}", isARepeat: false, keyCode: 125) else {
            Issue.record("the arrow key could not be made")
            return
        }
        NSApp.sendEvent(event)
    }

    /// Scrolls the widest long list in the window down by some rows.
    private static func scrollListDown(in window: NSWindow) {
        func scrolls(_ view: NSView) -> [NSScrollView] {
            ((view as? NSScrollView).map { [$0] } ?? []) + view.subviews.flatMap(scrolls)
        }
        guard let content = window.contentView,
              let list = scrolls(content)
                .filter({ ($0.documentView?.frame.height ?? 0) > $0.contentView.bounds.height + 200 })
                .max(by: { $0.frame.width < $1.frame.width }) else {
            Issue.record("the window has no long list to scroll")
            return
        }
        list.contentView.scroll(to: NSPoint(x: 0, y: 360))
        list.reflectScrolledClipView(list.contentView)
    }

    /// Opens the Filter menu and picks Last week from its Date range page, once each panel is up.
    private static func pickLastWeek(in window: NSWindow) {
        guard TranscriberMenuTriggerRegistry.shared.open(matching: { $0 == "meetings.filter" }, in: window) else {
            Issue.record("the page bar has no Filter menu")
            return
        }
        Task { @MainActor in
            guard await runWhenPanelShows(actionID: "range") else {
                Issue.record("the Filter menu has no Date range")
                return
            }
            guard await runWhenPanelShows(actionID: "range-\(MeetingBrowserFilter.lastWeek.label)") else {
                Issue.record("the Date range page has no Last week")
                return
            }
        }
    }

    /// Picks Last week in the Filter menu, then the meetings with the first person a card face
    /// offers, once the Filter panel has closed.
    private static func pickLastWeekAndFirstPerson(in window: NSWindow) {
        guard TranscriberMenuTriggerRegistry.shared.open(matching: { $0 == "meetings.filter" }, in: window) else {
            Issue.record("the page bar has no Filter menu")
            return
        }
        Task { @MainActor in
            guard await runWhenPanelShows(actionID: "range") else {
                Issue.record("the Filter menu has no Date range")
                return
            }
            guard await runWhenPanelShows(actionID: "range-\(MeetingBrowserFilter.lastWeek.label)") else {
                Issue.record("the Date range page has no Last week")
                return
            }
            for _ in 0..<60 {
                try? await Task.sleep(for: .milliseconds(20))
                if TranscriberMenuPanelHost.shared.run(actionID: "with") { return }
                if !TranscriberMenuPanelHost.shared.isOpen {
                    _ = TranscriberMenuTriggerRegistry.shared.open(matching: { $0.hasPrefix("avatar-") }, in: window)
                }
            }
            Issue.record("the cards show no face to filter by")
        }
    }

    /// Runs one panel action as soon as the panel shows it, within about two seconds.
    private static func runWhenPanelShows(actionID: String) async -> Bool {
        for _ in 0..<100 {
            if TranscriberMenuPanelHost.shared.run(actionID: actionID) { return true }
            try? await Task.sleep(for: .milliseconds(20))
        }
        return false
    }
}
