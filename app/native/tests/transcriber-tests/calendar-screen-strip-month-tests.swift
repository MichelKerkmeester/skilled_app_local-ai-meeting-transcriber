// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Strip And Month Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The all day strip and the month of the new Calendar page: which events become bars, how the
// bars share rows and lines, what a day cell holds, and what a press chooses in a hosted window.
import AppKit
import Foundation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

private func date(_ day: Int, _ hour: Int = 0, _ minute: Int = 0, month: Int = 12) -> Date {
    Calendar.current.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour, minute: minute))!
}

private func event(
    _ id: String, _ title: String, from start: Date, to end: Date, allDay: Bool = false, color: String? = nil
) -> UnifiedCalendarEvent {
    UnifiedCalendarEvent(
        id: id, title: title, startDate: start, endDate: end, isAllDay: allDay, source: .googleCalendar,
        calendarColorHex: color)
}

private func allDay(_ id: String, _ title: String, _ first: Int, _ past: Int) -> UnifiedCalendarEvent {
    event(id, title, from: date(first), to: date(past), allDay: true)
}

private func week(from day: Int) -> [Date] {
    (0..<7).map { Calendar.current.date(byAdding: .day, value: $0, to: date(day))! }
}

@MainActor
private func context(
    _ fixture: Fixture, model: CalendarScreenModel, data: CalendarScreenData, now: Date = date(10, 13, 35)
) -> CalendarScreenContext {
    CalendarScreenContext(
        appState: fixture.appState, controller: fixture.controller, model: model,
        gate: CalendarScreenCommit(appState: fixture.appState, controller: fixture.controller, model: model),
        span: CalendarScreenSpan.make(mode: .week, anchor: date(10), gridWidth: 900, calendar: .current),
        data: data, now: now)
}

@MainActor
@Suite("Calendar screen all day strip", .serialized)
struct CalendarScreenStripTests {
    @Test("all day events and events of a day or more become bars, each once")
    func items() {
        let long = event("long", "Training", from: date(8, 9), to: date(9, 9))
        let short = event("short", "Sync", from: date(8, 9), to: date(8, 10))
        let data = CalendarScreenData(
            inputs: CalendarPageInputs(events: [long, short]),
            allDayEvents: [allDay("sprint", "Sprint", 7, 12), allDay("sprint", "Sprint", 7, 12)])
        #expect(CalendarScreenBarItem.items(data).map(\.title) == ["Sprint", "Training"])
    }

    @Test("the present page still gets no all day event")
    func presentPageUnchanged() {
        let inputs = CalendarPageInputs(events: [allDay("sprint", "Sprint", 10, 11)])
        let month = CalendarPageModel.monthSnapshot(anchor: date(10), now: date(10, 8), inputs: inputs)
        #expect(month.allCells.allSatisfy { $0.entries.isEmpty })
        let day = CalendarPageModel.snapshot(day: date(10), now: date(10, 8), inputs: inputs)
        #expect(day.blocks.isEmpty)
    }

    @Test("reminders and automatic recording take no all day event, also one with a link")
    func remindersSkipAllDay() {
        var event = allDay("offsite", "Offsite", 10, 11)
        event.meetingURL = URL(string: "https://meet.example.com/invented")
        let now = date(10, 8)
        #expect(selectCurrentOrNearbyCachedCalendarEvent(from: [event], now: now) == nil)
        for lead: TimeInterval in [0, 86_400] {
            for moment in [date(9, 23, 59), date(10), now] {
                #expect(ScheduledMeetingNotificationPolicy.upcomingCandidates(
                    from: [event], now: moment, hiddenEventIDs: [], leadTime: lead).isEmpty, "lead \(lead)")
            }
        }
    }

    @Test("the upcoming lists show a timed event and no all day one")
    @MainActor
    func upcomingListsSkipAllDay() throws {
        let day = allDay("offsite", "Offsite", 10, 11)
        var timed = UnifiedCalendarEvent(
            id: "review", title: "Review", startDate: date(10, 15), endDate: date(10, 16), isAllDay: false,
            source: .eventKit)
        timed.meetingURL = URL(string: "https://meet.example.com/invented")
        var later = allDay("fair", "Fair", 12, 13)
        later.meetingURL = URL(string: "https://meet.example.com/invented")
        let now = date(10, 8)
        let events = [day, timed, later]
        let today = TodayOverviewLogic.overview(
            meetings: [], upcoming: events, now: now, calendar: .current)
        #expect(today.cards.map(\.title) == ["Review"])
        #expect(MeetingsWeekLogic.events(meetings: [], upcoming: events, now: now).map(\.title) == ["Review"])
        #expect(TodayOverviewLogic.nextEventLine(upcoming: events, now: now, calendar: .current) == nil)
        let state = try Fixture.make().appState
        state.upcomingCalendarEvents = events
        #expect(state.visibleUpcomingCalendarEvents.map(\.title) == ["Review"])
    }

    @Test("bars keep one row, run past the week edge and count what lies below per day")
    func rows() {
        var events = [allDay("edge", "Leave", 3, 16)]
        events += (1...11).map { allDay("bar\($0)", "Bar \($0)", 10, 11) }
        let data = CalendarScreenData(allDayEvents: events)
        let layout = CalendarScreenBarItem.layout(
            CalendarScreenBarItem.items(data), days: week(from: 7), calendar: .current)
        let edge = layout.bars.first { $0.id == "edge" }
        #expect(edge?.row == 0)
        #expect(edge?.startsEarlier == true)
        #expect(edge?.endsLater == true)
        #expect(layout.rowCount == 12)
        #expect(layout.hiddenCounts(keeping: CalendarScreenBarMetrics.shownRows) == [0, 0, 0, 7, 0, 0, 0])
    }

    @Test("a midnight end names the day before")
    func spanWords() {
        let one = CalendarScreenBarItem(id: "a", title: "A", start: date(10), end: date(11))
        let two = CalendarScreenBarItem(id: "b", title: "B", start: date(10), end: date(12))
        #expect(!one.span(calendar: .current).contains("–"))
        #expect(two.span(calendar: .current).contains("11"))
        #expect(!two.span(calendar: .current).contains("12 "))
    }

    @Test("a calendar colour takes the nearest hue, never coral")
    func hues() {
        #expect(CalendarScreenHue.nearest(hexString: "#2B7DE9") == .one)
        #expect(CalendarScreenHue.nearest(hexString: "59D499") == .two)
        #expect(CalendarScreenHue.nearest(hexString: "#FF6363") != .rest)
        #expect(CalendarScreenHue.nearest(hexString: "#707070") == .rest)
        #expect(CalendarScreenHue.nearest(hexString: nil) == .rest)
        #expect(CalendarScreenHue.nearest(hexString: "blue") == .rest)
    }

    @Test("a week without all day events gives the strip one standing row")
    func noHeight() throws {
        let fixture = try Fixture.make()
        let model = CalendarScreenModel(store: nil)
        func height(_ data: CalendarScreenData) -> CGFloat {
            let host = NSHostingView(rootView: VStack(spacing: 0) {
                CalendarScreenStripView(context: context(fixture, model: model, data: data))
            }.frame(width: 900))
            host.layoutSubtreeIfNeeded()
            return host.fittingSize.height
        }
        // The row always stands, one line high when empty, so its free space can be clicked.
        // One bar fills the same row; the height grows only past the rows that fit.
        let empty = height(CalendarScreenData())
        #expect(empty > 0)
        #expect(height(CalendarScreenData(allDayEvents: [allDay("a", "A", 10, 11)])) >= empty)
    }

    @Test("a press on a bar chooses it, and the arrow folds the strip to counts")
    func pressAndFold() async throws {
        let fixture = try Fixture.make()
        let model = CalendarScreenModel(store: nil)
        let data = CalendarScreenData(allDayEvents: [allDay("a", "Sprint", 7, 12), allDay("b", "Offsite", 8, 9)])
        let probe = RenderedViewProbe(
            CalendarScreenStripView(context: context(fixture, model: model, data: data)),
            width: 900, height: 200)
        defer { probe.close() }
        await probe.settle()
        let bar = try #require(probe.node(containing: "Offsite"))
        #expect(bar.press())
        #expect(model.chosenBlockID == .event("b"))
        let fold = try #require(probe.node(label: CalendarScreenStripMonthCopy.fold))
        #expect(fold.press())
        await probe.settle()
        #expect(probe.node(label: CalendarScreenStripMonthCopy.unfold) != nil)
        #expect(probe.strings.contains(CalendarScreenStripMonthCopy.events(2)))
    }
}

@MainActor
@Suite("Calendar screen month", .serialized)
struct CalendarScreenMonthTests {
    private static let now = date(10, 13, 35)

    private static func month(_ data: CalendarScreenData, anchor: Date = date(10)) -> CalendarScreenMonth {
        CalendarScreenMonth.make(anchor: anchor, now: now, data: data, calendar: .current)
    }

    private static func day(_ month: CalendarScreenMonth, _ moment: Date) -> CalendarScreenMonthDay? {
        month.weeks.flatMap(\.days).first { Calendar.current.isDate($0.date, inSameDayAs: moment) }
    }

    @Test("past events show on past days and earlier today, marked past")
    func pastEvents() {
        let data = CalendarScreenData(inputs: CalendarPageInputs(events: [
            event("old", "Hiring plan", from: date(1, 10), to: date(1, 11), color: "#FF79C6"),
            event("morning", "Planning", from: date(10, 9), to: date(10, 10)),
            event("later", "Demo", from: date(10, 16), to: date(10, 17)),
        ]))
        let month = Self.month(data)
        #expect(Self.day(month, date(1))?.entries.map(\.block.title) == ["Hiring plan"])
        #expect(Self.day(month, date(1))?.entries.first?.isPast == true)
        #expect(Self.day(month, date(1))?.entries.first?.colorHex == "#FF79C6")
        #expect(Self.day(month, date(10))?.entries.map(\.block.title) == ["Demo", "Planning"])
        #expect(Self.day(month, date(10))?.entries.map(\.isPast) == [false, true])
    }

    @Test("an event stored as a meeting shows once, in the colour of its calendar")
    func storedOnce() {
        let stored = MeetingRecord(
            id: 7, title: "Planning", startTime: ISO8601DateFormatter().string(from: date(8, 9)),
            durationSeconds: 3_600, rawTranscript: "", formattedNotes: "", wordCount: 0, folderID: nil,
            calendarEventID: "planning", calendarOccurrence: nil, micAudioPath: nil, systemAudioPath: nil,
            status: .completed)
        let data = CalendarScreenData(inputs: CalendarPageInputs(
            recorded: [stored],
            events: [event("planning", "Planning", from: date(8, 9), to: date(8, 10), color: "#59D499")]))
        let entries = Self.day(Self.month(data), date(8))?.entries ?? []
        #expect(entries.map(\.id) == [.meeting(7)])
        #expect(entries.first?.colorHex == "#59D499")
    }

    @Test("an event of a day or more is a bar in each week it covers, not a line")
    func barsNotLines() {
        let long = event("long", "Offsite", from: date(11, 9), to: date(15, 17))
        let month = Self.month(CalendarScreenData(inputs: CalendarPageInputs(events: [long])))
        #expect(month.weeks.flatMap(\.days).allSatisfy { $0.entries.isEmpty })
        #expect(month.weeks.filter { !$0.bars.bars.isEmpty }.count == 2)
    }

    @Test("a cell takes as many lines as it holds and keeps one for the more line")
    func room() {
        var events = [allDay("a", "Sprint", 7, 12), allDay("b", "Freeze", 10, 12)]
        events += (0..<6).map { event("t\($0)", "Talk \($0)", from: date(10, 14 + $0), to: date(10, 15 + $0)) }
        events += (0..<4).map { event("f\($0)", "Call \($0)", from: date(11, 9 + $0), to: date(11, 10 + $0)) }
        let timed = events.filter { !$0.isAllDay }
        let month = Self.month(CalendarScreenData(
            inputs: CalendarPageInputs(events: timed), allDayEvents: events.filter(\.isAllDay)))
        let row = month.weeks[1]
        let thursday = row.plan(column: 3, slots: 6)
        #expect(thursday.barRows == 2)
        #expect(thursday.entries == 3)
        #expect(thursday.more == 3)
        let friday = row.plan(column: 4, slots: 6)
        #expect(friday.entries == 4)
        #expect(friday.more == 0)
        let weekend = row.plan(column: 5, slots: 6)
        #expect(weekend.barRows == 0 && weekend.entries == 0 && weekend.more == 0)
    }

    @Test("twelve bars on one day leave a more line that counts the hidden ones")
    func manyBars() {
        let events = (1...12).map { allDay("bar\($0)", "Bar \($0)", 10, 11) }
        let row = Self.month(CalendarScreenData(allDayEvents: events)).weeks[1]
        #expect(row.barLimit(slots: 5) == 4)
        let plan = row.plan(column: 3, slots: 5)
        #expect(plan.barRows == 4)
        #expect(plan.entries == 0)
        #expect(plan.more == 8)
    }

    @Test("a month has whole weeks, six where it needs them, numbered over the new year")
    func weeks() {
        let august = Self.month(CalendarScreenData(), anchor: date(10, month: 8))
        #expect(august.weeks.count == 6)
        #expect(august.weeks.allSatisfy { $0.days.count == 7 })
        let december = Self.month(CalendarScreenData())
        #expect(december.weeks.last?.days.last?.isOutsideMonth == true)
        #expect(Set(december.weeks.map(\.number)).count == december.weeks.count)
    }

    // MARK: Hosted

    private func hosted(
        _ fixture: Fixture, model: CalendarScreenModel, events: [UnifiedCalendarEvent],
        width: CGFloat = 1372
    ) -> RenderedViewProbe<some View> {
        fixture.appState.calendarPageDay = date(10)
        model.mode = .month
        let input = CalendarPageRenderInput(now: Self.now, events: events)
        return RenderedViewProbe(
            CalendarScreen(appState: fixture.appState, controller: fixture.controller, model: model)
                .environment(\.calendarPageNow, Self.now)
                .environment(\.calendarPageRenderInput, input),
            width: width, height: 900)
    }

    private func dayNode<Content: View>(_ probe: RenderedViewProbe<Content>, _ day: Date) -> RenderedAccessibilityNode? {
        let words = day.formatted(Date.FormatStyle(calendar: .current, timeZone: .current)
            .weekday(.wide).day().month(.wide).year())
        // The small month of the column names its days the same way and stands before the page.
        return probe.nodes.last { $0.label?.hasPrefix(words) == true }
    }

    @Test("one press on a day moves the page to it and lists it in the panel")
    func pressDay() async throws {
        let fixture = try Fixture.make()
        let model = CalendarScreenModel(store: nil)
        let probe = hosted(fixture, model: model, events: [])
        defer { probe.close() }
        await probe.settle()
        let node = try #require(dayNode(probe, date(17)))
        #expect(node.press())
        await probe.settle()
        #expect(Calendar.current.isDate(fixture.appState.calendarPageDay, inSameDayAs: date(17)))
        #expect(model.panelContent == .day(date(17)))
    }

    @Test("a press on a line chooses it, and the more line opens the day")
    func pressLineAndMore() async throws {
        let fixture = try Fixture.make()
        let model = CalendarScreenModel(store: nil)
        let events = (0..<9).map { event("e\($0)", "Talk \($0)", from: date(17, 9 + $0), to: date(17, 10 + $0)) }
        let probe = hosted(fixture, model: model, events: events)
        defer { probe.close() }
        await probe.settle()
        let line = try #require(probe.node(containing: "Talk 0"))
        #expect(line.press())
        #expect(model.chosenBlockID == .event("e0"))
        let more = try #require(probe.nodes.first { $0.label?.hasSuffix(" more") == true })
        #expect(more.press())
        await probe.settle()
        #expect(model.mode == .day)
        #expect(Calendar.current.isDate(fixture.appState.calendarPageDay, inSameDayAs: date(17)))
    }

    @Test("a narrow month shows a count per day and no lines")
    func countsOnly() async throws {
        let fixture = try Fixture.make()
        let model = CalendarScreenModel(store: nil)
        let events = [event("e", "Talk", from: date(17, 9), to: date(17, 10))]
        let probe = hosted(fixture, model: model, events: events, width: 420)
        defer { probe.close() }
        await probe.settle()
        #expect(probe.node(containing: "Talk") == nil)
        #expect(probe.strings.contains("1"))
    }
}
