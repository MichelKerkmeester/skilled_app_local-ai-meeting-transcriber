// ───────────────────────────────────────────────────────────────
// MODULE: Global Search Index
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// MARK: - 1. IMPORTS
import Foundation
import SQLite3

// MARK: - 2. GLOBAL SEARCH ERROR
public enum GlobalSearchError: Error { case changedSources, unavailableSources(Set<GlobalSearchKind>) }

// MARK: - 3. GLOBAL SEARCH KIND
/// Source identities remain owned by their stores. Search never becomes a second history store.
public enum GlobalSearchKind: String, CaseIterable, Codable, Sendable {
    case dictation, meeting, command, chat
}

/// Stable keyset position for paged history reads; the referenced item may already be gone.
public struct GlobalSearchHistoryCursor: Codable, Sendable {
    public let capturedAtUnix: Double
    public let id: String
    public init(capturedAtUnix: Double, id: String) {
        self.capturedAtUnix = capturedAtUnix; self.id = id
    }
}

// MARK: - 4. GLOBAL SEARCH QUERY
public struct GlobalSearchQuery: Sendable {
    public var text: String
    public var kinds: Set<GlobalSearchKind>
    public var from: Date
    public var until: Date
    public var app: String?
    public var person: MeetingParticipantDraft?
    public var limit: Int
    public var offset: Int
    public init(text: String, kinds: Set<GlobalSearchKind> = Set(GlobalSearchKind.allCases),
                from: Date = .distantPast, until: Date = .distantFuture, app: String? = nil, person: MeetingParticipantDraft? = nil, limit: Int = 50, offset: Int = 0) {
        self.text = text; self.kinds = kinds; self.from = from; self.until = until; self.app = app; self.person = person; self.limit = limit; self.offset = offset
    }
}

// MARK: - 5. GLOBAL SEARCH RESULT
public struct GlobalSearchResult: Identifiable, Sendable, Equatable {
    public var id: String { kind.rawValue + ":" + sourceID }
    public let kind: GlobalSearchKind
    public let sourceID: String
    public let date: Date
    public let title: String
    /// The text the row shows under its title. Search replaces the index's snippet with one
    /// sentence that holds the match, or empty text when the match is only in the title or the
    /// attendee list.
    public var excerpt: String
    public let appName: String
    public let bundleID: String
    public let mediaAvailable: Bool
    /// How many times the query matches in this item, or nil when it was not counted, such as a
    /// person's meetings listed with no query.
    public var matchCount: Int? = nil

    /// Builds a result outside the search service, such as the panel opening a recent meeting.
    public init(kind: GlobalSearchKind, sourceID: String, date: Date, title: String, excerpt: String,
                appName: String, bundleID: String, mediaAvailable: Bool, matchCount: Int? = nil) {
        self.kind = kind
        self.sourceID = sourceID
        self.date = date
        self.title = title
        self.excerpt = excerpt
        self.appName = appName
        self.bundleID = bundleID
        self.mediaAvailable = mediaAvailable
        self.matchCount = matchCount
    }
}

/// What a ranked read tells a test probe: the step it is about to take, and how that read ended.
package enum GlobalSearchReadProbe: Sendable {
    case willStep
    case finished(status: Int32, virtualMachineSteps: Int32)
}

// MARK: - 6. GLOBAL SEARCH INDEX
/// Incremental lexical index for transcriber.db. Construct and query on a worker, never in a view body.
/// The application combines these typed results.
public final class GlobalSearchIndex: @unchecked Sendable {
    private var db: OpaquePointer?
    private let lock = NSRecursiveLock()
    private var installedSchemaVersion: Int64 = -1
    private let readOnly: Bool
    /// Sees each ranked read of `search` and `matchSummaries` begin and end.
    package var readProbe: ((GlobalSearchReadProbe) -> Void)?
    /// How many cancellation callbacks are installed on the connection right now.
    package private(set) var cancellationHandlers = 0

    public init(databaseURL: URL, readOnly: Bool = false) throws {
        self.readOnly = readOnly
        let flags = (readOnly ? SQLITE_OPEN_READONLY : SQLITE_OPEN_READWRITE) | SQLITE_OPEN_FULLMUTEX
        guard sqlite3_open_v2(databaseURL.path, &db, flags, nil) == SQLITE_OK else {
            if db != nil { sqlite3_close(db); db = nil }
            throw Self.error
        }
        sqlite3_busy_timeout(db, 5_000)
        if !readOnly { try installAvailableSources() }
    }
    deinit { sqlite3_close(db) }
    private static var error: NSError { NSError(domain: "GlobalSearch", code: 1,
        userInfo: [NSLocalizedDescriptionKey: "Search history could not be read on this Mac."]) }

    /// Splits a query into the literal terms a reader typed. A quoted run keeps its
    /// inner whitespace, and an unbalanced quote runs to the end of the query.
    package static func searchTerms(for query: String) -> [String] {
        var terms: [String] = []
        var current = ""
        var quoted = false
        func flush() {
            let term = current.trimmingCharacters(in: .whitespacesAndNewlines)
            if !term.isEmpty { terms.append(term) }
            current = ""
        }
        for character in query.trimmingCharacters(in: .whitespacesAndNewlines) {
            if character == "\"" {
                quoted.toggle()
                flush()
            } else if character.isWhitespace, !quoted {
                flush()
            } else {
                current.append(character)
            }
        }
        flush()
        return terms
    }

    /// Turns every term into one quoted FTS phrase so operators stay literal.
    /// An empty term list becomes an empty phrase, which matches no document.
    package static func matchExpression(for query: String) -> String {
        let terms = searchTerms(for: query)
        guard !terms.isEmpty else { return "\"\"" }
        return terms.map { "\"" + $0 + "\"" }.joined(separator: " ")
    }

    private func execute(_ sql: String) throws {
        guard sqlite3_exec(db, sql, nil, nil, nil) == SQLITE_OK else { throw Self.error }
    }
    private func prepare(_ sql: String) throws -> OpaquePointer? {
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK else { throw Self.error }
        return statement
    }
    /// Runs one read so that cancelling its task stops SQLite inside a step, such as the ranking
    /// sort before the first row, instead of after it. Installation and writers never run here.
    private func cancellableRead<T>(_ read: () throws -> T) throws -> T {
        if cancellationHandlers == 0 {
            sqlite3_progress_handler(db, 1_000, { _ in Task.isCancelled ? 1 : 0 }, nil)
        }
        cancellationHandlers += 1
        defer {
            cancellationHandlers -= 1
            if cancellationHandlers == 0 { sqlite3_progress_handler(db, 0, nil, nil) }
        }
        do {
            return try read()
        } catch {
            // An interrupted step fails like any other, and a cancelled read is dropped anyway.
            if Task.isCancelled { throw CancellationError() }
            throw error
        }
    }
    private func bind(_ value: String, _ statement: OpaquePointer?, _ slot: Int32) {
        SQLiteText.bind(value, at: slot, in: statement)
    }
    /// Whether the full-text table exists, so a read-only reader knows the index was built.
    public var isInstalled: Bool {
        lock.lock(); defer { lock.unlock() }
        return (try? exists("global_search_fts")) ?? false
    }

    private func exists(_ name: String) throws -> Bool {
        let s = try prepare("SELECT 1 FROM sqlite_master WHERE name=?")
        defer { sqlite3_finalize(s) }; bind(name, s, 1)
        return sqlite3_step(s) == SQLITE_ROW
    }

    private func schemaVersion() throws -> Int64 {
        let s = try prepare("PRAGMA schema_version")
        defer { sqlite3_finalize(s) }
        guard sqlite3_step(s) == SQLITE_ROW else { throw Self.error }
        return sqlite3_column_int64(s, 0)
    }

    private func dataVersion() throws -> Int64 {
        let s = try prepare("PRAGMA data_version")
        defer { sqlite3_finalize(s) }
        guard sqlite3_step(s) == SQLITE_ROW else { throw Self.error }
        return sqlite3_column_int64(s, 0)
    }

    /// Source stores may recover a failed statement only after proving the global
    /// FTS projection is inconsistent. Never replay a transaction or source work
    /// on SQLITE_BUSY, constraints, I/O errors, or corruption of another index.
    public static func stepSourceWrite(_ statement: OpaquePointer?) throws -> Int32 {
        let db = sqlite3_db_handle(statement)
        let wasAutocommit = sqlite3_get_autocommit(db)
        let status = sqlite3_step(statement)
        let corruptVirtualTable = SQLITE_CORRUPT | (1 << 8)
        guard status != SQLITE_DONE, status != SQLITE_ROW,
              sqlite3_stmt_readonly(statement) == 0,
              sqlite3_extended_errcode(db) == corruptVirtualTable else { return status }
        func failure() -> NSError {
            NSError(domain: "TranscriberDB", code: Int(sqlite3_extended_errcode(db)),
                userInfo: [NSLocalizedDescriptionKey: String(cString: sqlite3_errmsg(db))])
        }
        let original = failure()
        // A failed statement must not have rolled back the caller's transaction.
        guard sqlite3_get_autocommit(db) == wasAutocommit else { throw original }
        // Bindings survive; the aborted statement can be retried once
        sqlite3_reset(statement)
        let check = sqlite3_exec(db, "INSERT INTO global_search_fts(global_search_fts,rank) VALUES('integrity-check',1)", nil, nil, nil)
        guard check != SQLITE_OK, sqlite3_extended_errcode(db) == corruptVirtualTable else { throw original }
        func run(_ sql: String) throws {
            guard sqlite3_exec(db, sql, nil, nil, nil) == SQLITE_OK else { throw failure() }
        }
        try run("SAVEPOINT global_search_repair")
        do {
            // Only derived token data is replaced. Documents and authoritative
            // records remain intact, including earlier writes in an outer transaction.
            do {
                try run("INSERT INTO global_search_fts(global_search_fts) VALUES('rebuild')")
            } catch {
                guard sqlite3_extended_errcode(db) == corruptVirtualTable else { throw error }
                try run("DROP TABLE global_search_fts")
                try run("CREATE VIRTUAL TABLE global_search_fts USING fts5(title,text,content='global_search_documents',content_rowid='rowid')")
                try run("INSERT INTO global_search_fts(global_search_fts) VALUES('rebuild')")
            }
            let retried = sqlite3_step(statement)
            guard retried == SQLITE_DONE else { throw failure() }
            try run("RELEASE global_search_repair")
            return retried
        } catch {
            _ = sqlite3_exec(db, "ROLLBACK TO global_search_repair", nil, nil, nil)
            _ = sqlite3_exec(db, "RELEASE global_search_repair", nil, nil, nil)
            throw error
        }
    }

    /// A test copies the library here, which leaves on disk what a process killed before its commit leaves.
    nonisolated(unsafe) package static var installWillCommit: ((String) -> Void)?

    /// Idempotent lazy installation handles Chat tables created after first search.
    /// Each source backfills once. Subsequent source writes update affected documents in their transaction.
    public func installAvailableSources() throws {
        lock.lock(); defer { lock.unlock() }
        guard try schemaVersion() != installedSchemaVersion else { return }
        try execute("BEGIN IMMEDIATE")
        do {
            try execute("""
                CREATE TABLE IF NOT EXISTS global_search_documents (
                    rowid INTEGER PRIMARY KEY, identity TEXT NOT NULL UNIQUE,
                    kind TEXT NOT NULL, source_id TEXT NOT NULL, timestamp REAL NOT NULL,
                    title TEXT NOT NULL, text TEXT NOT NULL, app_name TEXT NOT NULL, bundle_id TEXT NOT NULL
                );
                CREATE INDEX IF NOT EXISTS global_search_kind_time ON global_search_documents(kind,timestamp DESC);
                CREATE INDEX IF NOT EXISTS global_search_app_time ON global_search_documents(bundle_id,timestamp DESC);
                CREATE VIRTUAL TABLE IF NOT EXISTS global_search_fts USING fts5(title,text,
                    content='global_search_documents',content_rowid='rowid');
                CREATE TRIGGER IF NOT EXISTS global_search_document_insert AFTER INSERT ON global_search_documents BEGIN
                    INSERT INTO global_search_fts(rowid,title,text) VALUES(NEW.rowid,NEW.title,NEW.text);
                END;
                CREATE TRIGGER IF NOT EXISTS global_search_document_delete AFTER DELETE ON global_search_documents BEGIN
                    INSERT INTO global_search_fts(global_search_fts,rowid,title,text) VALUES('delete',OLD.rowid,OLD.title,OLD.text);
                END;
                CREATE TRIGGER IF NOT EXISTS global_search_document_update AFTER UPDATE ON global_search_documents BEGIN
                    INSERT INTO global_search_fts(global_search_fts,rowid,title,text) VALUES('delete',OLD.rowid,OLD.title,OLD.text);
                    INSERT INTO global_search_fts(rowid,title,text) VALUES(NEW.rowid,NEW.title,NEW.text);
                END;
                """)
            // A library with a people table searches a meeting by each person's own name.
            let namesPeople = try exists("meeting_people") && hasColumn("meeting_participants", "person_id")
            for source in Self.sources.map({ namesPeople && $0.prefix == "meeting" ? Self.namedMeetingSource : $0 }) {
                // Replace the old unguarded JSON projections as well as their
                // embedded trigger SQL on existing installations.
                if source.version > 1 {
                    let oldView = "global_search_\(source.prefix)_v1"
                    for (table, _) in source.watches {
                        for event in ["INSERT", "UPDATE", "DELETE"] {
                            try execute("DROP TRIGGER IF EXISTS \(oldView)_\(table)_\(event)")
                        }
                    }
                    try execute("DROP VIEW IF EXISTS \(oldView)")
                }
                guard try source.tables.allSatisfy({ try exists($0) }) else { continue }
                if source.namesPeople { try nameMeetingsByPerson(source) }
                let complete = try exists(source.view) && source.triggerNames.allSatisfy { try exists($0) }
                if complete && source.prefix == "meeting" {
                    // Upgrade the participant UPDATE trigger in place. Identity-only
                    // merges do not change indexed text, so they must not rewrite
                    // every transcript in the FTS index.
                    let name = "\(source.view)_meeting_participants_UPDATE"
                    let statement = try prepare("SELECT sql FROM sqlite_master WHERE type='trigger' AND name=?")
                    bind(name, statement, 1)
                    let sql = sqlite3_step(statement) == SQLITE_ROW
                        ? sqlite3_column_text(statement, 0).map { String(cString: $0) } ?? "" : ""
                    sqlite3_finalize(statement)
                    if !sql.contains("WHEN OLD.display_name") {
                        try execute("DROP TRIGGER IF EXISTS \(name)")
                        try execute(Self.sourceTrigger(source, table: "meeting_participants", key: "meeting_id", event: "UPDATE"))
                    }
                    // Upgrade the meetings UPDATE trigger the same way. A move, a status or a saved
                    // path changes no indexed column, and a notes save rewrites the document once.
                    let meetingsName = "\(source.view)_meetings_UPDATE"
                    let meetingsStatement = try prepare("SELECT sql FROM sqlite_master WHERE type='trigger' AND name=?")
                    bind(meetingsName, meetingsStatement, 1)
                    let meetingsSQL = sqlite3_step(meetingsStatement) == SQLITE_ROW
                        ? sqlite3_column_text(meetingsStatement, 0).map { String(cString: $0) } ?? "" : ""
                    sqlite3_finalize(meetingsStatement)
                    if !meetingsSQL.contains("UPDATE OF \(Self.meetingsIndexedColumns)") {
                        try execute("DROP TRIGGER IF EXISTS \(meetingsName)")
                        try execute(Self.sourceTrigger(source, table: "meetings", key: "id", event: "UPDATE"))
                    }
                }
                guard !complete else { continue }
                // Dropping a source table removes its triggers, but leaves its view and indexed text.
                // Repair the entire source atomically so deleted/changed rows cannot survive a migration.
                try execute("DELETE FROM global_search_documents WHERE identity GLOB '\(source.prefix):*'")
                try execute("CREATE VIEW IF NOT EXISTS \(source.view) AS \(source.select)")
                try execute("INSERT INTO global_search_documents(identity,kind,source_id,timestamp,title,text,app_name,bundle_id) SELECT * FROM \(source.view)")
                for (table, key) in source.watches {
                    for event in ["INSERT", "UPDATE", "DELETE"] {
                        try execute(Self.sourceTrigger(source, table: table, key: key, event: event))
                    }
                }
            }
            Self.installWillCommit?(sqlite3_db_filename(db, "main").map { String(cString: $0) } ?? "")
            try execute("COMMIT")
            installedSchemaVersion = try schemaVersion()
        } catch { try? execute("ROLLBACK"); throw error }
    }

    private func hasColumn(_ table: String, _ column: String) throws -> Bool {
        let s = try prepare("SELECT 1 FROM pragma_table_info(?) WHERE name=?")
        defer { sqlite3_finalize(s) }; bind(table, s, 1); bind(column, s, 2)
        return sqlite3_step(s) == SQLITE_ROW
    }

    /// Takes a library whose meeting view reads the name on each meeting's row to the view that reads
    /// the person's. Only meetings whose names differ are written again, so no other transcript is
    /// indexed a second time. It runs inside the installation's transaction.
    private func nameMeetingsByPerson(_ source: Source) throws {
        let statement = try prepare("SELECT sql FROM sqlite_master WHERE type='view' AND name=?")
        bind(source.view, statement, 1)
        let sql = sqlite3_step(statement) == SQLITE_ROW
            ? sqlite3_column_text(statement, 0).map { String(cString: $0) } ?? "" : ""
        sqlite3_finalize(statement)
        if !sql.isEmpty && !sql.contains("meeting_people") {
            // The triggers hold the old select as well, so they are made again with the view. An
            // incomplete old projection may be stale anywhere and is left to the full rebuild.
            let complete = try source.triggerNames.allSatisfy { try exists($0) }
            for name in source.triggerNames { try execute("DROP TRIGGER IF EXISTS \(name)") }
            try execute("DROP VIEW \(source.view)")
            if complete {
                try execute("CREATE VIEW \(source.view) AS \(source.select)")
                for (table, key) in source.watches {
                    for event in ["INSERT", "UPDATE", "DELETE"] {
                        try execute(Self.sourceTrigger(source, table: table, key: key, event: event))
                    }
                }
                try refreshMeetings("""
                    SELECT p.meeting_id FROM meeting_participants p LEFT JOIN meeting_people person ON person.id=p.person_id
                    WHERE p.is_suppressed=0 AND p.display_name IS NOT \(DictationStore.participantNameSQL(row: "p"))
                    """, from: source)
            }
        }
        try upgradePersonTriggers(source)
    }

    /// Makes the two person triggers again when an older library still carries the ones that
    /// rewrote a meeting even though no shown name in it changed. A library already carrying
    /// the current ones keeps them, so a second open writes nothing.
    private func upgradePersonTriggers(_ source: Source) throws {
        for (name, sql, current) in Self.personTriggers(source) {
            let statement = try prepare("SELECT sql FROM sqlite_master WHERE type='trigger' AND name=?")
            bind(name, statement, 1)
            let installed = sqlite3_step(statement) == SQLITE_ROW
                ? sqlite3_column_text(statement, 0).map { String(cString: $0) } ?? "" : ""
            sqlite3_finalize(statement)
            if installed.isEmpty {
                try execute(sql)
            } else if !current(installed) {
                try execute("DROP TRIGGER IF EXISTS \(name)")
                try execute(sql)
            }
        }
    }

    private func refreshMeetings(_ ids: String, from source: Source) throws {
        try execute("""
            DELETE FROM global_search_documents WHERE identity IN (SELECT 'meeting:' || meeting_id FROM (\(ids)));
            INSERT INTO global_search_documents(identity,kind,source_id,timestamp,title,text,app_name,bundle_id)
                \(source.select) AND m.id IN (\(ids))
            """)
    }

    /// The two changes of a shown name that change no participant column the other triggers watch:
    /// the person is renamed, or a merge moves the row to a person with another name. Each trigger
    /// carries its name and a check for its current form, so an older library is upgraded in place.
    /// A meeting is rewritten only when a name it shows can change: a suppressed row shows nothing,
    /// and a manual row chosen for one meeting shows its own name, not the person's. The shown name
    /// below is the meeting select's own rule, with the person's name read by a subselect.
    private static func personTriggers(_ source: Source) -> [(name: String, sql: String, current: (String) -> Bool)] {
        func refresh(_ ids: String) -> String {
            """
            DELETE FROM global_search_documents WHERE identity IN (SELECT 'meeting:' || meeting_id FROM (\(ids)));
            INSERT INTO global_search_documents(identity,kind,source_id,timestamp,title,text,app_name,bundle_id)
                \(source.select) AND m.id IN (\(ids));
            """
        }
        func shownName(_ row: String) -> String {
            "CASE WHEN \(row).source='manual' AND \(row).participant_identifier NOT LIKE 'manual:%' "
                + "THEN \(row).display_name ELSE COALESCE((SELECT display_name FROM meeting_people WHERE id=\(row).person_id), \(row).display_name) END"
        }
        let peopleName = "\(source.view)_meeting_people_UPDATE"
        let personName = "\(source.view)_meeting_participants_PERSON"
        return [
            (peopleName, """
            CREATE TRIGGER IF NOT EXISTS \(peopleName) AFTER UPDATE OF display_name ON meeting_people
            WHEN OLD.display_name IS NOT NEW.display_name BEGIN
                \(refresh("SELECT meeting_id FROM meeting_participants WHERE person_id=NEW.id AND is_suppressed=0 AND NOT (source='manual' AND participant_identifier NOT LIKE 'manual:%')"))
            END
            """, { $0.contains("is_suppressed=0") }),
            (personName, """
            CREATE TRIGGER IF NOT EXISTS \(personName) AFTER UPDATE OF person_id, source ON meeting_participants
            WHEN OLD.is_suppressed=0 AND NEW.is_suppressed=0 AND \(shownName("OLD")) IS NOT \(shownName("NEW")) BEGIN
                \(refresh("SELECT NEW.meeting_id AS meeting_id"))
            END
            """, { $0.contains("participant_identifier NOT LIKE 'manual:%'") }),
        ]
    }

    /// Stable newest-first pages for one permitted class. Only identities leave this boundary;
    /// Chat re-reads and validates each source before exposing text or metadata.
    package func historyIDs(kind: GlobalSearchKind, phrase: String, from: Date, until: Date,
                            app: String?, after: GlobalSearchHistoryCursor?, limit: Int, refreshSchema: Bool = true) throws -> [(id: String, date: Date)] {
        lock.lock(); defer { lock.unlock() }
        guard (1...20).contains(limit), from < until, phrase.utf8.count <= 512 else { throw Self.error }
        if refreshSchema && !readOnly { try installAvailableSources() }
        let match = phrase.isEmpty ? "" : " AND d.rowid IN (SELECT rowid FROM global_search_fts WHERE global_search_fts MATCH ?)"
        let byApp = app == nil ? "" : " AND (d.app_name=? COLLATE NOCASE OR d.bundle_id=? COLLATE NOCASE)"
        let cursor = after == nil ? "" : " AND (d.timestamp<? OR (d.timestamp=? AND d.source_id>?))"
        let s = try prepare("SELECT d.source_id,d.timestamp FROM global_search_documents d WHERE d.kind=? AND d.timestamp>=? AND d.timestamp<?" + match + byApp + cursor + " ORDER BY d.timestamp DESC,d.source_id LIMIT ?")
        defer { sqlite3_finalize(s) }
        bind(kind.rawValue, s, 1)
        sqlite3_bind_double(s, 2, from.timeIntervalSince1970)
        sqlite3_bind_double(s, 3, until.timeIntervalSince1970)
        var slot: Int32 = 4
        if !phrase.isEmpty {
            bind("\"" + phrase.replacingOccurrences(of: "\"", with: "\"\"") + "\"", s, slot); slot += 1
        }
        if let app { bind(app, s, slot); bind(app, s, slot + 1); slot += 2 }
        if let after {
            sqlite3_bind_double(s, slot, after.capturedAtUnix); sqlite3_bind_double(s, slot + 1, after.capturedAtUnix)
            bind(after.id, s, slot + 2); slot += 3
        }
        sqlite3_bind_int(s, slot, Int32(limit))
        var rows: [(String, Date)] = []
        var status = sqlite3_step(s)
        while status == SQLITE_ROW {
            rows.append((String(cString: sqlite3_column_text(s, 0)), Date(timeIntervalSince1970: sqlite3_column_double(s, 1))))
            status = sqlite3_step(s)
        }
        guard status == SQLITE_DONE else { throw Self.error }
        return rows
    }

    /// Bounded, literal phrase search. An empty kind set means no results, never all content.
    /// Chat requires the application's current-source validator before any derived text is exposed.
    public func search(_ query: GlobalSearchQuery, validateDerived: ((GlobalSearchKind, String) throws -> Bool)? = nil) throws -> [GlobalSearchResult] {
        lock.lock(); defer { lock.unlock() }
        do {
            return try searchSnapshot(query, validateDerived: validateDerived)
        } catch GlobalSearchError.changedSources {
            // A save on another connection may be unrelated. Re-read and revalidate once rather
            // than exposing a transient failure or returning excerpts from before a deletion.
            return try searchSnapshot(query, validateDerived: validateDerived)
        }
    }

    /// The most results one summary read covers: a full page of the panel, or of a list search.
    public static let maximumSummaryCount = 200

    /// How often `text` matches in each listed result and the sentence its row shows, keyed by
    /// `GlobalSearchResult.id`, from one read of the index. FTS5's highlight marks every match
    /// the index made, so a count is the index's own match: no source text is read or scanned
    /// again. A meeting's title counts; the attendee lines at the end of its text do not, and a
    /// title copied from the text or a fixed label is left out. Results that no longer match are
    /// missing from the answer.
    public func matchSummaries(text: String, resultIDs: [String]) throws -> [String: GlobalSearchMatchSummary] {
        lock.lock(); defer { lock.unlock() }
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let ids = Array(Set(resultIDs)).sorted().prefix(Self.maximumSummaryCount)
        guard !text.isEmpty, text.utf8.count <= 4096, !ids.isEmpty, try exists("global_search_fts") else { return [:] }
        return try cancellableRead { try summaries(text: text, ids: Array(ids)) }
    }

    private func summaries(text: String, ids: [String]) throws -> [String: GlobalSearchMatchSummary] {
        let attendees = try exists("meeting_participants")
            ? "CASE WHEN d.kind='meeting' THEN (SELECT count(*) FROM meeting_participants p WHERE p.meeting_id=CAST(d.source_id AS INTEGER) AND p.is_suppressed=0) ELSE 0 END"
            : "0"
        let s = try prepare("""
            SELECT d.kind,d.source_id,highlight(global_search_fts,0,char(1),char(2)),
                highlight(global_search_fts,1,char(1),char(2)),\(attendees)
            FROM global_search_fts JOIN global_search_documents d ON d.rowid=global_search_fts.rowid
            WHERE global_search_fts MATCH ? AND (d.kind || ':' || d.source_id) IN (\(ids.map { _ in "?" }.joined(separator: ",")))
            """)
        defer { sqlite3_finalize(s) }
        bind(Self.matchExpression(for: text), s, 1)
        for (offset, id) in ids.enumerated() { bind(id, s, Int32(offset + 2)) }
        var summaries: [String: GlobalSearchMatchSummary] = [:]
        readProbe?(.willStep)
        var status = sqlite3_step(s)
        while status == SQLITE_ROW {
            try Task.checkCancellation()
            func string(_ column: Int32) -> String { sqlite3_column_text(s, column).map { String(cString: $0) } ?? "" }
            let kind = string(0)
            let countsTitle = [GlobalSearchKind.meeting, .chat].map(\.rawValue).contains(kind)
            summaries[kind + ":" + string(1)] = GlobalSearchMatchText.summary(
                title: countsTitle ? string(2) : nil, text: string(3), attendeeLines: Int(sqlite3_column_int(s, 4)))
            status = sqlite3_step(s)
        }
        readProbe?(.finished(status: status, virtualMachineSteps: sqlite3_stmt_status(s, SQLITE_STMTSTATUS_VM_STEP, 0)))
        guard status == SQLITE_DONE else { throw Self.error }
        return summaries
    }

    private func searchSnapshot(_ query: GlobalSearchQuery,
                                validateDerived: ((GlobalSearchKind, String) throws -> Bool)?) throws -> [GlobalSearchResult] {
        guard !query.kinds.isEmpty, query.from < query.until else { return [] }
        if !readOnly { try installAvailableSources() }
        let text = query.text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard (!text.isEmpty || query.person != nil), text.utf8.count <= 4096 else { return [] }
        let excluded: Set<GlobalSearchKind> = validateDerived == nil ? [.chat] : []
        let kinds = query.kinds.subtracting(excluded).filter { query.person == nil || $0 == .meeting }.map(\.rawValue).sorted()
        guard !kinds.isEmpty else { return [] }
        let appClause = query.app == nil ? "" : " AND (d.bundle_id=? COLLATE NOCASE OR d.app_name=? COLLATE NOCASE)"
        let personClause = query.person == nil ? "" : " AND EXISTS (SELECT 1 FROM meeting_participants p WHERE p.meeting_id=CAST(d.source_id AS INTEGER) AND p.is_suppressed=0 AND " + (query.person?.personID == nil ? "p.participant_identifier=?" : "p.person_id=?") + ")"
        let revision = try dataVersion()
        let limit = max(1, min(200, query.limit))
        let batchSize = limit
        func candidates(offset: Int) throws -> [GlobalSearchResult] {
            let match = text.isEmpty ? "" : "global_search_fts MATCH ? AND "
            let excerpt = text.isEmpty ? "substr(d.text,1,240)" : "snippet(global_search_fts,-1,'','',' … ',28)"
            let order = text.isEmpty ? "d.timestamp DESC,d.identity" : "bm25(global_search_fts,4.0,1.0),d.timestamp DESC,d.identity"
            let s = try prepare("""
                SELECT d.kind,d.source_id,d.timestamp,d.title,
                    \(excerpt),d.app_name,d.bundle_id
                FROM global_search_fts JOIN global_search_documents d ON d.rowid=global_search_fts.rowid
                WHERE \(match)d.timestamp>=? AND d.timestamp<?
                    AND d.kind IN (\(kinds.map { _ in "?" }.joined(separator: ",")))\(appClause)\(personClause)
                ORDER BY \(order) LIMIT ? OFFSET ?
                """)
            defer { sqlite3_finalize(s) }
            var slot: Int32 = 1
            if !text.isEmpty { bind(Self.matchExpression(for: text), s, slot); slot += 1 }
            sqlite3_bind_double(s, slot, query.from.timeIntervalSince1970); slot += 1
            sqlite3_bind_double(s, slot, query.until.timeIntervalSince1970); slot += 1
            for kind in kinds { bind(kind, s, slot); slot += 1 }
            if let app = query.app { bind(app, s, slot); bind(app, s, slot + 1); slot += 2 }
            if let person = query.person {
                bind(person.personID ?? person.participantIdentifier, s, slot); slot += 1
            }
            sqlite3_bind_int(s, slot, Int32(batchSize))
            sqlite3_bind_int64(s, slot + 1, Int64(offset))
            var batch: [GlobalSearchResult] = []
            readProbe?(.willStep)
            var status = sqlite3_step(s)
            while status == SQLITE_ROW {
                func string(_ column: Int32) -> String { sqlite3_column_text(s, column).map { String(cString: $0) } ?? "" }
                if let kind = GlobalSearchKind(rawValue: string(0)) {
                    batch.append(.init(kind: kind, sourceID: string(1), date: Date(timeIntervalSince1970: sqlite3_column_double(s, 2)),
                        title: string(3), excerpt: string(4), appName: string(5), bundleID: string(6), mediaAvailable: false))
                }
                status = sqlite3_step(s)
            }
            readProbe?(.finished(status: status, virtualMachineSteps: sqlite3_stmt_status(s, SQLITE_STMTSTATUS_VM_STEP, 0)))
            guard status == SQLITE_DONE else { throw Self.error }
            return batch
        }
        return try cancellableRead {
            var result: [GlobalSearchResult] = []
            var offset = query.person == nil ? 0 : max(0, query.offset)
            while result.count < limit {
                try Task.checkCancellation()
                let batch = try candidates(offset: offset)
                // Finalize each read before source validation. Rejected derived hits do
                // not spend result slots: continue in rank order until full or exhausted.
                for item in batch {
                    if try (item.kind != .chat ||
                            (validateDerived?(item.kind, item.sourceID) ?? false)) {
                        result.append(item)
                        if result.count == limit { break }
                    }
                }
                // OFFSET is valid only while the source set/ranking stays unchanged.
                // Restart the entire query on mutation, including hits already accepted.
                guard try dataVersion() == revision else { throw GlobalSearchError.changedSources }
                if batch.count < batchSize { break }
                offset += batch.count
            }
            return result
        }
    }

    private struct Source {
        let prefix: String
        let tables: [String]
        let watches: [(String, String)]
        var select: String
        var namesPeople = false
        var version: Int { ["meeting", "chat"].contains(prefix) ? 2 : 1 }
        var view: String { "global_search_\(prefix)_v\(version)" }
        var triggerNames: [String] {
            watches.flatMap { table, _ in ["INSERT", "UPDATE", "DELETE"].map { "\(view)_\(table)_\($0)" } }
        }
        var primaryKey: String { prefix == "meeting" ? "m.id" : prefix == "chat" ? "c.id" : "id" }
    }
    /// The meetings columns the meeting document reads. Any other column, such as the folder,
    /// the status or a saved path, leaves the document as it is.
    static let meetingsIndexedColumns = "id, start_time, title, raw_transcript, manual_notes, formatted_notes, deleted_at"
    private static func sourceTrigger(_ source: Source, table: String, key: String, event: String) -> String {
        if source.prefix == "meeting" && table == "meetings" && event == "UPDATE" {
            // One rewrite of the document. Both identities leave first, so a changed id cannot
            // keep its old document, and a row that is gone or deleted inserts nothing.
            return """
                CREATE TRIGGER IF NOT EXISTS \(source.view)_meetings_UPDATE AFTER UPDATE OF \(meetingsIndexedColumns) ON meetings BEGIN
                    DELETE FROM global_search_documents WHERE identity IN ('meeting:' || OLD.id, 'meeting:' || NEW.id);
                    INSERT INTO global_search_documents(identity,kind,source_id,timestamp,title,text,app_name,bundle_id)
                        \(source.select) AND \(source.primaryKey)=NEW.id;
                END
                """
        }
        let rows = event == "INSERT" ? ["NEW"] : event == "DELETE" ? ["OLD"] : ["OLD", "NEW"]
        let refresh = rows.map { row in
            let identity = "'\(source.prefix):' || \(row).\(key)"
            return """
                DELETE FROM global_search_documents WHERE identity=\(identity);
                INSERT INTO global_search_documents(identity,kind,source_id,timestamp,title,text,app_name,bundle_id)
                    \(source.select) AND \(source.primaryKey)=\(row).\(key);
                """
        }.joined(separator: "\n")
        var clause = "\(event) ON \(table)"
        if source.prefix == "meeting" && table == "meeting_participants" && event == "UPDATE" {
            // A write that leaves the indexed values as they were rewrites nothing.
            let columns = ["display_name", "email_address", "is_suppressed", "meeting_id"]
            clause = "UPDATE OF \(columns.joined(separator: ", ")) ON \(table) WHEN "
                + columns.map { "OLD.\($0) IS NOT NEW.\($0)" }.joined(separator: " OR ")
        }
        return "CREATE TRIGGER IF NOT EXISTS \(source.view)_\(table)_\(event) AFTER \(clause) BEGIN \(refresh) END"
    }
    /// The meeting source with each person's own name, for a library that has a people table.
    private static let namedMeetingSource: Source = {
        var source = sources.first { $0.prefix == "meeting" }!
        source.namesPeople = true
        source.select = source.select
            .replacingOccurrences(of: "group_concat(p.display_name", with: "group_concat(\(DictationStore.participantNameSQL(row: "p"))")
            .replacingOccurrences(of: "FROM meeting_participants p WHERE",
                                  with: "FROM meeting_participants p LEFT JOIN meeting_people person ON person.id=p.person_id WHERE")
        return source
    }()
    private static func unix(_ expression: String) -> String { "coalesce((julianday(\(expression))-2440587.5)*86400.0,0)" }
    private static let sources: [Source] = [
        .init(prefix: "dictation", tables: ["dictations"], watches: [("dictations", "id")], select: """
            SELECT 'dictation:' || id AS identity, CASE WHEN source='cua' THEN 'command' ELSE 'dictation' END AS kind,
                CAST(id AS TEXT) AS source_id, \(unix("timestamp")) AS timestamp,
                substr(coalesce(raw_text,''),1,100) AS title, coalesce(raw_text,'') AS text,
                coalesce(target_app_name,'') AS app_name,coalesce(target_app_bundle_id,'') AS bundle_id
            FROM dictations WHERE deleted_at IS NULL
            """),
        .init(prefix: "meeting", tables: ["meetings", "meeting_participants"], watches: [("meetings", "id"), ("meeting_participants", "meeting_id")], select: """
            SELECT 'meeting:' || m.id AS identity,'meeting' AS kind,CAST(m.id AS TEXT) AS source_id,
                \(unix("m.start_time")) AS timestamp, m.title,
                coalesce(m.raw_transcript,'') || char(10) || coalesce(m.manual_notes,'') || char(10) || coalesce(m.formatted_notes,'') || char(10) ||
                coalesce((SELECT group_concat(p.display_name || ' ' || coalesce(p.email_address,''),char(10))
                          FROM meeting_participants p WHERE p.meeting_id=m.id AND p.is_suppressed=0),'') AS text,
                '' AS app_name,'' AS bundle_id FROM meetings m WHERE m.deleted_at IS NULL
            """),
        .init(prefix: "chat", tables: ["meeting_chat_sessions","meeting_chat_turns"],
              watches: [("meeting_chat_sessions","id"),("meeting_chat_turns","session_id")], select: """
            SELECT 'chat:' || c.id AS identity,'chat' AS kind,c.id AS source_id,c.updated_at AS timestamp,
                coalesce(CASE WHEN json_valid(c.body) THEN json_extract(c.body,'$.title') END,'Chat') AS title,
                coalesce((SELECT group_concat(coalesce(CASE WHEN json_valid(body) THEN json_extract(body,'$.question') END,'') || char(10) ||
                    CASE WHEN state='completed' THEN coalesce(CASE WHEN json_valid(body) THEN json_extract(body,'$.originalAnswer') END,'') ELSE '' END,char(10))
                    FROM meeting_chat_turns WHERE session_id=c.id AND state!='sourceDeleted'),'') AS text,
                '' AS app_name,'' AS bundle_id FROM meeting_chat_sessions c WHERE 1
            """)
    ]
}
