// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Event Folder
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The folder chosen ahead of time for the recording of an event, kept in the library by event
// and by series. A choice for one occurrence goes before the choice of its series.
import Foundation
import TranscriberCore

enum CalendarEventFolder {
    static func seriesKey(_ occurrence: CalendarOccurrenceReference) -> String? {
        guard let series = occurrence.seriesID else { return nil }
        let parts = [occurrence.calendarID ?? "", series].map { Data($0.utf8).base64EncodedString() }
        return "v1|series|\(occurrence.provider.rawValue)|\(parts[0])|\(parts[1])"
    }

    static func folderID(for occurrence: CalendarOccurrenceReference?, store: DictationStore) -> Int64? {
        guard let occurrence else { return nil }
        for key in [occurrence.identityKey, seriesKey(occurrence)].compactMap({ $0 }) {
            // A row with no folder is a choice too: this occurrence is filed nowhere.
            if let choice = try? store.calendarFolderChoice(key: key) { return choice.folderID }
        }
        return nil
    }

    /// Keeps a choice. Nil takes it back, except on one occurrence of a series that has a folder,
    /// which then keeps "no folder" of its own.
    static func choose(
        _ folderID: Int64?, for occurrence: CalendarOccurrenceReference, wholeSeries: Bool, store: DictationStore
    ) {
        let own = occurrence.identityKey
        let series = seriesKey(occurrence)
        if let series, wholeSeries {
            try? store.setCalendarFolderChoice(key: series, folderID: folderID)
            try? store.removeCalendarFolderChoice(key: own)
            return
        }
        let seriesHasFolder = series.flatMap { try? store.calendarFolderChoice(key: $0) } != nil
        if folderID == nil, !seriesHasFolder {
            try? store.removeCalendarFolderChoice(key: own)
        } else {
            try? store.setCalendarFolderChoice(key: own, folderID: folderID)
        }
    }

    /// Carries the choices along when an event lives on under another id or calendar. The old
    /// rows stay, so a way back finds them again.
    static func follow(
        from old: CalendarOccurrenceReference, to new: CalendarOccurrenceReference, store: DictationStore
    ) {
        try? store.copyCalendarFolderChoice(from: old.identityKey, to: new.identityKey)
        if let from = seriesKey(old), let to = seriesKey(new) {
            try? store.copyCalendarFolderChoice(from: from, to: to)
        }
    }
}
