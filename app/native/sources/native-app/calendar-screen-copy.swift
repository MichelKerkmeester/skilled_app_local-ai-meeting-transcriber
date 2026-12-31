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

    static let todayLetter = "T"
    static func joinHelp(_ action: String, _ title: String) -> String { "\(action): \(title)" }
    static let newEvent = "New event"
    static let search = "Search calendar"
    static let shortcuts = "Keyboard shortcuts"
    static let openChosen = "Open the chosen event"
    static let joinNext = "Join the next meeting"
    static let chooseEarlier = "Choose the event before"
    static let chooseLater = "Choose the event after"
    static let chooseNext = "Choose the next event"
    static let choosePrevious = "Choose the previous event"
    static let dayBack = "Move a day back"
    static let dayOn = "Move a day on"
    static let openDay = "Open the day"

    static func earlier(_ minutes: Int) -> String { "Move \(minutes) minutes earlier" }
    static func later(_ minutes: Int) -> String { "Move \(minutes) minutes later" }
    static func shorter(_ minutes: Int) -> String { "End \(minutes) minutes sooner" }
    static func longer(_ minutes: Int) -> String { "End \(minutes) minutes later" }

    static func week(_ number: Int) -> String { "Week \(number)" }

    static func days(_ count: Int) -> String { "\(count) days" }
}
