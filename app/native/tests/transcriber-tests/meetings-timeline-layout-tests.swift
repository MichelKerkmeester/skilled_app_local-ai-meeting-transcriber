// ───────────────────────────────────────────────────────────────
// MODULE: Meetings Timeline Layout Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

@Suite("Meetings timeline layout")
@MainActor
struct MeetingsTimelineLayoutTests {
    private static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.firstWeekday = 2
        calendar.timeZone = .current
        return calendar
    }

    private static var now: Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: 10, hour: 13, minute: 35))!
    }

    private static func day(_ day: Int, _ hour: Int = 10, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    private static func meeting(_ id: Int64, _ title: String, _ date: Date, minutes: Double = 30,
                                status: MeetingStatus = .completed,
                                calendarEventID: String? = nil) -> MeetingRecord {
        MeetingRecord(id: id, title: title,
                      startTime: ISO8601DateFormatter().string(from: date),
                      durationSeconds: minutes * 60, rawTranscript: "", formattedNotes: "",
                      wordCount: 0, folderID: nil, calendarEventID: calendarEventID, status: status)
    }

    private static func event(_ id: String, _ title: String, _ date: Date, minutes: Double = 30,
                              allDay: Bool = false) -> UnifiedCalendarEvent {
        UnifiedCalendarEvent(id: id, title: title, startDate: date,
                              endDate: date.addingTimeInterval(minutes * 60),
                              isAllDay: allDay, source: .eventKit,
                              meetingURL: URL(string: "https://meet.example.com/abc-defg-hij"))
    }

    private static func drawingMeetings() -> [MeetingRecord] {
        [
            meeting(1, "Zorvane quarterly planning", day(10, 9, 53), minutes: 25),
            meeting(2, "Halvik launch standup", day(10, 11, 3), minutes: 24),
            meeting(3, "Quillet design review", day(9, 9, 53), minutes: 30),
            meeting(4, "Vantor budget review", day(9, 14), minutes: 41),
            meeting(5, "Brennix Labs onboarding", day(8, 10, 30), minutes: 35),
            meeting(6, "Telodo roadmap sync", day(7, 16, 45), minutes: 40),
            meeting(7, "Fen-Karu launch retro", day(4, 15, 15), minutes: 45),
            meeting(8, "Silparth hiring loop", day(3, 11), minutes: 50),
            meeting(9, "Quillet weekly sync", day(1, 13), minutes: 30),
        ]
    }

    private static func drawingEvents() -> [UnifiedCalendarEvent] {
        [
            event("drawing-quillet", "Quillet weekly sync", day(10, 14)),
            event("drawing-silparth", "Silparth hiring loop", day(10, 16), minutes: 45),
            event("drawing-telodo", "Telodo roadmap sync", day(10, 17), minutes: 45),
            event("drawing-training", "Brennix Labs training", day(11, 10), minutes: 60),
            event("drawing-beta", "Beta release check", day(11, 15)),
        ]
    }

    @Test("Two weeks stand newest first with the figures of the drawings")
    func twoWeeksAndFigures() {
        let timeline = MeetingsTimelineLayout.build(
            meetings: Self.drawingMeetings(), events: Self.drawingEvents(), now: Self.now,
            calendar: Self.calendar)
        #expect(timeline.weeks.map(\.title) == ["This week", "Last week"])
        #expect(timeline.weeks[0].facts == "Week 50 · 6 recorded, 3h 15m · 5 to come")
        #expect(timeline.weeks[1].facts == "Week 49 · 3 recorded, 2h 5m")
        #expect(timeline.weeks[0].days.map { Self.calendar.component(.day, from: $0.date) } == [11, 10, 9, 8, 7])
        #expect(timeline.weeks[1].days.map { Self.calendar.component(.day, from: $0.date) } == [4, 3, 1])
        #expect(timeline.windowStartHour == 8)
        #expect(timeline.windowEndHour == 19)
        #expect(timeline.entries.first?.title == "Brennix Labs training")
        #expect(timeline.meetingIDs == [1, 2, 3, 4, 5, 6, 7, 8, 9])
    }

    @Test("The axis keeps 8 as its start, ends at the full hour after the last card and widens for an outside card")
    func axisHours() {
        let timeline = MeetingsTimelineLayout.build(
            meetings: Self.drawingMeetings(), events: Self.drawingEvents(), now: Self.now,
            calendar: Self.calendar)
        #expect(timeline.windowStartHour == 8)
        #expect(timeline.windowEndHour == 19)
        let wider = MeetingsTimelineLayout.build(
            meetings: [Self.meeting(1, "Early call", Self.day(8, 7, 15), minutes: 30),
                       Self.meeting(2, "Late call", Self.day(7, 20, 0), minutes: 30)],
            events: [], now: Self.now, calendar: Self.calendar)
        #expect(wider.windowStartHour == 7)
        #expect(wider.windowEndHour == 22)
    }

    @Test("Every card stands whole, without a sideways scroll at 1120 points and with one when the room is short")
    @MainActor
    func gridHoldsEveryCard() {
        let zoom = TranscriberTheme.zoom.factor
        let detailWidth = rem(1120) - rem(DashboardWindowLayout.sidebarWidth) - TranscriberTheme.hairline
        let paneWidth = TranscriberFluidLength.sidePanel.points(width: detailWidth, factor: zoom)
        #expect(!MeetingsDeskMetrics.isFolded(page: detailWidth, factor: zoom))
        let labelWidth = rem(TodayTimelineMetrics.hourLabelWidth)
        let least = rem(MeetingsTimelineMetrics.leastHourWidth)
        let viewport = detailWidth - TranscriberTheme.hairline - paneWidth - rem(MeetingsTimelineMetrics.dayColumnWidth)
        func check(_ timeline: MeetingsTimeline, viewport: CGFloat, scrolls: Bool) {
            let source = Self.source(timeline: timeline, chosenID: nil)
            let grid = MeetingsTimelineLayout.grid(
                timeline: timeline, viewport: viewport, axisLeading: labelWidth / 2, labelWidth: labelWidth,
                least: least, calendar: Self.calendar, cardWidth: { source.cardWidth($0) })
            #expect(grid.hourWidth >= least)
            #expect((grid.laneWidth > viewport + 0.001) == scrolls, "\(grid) in \(viewport)")
            for card in timeline.entries {
                let hours = MeetingsTimelineLayout.hoursFromDayStart(
                    card.start, dayStart: Self.calendar.startOfDay(for: card.start)) - Double(timeline.windowStartHour)
                #expect(labelWidth / 2 + CGFloat(hours) * grid.hourWidth + source.cardWidth(card) <= grid.laneWidth)
            }
        }
        let drawing = MeetingsTimelineLayout.build(
            meetings: Self.drawingMeetings(), events: Self.drawingEvents(), now: Self.now, calendar: Self.calendar)
        check(drawing, viewport: viewport, scrolls: false)
        check(drawing, viewport: viewport / 2, scrolls: true)
        let late = MeetingsTimelineLayout.build(
            meetings: [Self.meeting(1, "Late evening call", Self.day(8, 23, 30), minutes: 20)],
            events: [], now: Self.now, calendar: Self.calendar)
        #expect(late.windowEndHour == 24)
        check(late, viewport: viewport, scrolls: true)
    }

    @Test("The line of now ends at the foot of today's row and nowhere else")
    func nowLineEndsAtToday() {
        let timeline = MeetingsTimelineLayout.build(
            meetings: Self.drawingMeetings(), events: Self.drawingEvents(), now: Self.now,
            calendar: Self.calendar)
        let today = Self.calendar.startOfDay(for: Self.now)
        let lineDates = MeetingsTimelineLayout.nowLineDates(weeks: timeline.weeks)
        #expect(lineDates == Set(timeline.weeks.flatMap(\.days).map(\.date).filter { $0 >= today }))
        #expect(lineDates.contains(today))
        #expect(!lineDates.contains(Self.calendar.startOfDay(for: Self.day(9))))
        #expect(!lineDates.contains(Self.calendar.startOfDay(for: Self.day(4))))
        let noToday = MeetingsTimelineLayout.build(
            meetings: [Self.meeting(1, "Last week sync", Self.day(4, 15, 15), minutes: 45)],
            events: [], now: Self.now, calendar: Self.calendar)
        #expect(MeetingsTimelineLayout.nowLineDates(weeks: noToday.weeks).isEmpty)
    }

    @Test("An older meeting counts as older and an unreadable start stands in no week")
    func olderAndUnreadable() {
        let broken = MeetingRecord(id: 99, title: "Broken", startTime: "", durationSeconds: 0,
                                   rawTranscript: "", formattedNotes: "", wordCount: 0, folderID: nil)
        let november = Self.calendar.date(from: DateComponents(year: 2026, month: 11, day: 20, hour: 11))!
        let timeline = MeetingsTimelineLayout.build(
            meetings: Self.drawingMeetings()
                + [Self.meeting(10, "November sync", november), broken],
            events: [], now: Self.now, calendar: Self.calendar)
        #expect(timeline.olderMeetingCount == 1)
        #expect(timeline.scopedMeetingCount == 11)
        #expect(!timeline.meetingIDs.contains(99))
        #expect(timeline.weeks[1].days.flatMap(\.cards).map(\.title).contains("Fen-Karu launch retro"))
    }

    @Test("An empty scope keeps both week headings with No meetings")
    func emptyWeeks() {
        let timeline = MeetingsTimelineLayout.build(meetings: [], events: [], now: Self.now,
                                                    calendar: Self.calendar)
        #expect(timeline.weeks.count == 2)
        #expect(timeline.isEmpty)
        #expect(timeline.weeks.allSatisfy { $0.facts.contains("No meetings") && $0.days.isEmpty })
    }

    @Test("A stored event stands once as its meeting, and ended and all day events stand nowhere")
    func eventDedup() {
        let stored = Self.meeting(5, "Stored sync", Self.day(10, 15), calendarEventID: "stored-event")
        let timeline = MeetingsTimelineLayout.build(
            meetings: [stored],
            events: [
                Self.event("stored-event", "Stored sync", Self.day(10, 15)),
                Self.event("ended-event", "Morning call", Self.day(10, 9)),
                Self.event("holiday", "Holiday", Self.day(10, 10), allDay: true),
                Self.event("later-event", "Later call", Self.day(10, 16)),
            ],
            now: Self.now, calendar: Self.calendar)
        #expect(timeline.entries.map(\.title) == ["Stored sync", "Later call"])
    }

    @Test("Four overlapping meetings take four lanes and a later card returns to the first")
    func lanes() throws {
        let meetings = (0..<4).map { index in
            Self.meeting(Int64(index + 1), "Overlap \(index + 1)", Self.day(9, 9, index * 5), minutes: 90)
        } + [Self.meeting(9, "Afternoon sync", Self.day(9, 15), minutes: 30)]
        let timeline = MeetingsTimelineLayout.build(meetings: meetings, events: [], now: Self.now,
                                                    calendar: Self.calendar)
        let day = try #require(timeline.weeks[0].days.first)
        let laid = MeetingsTimelineLayout.frames(
            cards: day.cards, windowStartHour: timeline.windowStartHour, hourWidth: 50,
            axisLeading: 20, contentWidth: 520, gap: 4, minimumWidth: 136, maximumWidth: 176,
            actionMaximumWidth: 236, barLeastWidth: 4, recordingID: nil, now: Self.now,
            calendar: Self.calendar, idealWidth: { _ in 148 }, hasAction: { _ in false })
        #expect(laid.laneCount == 4)
        #expect(laid.frames.map(\.lane) == [0, 1, 2, 3, 0])
        #expect(laid.frames.allSatisfy { $0.barWidth > 0 })
    }

    @Test("A live card bar runs to now and a note without a second has no bar")
    func liveAndNoteBars() throws {
        let timeline = MeetingsTimelineLayout.build(
            meetings: [
                Self.meeting(1, "Live sync", Self.day(10, 13), minutes: 35, status: .recording),
                Self.meeting(2, "Quiet note", Self.day(10, 10), minutes: 0, status: .noteOnly),
            ],
            events: [], recordingID: 1, now: Self.now, calendar: Self.calendar)
        let day = try #require(timeline.weeks[0].days.first)
        let laid = MeetingsTimelineLayout.frames(
            cards: day.cards, windowStartHour: timeline.windowStartHour, hourWidth: 60,
            axisLeading: 20, contentWidth: 620, gap: 4, minimumWidth: 136, maximumWidth: 176,
            actionMaximumWidth: 236, barLeastWidth: 4, recordingID: 1, now: Self.now,
            calendar: Self.calendar, idealWidth: { _ in 148 }, hasAction: { _ in false })
        let live = try #require(laid.frames.first { $0.card.title == "Live sync" })
        let note = try #require(laid.frames.first { $0.card.title == "Quiet note" })
        #expect(abs(live.barWidth - 35) <= 1)
        #expect(note.barWidth == 0)
        #expect(MeetingsTimelineLayout.facts(
            cards: day.cards, weekStart: Self.day(7), recordingID: 1, calendar: Self.calendar)
            .contains("1 live"))
    }

    @Test("Arrows walk across days and stay inside a day left and right")
    func keyboardTargets() {
        let timeline = MeetingsTimelineLayout.build(
            meetings: Self.drawingMeetings(), events: Self.drawingEvents(), now: Self.now,
            calendar: Self.calendar)
        func target(_ current: TodayCardID?, _ direction: TranscriberTileGridDirection) -> TodayCardID? {
            MeetingsTimelineLayout.target(in: timeline, current: current, direction: direction)
        }
        #expect(target(nil, .down) == .event("drawing-training"))
        #expect(target(.event("drawing-training"), .down) == .event("drawing-beta"))
        #expect(target(.event("drawing-beta"), .down) == .meeting(1))
        #expect(target(.meeting(1), .up) == .event("drawing-beta"))
        #expect(target(.meeting(1), .right) == .meeting(2))
        #expect(target(.meeting(2), .right) == .event("drawing-quillet"))
        #expect(target(.meeting(1), .left) == nil)
        #expect(target(.meeting(9), .down) == nil)
    }

    @Test("A week that starts on Sunday in the locale still holds the right days")
    func sundayWeekStart() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.firstWeekday = 1
        calendar.timeZone = .current
        let timeline = MeetingsTimelineLayout.build(
            meetings: Self.drawingMeetings(), events: [], now: Self.now, calendar: calendar)
        #expect(calendar.component(.weekday, from: timeline.weeks[0].start) == 1)
        #expect(timeline.weeks[0].days.flatMap(\.cards).map(\.id).contains(.meeting(6)))
        #expect(timeline.weeks[1].days.flatMap(\.cards).map(\.id).contains(.meeting(7)))
        #expect(!timeline.weeks[0].days.flatMap(\.cards).map(\.id).contains(.meeting(7)))
    }

    @Test("A meeting past midnight stands on its start day with the axis widened to its end")
    func midnightCrossing() {
        let timeline = MeetingsTimelineLayout.build(
            meetings: [Self.meeting(1, "Late sync", Self.day(9, 23, 30), minutes: 120)],
            events: [], now: Self.now, calendar: Self.calendar)
        #expect(timeline.windowEndHour == 24)
        #expect(timeline.weeks[0].days.first?.date == Self.calendar.startOfDay(for: Self.day(9)))
    }

    @Test("The pane takes the side panel width and the fold stands at the narrow breakpoint")
    func paneAndFoldWidths() {
        #expect(TranscriberFluidLength.sidePanel.points(width: 923, factor: 1) == 284)
        #expect(MeetingsDeskMetrics.isFolded(page: 759, factor: 1))
        #expect(!MeetingsDeskMetrics.isFolded(page: 760, factor: 1))
        #expect(TimelineStripLogic.hourWidth(viewport: 200, hours: 10, least: 44) == 44)
        #expect(MeetingsTimelineMetrics.rowHeight(laneCount: 1) == rem(44))
    }

    @Test("The rows read their axis, headings and cards with times in order")
    @MainActor
    func rowsAreReadable() throws {
        let timeline = MeetingsTimelineLayout.build(
            meetings: Self.drawingMeetings(), events: Self.drawingEvents(), now: Self.now,
            calendar: Self.calendar)
        let source = MeetingsTimelineSource(
            timeline: timeline, now: Self.now, recordingID: nil, isPaused: false, recordedTime: nil,
            markedID: .meeting(1), chosenID: nil, isSearching: false,
            menuSections: { _ in [] },
            rowAction: { _ in TodayCardRowAction(action: .none, label: "", shortcut: .returnKey, spokenShortcut: "") },
            captureMode: { _ in nil },
            select: { _ in }, mark: { _ in }, open: { _ in }, runRowAction: { _, _ in },
            setCaptureMode: { _, _ in }, menuClosed: {})
        #expect(source.nextEventID == .event("drawing-quillet"))
        let probe = RenderedViewProbe(MeetingsTimelineList(
            source: source, accessNotice: nil, onGrantAccess: {}, onDismissAccess: {}),
            width: rem(640), height: rem(500))
        defer { probe.close() }
        let container = try #require(probe.node(label: "Meetings timeline"))
        let week = try #require(probe.node(containing: "This week"))
        #expect((week.label ?? "").contains("Week 50"))
        #expect((week.label ?? "").contains("5 to come"))
        let todayLabel = "Today, "
            + Self.now.formatted(.dateTime.weekday(.wide).day().month(.wide))
        let today = try #require(probe.node(label: todayLabel))
        #expect(today.frame.minY < week.frame.minY)
        let zorvane = try #require(probe.node(containing: "Zorvane quarterly planning"))
        #expect((zorvane.label ?? "").contains("9:53"))
        #expect((zorvane.label ?? "").contains("25m"))
        #expect(container.frame.width == rem(640))
    }

    private static func source(timeline: MeetingsTimeline, chosenID: TodayCardID?) -> MeetingsTimelineSource {
        MeetingsTimelineSource(
            timeline: timeline, now: Self.now, recordingID: nil, isPaused: false, recordedTime: nil,
            markedID: chosenID, chosenID: chosenID, isSearching: false,
            menuSections: { _ in [] },
            rowAction: { _ in TodayCardRowAction(action: .none, label: "", shortcut: .returnKey, spokenShortcut: "") },
            captureMode: { _ in nil },
            select: { _ in }, mark: { _ in }, open: { _ in }, runRowAction: { _, _ in },
            setCaptureMode: { _, _ in }, menuClosed: {})
    }

    @Test("At 520 points the Timeline opens where the present time shows, and a chosen meeting sets the place")
    @MainActor
    func scrollPlaceAt520() async throws {
        let timeline = MeetingsTimelineLayout.build(
            meetings: Self.drawingMeetings(), events: Self.drawingEvents(), now: Self.now,
            calendar: Self.calendar)
        func horizontalMetrics(chosenID: TodayCardID?) async throws -> (offset: CGFloat, width: CGFloat) {
            let probe = RenderedViewProbe(
                MeetingsTimelineList(source: Self.source(timeline: timeline, chosenID: chosenID),
                                     accessNotice: nil, onGrantAccess: {}, onDismissAccess: {}),
                width: rem(520), height: rem(520))
            await probe.settle(40, milliseconds: 20)
            defer { probe.close() }
            let horizontal = try #require(probe.scrollViews.first { scroll in
                (scroll.documentView?.frame.width ?? 0) > scroll.contentView.bounds.width + 1
            })
            return (horizontal.contentView.bounds.origin.x, horizontal.contentView.bounds.width)
        }
        let nowMetrics = try await horizontalMetrics(chosenID: nil)
        let viewport = nowMetrics.width
        let labelWidth = rem(TodayTimelineMetrics.hourLabelWidth)
        let source = Self.source(timeline: timeline, chosenID: nil)
        let grid = MeetingsTimelineLayout.grid(
            timeline: timeline, viewport: viewport - rem(MeetingsTimelineMetrics.dayColumnWidth),
            axisLeading: labelWidth / 2, labelWidth: labelWidth,
            least: rem(MeetingsTimelineMetrics.leastHourWidth), cardWidth: { source.cardWidth($0) })
        let hourWidth = grid.hourWidth
        let contentWidth = rem(MeetingsTimelineMetrics.dayColumnWidth) + grid.laneWidth
        let nowRelative = MeetingsTimelineLayout.hoursFromDayStart(Self.now, dayStart: Self.calendar.startOfDay(for: Self.now))
            - Double(timeline.windowStartHour)
        let nowX = rem(MeetingsTimelineMetrics.dayColumnWidth) + labelWidth / 2 + CGFloat(nowRelative) * hourWidth
        let maxOffset = max(0, contentWidth - viewport)
        let expected = min(max(nowX - viewport / 2, 0), maxOffset)
        #expect(abs(nowMetrics.offset - expected) <= 2)
        #expect(nowMetrics.offset > 10)
        let chosenOffset = try await horizontalMetrics(chosenID: .meeting(1)).offset
        #expect(chosenOffset < nowMetrics.offset - 10)
    }

    @Test("the scroll place stands on the chosen card or the present time, and re-centres at once while the preview edge is pulled")
    func horizontalAnchorChoice() {
        func anchor(_ chosenID: TodayCardID?, _ pulling: Bool) -> MeetingsTimelineLayout.HorizontalAnchor {
            MeetingsTimelineLayout.horizontalAnchor(
                chosenID: chosenID, isPullingWidth: pulling, cardAnchor: { _ in "card" }, nowAnchor: "now")
        }
        #expect(anchor(nil, false).id == "now")
        #expect(anchor(nil, false).animated)
        #expect(anchor(.meeting(7), false).id == "card")
        #expect(anchor(.meeting(7), false).animated)
        #expect(anchor(.meeting(7), true).id == "card")
        #expect(!anchor(.meeting(7), true).animated)
        #expect(anchor(nil, true).id == "now")
        #expect(!anchor(nil, true).animated)
    }

    @Test("In a grid that is scrolled sideways the line of now crosses the week heading at the hour it has in the day row")
    @MainActor
    func nowLineStaysStraightWhenScrolled() async throws {
        let timeline = MeetingsTimelineLayout.build(
            meetings: Self.drawingMeetings(), events: Self.drawingEvents(), now: Self.now,
            calendar: Self.calendar)
        let probe = RenderedViewProbe(
            MeetingsTimelineList(source: Self.source(timeline: timeline, chosenID: nil),
                                 accessNotice: nil, onGrantAccess: {}, onDismissAccess: {}),
            width: rem(520), height: rem(520))
        defer { probe.close() }
        await probe.settle(40, milliseconds: 20)
        let scrolled = probe.scrollViews.map(\.contentView.bounds.origin.x).max() ?? 0
        #expect(scrolled > 10)
        let view = try #require(probe.window.contentView)
        let bitmap = try #require(view.bitmapImageRepForCachingDisplay(in: view.bounds))
        view.cacheDisplay(in: view.bounds, to: bitmap)
        let scale = CGFloat(bitmap.pixelsWide) / view.bounds.width
        /// The column with the most red in the rows an element covers. The line runs behind the
        /// cards of a day, so there only a part of its height shows.
        func redColumn(of node: RenderedAccessibilityNode, leastShown: Double) throws -> Int {
            let top = Int((probe.window.frame.maxY - node.frame.maxY) * scale)
            let rows = max(0, top)..<min(bitmap.pixelsHigh, top + Int(node.frame.height * scale))
            let counts = (0..<bitmap.pixelsWide).map { x in
                rows.filter { y in
                    guard let pixel = bitmap.colorAt(x: x, y: y)?.usingColorSpace(.sRGB) else { return false }
                    return pixel.redComponent - max(pixel.greenComponent, pixel.blueComponent) > 0.15
                }.count
            }
            let most = try #require(counts.max())
            #expect(Double(most) > leastShown * Double(rows.count), "\(most) of \(rows.count): no line runs through \(node.label ?? "")")
            return try #require(counts.firstIndex(of: most))
        }
        let heading = try redColumn(of: try #require(probe.node(containing: "This week")), leastShown: 0.5)
        let today = try redColumn(of: try #require(probe.nodes.first { ($0.label ?? "").hasPrefix("Today, ") }), leastShown: 0.15)
        #expect(abs(heading - today) <= 1, "heading \(heading) today \(today)")
    }
}
