// ───────────────────────────────────────────────────────────────
// MODULE: Renamed Person Chat Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import SQLite3
import Testing
import TranscriberCore

@Suite("A renamed person in meeting chat")
struct RenamedPersonChatTests {
    private final class Library {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("renamed-chat-\(UUID().uuidString)")
        var url: URL { folder.appendingPathComponent("transcriber.db") }
        let store: DictationStore
        let person: String
        init() throws {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            store = DictationStore(databaseURL: folder.appendingPathComponent("transcriber.db"))
            try store.migrateIfNeeded()
            let start = Date(timeIntervalSince1970: 1_800_000_000)
            let id = try store.insertMeeting(
                title: "Synthetic meeting", calendarEventID: nil, startTime: start, endTime: start + 60,
                rawTranscript: "[10:00:00] Others: the harbour crane arrives on Monday", formattedNotes: "",
                micAudioPath: nil, systemAudioPath: nil)
            try store.attachMeetingParticipant(meetingID: id, participant: MeetingParticipantDraft(
                participantIdentifier: "manual:fixture", displayName: "Quillon"))
            person = try #require(try store.searchMeetingPeople(query: "").first?.personID)
        }
        deinit { try? FileManager.default.removeItem(at: folder) }
        func meetingsFound(_ words: String) throws -> Int {
            let retrieval = MeetingChatRetrieval(databaseURL: url)
            try retrieval.prepareIndex()
            return try retrieval.retrieve(question: words, scope: .init(selection: .all)).coverage.evidenceMeetingCount
        }
        func sql(_ text: String) throws {
            var db: OpaquePointer?
            defer { sqlite3_close(db) }
            guard sqlite3_open(url.path, &db) == SQLITE_OK, sqlite3_exec(db, text, nil, nil, nil) == SQLITE_OK else {
                throw CocoaError(.fileWriteUnknown)
            }
        }
    }

    @Test("chat finds their meetings by the new name")
    func findsNewName() throws {
        let library = try Library()
        #expect(try library.meetingsFound("Quillon") == 1)

        try library.store.renamePerson(personID: library.person, to: "Vespera")

        #expect(try library.meetingsFound("Vespera") == 1)
        #expect(try library.meetingsFound("Quillon") == 0)
    }

    // A rename made by an earlier build left the index under the old name and marked nothing.
    @Test("a library renamed before is read again once")
    func upgradesOnce() throws {
        let library = try Library()
        #expect(try library.meetingsFound("Quillon") == 1)
        try library.sql("""
            UPDATE meeting_people SET display_name='Vespera';
            DELETE FROM local_migrations WHERE identifier='meeting_chat_person_names_v1';
            """)

        try library.store.migrateIfNeeded()
        #expect(try library.meetingsFound("Vespera") == 1)

        try library.sql("CREATE TABLE marks(n); CREATE TRIGGER count_marks AFTER INSERT ON meeting_chat_dirty_sources BEGIN INSERT INTO marks VALUES(1); END")
        try library.store.migrateIfNeeded()
        try library.sql("CREATE TABLE none_marked(n CHECK(n=0)); INSERT INTO none_marked SELECT count(*) FROM marks")
    }
}
