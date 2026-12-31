// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Actions
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// What the keys and the Actions panel do to the chosen event, so a person without a pointer can
// make, open, move, resize, answer and delete one. Every change is a proposal to the commit gate.
import Foundation
import TranscriberCore

@MainActor
struct CalendarScreenActions {
    let context: CalendarScreenContext

    private var model: CalendarScreenModel { context.model }

    // MARK: - 1. CHOSEN ITEM

    /// The blocks of the shown days in the order they stand, earliest first. Built for a press
    /// that acts outside a drawing; a drawing hands its own days in through `blocks(among:)`.
    var blocks: [CalendarScreenGridBlock] {
        blocks(among: CalendarScreenGridModel.days(
            context.span.days, inputs: context.data.inputs, now: context.now, proposals: model.pending,
            draft: nil, calendar: context.calendar))
    }

    /// The blocks of the given days in the order they stand, earliest first, each once.
    func blocks(among days: [CalendarScreenGridDay]) -> [CalendarScreenGridBlock] {
        var seen: Set<TodayCardID> = []
        return days.flatMap { day in
            day.blocks.map(\.block).sorted { ($0.start, $0.title) < ($1.start, $1.title) }
        }
        .filter { seen.insert($0.id).inserted }
    }

    var chosenEvent: UnifiedCalendarEvent? { chosenEvent(among: blocks) }

    func chosenEvent(among blocks: [CalendarScreenGridBlock]) -> UnifiedCalendarEvent? {
        guard let id = model.chosenBlockID else { return nil }
        if let event = blocks.first(where: { $0.id == id })?.event { return event }
        return (context.data.allDayEvents + context.data.inputs.events)
            .first { .event(CalendarAnswers.key($0)) == id }
    }

    func chooseBlock(forward: Bool) {
        let order = blocks.map(\.id)
        if let next = TranscriberListSelection.moved(model.chosenBlockID, in: order, by: forward ? 1 : -1) {
            model.choose(.block(next), trigger: .chooseOther)
        }
    }

    // MARK: - 2. MAKE, MOVE, DELETE

    func newEvent() {
        let sources = CalendarScreenTargets.sources(
            appState: context.appState, controller: context.controller, store: .standard)
        model.choose(.draft(CalendarScreenColumnModel.newEvent(
            on: context.calendar.startOfDay(for: context.appState.calendarPageDay), now: context.now,
            sources: sources)), trigger: .chooseOther)
    }

    /// False without a chosen event, so the key goes on to the window.
    @discardableResult
    func move(minutes: Int, days: Int) -> Bool {
        change(.move) { slot in
            // An all day event has no time of day to move.
            guard !slot.isAllDay || minutes == 0 else { return nil }
            guard let start = shifted(slot.start, days: days, minutes: minutes),
                  let end = shifted(slot.end, days: days, minutes: minutes) else { return nil }
            return CalendarEditSlot(start: start, end: end, isAllDay: slot.isAllDay)
        }
    }

    @discardableResult
    func lengthen(minutes: Int) -> Bool {
        change(.resize) { slot in
            guard !slot.isAllDay, let end = shifted(slot.end, days: 0, minutes: minutes),
                  end.timeIntervalSince(slot.start) >= Double(CalendarScreenKeyLogic.snapMinutes) * 60
            else { return nil }
            return CalendarEditSlot(start: slot.start, end: end, isAllDay: false)
        }
    }

    @discardableResult
    func delete() -> Bool {
        guard let event = chosenEvent else { return false }
        context.gate.submit(CalendarEditProposal(kind: .delete, event: event, old: slot(of: event)))
        return true
    }

    /// The gate says why an event cannot be changed, so nothing is checked here. A second press
    /// starts from where the first one asked the event to go.
    private func change(_ kind: CalendarEditKind, _ edit: (CalendarEditSlot) -> CalendarEditSlot?) -> Bool {
        guard let event = chosenEvent else { return false }
        let old = slot(of: event)
        let waiting = model.pending.last { $0.event.map(CalendarAnswers.key) == CalendarAnswers.key(event) }
        guard let new = edit(waiting?.new ?? old) else { return true }
        context.gate.submit(CalendarEditProposal(kind: kind, event: event, old: old, new: new))
        return true
    }

    private func slot(of event: UnifiedCalendarEvent) -> CalendarEditSlot {
        CalendarEditSlot(start: event.startDate, end: event.endDate, isAllDay: event.isAllDay)
    }

    private func shifted(_ date: Date, days: Int, minutes: Int) -> Date? {
        context.calendar.date(byAdding: .day, value: days, to: date)
            .flatMap { context.calendar.date(byAdding: .minute, value: minutes, to: $0) }
    }

    // MARK: - 3. OPEN AND JOIN

    /// How long before its start an event counts as one to join now.
    static let joinSoon: TimeInterval = 15 * 60

    /// The first event of the shown days a press can act on: a running one with a link to join,
    /// else the next one. An event no meeting stands behind is never acted on for a meeting.
    var nextJoin: UnifiedCalendarEvent? { nextJoin(among: blocks) }

    func nextJoin(among blocks: [CalendarScreenGridBlock]) -> UnifiedCalendarEvent? {
        blocks.filter { $0.meetingID == nil && !$0.isDeclined && !$0.isPlainEvent }
            .compactMap(\.event)
            .first { $0.endDate > context.now && ($0.meetingURL != nil || $0.startDate > context.now) }
    }

    /// The event of today with a link that runs now or starts within a quarter of an hour.
    /// Reads today's column of the given days. A narrow grid can trim today out of them, and
    /// the head still offers its join, so that one day is built on its own then.
    func joinableSoon(among days: [CalendarScreenGridDay]) -> UnifiedCalendarEvent? {
        let today = context.calendar.startOfDay(for: context.now)
        let blocks = days.first(where: { context.calendar.isDate($0.date, inSameDayAs: today) })
            .map { $0.blocks.map(\.block) }
            ?? CalendarScreenGridModel.days(
                [today], inputs: context.data.inputs, now: context.now, proposals: model.pending,
                draft: nil, calendar: context.calendar).flatMap { $0.blocks.map(\.block) }
        return blocks
            .filter { $0.meetingID == nil && !$0.isDeclined }
            .compactMap(\.event)
            .filter {
                $0.meetingURL != nil && $0.endDate > context.now
                    && $0.startDate.timeIntervalSince(context.now) <= Self.joinSoon
            }
            .min { $0.startDate < $1.startDate }
    }

    var joinableSoon: UnifiedCalendarEvent? {
        joinableSoon(among: CalendarScreenGridModel.days(
            context.span.days, inputs: context.data.inputs, now: context.now, proposals: model.pending,
            draft: nil, calendar: context.calendar))
    }

    /// The meeting the head of a week or month offers. A range that holds today offers the one
    /// to join now. A range that lies ahead offers its first link, on the month that of its day,
    /// as the present page's bar does. A range that is over offers none.
    var headJoinable: UnifiedCalendarEvent? {
        headJoinable(among: CalendarScreenGridModel.days(
            context.span.days, inputs: context.data.inputs, now: context.now, proposals: model.pending,
            draft: nil, calendar: context.calendar))
    }

    func headJoinable(among days: [CalendarScreenGridDay]) -> UnifiedCalendarEvent? {
        if context.span.range.start > context.now {
            return blocks(among: days).filter { $0.meetingID == nil && !$0.isDeclined }
                .compactMap(\.event)
                .first {
                    $0.meetingURL != nil
                        && (model.mode != .month || context.calendar.isDate($0.startDate, inSameDayAs: context.span.anchor))
                }
        }
        return context.span.range.end > context.now ? joinableSoon(among: days) : nil
    }

    /// What a press on the event does, in the words of the present page.
    func primaryLabel(_ event: UnifiedCalendarEvent) -> String {
        TodayEventPrimary.resolve(
            hasMeetingURL: event.meetingURL != nil, joinDefault: context.data.inputs.joinDefault,
            isRecordingBusy: context.data.inputs.isRecordingBusy).label
    }

    /// A double press on a block, or the default action of a screen reader. While a filled draft
    /// stands and its question is unanswered, the press asks and opens nothing.
    @discardableResult
    func activate(_ id: TodayCardID) -> Bool {
        model.choose(.block(id))
        guard model.chosenBlockID == id else { return false }
        return openChosen()
    }

    /// Joins a coming event, or adds one without a link to the meetings, as the present page does.
    /// An event no meeting stands behind is never joined or added here; that choice stays in
    /// its menu.
    @discardableResult
    func join(_ event: UnifiedCalendarEvent) -> Bool {
        let inputs = context.data.inputs
        guard event.endDate > context.now,
              !CalendarScreenEventRules.isPlain(event, plainKeys: inputs.plainEventKeys) else { return false }
        switch TodayEventPrimary.resolve(
            hasMeetingURL: event.meetingURL != nil, joinDefault: inputs.joinDefault,
            isRecordingBusy: inputs.isRecordingBusy) {
        case .join(let action):
            context.controller.joinCalendarEvent(event, action: action)
        case .addToMeetings:
            context.controller.createMeetingFromCalendarEvent(event, folderID: nil)
            model.reload()
        }
        return true
    }

    @discardableResult
    func joinNext() -> Bool {
        nextJoin.map(join) ?? false
    }

    /// Return: the chosen meeting's page or the chosen event's join, else the next join.
    /// A chosen event without a meeting only stands in the panel; nothing is joined for it.
    @discardableResult
    func openChosen() -> Bool {
        guard let id = model.chosenBlockID else { return joinNext() }
        if let meetingID = blocks.first(where: { $0.id == id })?.meetingID {
            context.controller.showMeetingDocument(id: meetingID)
            return true
        }
        guard let event = chosenEvent else { return false }
        if CalendarScreenEventRules.isPlain(event, plainKeys: context.data.inputs.plainEventKeys) {
            return true
        }
        return join(event)
    }

    // MARK: - 4. ACTIONS PANEL

    /// The rows of the chosen event: move and resize with their keys, then what its right click
    /// menu holds.
    func chosenSections() -> [TranscriberActionSection] { chosenSections(among: blocks) }

    func chosenSections(among blocks: [CalendarScreenGridBlock]) -> [TranscriberActionSection] {
        guard let event = chosenEvent(among: blocks) else { return [] }
        let menu = CalendarScreenBlockMenu.sections(for: event, context: context)
        guard !menu.isEmpty, event.canModify else { return menu }
        let step = CalendarScreenKeyLogic.snapMinutes
        func row(_ id: String, _ title: String, _ symbol: String, _ shortcut: TranscriberShortcut,
                 _ run: @escaping () -> Void) -> TranscriberAction {
            TranscriberAction(id: id, title: title, symbol: symbol, shortcut: shortcut, perform: run)
        }
        var rows = [
            row("move-day-back", CalendarScreenCopy.dayBack, "arrow.left",
                TranscriberShortcut(key: .leftArrow, .command)) { move(minutes: 0, days: -1) },
            row("move-day-on", CalendarScreenCopy.dayOn, "arrow.right",
                TranscriberShortcut(key: .rightArrow, .command)) { move(minutes: 0, days: 1) },
        ]
        if !event.isAllDay {
            rows += [
                row("move-earlier", CalendarScreenCopy.earlier(step), "arrow.up",
                    TranscriberShortcut(key: .upArrow, .command)) { move(minutes: -step, days: 0) },
                row("move-later", CalendarScreenCopy.later(step), "arrow.down",
                    TranscriberShortcut(key: .downArrow, .command)) { move(minutes: step, days: 0) },
                row("shorter", CalendarScreenCopy.shorter(step), "minus",
                    TranscriberShortcut(key: .upArrow, [.command, .shift])) { lengthen(minutes: -step) },
                row("longer", CalendarScreenCopy.longer(step), "plus",
                    TranscriberShortcut(key: .downArrow, [.command, .shift])) { lengthen(minutes: step) },
            ]
        }
        return [TranscriberActionSection(id: "chosen", title: event.title, actions: rows)] + menu
    }
}
