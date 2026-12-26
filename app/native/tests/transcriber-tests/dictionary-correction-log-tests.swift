// ───────────────────────────────────────────────────────────────
// MODULE: Dictionary Correction Log Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The record of corrections over a store of its own: its migration, what it records, what takes
// rows away and the sentences it leads back to. Every meeting and word is invented.
import Foundation
import SQLite3
import Testing
@testable import TranscriberCore

@Suite("Dictionary correction log", .serialized)
struct DictionaryCorrectionLogTests {
    private let halfWeek = CustomWord(word: "half week", replacement: "Halvik")
    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    private func makeStore() throws -> (DictationStore, URL) {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("corrections-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let store = DictationStore(databaseURL: folder.appendingPathComponent("transcriber.db"))
        try store.migrateIfNeeded()
        return (store, folder)
    }

    private func meeting(_ store: DictationStore, _ transcript: String, title: String = "Launch standup",
                         at date: Date? = nil) throws -> Int64 {
        try store.insertMeeting(title: title, calendarEventID: nil, startTime: date ?? start,
                                endTime: (date ?? start).addingTimeInterval(60), rawTranscript: transcript,
                                formattedNotes: "", micAudioPath: nil, systemAudioPath: nil)
    }

    private func apply(_ text: String) -> MeetingTranscriptDictionary.Report {
        MeetingTranscriptDictionary.applyReporting(to: text, customWords: [halfWeek])
    }

    private func count(_ store: DictationStore) throws -> Int {
        try store.dictionaryCorrectionSummary().tallies[halfWeek.id]?.count ?? 0
    }

    @Test("a match records its word and heard form, and one that changes nothing records nothing")
    func fromReport() {
        let report = apply("[10:00:01] Jordan: We ship the half week page.\n[10:00:02] Sam: Fine.")
        let found = DictionaryCorrection.from(report)
        #expect(found.map(\.wordID) == [halfWeek.id])
        #expect(found.first?.heard == "half week")
        #expect(found.first?.written == "Halvik")
        #expect(found.first?.line == 1)
        #expect(found.first?.body == "We ship the Halvik page.")
        let same = MeetingTranscriptDictionary.applyReporting(
            to: "Halvik", customWords: [CustomWord(word: "Halvik", replacement: nil)])
        #expect(DictionaryCorrection.from(same).isEmpty)
    }

    @Test("an older library gains the table without losing a row, and migrating twice keeps the first day")
    func migration() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("corrections-old-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appendingPathComponent("transcriber.db")
        let store = DictationStore(databaseURL: url)
        try store.migrateIfNeeded()
        let id = try meeting(store, "[10:00:01] Jordan: Kept.")
        // The library as an older build leaves it: without the record, its triggers or its day.
        var db: OpaquePointer?
        #expect(sqlite3_open(url.path, &db) == SQLITE_OK)
        #expect(sqlite3_exec(db, """
            DROP TRIGGER dictionary_corrections_meeting_deleted;
            DROP TRIGGER dictionary_corrections_meeting_removed;
            DROP TRIGGER dictionary_corrections_dictation_deleted;
            DROP TRIGGER dictionary_corrections_dictation_removed;
            DROP TABLE dictionary_corrections;
            DELETE FROM local_migrations WHERE identifier='dictionary_corrections_v1';
            """, nil, nil, nil) == SQLITE_OK)
        sqlite3_close(db)
        #expect(try DictationStore(databaseURL: url, readOnly: true).dictionaryCorrectionSummary().since == nil)
        #expect(try store.meeting(id: id)?.rawTranscript == "[10:00:01] Jordan: Kept.")
        try store.migrateIfNeeded()
        let since = try #require(try store.dictionaryCorrectionSummary().since)
        try store.migrateIfNeeded()
        #expect(try store.dictionaryCorrectionSummary().since == since)
        #expect(try store.meeting(id: id)?.rawTranscript == "[10:00:01] Jordan: Kept.")
    }

    @Test("a second transcription of a meeting replaces its rows, and a resumed one adds to them")
    func replacing() throws {
        let (store, folder) = try makeStore()
        defer { try? FileManager.default.removeItem(at: folder) }
        let first = apply("[10:00:01] Jordan: half week one\n[10:00:02] Jordan: half week two")
        let id = try meeting(store, first.text)
        try store.recordDictionaryCorrections(DictionaryCorrection.from(first), source: .meeting, sourceID: id, transcript: first.text)
        #expect(try count(store) == 2)
        let second = apply("[10:00:01] Jordan: half week again")
        try store.recordDictionaryCorrections(DictionaryCorrection.from(second), source: .meeting, sourceID: id,
                                              transcript: second.text, replacing: true)
        #expect(try count(store) == 1)
        try store.recordDictionaryCorrections(DictionaryCorrection.from(second), source: .meeting, sourceID: id, transcript: second.text)
        #expect(try count(store) == 2)
        try store.recordDictionaryCorrections([], source: .meeting, sourceID: id, replacing: true)
        #expect(try count(store) == 0)
    }

    @Test("deleting a meeting or a dictation takes its rows, and Clear empties them")
    func deleting() throws {
        let (store, folder) = try makeStore()
        defer { try? FileManager.default.removeItem(at: folder) }
        let report = apply("half week")
        let kept = try meeting(store, report.text)
        let gone = try meeting(store, report.text)
        let dictation = try store.insertDictation(text: "Halvik", durationSeconds: 1, startedAt: start, endedAt: start)
        for (source, id) in [(DictionaryCorrectionSource.meeting, kept), (.meeting, gone), (.dictation, dictation)] {
            try store.recordDictionaryCorrections(DictionaryCorrection.from(report), source: source, sourceID: id)
        }
        #expect(try count(store) == 3)
        try store.deleteMeeting(id: gone)
        #expect(try count(store) == 2)
        try store.deleteDictation(id: dictation)
        #expect(try count(store) == 1)
        // A source that left before its text was recorded takes no row.
        try store.recordDictionaryCorrections(DictionaryCorrection.from(report), source: .meeting, sourceID: gone)
        #expect(try count(store) == 1)
        try store.clearMeetings()
        #expect(try count(store) == 0)
        let after = try store.insertDictation(text: "Halvik", durationSeconds: 1, startedAt: start, endedAt: start)
        try store.recordDictionaryCorrections(DictionaryCorrection.from(report), source: .dictation, sourceID: after)
        try store.clearDictations()
        #expect(try count(store) == 0)
    }

    @Test("private mode records nothing")
    func privateMode() throws {
        let (store, folder) = try makeStore()
        defer { try? FileManager.default.removeItem(at: folder) }
        let report = apply("half week")
        let id = try meeting(store, report.text)
        let privacy = ContentPrivacy(enabled: true)
        #expect(throws: ContentPrivacy.Failure.self) {
            try store.recordDictionaryCorrections(DictionaryCorrection.from(report), source: .meeting, sourceID: id,
                                                  session: privacy.capture())
        }
        #expect(try count(store) == 0)
    }

    @Test("the sentences come from the stored transcripts, newest meeting first, and an edited line drops out")
    func sentences() throws {
        let (store, folder) = try makeStore()
        defer { try? FileManager.default.removeItem(at: folder) }
        let older = apply("[10:00:01] Jordan: The half week team wrote the handover.")
        let newer = apply("[09:00:07] Sam: We ship the half week page on Friday.\n[09:00:09] Sam: Again half week.")
        let oldID = try meeting(store, older.text, title: "Retro", at: start)
        let newID = try meeting(store, newer.text, title: "Standup", at: start.addingTimeInterval(86_400))
        try store.recordDictionaryCorrections(DictionaryCorrection.from(older), source: .meeting, sourceID: oldID, transcript: older.text)
        try store.recordDictionaryCorrections(DictionaryCorrection.from(newer), source: .meeting, sourceID: newID, transcript: newer.text)
        let shown = try store.dictionarySentences(wordIDs: [halfWeek.id])
        #expect(shown.map(\.title) == ["Standup", "Standup", "Retro"])
        #expect(shown.first?.line?.text == "We ship the Halvik page on Friday.")
        #expect(shown.first?.line?.heardText == "We ship the half week page on Friday.")
        try store.updateMeetingTranscript(id: newID, rawTranscript: "[09:00:07] Sam: We ship the page.")
        #expect(try store.dictionarySentences(wordIDs: [halfWeek.id]).map(\.title) == ["Retro"])
        // The record itself holds no sentence.
        let records = try store.dictionaryMeetingCorrections(wordIDs: [halfWeek.id], limit: 10)
        #expect(records.allSatisfy { $0.written.hasPrefix("Halvik") && $0.heard.lowercased().hasPrefix("half week") })
    }

    @Test("a meeting without line times shows its title alone, and at most five sentences show")
    func untimedAndLimit() throws {
        let (store, folder) = try makeStore()
        defer { try? FileManager.default.removeItem(at: folder) }
        let plain = apply("We ship the half week page.")
        let id = try meeting(store, plain.text, title: "Import")
        try store.recordDictionaryCorrections(DictionaryCorrection.from(plain), source: .meeting, sourceID: id, transcript: plain.text)
        let shown = try store.dictionarySentences(wordIDs: [halfWeek.id])
        #expect(shown.map(\.title) == ["Import"])
        #expect(shown.first?.line == nil)
        let many = apply((0..<8).map { "[10:00:0\($0)] Jordan: half week \($0)" }.joined(separator: "\n"))
        let manyID = try meeting(store, many.text, at: start.addingTimeInterval(86_400))
        try store.recordDictionaryCorrections(DictionaryCorrection.from(many), source: .meeting, sourceID: manyID, transcript: many.text)
        #expect(try store.dictionarySentences(wordIDs: [halfWeek.id]).count == DictionarySentences.limit)
    }

    @Test("line times follow the saved transcript after its clock and speaker names moved")
    func movedLines() {
        let report = apply("[00:00:01] Speaker 1: half week\n[00:00:02] Speaker 2: half week")
        let saved = report.text
            .replacingOccurrences(of: "[00:00:01] Speaker 1", with: "[14:00:01] Jordan Vale")
            .replacingOccurrences(of: "[00:00:02] Speaker 2", with: "[14:00:02] Sam")
        #expect(DictationStore.lineTimes(of: DictionaryCorrection.from(report), in: saved) == [1: "14:00:01", 2: "14:00:02"])
    }
}
