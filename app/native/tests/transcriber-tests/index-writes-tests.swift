// ───────────────────────────────────────────────────────────────
// MODULE: Index Writes Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import SQLite3
import Testing
@testable import TranscriberCore

/// The search index rewrites a meeting's document only when a column it reads changes, and once.
/// A move, a status or a saved path leaves it alone. An older library upgrades in place with the
/// same documents, a second open writes nothing, and a process killed in the middle of a write or
/// of the upgrade leaves the library and its index as they were. Every library here is invented.
@Suite("Index writes", .serialized)
struct IndexWritesTests {
    private static let trigger = "global_search_meeting_v2_meetings_UPDATE"
    private static let indexed: Set<String> = ["id", "start_time", "title", "raw_transcript", "manual_notes",
                                               "formatted_notes", "deleted_at"]

    /// The meetings UPDATE trigger as libraries indexed before this change carry it: it fires on
    /// every column and rewrites the document twice, once for OLD and once for NEW.
    private static let olderTrigger = """
        CREATE TRIGGER \(trigger) AFTER UPDATE ON meetings BEGIN
            DELETE FROM global_search_documents WHERE identity='meeting:' || OLD.id;
            INSERT INTO global_search_documents(identity,kind,source_id,timestamp,title,text,app_name,bundle_id)
                SELECT * FROM global_search_meeting_v2 WHERE identity='meeting:' || OLD.id;
            DELETE FROM global_search_documents WHERE identity='meeting:' || NEW.id;
            INSERT INTO global_search_documents(identity,kind,source_id,timestamp,title,text,app_name,bundle_id)
                SELECT * FROM global_search_meeting_v2 WHERE identity='meeting:' || NEW.id;
        END
        """

    private final class Library {
        let root: URL
        let url: URL
        var db: OpaquePointer?
        var long: Int64 = 0
        var short: Int64 = 0

        init(_ name: String) throws {
            root = FileManager.default.temporaryDirectory.appendingPathComponent("\(name)-\(UUID())")
            try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
            url = root.appendingPathComponent("transcriber.db")
            let store = DictationStore(databaseURL: url)
            try store.migrateIfNeeded()
            let transcript = String(repeating: "An invented orchid sentence about the harbour budget. ", count: 2_600)
            long = try store.insertMeeting(title: "Invented long review", calendarEventID: nil,
                startTime: Date(timeIntervalSince1970: 1_750_000_000), endTime: Date(timeIntervalSince1970: 1_750_003_600),
                rawTranscript: transcript, formattedNotes: "", micAudioPath: nil, systemAudioPath: nil)
            short = try store.insertMeeting(title: "Invented short call", calendarEventID: nil,
                startTime: Date(timeIntervalSince1970: 1_750_100_000), endTime: Date(timeIntervalSince1970: 1_750_100_600),
                rawTranscript: "A short invented call about tulips", formattedNotes: "", micAudioPath: nil, systemAudioPath: nil)
            guard sqlite3_open(url.path, &db) == SQLITE_OK else { throw CocoaError(.fileReadUnknown) }
            sqlite3_busy_timeout(db, 5_000)
        }

        func close() {
            sqlite3_close(db)
            try? FileManager.default.removeItem(at: root)
        }

        func exec(_ sql: String, sourceLocation: SourceLocation = #_sourceLocation) {
            let status = sqlite3_exec(db, sql, nil, nil, nil)
            #expect(status == SQLITE_OK, "\(sql): \(String(cString: sqlite3_errmsg(db)))", sourceLocation: sourceLocation)
        }

        func strings(_ sql: String) -> [String] {
            var statement: OpaquePointer?
            guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK else { return ["prepare failed: \(sql)"] }
            defer { sqlite3_finalize(statement) }
            var rows: [String] = []
            while sqlite3_step(statement) == SQLITE_ROW {
                rows.append((0..<sqlite3_column_count(statement)).map { column in
                    sqlite3_column_text(statement, column).map { String(cString: $0) } ?? "NULL"
                }.joined(separator: "|"))
            }
            return rows
        }

        func int(_ sql: String) -> Int64 { Int64(strings(sql).first ?? "") ?? -1 }

        /// Document inserts made through this connection. A rowid can be reused after a delete,
        /// so a temporary trigger counts each insert instead.
        var lastDocument: Int64 {
            exec("CREATE TEMP TABLE IF NOT EXISTS document_writes(n INTEGER); INSERT INTO document_writes SELECT 0 WHERE NOT EXISTS (SELECT 1 FROM document_writes)")
            exec("CREATE TEMP TRIGGER IF NOT EXISTS count_document_writes AFTER INSERT ON main.global_search_documents BEGIN UPDATE document_writes SET n=n+1; END")
            return int("SELECT n FROM document_writes")
        }

        /// Every meeting document, with its rowid, as the index holds it.
        var documents: [String] {
            strings("SELECT rowid,identity,timestamp,title,text FROM global_search_documents WHERE identity GLOB 'meeting:*' ORDER BY identity")
        }

        /// True when the meeting documents are exactly the projection of the meetings and the
        /// full-text table agrees with the documents.
        var indexIsRight: Bool {
            let missing = int("""
                SELECT count(*) FROM (SELECT * FROM global_search_meeting_v2 EXCEPT
                    SELECT identity,kind,source_id,timestamp,title,text,app_name,bundle_id FROM global_search_documents)
                """)
            let extra = int("""
                SELECT count(*) FROM (SELECT identity,kind,source_id,timestamp,title,text,app_name,bundle_id
                    FROM global_search_documents WHERE identity GLOB 'meeting:*' EXCEPT SELECT * FROM global_search_meeting_v2)
                """)
            let fts = sqlite3_exec(db, "INSERT INTO global_search_fts(global_search_fts,rank) VALUES('integrity-check',1)", nil, nil, nil)
            return missing == 0 && extra == 0 && fts == SQLITE_OK
        }

        func found(_ text: String) throws -> [String] {
            let index = try GlobalSearchIndex(databaseURL: url, readOnly: true)
            return try index.search(GlobalSearchQuery(text: text, kinds: [.meeting], limit: 50)).map(\.id)
        }

        var triggerSQL: String {
            strings("SELECT sql FROM sqlite_master WHERE type='trigger' AND name='\(IndexWritesTests.trigger)'").first ?? ""
        }

        func columns() -> [String] { strings("SELECT name FROM pragma_table_info('meetings')") }

        /// A value of the column's own kind that differs from the one stored.
        func change(_ column: String, of id: Int64) {
            let type = strings("SELECT type FROM pragma_table_info('meetings') WHERE name='\(column)'").first ?? ""
            let value = type.contains("INT") || type.contains("REAL") ? "coalesce(\(column),0)+1"
                : type.contains("BLOB") ? "x'01'" : "coalesce(\(column),'') || 'x'"
            exec("UPDATE meetings SET \(column)=\(value) WHERE id=\(id)")
        }
    }

    @Test("A change of a column the document does not read rewrites nothing")
    func metadata() throws {
        let library = try Library("index-writes-metadata")
        defer { library.close() }
        _ = try GlobalSearchIndex(databaseURL: library.url)
        let others = library.columns().filter { !Self.indexed.contains($0) }
        #expect(others.contains("folder_id") && others.contains("meeting_status") && others.contains("keep_audio"))
        var rewrites: [String: Int64] = [:]
        for column in others where column != "follow_up_to_id" {
            let before = library.lastDocument
            library.change(column, of: library.long)
            rewrites[column] = library.lastDocument - before
        }
        // A folder move of 20 meetings at once, as unfiling a deleted folder does.
        library.exec("INSERT INTO meeting_folders(name) VALUES('Invented folder')")
        let before = library.lastDocument
        library.exec("UPDATE meetings SET folder_id=(SELECT max(id) FROM meeting_folders)")
        library.exec("UPDATE meetings SET folder_id=NULL")
        rewrites["folder of every meeting"] = library.lastDocument - before
        #expect(rewrites.values.allSatisfy { $0 == 0 }, "documents rewritten: \(rewrites.filter { $0.value != 0 })")
        #expect(library.indexIsRight)
    }

    @Test("A change of a column the document reads rewrites it once, and search follows")
    func text() throws {
        let library = try Library("index-writes-text")
        defer { library.close() }
        _ = try GlobalSearchIndex(databaseURL: library.url)
        var rewrites: [String: Int64] = [:]
        for column in ["title", "raw_transcript", "manual_notes", "formatted_notes", "start_time"] {
            let before = library.lastDocument
            library.change(column, of: library.long)
            rewrites[column] = library.lastDocument - before
            #expect(library.indexIsRight, "after \(column)")
        }
        #expect(rewrites.values.allSatisfy { $0 == 1 }, "rewrites per change: \(rewrites)")
        library.exec("UPDATE meetings SET manual_notes='invented saffron' WHERE id=\(library.short)")
        #expect(try library.found("saffron") == ["meeting:\(library.short)"])
        library.exec("UPDATE meetings SET deleted_at=1 WHERE id=\(library.short)")
        #expect(try library.found("saffron").isEmpty)
        library.exec("UPDATE meetings SET deleted_at=NULL WHERE id=\(library.short)")
        #expect(try library.found("saffron") == ["meeting:\(library.short)"])
        library.exec("UPDATE meetings SET id=9001 WHERE id=\(library.short)")
        #expect(try library.found("saffron") == ["meeting:9001"])
        #expect(library.indexIsRight)
    }

    @Test("An older library upgrades in place with the same documents, and a second open writes nothing")
    func olderLibrary() throws {
        let library = try Library("index-writes-older")
        defer { library.close() }
        _ = try GlobalSearchIndex(databaseURL: library.url)
        library.exec("DROP TRIGGER \(Self.trigger)")
        library.exec(Self.olderTrigger)
        // The older trigger rewrites a meeting's document twice for a folder move.
        let beforeOlderMove = library.lastDocument
        library.change("folder_id", of: library.long)
        #expect(library.lastDocument - beforeOlderMove == 2)
        let documents = library.documents
        let orchid = try library.found("orchid")
        let tulips = try library.found("tulips")
        #expect(!orchid.isEmpty && !tulips.isEmpty)

        _ = try GlobalSearchIndex(databaseURL: library.url)
        #expect(library.triggerSQL.contains("AFTER UPDATE OF id, start_time"), "not upgraded: \(library.triggerSQL)")
        #expect(library.documents == documents, "the upgrade rewrote documents")
        let beforeMove = library.lastDocument
        library.change("folder_id", of: library.long)
        #expect(library.lastDocument == beforeMove, "a folder move still rewrites after the upgrade")
        #expect(try library.found("orchid") == orchid)
        #expect(try library.found("tulips") == tulips)
        #expect(library.indexIsRight)

        // A second open of the upgraded library commits nothing that another connection could see.
        let version = library.int("PRAGMA data_version")
        let changes = sqlite3_total_changes(library.db)
        _ = try GlobalSearchIndex(databaseURL: library.url)
        _ = try GlobalSearchIndex(databaseURL: library.url, readOnly: true)
        #expect(library.int("PRAGMA data_version") == version, "an open wrote to the library")
        #expect(sqlite3_total_changes(library.db) == changes)
    }

    @Test("A process killed in a meeting write or in the upgrade leaves the library and its index right")
    func killed() async throws {
        let library = try Library("index-writes-killed")
        defer { library.close() }
        _ = try GlobalSearchIndex(databaseURL: library.url)
        library.exec("DROP TRIGGER \(Self.trigger)")
        library.exec(Self.olderTrigger)
        let documents = library.documents
        let titles = library.strings("SELECT id,title,manual_notes FROM meetings ORDER BY id")

        // Killed holding a meeting write and a half done upgrade in one transaction.
        try await Self.killMidway(library.url, """
            BEGIN IMMEDIATE;
            UPDATE meetings SET title='Invented crash title', manual_notes='invented crash notes' WHERE id=\(library.long);
            DROP TRIGGER \(Self.trigger);
            """)
        #expect(library.strings("SELECT id,title,manual_notes FROM meetings ORDER BY id") == titles)
        #expect(library.documents == documents)
        #expect(library.triggerSQL.contains("AFTER UPDATE ON meetings"), "the older trigger is gone")
        #expect(library.indexIsRight)

        // After the kill the upgrade still runs once, and the index stays right on the next write.
        _ = try GlobalSearchIndex(databaseURL: library.url)
        #expect(library.triggerSQL.contains("AFTER UPDATE OF id, start_time"))
        library.exec("UPDATE meetings SET manual_notes='invented saffron' WHERE id=\(library.long)")
        #expect(try library.found("saffron") == ["meeting:\(library.long)"])
        #expect(library.indexIsRight)
    }

    /// Runs the statements in a separate `sqlite3` process, waits until it has run them inside
    /// its open transaction, and kills it there.
    private static func killMidway(_ url: URL, _ statements: String) async throws {
        let marker = url.deletingLastPathComponent().appendingPathComponent("midway-\(UUID())")
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/sqlite3")
        process.arguments = [url.path]
        let input = Pipe()
        process.standardInput = input
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice
        try process.run()
        // The marker appears only after every statement before it has run.
        input.fileHandleForWriting.write(Data((".timeout 5000\n" + statements + "\n.shell touch '\(marker.path)'\n").utf8))
        let deadline = Date().addingTimeInterval(20)
        while !FileManager.default.fileExists(atPath: marker.path) && Date() < deadline && process.isRunning {
            try await Task.sleep(for: .milliseconds(20))
        }
        let reached = FileManager.default.fileExists(atPath: marker.path)
        kill(process.processIdentifier, SIGKILL)
        process.waitUntilExit()
        try #require(reached, "the sqlite3 process did not reach the middle")
        #expect(process.terminationReason == .uncaughtSignal)
    }
}
