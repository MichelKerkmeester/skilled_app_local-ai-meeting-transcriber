// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Column Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
/// The words of the calendar column.
enum CalendarScreenColumnCopy {
    static let search = "Search shown events"
    static let searchPlaceholder = "Search events"
    static let newEvent = "New event"
    static let onThisMac = "On this Mac"
    static let defaultMark = "Default"
    static let makeDefault = "Make default for new events"
    static let readOnly = "Read only"
    static let shown = "Shown"
    static let hidden = "Hidden on this page"
    static let addAccount = "Add calendar account"
    static let loadingCalendars = "Reading calendars…"
    static let noCalendarsRead = "No calendars read yet"

    static func hide(_ name: String) -> String { "Hide \(name) on this page" }
    static func show(_ name: String) -> String { "Show \(name) on this page" }
}
