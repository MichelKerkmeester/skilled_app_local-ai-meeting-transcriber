// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Seams
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The contracts between the shell of the new Calendar page and its areas. An area reads the
// context it is handed, says what was chosen on the model and proposes changes to the gate. It
// writes to no provider itself.
import Foundation
import Observation
import SwiftUI
import TranscriberCore

// MARK: - 1. PREFERENCE
/// The new page is the page a person sees. The stored choice is honoured either way and an
/// unset key means on, so going back to the old page stays possible with a stored false.
enum CalendarScreenPreference {
    static let key = "calendar.screen.enabled"

    static func isOn(_ store: UserDefaults = .standard) -> Bool { store.object(forKey: key) == nil || store.bool(forKey: key) }
}

// MARK: - 2. SHOWN SPAN
/// What the view menu shows. `days` is a run of that many days from the chosen one.
enum CalendarScreenMode: Equatable, Hashable {
    case day, week, month
    case days(Int)

    /// How many day columns the mode wants, before the width takes some away.
    var wantedDays: Int {
        switch self {
        case .day: 1
        case .week: 7
        case .month: 7
        case .days(let count): min(max(count, 1), 9)
        }
    }

    /// The nearest segment of the present page, whose key rules the new page shares.
    var keySegment: CalendarPageSegment {
        switch self {
        case .day: .day
        case .week, .days: .week
        case .month: .month
        }
    }
}

/// The days the grid and the strip draw, and the range that is read for them. The range does
/// not depend on the width, so a resize never reads again.
struct CalendarScreenSpan: Equatable {
    let mode: CalendarScreenMode
    /// The day the page stands on, at its start.
    let anchor: Date
    /// The day columns, first to last. A month holds every day of its grid.
    let days: [Date]
    let range: DateInterval

    static func readRange(mode: CalendarScreenMode, anchor: Date, calendar: Calendar) -> DateInterval {
        let day = calendar.startOfDay(for: anchor)
        func after(_ count: Int, from start: Date) -> Date {
            calendar.date(byAdding: .day, value: count, to: start) ?? start.addingTimeInterval(Double(count) * 86_400)
        }
        switch mode {
        case .day:
            return DateInterval(start: day, end: after(1, from: day))
        case .days:
            return DateInterval(start: day, end: after(mode.wantedDays, from: day))
        case .week:
            let start = CalendarPageModel.weekStart(of: day, calendar: calendar)
            return DateInterval(start: start, end: after(7, from: start))
        case .month:
            let month = TranscriberCalendarLogic.startOfMonth(day, calendar: calendar)
            let cells = TranscriberCalendarLogic.cells(
                for: month, selected: day, today: day, calendar: calendar, fillsAdjacentDays: true)
            let start = cells.first?.date ?? month
            return DateInterval(start: start, end: after(1, from: cells.last?.date ?? month))
        }
    }

    /// `gridWidth` is the room of the grid with its hour gutter, in unzoomed points. A day
    /// column never gets narrower than the least width: fewer days show, and the chosen day
    /// stays among them.
    static func make(mode: CalendarScreenMode, anchor: Date, gridWidth: Double, calendar: Calendar) -> CalendarScreenSpan {
        let day = calendar.startOfDay(for: anchor)
        let range = readRange(mode: mode, anchor: day, calendar: calendar)
        var all: [Date] = []
        var next = range.start
        while next < range.end {
            all.append(next)
            guard let following = calendar.date(byAdding: .day, value: 1, to: next) else { break }
            next = following
        }
        guard mode != .month else { return CalendarScreenSpan(mode: mode, anchor: day, days: all, range: range) }
        let count = CalendarDayColumns.count(
            width: gridWidth, gutter: Double(CalendarScreenLayout.gutter), wanted: all.count)
        let chosen = all.firstIndex { calendar.isDate($0, inSameDayAs: day) } ?? 0
        let first = max(0, min(chosen - count + 1, all.count - count))
        return CalendarScreenSpan(mode: mode, anchor: day, days: Array(all[first..<(first + count)]), range: range)
    }
}

// MARK: - 3. DATA
/// Everything read for the shown range. Calendars hidden on this page are already left out.
struct CalendarScreenData {
    var inputs = CalendarPageInputs()
    var allDayEvents: [UnifiedCalendarEvent] = []
    /// The recorded meetings and the account events land apart. A day may only be called empty
    /// once both have.
    var recordedLanded = false
    var eventsLanded = false

    var isLoading: Bool { !recordedLanded || !eventsLanded }

    func hiding(calendarIDs: Set<String>) -> CalendarScreenData {
        guard !calendarIDs.isEmpty else { return self }
        var copy = self
        copy.inputs.events = UnifiedCalendarEvent.filter(inputs.events, disabledCalendarIDs: calendarIDs)
        copy.allDayEvents = UnifiedCalendarEvent.filter(allDayEvents, disabledCalendarIDs: calendarIDs)
        return copy
    }
}

// MARK: - 4. CHOSEN ITEM AND PANEL
/// A new event that has no provider copy yet, as the form in the panel fills it.
struct CalendarScreenDraft: Equatable {
    var event: CalendarEventDraft
    var target: CalendarEventWriteTarget? = nil
    /// The folder the recording of this event is to be filed in.
    var folderID: Int64? = nil
    /// The event being edited. Nil while a new one is made.
    var original: UnifiedCalendarEvent? = nil
    /// The person chose a folder, or took it off.
    var setsFolder = false
    /// The proposal the form last sent, so the gate can close the form it came from.
    var saving: UUID? = nil

    init(slot: CalendarEditSlot) {
        var draft = CalendarEventDraft()
        draft.start = slot.start
        draft.end = slot.end
        draft.isAllDay = slot.isAllDay
        event = draft
    }
}

/// What the right panel shows, which is also what stands chosen.
enum CalendarScreenPanelContent: Equatable {
    case idle
    /// A recorded meeting or a coming event, by the id the page model gives its blocks.
    case block(TodayCardID)
    /// The list of one day, as the month chooses it.
    case day(Date)
    case draft(CalendarScreenDraft)
}

// MARK: - 5. BLOCK TINTS
/// The strengths every area that draws an event takes, so a block, a bar and a month entry of
/// one state look alike.
enum CalendarScreenTint {
    /// The share of the calendar's hue under a block. A block in the hand goes before an open
    /// invitation, and that before the past.
    static func fill(isPast: Bool, isActive: Bool = false, isPending: Bool = false) -> Double {
        if isActive { return TranscriberTheme.eventTintActive }
        if isPending { return TranscriberTheme.eventTintPending }
        return isPast ? TranscriberTheme.eventTintPast : TranscriberTheme.eventTint
    }

    /// The strength of the bar at the left of a block.
    static func bar(isPast: Bool) -> Double { isPast ? TranscriberTheme.eventBarPast : 1 }
}

// MARK: - 6. EDIT PROPOSAL AND GATE
/// Where an event stands in time.
struct CalendarEditSlot: Equatable {
    var start: Date
    var end: Date
    var isAllDay = false
}

enum CalendarEditKind: Equatable {
    case create, move, resize, edit, delete, answer
}

/// A change someone asked for. Nothing has been written while it is a proposal.
struct CalendarEditProposal: Equatable, Identifiable {
    let id: UUID
    var kind: CalendarEditKind
    /// Nil for an event that does not exist yet.
    var event: UnifiedCalendarEvent?
    var old: CalendarEditSlot?
    var new: CalendarEditSlot?
    /// The event stays where it was and a copy lands in the new slot.
    var isCopy: Bool
    /// The form's fields for a create or an edit.
    var draft: CalendarEventDraft?
    var target: CalendarEventWriteTarget?
    var folderID: Int64?
    /// True when `folderID` is a choice to keep, also when it is nil.
    var setsFolder = false
    var response: CalendarEventResponse?

    init(
        kind: CalendarEditKind, event: UnifiedCalendarEvent? = nil, old: CalendarEditSlot? = nil,
        new: CalendarEditSlot? = nil, isCopy: Bool = false, draft: CalendarEventDraft? = nil,
        target: CalendarEventWriteTarget? = nil, folderID: Int64? = nil,
        response: CalendarEventResponse? = nil, setsFolder: Bool = false, id: UUID = UUID()
    ) {
        self.id = id
        self.kind = kind
        self.event = event
        self.old = old
        self.new = new
        self.isCopy = isCopy
        self.draft = draft
        self.target = target
        self.folderID = folderID
        self.response = response
        self.setsFolder = setsFolder
    }
}

/// The only way from a proposal to a write. What it holds open shows in the model's `pending`,
/// so the grid can draw a block where it was asked to go and put it back when that is dropped.
@MainActor
protocol CalendarCommitGate: AnyObject {
    func submit(_ proposal: CalendarEditProposal)
    /// Takes back the last write.
    func undo()
}

// MARK: - 7. MODEL
/// The state of the shown page that the areas share.
@Observable
@MainActor
final class CalendarScreenModel {
    static let hiddenCalendarsKey = "calendar.screen.hiddenCalendars"
    static let columnHiddenKey = "calendar.screen.columnHidden"
    static let panelHiddenKey = "calendar.screen.panelHidden"
    static let stripFoldedKey = "calendar.screen.stripFolded"

    var mode: CalendarScreenMode = .week
    private(set) var panelContent: CalendarScreenPanelContent = .idle
    /// The person's own press on the panel button. Nil lets the room and the choice decide.
    private(set) var panelRequest: Bool? = nil
    /// The person hid the calendar column, which stays so until they show it again.
    private(set) var isColumnHidden: Bool
    /// The person hid the panel, so it opens only for a chosen item and closes after it.
    @ObservationIgnored private var panelRestsHidden: Bool
    /// The calendar column opened over the grid of a window too narrow to keep it.
    var isColumnOpen = false
    /// The month picker opened from the title.
    var isPickerOpen = false {
        didSet { if !isPickerOpen { pickerDay = nil } }
    }
    /// The day the arrows stand on in the open picker. Nil is the shown day.
    var pickerDay: Date? = nil
    /// A key asked for the column's search, which takes it as soon as the column stands.
    var wantsSearch = false
    /// The all day strip is folded to a row of counts, which stays so.
    private(set) var isStripFolded: Bool
    /// What the column's search holds, for the grid to mark.
    var searchText = ""
    /// Calendars the eye hides on this page only.
    private(set) var hiddenCalendarIDs: Set<String>
    /// Proposals the gate holds open.
    var pending: [CalendarEditProposal] = []
    /// The drag in hand. Only its drawing layer follows it, so no area draws again as it moves.
    @ObservationIgnored let drag = CalendarScreenDragSession()
    /// Counts the asks to read the range again, after a write.
    private(set) var reloadToken = 0
    /// Counts the presses on Today, so the grid brings the present time back into view.
    private(set) var todayRequests = 0
    @ObservationIgnored private let store: UserDefaults?

    /// A nil store keeps the hidden calendars in memory, for tests and pictures.
    init(store: UserDefaults? = .standard) {
        self.store = store
        hiddenCalendarIDs = Set(store?.stringArray(forKey: Self.hiddenCalendarsKey) ?? [])
        isColumnHidden = store?.bool(forKey: Self.columnHiddenKey) ?? false
        panelRestsHidden = store?.bool(forKey: Self.panelHiddenKey) ?? false
        panelRequest = panelRestsHidden ? false : nil
        isStripFolded = store?.bool(forKey: Self.stripFoldedKey) ?? false
    }

    func setStripFolded(_ folded: Bool) {
        isStripFolded = folded
        store?.set(folded, forKey: Self.stripFoldedKey)
    }

    var chosenBlockID: TodayCardID? {
        if case .block(let id) = panelContent { return id }
        return nil
    }

    /// Puts an item in the panel and opens it, also after the person had hidden it.
    func choose(_ content: CalendarScreenPanelContent) {
        panelContent = content
        panelRequest = nil
        isPickerOpen = false
    }

    /// Keeps what the form holds, without reopening the panel.
    func updateDraft(_ draft: CalendarScreenDraft) {
        if case .draft = panelContent { panelContent = .draft(draft) }
    }

    func startDraft(in slot: CalendarEditSlot) {
        choose(.draft(CalendarScreenDraft(slot: slot)))
    }

    /// Back to the idle panel. A panel that stood open only for the choice closes by itself.
    func clearChoice() {
        panelContent = .idle
        if panelRestsHidden { panelRequest = false }
    }

    /// Leaving a form of an event goes back to that event, and leaving anything else clears.
    func dismissChoice() {
        if case .draft(let draft) = panelContent, let event = draft.original {
            panelContent = .block(.event(CalendarAnswers.key(event)))
        } else {
            clearChoice()
        }
    }

    var holdsDraft: Bool {
        if case .draft = panelContent { return true }
        return false
    }

    func showPanel() {
        panelRequest = true
        rememberPanel(hidden: false)
    }

    /// Hides the panel and forgets its item. Over a narrow page that only uncovers the grid, so
    /// `remembers` is false there and a wide page keeps its panel.
    func hidePanel(remembers: Bool = true) {
        panelContent = .idle
        panelRequest = false
        if remembers { rememberPanel(hidden: true) }
    }

    private func rememberPanel(hidden: Bool) {
        panelRestsHidden = hidden
        store?.set(hidden, forKey: Self.panelHiddenKey)
    }

    func setColumnHidden(_ hidden: Bool) {
        isColumnHidden = hidden
        store?.set(hidden, forKey: Self.columnHiddenKey)
    }

    func setCalendar(_ id: String, hidden: Bool) {
        if hidden {
            hiddenCalendarIDs.insert(id)
        } else {
            hiddenCalendarIDs.remove(id)
        }
        store?.set(hiddenCalendarIDs.sorted(), forKey: Self.hiddenCalendarsKey)
    }

    func reload() {
        reloadToken += 1
    }

    func askForToday() {
        todayRequests += 1
    }
}

// MARK: - 8. CONTEXT
/// What every area is handed on each pass.
struct CalendarScreenContext {
    let appState: AppState
    let controller: TranscriberController
    let model: CalendarScreenModel
    let gate: any CalendarCommitGate
    let span: CalendarScreenSpan
    let data: CalendarScreenData
    let now: Date
    var calendar: Calendar = .current
    /// How the page stands, for the keys that show and hide its sides.
    var columnFolds = false
    var panelShows = false
    var panelCovers = false
}

// MARK: - 9. PICTURE INPUT
private struct CalendarScreenAllDayKey: EnvironmentKey {
    static let defaultValue: [UnifiedCalendarEvent] = []
}

extension EnvironmentValues {
    /// The invented all day events of a fixture render. The running app never sets it.
    var calendarScreenAllDayEvents: [UnifiedCalendarEvent] {
        get { self[CalendarScreenAllDayKey.self] }
        set { self[CalendarScreenAllDayKey.self] = newValue }
    }
}
