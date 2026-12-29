// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Grid Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
/// The words of the hour grid. Words the present page already says stay in `CalendarCopy`.
enum CalendarScreenGridCopy {
    static let recording = "Recording"
    static let recorded = "Recorded"
    static let declined = "Declined"
    static let notAnswered = "Not answered"
    static let newEvent = "New event"
    static let openDay = "Open day"

    static func range(_ start: String, _ end: String) -> String { "\(start)–\(end)" }

    static func openTasks(_ count: Int) -> String { count == 1 ? "1 open task" : "\(count) open tasks" }

    static func lastTime(_ summary: String) -> String { "Last time: \(summary)" }

    static func daySummary(count: Int, total: String) -> String {
        "\(CalendarCopy.Page.meetings(count)) · \(total)"
    }
}
