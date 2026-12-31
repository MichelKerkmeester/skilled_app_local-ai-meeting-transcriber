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

// MARK: - 1. SHOWN SPAN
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

// MARK: - 2. DATA
/// Everything read for the shown range. Calendars hidden on this page are already left out.
struct CalendarScreenData {
    var inputs = CalendarPageInputs()
    var allDayEvents: [UnifiedCalendarEvent] = []
    /// Timed events of the shown calendars the page's switch held back, once copies are merged.
    var hiddenEventCount = 0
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

// MARK: - 3. CHOSEN ITEM AND PANEL
/// A new event that has no provider copy yet, as the form in the panel fills it.
struct CalendarScreenDraft: Equatable {
    var event: CalendarEventDraft
    /// The slot the draft was made in, so a drop can tell an untouched new draft from a filled one.
    let slot: CalendarEditSlot
    var target: CalendarEventWriteTarget? = nil
    /// The person chose the calendar in the form. A target set at creation is the default the
    /// form would use anyway, so it is not work a drop would lose.
    var choosesTarget = false
    /// The folder the recording of this event is to be filed in.
    var folderID: Int64? = nil
    /// The event being edited. Nil while a new one is made.
    var original: UnifiedCalendarEvent? = nil
    /// The person chose a folder, or took it off.
    var setsFolder = false
    /// The proposal the form last sent, so the gate can close the form it came from.
    var saving: UUID? = nil
    /// The field text the model reads before every decision, so a trigger never waits for a
    /// later drawing to hand it over.
    var typedDates = CalendarTypedDates()
    var lengthEdit: String? = nil
    var guestText = ""

    init(slot: CalendarEditSlot) {
        self.slot = slot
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

// MARK: - 3b. THE WORK A DRAFT HOLDS
/// Whether dropping a draft would lose work the person put into it. An untouched new draft goes
/// away without a word; anything typed or chosen in the form asks first, and so does a change to
/// an existing event.
@MainActor
enum CalendarScreenDraftRule {
    /// Text in the fields themselves, including a guest address not added yet.
    static func fieldText(_ draft: CalendarScreenDraft) -> Bool {
        if !draft.guestText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return true }
        if draft.lengthEdit?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false { return true }
        let typed = draft.typedDates
        return typed.startDay != nil || typed.endDay != nil || typed.startTime != nil || typed.endTime != nil
    }

    static func holdsWork(_ draft: CalendarScreenDraft) -> Bool {
        // Text still in a field counts as work, even before the draft holds it.
        if fieldText(draft) { return true }
        if let original = draft.original {
            if draft.setsFolder { return true }
            if let target = draft.target, target.calendar.id != original.calendarID { return true }
            return !CalendarWriter.changedFields(draft.event, from: original).isEmpty
        }
        let event = draft.event
        if !event.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return true }
        if !event.notes.isEmpty || !event.location.isEmpty { return true }
        if !(event.guests ?? []).isEmpty { return true }
        if event.repeats != .unchanged { return true }
        if event.availability != nil || event.isPrivate != nil { return true }
        if !(event.reminders ?? []).isEmpty { return true }
        if event.addMeet { return true }
        if event.timeZone != nil { return true }
        if event.eventType != nil { return true }
        if draft.choosesTarget || draft.setsFolder || draft.folderID != nil { return true }
        // The times count as typed once they leave the slot the draft was made in.
        if event.isAllDay != draft.slot.isAllDay || event.start != draft.slot.start || event.end != draft.slot.end {
            return true
        }
        return false
    }
}

// MARK: - 4. BLOCK TINTS
/// The strengths every area that draws an event takes, so a block, a bar and a month entry of
/// one state look alike.
enum CalendarScreenTint {
    /// The share of the calendar's hue under a block. A block in the hand goes before an open
    /// invitation, and that before the past. An event no meeting stands behind reads one step
    /// quieter than a meeting, at the past strength, while it is not past itself.
    static func fill(isPast: Bool, isActive: Bool = false, isPending: Bool = false, isPlainEvent: Bool = false) -> Double {
        if isActive { return TranscriberTheme.eventTintActive }
        if isPending { return TranscriberTheme.eventTintPending }
        if isPlainEvent && !isPast { return TranscriberTheme.eventTintPast }
        return isPast ? TranscriberTheme.eventTintPast : TranscriberTheme.eventTint
    }

    /// The strength of the bar at the left of a block.
    static func bar(isPast: Bool, isPlainEvent: Bool = false) -> Double {
        isPast || isPlainEvent ? TranscriberTheme.eventBarPast : 1
    }
}

// MARK: - 5. EDIT PROPOSAL AND GATE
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
    /// The form's explicit mail answer. Nil keeps the question for every other kind of proposal.
    var mailChoice: Bool? = nil

    init(
        kind: CalendarEditKind, event: UnifiedCalendarEvent? = nil, old: CalendarEditSlot? = nil,
        new: CalendarEditSlot? = nil, isCopy: Bool = false, draft: CalendarEventDraft? = nil,
        target: CalendarEventWriteTarget? = nil, folderID: Int64? = nil,
        response: CalendarEventResponse? = nil, setsFolder: Bool = false,
        mailChoice: Bool? = nil, id: UUID = UUID()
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
        self.mailChoice = mailChoice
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

// MARK: - 6. MODEL
/// Where a trigger takes the page after the draft is saved, closed or discarded. The gate holds
/// this destination while a write runs or a question stands; a failed write keeps it for Try again.
enum CalendarScreenDestination: Equatable {
    case choose(CalendarScreenPanelContent)
    case dismiss(CalendarScreenPanelContent)
    case clear
    case hidePanel(remembers: Bool)
    case day(Date)
    case today(Date)
    /// One day press that also opens the day mode or chooses the day list, held as one destination.
    case openDay(Date)
    case chooseDay(Date)
    case mode(CalendarScreenMode)
    case page(DashboardTab)
    case quit
}

/// The field a refused decision puts the caret back in.
enum CalendarScreenFocusField: Equatable {
    case title, startDate, endDate, startTime, endTime, length, guests
}

/// The state of the shown page that the areas share.
@Observable
@MainActor
final class CalendarScreenModel {
    static let hiddenCalendarsKey = "calendar.screen.hiddenCalendars"
    static let shownCalendarsKey = "calendar.screen.shownCalendars"
    static let eventsWithoutMeetingKey = "calendar.screen.eventsWithoutMeeting"
    static let columnHiddenKey = "calendar.screen.columnHidden"
    static let panelHiddenKey = "calendar.screen.panelHidden"
    static let stripFoldedKey = "calendar.screen.stripFolded"

    var mode: CalendarScreenMode = .week
    private(set) var panelContent: CalendarScreenPanelContent = .idle
    /// The two-choice question before work is discarded. The gate owns every question that can
    /// write; this one only keeps or discards the draft.
    private(set) var discardQuestion: CalendarQuestion? = nil
    /// Counts the presses on the standing draft's own block, so the form puts the caret back in
    /// its title.
    private(set) var titleFocusRequests = 0
    @ObservationIgnored private var pendingDestination: CalendarScreenDestination? = nil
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
    /// Calendars the page shows although Settings turned them off. This list wins over both
    /// others, so a shown calendar is read whatever else stands.
    private(set) var shownCalendarIDs: Set<String>
    /// Whether the page also shows timed events without a meeting link. The page's own stored
    /// choice; the link setting in Settings keeps its meaning for the other readers.
    private(set) var showsEventsWithoutMeeting: Bool
    /// The keys of events made or changed in this app, which always show on the page.
    private(set) var keptEventKeys: Set<String>
    /// Proposals the gate holds open.
    var pending: [CalendarEditProposal] = []
    /// The drag in hand. Only its drawing layer follows it, so no area draws again as it moves.
    @ObservationIgnored let drag = CalendarScreenDragSession()
    /// Counts the asks to read the range again, after a write.
    private(set) var reloadToken = 0
    /// Counts the presses on Today, so the grid brings the present time back into view.
    private(set) var todayRequests = 0
    /// The invalid field a decision refused to leave, and the notice that explains it.
    private(set) var validationProblem: CalendarScreenFormModel.Problem? = nil
    private(set) var focusField: CalendarScreenFocusField? = nil
    private(set) var focusRequest = 0
    @ObservationIgnored private let store: UserDefaults?
    @ObservationIgnored private weak var commit: CalendarScreenCommit?

    /// A nil store keeps the hidden calendars in memory, for tests and pictures.
    /// `linksOnlySetting` is the link setting of Settings, read once at init: while the page's
    /// own switch key is unset, a person who turned that setting off starts with the switch on,
    /// so their page keeps showing what it showed.
    init(store: UserDefaults? = .standard, linksOnlySetting: Bool? = nil) {
        self.store = store
        hiddenCalendarIDs = Set(store?.stringArray(forKey: Self.hiddenCalendarsKey) ?? [])
        shownCalendarIDs = Set(store?.stringArray(forKey: Self.shownCalendarsKey) ?? [])
        if let stored = store?.object(forKey: Self.eventsWithoutMeetingKey) as? Bool {
            showsEventsWithoutMeeting = stored
        } else {
            showsEventsWithoutMeeting = linksOnlySetting.map { !$0 } ?? false
        }
        keptEventKeys = CalendarScreenKeptEvents.keptKeys(store, now: Date())
        isColumnHidden = store?.bool(forKey: Self.columnHiddenKey) ?? false
        panelRestsHidden = store?.bool(forKey: Self.panelHiddenKey) ?? false
        panelRequest = panelRestsHidden ? false : nil
        isStripFolded = store?.bool(forKey: Self.stripFoldedKey) ?? false
    }

    func attach(_ commit: CalendarScreenCommit) {
        self.commit = commit
    }

    func setStripFolded(_ folded: Bool) {
        isStripFolded = folded
        store?.set(folded, forKey: Self.stripFoldedKey)
    }

    /// The recently chosen zones, through the page's own store, never the real settings: a
    /// model with no store keeps them in memory, so a test or a picture touches no settings.
    func recentZones(macZone: TimeZone) -> [TimeZone] {
        CalendarScreenFormModel.recentZones(in: store, macZone: macZone)
    }

    /// Remembers a chosen zone at the front of the recent list, in the page's own store.
    func rememberZone(_ zone: TimeZone, macZone: TimeZone) {
        CalendarScreenFormModel.rememberZone(zone, macZone: macZone, in: store)
    }

    var chosenBlockID: TodayCardID? {
        if case .block(let id) = panelContent { return id }
        return nil
    }

    /// The draft the panel holds, when it holds one.
    var standingDraft: CalendarScreenDraft? {
        if case .draft(let draft) = panelContent { return draft }
        return nil
    }

    /// Takes readable field text into the draft before a rule reads it. Invalid text stays in
    /// place and names the problem, so the decision keeps the form instead of dropping it.
    static func resolved(_ draft: CalendarScreenDraft) -> (
        draft: CalendarScreenDraft, problem: CalendarScreenFormModel.Problem?
    ) {
        var resolved = draft
        var problem: CalendarScreenFormModel.Problem?
        // Typed clocks read in the zone of the draft, the zone the form showed them in.
        let calendar = CalendarScreenFormModel.calendar(for: draft.event)
        if let text = draft.lengthEdit {
            let cleaned = text.trimmingCharacters(in: .whitespacesAndNewlines)
            if cleaned.isEmpty {
                resolved.lengthEdit = nil
            } else if let seconds = CalendarScreenFormModel.parseLength(cleaned) {
                resolved.event.end = resolved.event.start.addingTimeInterval(seconds)
                resolved.lengthEdit = nil
            } else {
                problem = .unreadable
            }
        }
        switch CalendarScreenFormModel.typedIn(resolved.event, draft.typedDates, calendar: calendar) {
        case .success(let event):
            resolved.event = event
            resolved.typedDates = CalendarTypedDates()
        case .failure(let found):
            problem = found
        }
        return (resolved, problem)
    }

    /// The one gathering of save state. Rendering reads it for the foot; `trigger` is the only
    /// caller that turns it into a decision.
    func saveState(for draft: CalendarScreenDraft) -> CalendarSaveState {
        let resolved = Self.resolved(draft)
        let ready = resolved.draft
        let guestText = ready.guestText.trimmingCharacters(in: .whitespacesAndNewlines)
        let originalGuests = ready.original.map { CalendarScreenCommit.hasGuests($0) } ?? false
        return CalendarSaveState(
            isNew: ready.original == nil,
            hasGuests: !CalendarScreenGuestModel.shown(ready).isEmpty || originalGuests,
            hasTitle: !ready.event.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
            hasUnreadText: resolved.problem != nil,
            hasUnaddedGuest: !guestText.isEmpty,
            isWriteRunning: commit?.isWriting ?? false,
            holdsWork: CalendarScreenDraftRule.holdsWork(ready))
    }

    /// Every trigger goes through this one decision. With `performsDestination` false, an
    /// AppState didSet keeps its own assignment only for an immediate drop or close; a write or
    /// question holds the destination in the gate instead.
    @discardableResult
    func trigger(
        _ trigger: CalendarSaveTrigger, destination: CalendarScreenDestination? = nil,
        performsDestination: Bool = true
    ) -> CalendarSaveDecision {
        guard let draft = standingDraft else {
            if performsDestination, let destination { perform(destination) }
            return .drop
        }
        let decision = CalendarScreenSaveRule.decide(trigger: trigger, state: saveState(for: draft))
        if let commit {
            commit.trigger(
                trigger, decision: decision, draft: draft, destination: destination,
                performsDestination: performsDestination)
        } else {
            withoutGate(decision, destination: destination, performsDestination: performsDestination)
        }
        if decision == .stay { showValidation(for: draft) }
        return decision
    }

    /// A model without a gate can still close or ask, but it never pretends to write. This keeps
    /// pure model fixtures safe; the running page always has a gate.
    private func withoutGate(
        _ decision: CalendarSaveDecision, destination: CalendarScreenDestination?, performsDestination: Bool
    ) {
        switch decision {
        case .drop, .close:
            closeWithoutWrite(destination: destination, performsDestination: performsDestination)
        case .askDiscard, .askLeave, .save, .send, .revert:
            // There is no write door in a model-only fixture. Keep the work behind the same
            // shared discard question rather than losing it or claiming a save.
            askDiscard(destination: destination)
        case .stay, .wait:
            break
        }
    }

    private func closeWithoutWrite(destination: CalendarScreenDestination?, performsDestination: Bool) {
        guard case .draft(let draft) = panelContent else { return }
        if let destination {
            closeForm(onto: .idle)
            if performsDestination { perform(destination) }
        } else if let original = draft.original {
            closeForm(onto: .block(.event(CalendarAnswers.key(original))))
        } else {
            closeForm(onto: .idle)
        }
    }

    private func showValidation(for draft: CalendarScreenDraft) {
        let resolved = Self.resolved(draft)
        validationProblem = resolved.problem
        let guestText = draft.guestText.trimmingCharacters(in: .whitespacesAndNewlines)
        let field: CalendarScreenFocusField?
        if draft.event.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            field = .title
        } else if !guestText.isEmpty {
            field = .guests
        } else if let length = draft.lengthEdit,
                  !length.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                  CalendarScreenFormModel.parseLength(length) == nil {
            field = .length
        } else if draft.typedDates.startDay == .unreadable {
            field = .startDate
        } else if draft.typedDates.endDay == .unreadable {
            field = .endDate
        } else if draft.typedDates.startTime == .unreadable {
            field = .startTime
        } else if draft.typedDates.endTime == .unreadable {
            field = .endTime
        } else if resolved.problem == .endsTooEarly {
            field = draft.typedDates.endDay != nil ? .endDate : .endTime
        } else {
            field = nil
        }
        guard let field else { return }
        focusField = field
        focusRequest += 1
    }

    /// Puts an item in the panel and opens it, also after the person had hidden it. Pointer
    /// choices are click-away triggers; keyboard callers can name `chooseOther` explicitly.
    func choose(_ content: CalendarScreenPanelContent, trigger: CalendarSaveTrigger = .clickAway) {
        // The standing draft chosen again keeps its form.
        if case .draft(let next) = content, let standing = standingDraft, next == standing {
            panelRequest = nil
            isPickerOpen = false
            return
        }
        self.trigger(trigger, destination: .choose(content))
    }

    func chooseMode(_ mode: CalendarScreenMode) {
        guard mode != self.mode else { return }
        trigger(.chooseOther, destination: .mode(mode))
    }

    /// Keeps what the form holds, without reopening the panel.
    func updateDraft(_ draft: CalendarScreenDraft) {
        guard case .draft(let current) = panelContent else { return }
        if current != draft { validationProblem = nil }
        panelContent = .draft(draft)
    }

    /// A person's edit to the standing draft. A write that failed belongs to the draft it was
    /// made from: an edit ends that try, and only a try that may have landed keeps its id, so a
    /// later write looks for the event under it before making anything.
    func editDraft(_ edit: (inout CalendarScreenDraft) -> Void) {
        guard case .draft(let current) = panelContent else { return }
        var next = current
        edit(&next)
        // A quiet type takes no guests and no Meet, so choosing it clears them in the same
        // change, with the typed guest text that would block every save while its row is hidden.
        if next.event.eventType != current.event.eventType,
           CalendarScreenFormModel.isQuietType(next.event.eventType) {
            next.event.guests = []
            next.event.addMeet = false
            next.guestText = ""
        }
        guard next != current else { return }
        if let failure = commit?.failure, failure.proposalID == current.saving {
            if !failure.mayHaveLanded { next.saving = nil }
            commit?.dismissFailure()
        }
        validationProblem = nil
        panelContent = .draft(next)
    }

    func startDraft(in slot: CalendarEditSlot) {
        choose(.draft(CalendarScreenDraft(slot: slot)))
    }

    /// Back to the idle panel. A panel that stood open only for the choice closes by itself.
    func clearChoice() {
        trigger(.leave, destination: .clear)
    }

    /// Leaving a form of an event goes back to that event, and leaving anything else clears.
    func dismissChoice() {
        if case .draft(let draft) = panelContent, let event = draft.original {
            trigger(.escape, destination: .dismiss(.block(.event(CalendarAnswers.key(event)))))
        } else {
            trigger(.escape, destination: .clear)
        }
    }

    /// A press on the block of the standing draft: the form stays and the caret returns to its
    /// title, so the second click of a double click on free time makes what one click makes.
    func pressDraftBlock() {
        guard case .draft = panelContent else { return }
        isPickerOpen = false
        titleFocusRequests += 1
    }

    /// Keep editing: the question goes and the draft stays as it was.
    func keepEditing() {
        discardQuestion = nil
        pendingDestination = nil
    }

    func askDiscard(destination: CalendarScreenDestination?) {
        guard discardQuestion == nil else {
            // A quit that comes while the question stands is kept, so Discard also quits.
            if destination == .quit { pendingDestination = destination }
            return
        }
        var question = CalendarQuestion.discardDraft
        // A create whose answer was lost may already stand in the calendar; discarding the draft
        // does not take it back, so the question says so in one sentence.
        if let draft = standingDraft, commit?.createMayHaveLanded(for: draft) == true {
            question.message = CalendarQuestionCopy.mayAlreadyBeInCalendar
        }
        discardQuestion = question
        pendingDestination = destination
    }

    /// Closes the form after a successful write or an immediate close. The write already landed,
    /// so no question stands between the form and what it shows next.
    func closeForm(onto content: CalendarScreenPanelContent) {
        guard case .draft = panelContent else { return }
        discardQuestion = nil
        pendingDestination = nil
        validationProblem = nil
        panelContent = content
        panelRequest = nil
        isPickerOpen = false
    }

    /// Discard: the question goes and the destination that waited runs.
    func discardDraft() {
        let destination = pendingDestination
        discardQuestion = nil
        pendingDestination = nil
        closeForm(onto: .idle)
        perform(destination ?? .clear)
    }

    /// Runs a destination now. The gate calls `performLocally` for panel and mode destinations
    /// and owns day, page and quit itself, so AppState can bypass its guard for that one write.
    func perform(_ destination: CalendarScreenDestination) {
        if let commit {
            commit.perform(destination)
        } else {
            performLocally(destination)
        }
    }

    func performLocally(_ destination: CalendarScreenDestination) {
        switch destination {
        case .choose(let content):
            panelContent = content
            panelRequest = nil
            isPickerOpen = false
        case .dismiss(let content):
            panelContent = content
            panelRequest = nil
            isPickerOpen = false
        case .clear:
            panelContent = .idle
            if panelRestsHidden { panelRequest = false }
        case .hidePanel(let remembers):
            panelContent = .idle
            panelRequest = false
            if remembers { rememberPanel(hidden: true) }
        case .mode(let mode):
            self.mode = mode
        case .openDay:
            self.mode = .day
            panelContent = .idle
            panelRequest = nil
            isPickerOpen = false
        case .chooseDay(let day):
            panelContent = .day(day)
            panelRequest = nil
            isPickerOpen = false
        case .day, .today, .page, .quit:
            break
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
        trigger(.leave, destination: .hidePanel(remembers: remembers))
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

    /// The eye on one calendar row. `settingsOn` is the Settings choice for that calendar: a
    /// calendar on in Settings is shown unless the eye hid it, one off in Settings is hidden
    /// unless the eye showed it here. Showing a calendar here never writes the Settings choice.
    func setCalendar(_ id: String, shownOnPage: Bool, settingsOn: Bool) {
        hiddenCalendarIDs.remove(id)
        shownCalendarIDs.remove(id)
        if shownOnPage {
            if !settingsOn { shownCalendarIDs.insert(id) }
        } else if settingsOn {
            hiddenCalendarIDs.insert(id)
        }
        store?.set(hiddenCalendarIDs.sorted(), forKey: Self.hiddenCalendarsKey)
        store?.set(shownCalendarIDs.sorted(), forKey: Self.shownCalendarsKey)
    }

    /// The calendars the page must not read: off in Settings or hidden by the eye, unless the
    /// page shows them here.
    func pageHiddenCalendarIDs(offInSettings: Set<String>) -> Set<String> {
        CalendarScreenPageCalendars.hiddenOnPage(
            offInSettings: offInSettings, hiddenByEye: hiddenCalendarIDs, shownOnPage: shownCalendarIDs)
    }

    func setEventsWithoutMeeting(_ on: Bool) {
        showsEventsWithoutMeeting = on
        store?.set(on, forKey: Self.eventsWithoutMeetingKey)
    }

    /// Reads the kept list again, so an event written since the last read shows at once.
    func refreshKeptEvents(now: Date) {
        keptEventKeys = CalendarScreenKeptEvents.keptKeys(store, now: now)
    }

    func reload() {
        reloadToken += 1
    }

    func askForToday() {
        todayRequests += 1
    }
}

// MARK: - 7. CONTEXT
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

// MARK: - 8. PICTURE INPUT
private struct CalendarScreenAllDayKey: EnvironmentKey {
    static let defaultValue: [UnifiedCalendarEvent] = []
}

private struct CalendarScreenInitialChoiceKey: EnvironmentKey {
    static let defaultValue: CalendarScreenPanelContent? = nil
}

extension EnvironmentValues {
    /// The invented all day events of a fixture render. The running app never sets it.
    var calendarScreenAllDayEvents: [UnifiedCalendarEvent] {
        get { self[CalendarScreenAllDayKey.self] }
        set { self[CalendarScreenAllDayKey.self] = newValue }
    }

    /// The item a fixture render chooses when the page opens. The running app never sets it.
    var calendarScreenInitialChoice: CalendarScreenPanelContent? {
        get { self[CalendarScreenInitialChoiceKey.self] }
        set { self[CalendarScreenInitialChoiceKey.self] = newValue }
    }
}
