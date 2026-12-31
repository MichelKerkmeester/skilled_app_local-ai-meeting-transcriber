// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Strip And Month Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
/// The words of the all day strip and the month of the new Calendar page.
enum CalendarScreenStripMonthCopy {
    static let fold = "Fold all day events"
    static let unfold = "Show all day events"
    static let allDay = "All day"
    static let pastEvent = "past event"
    static let week = "Week"

    static func more(_ count: Int) -> String { "\(count) more" }

    static func events(_ count: Int) -> String { count == 1 ? "1 event" : "\(count) events" }

    static func pastCount(_ count: Int) -> String { "\(count) past" }

    static func allDayTitles(_ titles: [String]) -> String { "all day: \(titles.joined(separator: ", "))" }

    static func barLabel(title: String, span: String) -> String { "\(title), \(span)" }

    static func weekNumber(_ number: Int) -> String { "\(week) \(number)" }

    /// The spoken name of a free day cell in the strip, which a click turns into an all day draft.
    static func newAllDay(_ day: String) -> String { "New all day event, \(day)" }
}
