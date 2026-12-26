// ───────────────────────────────────────────────────────────────
// MODULE: Dictionary Correction Log
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The local record of what the dictionary replaced in saved transcripts. A row holds the word,
// the spelling heard, the word written and the place, never a sentence, so meeting text has no
// second copy. The table is additive, stays on this Mac and no sync or export reads it.
// MARK: - 1. IMPORTS
import Foundation
import SQLite3

// MARK: - 2. TYPES
/// One replacement the matcher made, held in memory until its transcript is saved. `body` is the
/// corrected text of its line, which finds the line again after the save has moved clocks and
/// speaker names, and is never stored.
public struct DictionaryCorrection: Equatable, Sendable {
    public let wordID: UUID
    public let heard: String
    public let written: String
    public let line: Int?
    public let body: String?

    public init(wordID: UUID, heard: String, written: String, line: Int? = nil, body: String? = nil) {
        self.wordID = wordID
        self.heard = heard
        self.written = written
        self.line = line
        self.body = body
    }

    /// The changes of a transcript. A match that wrote what it heard corrected nothing.
    public static func from(_ report: MeetingTranscriptDictionary.Report) -> [DictionaryCorrection] {
        let lines = report.text.split(separator: "\n", omittingEmptySubsequences: false)
        return report.replacements.compactMap { entry in
            guard entry.replacement.changesText, lines.indices.contains(entry.line - 1) else { return nil }
            let body = MeetingTranscriptDictionary.splitSpeakerPrefix(lines[entry.line - 1]).body
            return DictionaryCorrection(wordID: entry.replacement.entryID, heard: entry.replacement.heard,
                                        written: entry.replacement.written, line: entry.line, body: String(body))
        }
    }

    /// The changes of a dictated text, which has no lines to return to.
    public static func from(_ report: CustomWordReport) -> [DictionaryCorrection] {
        report.replacements.filter(\.changesText).map {
            DictionaryCorrection(wordID: $0.entryID, heard: $0.heard, written: $0.written)
        }
    }
}

public enum DictionaryCorrectionSource: String, Sendable {
    case meeting, dictation
}

/// One stored row.
public struct DictionaryCorrectionRecord: Equatable, Sendable {
    public let wordID: UUID
    public let heard: String
    public let written: String
    public let source: DictionaryCorrectionSource
    public let sourceID: Int64
    public let lineTime: String?
    public let recordedAt: Date
}

public struct DictionaryCorrectionTally: Equatable, Sendable {
    public let count: Int
    public let lastUsed: Date

    public init(count: Int, lastUsed: Date) {
        self.count = count
        self.lastUsed = lastUsed
    }
}

/// What the Dictionary page reads at once.
public struct DictionaryCorrectionSummary: Equatable, Sendable {
    public let tallies: [UUID: DictionaryCorrectionTally]
    /// The day counting began on this Mac. Nil while the store has no record table.
    public let since: Date?

    public init(tallies: [UUID: DictionaryCorrectionTally] = [:], since: Date? = nil) {
        self.tallies = tallies
        self.since = since
    }
}

public extension Notification.Name {
    /// Posted after rows were written, so an open page reads its counts again.
    static let dictionaryCorrectionsChanged = Notification.Name("transcriber.dictionaryCorrections.changed")
}

// MARK: - 3. STORE
extension DictationStore {
    static let dictionaryCorrectionsMigration = "dictionary_corrections_v1"

    /// Triggers keep the record in step with every way a meeting or dictation leaves the
    /// library, so no delete or clear path has to remember it.
    func migrateDictionaryCorrections(db: OpaquePointer?) throws {
        try exec("""
            CREATE TABLE IF NOT EXISTS dictionary_corrections (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                word_id TEXT NOT NULL,
                heard TEXT NOT NULL,
                written TEXT NOT NULL,
                source_kind TEXT NOT NULL,
                source_id INTEGER NOT NULL,
                line_time TEXT,
                recorded_at REAL NOT NULL
            );
            CREATE INDEX IF NOT EXISTS idx_dictionary_corrections_word
                ON dictionary_corrections(word_id, recorded_at);
            CREATE INDEX IF NOT EXISTS idx_dictionary_corrections_source
                ON dictionary_corrections(source_kind, source_id);
            CREATE TRIGGER IF NOT EXISTS dictionary_corrections_meeting_deleted
            AFTER DELETE ON meetings
            BEGIN DELETE FROM dictionary_corrections WHERE source_kind='meeting' AND source_id=OLD.id; END;
            CREATE TRIGGER IF NOT EXISTS dictionary_corrections_meeting_removed
            AFTER UPDATE OF deleted_at ON meetings WHEN NEW.deleted_at IS NOT NULL
            BEGIN DELETE FROM dictionary_corrections WHERE source_kind='meeting' AND source_id=NEW.id; END;
            CREATE TRIGGER IF NOT EXISTS dictionary_corrections_dictation_deleted
            AFTER DELETE ON dictations
            BEGIN DELETE FROM dictionary_corrections WHERE source_kind='dictation' AND source_id=OLD.id; END;
            CREATE TRIGGER IF NOT EXISTS dictionary_corrections_dictation_removed
            AFTER UPDATE OF deleted_at ON dictations WHEN NEW.deleted_at IS NOT NULL
            BEGIN DELETE FROM dictionary_corrections WHERE source_kind='dictation' AND source_id=NEW.id; END;
            INSERT OR IGNORE INTO local_migrations (identifier, completed_at)
            VALUES ('\(Self.dictionaryCorrectionsMigration)', strftime('%s', 'now'));
            """, db: db)
    }

    /// Writes the corrections of one saved source in one transaction. `replacing` drops what the
    /// source held, as a transcript that was made again holds only its own corrections.
    public func recordDictionaryCorrections(
        _ corrections: [DictionaryCorrection], source: DictionaryCorrectionSource, sourceID: Int64,
        transcript: String? = nil, replacing: Bool = false, now: Date = Date(),
        session: ContentPrivacy.Session? = ContentPrivacy.session
    ) throws {
        guard replacing || !corrections.isEmpty else { return }
        try ContentPrivacy.shared.beginWrite(session)
        defer { ContentPrivacy.shared.endWrite() }
        let times = transcript.map { Self.lineTimes(of: corrections, in: $0) } ?? [:]
        let db = try openDatabase()
        defer { sqlite3_close(db) }
        try MeetingChatSQL.transaction(db: db) {
            if replacing {
                try MeetingChatSQL.execute("DELETE FROM dictionary_corrections WHERE source_kind=? AND source_id=?",
                                           [.text(source.rawValue), .integer(sourceID)], db: db)
            }
            // A source that left the library while its text was processed takes no rows.
            let table = source == .meeting ? "meetings" : "dictations"
            for correction in corrections {
                let time = correction.line.flatMap { times[$0] }
                try MeetingChatSQL.execute("""
                    INSERT INTO dictionary_corrections
                        (word_id, heard, written, source_kind, source_id, line_time, recorded_at)
                    SELECT ?, ?, ?, ?, id, ?, ? FROM \(table) WHERE id=? AND deleted_at IS NULL
                    """, [.text(correction.wordID.uuidString), .text(correction.heard), .text(correction.written),
                          .text(source.rawValue), time.map(MeetingChatSQL.Value.text) ?? .null,
                          .real(now.timeIntervalSince1970), .integer(sourceID)], db: db)
            }
        }
        NotificationCenter.default.post(name: .dictionaryCorrectionsChanged, object: nil)
    }

    /// The clock of each corrected line in the saved transcript, by the line number the matcher
    /// reported. The line is found by its text, each saved line once.
    static func lineTimes(of corrections: [DictionaryCorrection], in transcript: String) -> [Int: String] {
        var timesByBody: [String: [String]] = [:]
        for line in transcript.split(separator: "\n") {
            let (prefix, body) = MeetingTranscriptDictionary.splitSpeakerPrefix(line)
            guard let open = prefix.firstIndex(of: "["), let close = prefix.firstIndex(of: "]"), open < close else { continue }
            timesByBody[String(body), default: []].append(String(prefix[prefix.index(after: open)..<close]))
        }
        var result: [Int: String] = [:]
        var taken: [String: Int] = [:]
        for correction in corrections.sorted(by: { ($0.line ?? 0) < ($1.line ?? 0) }) {
            guard let line = correction.line, result[line] == nil, let body = correction.body,
                  let times = timesByBody[body] else { continue }
            let next = taken[body, default: 0]
            guard times.indices.contains(next) else { continue }
            result[line] = times[next]
            taken[body] = next + 1
        }
        return result
    }

    /// Counts and last use of every word in one grouped query.
    public func dictionaryCorrectionSummary() throws -> DictionaryCorrectionSummary {
        let db = try openDatabase()
        defer { sqlite3_close(db) }
        let since = try MeetingChatSQL.rows(
            "SELECT completed_at FROM local_migrations WHERE identifier=?",
            [.text(Self.dictionaryCorrectionsMigration)], db: db
        ) { Date(timeIntervalSince1970: sqlite3_column_double($0, 0)) }.first
        guard since != nil else { return DictionaryCorrectionSummary() }
        let rows = try MeetingChatSQL.rows(
            "SELECT word_id, count(*), max(recorded_at) FROM dictionary_corrections GROUP BY word_id", db: db
        ) { statement in
            (UUID(uuidString: MeetingChatSQL.text(statement, 0)),
             DictionaryCorrectionTally(count: Int(sqlite3_column_int64(statement, 1)),
                                       lastUsed: Date(timeIntervalSince1970: sqlite3_column_double(statement, 2))))
        }
        var tallies: [UUID: DictionaryCorrectionTally] = [:]
        for (id, tally) in rows {
            if let id { tallies[id] = tally }
        }
        return DictionaryCorrectionSummary(tallies: tallies, since: since)
    }

    /// The newest rows of some words that point into meetings.
    public func dictionaryMeetingCorrections(wordIDs: [UUID], limit: Int) throws -> [DictionaryCorrectionRecord] {
        guard !wordIDs.isEmpty else { return [] }
        let db = try openDatabase()
        defer { sqlite3_close(db) }
        let marks = wordIDs.map { _ in "?" }.joined(separator: ",")
        return try MeetingChatSQL.rows("""
            SELECT word_id, heard, written, source_id, line_time, recorded_at FROM dictionary_corrections
            WHERE source_kind='meeting' AND word_id IN (\(marks))
            ORDER BY source_id DESC, id LIMIT \(max(limit, 0))
            """, wordIDs.map { .text($0.uuidString) }, db: db
        ) { statement in
            DictionaryCorrectionRecord(
                wordID: UUID(uuidString: MeetingChatSQL.text(statement, 0)) ?? UUID(),
                heard: MeetingChatSQL.text(statement, 1), written: MeetingChatSQL.text(statement, 2),
                source: .meeting, sourceID: sqlite3_column_int64(statement, 3),
                lineTime: sqlite3_column_type(statement, 4) == SQLITE_NULL ? nil : MeetingChatSQL.text(statement, 4),
                recordedAt: Date(timeIntervalSince1970: sqlite3_column_double(statement, 5)))
        }
    }
}

// MARK: - 4. WRITER
/// Records off the main thread, one write after the other. A record that fails is logged by its
/// kind alone and never fails the transcription it follows.
public enum DictionaryCorrectionWriter {
    private static let queue = DispatchQueue(label: "transcriber.dictionary-corrections", qos: .utility)

    public static func record(
        _ corrections: [DictionaryCorrection], source: DictionaryCorrectionSource, sourceID: Int64,
        transcript: String? = nil, replacing: Bool = false, databaseURL: URL,
        session: ContentPrivacy.Session? = ContentPrivacy.session
    ) {
        guard replacing || !corrections.isEmpty else { return }
        queue.async {
            do {
                try DictationStore(databaseURL: databaseURL).recordDictionaryCorrections(
                    corrections, source: source, sourceID: sourceID, transcript: transcript,
                    replacing: replacing, session: session)
            } catch {
                fputs("[dictionary] corrections were not recorded: \(type(of: error))\n", stderr)
            }
        }
    }

    /// Waits until every queued record is written.
    public static func flush() {
        queue.sync {}
    }
}
