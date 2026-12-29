// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Write Journal
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The last writes of this run of the app, each with the event as it stood ahead of it and the way back.
import Foundation

/// One part of a way back.
enum CalendarUndoStep {
    /// Puts the old values back, unless the event no longer holds the values the write left.
    case revert(any CalendarWriteBackend, CalendarWriteRef, inverse: CalendarFields, expected: CalendarFields)
    case remove(any CalendarWriteBackend, CalendarWriteRef, expected: CalendarFields)
    case restore(any CalendarWriteBackend, CalendarWriteRef, before: CalendarFields, key: UUID)
    case answer(any CalendarWriteBackend, CalendarWriteRef, previous: CalendarEventResponse)
    case moveBack(any CalendarWriteBackend, CalendarWriteRef, calendarID: String)
}

struct CalendarWriteRecord {
    let changeID: UUID
    var steps: [CalendarUndoStep]
    var hasGuests: Bool
    var mailed: Bool
    var removed: UnifiedCalendarEvent?
    var provider: CalendarProvider
    /// Set when there is no way back that gives the event as it stood.
    var noUndo: String?
}

struct CalendarWriteJournal {
    static let limit = 20
    private(set) var records: [CalendarWriteRecord] = []

    var last: CalendarWriteRecord? { records.last }

    /// A write finished after a partial first try replaces what that try recorded.
    mutating func record(_ record: CalendarWriteRecord) {
        records.removeAll { $0.changeID == record.changeID }
        records.append(record)
        if records.count > Self.limit { records.removeFirst(records.count - Self.limit) }
    }

    mutating func replaceLast(_ record: CalendarWriteRecord) {
        guard !records.isEmpty else { return }
        records[records.count - 1] = record
    }

    mutating func removeLast() {
        _ = records.popLast()
    }
}

/// What the person has to hear before the last write is taken back.
enum CalendarUndoNeed: Equatable {
    case nothing
    case unavailable(String)
    case ready
    /// Ask again, and pass the choice to send.
    case mail(String)
    case newEvent(String)
}
