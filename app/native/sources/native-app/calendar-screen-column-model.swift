// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Column Model
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// What the calendar column lists, which calendar new events go to and the slot the new event
// button asks for. No view and no provider read, so all of it can be checked alone.
import Foundation
import TranscriberCore

// MARK: - 1. DEFAULT CALENDAR
/// The calendar new events go to, when the person has chosen one.
enum CalendarScreenDefaultCalendar {
    static let key = "calendar.screen.defaultCalendar"

    static func stored(_ store: UserDefaults?) -> String? { store?.string(forKey: key) }

    static func store(_ id: String, in store: UserDefaults?) { store?.set(id, forKey: key) }
}

// MARK: - 2. ROWS
struct CalendarColumnRow: Identifiable, Equatable {
    let id: String
    let name: String
    let colorHex: String?
    var isHidden = false
    var isDefault = false
    var isReadOnly = false
}

/// One account's calendars, or the Mac's. A group with a note has no rows to show.
struct CalendarColumnGroup: Identifiable, Equatable {
    let id: String
    let title: String
    var rows: [CalendarColumnRow] = []
    var note: String? = nil
}

/// What the column is built from.
struct CalendarColumnSources {
    var accounts: [CalendarAccount] = []
    var accountCalendars: [CalendarAccountCalendar] = []
    var macCalendars: [AvailableCalendar] = []
    /// Calendars turned off in Settings, which the column does not list.
    var disabledIDs: Set<String> = []
    var hiddenIDs: Set<String> = []
    /// Read failures as the page names them, each starting with its account's address.
    var failures: [String] = []
    var isReading = false
    var storedDefaultID: String? = nil
}

// MARK: - 3. RULES
enum CalendarScreenColumnModel {
    /// Calendar types of the Mac that take no new event.
    private static let readOnlyMacTypes: Set<String> = ["Subscription", "Birthday"]

    private static func isListed(_ account: CalendarAccount) -> Bool {
        account.isEnabled && account.provider != .apple
    }

    static func groups(_ sources: CalendarColumnSources) -> [CalendarColumnGroup] {
        let defaultID = defaultCalendarID(sources)
        func row(_ id: String, _ name: String, _ colorHex: String?, readOnly: Bool) -> CalendarColumnRow {
            CalendarColumnRow(
                id: id, name: name, colorHex: colorHex, isHidden: sources.hiddenIDs.contains(id),
                isDefault: id == defaultID, isReadOnly: readOnly)
        }
        var groups: [CalendarColumnGroup] = []
        for account in sources.accounts where isListed(account) {
            let known = sources.accountCalendars.filter { $0.accountID == account.id }
            guard !known.isEmpty else {
                // A list that could not be read says why. It never shows as an empty list.
                groups.append(CalendarColumnGroup(id: account.id, title: account.email, note: note(for: account, sources)))
                continue
            }
            let rows = known.filter { !sources.disabledIDs.contains($0.id) }
                .map { row($0.id, $0.displayName, $0.colorHex, readOnly: !$0.canWrite) }
            if !rows.isEmpty { groups.append(CalendarColumnGroup(id: account.id, title: account.email, rows: rows)) }
        }
        let mac = sources.macCalendars.filter { !sources.disabledIDs.contains($0.id) }
        let bySource = Dictionary(grouping: mac, by: \.sourceTitle)
        for source in bySource.keys.sorted() {
            let rows = (bySource[source] ?? [])
                .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
                .map { row($0.id, $0.title, $0.colorHex, readOnly: readOnlyMacTypes.contains($0.typeLabel)) }
            // One source needs no name of its own. Several are told apart by theirs.
            let title = bySource.count == 1 ? CalendarScreenColumnCopy.onThisMac : source
            groups.append(CalendarColumnGroup(id: "mac:" + source, title: title, rows: rows))
        }
        return groups
    }

    private static func note(for account: CalendarAccount, _ sources: CalendarColumnSources) -> String {
        let prefix = account.email + ": "
        if let failure = sources.failures.first(where: { $0.hasPrefix(prefix) }) {
            return String(failure.dropFirst(prefix.count))
        }
        return sources.isReading ? CalendarScreenColumnCopy.loadingCalendars : CalendarScreenColumnCopy.noCalendarsRead
    }

    /// The Mac's calendars that take a new event.
    static func writableMac(_ sources: CalendarColumnSources) -> [AvailableCalendar] {
        sources.macCalendars.filter {
            !readOnlyMacTypes.contains($0.typeLabel) && !sources.disabledIDs.contains($0.id)
        }
    }

    /// The person's choice while it can still take an event. Until then the first account's
    /// primary calendar, and with no account the Mac's only calendar that takes events.
    static func defaultCalendarID(_ sources: CalendarColumnSources) -> String? {
        let accounts = sources.accounts.filter(isListed)
        let accountWritable = accounts.flatMap { account in
            sources.accountCalendars.filter { $0.accountID == account.id && $0.canWrite }
        }.filter { !sources.disabledIDs.contains($0.id) }
        let macWritable = writableMac(sources)
        let writable = accountWritable.map(\.id) + macWritable.map(\.id)
        if let stored = sources.storedDefaultID, writable.contains(stored) { return stored }
        if let primary = accountWritable.first(where: \.isPrimary) { return primary.id }
        return accountWritable.isEmpty && macWritable.count == 1 ? macWritable.first?.id : nil
    }

    /// The provider calendar a new event is written to. Nil for a Mac default, which the writer
    /// of the Mac's calendars picks up from the stored choice.
    static func target(_ sources: CalendarColumnSources) -> CalendarEventWriteTarget? {
        guard let id = defaultCalendarID(sources),
              let calendar = sources.accountCalendars.first(where: { $0.id == id }),
              let account = sources.accounts.first(where: { $0.id == calendar.accountID }) else { return nil }
        return CalendarEventWriteTarget(account: account, calendar: calendar)
    }

    /// Where the new event button puts its event: the next half hour, on the chosen day.
    static func newEvent(on day: Date, now: Date, sources: CalendarColumnSources) -> CalendarScreenDraft {
        let fresh = CalendarEventDraft.new(on: day, now: now)
        var draft = CalendarScreenDraft(slot: CalendarEditSlot(start: fresh.start, end: fresh.end))
        draft.target = target(sources)
        return draft
    }
}
