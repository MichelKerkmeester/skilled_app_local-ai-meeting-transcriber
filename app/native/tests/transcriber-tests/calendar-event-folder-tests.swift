// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Event Folder Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The folder chosen ahead of time: what an event and its series take, what a deleted folder
// leaves behind, a recording that starts from the event and the new table on an older library.
import Foundation
import SQLite3
import Testing
import TranscriberCore
@testable import TranscriberApp

private func occurrence(_ event: String, series: String? = nil, day: Int = 11, calendar: String = "primary")
    -> CalendarOccurrenceReference {
    CalendarOccurrenceReference(
        provider: .googleCalendar, calendarID: calendar, eventID: event, seriesID: series,
        originalStartTime: Date(timeIntervalSince1970: Double(day) * 86_400))
}

private func library() throws -> DictationStore {
    let url = FileManager.default.temporaryDirectory
        .appendingPathComponent("calendar-folder-\(UUID().uuidString)", isDirectory: true)
    try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
    let store = DictationStore(databaseURL: url.appendingPathComponent("library.db"))
    try store.migrateIfNeeded()
    return store
}

@Suite("CalendarEventFolder")
@MainActor
struct CalendarEventFolderTests {
    @Test("a series choice covers its occurrences unless one has its own, also no folder")
    func series() throws {
        let store = try library()
        let work = try store.createFolder(name: "Work")
        let side = try store.createFolder(name: "Side")
        let first = occurrence("e1", series: "s", day: 1)
        let second = occurrence("e2", series: "s", day: 8)
        #expect(CalendarEventFolder.folderID(for: first, store: store) == nil)

        CalendarEventFolder.choose(work, for: first, wholeSeries: true, store: store)
        #expect(CalendarEventFolder.folderID(for: second, store: store) == work)
        CalendarEventFolder.choose(side, for: second, wholeSeries: false, store: store)
        #expect(CalendarEventFolder.folderID(for: second, store: store) == side)
        #expect(CalendarEventFolder.folderID(for: first, store: store) == work)
        CalendarEventFolder.choose(nil, for: second, wholeSeries: false, store: store)
        #expect(CalendarEventFolder.folderID(for: second, store: store) == nil)
        // A choice for the series takes the occurrence's own along.
        CalendarEventFolder.choose(side, for: second, wholeSeries: true, store: store)
        #expect(CalendarEventFolder.folderID(for: second, store: store) == side)
    }

    @Test("a deleted folder leaves the event unfiled")
    func deletedFolder() throws {
        let store = try library()
        let work = try store.createFolder(name: "Work")
        CalendarEventFolder.choose(work, for: occurrence("e1"), wholeSeries: false, store: store)
        try store.deleteFolder(id: work)
        #expect(CalendarEventFolder.folderID(for: occurrence("e1"), store: store) == nil)
    }

    @Test("the choice follows an event to a new id and calendar, and stays at the old one for undo")
    func follows() throws {
        let store = try library()
        let work = try store.createFolder(name: "Work")
        let old = occurrence("e1", series: "s")
        let new = occurrence("e9", series: "t", calendar: "other")
        CalendarEventFolder.choose(work, for: old, wholeSeries: true, store: store)
        CalendarEventFolder.follow(from: old, to: new, store: store)
        #expect(CalendarEventFolder.folderID(for: new, store: store) == work)
        #expect(CalendarEventFolder.folderID(for: old, store: store) == work)
    }

    @Test("a recording added from the event lands in the chosen folder, and without one as before")
    func files() throws {
        let fixture = try Fixture.make(empty: true)
        let store = fixture.controller.dictationStore
        let work = try store.createFolder(name: "Work")
        func event(_ id: String) -> UnifiedCalendarEvent {
            UnifiedCalendarEvent(
                id: id, title: "Invented \(id)", startDate: Date(timeIntervalSince1970: 1_800_000_000),
                endDate: Date(timeIntervalSince1970: 1_800_003_600), isAllDay: false, source: .googleCalendar,
                calendarID: "primary")
        }
        CalendarEventFolder.choose(
            work, for: event("filed").resolvedCalendarOccurrence, wholeSeries: false, store: store)
        fixture.controller.createMeetingFromCalendarEvent(event("filed"), folderID: nil)
        fixture.controller.createMeetingFromCalendarEvent(event("plain"), folderID: nil)
        let meetings = try store.recentMeetings(limit: 10)
        #expect(meetings.first { $0.calendarEventID == "filed" }?.folderID == work)
        let plain = try #require(meetings.first { $0.calendarEventID == "plain" })
        #expect(plain.folderID == nil)
    }

    @Test("an older library gains the table and keeps its meetings")
    func migration() throws {
        let store = try library()
        let work = try store.createFolder(name: "Work")
        let id = try store.createLiveMeeting(
            title: "Invented", calendarEventID: "e1", startTime: Date(timeIntervalSince1970: 1_800_000_000),
            folderID: work)
        var db: OpaquePointer?
        #expect(sqlite3_open(store.resolvedDatabaseURL.path, &db) == SQLITE_OK)
        #expect(sqlite3_exec(db, "DROP TABLE calendar_event_folders", nil, nil, nil) == SQLITE_OK)
        sqlite3_close(db)
        try store.migrateIfNeeded()
        #expect(try store.meeting(id: id)?.folderID == work)
        try store.setCalendarFolderChoice(key: "k", folderID: work)
        #expect(try store.calendarFolderChoice(key: "k") == CalendarFolderChoice(folderID: work))
    }
}
