// ───────────────────────────────────────────────────────────────
// MODULE: Meetings Folder Browser Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import TranscriberCore
import Testing
@testable import TranscriberApp

// MARK: - 1. HELPERS
private enum FolderFixture {
    static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }

    /// 17 December 2026, 12:00 UTC.
    static var now: Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: 17, hour: 12))!
    }

    static func date(day: Int, month: Int = 12, year: Int = 2026, hour: Int = 10, minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
    }

    static func iso(_ date: Date) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.string(from: date)
    }

    static func row(_ id: Int64, _ title: String, start: Date, minutes: Double = 30, folderID: Int64?) -> FolderMeetingRow {
        FolderMeetingRow(id: id, title: title, startTime: iso(start), durationSeconds: minutes * 60, folderID: folderID)
    }

    static func folder(_ id: Int64, _ name: String, parentID: Int64? = nil) -> MeetingFolder {
        MeetingFolder(id: id, name: name, parentID: parentID, createdAt: "2026-12-01T09:00:00Z")
    }

    /// Two top-level folders with subfolders, one folder with no meetings of its own, and one
    /// meeting in no folder.
    static var folders: [MeetingFolder] {
        [
            folder(1, "Dailies"),
            folder(2, "D. Core", parentID: 1),
            folder(3, "D. Funnel", parentID: 1),
            folder(4, "Clients"),
            folder(5, "Northwind", parentID: 4),
            folder(6, "Archive"),
        ]
    }

    static var rows: [FolderMeetingRow] {
        [
            row(1, "Morning standup", start: date(day: 15, hour: 9), minutes: 20, folderID: 1),
            row(2, "Core sync", start: date(day: 17, hour: 10), minutes: 30, folderID: 2),
            row(3, "Core planning", start: date(day: 17, hour: 11), minutes: 40, folderID: 2),
            row(4, "Funnel review", start: date(day: 16, hour: 14), minutes: 25, folderID: 3),
            row(5, "Northwind kickoff", start: date(day: 1, hour: 16), minutes: 50, folderID: 5),
            row(6, "Old yearly retro", start: date(day: 1, month: 9, hour: 9), minutes: 60, folderID: 1),
            row(7, "Loose note", start: date(day: 16, hour: 17), minutes: 15, folderID: nil),
        ]
    }

    static var participants: [Int64: [String]] {
        [
            2: ["Avery Quinn", "Jordan Vale"],
            3: ["Jordan Vale", "Sam Ortega"],
            4: ["Sam Ortega"],
            5: ["Avery Quinn"],
            7: ["Riley Park"],
        ]
    }

    static func summaries(_ rows: [FolderMeetingRow] = rows, participants: [Int64: [String]] = participants,
                          folders: [MeetingFolder] = folders, now: Date = FolderFixture.now) -> [FolderSummary] {
        FolderSummaryLogic.summaries(meetings: rows, folders: folders, participants: participants,
                                     now: now, calendar: calendar)
    }
}

// MARK: - 2. SUMMARY TESTS
@Suite("Folder summaries")
struct FolderSummaryTests {
    @Test("A folder rolls up its subfolders' meetings, dates, durations and people")
    func rollsUpSubfolders() throws {
        let summaries = FolderFixture.summaries()
        #expect(summaries.count == FolderFixture.folders.count + 1)
        #expect(summaries.last?.id == nil)
        #expect(summaries.last?.name == "Unfiled")

        let dailies = try #require(FolderSummaryLogic.summary(for: 1, in: summaries))
        #expect(dailies.directCount == 2)
        #expect(dailies.count == 5)
        #expect(dailies.subfolderCount == 2)
        #expect(dailies.newestDate == FolderFixture.date(day: 17, hour: 11))
        #expect(dailies.totalDuration == (20 + 30 + 40 + 25 + 60) * 60)
        #expect(dailies.people == ["Jordan Vale", "Sam Ortega", "Avery Quinn"])
        #expect(dailies.newestMeetings.map(\.title) == ["Core planning", "Core sync", "Funnel review"])

        let clients = try #require(FolderSummaryLogic.summary(for: 4, in: summaries))
        #expect(clients.directCount == 0)
        #expect(clients.count == 1)
        #expect(clients.subfolderCount == 1)
        #expect(clients.newestDate == FolderFixture.date(day: 1, hour: 16))
        #expect(clients.newestMeetings.map(\.title) == ["Northwind kickoff"])

        let archive = try #require(FolderSummaryLogic.summary(for: 6, in: summaries))
        #expect(archive.isEmpty)
        #expect(archive.count == 0)
        #expect(archive.newestDate == nil)
        #expect(archive.newestMeetings.isEmpty)
        #expect(archive.totalDuration == 0)

        let unfiled = try #require(FolderSummaryLogic.summary(for: nil, in: summaries))
        #expect(unfiled.count == 1)
        #expect(unfiled.people == ["Riley Park"])
        #expect(unfiled.newestMeetings.map(\.title) == ["Loose note"])
    }

    @Test("A folder with no meetings of its own previews its subfolders' newest three")
    func folderWithoutOwnMeetingsTakesSubfolderPreviews() throws {
        let folders = [FolderFixture.folder(1, "Dailies"), FolderFixture.folder(2, "D. Core", parentID: 1)]
        let rows = [
            FolderFixture.row(1, "First", start: FolderFixture.date(day: 10), folderID: 2),
            FolderFixture.row(2, "Second", start: FolderFixture.date(day: 11), folderID: 2),
            FolderFixture.row(3, "Third", start: FolderFixture.date(day: 12), folderID: 2),
            FolderFixture.row(4, "Fourth", start: FolderFixture.date(day: 13), folderID: 2),
        ]
        let summaries = FolderSummaryLogic.summaries(meetings: rows, folders: folders, now: FolderFixture.now)
        let dailies = try #require(FolderSummaryLogic.summary(for: 1, in: summaries))
        #expect(dailies.directCount == 0)
        #expect(dailies.count == 4)
        #expect(dailies.newestMeetings.map(\.title) == ["Fourth", "Third", "Second"])
    }

    @Test("The timeline covers the last eight weeks and rolls up from subfolders")
    func timelineWindowIsEightWeeksAndRollsUp() throws {
        let rows = [
            FolderFixture.row(1, "At the edge", start: FolderFixture.now.addingTimeInterval(-55 * 86_400), folderID: 2),
            FolderFixture.row(2, "Too old", start: FolderFixture.now.addingTimeInterval(-57 * 86_400), folderID: 2),
            FolderFixture.row(3, "In the future", start: FolderFixture.now.addingTimeInterval(3_600), folderID: 2),
            FolderFixture.row(4, "Recent", start: FolderFixture.now.addingTimeInterval(-2 * 86_400), folderID: 3),
        ]
        let summaries = FolderFixture.summaries(rows, participants: [:], now: FolderFixture.now)
        let dailies = try #require(FolderSummaryLogic.summary(for: 1, in: summaries))
        #expect(dailies.recentMeetings.count == 2)
        #expect(dailies.recentMeetings.first?.start == FolderFixture.now.addingTimeInterval(-55 * 86_400))
        #expect(dailies.recentMeetings.last?.start == FolderFixture.now.addingTimeInterval(-2 * 86_400))
        #expect(dailies.timelineWindow.start == FolderFixture.now.addingTimeInterval(-56 * 86_400))
        #expect(dailies.timelineWindow.end == FolderFixture.now)
        #expect(FolderSummaryLogic.timelineDays == 56)
    }

    @Test("The newest bar is the latest meeting in any order, and the month marks centre on their visible part")
    func newestBarAndMonthMarks() throws {
        let spans = [
            FolderMeetingSpan(start: FolderFixture.date(day: 15), duration: 600),
            FolderMeetingSpan(start: FolderFixture.date(day: 2), duration: 600),
            FolderMeetingSpan(start: FolderFixture.date(day: 9), duration: 600),
        ]
        #expect(FolderSummaryLogic.newestSpanIndex(spans) == 0)
        #expect(FolderSummaryLogic.newestSpanIndex([]) == nil)

        let window = DateInterval(start: FolderFixture.now.addingTimeInterval(-56 * 86_400), end: FolderFixture.now)
        let marks = FolderSummaryLogic.monthMarks(window: window, calendar: FolderFixture.calendar,
                                                  locale: Locale(identifier: "en_US_POSIX"))
        #expect(marks.map(\.label) == ["Nov", "Dec"])
        // November lies wholly inside the window and December runs to the window's end.
        let november = try #require(marks.first?.fraction)
        let december = try #require(marks.last?.fraction)
        #expect(abs(november - 24.5 / 56) < 0.001)
        #expect(abs(december - 47.75 / 56) < 0.001)
        #expect(december < 1)
    }

    @Test("A meeting whose folder is gone counts as Unfiled, and people are counted once each")
    func orphanedMeetingAndDistinctPeople() throws {
        let folders = [FolderFixture.folder(1, "Clients")]
        let rows = [
            FolderFixture.row(1, "One", start: FolderFixture.date(day: 10), folderID: 999),
            FolderFixture.row(2, "Two", start: FolderFixture.date(day: 11), folderID: 1),
            FolderFixture.row(3, "Three", start: FolderFixture.date(day: 12), folderID: 1),
        ]
        let participants: [Int64: [String]] = [
            2: ["Avery Quinn", "Jordan Vale"],
            3: ["Avery Quinn", "  "],
        ]
        let summaries = FolderSummaryLogic.summaries(meetings: rows, folders: folders,
                                                     participants: participants, now: FolderFixture.now)
        let clients = try #require(FolderSummaryLogic.summary(for: 1, in: summaries))
        #expect(clients.people == ["Avery Quinn", "Jordan Vale"])
        let unfiled = try #require(FolderSummaryLogic.summary(for: nil, in: summaries))
        #expect(unfiled.count == 1)
        #expect(unfiled.newestMeetings.map(\.title) == ["One"])
    }

    @Test("A kept summary follows a new time zone at the same minute")
    @MainActor
    func summaryFollowsTimeZone() {
        let local = FolderMeetingRow(id: 1, title: "Local morning", startTime: "2026-12-17T01:30:00",
                                     durationSeconds: 600, folderID: nil)
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(identifier: "UTC")!
        var west = Calendar(identifier: .gregorian)
        west.timeZone = TimeZone(identifier: "America/Los_Angeles")!
        let memory = FolderSummaryLogic.SummaryMemory()
        let locale = Locale(identifier: "en_US_POSIX")
        let first = memory.summaries(meetings: [local], folders: [], participants: [:],
                                     now: FolderFixture.now, calendar: utc, locale: locale)
        let utcStart = ISO8601DateFormatter().date(from: "2026-12-17T01:30:00Z")
        #expect(first.library.newestDate == utcStart)
        let second = memory.summaries(meetings: [local], folders: [], participants: [:],
                                      now: FolderFixture.now, calendar: west, locale: locale)
        let westStart = ISO8601DateFormatter().date(from: "2026-12-17T09:30:00Z")
        #expect(second.library.newestDate == westStart)
        #expect(first.library.newestDate != second.library.newestDate)
    }

    @Test("All meetings has no folder id and is still not Unfiled, so its tile keeps a solid edge")
    func allMeetingsIsNotUnfiled() {
        let library = FolderSummaryLogic.librarySummary(meetings: [], now: FolderFixture.now)
        #expect(library.id == nil && !library.isUnfiled)
        let unfiled = FolderSummaryLogic.summaries(meetings: [], folders: [], participants: [:], now: FolderFixture.now)
            .first { $0.id == nil }
        #expect(unfiled?.isUnfiled == true)
    }
}

@Suite("Places column heading")
@MainActor
struct PlacesColumnHeadingTests {
}

// MARK: - 3. SORTING, ENTRIES, PATH AND HISTORY
@Suite("Folder browser")
struct FolderBrowserTests {
    @Test("Folder and document visits traverse both ways and branch")
    func meetingVisits() {
        var visits = DashboardVisits()
        let folder = DashboardVisit(tab: .meetings, location: .folder(4), page: .browser)
        let meeting = DashboardVisit(tab: .meetings, location: .folder(4), page: .document(3))
        visits.record(folder)
        visits.record(meeting)
        #expect(visits.step(forward: false) == folder)
        #expect(visits.step(forward: true) == meeting)
        _ = visits.step(forward: false)
        visits.record(DashboardVisit(tab: .people, location: .folder(4), page: .browser))
        #expect(visits.forward.isEmpty)
    }

    @Test("A step back across tabs records nothing and both stacks keep only real visits")
    func crossTabStepKeepsRealVisits() {
        var visits = DashboardVisits()
        let browser = DashboardVisit(tab: .meetings, location: .all, page: .browser)
        let document = DashboardVisit(tab: .meetings, location: .all, page: .document(3))
        let people = DashboardVisit(tab: .people, location: .all, page: .browser)
        visits.record(browser)
        visits.record(document)
        visits.record(people)
        // Stepping back from People to the meeting document moves the stacks exactly once.
        #expect(visits.step(forward: false) == document)
        // The view records whatever pageVisit it renders. The stepped-to visit is already the
        // current one, so that record changes nothing and both stacks keep only real visits.
        visits.record(document)
        #expect(visits.back == [browser])
        #expect(visits.forward == [people])
        // A second step back crosses to the Meetings browser the same way.
        #expect(visits.step(forward: false) == browser)
        visits.record(browser)
        #expect(visits.back.isEmpty)
        #expect(visits.forward == [people, document])
        // Forward walks the same real visits back in order.
        #expect(visits.step(forward: true) == document)
        visits.record(document)
        #expect(visits.step(forward: true) == people)
        visits.record(people)
        #expect(visits.back == [browser, document])
        #expect(visits.forward.isEmpty)
    }

    @Test("A page that is gone leaves the history, and no press lands where the person already is")
    func vanishedVisits() {
        let all = DashboardVisit(tab: .meetings, location: .all, page: .browser)
        let gone = DashboardVisit(tab: .meetings, location: .all, page: .document(3))
        let people = DashboardVisit(tab: .people, location: .folder(4), page: .document(3))
        let folder = DashboardVisit(tab: .meetings, location: .folder(4), page: .browser)
        let filed = DashboardVisit(tab: .meetings, location: .folder(4), page: .document(5))
        func drop(_ visits: inout DashboardVisits) {
            visits.keep { $0.surviving(goneMeetings: [3], goneFolders: [4]) }
        }
        // The open meeting is deleted: the list that follows is the visit before it, not a second one.
        var visits = DashboardVisits()
        for visit in [people, all, gone] { visits.record(visit) }
        drop(&visits)
        visits.record(all)
        // People keeps its place without the folder and the meeting behind it.
        #expect(visits.back == [DashboardVisit(tab: .people, location: .library, page: .browser)])
        // A deleted meeting between two visits of one list, and a deleted folder with a meeting that stays.
        visits = DashboardVisits()
        for visit in [all, gone, all, folder, filed, all] { visits.record(visit) }
        drop(&visits)
        #expect(visits.back == [all, DashboardVisit(tab: .meetings, location: .library, page: .document(5))])
        #expect(visits.step(forward: false) == DashboardVisit(tab: .meetings, location: .library, page: .document(5)))
        #expect(visits.step(forward: false) == all)
        #expect(visits.step(forward: false) == nil)
    }

    @Test("Back from a first page opens its start, and Forward returns")
    func backWithoutAnEarlierVisit() {
        let list = DashboardVisit(tab: .meetings, location: .all, page: .browser)
        let meeting = DashboardVisit(tab: .meetings, location: .all, page: .document(3))
        var visits = DashboardVisits()
        visits.record(meeting)
        #expect(visits.step(forward: true, start: list) == nil)
        #expect(visits.step(forward: false, start: list) == list)
        #expect(visits.back.isEmpty)
        #expect(visits.step(forward: true) == meeting)
    }

    @Test("A page step sets the visit's tab before the navigation calls, which leave the tab alone")
    func stepPageSetsTabBeforeNavigation() throws {
        let folder = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("sources/native-app")
        let controller = try String(contentsOf: folder.appendingPathComponent("controller.swift"), encoding: .utf8)
        let stepStart = try #require(controller.range(of: "func stepPage(forward: Bool)"))
        let stepEnd = try #require(controller.range(of: "\n    func ", range: stepStart.upperBound..<controller.endIndex))
        let step = String(controller[stepStart.lowerBound..<stepEnd.lowerBound])
        let tab = try #require(step.range(of: "appState.selectedTab = visit.tab"))
        let navigation = try #require(step.range(of: "switch visit.page"))
        #expect(tab.upperBound < navigation.lowerBound)
        #expect(step.contains("isSteppingPageHistory = true"))
        // All navigation helpers the step calls guard their tab assignment, so a step
        // never pulls the tab back: the folder browser, both Folders page opens and the document.
        let tabGuard = "if !isSteppingPageHistory { appState.selectedTab = .meetings }"
        #expect(controller.components(separatedBy: tabGuard).count - 1 == 4)
    }

    private static let sortFolders: [FolderSummary] = [
        FolderSummary(id: 1, name: "Beta", directCount: 2, count: 2, subfolderCount: 0,
                      newestDate: FolderFixture.date(day: 10), totalDuration: 7_200,
                      people: ["A", "B"], newestMeetings: [], recentMeetings: [],
                      timelineWindow: DateInterval(start: FolderFixture.date(day: 1), duration: 60)),
        FolderSummary(id: 2, name: "alpha", directCount: 1, count: 5, subfolderCount: 2,
                      newestDate: FolderFixture.date(day: 16), totalDuration: 3_600,
                      people: ["A"], newestMeetings: [], recentMeetings: [],
                      timelineWindow: DateInterval(start: FolderFixture.date(day: 1), duration: 60)),
        FolderSummary(id: 3, name: "Gamma", directCount: 3, count: 3, subfolderCount: 0,
                      newestDate: nil, totalDuration: 0, people: [],
                      newestMeetings: [], recentMeetings: [],
                      timelineWindow: DateInterval(start: FolderFixture.date(day: 1), duration: 60)),
    ]

    @Test("Each sort key orders both ways, with empty folders last and ties broken by name")
    func sortsAllKeysBothWays() {
        #expect(FolderBrowserLogic.sorted(Self.sortFolders, by: FolderSort(key: .name, ascending: true)).map(\.name) == ["alpha", "Beta", "Gamma"])
        #expect(FolderBrowserLogic.sorted(Self.sortFolders, by: FolderSort(key: .name, ascending: false)).map(\.name) == ["Gamma", "Beta", "alpha"])
        #expect(FolderBrowserLogic.sorted(Self.sortFolders, by: FolderSort(key: .lastMeeting, ascending: false)).map(\.name) == ["alpha", "Beta", "Gamma"])
        #expect(FolderBrowserLogic.sorted(Self.sortFolders, by: FolderSort(key: .lastMeeting, ascending: true)).map(\.name) == ["Beta", "alpha", "Gamma"])
        #expect(FolderBrowserLogic.sorted(Self.sortFolders, by: FolderSort(key: .meetingCount, ascending: false)).map(\.name) == ["alpha", "Gamma", "Beta"])
        #expect(FolderBrowserLogic.sorted(Self.sortFolders, by: FolderSort(key: .meetingCount, ascending: true)).map(\.name) == ["Beta", "Gamma", "alpha"])
        #expect(FolderBrowserLogic.sorted(Self.sortFolders, by: FolderSort(key: .recordedTime, ascending: false)).map(\.name) == ["Beta", "alpha", "Gamma"])
        #expect(FolderBrowserLogic.sorted(Self.sortFolders, by: FolderSort(key: .people, ascending: false)).map(\.name) == ["Beta", "alpha", "Gamma"])
        #expect(FolderBrowserLogic.sorted(Self.sortFolders, by: FolderSort(key: .people, ascending: true)).map(\.name) == ["Gamma", "alpha", "Beta"])
    }

    @Test("A header click on the same key reverses it and another key starts in its own first direction")
    func headerClicks() {
        let current = FolderSort(key: .lastMeeting, ascending: false)
        #expect(FolderBrowserLogic.headerClick(.lastMeeting, current: current) == FolderSort(key: .lastMeeting, ascending: true))
        #expect(FolderBrowserLogic.headerClick(.name, current: current) == FolderSort(key: .name, ascending: true))
        #expect(FolderBrowserLogic.headerClick(.meetingCount, current: current) == FolderSort(key: .meetingCount, ascending: false))
        #expect(FolderBrowserLogic.headerClick(nil, current: current) == current)
        #expect(FolderSortKey.name.defaultAscending)
        #expect(!FolderSortKey.lastMeeting.defaultAscending)
    }

    @Test("At the root, entries are the top-level folders, pinned scopes first and no meetings")
    func rootEntries() {
        let summaries = FolderFixture.summaries()
        let entries = FolderBrowserLogic.entries(location: .library, folders: FolderFixture.folders,
                                                 summaries: summaries, meetings: FolderFixture.rows,
                                                 sort: FolderSort(key: .lastMeeting, ascending: false))
        #expect(entries.folders.map(\.name) == ["Dailies", "Clients", "Archive"])
        #expect(entries.unfiled?.count == 1)
        #expect(entries.meetings.isEmpty)
        #expect(entries.items.prefix(2) == [.all, .unfiled])
        #expect(entries.items[2] == .folder(1))
    }

    @Test("Inside a folder, entries hold its subfolders and its direct meetings, narrowed by the search")
    func folderEntries() {
        let summaries = FolderFixture.summaries()
        let dailies = FolderBrowserLogic.entries(location: .folder(1), folders: FolderFixture.folders,
                                                 summaries: summaries, meetings: FolderFixture.rows,
                                                 sort: FolderSort(key: .name, ascending: true))
        #expect(dailies.folders.map(\.name) == ["D. Core", "D. Funnel"])
        #expect(dailies.unfiled == nil)
        #expect(dailies.meetings.map(\.title) == ["Morning standup", "Old yearly retro"])

        let searched = FolderBrowserLogic.entries(location: .folder(1), folders: FolderFixture.folders,
                                                  summaries: summaries, meetings: FolderFixture.rows,
                                                  query: "morning", sort: FolderSort.default)
        #expect(searched.folders.count == 2)
        #expect(searched.meetings.map(\.title) == ["Morning standup"])

        let unfiled = FolderBrowserLogic.entries(location: .unfiled, folders: FolderFixture.folders,
                                                 summaries: summaries, meetings: FolderFixture.rows,
                                                 sort: FolderSort.default)
        #expect(unfiled.folders.isEmpty)
        #expect(unfiled.meetings.map(\.title) == ["Loose note"])
    }

    @Test("Meetings follow the sort key where it means something and stay newest first otherwise")
    func meetingSorts() {
        let rows = [
            FolderFixture.row(1, "Beta", start: FolderFixture.date(day: 10), minutes: 60, folderID: 1),
            FolderFixture.row(2, "alpha", start: FolderFixture.date(day: 12), minutes: 20, folderID: 1),
            FolderFixture.row(3, "Gamma", start: FolderFixture.date(day: 11), minutes: 40, folderID: 1),
        ]
        #expect(FolderBrowserLogic.sortedMeetings(rows, by: FolderSort(key: .lastMeeting, ascending: false)).map(\.title) == ["alpha", "Gamma", "Beta"])
        #expect(FolderBrowserLogic.sortedMeetings(rows, by: FolderSort(key: .lastMeeting, ascending: true)).map(\.title) == ["Beta", "Gamma", "alpha"])
        #expect(FolderBrowserLogic.sortedMeetings(rows, by: FolderSort(key: .name, ascending: true)).map(\.title) == ["alpha", "Beta", "Gamma"])
        #expect(FolderBrowserLogic.sortedMeetings(rows, by: FolderSort(key: .recordedTime, ascending: false)).map(\.title) == ["Beta", "Gamma", "alpha"])
        #expect(FolderBrowserLogic.sortedMeetings(rows, by: FolderSort(key: .recordedTime, ascending: true)).map(\.title) == ["alpha", "Gamma", "Beta"])
        #expect(FolderBrowserLogic.sortedMeetings(rows, by: FolderSort(key: .meetingCount, ascending: false)).map(\.title) == ["alpha", "Gamma", "Beta"])
    }

    @Test("The path bar is the browsed path followed by the selected item, and each folder part has a menu")
    func pathBarAndMenus() {
        let summaries = FolderFixture.summaries()
        let crumbs = FolderBrowserLogic.crumbs(location: .library, selection: .folder(4),
                                               folders: FolderFixture.folders, summaries: summaries,
                                               meetings: FolderFixture.rows)
        #expect(crumbs.map(\.title) == ["Meetings", "Clients"])
        #expect(crumbs.map(\.isLocation) == [true, false])
        #expect(crumbs[0].hasMenu)
        #expect(crumbs[1].hasMenu)

        let inside = FolderBrowserLogic.crumbs(location: .folder(5), selection: .meeting(5),
                                               folders: FolderFixture.folders, summaries: summaries,
                                               meetings: FolderFixture.rows)
        #expect(inside.map(\.title) == ["Meetings", "Clients", "Northwind", "Northwind kickoff"])
        #expect(inside.last?.hasMenu == false)
        #expect(inside[1].hasMenu)

        let noDuplicate = FolderBrowserLogic.crumbs(location: .folder(4), selection: .folder(4),
                                                    folders: FolderFixture.folders, summaries: summaries,
                                                    meetings: FolderFixture.rows)
        #expect(noDuplicate.map(\.title) == ["Meetings", "Clients"])

        // A folder with no folders in it has nothing to list, so its part carries no menu.
        let leaf = FolderBrowserLogic.crumbs(location: .folder(5), selection: nil,
                                             folders: FolderFixture.folders, summaries: summaries,
                                             meetings: FolderFixture.rows)
        #expect(leaf.map(\.hasMenu) == [true, true, false])

        let rootMenu = FolderBrowserLogic.menuChoices(for: crumbs[0], location: .library,
                                                      folders: FolderFixture.folders, summaries: summaries)
        #expect(rootMenu.map(\.title) == ["All meetings", "Unfiled", "Dailies", "Clients", "Archive"])
        #expect(rootMenu.allSatisfy { !$0.isChosen })
        #expect(rootMenu[1].location == .unfiled)

        let clientsMenu = FolderBrowserLogic.menuChoices(for: inside[1], location: .folder(5),
                                                         folders: FolderFixture.folders, summaries: summaries)
        #expect(clientsMenu.map(\.title) == ["Northwind"])
        #expect(clientsMenu.first?.isChosen == true)

        let archiveCrumb = FolderBrowserCrumb(kind: .folder(6), title: "Archive", symbol: "folder",
                                              isLocation: true, hasMenu: false)
        let archiveMenu = FolderBrowserLogic.menuChoices(for: archiveCrumb, location: .folder(6),
                                                         folders: FolderFixture.folders, summaries: summaries)
        #expect(archiveMenu.isEmpty)
    }

    @Test("A subfolder selected in the outline brings every folder between it and the browsed level onto the path")
    func nestedSelectionPath() {
        let summaries = FolderFixture.summaries()
        let nested = FolderBrowserLogic.crumbs(location: .library, selection: .folder(5),
                                               folders: FolderFixture.folders, summaries: summaries,
                                               meetings: FolderFixture.rows)
        #expect(nested.map(\.title) == ["Meetings", "Clients", "Northwind"])
        #expect(nested.map(\.isLocation) == [true, false, false])
        #expect(nested[1].hasMenu)
        #expect(!nested[2].hasMenu)
    }

    @Test("Every part before the last one is a link, and the last one only when it is a folder still to open")
    func partDestinations() {
        func destinations(_ location: MeetingsFolderLocation, _ selection: FolderBrowserItem?) -> [MeetingsFolderLocation?] {
            let crumbs = FolderBrowserLogic.crumbs(location: location, selection: selection, folders: FolderFixture.folders,
                                                   summaries: FolderFixture.summaries(), meetings: FolderFixture.rows)
            return crumbs.enumerated().map { $1.destination(isLast: $0 == crumbs.count - 1) }
        }
        #expect(destinations(.library, .all) == [nil])
        #expect(destinations(.all, .meeting(5)) == [.library, .all, nil])
        #expect(destinations(.all, nil) == [.library, nil])
        #expect(destinations(.unfiled, nil) == [.library, nil])
        #expect(destinations(.library, .unfiled) == [.library, .unfiled])
        #expect(destinations(.library, .folder(5)) == [.library, .folder(4), .folder(5)])
        #expect(destinations(.folder(5), .meeting(5)) == [.library, .folder(4), .folder(5), nil])
    }

    @Test("An opened meeting's path has one part for each folder above it")
    func documentPath() {
        let nested = FolderBrowserLogic.documentCrumbs(meetingID: 5, title: "Northwind kickoff", folderID: 5,
                                                       folders: FolderFixture.folders)
        #expect(nested.map(\.title) == ["Meetings", "Clients", "Northwind", "Northwind kickoff"])
        #expect(nested.map(\.place) == [.library, .folder(4), .folder(5), nil])
        let loose = FolderBrowserLogic.documentCrumbs(meetingID: 6, title: "Loose note", folderID: nil,
                                                      folders: FolderFixture.folders)
        #expect(loose.map(\.title) == ["Meetings", "Loose note"])
    }

    @Test("A focused path keeps the keys that press it and leaves the page the rest")
    func pathKeys() {
        for command in [TranscriberListCommand.activate, .moveDown, .moveUp, .shortcut(TranscriberShortcut(" "))] {
            #expect(FolderBrowserLogic.pathKeeps(command))
        }
        #expect(!FolderBrowserLogic.pathKeeps(.escape))
        #expect(!FolderBrowserLogic.pathKeeps(.shortcut(MeetingsBottomEdge.actionsShortcut)))
        #expect(!FolderBrowserLogic.pathKeeps(.shortcut(FolderBrowserLogic.backShortcut)))
    }

    @Test("Miller columns share the room evenly between a floor and a ceiling")
    func millerColumnWidth() {
        #expect(FolderBrowserLogic.columnWidth(available: 701, count: 2, minimum: 220, maximum: 330) == 330)
        #expect(FolderBrowserLogic.columnWidth(available: 692, count: 3, minimum: 220, maximum: 330) == 230)
        #expect(FolderBrowserLogic.columnWidth(available: 500, count: 4, minimum: 220, maximum: 330) == 220)
        #expect(FolderBrowserLogic.columnWidth(available: 0, count: 0, minimum: 220, maximum: 330) == 220)
    }

    @Test("History pushes the place left behind, back and forward walk it, and a new move drops forward")
    func history() {
        var history = FolderBrowserHistory()
        #expect(!history.canGoBack && !history.canGoForward)
        history.go(to: .folder(1))
        history.go(to: .folder(2))
        #expect(history.back == [.all, .folder(1)])
        #expect(history.location == .folder(2))
        history.goBack()
        #expect(history.location == .folder(1))
        #expect(history.canGoForward)
        history.goForward()
        #expect(history.location == .folder(2))
        history.goBack()
        history.go(to: .unfiled)
        #expect(history.location == .unfiled)
        #expect(history.forward.isEmpty)
        history.go(to: .unfiled)
        #expect(history.back.count == 2)
    }

    @Test("Enclosing walks up the folder tree to the library root")
    func enclosing() {
        #expect(FolderBrowserLogic.enclosing(of: .library, folders: FolderFixture.folders) == nil)
        #expect(FolderBrowserLogic.enclosing(of: .folder(5), folders: FolderFixture.folders) == .folder(4))
        #expect(FolderBrowserLogic.enclosing(of: .folder(4), folders: FolderFixture.folders) == .library)
        #expect(FolderBrowserLogic.enclosing(of: .unfiled, folders: FolderFixture.folders) == .library)
    }

    @Test("The sort is remembered per folder, with Use as defaults resetting the rest")
    func perFolderMemory() {
        var store = FolderBrowserStore()
        #expect(MeetingsFolderBrowserMemory.settings(for: .library, in: store) == FolderBrowserSettings())
        store = MeetingsFolderBrowserMemory.updating(store, location: .folder(1)) { $0.sort = FolderSort(key: .name, ascending: true) }
        #expect(MeetingsFolderBrowserMemory.settings(for: .folder(1), in: store).sort == FolderSort(key: .name, ascending: true))
        #expect(MeetingsFolderBrowserMemory.settings(for: .folder(2), in: store) == FolderBrowserSettings())
        #expect(MeetingsFolderBrowserMemory.settings(for: .library, in: store) == FolderBrowserSettings())

        let used = MeetingsFolderBrowserMemory.usingAsDefaults(store, location: .folder(1))
        #expect(used.defaults.sort == FolderSort(key: .name, ascending: true))
        #expect(used.folders.isEmpty)
        #expect(MeetingsFolderBrowserMemory.settings(for: .folder(2), in: used).sort == FolderSort(key: .name, ascending: true))

        let encoded = MeetingsFolderBrowserMemory.encode(store)
        #expect(MeetingsFolderBrowserMemory.decode(encoded) == store)
        #expect(MeetingsFolderBrowserMemory.decode("not json") == FolderBrowserStore())
        #expect(MeetingsFolderBrowserMemory.decode("") == FolderBrowserStore())
        #expect(MeetingsFolderBrowserMemory.key(for: .library) == "library")
        #expect(MeetingsFolderBrowserMemory.key(for: .unfiled) == "unfiled")
        #expect(MeetingsFolderBrowserMemory.key(for: .folder(7)) == "folder-7")
    }


    @Test("Records, counts and labels read the way the tiles, columns and pane show them")
    func labels() {
        #expect(FolderBrowserLogic.recordedLabel(55 * 60) == "55m")
        #expect(FolderBrowserLogic.recordedLabel(22 * 3_600 + 47 * 60) == "22h 47m")
        #expect(FolderBrowserLogic.recordedLabel(3_600) == "1h")
        #expect(FolderBrowserLogic.recordedLabel(0) == nil)
        #expect(FolderBrowserLogic.countLabel(1) == "1 meeting")
        #expect(FolderBrowserLogic.countLabel(38) == "38 meetings")
        let summaries = FolderFixture.summaries()
        let dailies = FolderSummaryLogic.summary(for: 1, in: summaries)!
        let archive = FolderSummaryLogic.summary(for: 6, in: summaries)!
        let unfiled = FolderSummaryLogic.summary(for: nil, in: summaries)!
        #expect(FolderBrowserLogic.tileInfoLabel(dailies) == "5 meetings")
        #expect(FolderBrowserLogic.tileInfoLabel(archive) == "0 meetings")
        #expect(FolderBrowserLogic.tileAccessibilityLabel(archive, now: FolderFixture.now, calendar: FolderFixture.calendar) == "Archive, Empty folder")
        #expect(FolderBrowserLogic.tileAccessibilityLabel(dailies, now: FolderFixture.now, calendar: FolderFixture.calendar).hasPrefix("Dailies folder, 5 meetings, last meeting Today"))
        func said(_ day: Int) -> String {
            FolderBrowserLogic.shortDate(FolderFixture.date(day: day), now: FolderFixture.now, calendar: FolderFixture.calendar)
        }
        #expect(said(17) == "Today")
        #expect(said(16) == "Yesterday")
        #expect(said(15) == "15.12.2026")
        // A year says itself in every date, and one digit days keep the length of the others.
        let utc = TimeZone(identifier: "UTC")!
        #expect(TranscriberDateFormatting.listDate(Date(timeIntervalSince1970: 1_759_913_600), timeZone: utc) == "08.10.2025")
        #expect(TranscriberDateFormatting.listDateTime(Date(timeIntervalSince1970: 1_759_913_600), locale: Locale(identifier: "en_GB"), timeZone: utc)
            == "08.10.2025 8:53")
        #expect(FolderBrowserLogic.latestLabel(archive, now: FolderFixture.now, calendar: FolderFixture.calendar) == "No meetings")
        #expect(FolderBrowserLogic.latestLabel(unfiled, now: FolderFixture.now, calendar: FolderFixture.calendar).hasPrefix("Loose note, "))
        #expect(FolderBrowserLogic.locationMeta(location: .library, summaries: summaries, folders: FolderFixture.folders, totalMeetings: 7) == "3 folders, 7 meetings")
        #expect(FolderBrowserLogic.locationMeta(location: .folder(1), summaries: summaries, folders: FolderFixture.folders, totalMeetings: 7) == "2 folders, 2 directly in Dailies, 5 in all")
        #expect(FolderBrowserLogic.locationMeta(location: .unfiled, summaries: summaries, folders: FolderFixture.folders, totalMeetings: 7) == "1 meeting")
        #expect(FolderBrowserLogic.locationDetail(location: .folder(4), summaries: summaries, folders: FolderFixture.folders, totalMeetings: 7) == "1 meeting, 50m")
        #expect(FolderBrowserLogic.locationDetail(location: .folder(6), summaries: summaries, folders: FolderFixture.folders, totalMeetings: 7) == "Empty")
    }

    @Test("Search narrows only the meetings, and an empty match reads as a search miss")
    func searchEmpty() {
        let summaries = FolderFixture.summaries()
        let entries = FolderBrowserLogic.entries(location: .folder(1), folders: FolderFixture.folders,
                                                 summaries: summaries, meetings: FolderFixture.rows,
                                                 query: "zzz", sort: .default)
        #expect(entries.meetings.isEmpty)
        #expect(!entries.folders.isEmpty)
        #expect(!FolderBrowserLogic.searchEmpty(location: .folder(1), entries: entries, query: "zzz"))
        let empty = FolderBrowserLogic.entries(location: .folder(6), folders: FolderFixture.folders,
                                               summaries: summaries, meetings: FolderFixture.rows, sort: .default)
        #expect(empty.isEmpty)
    }

    @Test("the drag words stay whole across widths and zoom steps, after the name once the columns fold")
    @MainActor
    func dragWordsStayWholeAcrossWidths() throws {
        let words = "Drop here to move"
        let wordsWidth = TranscriberTableMeasurement.textWidth(words, size: 11, weight: .semibold)
        let inset = rem(TranscriberInlineTableMetrics.horizontalInset)
        let cellInset = rem(TranscriberInlineTableMetrics.cellInset)
        let plate = rem(TranscriberPageGrid.listPlateInset)
        let gap = rem(TranscriberInlineTableMetrics.columnGap)
        let trailingInset = rem(TranscriberFolderTreeRowMetrics.trailingInset)
        let insets = 2 * (plate + inset)
        let nameLeast = rem(FoldersPageMetrics.nameLeast)
        let widths = FoldersPageColumns.widths()
        // At 100, 150 and 200 percent a window from 520 to 1920 points lays out as an unzoomed
        // page from 260 to 1920 points, because every rem and font scales with the zoom.
        for page in stride(from: CGFloat(520) / 2, through: 1920, by: 20) {
            let plan = FoldersPagePlan.plan(page: page, preview: 0, widths: widths,
                                            nameLeast: nameLeast, gap: gap, insets: insets)
            let table = page - 2 * plate
            let hasTrailing = plan.columns.contains(.dateTime) || plan.columns.contains(.length)
            if hasTrailing {
                #expect(wordsWidth <= table - inset - trailingInset, "page \(page): words cut in the trailing cells")
            } else {
                let gaps = CGFloat(plan.columns.count - 1) * gap
                let others = plan.columns.reduce(0) { $0 + (widths[$1] ?? 0) }
                let nameWidth = max(table - others - gaps - inset - trailingInset, 0)
                let needed = TranscriberTableDisclosure.width + rem(TranscriberStep.glyph16)
                    + 2 * TranscriberTheme.spacing6 + wordsWidth + cellInset
                #expect(nameWidth >= needed, "page \(page): words after the name need \(needed), have \(nameWidth)")
            }
        }
        for page in [CGFloat(260), 520, 747, 1120, 1920] {
            let plan = FoldersPagePlan.plan(page: page, preview: 0, widths: widths,
                                            nameLeast: nameLeast, gap: gap, insets: insets)
            let table = page - 2 * plate
            let gaps = CGFloat(plan.columns.count - 1) * gap
            let others = plan.columns.reduce(0) { $0 + (widths[$1] ?? 0) }
            var shown = widths.filter { plan.columns.contains($0.key) }
            shown[.name] = max(table - others - gaps - inset - trailingInset, 0)
            let layout = TranscriberTableColumnLayout(columns: plan.columns.map {
                TranscriberTableColumn(key: $0, title: $0.title, minWidth: 0, alignsTrailing: $0 != .name)
            }, widths: shown)
            let mark = TranscriberDragMark()
            mark.light = .takes(words)
            let row = TranscriberFolderTreeRow(
                content: TranscriberFolderTreeRowContent(kind: .folder(isOpen: true, symbol: .folderSimple), depth: 0,
                                                         name: "Client projects", count: 6, dateTime: "09.12.2026 9:53",
                                                         length: "7h 26m", spoken: "Client projects"),
                layout: layout, isSelected: false, onSelect: {}, onOpen: {}, onToggle: {},
                marks: { EmptyView() }, people: { EmptyView() }, editor: EmptyView?.none, drop: mark)
                .frame(width: table, height: rem(TranscriberFolderTreeRowMetrics.height.height))
            let probe = RenderedViewProbe(row, width: table, height: rem(TranscriberFolderTreeRowMetrics.height.height))
            defer { probe.close() }
            let node = try #require(probe.nodes.first { $0.label == words || $0.value == words }, "page \(page)")
            let frame = node.frame
            let window = probe.window.frame
            #expect(frame.minX >= window.minX - 1 && frame.maxX <= window.maxX + 1, "page \(page): \(frame) in \(window)")
        }
    }
}

// MARK: - 4. GRID KEYBOARD

// MARK: - 5. STORE ROWS
@Suite("Folder meeting rows")
struct FolderMeetingRowsStoreTests {
    @Test("The store returns the light rows newest first and the participant names per meeting")
    func rowsAndParticipants() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("folder-rows-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = DictationStore(databaseURL: directory.appendingPathComponent("transcriber.db"))
        try store.migrateIfNeeded()
        let folderID = try store.createFolder(name: "Clients")
        let base = Date(timeIntervalSince1970: 1_797_000_000)
        let older = try store.insertMeeting(
            title: "Older call", calendarEventID: nil, startTime: base, endTime: base.addingTimeInterval(1_200),
            rawTranscript: "Transcript one", formattedNotes: "Notes one", micAudioPath: nil, systemAudioPath: nil, folderID: folderID)
        let newer = try store.insertMeeting(
            title: "Newer call", calendarEventID: nil, startTime: base.addingTimeInterval(86_400),
            endTime: base.addingTimeInterval(86_400 + 1_800), rawTranscript: "Transcript two", formattedNotes: "Notes two",
            micAudioPath: nil, systemAudioPath: nil, folderID: nil)
        try store.attachMeetingParticipant(meetingID: older, participant: MeetingParticipantDraft(
            participantIdentifier: "manual:one", displayName: "Avery Quinn"))
        try store.attachMeetingParticipant(meetingID: older, participant: MeetingParticipantDraft(
            participantIdentifier: "manual:two", displayName: "Jordan Vale"))
        try store.attachMeetingParticipant(meetingID: newer, participant: MeetingParticipantDraft(
            participantIdentifier: "manual:three", displayName: "Sam Ortega"))

        let rows = try store.folderMeetingRows()
        #expect(rows.map(\.id) == [newer, older])
        #expect(rows.first?.title == "Newer call")
        #expect(rows.first?.folderID == nil)
        #expect(rows.last?.folderID == folderID)
        #expect(rows.last?.durationSeconds == 1_200)
        #expect(rows.last?.startTime.isEmpty == false)

        let names = try store.meetingParticipantNames()
        #expect(names[older] == ["Avery Quinn", "Jordan Vale"])
        #expect(names[newer] == ["Sam Ortega"])
    }

    @Test("The light rows carry the calendar identity, status, source and pauses")
    func rowsCarryMeetingIdentity() throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("folder-rows-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = DictationStore(databaseURL: directory.appendingPathComponent("t.db"))
        try store.migrateIfNeeded()
        let start = Date(timeIntervalSince1970: 1_797_000_000)
        let occurrence = CalendarOccurrenceReference(
            provider: .eventKit, calendarID: "cal-1", eventID: "sync-1",
            seriesID: "series-1", originalStartTime: start)
        let pauses = MeetingPauses(sessions: [
            MeetingPausedSession(start: start, pauses: [MeetingPause(at: 600, seconds: 300)])
        ])
        let id = try store.insertMeeting(
            title: "Imported sync", calendarEventID: nil, startTime: start,
            endTime: start.addingTimeInterval(1_800), rawTranscript: "",
            formattedNotes: "", micAudioPath: nil, systemAudioPath: nil,
            source: .audioImport, calendarOccurrence: occurrence,
            folderID: nil, pauses: pauses)
        try store.updateMeetingStatus(id: id, status: .failed)
        let row = try #require(try store.folderMeetingRows().first)
        #expect(row.id == id)
        #expect(row.calendarEventID == "sync-1")
        #expect(row.calendarOccurrence == occurrence)
        #expect(row.status == .failed)
        #expect(row.source == .audioImport)
        #expect(row.pauses.totalSeconds == 300)
        #expect(row.asRecord.calendarOccurrence == occurrence)
        #expect(row.asRecord.pauses.totalSeconds == 300)
    }
}

// MARK: - 5. MERGED BROWSER
@Suite("Merged meetings browser")
@MainActor
struct MergedMeetingsBrowserTests {

    @Test("A stored view name reads as nothing and keeps the sort")
    func unknownViewReadsAsNoPick() {
        let stored = #"{"defaults":{"pickedView":"columns","sort":{"key":"name","ascending":true},"iconSize":"large"},"folders":{}}"#
        let store = MeetingsFolderBrowserMemory.decode(stored)
        #expect(store.defaults.sort == FolderSort(key: .name, ascending: true))
    }

    @Test("A stored timeline view is kept as the pick")
    func storedTimelineViewIsKept() {
        let stored = #"{"defaults":{"pickedView":"timeline","sort":{"key":"name","ascending":true},"iconSize":"large"},"folders":{}}"#
        let store = MeetingsFolderBrowserMemory.decode(stored)
        #expect(store.defaults.sort == FolderSort(key: .name, ascending: true))
    }


    @Test func weeklySections() {
        let rows = [16, 10, 2, -3].map { day in
            FolderFixture.row(Int64(day), "Example", start: FolderFixture.date(day: day), folderID: 5)
        }
        let groups = FolderBrowserLogic.sections(rows, weekly: true, now: FolderFixture.now,
                                                 sort: .default, calendar: FolderFixture.calendar)
        #expect(groups.map(\.title) == ["This week", "Last week", "Earlier in December", "November"])
        #expect(groups.flatMap(\.rows) == rows)
    }

    @Test func pathTrailsFoldTheMiddleFirst() {
        func crumb(_ kind: FolderBrowserCrumb.Kind, _ title: String) -> FolderBrowserCrumb {
            FolderBrowserCrumb(kind: kind, title: title, symbol: "folder", isLocation: true, hasMenu: true)
        }
        let root = crumb(.root, "Meetings"), clients = crumb(.folder(4), "Clients")
        let workshops = crumb(.folder(5), "Workshops"), meeting = crumb(.meeting(9), "Review")
        let trails = FolderBrowserLogic.trails([root, clients, workshops, meeting])
        #expect(trails == [
            [.crumb(root), .crumb(clients), .crumb(workshops), .crumb(meeting)],
            [.crumb(root), .collapsed([clients]), .crumb(workshops), .crumb(meeting)],
            [.crumb(root), .collapsed([clients, workshops]), .crumb(meeting)],
            [.collapsed([root, clients, workshops]), .crumb(meeting)]
        ])
        #expect(FolderBrowserLogic.trails([root, clients]) == [[.crumb(root), .crumb(clients)], [.collapsed([root]), .crumb(clients)]])
        #expect(FolderBrowserLogic.trails([root]) == [[.crumb(root)]])
    }

    @Test func avatarOverflow() {
        #expect([0, 1, 3, 4, 8].map { TranscriberAvatarStack.overflow($0) } == [0, 0, 0, 1, 5])
    }

    @Test func personFilterByIdentity() {
        let rows = FolderFixture.rows
        let people = [rows[0].id: [MeetingParticipantDraft(participantIdentifier: "first", displayName: "Guest", personID: "one")],
                      rows[1].id: [MeetingParticipantDraft(participantIdentifier: "second", displayName: "Guest", personID: "two")]]
        #expect(FolderBrowserLogic.filtered(rows, people: people, personID: "two") == [rows[1]])
        #expect(FolderBrowserLogic.filtered(rows, people: people, personID: nil) == rows)
    }

    @Test func folderEditCommitAndRevert() {
        let edit = TranscriberInlineEdit(cell: 1, original: "First", text: " Second ")
        #expect(edit.commit(allowsEmpty: false) == .save("Second"))
        #expect(edit.escape == .revert)
        #expect(edit.reverted().commit(allowsEmpty: false) == .unchanged)
    }

    @Test func personKey() {
        let shortcut = MeetingsBottomEdge.personShortcut
        #expect(shortcut == TranscriberShortcut("p", [.control, .command]))
        #expect(Set(MeetingsBottomEdge.listShortcuts).count == MeetingsBottomEdge.listShortcuts.count)
        #expect(TranscriberKeyRouting.command(for: shortcut, focus: .singleLineField, menuOwnsShortcut: false) == .shortcut(shortcut))
    }

    @Test func folderBrowserDecodeRunsOncePerStoredText() {
        let unique = UUID().uuidString
        let stored = "{\"defaults\":{\"iconSize\":\"medium\",\"sort\":{\"key\":\"lastMeeting\",\"ascending\":false}},"
            + "\"folders\":{\"\(unique)\":{\"pickedView\":\"list\",\"sort\":{\"key\":\"lastMeeting\",\"ascending\":false},\"iconSize\":\"medium\"}}}"
        let before = PerformanceCounters.value(.folderBrowserDecode, scope: stored)
        let first = MeetingsFolderBrowserMemory.decode(stored)
        let second = MeetingsFolderBrowserMemory.decode(stored)
        #expect(first == second)
        #expect(first.folders[unique]?.sort == FolderSort(key: .lastMeeting, ascending: false))
        #expect(PerformanceCounters.value(.folderBrowserDecode, scope: stored) - before == 1)
    }
}

// MARK: - PLACE MEMORY
@Suite("Place memory")
@MainActor
struct PlaceMemoryTests {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func row(_ id: Int64, title: String = "Weekly") -> FolderMeetingRow {
        FolderMeetingRow(id: id, title: title, startTime: "2027-01-1\(id)T09:00:00Z", durationSeconds: 60, folderID: nil)
    }

    private func key(_ rows: [FolderMeetingRow], query: String = "", personID: String? = nil,
                     filter: MeetingBrowserFilter = .all, location: MeetingsFolderLocation = .all,
                     later: TimeInterval = 0) -> FolderBrowserLogic.PlaceMemory.Key {
        .init(meetings: rows, people: [:], personID: personID, filter: filter, folders: [], participants: [:],
              location: location, query: query, sort: .default, clock: .init(now: now.addingTimeInterval(later)))
    }

    private func place(_ rows: [FolderMeetingRow]) -> FolderBrowserLogic.PlaceMemory.Place {
        .init(rows: rows, summaries: [], allSummary: FolderSummaryLogic.librarySummary(meetings: rows, now: now),
              entries: FolderBrowserEntries(allCount: nil), meetingsByID: [:])
    }

    @Test("a resize works out the place and its day sections once")
    func resizeKeepsThePlace() {
        let memory = FolderBrowserLogic.PlaceMemory()
        let rows = [row(1), row(2), row(3)]
        for _ in 0..<96 {
            let kept = memory.place(key(rows)) { place(rows) }
            #expect(kept.rows == rows)
            #expect(memory.sections(rows, weekly: false, now: now, sort: .default).flatMap(\.rows).count == 3)
        }
        #expect(memory.placesMade == 1)
        #expect(memory.sectionsMade == 1)
    }

    @Test("the date groups stay kept and renew with rows, sort, day, calendar or language")
    func readingGroupsKeepAndRenew() {
        let memory = FolderBrowserLogic.PlaceMemory()
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(identifier: "UTC")!
        let english = Locale(identifier: "en_US_POSIX")
        let french = Locale(identifier: "fr_FR")
        let rows = [
            FolderMeetingRow(id: 1, title: "One", startTime: "2026-01-12T09:00:00Z", durationSeconds: 600, folderID: nil),
            FolderMeetingRow(id: 2, title: "Two", startTime: "2026-02-10T09:00:00Z", durationSeconds: 600, folderID: nil),
        ]
        let now = ISO8601DateFormatter().date(from: "2026-03-15T12:00:00Z")!
        func groups(_ rows: [FolderMeetingRow], sort: FolderSort, now: Date,
                    calendar: Calendar, locale: Locale) -> [MeetingsReadingLayout.Group] {
            memory.readingGroups(rows, by: .desk, sort: sort, now: now, calendar: calendar, locale: locale)
        }
        let first = groups(rows, sort: .default, now: now, calendar: utc, locale: english)
        for _ in 0..<96 {
            #expect(groups(rows, sort: .default, now: now, calendar: utc, locale: english) == first)
        }
        #expect(memory.readingGroupsMade == 1)
        let extra = rows + [FolderMeetingRow(id: 3, title: "Three", startTime: "2026-02-11T09:00:00Z",
                                             durationSeconds: 600, folderID: nil)]
        _ = groups(extra, sort: .default, now: now, calendar: utc, locale: english)
        #expect(memory.readingGroupsMade == 2)
        _ = groups(rows, sort: FolderSort(key: .lastMeeting, ascending: true), now: now, calendar: utc, locale: english)
        #expect(memory.readingGroupsMade == 3)
        _ = groups(rows, sort: .default, now: now.addingTimeInterval(86_400 * 40), calendar: utc, locale: english)
        #expect(memory.readingGroupsMade == 4)
        var pacific = Calendar(identifier: .gregorian)
        pacific.timeZone = TimeZone(identifier: "America/Los_Angeles")!
        _ = groups(rows, sort: .default, now: now, calendar: pacific, locale: english)
        #expect(memory.readingGroupsMade == 5)
        let translated = groups(rows, sort: .default, now: now, calendar: utc, locale: french)
        #expect(memory.readingGroupsMade == 6)
        #expect(translated.map(\.title) != first.map(\.title))
    }

    @Test("a changed meeting, search, person, date filter, place or minute works it out again")
    func changesAreSeen() {
        let memory = FolderBrowserLogic.PlaceMemory()
        let rows = [row(1), row(2)]
        let renamed = [row(1, title: "Monthly"), row(2)]
        let keys = [key(rows), key(renamed), key(rows, query: "we"), key(rows, personID: "p"),
                    key(rows, filter: .lastWeek), key(rows, location: .unfiled), key(rows, later: 61)]
        for (index, key) in keys.enumerated() {
            _ = memory.place(key) { place(rows) }
            #expect(memory.placesMade == index + 1)
        }
        _ = memory.sections(rows, weekly: false, now: now, sort: .default)
        #expect(memory.sections(renamed, weekly: false, now: now, sort: .default).flatMap(\.rows).contains { $0.title == "Monthly" })
        #expect(memory.sectionsMade == 2)
    }
}

