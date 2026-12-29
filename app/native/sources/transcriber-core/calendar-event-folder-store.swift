// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Event Folder Store
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The rows of the folder chosen ahead of time for an event. The key is the app's own name for an
// occurrence or a series. A deleted folder takes its rows along.
import Foundation
import SQLite3

/// A kept choice. A nil folder says the event is filed in no folder.
public struct CalendarFolderChoice: Equatable, Sendable {
    public let folderID: Int64?

    public init(folderID: Int64?) { self.folderID = folderID }
}

extension DictationStore {
    static let calendarFolderTableSQL = """
    CREATE TABLE IF NOT EXISTS calendar_event_folders (
        event_key TEXT PRIMARY KEY,
        folder_id INTEGER REFERENCES meeting_folders(id) ON DELETE CASCADE
    );
    """

    public func calendarFolderChoice(key: String) throws -> CalendarFolderChoice? {
        let db = try openDatabase()
        defer { sqlite3_close(db) }
        var statement: OpaquePointer?
        let sql = "SELECT folder_id FROM calendar_event_folders WHERE event_key = ?"
        guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK else { throw lastError(db) }
        defer { sqlite3_finalize(statement) }
        SQLiteText.bind(key, at: 1, in: statement)
        switch sqlite3_step(statement) {
        case SQLITE_ROW:
            let isNull = sqlite3_column_type(statement, 0) == SQLITE_NULL
            return CalendarFolderChoice(folderID: isNull ? nil : sqlite3_column_int64(statement, 0))
        case SQLITE_DONE:
            return nil
        default:
            throw lastError(db)
        }
    }

    /// A folder that no longer exists is kept as no folder.
    public func setCalendarFolderChoice(key: String, folderID: Int64?) throws {
        try writeCalendarFolder(
            "INSERT OR REPLACE INTO calendar_event_folders (event_key, folder_id) "
                + "VALUES (?, (SELECT id FROM meeting_folders WHERE id = ?))"
        ) { statement in
            SQLiteText.bind(key, at: 1, in: statement)
            if let folderID { sqlite3_bind_int64(statement, 2, folderID) } else { sqlite3_bind_null(statement, 2) }
        }
    }

    public func removeCalendarFolderChoice(key: String) throws {
        try writeCalendarFolder("DELETE FROM calendar_event_folders WHERE event_key = ?") { statement in
            SQLiteText.bind(key, at: 1, in: statement)
        }
    }

    public func copyCalendarFolderChoice(from old: String, to new: String) throws {
        guard old != new else { return }
        try writeCalendarFolder(
            "INSERT OR REPLACE INTO calendar_event_folders (event_key, folder_id) "
                + "SELECT ?, folder_id FROM calendar_event_folders WHERE event_key = ?"
        ) { statement in
            SQLiteText.bind(new, at: 1, in: statement)
            SQLiteText.bind(old, at: 2, in: statement)
        }
    }

    private func writeCalendarFolder(_ sql: String, bind: (OpaquePointer?) -> Void) throws {
        let db = try openDatabase()
        defer { sqlite3_close(db) }
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK else { throw lastError(db) }
        defer { sqlite3_finalize(statement) }
        bind(statement)
        guard sqlite3_step(statement) == SQLITE_DONE else { throw lastError(db) }
    }
}
