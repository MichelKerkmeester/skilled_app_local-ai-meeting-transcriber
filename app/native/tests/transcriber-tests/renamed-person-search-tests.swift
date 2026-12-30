// ───────────────────────────────────────────────────────────────
// MODULE: Renamed Person Search Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import SQLite3
import Testing
import TranscriberCore

@Suite("A renamed person in global search", .serialized)
struct RenamedPersonSearchTests {
    private final class Library {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("renamed-search-\(UUID().uuidString)")
        var url: URL { folder.appendingPathComponent("transcriber.db") }
        let store: DictationStore
        var named: Int64 = 0, other: Int64 = 0
        init(meetings: Int = 0, transcript: String = "harbour crane") throws {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            store = DictationStore(databaseURL: folder.appendingPathComponent("transcriber.db"))
            try store.migrateIfNeeded()
            let start = Date(timeIntervalSince1970: 1_800_000_000)
            func meeting() throws -> Int64 {
                try store.insertMeeting(
                    title: "Synthetic meeting", calendarEventID: nil, startTime: start, endTime: start + 60,
                    rawTranscript: transcript, formattedNotes: "", micAudioPath: nil, systemAudioPath: nil)
            }
            named = try meeting()
            other = try meeting()
            try attach(named, "Quillon")
            for _ in 0..<meetings { try attach(meeting(), "Quillon") }
        }
        deinit { try? FileManager.default.removeItem(at: folder) }
        func attach(_ meetingID: Int64, _ name: String) throws {
            try store.attachMeetingParticipant(meetingID: meetingID, participant: MeetingParticipantDraft(
                participantIdentifier: "manual:\(name)", displayName: name, emailAddress: "guest@example.test"))
        }
        func person(_ name: String) throws -> String {
            try #require(try store.searchMeetingPeople(query: name).first?.personID)
        }
    }

    private static func found(_ words: String, in url: URL) throws -> [String] {
        try GlobalSearchIndex(databaseURL: url).search(.init(text: words, kinds: [.meeting])).map(\.sourceID)
    }

    private static func text(_ sql: String, in url: URL) throws -> String {
        var db: OpaquePointer?
        var statement: OpaquePointer?
        defer { sqlite3_finalize(statement); sqlite3_close(db) }
        guard sqlite3_open(url.path, &db) == SQLITE_OK,
              sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK,
              sqlite3_step(statement) == SQLITE_ROW else { throw CocoaError(.fileReadUnknown) }
        return sqlite3_column_text(statement, 0).map { String(cString: $0) } ?? ""
    }

    @Test("a rename and a merge reach the search text")
    func followsRenameAndMerge() throws {
        let library = try Library()
        let id = String(library.named)
        #expect(try Self.found("Quillon", in: library.url) == [id])

        try library.store.renamePerson(personID: library.person("Quillon"), to: "Vespera")
        #expect(try Self.found("Vespera", in: library.url) == [id])
        #expect(try Self.found("Quillon", in: library.url).isEmpty)

        try library.attach(library.other, "Oriel")
        try library.store.mergeMeetingPeople(targetID: library.person("Oriel"), sourceID: library.person("Vespera"))
        #expect(try Self.found("Oriel", in: library.url).sorted() == [id, String(library.other)].sorted())
        #expect(try Self.found("Vespera", in: library.url).isEmpty)
    }

    @Test("a rename of a suppressed person rewrites nothing, also after an upgrade")
    func suppressedRenameRewritesNothing() throws {
        let library = try Library()
        let id = String(library.named)
        let person = try library.person("Quillon")
        #expect(try Self.found("Quillon", in: library.url) == [id])
        // The person triggers as an earlier build carried them, then the row suppressed.
        try Self.execute("""
            DROP TRIGGER IF EXISTS global_search_meeting_v2_meeting_people_UPDATE;
            CREATE TRIGGER global_search_meeting_v2_meeting_people_UPDATE AFTER UPDATE OF display_name ON meeting_people
            WHEN OLD.display_name IS NOT NEW.display_name BEGIN
                DELETE FROM global_search_documents WHERE identity IN (SELECT 'meeting:' || meeting_id FROM (SELECT meeting_id FROM meeting_participants WHERE person_id=NEW.id));
                INSERT INTO global_search_documents(identity,kind,source_id,timestamp,title,text,app_name,bundle_id)
                    SELECT * FROM global_search_meeting_v2 WHERE identity IN (SELECT 'meeting:' || meeting_id FROM (SELECT meeting_id FROM meeting_participants WHERE person_id=NEW.id));
            END;
            DROP TRIGGER IF EXISTS global_search_meeting_v2_meeting_participants_PERSON;
            CREATE TRIGGER global_search_meeting_v2_meeting_participants_PERSON AFTER UPDATE OF person_id, source ON meeting_participants
            WHEN OLD.source IS NOT NEW.source OR (SELECT display_name FROM meeting_people WHERE id=OLD.person_id) IS NOT (SELECT display_name FROM meeting_people WHERE id=NEW.person_id) BEGIN
                DELETE FROM global_search_documents WHERE identity='meeting:' || NEW.meeting_id;
                INSERT INTO global_search_documents(identity,kind,source_id,timestamp,title,text,app_name,bundle_id)
                    SELECT * FROM global_search_meeting_v2 WHERE identity='meeting:' || NEW.meeting_id;
            END;
            UPDATE meeting_participants SET is_suppressed=1 WHERE meeting_id=\(library.named);
            CREATE TABLE rewrites(n INTEGER);
            CREATE TRIGGER count_rewrites AFTER INSERT ON global_search_documents BEGIN INSERT INTO rewrites VALUES(1); END;
            """, in: library.url)
        try library.store.renamePerson(personID: person, to: "Vespera")
        #expect(try Self.text("SELECT count(*) FROM rewrites", in: library.url) == "1")
        let documents = try Self.text("SELECT group_concat(rowid || identity || text, '~') FROM global_search_documents", in: library.url)
        _ = try GlobalSearchIndex(databaseURL: library.url)
        #expect(try Self.text("SELECT instr(sql,'is_suppressed=0')>0 FROM sqlite_master WHERE name='global_search_meeting_v2_meeting_people_UPDATE'", in: library.url) == "1")
        #expect(try Self.text("SELECT instr(sql,'manual:%')>0 FROM sqlite_master WHERE name='global_search_meeting_v2_meeting_participants_PERSON'", in: library.url) == "1")
        #expect(try Self.text("SELECT group_concat(rowid || identity || text, '~') FROM global_search_documents", in: library.url) == documents)
        try Self.execute("DELETE FROM rewrites", in: library.url)
        try library.store.renamePerson(personID: person, to: "Ondine")
        #expect(try Self.text("SELECT count(*) FROM rewrites", in: library.url) == "0")
        #expect(try Self.found("Ondine", in: library.url).isEmpty)
        #expect(try Self.found("crane", in: library.url).sorted() == [id, String(library.other)].sorted())
        try Self.execute("UPDATE meeting_participants SET is_suppressed=0 WHERE meeting_id=\(library.named)", in: library.url)
        #expect(try Self.found("Ondine", in: library.url) == [id])
    }

    @Test("a rename past a manual row of one meeting rewrites nothing")
    func manualRenameRewritesNothing() throws {
        let library = try Library()
        let id = String(library.named)
        #expect(try Self.found("Quillon", in: library.url) == [id])
        try Self.execute("""
            UPDATE meeting_participants SET source='manual', participant_identifier='contact:synthetic' WHERE meeting_id=\(library.named);
            CREATE TABLE rewrites(n INTEGER);
            CREATE TRIGGER count_rewrites AFTER INSERT ON global_search_documents BEGIN INSERT INTO rewrites VALUES(1); END;
            """, in: library.url)
        try library.store.renamePerson(personID: library.person("Quillon"), to: "Vespera")
        #expect(try Self.text("SELECT count(*) FROM rewrites", in: library.url) == "0")
        #expect(try Self.found("Quillon", in: library.url) == [id])
        #expect(try Self.found("Vespera", in: library.url).isEmpty)
    }

    @Test("a person change that changes no shown name rewrites nothing")
    func personChangeRewritesNothing() throws {
        let library = try Library()
        let id = String(library.named)
        try library.attach(library.other, "Oriel")
        #expect(try Self.found("Oriel", in: library.url) == [String(library.other)])
        try Self.execute("""
            UPDATE meeting_participants SET source='manual', participant_identifier='contact:synthetic' WHERE meeting_id=\(library.named);
            CREATE TABLE rewrites(n INTEGER);
            CREATE TRIGGER count_rewrites AFTER INSERT ON global_search_documents BEGIN INSERT INTO rewrites VALUES(1); END;
            """, in: library.url)
        let oriel = try library.person("Oriel")
        try Self.execute("UPDATE meeting_participants SET person_id='\(oriel)' WHERE meeting_id=\(library.named)", in: library.url)
        #expect(try Self.text("SELECT count(*) FROM rewrites", in: library.url) == "0")
        #expect(try Self.found("Quillon", in: library.url) == [id])
        #expect(try Self.found("Oriel", in: library.url) == [String(library.other)])
    }

    /// The meeting search an earlier build installed: it read the name on the meeting's row.
    private static func installEarlierSearch(in url: URL) throws {
        let select = """
            SELECT 'meeting:' || m.id AS identity,'meeting' AS kind,CAST(m.id AS TEXT) AS source_id,
                coalesce((julianday(m.start_time)-2440587.5)*86400.0,0) AS timestamp, m.title,
                coalesce(m.raw_transcript,'') || char(10) ||
                coalesce((SELECT group_concat(p.display_name,char(10)) FROM meeting_participants p
                          WHERE p.meeting_id=m.id AND p.is_suppressed=0),'') AS text,
                '' AS app_name,'' AS bundle_id FROM meetings m WHERE m.deleted_at IS NULL
            """
        var script = """
            CREATE TABLE global_search_documents (rowid INTEGER PRIMARY KEY, identity TEXT NOT NULL UNIQUE,
                kind TEXT NOT NULL, source_id TEXT NOT NULL, timestamp REAL NOT NULL,
                title TEXT NOT NULL, text TEXT NOT NULL, app_name TEXT NOT NULL, bundle_id TEXT NOT NULL);
            CREATE VIRTUAL TABLE global_search_fts USING fts5(title,text,content='global_search_documents',content_rowid='rowid');
            CREATE TRIGGER global_search_document_insert AFTER INSERT ON global_search_documents BEGIN
                INSERT INTO global_search_fts(rowid,title,text) VALUES(NEW.rowid,NEW.title,NEW.text); END;
            CREATE TRIGGER global_search_document_delete AFTER DELETE ON global_search_documents BEGIN
                INSERT INTO global_search_fts(global_search_fts,rowid,title,text) VALUES('delete',OLD.rowid,OLD.title,OLD.text); END;
            CREATE VIEW global_search_meeting_v2 AS \(select);
            INSERT INTO global_search_documents(identity,kind,source_id,timestamp,title,text,app_name,bundle_id)
                SELECT * FROM global_search_meeting_v2;
            """
        for table in ["meetings", "meeting_participants"] {
            for event in ["INSERT", "UPDATE", "DELETE"] {
                script += "CREATE TRIGGER global_search_meeting_v2_\(table)_\(event) AFTER \(event) ON \(table) BEGIN SELECT 1; END;"
            }
        }
        var db: OpaquePointer?
        defer { sqlite3_close(db) }
        guard sqlite3_open(url.path, &db) == SQLITE_OK, sqlite3_exec(db, script, nil, nil, nil) == SQLITE_OK else {
            throw CocoaError(.fileWriteUnknown)
        }
    }

    // The rename runs away from the main thread, and other writes wait for it.
    @Test("a person of 200 long meetings is renamed with one rewrite of each")
    func renamesManyMeetings() throws {
        // About the words of an hour's meeting in each.
        let library = try Library(meetings: 199, transcript: String(repeating: "harbour crane budget review. ", count: 2_000))
        #expect(try Self.found("Quillon", in: library.url).count == 50)
        try Self.execute("""
            CREATE TABLE rewrites(n INTEGER);
            CREATE TRIGGER count_rewrites AFTER INSERT ON global_search_documents BEGIN INSERT INTO rewrites VALUES(1); END;
            """, in: library.url)
        let person = try library.person("Quillon")

        let started = Date()
        try library.store.renamePerson(personID: person, to: "Vespera")
        let elapsed = Date().timeIntervalSince(started)
        print("RENAME200 ms=\(Int(elapsed * 1_000))")

        #expect(try Self.text("SELECT count(*) FROM rewrites", in: library.url) == "200")
        #expect(try Self.text("SELECT count(*) FROM global_search_documents WHERE text LIKE '%Vespera%'", in: library.url) == "200")
        #expect(elapsed < 20)
    }

    private static func execute(_ script: String, in url: URL) throws {
        var db: OpaquePointer?
        defer { sqlite3_close(db) }
        guard sqlite3_open(url.path, &db) == SQLITE_OK, sqlite3_exec(db, script, nil, nil, nil) == SQLITE_OK else {
            throw CocoaError(.fileWriteUnknown)
        }
    }

    @Test("an installed search is upgraded whole or not at all, and only once")
    func upgradesInstalledSearch() throws {
        let library = try Library()
        try library.store.renamePerson(personID: library.person("Quillon"), to: "Vespera")
        try Self.installEarlierSearch(in: library.url)
        // Every document but the renamed meeting's, with its rowid.
        let untouched = """
            SELECT group_concat(rowid || identity || title || text, '~') FROM global_search_documents
            WHERE identity<>'meeting:\(library.named)'
            """
        let renamed = "SELECT text FROM global_search_documents WHERE identity='meeting:\(library.named)'"
        let before = try Self.text(untouched, in: library.url)
        let oldText = try Self.text(renamed, in: library.url)

        // What stands on disk just before the commit is what a killed process leaves behind.
        let killed = library.folder.appendingPathComponent("killed")
        try FileManager.default.createDirectory(at: killed, withIntermediateDirectories: true)
        let copy = killed.appendingPathComponent("transcriber.db")
        let folderName = library.folder.lastPathComponent
        GlobalSearchIndex.installWillCommit = { path in
            guard path.contains(folderName), !path.contains("/killed/") else { return }
            for suffix in ["", "-wal"] {
                try? FileManager.default.copyItem(atPath: path + suffix, toPath: copy.path + suffix)
            }
        }
        defer { GlobalSearchIndex.installWillCommit = nil }
        #expect(try Self.found("Vespera", in: library.url) == [String(library.named)])
        #expect(try Self.found("Quillon", in: library.url).isEmpty)
        #expect(try Self.found("crane", in: library.url).sorted() == [String(library.named), String(library.other)].sorted())
        // No other meeting's document was written again.
        #expect(try Self.text(untouched, in: library.url) == before)

        let namesPeople = "SELECT instr(sql,'meeting_people')>0 FROM sqlite_master WHERE name='global_search_meeting_v2'"
        #expect(try Self.text(namesPeople, in: copy) == "0")
        #expect(try Self.text(renamed, in: copy) == oldText)
        #expect(try Self.text(untouched, in: copy) == before)
        #expect(try Self.found("Vespera", in: copy) == [String(library.named)])
        #expect(try Self.text(namesPeople, in: copy) == "1")

        var db: OpaquePointer?
        var version: OpaquePointer?
        defer { sqlite3_finalize(version); sqlite3_close(db) }
        #expect(sqlite3_open(library.url.path, &db) == SQLITE_OK)
        func dataVersion() -> Int32 {
            sqlite3_finalize(version)
            version = nil
            sqlite3_prepare_v2(db, "PRAGMA data_version", -1, &version, nil)
            sqlite3_step(version)
            return sqlite3_column_int(version, 0)
        }
        let settled = dataVersion()
        #expect(try Self.found("Vespera", in: library.url) == [String(library.named)])
        #expect(dataVersion() == settled)
    }
}
