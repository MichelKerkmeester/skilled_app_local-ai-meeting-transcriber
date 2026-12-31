// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Grid Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The hour grid of the new Calendar page: the places of its blocks, one block for a stored
// event, the hues, the lines a block holds, what waits for a write, and the grid in a hosted
// window. Every name and time is invented.
import Foundation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

@MainActor
@Suite("Calendar screen grid", .serialized)
struct CalendarScreenGridTests {
    nonisolated private static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Amsterdam")!
        calendar.locale = Locale(identifier: "en_US")
        return calendar
    }

    nonisolated private static func date(_ month: Int, _ day: Int, _ hour: Int = 0, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour, minute: minute))!
    }

    nonisolated private static func event(
        _ id: String, from start: Date, to end: Date, colour: String? = "#039BE5",
        response: CalendarEventResponse? = nil
    ) -> UnifiedCalendarEvent {
        var event = UnifiedCalendarEvent(
            id: id, title: "Invented \(id)", startDate: start, endDate: end, isAllDay: false,
            source: .googleCalendar, calendarID: "work", meetingURL: URL(string: "https://meet.example.com/x"))
        event.calendarColorHex = colour
        event.myResponse = response
        return event
    }

    nonisolated private static func meeting(_ id: Int64, at start: Date, minutes: Double, eventID: String? = nil) -> MeetingRecord {
        MeetingRecord(
            id: id, title: "Invented meeting \(id)", startTime: ISO8601DateFormatter().string(from: start),
            durationSeconds: minutes * 60, rawTranscript: "", formattedNotes: "", wordCount: 0, folderID: nil,
            calendarEventID: eventID, micAudioPath: nil, systemAudioPath: nil, status: .completed)
    }

    nonisolated private static func days(
        _ shown: [Date], events: [UnifiedCalendarEvent] = [], recorded: [MeetingRecord] = [],
        now: Date = date(12, 10, 13, 35), proposals: [CalendarEditProposal] = []
    ) -> [CalendarScreenGridDay] {
        CalendarScreenGridModel.days(
            shown, inputs: CalendarPageInputs(recorded: recorded, events: events), now: now,
            proposals: proposals, calendar: calendar)
    }

    // MARK: Places

    @Test("close starts share the width and a later start lies over the right part")
    func overlaps() {
        let day = Self.date(12, 10)
        let placed = Self.days([day], events: [
            Self.event("a", from: Self.date(12, 10, 10), to: Self.date(12, 10, 12)),
            Self.event("b", from: Self.date(12, 10, 10, 15), to: Self.date(12, 10, 11)),
            Self.event("c", from: Self.date(12, 10, 11, 15), to: Self.date(12, 10, 12)),
        ])[0].blocks
        #expect(placed.map(\.place.slots) == [2, 2, 1])
        #expect(placed.map(\.place.level) == [0, 0, 1])
        #expect(placed[2].place.leading > 0)
    }

    @Test("an event over midnight and one over several days stand on each of their days")
    func overMidnight() {
        let shown = [Self.date(12, 9), Self.date(12, 10), Self.date(12, 11)]
        let night = Self.days(shown, events: [Self.event("night", from: Self.date(12, 9, 23), to: Self.date(12, 10, 1))])
        #expect(night.map { $0.blocks.map(\.place.topMinute) } == [[1380], [0], []])
        #expect(night.map { $0.blocks.map(\.place.bottomMinute) } == [[1440], [60], []])
        #expect(night.map(\.meetingCount) == [1, 0, 0])
        let long = Self.days(shown, events: [Self.event("long", from: Self.date(12, 9, 12), to: Self.date(12, 11, 12))])
        #expect(long.map { $0.blocks.count } == [1, 1, 1])
    }

    @Test("a very short event keeps the height of one line")
    func shortEvent() {
        let placed = Self.days([Self.date(12, 10)], events: [
            Self.event("tiny", from: Self.date(12, 10, 9), to: Self.date(12, 10, 9, 5)),
        ])[0].blocks[0].place
        #expect(placed.bottomMinute - placed.topMinute == CalendarScreenGridModel.leastMinutes)
    }

    @Test("both summer time changes keep a block at its clock times", arguments: [(3, 29), (10, 25)])
    func summerTime(month: Int, day: Int) {
        let placed = Self.days([Self.date(month, day)], events: [
            Self.event("change", from: Self.date(month, day, 1), to: Self.date(month, day, 4)),
        ], now: Self.date(month, day, 12))[0].blocks[0].place
        #expect(placed.topMinute == 60)
        #expect(placed.bottomMinute == 240)
    }

    // MARK: Once, past and state

    @Test("a stored event shows once in its calendar's hue, and a past event shows dimmed")
    func storedOnce() {
        let day = Self.date(12, 9)
        let shown = Self.days([day], events: [
            Self.event("sync", from: Self.date(12, 9, 10), to: Self.date(12, 9, 11), colour: "#33B679"),
            Self.event("gone", from: Self.date(12, 9, 14), to: Self.date(12, 9, 15)),
        ], recorded: [Self.meeting(1, at: Self.date(12, 9, 10), minutes: 50, eventID: "sync")])[0]
        #expect(shown.blocks.count == 2)
        #expect(shown.blocks[0].id == .meeting(1))
        #expect(shown.blocks[0].block.hue == .two)
        #expect(shown.blocks[0].block.isRecorded)
        #expect(shown.blocks.allSatisfy { $0.block.isPast })
        #expect(shown.meetingCount == 2)
        #expect(shown.summary?.contains("2") == true)
    }

    @Test("a past recorded block reads quiet by the shared rule, and one never recorded does not")
    func quietBySharedRule() {
        let day = Self.date(12, 9)
        let shown = Self.days([day], events: [
            Self.event("sync", from: Self.date(12, 9, 10), to: Self.date(12, 9, 11)),
            Self.event("gone", from: Self.date(12, 9, 14), to: Self.date(12, 9, 15)),
        ], recorded: [Self.meeting(1, at: Self.date(12, 9, 10), minutes: 50, eventID: "sync")])[0]
        let blocks = shown.blocks.map(\.block)
        #expect(blocks[0].isRecorded && blocks[0].isQuiet)
        #expect(blocks[1].isPast && !blocks[1].isQuiet)
        // A recorded meeting still to come does not read quiet yet.
        let coming = Self.days([Self.date(12, 11)], recorded: [
            Self.meeting(2, at: Self.date(12, 11, 10), minutes: 30),
        ], now: Self.date(12, 10, 13, 35))[0]
        #expect(!coming.blocks[0].block.isPast && !coming.blocks[0].block.isQuiet)
    }

    @Test("an invitation says whether it was declined or not answered")
    func invitations() {
        let blocks = Self.days([Self.date(12, 11)], events: [
            Self.event("no", from: Self.date(12, 11, 9), to: Self.date(12, 11, 10), response: .declined),
            Self.event("open", from: Self.date(12, 11, 12), to: Self.date(12, 11, 13), response: .needsAction),
        ])[0].blocks.map(\.block)
        #expect(blocks.map(\.isDeclined) == [true, false])
        #expect(blocks.map(\.isUnanswered) == [false, true])
    }

    @Test("a proposed move draws at the new place and a copy leaves the first")
    func pending() {
        let day = Self.date(12, 11)
        let event = Self.event("move", from: Self.date(12, 11, 9), to: Self.date(12, 11, 10))
        let new = CalendarEditSlot(start: Self.date(12, 11, 15), end: Self.date(12, 11, 16))
        let moved = Self.days([day], events: [event], proposals: [
            CalendarEditProposal(kind: .move, event: event, new: new),
        ])[0].blocks
        #expect(moved.map(\.place.topMinute) == [900])
        #expect(moved[0].block.isActive)
        let copied = Self.days([day], events: [event], proposals: [
            CalendarEditProposal(kind: .move, event: event, new: new, isCopy: true),
        ])[0].blocks
        #expect(copied.map(\.place.topMinute) == [540, 900])
    }

    // MARK: Hue, lines and opening place

    @Test("a calendar colour takes the nearest hue, never coral, and a gray one the rest gray")
    func hues() {
        #expect(CalendarScreenHue.nearest(hexString: "#039BE5") == .one)
        #expect(CalendarScreenHue.nearest(hexString: "33B679") == .two)
        #expect(CalendarScreenHue.nearest(hexString: "#D50000") == .seven)
        #expect(CalendarScreenHue.nearest(hexString: "#777777") == .rest)
        #expect(CalendarScreenHue.nearest(hexString: "not a colour") == .rest)
        #expect(CalendarScreenHue.nearest(hexString: nil) == .rest)
    }

    @Test("a block holds only whole lines at its height")
    func blockLines() {
        let short = TranscriberEventCardBlockLayout.plan(height: 24, wantedTitleLines: 3, details: 2)
        #expect(short.isOneLine)
        let hour = TranscriberEventCardBlockLayout.plan(height: 49, wantedTitleLines: 3, details: 0)
        #expect(!hour.isOneLine)
        // The title comes first, and the time gives way to its last line.
        #expect(hour.titleLines == 2 && hour.showsTime)
        let threeQuarters = TranscriberEventCardBlockLayout.plan(height: 36, wantedTitleLines: 2, details: 0, isNarrow: true)
        #expect(threeQuarters.titleLines == 2 && !threeQuarters.showsTime)
        let cut = TranscriberEventCardLineLayout.filledLines(
            "Quarterly planning", availableWidth: 90, maxLines: 1, size: 11, weight: .semibold)
        #expect(cut.count == 1 && cut[0].hasPrefix("Quarterly p") && cut[0].hasSuffix("…"))
        let tall = TranscriberEventCardBlockLayout.plan(height: 100, wantedTitleLines: 1, details: 9)
        #expect(tall.detailLines == 4)
        #expect(tall.used <= 100)
    }

    @Test("a grid opens with the morning, or where the present time is in view")
    func openingMinute() {
        func top(_ now: Int?) -> Int { CalendarScreenGridModel.openingMinute(nowMinute: now, visibleMinutes: 720) }
        #expect(top(nil) == 480)
        #expect(top(815) == 480)
        #expect(top(1380) == 720)
        #expect(top(120) == 0)
    }

    @Test("the draft block stands in the hue of the calendar it lands in, with its active mark")
    func draftBlockHue() {
        let day = Self.date(12, 10)
        var draft = CalendarScreenDraft(
            slot: CalendarEditSlot(start: Self.date(12, 10, 9), end: Self.date(12, 10, 9, 30)))
        draft.target = CalendarEventWriteTarget(
            account: CalendarAccount(id: "a", email: "a@example.com", provider: .google),
            calendar: CalendarAccountCalendar(
                id: "green", accountID: "a", name: "Green", isPrimary: true, colorHex: "#33B679",
                accessRole: "writer", onlineMeetingProvider: nil))
        let shown = CalendarScreenGridModel.days(
            [day], inputs: CalendarPageInputs(), now: Self.date(12, 10, 8), draft: draft, calendar: Self.calendar)
        let block = shown[0].blocks.first { $0.block.id == .event("draft") }.map(\.block)
        #expect(block?.hue == .two, "the draft block keeps the rest gray instead of its calendar's hue")
        #expect(block?.isActive == true, "the draft block lost its active mark")
        #expect(block?.isDraft == true, "the draft block is not marked as the draft")
        // The hue the caller resolved from the default rule stands when no calendar is chosen.
        let plain = CalendarScreenDraft(
            slot: CalendarEditSlot(start: Self.date(12, 10, 9), end: Self.date(12, 10, 9, 30)))
        let resolved = CalendarScreenGridModel.days(
            [day], inputs: CalendarPageInputs(), now: Self.date(12, 10, 8), draft: plain, draftHue: .five,
            calendar: Self.calendar)
        #expect(resolved[0].blocks.first { $0.block.id == .event("draft") }?.block.hue == .five)
    }

    // MARK: Hosted

    private static func probe(
        mode: CalendarScreenMode, events: [UnifiedCalendarEvent], model: CalendarScreenModel,
        fixture: Fixture
    ) -> RenderedViewProbe<CalendarScreenGridView> {
        model.mode = mode
        let anchor = date(12, 10)
        fixture.appState.calendarPageDay = anchor
        let context = CalendarScreenContext(
            appState: fixture.appState, controller: fixture.controller, model: model,
            gate: CalendarScreenCommit(appState: fixture.appState, controller: fixture.controller, model: model),
            span: CalendarScreenSpan.make(mode: mode, anchor: anchor, gridWidth: 900, calendar: calendar),
            data: CalendarScreenData(
                inputs: CalendarPageInputs(events: events), recordedLanded: true, eventsLanded: true),
            now: date(12, 10, 13, 35), calendar: calendar)
        return RenderedViewProbe(CalendarScreenGridView(context: context), width: 900, height: 700)
    }

    @Test("a press on a block chooses it")
    func pressBlock() async throws {
        let fixture = try Fixture.make()
        // The press is the screen reader's default action, which joins as well as chooses
        // (the reach suite pins that), so the opener is replaced here: the join is recorded
        // and never reaches a browser.
        var opened: [URL] = []
        fixture.controller.openMeetingURL = { opened.append($0) }
        let model = CalendarScreenModel(store: nil)
        let event = Self.event("press", from: Self.date(12, 10, 15), to: Self.date(12, 10, 16))
        let probe = Self.probe(mode: .week, events: [event], model: model, fixture: fixture)
        defer { probe.close() }
        await probe.settle()
        let node = try #require(probe.node(containing: "Invented press"))
        #expect(node.press())
        #expect(model.chosenBlockID == .event(CalendarAnswers.key(event)))
        #expect(opened.map(\.absoluteString) == ["https://meet.example.com/x"])
    }

    @Test("a day head says its count and a press opens the day")
    func pressHead() async throws {
        let fixture = try Fixture.make()
        let model = CalendarScreenModel(store: nil)
        let event = Self.event("head", from: Self.date(12, 8, 15), to: Self.date(12, 8, 16))
        let probe = Self.probe(mode: .week, events: [event], model: model, fixture: fixture)
        defer { probe.close() }
        await probe.settle()
        let node = try #require(probe.node(containing: "December 8"))
        #expect(node.press())
        #expect(model.mode == .day)
        #expect(Self.calendar.isDate(fixture.appState.calendarPageDay, inSameDayAs: Self.date(12, 8)))
    }

    @Test("an empty day says so")
    func emptyDay() async throws {
        let fixture = try Fixture.make()
        let probe = Self.probe(mode: .day, events: [], model: CalendarScreenModel(store: nil), fixture: fixture)
        defer { probe.close() }
        await probe.settle()
        #expect(probe.strings.contains { $0.contains(CalendarCopy.Shared.nothingOnThisDay) })
    }
}
