// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Sharing
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The mark "Do not share" and the one place that decides what a way out does with it. A way out
// asks `decide`, so the rule cannot differ between the pages, the command line and the hook.
import Foundation
import SQLite3

// MARK: - 1. STATE AND WAYS
/// What the library says about the meetings a way out is about to carry.
public enum MeetingSharingState: Sendable, Equatable {
    case open
    case marked
    /// The library could not be read. When in doubt nothing leaves.
    case unknown
}

/// Every way the code itself lets a meeting, or a part of it, leave the app.
public enum MeetingWayOut: String, CaseIterable, Sendable {
    case export, autoExport, hook, chatExport, commandLineFile, uiInspection
    #if DEBUG
    case bot
    #endif
    /// Ways that put the meeting under the person's own hand.
    case copy, showRecording
}

public enum MeetingShareDecision: Sendable, Equatable {
    case allow, ask, refuse
}

// MARK: - 2. THE RULE
public enum MeetingSharing {
    public static let label = "Do not share"
    /// The words an AI reads, the same in the command line, its spec and the chat.
    public static let rule = "Do not export, publish or place any part of this meeting in another tool, such as ClickUp or Notion."
    /// What the mark does and does not do, for the person.
    public static let help = "Do not share: export, the hook and the command line stop it, and a copy asks first. "
        + "It is not encrypted or hidden, and your summary service still receives its text. "
        + "The app blocks its own ways out, but cannot force an outside AI that has read the text to follow the rule."

    public static func decide(_ way: MeetingWayOut, state: MeetingSharingState) -> MeetingShareDecision {
        guard state != .open else { return .allow }
        switch way {
        case .copy, .showRecording: return .ask
        case .export, .autoExport, .hook, .chatExport, .commandLineFile, .uiInspection: return .refuse
        #if DEBUG
        case .bot: return .refuse
        #endif
        }
    }
}

/// The mark as the command line prints it. Absent for a meeting that may be shared.
public struct MeetingSharingNote: Codable, Equatable, Sendable {
    public let allowed: Bool
    public let rule: String

    public init?(_ state: MeetingSharingState) {
        switch state {
        case .open: return nil
        case .marked: rule = MeetingSharing.rule
        case .unknown: rule = "The mark could not be read, so treat this meeting as Do not share. " + MeetingSharing.rule
        }
        allowed = false
    }
}

// MARK: - 3. STORAGE
extension DictationStore {
    /// The state of one set of meetings, deleted ones included. Marked when any of them is marked,
    /// unknown when the library cannot answer for every one of them.
    public func meetingSharingState(ids: [Int64]) -> MeetingSharingState {
        let states = meetingSharingStates(ids: ids)
        if states.values.contains(.marked) { return .marked }
        return states.values.contains(.unknown) ? .unknown : .open
    }

    public func meetingSharingState(id: Int64) -> MeetingSharingState { meetingSharingState(ids: [id]) }

    /// One answer for each id asked.
    public func meetingSharingStates(ids: [Int64]) -> [Int64: MeetingSharingState] {
        var states: [Int64: MeetingSharingState] = [:]
        for id in ids { states[id] = .unknown }
        guard !states.isEmpty else { return states }
        do {
            try withReadDatabase { db in
                // A library from before the mark has no column, so nothing in it was ever marked.
                let column = try Self.hasDoNotShareColumn(db: db) ? "do_not_share" : "0"
                var statement: OpaquePointer?
                guard sqlite3_prepare_v2(db, "SELECT \(column) FROM meetings WHERE id = ?", -1, &statement, nil) == SQLITE_OK else {
                    throw MeetingSharingReadError()
                }
                defer { sqlite3_finalize(statement) }
                for id in states.keys {
                    sqlite3_reset(statement)
                    sqlite3_bind_int64(statement, 1, id)
                    if sqlite3_step(statement) == SQLITE_ROW {
                        states[id] = sqlite3_column_int(statement, 0) == 0 ? .open : .marked
                    }
                }
            }
        } catch {}
        return states
    }

    /// Whether any meeting in the library is marked, or `unknown` when that cannot be read.
    public func librarySharingState() -> MeetingSharingState {
        do {
            return try withReadDatabase { db in
                guard try Self.hasDoNotShareColumn(db: db) else { return .open }
                var statement: OpaquePointer?
                guard sqlite3_prepare_v2(db, "SELECT 1 FROM meetings WHERE do_not_share <> 0 AND deleted_at IS NULL LIMIT 1",
                                         -1, &statement, nil) == SQLITE_OK else { throw MeetingSharingReadError() }
                defer { sqlite3_finalize(statement) }
                switch sqlite3_step(statement) {
                case SQLITE_ROW: return .marked
                case SQLITE_DONE: return .open
                default: throw MeetingSharingReadError()
                }
            }
        } catch {
            return .unknown
        }
    }

    /// The state of every meeting a chat rests on up to one turn: what was consulted and what was
    /// cited. An answer that builds on an earlier one carries that one's sources with it.
    public func chatSharingState(sessionID: UUID, throughOrdinal: Int = Int.max, citing: [Int64] = []) -> MeetingSharingState {
        do {
            let consulted = try withReadDatabase { db in
                try MeetingChatSQL.rows("""
                    SELECT DISTINCT d.meeting_id FROM meeting_chat_dependencies d
                    JOIN meeting_chat_turns t ON t.id = d.turn_id WHERE t.session_id = ? AND t.ordinal <= ?
                    """, [.text(sessionID.uuidString), .integer(Int64(throughOrdinal))], db: db) { sqlite3_column_int64($0, 0) }
            }
            return meetingSharingState(ids: Array(Set(consulted + citing)))
        } catch {
            return .unknown
        }
    }

    /// The ids of every marked meeting, or nil when the library cannot say.
    public func markedMeetingIDs() -> Set<Int64>? {
        try? withReadDatabase { db in
            guard try Self.hasDoNotShareColumn(db: db) else { return [] }
            return Set(try MeetingChatSQL.rows("SELECT id FROM meetings WHERE do_not_share <> 0", db: db) {
                sqlite3_column_int64($0, 0)
            })
        }
    }

    /// Sets or removes the mark and answers which meetings changed. The stamp of the change lets
    /// sync carry the newest choice, also past a newer edit of the meeting on another device.
    @discardableResult
    public func setDoNotShare(_ marked: Bool, meetingIDs: [Int64], at date: Date = Date()) throws -> [Int64] {
        try withChatDatabase { db in
            var statement: OpaquePointer?
            let sql = """
            UPDATE meetings SET do_not_share = ?1, do_not_share_at = ?2, updated_at = ?2, sync_dirty = 1
            WHERE id = ?3 AND deleted_at IS NULL AND do_not_share <> ?1
            """
            guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK else { throw MeetingSharingReadError() }
            defer { sqlite3_finalize(statement) }
            var changed: [Int64] = []
            for id in meetingIDs {
                sqlite3_reset(statement)
                sqlite3_bind_int(statement, 1, marked ? 1 : 0)
                sqlite3_bind_double(statement, 2, date.timeIntervalSince1970)
                sqlite3_bind_int64(statement, 3, id)
                guard try GlobalSearchIndex.stepSourceWrite(statement) == SQLITE_DONE else { throw MeetingSharingReadError() }
                if sqlite3_changes(db) > 0 { changed.append(id) }
            }
            return changed
        }
    }

    private static func hasDoNotShareColumn(db: OpaquePointer?) throws -> Bool {
        var statement: OpaquePointer?
        let sql = "SELECT count(*), sum(name = 'do_not_share') FROM pragma_table_info('meetings')"
        guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK else { throw MeetingSharingReadError() }
        defer { sqlite3_finalize(statement) }
        guard sqlite3_step(statement) == SQLITE_ROW, sqlite3_column_int(statement, 0) > 0 else { throw MeetingSharingReadError() }
        return sqlite3_column_int(statement, 1) > 0
    }
}

public struct MeetingSharingReadError: LocalizedError, Sendable {
    public var errorDescription: String? { "The Do not share mark could not be read or saved." }
    public init() {}
}
