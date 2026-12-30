// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Renamed Person Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
import TranscriberCore

@Suite("A renamed person in a meeting")
struct CalendarRenamedPersonTests {
    @Test("the meetings they were in show the new name")
    func meetingShowsNewName() throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("renamed-person-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = DictationStore(databaseURL: directory.appendingPathComponent("transcriber.db"))
        try store.migrateIfNeeded()
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        let id = try store.insertMeeting(
            title: "Synthetic meeting", calendarEventID: nil, startTime: start, endTime: start + 60,
            rawTranscript: "", formattedNotes: "", micAudioPath: nil, systemAudioPath: nil)
        try store.attachMeetingParticipant(meetingID: id, participant: MeetingParticipantDraft(
            participantIdentifier: "manual:fixture", displayName: "Fixture Nmae"))
        let person = try #require(try store.searchMeetingPeople(query: "").first?.personID)

        try store.renamePerson(personID: person, to: "Fixture Name")

        #expect(try store.listMeetingParticipants(meetingID: id).map(\.displayName) == ["Fixture Name"])
        #expect(try store.meetingParticipantNames()[id] == ["Fixture Name"])
    }

    @Test("the next meeting keeps the name typed on the People page")
    func keepsTypedName() throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("calendar-renamed-person-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = DictationStore(databaseURL: directory.appendingPathComponent("transcriber.db"))
        try store.migrateIfNeeded()
        func meetingWithGuest(named name: String) throws {
            let start = Date(timeIntervalSince1970: 1_800_000_000)
            let id = try store.insertMeeting(
                title: "Synthetic meeting", calendarEventID: nil, startTime: start, endTime: start + 60,
                rawTranscript: "", formattedNotes: "", micAudioPath: nil, systemAudioPath: nil)
            try store.attachCalendarMeetingParticipants(meetingID: id, participants: [
                MeetingParticipantDraft(participantIdentifier: "calendar:guest@example.test", displayName: name,
                                        emailAddress: "guest@example.test"),
            ])
        }
        func names() throws -> [String] {
            try store.searchMeetingPeople(query: "").map(\.displayName)
        }

        try meetingWithGuest(named: "guest")
        // The calendar may still correct a name nobody typed.
        try meetingWithGuest(named: "Guest G")
        #expect(try names() == ["Guest G"])

        let person = try #require(try store.searchMeetingPeople(query: "").first?.personID)
        try store.renamePerson(personID: person, to: "Fixture Name")
        try meetingWithGuest(named: "Guest G")
        #expect(try names() == ["Fixture Name"])
    }
}
