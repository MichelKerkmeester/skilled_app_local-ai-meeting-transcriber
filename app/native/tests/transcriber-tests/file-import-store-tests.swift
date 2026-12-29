// ───────────────────────────────────────────────────────────────
// MODULE: File Import Store Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import SQLite3
import Testing
@testable import TranscriberCore
@testable import TranscriberApp

@Suite("File import store")
struct FileImportStoreTests {
    private let utc = TimeZone(secondsFromGMT: 0)!

    private func temporaryDirectory() throws -> URL {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("transcriber-file-import-store-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    private func withStore(_ body: (DictationStore) throws -> Void) throws {
        let directory = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = DictationStore(databaseURL: directory.appendingPathComponent("test.db"))
        try store.migrateIfNeeded()
        try body(store)
    }

    private func preview(
        name: String = "2026-12-28 Planning.md",
        content: String = "---\ntitle: Planning\npeople: [Ada Synthetic, Bo Sample]\n---\n\n# Notes\n\n- Keep this\n\n## Raw Transcript\n\n[00:00:05] You: Hello",
        library: FileImportLibrarySnapshot = .empty
    ) throws -> FileImportPreview {
        let directory = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appendingPathComponent(name)
        try Data(content.utf8).write(to: url)
        return try FileImportReader.read(urls: [url], library: library, timeZone: utc)
    }

    private func sqlCount(_ store: DictationStore, _ sql: String) -> Int {
        var db: OpaquePointer?
        guard sqlite3_open(store.resolvedDatabaseURL.path, &db) == SQLITE_OK else { return -1 }
        defer { sqlite3_close(db) }
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK else { return -1 }
        defer { sqlite3_finalize(statement) }
        return sqlite3_step(statement) == SQLITE_ROW ? Int(sqlite3_column_int(statement, 0)) : -1
    }

    @Test("Accepted items land in Imported with source file_import, notes, transcript and provenance")
    func importsOneMeeting() throws {
        let itemPreview = try preview()
        let item = try #require(itemPreview.items.first)
        #expect(item.isReadyToImport)
        try withStore { store in
            let report = try store.importFiles(itemPreview.items)
            #expect(report.imported == 1)
            #expect(report.skipped == 0)
            #expect(report.folderName == "Imported")
            #expect(report.meetingIDs.count == 1)
            let folders = try store.listFolders()
            let folder = try #require(folders.first { $0.name == "Imported" })
            #expect(folder.parentID == nil)
            let meeting = try #require(try store.meeting(id: report.meetingIDs[0]))
            #expect(meeting.source == .fileImport)
            #expect(meeting.folderID == folder.id)
            #expect(meeting.title == "Planning")
            #expect(meeting.formattedNotes.contains("Keep this"))
            #expect(meeting.rawTranscript.contains("[00:00:05] You: Hello"))
            #expect(meeting.manualNotes.isEmpty)
            #expect(meeting.savedRecordingPath == nil)
            #expect(meeting.status == .completed)
            #expect(meeting.durationSeconds == 0)
            let date = try #require(MeetingBrowserLogic.parseDate(meeting.startTime))
            var calendar = Calendar(identifier: .gregorian)
            calendar.timeZone = utc
            let parts = calendar.dateComponents([.year, .month, .day, .hour], from: date)
            #expect(parts.year == 2026)
            #expect(parts.month == 12)
            #expect(parts.day == 28)
            #expect(parts.hour == 12)
            let participants = try store.listMeetingParticipants(meetingID: meeting.id).map(\.displayName)
            #expect(participants == ["Ada Synthetic", "Bo Sample"])
            #expect(sqlCount(store, "SELECT count(*) FROM meeting_imports WHERE provider = 'file' AND document_id = '\(item.identity)' AND workspace_name = '2026-12-28 Planning.md'") == 1)
            let snapshot = try store.fileImportLibrarySnapshot()
            #expect(snapshot.importedIdentities.contains(item.identity))
            #expect(snapshot.identitiesByFileName["2026-12-28 Planning.md"]?.contains(item.identity) == true)
        }
    }

    @Test("The Imported folder is made only for a new meeting and existing top folders are reused")
    func folderCreation() throws {
        try withStore { store in
            let emptyPreview = FileImportPreview(items: [])
            let emptyReport = try store.importFiles(emptyPreview.items)
            #expect(emptyReport.imported == 0)
            #expect(try store.listFolders().isEmpty)

            var noDatePreview = try preview(name: "notes.md", content: "Body with no date")
            #expect(try store.importFiles(noDatePreview.items).imported == 0)
            #expect(try store.listFolders().isEmpty)
            noDatePreview.items[0].isIncluded = false
            #expect(try store.importFiles(noDatePreview.items).imported == 0)

            let existing = try store.createFolder(name: "Imported")
            _ = try store.createFolder(name: "Imported", parentID: existing)
            let itemPreview = try preview()
            let report = try store.importFiles(itemPreview.items)
            #expect(report.imported == 1)
            let folders = try store.listFolders()
            #expect(folders.filter { $0.name == "Imported" && $0.parentID == nil }.count == 1)
            #expect(try store.meeting(id: report.meetingIDs[0])?.folderID == existing)
        }
    }

    @Test("The same content is skipped and reported; same name with other text is a new meeting with a warning")
    func duplicateAndSameName() throws {
        try withStore { store in
            let first = try preview()
            let firstReport = try store.importFiles(first.items)
            #expect(firstReport.imported == 1)
            let firstID = try #require(firstReport.meetingIDs.first)
            let original = try #require(try store.meeting(id: firstID))

            let snapshot = try store.fileImportLibrarySnapshot()
            let again = try preview(library: snapshot)
            let duplicate = try #require(again.items.first)
            #expect(duplicate.alreadyImported)
            #expect(!duplicate.isReadyToImport)
            #expect(duplicate.warnings.contains { $0.code == .duplicate })
            let secondReport = try store.importFiles(again.items)
            #expect(secondReport.imported == 0)
            #expect(secondReport.skipped == 1)
            #expect(try store.recentMeetings(limit: 10).count == 1)

            let changed = try preview(name: "2026-12-28 Planning.md", content: "---\ntitle: Planning changed\ndate: 2026-12-28\n---\n\nDifferent text", library: snapshot)
            let changedItem = try #require(changed.items.first)
            #expect(!changedItem.alreadyImported)
            #expect(changedItem.sameNameOtherContent)
            #expect(changedItem.isReadyToImport)
            #expect(changedItem.warnings.contains { $0.code == .sameNameOtherContent })
            let thirdReport = try store.importFiles(changed.items)
            #expect(thirdReport.imported == 1)
            #expect(try store.recentMeetings(limit: 10).count == 2)
            let unchanged = try #require(try store.meeting(id: firstID))
            #expect(unchanged.title == original.title)
            #expect(unchanged.formattedNotes == original.formattedNotes)
        }
    }

    @Test("A deleted import stays deleted and sync keeps the source")
    func deletedImportStaysDeleted() throws {
        let itemPreview = try preview()
        try withStore { source in
            let report = try source.importFiles(itemPreview.items)
            let meetingID = try #require(report.meetingIDs.first)
            let synced = try #require(source.textRecordsNeedingSync().first)
            #expect(synced.localSource == "file_import")
            try source.deleteMeeting(id: meetingID)
            #expect(try source.importFiles(itemPreview.items).skipped == 1)
            #expect(try source.recentMeetings(limit: 10).isEmpty)
            let tombstones = try source.textRecordsNeedingSync()
            let tombstone = try #require(tombstones.first { $0.id == synced.id })
            #expect(tombstone.isDeleted)
            try withStore { destination in
                _ = try destination.upsertSyncedTextRecord(tombstone)
                #expect(try destination.importFiles(itemPreview.items).skipped == 1)
                #expect(try destination.recentMeetings(limit: 10).isEmpty)
            }
        }
        try withStore { (destination: DictationStore) throws in
            #expect(try destination.upsertSyncedTextRecord(SyncTextRecord(
                id: "meeting-file-abc", kind: .meeting, title: "Synced import",
                text: "Hello", source: "macos", localSource: "file_import",
                meetingStatus: .completed, createdAt: Date(), updatedAt: Date(),
                durationSeconds: 0, wordCount: 1
            )))
            #expect(try destination.recentMeetings(limit: 10).first?.source == .fileImport)
        }
    }

    @Test("A failed insert rolls the whole batch back")
    func rollback() throws {
        let first = try preview(name: "2026-12-28 First.md", content: "---\ntitle: First\ndate: 2026-12-28\n---\n\nOne")
        let second = try preview(name: "2026-12-28 Second.md", content: "---\ntitle: Second\ndate: 2026-12-28\n---\n\nTwo")
        let items = first.items + second.items
        let earlier = try preview(name: "2026-12-27 Earlier.md", content: "---\ntitle: Earlier\ndate: 2026-12-27\n---\n\nZero")
        try withStore { (store: DictationStore) throws in
            // An earlier import makes the table and the folder, so the counts below show what the failure left.
            #expect(try store.importFiles(earlier.items).imported == 1)
            var db: OpaquePointer?
            #expect(sqlite3_open(store.resolvedDatabaseURL.path, &db) == SQLITE_OK)
            defer { sqlite3_close(db) }
            #expect(sqlite3_exec(db, "CREATE TRIGGER fail_second BEFORE INSERT ON meetings WHEN NEW.title = 'Second' BEGIN SELECT RAISE(ABORT, 'test failure'); END", nil, nil, nil) == SQLITE_OK)
            #expect(throws: (any Error).self) { _ = try store.importFiles(items) }
            #expect(try store.recentMeetings(limit: 10).map(\.title) == ["Earlier"])
            #expect(try store.listFolders().count == 1)
            #expect(sqlCount(store, "SELECT count(*) FROM meeting_imports") == 1)
        }
    }

    @Test("A transcript only import stores no summary and keeps the transcript for a manual summary")
    func noAutoSummary() throws {
        let transcriptPreview = try preview(name: "2026-12-28 Transcript.vtt", content: "WEBVTT\n\n00:00:01.000 --> 00:00:04.000\n<v Ada>Spoken line")
        let item = try #require(transcriptPreview.items.first)
        #expect(item.isReadyToImport)
        try withStore { store in
            let report = try store.importFiles(transcriptPreview.items)
            let meeting = try #require(try store.meeting(id: report.meetingIDs[0]))
            #expect(meeting.title == "Transcript")
            #expect(meeting.formattedNotes.isEmpty)
            #expect(meeting.rawTranscript == "[00:00:01] Ada: Spoken line")
            #expect(meeting.durationSeconds == 4)
            #expect(meeting.selectedTemplateID == nil)
            #expect(meeting.manualNotes.isEmpty)
            #expect(meeting.notesState == .missing)
            #expect(!meeting.rawTranscript.isEmpty)
            #expect(MeetingDetailView.defaultDocumentMode(for: meeting) == .transcript)
            let export = MeetingExporter.buildMarkdown(meeting: meeting, content: .notes)
            #expect(export.contains("**Date:**"))
            #expect(!export.contains("Created in Granola"))
            #expect(SyncOriginDisplay.badgeLabel(forMeetingSource: .fileImport) == nil)
        }
    }

    @Test("An older reader sees an unknown source as a normal meeting without losing its text")
    func unknownSourceKeepsContent() throws {
        try withStore { (store: DictationStore) throws in
            var db: OpaquePointer?
            #expect(sqlite3_open(store.resolvedDatabaseURL.path, &db) == SQLITE_OK)
            defer { sqlite3_close(db) }
            let sql = """
            INSERT INTO meetings (title, start_time, end_time, duration_seconds, raw_transcript, formatted_notes, word_count, source)
            VALUES ('Legacy import', '2026-12-28T12:00:00Z', '2026-12-28T12:05:00Z', 300, 'Saved transcript', 'Saved notes', 3, 'future_source')
            """
            #expect(sqlite3_exec(db, sql, nil, nil, nil) == SQLITE_OK)
            let meeting = try #require(try store.recentMeetings(limit: 1).first)
            #expect(meeting.source == .meeting)
            #expect(meeting.rawTranscript == "Saved transcript")
            #expect(meeting.formattedNotes == "Saved notes")
            #expect(meeting.title == "Legacy import")
        }
    }
}

// A file that was imported once must stay known by every way it can come back.
extension FileImportStoreTests {
    private func previewFiles(
        _ files: [String: String], store: DictationStore
    ) throws -> FileImportPreview {
        let directory = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        for (name, content) in files {
            try Data(content.utf8).write(to: directory.appendingPathComponent(name))
        }
        return try FileImportReader.read(
            urls: [directory], library: try store.fileImportLibrarySnapshot(), timeZone: utc)
    }

    private func execute(_ store: DictationStore, _ sql: String) throws {
        var db: OpaquePointer?
        #expect(sqlite3_open(store.resolvedDatabaseURL.path, &db) == SQLITE_OK)
        defer { sqlite3_close(db) }
        #expect(sqlite3_exec(db, sql, nil, nil, nil) == SQLITE_OK, "\(sql)")
    }

    private var pairFiles: [String: String] {
        ["2026-12-28 call.md": "# Call\n\nNotes",
         "2026-12-28 call.vtt": "WEBVTT\n\n00:00:01.000 --> 00:00:02.000\n<v Ada>Hi"]
    }

    @Test("A file of an imported pair is known when it comes alone")
    func pairRemembersItsFiles() throws {
        try withStore { store in
            #expect(try store.importFiles(try previewFiles(pairFiles, store: store).items).imported == 1)
            for (name, content) in pairFiles {
                let alone = try previewFiles([name: content], store: store)
                #expect(alone.items.first?.alreadyImported == true, "\(name)")
                #expect(try store.importFiles(alone.items).imported == 0)
            }
            #expect(try store.recentMeetings(limit: 10).count == 1)
        }
    }

    @Test("A pair with one file already imported brings only the other")
    func pairAfterOneFile() throws {
        for first in pairFiles.keys.sorted() {
            try withStore { store in
                let one = [first: pairFiles[first]!]
                #expect(try store.importFiles(try previewFiles(one, store: store).items).imported == 1)
                let pair = try previewFiles(pairFiles, store: store)
                #expect(pair.items.count == 2)
                #expect(pair.readyCount == 1)
                #expect(try store.importFiles(pair.items).imported == 1)
                #expect(try previewFiles(pairFiles, store: store).readyCount == 0)
            }
        }
    }

    @Test("A deleted import stays skipped after its records are purged")
    func deletedImportSurvivesThePurge() throws {
        try withStore { store in
            let report = try store.importFiles(try previewFiles(pairFiles, store: store).items)
            try store.deleteMeeting(id: try #require(report.meetingIDs.first))
            try execute(store, "UPDATE meetings SET sync_dirty = 0")
            let purged = try store.purgeSoftDeletedTextRecords(
                olderThan: 0, now: Date().addingTimeInterval(60))
            #expect(purged.meetings == 1)
            #expect(sqlCount(store, "SELECT count(*) FROM meeting_imports") == 0)
            let again = try previewFiles(pairFiles, store: store)
            #expect(again.readyCount == 0)
            #expect(try store.importFiles(again.items).imported == 0)
            for (name, content) in pairFiles {
                #expect(try previewFiles([name: content], store: store).readyCount == 0)
            }
        }
    }

    // The rows an earlier build wrote: the bare content hash, one row for the whole item.
    @Test("Meetings stored under the bare content hash are still known, also once purged")
    func bareHashStaysKnown() throws {
        let name = "2026-12-28 Old.md"
        let content = "Old body"
        let hash = FileImport.sha256Hex(content)
        try withStore { store in
            _ = try store.importFiles(try previewFiles(pairFiles, store: store).items)
            try execute(store, """
                INSERT INTO meetings (title, start_time, raw_transcript, formatted_notes, source,
                    cloud_record_name, sync_dirty)
                VALUES ('Old', '2026-12-28T12:00:00Z', '', 'Old body', 'file_import',
                    'meeting-file-\(hash)', 0);
                INSERT INTO meeting_imports VALUES
                    (last_insert_rowid(), 'file', '\(hash)', '\(name)', '', 0)
                """)
            #expect(try previewFiles([name: content], store: store).readyCount == 0)
            #expect(try previewFiles(["2026-12-29 Old.md": content], store: store).readyCount == 1)
            try execute(store, "UPDATE meetings SET deleted_at = 1 WHERE title = 'Old'")
            _ = try store.purgeSoftDeletedTextRecords(olderThan: 0)
            #expect(try previewFiles([name: content], store: store).readyCount == 0)
        }
    }
}
