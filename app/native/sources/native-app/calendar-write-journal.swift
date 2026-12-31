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

    /// The event this step works on.
    var ref: CalendarWriteRef {
        switch self {
        case .revert(_, let ref, _, _): return ref
        case .remove(_, let ref, _): return ref
        case .restore(_, let ref, _, _): return ref
        case .answer(_, let ref, _): return ref
        case .moveBack(_, let ref, _): return ref
        }
    }

    /// The same step with the version an undo of this app just gave the event. Every write and
    /// every undo changes the tag, so the older records of the same event take the new one; a
    /// change by someone else lands between and still stops the next undo.
    func passingVersion(_ tag: String) -> CalendarUndoStep {
        switch self {
        case .revert(let backend, let ref, let inverse, var expected):
            expected["etag"] = tag
            return .revert(backend, ref, inverse: inverse, expected: expected)
        case .remove(let backend, let ref, var expected):
            expected["etag"] = tag
            return .remove(backend, ref, expected: expected)
        case .restore(let backend, var ref, let before, let key):
            ref.etag = tag
            return .restore(backend, ref, before: before, key: key)
        case .answer(let backend, var ref, let previous):
            ref.etag = tag
            return .answer(backend, ref, previous: previous)
        case .moveBack(let backend, var ref, let calendarID):
            ref.etag = tag
            return .moveBack(backend, ref, calendarID: calendarID)
        }
    }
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
    /// The version each event had immediately before this write read it. A nil read version
    /// belongs to a newly inserted event, which has no older chain to continue.
    var readVersions: [String: String] = [:]

    /// The version this record's write left on an event, as its first remaining step expects it.
    func writtenVersion(for eventID: String) -> String? {
        guard let step = steps.first(where: { $0.ref.id == eventID }) else { return nil }
        switch step {
        case .revert(_, _, _, let expected), .remove(_, _, let expected):
            return expected["etag"] as? String
        case .restore(_, let ref, _, _), .answer(_, let ref, _), .moveBack(_, let ref, _):
            return ref.etag
        }
    }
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

    /// Hands the version an undo just gave an event to the older record whose write produced
    /// the version this undo read. If somebody else changed the event between those writes,
    /// the versions differ and the older record keeps its own check, so their change still
    /// stops the next undo.
    mutating func passVersion(_ tag: String, forEvent eventID: String, undoing: CalendarWriteRecord) {
        guard let readVersion = undoing.readVersions[eventID] else { return }
        // The last record is the one being undone; only older records can continue its chain.
        for index in records.indices.dropLast() {
            guard records[index].writtenVersion(for: eventID) == readVersion else { continue }
            records[index].steps = records[index].steps.map { step in
                step.ref.id == eventID ? step.passingVersion(tag) : step
            }
        }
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
