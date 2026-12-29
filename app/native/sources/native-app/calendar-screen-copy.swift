// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
/// The words of the new Calendar page's frame. Words the present page already says stay in
/// `CalendarCopy`.
enum CalendarScreenCopy {
    static let ask = "Ask"
    static let actions = "Actions"
    static let day = "Day"
    static let week = "Week"
    static let month = "Month"
    static let showPanel = "Show details panel"
    static let hidePanel = "Hide details panel"
    static let showColumn = "Show calendar column"
    static let hideColumn = "Hide calendar column"
    static let columnWidth = "Calendar column width"
    static let columnAreaLabel = "Calendar column"
    static let panelAreaLabel = "Details panel"

    static func week(_ number: Int) -> String { "Week \(number)" }

    static func days(_ count: Int) -> String { "\(count) days" }
}
