// ───────────────────────────────────────────────────────────────
// MODULE: Legacy Data Preservation Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import SQLite3
import Testing
@testable import TranscriberApp
@testable import TranscriberCore

@Suite("Legacy data preservation", .serialized)
struct LegacyDataPreservationTests {
    private func temporaryDirectory() throws -> URL {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("legacy-preservation-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory
    }

    private func countRows(in databaseURL: URL, table: String) throws -> Int {
        var db: OpaquePointer?
        defer { sqlite3_close(db) }
        guard sqlite3_open(databaseURL.path, &db) == SQLITE_OK else {
            throw NSError(domain: "LegacyDataPreservationTests", code: 1,
                          userInfo: [NSLocalizedDescriptionKey: "could not open the test library"])
        }
        var statement: OpaquePointer?
        defer { sqlite3_finalize(statement) }
        guard sqlite3_prepare_v2(db, "SELECT COUNT(*) FROM \"\(table)\"", -1, &statement, nil) == SQLITE_OK,
              sqlite3_step(statement) == SQLITE_ROW else {
            throw NSError(domain: "LegacyDataPreservationTests", code: 2,
                          userInfo: [NSLocalizedDescriptionKey: "could not count \(table)"])
        }
        return Int(sqlite3_column_int(statement, 0))
    }

    private func tableNames(in databaseURL: URL) throws -> [String] {
        var db: OpaquePointer?
        defer { sqlite3_close(db) }
        guard sqlite3_open(databaseURL.path, &db) == SQLITE_OK else {
            throw NSError(domain: "LegacyDataPreservationTests", code: 3,
                          userInfo: [NSLocalizedDescriptionKey: "could not open the test library"])
        }
        var statement: OpaquePointer?
        defer { sqlite3_finalize(statement) }
        guard sqlite3_prepare_v2(db,
            "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY name",
            -1, &statement, nil) == SQLITE_OK else {
            throw NSError(domain: "LegacyDataPreservationTests", code: 4,
                          userInfo: [NSLocalizedDescriptionKey: "could not list tables"])
        }
        var names: [String] = []
        while sqlite3_step(statement) == SQLITE_ROW {
            names.append(String(cString: sqlite3_column_text(statement, 0)))
        }
        return names
    }

    private func execute(_ sql: String, in databaseURL: URL) throws {
        var db: OpaquePointer?
        defer { sqlite3_close(db) }
        guard sqlite3_open(databaseURL.path, &db) == SQLITE_OK,
              sqlite3_exec(db, sql, nil, nil, nil) == SQLITE_OK else {
            throw NSError(domain: "LegacyDataPreservationTests", code: 5,
                          userInfo: [NSLocalizedDescriptionKey: "test SQL failed"])
        }
    }

    @Test("an existing library opens again with every row and unknown tables whole")
    func oldLibraryKeepsEveryRow() throws {
        let directory = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let databaseURL = directory.appendingPathComponent("transcriber.db")
        let store = DictationStore(databaseURL: databaseURL)
        try store.migrateIfNeeded()
        let now = Date()
        let dictationID = try store.insertDictation(
            text: "synthetic dictation words", durationSeconds: 2, startedAt: now, endedAt: now)
        _ = try store.createLiveMeeting(title: "Synthetic meeting", calendarEventID: nil, startTime: now)
        // A table this version does not know stands for saved data from an older one.
        try execute("""
            CREATE TABLE legacy_unknown_table(id INTEGER PRIMARY KEY, body TEXT);
            INSERT INTO legacy_unknown_table VALUES(1, 'first'), (2, 'second'), (3, 'third');
            """, in: databaseURL)

        let meetingsBefore = try countRows(in: databaseURL, table: "meetings")
        let dictationsBefore = try countRows(in: databaseURL, table: "dictations")
        let unknownBefore = try countRows(in: databaseURL, table: "legacy_unknown_table")
        #expect(meetingsBefore == 1)
        #expect(dictationsBefore == 1)
        #expect(unknownBefore == 3)

        let reopened = DictationStore(databaseURL: databaseURL)
        try reopened.migrateIfNeeded()
        #expect(try countRows(in: databaseURL, table: "meetings") == meetingsBefore)
        #expect(try countRows(in: databaseURL, table: "dictations") == dictationsBefore)
        #expect(try countRows(in: databaseURL, table: "legacy_unknown_table") == unknownBefore)
        #expect(try reopened.dictation(id: dictationID)?.rawText == "synthetic dictation words")
        #expect(try reopened.timelineEntries(limit: 10, searchText: "synthetic").count == 2)
    }

    @Test("a whole backup restores with equal row counts and unknown tables")
    func backupRestoresWhole() throws {
        let directory = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let databaseURL = directory.appendingPathComponent("transcriber.db")
        let store = DictationStore(databaseURL: databaseURL)
        try store.migrateIfNeeded()
        let now = Date()
        _ = try store.insertDictation(
            text: "backup synthetic words", durationSeconds: 1, startedAt: now, endedAt: now)
        try execute("""
            CREATE TABLE legacy_unknown_table(id INTEGER PRIMARY KEY, body TEXT);
            INSERT INTO legacy_unknown_table VALUES(1, 'kept');
            """, in: databaseURL)

        let backupURL = directory.appendingPathComponent("backup.db")
        var db: OpaquePointer?
        defer { sqlite3_close(db) }
        guard sqlite3_open(databaseURL.path, &db) == SQLITE_OK,
              sqlite3_exec(db, "VACUUM INTO '\(backupURL.path)'", nil, nil, nil) == SQLITE_OK else {
            Issue.record("the backup copy could not be made")
            return
        }
        sqlite3_close(db); db = nil

        let restored = DictationStore(databaseURL: backupURL)
        try restored.migrateIfNeeded()
        #expect(try countRows(in: backupURL, table: "dictations") == 1)
        #expect(try countRows(in: backupURL, table: "legacy_unknown_table") == 1)
        #expect(try restored.timelineEntries(limit: 10, searchText: "backup").count == 1)
    }

    @Test("a new library opens and holds no retired feature tables")
    func newLibraryHasNoRetiredTables() throws {
        let directory = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let databaseURL = directory.appendingPathComponent("transcriber.db")
        let store = DictationStore(databaseURL: databaseURL)
        try store.migrateIfNeeded()
        let names = try tableNames(in: databaseURL)
        #expect(names.contains("meetings"))
        #expect(names.contains("dictations"))
        // Retired feature table names share these prefixes; none may be created again.
        #expect(names.allSatisfy { !$0.lowercased().hasPrefix("qui") && !$0.lowercased().hasPrefix("coty") })
    }

    @Test("an older config loads and saving keeps every known key")
    func oldConfigLoadsAndSavesKnownKeys() throws {
        let directory = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let support = directory.appendingPathComponent("support", isDirectory: true)
        try FileManager.default.createDirectory(at: support, withIntermediateDirectories: true)
        // Keys this version does not know stand beside known ones, as an older
        // version's settings file carries them.
        try Data(#"{"sound_enabled":false,"future_unknown_key":{"nested":1},"another_unknown":[1,2]}"#.utf8)
            .write(to: support.appendingPathComponent("config.json"))
        let store = ConfigStore(supportDirectory: support,
                                vault: TestCredentialVault.forDirectory(support))
        var config = store.load()
        #expect(config.soundEnabled == false)
        config.soundEnabled = true
        #expect(store.save(config))
        let reloaded = store.load()
        #expect(reloaded.soundEnabled == true)
    }
}
