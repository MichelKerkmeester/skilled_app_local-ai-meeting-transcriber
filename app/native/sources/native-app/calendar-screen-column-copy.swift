// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Column Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
/// The words of the calendar column.
enum CalendarScreenColumnCopy {
    static let search = "Search shown events"
    static let searchPlaceholder = "Search events"
    static let onThisMac = "On this Mac"
    static let defaultMark = "Default"
    static let makeDefault = "Make default for new events"
    static let readOnly = "Read only"
    static let shown = "Shown"
    static let hidden = "Hidden on this page"
    /// Why a row stands hidden: Settings turned the calendar off, not the eye here.
    static let offInSettings = "Off in Settings"
    static let addAccount = "Add calendar account"
    static let loadingCalendars = "Reading calendars…"
    static let noCalendarsRead = "No calendars read yet"
    /// The page's own switch for timed events without a meeting link. The row's words are short
    /// so they stand on one line at every width; its help and spoken name say what it means.
    static let otherEvents = "Other events"
    static let eventsWithoutMeeting = "Events without a meeting"
    /// The same switch as a row of the Actions menu.
    static let showEventsWithoutMeeting = "Show events without a meeting"

    static func hide(_ name: String) -> String { "Hide \(name) on this page" }
    static func show(_ name: String) -> String { "Show \(name) on this page" }
    /// The quiet count of events the switch holds back in the shown range.
    static func hiddenCount(_ count: Int) -> String {
        count == 1 ? "1 event hidden" : "\(count) events hidden"
    }
}
