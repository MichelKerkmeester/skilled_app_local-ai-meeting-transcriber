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
    /// Off in Settings, Meetings; the page may still show it here.
    var isOffInSettings = false
    var isDefault = false
    var isReadOnly = false
}

/// One account's calendars, or the Mac's. A group with a note has no rows to show.
struct CalendarColumnGroup: Identifiable, Equatable {
    let id: String
    let title: String
    var rows: [CalendarColumnRow] = []
    var note: String? = nil
    /// The one button that mends the note, such as the access notice's.
    var actionTitle: String? = nil
}

/// What the column is built from.
struct CalendarColumnSources {
    var accounts: [CalendarAccount] = []
    var accountCalendars: [CalendarAccountCalendar] = []
    var macCalendars: [AvailableCalendar] = []
    /// Calendars turned off in Settings, which stand hidden here unless the page shows them.
    var disabledIDs: Set<String> = []
    var hiddenIDs: Set<String> = []
    /// Calendars the page shows although Settings turned them off.
    var shownIDs: Set<String> = []
    /// Read failures as the page names them, each starting with its account's address.
    var failures: [String] = []
    var isReading = false
    var storedDefaultID: String? = nil
    /// What macOS lets the app read, when no Mac calendar can be listed.
    var accessNotice: CalendarAccessNotice? = nil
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
                id: id, name: name, colorHex: colorHex,
                isHidden: !CalendarScreenPageCalendars.isShown(
                    calendarID: id, offInSettings: sources.disabledIDs,
                    hiddenByEye: sources.hiddenIDs, shownOnPage: sources.shownIDs),
                isOffInSettings: sources.disabledIDs.contains(id),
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
            // Every calendar is listed; one off in Settings stands hidden with the same eye.
            let rows = known.map { row($0.id, $0.displayName, $0.colorHex, readOnly: !$0.canWrite) }
            groups.append(CalendarColumnGroup(id: account.id, title: account.email, rows: rows))
        }
        let mac = sources.macCalendars
        let bySource = Dictionary(grouping: mac, by: \.sourceTitle)
        for source in bySource.keys.sorted() {
            let rows = (bySource[source] ?? [])
                .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
                .map { row($0.id, $0.title, $0.colorHex, readOnly: readOnlyMacTypes.contains($0.typeLabel)) }
            // One source needs no name of its own. Several are told apart by theirs.
            let title = bySource.count == 1 ? CalendarScreenColumnCopy.onThisMac : source
            groups.append(CalendarColumnGroup(id: "mac:" + source, title: title, rows: rows))
        }
        // Without calendar access no Mac calendar can be listed; the group says so with the
        // present words and the present button.
        if mac.isEmpty, let notice = sources.accessNotice {
            groups.append(CalendarColumnGroup(
                id: "mac:access", title: CalendarScreenColumnCopy.onThisMac,
                note: notice.message, actionTitle: notice.action))
        }
        return groups
    }

    /// The failure sentences a group note already names, so the notice under the head does not
    /// repeat them: a calendar that cannot be read names itself once.
    static func namedFailures(
        accounts: [CalendarAccount], accountCalendars: [CalendarAccountCalendar],
        failures: [String], isReading: Bool
    ) -> Set<String> {
        let sources = CalendarColumnSources(
            accounts: accounts, accountCalendars: accountCalendars,
            failures: failures, isReading: isReading)
        var named = Set<String>()
        for account in accounts where isListed(account) {
            guard accountCalendars.allSatisfy({ $0.accountID != account.id }) else { continue }
            let note = note(for: account, sources)
            let prefix = account.email + ": "
            if let failure = failures.first(where: {
                $0.hasPrefix(prefix) && String($0.dropFirst(prefix.count)) == note
            }) {
                named.insert(failure)
            }
        }
        return named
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

    /// The calendar a new event goes to by default, as the form's popup marks it: the stored
    /// choice while it can still take one, else the first target the list offers. `all` is every
    /// calendar a new event can go to, in the form's order. The form and the draft block's hue
    /// both read this rule, so they never disagree.
    static func defaultTarget(
        among all: [CalendarEventWriteTarget], sources: CalendarColumnSources
    ) -> CalendarEventWriteTarget? {
        let id = defaultCalendarID(sources)
        return all.first { $0.calendar.id == id } ?? all.first
    }

    /// Where the new event button puts its event: the next half hour, on the chosen day.
    static func newEvent(on day: Date, now: Date, sources: CalendarColumnSources) -> CalendarScreenDraft {
        let fresh = CalendarEventDraft.new(on: day, now: now)
        var draft = CalendarScreenDraft(slot: CalendarEditSlot(start: fresh.start, end: fresh.end))
        draft.target = target(sources)
        return draft
    }
}
