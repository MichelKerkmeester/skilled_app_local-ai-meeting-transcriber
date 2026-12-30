// ───────────────────────────────────────────────────────────────
// MODULE: Meetings Week Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import EventKit
import Foundation
import Testing
import TranscriberCore
@testable import TranscriberApp

@Suite("Meetings week")
struct MeetingsWeekTests {
    private let calendar = Calendar(identifier: .gregorian)
    // Thursday 10 December 2026, 13:35, the drawn day.
    private var now: Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: 10, hour: 13, minute: 35))!
    }

    private func day(_ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: month, day: day))!
    }

    @Test("The week opens on Monday and holds seven days")
    func weekOpensOnMonday() {
        #expect(MeetingsWeekLogic.weekStart(of: now, calendar: calendar) == day(12, 7))
        #expect(MeetingsWeekLogic.days(of: day(12, 7), calendar: calendar).count == 7)
        #expect(MeetingsWeekLogic.days(of: day(12, 7), calendar: calendar).last == day(12, 13))
        #expect(MeetingsWeekLogic.weekTitle(of: day(12, 7), calendar: calendar) == "Week 50")
        #expect(MeetingsWeekLogic.rangeTitle(of: day(12, 7), calendar: calendar) == "7 to 13 December 2026")
    }

    @Test("A busy rest of this week opens this week with no ring")
    func busyRestOpensThisWeek() {
        let choice = MeetingsWeekLogic.openingWeek(now: now, busyDays: [day(12, 11)], calendar: calendar)
        #expect(choice.weekStart == day(12, 7))
        #expect(choice.firstBusyDay == nil)
        #expect(choice.hasComing)
    }

    @Test("An empty rest of this week opens the next busy week and rings its first busy day")
    func emptyRestOpensNextBusyWeek() {
        let choice = MeetingsWeekLogic.openingWeek(now: now, busyDays: [day(12, 9), day(12, 16), day(12, 18)], calendar: calendar)
        #expect(choice.weekStart == day(12, 14))
        #expect(choice.firstBusyDay == day(12, 16))
        #expect(choice.hasComing)
        // The ring is never today: today keeps its filled circle in this week.
        let thisWeek = MeetingsWeekLogic.openingWeek(now: now, busyDays: [day(12, 10)], calendar: calendar)
        #expect(thisWeek.firstBusyDay == nil)
    }

    @Test("With nothing coming the strip shows this week and says so")
    func nothingComingShowsThisWeek() {
        let pastOnly = MeetingsWeekLogic.openingWeek(now: now, busyDays: [day(12, 7), day(12, 9)], calendar: calendar)
        #expect(pastOnly.weekStart == day(12, 7))
        #expect(pastOnly.firstBusyDay == nil)
        #expect(!pastOnly.hasComing)
        let empty = MeetingsWeekLogic.openingWeek(now: now, busyDays: [], calendar: calendar)
        #expect(empty.weekStart == day(12, 7))
        #expect(!empty.hasComing)
    }

    @Test("A busy day shows three blocks and holds the rest behind its count")
    func dayOverflow() {
        let cards = (0..<5).map { index in
            TodayCard(id: .event("event-\(index)"), kind: .upcoming, title: "Meeting \(index)",
                      start: day(12, 10).addingTimeInterval(Double(index) * 3_600),
                      end: day(12, 10).addingTimeInterval(Double(index) * 3_600 + 1_800))
        }
        let days = MeetingsWeekLogic.days(cards, of: day(12, 7), calendar: calendar)
        let thursday = days.first { calendar.isDate($0.day, inSameDayAs: day(12, 10)) }
        #expect(thursday?.shown.count == 3)
        #expect(thursday?.overflow == 2)
        #expect(days.compactMap { $0.overflow }.allSatisfy { $0 == 0 || $0 == 2 })
        #expect(MeetingsWeekLogic.busyDays(cards, calendar: calendar) == [day(12, 10)])
    }

    @Test("The short range drops the year and keeps one line where the full words do not fit")
    func shortRange() {
        #expect(MeetingsWeekLogic.rangeTitle(of: day(12, 7), calendar: calendar, short: true)
            == "7 to 13 Dec")
        #expect(MeetingsWeekLogic.rangeTitle(of: day(11, 30), calendar: calendar, short: true)
            == "30 Nov to 6 Dec")
        #expect(MeetingsWeekLogic.rangeTitle(of: day(11, 30), calendar: calendar)
            == "30 November to 6 December 2026")
    }

    @Test("A block that ended before now reads as past, and a live block never does")
    func pastFromEndTime() {
        func card(_ id: String, kind: TodayCard.Kind, start: Date, end: Date) -> TodayCard {
            TodayCard(id: .event(id), kind: kind, title: "Meeting \(id)", start: start, end: end)
        }
        let endedEvent = card("ended", kind: .upcoming,
                              start: day(12, 9).addingTimeInterval(10 * 3_600),
                              end: day(12, 9).addingTimeInterval(11 * 3_600))
        #expect(MeetingsWeekLogic.isPast(endedEvent, now: now))
        let comingEvent = card("coming", kind: .upcoming,
                               start: day(12, 10).addingTimeInterval(14 * 3_600),
                               end: day(12, 10).addingTimeInterval(14 * 3_600 + 1_800))
        #expect(!MeetingsWeekLogic.isPast(comingEvent, now: now))
        let live = card("live", kind: .live,
                        start: day(12, 10).addingTimeInterval(13 * 3_600), end: now)
        #expect(!MeetingsWeekLogic.isPast(live, now: now))
        let recordedNoLength = card("recorded", kind: .recorded(.completed),
                                    start: day(12, 10).addingTimeInterval(9 * 3_600),
                                    end: day(12, 10).addingTimeInterval(9 * 3_600))
        #expect(MeetingsWeekLogic.isPast(recordedNoLength, now: now))
    }

    @Test("The calendar line stands only with a notice and an unfolded week")
    func calendarAccessLineVisibility() {
        let notice = CalendarAccessNotice(message: MeetingsCopy.TodayOverview.calendarAccessOff,
                                          action: MeetingsCopy.TodayOverview.openSystemSettings)
        #expect(MeetingsWeekLogic.showsCalendarAccessLine(notice: notice, isFolded: false))
        #expect(!MeetingsWeekLogic.showsCalendarAccessLine(notice: notice, isFolded: true))
        #expect(!MeetingsWeekLogic.showsCalendarAccessLine(notice: nil, isFolded: false))
        #expect(!MeetingsWeekLogic.showsCalendarAccessLine(notice: nil, isFolded: true))
    }

    @Test("No notice stands while the access is given or readable through an account")
    func calendarAccessNoticeStates() {
        #expect(CalendarAccessSnapshot(status: .fullAccess, accountReadable: false).notice == nil)
        #expect(CalendarAccessSnapshot(status: .authorized, accountReadable: false).notice == nil)
        #expect(CalendarAccessSnapshot(status: .denied, accountReadable: true).notice == nil)
        #expect(CalendarAccessSnapshot(status: .denied, accountReadable: false).notice
            == CalendarAccessNotice(message: MeetingsCopy.TodayOverview.calendarAccessOff,
                                    action: MeetingsCopy.TodayOverview.openSystemSettings))
        #expect(CalendarAccessSnapshot(status: .notDetermined, accountReadable: false).notice?.action
            == MeetingsCopy.TodayOverview.allowAccess)
        #expect(CalendarAccessSnapshot(status: .writeOnly, accountReadable: false).notice?.message
            == MeetingsCopy.TodayOverview.calendarAccessAddOnly)
    }

    @Test("One day column holds its room at every page width")
    func columnWidth() {
        #expect(MeetingsWeekLogic.columnWidth(pageWidth: 724) == 92)
        #expect(MeetingsWeekLogic.columnWidth(pageWidth: 374) == 42)
        #expect(MeetingsWeekLogic.columnWidth(pageWidth: 20) == 0)
    }

    private func record(_ id: Int64, _ start: Date, minutes: Double = 30,
                        status: MeetingStatus = .completed, eventID: String? = nil) -> MeetingRecord {
        MeetingRecord(id: id, title: "Meeting \(id)",
                      startTime: ISO8601DateFormatter().string(from: start),
                      durationSeconds: minutes * 60, rawTranscript: "", formattedNotes: "",
                      wordCount: 0, folderID: nil, calendarEventID: eventID, status: status)
    }

    private func upcomingEvent(_ id: String, _ start: Date) -> UnifiedCalendarEvent {
        UnifiedCalendarEvent(id: id, title: "Event \(id)", startDate: start,
                             endDate: start.addingTimeInterval(1_800), isAllDay: false,
                             source: .eventKit, meetingURL: nil)
    }

    @Test("A stored meeting stands once in place of its event")
    func storedMeetingNotDoubled() {
        let start = day(12, 11).addingTimeInterval(10 * 3_600)
        let events = MeetingsWeekLogic.events(
            meetings: [record(1, start, eventID: "sync")], recordingID: nil,
            upcoming: [upcomingEvent("sync", start), upcomingEvent("other", start.addingTimeInterval(3_600))],
            now: now, calendar: calendar)
        #expect(events.map(\.id) == [.meeting(1), .event("other")])
    }

    @Test("A recording that still runs stands live, and one without an end stands recorded")
    func liveAndInterrupted() {
        let live = MeetingsWeekLogic.events(
            meetings: [record(1, now.addingTimeInterval(-600), status: .recording)],
            recordingID: 1, upcoming: [], now: now, calendar: calendar)
        #expect(live.first?.kind == .live)
        let stopped = MeetingsWeekLogic.events(
            meetings: [record(2, now.addingTimeInterval(-3 * 86_400), status: .recording)],
            recordingID: nil, upcoming: [], now: now, calendar: calendar)
        #expect(stopped.first?.kind == .recorded(.recording))
    }

    @Test("A light row past the loaded records stands in its week, once")
    func lightRowStandsOnce() {
        let start = day(12, 9).addingTimeInterval(9 * 3_600)
        let row = FolderMeetingRow(id: 7, title: "Light meeting",
                                   startTime: ISO8601DateFormatter().string(from: start),
                                   durationSeconds: 1_800, folderID: nil)
        let events = MeetingsWeekLogic.events(
            meetings: [], lightRows: [row], recordingID: nil,
            upcoming: [upcomingEvent("light", start)], now: now, calendar: calendar)
        // The light row stands in time order beside the event at the same start.
        #expect(events.contains { $0.id == .meeting(7) })
        #expect(events.map(\.start) == events.map(\.start).sorted())
    }

    @Test("A light row with a calendar occurrence stands once for its event")
    func lightRowWithOccurrenceStandsOnce() throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("week-light-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = DictationStore(databaseURL: directory.appendingPathComponent("t.db"))
        try store.migrateIfNeeded()
        let start = day(12, 9).addingTimeInterval(9 * 3_600)
        let occurrence = CalendarOccurrenceReference(
            provider: .eventKit, calendarID: nil, eventID: "light-sync",
            seriesID: "light-series", originalStartTime: start)
        let id = try store.insertMeeting(
            title: "Light sync", calendarEventID: nil, startTime: start,
            endTime: start.addingTimeInterval(1_800), rawTranscript: "",
            formattedNotes: "", micAudioPath: nil, systemAudioPath: nil,
            calendarOccurrence: occurrence, folderID: nil)
        try store.updateMeetingStatus(id: id, status: .failed)
        let rows = try store.folderMeetingRows()
        let event = UnifiedCalendarEvent(
            id: "light-sync", title: "Light sync", startDate: start,
            endDate: start.addingTimeInterval(1_800), isAllDay: false,
            source: .eventKit, calendarOccurrence: occurrence)
        let cards = MeetingsWeekLogic.events(
            meetings: [], lightRows: rows, recordingID: nil,
            upcoming: [event], now: now, calendar: calendar)
        #expect(cards.map(\.id) == [.meeting(id)])
        #expect(cards.first?.kind == .recorded(.failed))
    }

    @Test("A light row that is not recording now is not drawn live")
    func lightRowNotLiveWithoutRecordingStatus() {
        let start = now.addingTimeInterval(-600)
        let row = FolderMeetingRow(id: 9, title: "Quiet meeting",
                                   startTime: ISO8601DateFormatter().string(from: start),
                                   durationSeconds: 600, folderID: nil)
        let cards = MeetingsWeekLogic.events(
            meetings: [], lightRows: [row], recordingID: 9,
            upcoming: [], now: now, calendar: calendar)
        #expect(cards.first?.kind == .recorded(.completed))
    }

    @Test("Hidden empty days keep only busy days, and an empty week stands whole")
    func visibleDays() {
        let cal = Calendar(identifier: .gregorian)
        func weekDay(_ dayOfMonth: Int, blocks: Int) -> MeetingsWeekDay {
            let date = cal.date(
                from: DateComponents(year: 2026, month: 12, day: dayOfMonth))!
            let cards = (0..<blocks).map { index in
                TodayCard(id: .event("d\(dayOfMonth)-\(index)"), kind: .upcoming,
                          title: "Meeting \(index)",
                          start: date.addingTimeInterval(Double(index) * 3_600),
                          end: date.addingTimeInterval(Double(index) * 3_600 + 1_800))
            }
            return MeetingsWeekDay(day: date, shown: cards, overflow: 0)
        }
        let week = [weekDay(7, blocks: 1), weekDay(8, blocks: 0), weekDay(9, blocks: 2),
                    weekDay(10, blocks: 0), weekDay(11, blocks: 0), weekDay(12, blocks: 0),
                    weekDay(13, blocks: 0)]
        #expect(MeetingsWeekLogic.visibleDays(week, hidesEmpty: false) == week)
        #expect(MeetingsWeekLogic.visibleDays(week, hidesEmpty: true).map(\.day)
            == [day(12, 7), day(12, 9)])
        #expect(MeetingsWeekLogic.hiddenDayCount(week, hidesEmpty: true) == 5)
        #expect(MeetingsWeekLogic.hiddenDayCount(week, hidesEmpty: false) == 0)
        let empty = week.map { MeetingsWeekDay(day: $0.day, shown: [], overflow: 0) }
        #expect(MeetingsWeekLogic.visibleDays(empty, hidesEmpty: true) == empty)
        #expect(MeetingsWeekLogic.columnWidth(pageWidth: 724, shownCount: 7) == 92)
        #expect(abs(MeetingsWeekLogic.columnWidth(pageWidth: 724, shownCount: 3) - 225.333) < 0.5)
        #expect(MeetingsWeekLogic.columnWidth(pageWidth: 724, shownCount: 1) == 692)
    }

    /// A day column for the shown-days rule, with invented blocks.
    private func column(_ date: Date, blocks: Int, calendar: Calendar) -> MeetingsWeekDay {
        let cards = (0..<blocks).map { index in
            TodayCard(id: .event("col-\(Int(date.timeIntervalSince1970))-\(index)"), kind: .upcoming,
                      title: "Meeting \(index)",
                      start: date.addingTimeInterval(Double(index) * 3_600),
                      end: date.addingTimeInterval(Double(index) * 3_600 + 1_800))
        }
        return MeetingsWeekDay(day: date, shown: cards, overflow: 0)
    }

    @Test("The past-days choice hides the days before today in the week that holds it")
    func pastDaysThisWeek() {
        let week = (7...13).map { column(day(12, $0), blocks: 0, calendar: calendar) }
        let today = day(12, 10)
        let all = MeetingsWeekLogic.shownDays(week, today: today, hidesEmpty: false,
                                               hidesPast: false, calendar: calendar)
        #expect(all.count == 7)
        // Today stands first, also empty, and the days after it keep their place.
        let kept = MeetingsWeekLogic.shownDays(week, today: today, hidesEmpty: false,
                                               hidesPast: true, calendar: calendar)
        #expect(kept.map(\.day) == [day(12, 10), day(12, 11), day(12, 12), day(12, 13)])
    }

    @Test("A week wholly past or ahead keeps its days under the past-days choice")
    func pastDaysOtherWeeks() {
        let lastWeek = (0..<7).map { column(day(11, 30).addingTimeInterval(Double($0) * 86_400), blocks: 1, calendar: calendar) }
        let nextWeek = (14...20).map { column(day(12, $0), blocks: 1, calendar: calendar) }
        let today = day(12, 10)
        #expect(MeetingsWeekLogic.shownDays(lastWeek, today: today, hidesEmpty: false,
                                            hidesPast: true, calendar: calendar).count == 7)
        #expect(MeetingsWeekLogic.shownDays(nextWeek, today: today, hidesEmpty: false,
                                            hidesPast: true, calendar: calendar).count == 7)
    }

    @Test("At midnight the strip follows the new day")
    func pastDaysMidnight() {
        let week = (7...13).map { column(day(12, $0), blocks: 0, calendar: calendar) }
        let beforeMidnight = day(12, 9).addingTimeInterval(23 * 3_600 + 59 * 60)
        let afterMidnight = day(12, 10).addingTimeInterval(60)
        let before = MeetingsWeekLogic.shownDays(week, today: beforeMidnight, hidesEmpty: false,
                                                 hidesPast: true, calendar: calendar)
        let after = MeetingsWeekLogic.shownDays(week, today: afterMidnight, hidesEmpty: false,
                                                hidesPast: true, calendar: calendar)
        #expect(before.first?.day == day(12, 9))
        #expect(after.first?.day == day(12, 10))
    }

    @Test("Both choices together hold, and nothing left shows today")
    func pastDaysWithEmptyDays() {
        // Only a day before today holds a block: both choices leave nothing, so today stands.
        let earlyBusy = (7...13).map { column(day(12, $0), blocks: $0 == 7 ? 1 : 0, calendar: calendar) }
        let today = day(12, 10)
        let nothingLeft = MeetingsWeekLogic.shownDays(earlyBusy, today: today, hidesEmpty: true,
                                                      hidesPast: true, calendar: calendar)
        #expect(nothingLeft.map(\.day) == [today])
        // A busy day after today stands alone; the empty days beside it go.
        let lateBusy = (7...13).map { column(day(12, $0), blocks: $0 == 11 ? 1 : 0, calendar: calendar) }
        let friday = MeetingsWeekLogic.shownDays(lateBusy, today: today, hidesEmpty: true,
                                                 hidesPast: true, calendar: calendar)
        #expect(friday.map(\.day) == [day(12, 11)])
        // The empty choice alone keeps its own rule: a week without blocks stands whole.
        let empty = (7...13).map { column(day(12, $0), blocks: 0, calendar: calendar) }
        #expect(MeetingsWeekLogic.shownDays(empty, today: today, hidesEmpty: true,
                                            hidesPast: false, calendar: calendar).count == 7)
        // The past choice alone never hides today, also when every day is empty.
        #expect(MeetingsWeekLogic.shownDays(empty, today: today, hidesEmpty: false,
                                            hidesPast: true, calendar: calendar).count == 4)
    }

    @Test("The past-days rule reads a week that starts on Sunday")
    func pastDaysWeekStartsSunday() {
        // Seven days from Sunday 6 December, today Thursday 10 December among them.
        let week = (0..<7).map { column(day(12, 6).addingTimeInterval(Double($0) * 86_400), blocks: 0, calendar: calendar) }
        #expect(week.first?.day == day(12, 6))
        let kept = MeetingsWeekLogic.shownDays(week, today: day(12, 10), hidesEmpty: false,
                                               hidesPast: true, calendar: calendar)
        #expect(kept.map(\.day) == [day(12, 10), day(12, 11), day(12, 12)])
    }

    @Test("The next coming card is the first upcoming block that has not ended")
    func nextComingCard() {
        func card(_ id: String, _ kind: TodayCard.Kind, _ start: Date, _ end: Date) -> TodayCard {
            TodayCard(id: .event(id), kind: kind, title: "Meeting \(id)", start: start, end: end)
        }
        let ongoing = card("ongoing", .upcoming, now.addingTimeInterval(-600),
                           now.addingTimeInterval(1_800))
        let future = card("future", .upcoming, now.addingTimeInterval(3_600),
                          now.addingTimeInterval(5_400))
        let ended = card("ended", .upcoming, now.addingTimeInterval(-7_200),
                         now.addingTimeInterval(-3_600))
        let recorded = card("done", .recorded(.completed), now.addingTimeInterval(-600),
                            now.addingTimeInterval(600))
        #expect(MeetingsWeekLogic.nextComingCard([future, ongoing], now: now)?.id == ongoing.id)
        #expect(MeetingsWeekLogic.nextComingCard([ended, future], now: now)?.id == future.id)
        #expect(MeetingsWeekLogic.nextComingCard([ended, recorded], now: now) == nil)
        #expect(MeetingsWeekLogic.nextComingCard([], now: now) == nil)
    }

    @Test("The month grid starts on the Monday of the week holding the first")
    func monthGrid() {
        let grid = MeetingsWeekLogic.monthDays(containing: day(12, 10), calendar: calendar)
        #expect(grid.first == day(11, 30))
        #expect(grid.last == calendar.date(from: DateComponents(year: 2027, month: 1, day: 3)))
        #expect(grid.count % 7 == 0)
    }

    @Test("No meeting today, one meeting and nine meetings lay out on the week")
    func dayCountsOnTheWeek() {
        let empty = MeetingsWeekLogic.days([], of: day(12, 7), calendar: calendar)
        #expect(empty.count == 7)
        #expect(empty.allSatisfy { $0.shown.isEmpty && $0.overflow == 0 })
        let noneComing = MeetingsWeekLogic.openingWeek(now: now, busyDays: [], calendar: calendar)
        #expect(!noneComing.hasComing && noneComing.weekStart == day(12, 7))

        let oneStart = day(12, 10).addingTimeInterval(9 * 3_600)
        let one = TodayCard(id: .event("one"), kind: .upcoming, title: "One meeting",
                            start: oneStart, end: oneStart.addingTimeInterval(1_800))
        let daysOne = MeetingsWeekLogic.days([one], of: day(12, 7), calendar: calendar)
        let todayOne = daysOne.first { calendar.isDate($0.day, inSameDayAs: day(12, 10)) }
        #expect(todayOne?.shown.map(\.id) == [.event("one")])
        #expect(todayOne?.overflow == 0)
        #expect(MeetingsWeekLogic.openingWeek(now: now, busyDays: MeetingsWeekLogic.busyDays([one], calendar: calendar),
                                              calendar: calendar).hasComing)

        let nine = (0..<9).map { index in
            TodayCard(id: .event("nine-\(index)"), kind: .upcoming, title: "Meeting \(index)",
                      start: day(12, 10).addingTimeInterval(Double(index) * 1_800),
                      end: day(12, 10).addingTimeInterval(Double(index) * 1_800 + 1_500))
        }
        let daysNine = MeetingsWeekLogic.days(nine, of: day(12, 7), calendar: calendar)
        let todayNine = daysNine.first { calendar.isDate($0.day, inSameDayAs: day(12, 10)) }
        #expect(todayNine?.shown.count == 3)
        #expect(todayNine?.overflow == 6)
    }

    @Test("An interrupted recording keeps its saved length and is not drawn live")
    func interruptedKeepsSavedLength() {
        let start = day(12, 10).addingTimeInterval(13 * 3_600)
        let interrupted = record(1, start, minutes: 25, status: .recording)
        let cards = MeetingsWeekLogic.events(meetings: [interrupted], recordingID: nil,
                                             upcoming: [], now: now, calendar: calendar)
        let card = cards.first
        #expect(card?.kind == .recorded(.recording))
        #expect(card?.end == start.addingTimeInterval(25 * 60))
        #expect(card.map { MeetingsWeekLogic.isPast($0, now: now) } == true)
        #expect(!MeetingsRecordingOwnership.ownsRecording(meeting: interrupted, recordingID: nil))

        let live = record(2, now.addingTimeInterval(-600), minutes: 10, status: .recording)
        let stale = record(3, now.addingTimeInterval(-1_800), minutes: 10, status: .recording)
        let both = MeetingsWeekLogic.events(meetings: [stale, live], recordingID: 2,
                                            upcoming: [], now: now, calendar: calendar)
        #expect(both.filter { $0.kind == .live }.map(\.id) == [.meeting(2)])
        #expect(both.first { $0.id == .meeting(3) }?.kind == .recorded(.recording))
        #expect(both.first { $0.id == .meeting(3) }?.end
            == now.addingTimeInterval(-1_800).addingTimeInterval(600))
    }

    @Test("A recording that started before midnight stands in the day it began")
    func recordingBeforeMidnight() {
        let beforeMidnight = day(12, 9).addingTimeInterval(23 * 3_600 + 3_000)
        let afterMidnight = day(12, 10).addingTimeInterval(10 * 60)
        let late = record(1, beforeMidnight, minutes: 60, status: .recording)
        let cards = MeetingsWeekLogic.events(meetings: [late], recordingID: 1,
                                             upcoming: [], now: afterMidnight, calendar: calendar)
        #expect(cards.first?.kind == .live)
        let days = MeetingsWeekLogic.days(cards, of: day(12, 7), calendar: calendar)
        let wednesday = days.first { calendar.isDate($0.day, inSameDayAs: day(12, 9)) }
        let thursday = days.first { calendar.isDate($0.day, inSameDayAs: day(12, 10)) }
        #expect(wednesday?.shown.map(\.id) == [.meeting(1)])
        #expect(thursday?.shown.isEmpty == true)
    }

    @Test("Meetings before 8 and after 18 still stand on their day")
    func earlyAndLateMeetings() {
        let early = record(1, day(12, 10).addingTimeInterval(6 * 3_600), minutes: 15)
        let late = record(2, day(12, 10).addingTimeInterval(22 * 3_600), minutes: 15)
        let lateNow = day(12, 10).addingTimeInterval(23 * 3_600)
        let cards = MeetingsWeekLogic.events(meetings: [early, late], recordingID: nil,
                                             upcoming: [], now: lateNow, calendar: calendar)
        #expect(cards.map(\.id) == [.meeting(1), .meeting(2)])
        let thursday = MeetingsWeekLogic.days(cards, of: day(12, 7), calendar: calendar)
            .first { calendar.isDate($0.day, inSameDayAs: day(12, 10)) }
        #expect(thursday?.shown.map(\.id) == [.meeting(1), .meeting(2)])
    }

    @Test("A note with no recorded second has a block and no length")
    func noteWithoutRecordedSecond() {
        let note = record(1, day(12, 10).addingTimeInterval(11 * 3_600), minutes: 0, status: .noteOnly)
        let card = MeetingsWeekLogic.events(meetings: [note], recordingID: nil,
                                            upcoming: [], now: now, calendar: calendar).first
        #expect(card?.kind == .recorded(.noteOnly))
        #expect(card?.start == card?.end)
        let thursday = MeetingsWeekLogic.days([card].compactMap { $0 }, of: day(12, 7), calendar: calendar)
            .first { calendar.isDate($0.day, inSameDayAs: day(12, 10)) }
        #expect(thursday?.shown.count == 1)
        #expect(MeetingsListFormatting.recordingLength(0) == nil)
    }

    @Test("Three or more meetings at one time show three blocks and hold the rest")
    func manyAtOneTime() {
        let start = day(12, 10).addingTimeInterval(9 * 3_600)
        let sameTime = (0..<4).map { index in
            TodayCard(id: .event("same-\(index)"), kind: .upcoming, title: "Sync \(index)",
                      start: start, end: start.addingTimeInterval(1_800))
        }
        let thursday = MeetingsWeekLogic.days(sameTime, of: day(12, 7), calendar: calendar)
            .first { calendar.isDate($0.day, inSameDayAs: day(12, 10)) }
        #expect(thursday?.shown.count == 3)
        #expect(thursday?.overflow == 1)
        #expect(thursday?.shown.allSatisfy { $0.start == start } == true)
    }

    @Test("The week columns keep their room through every width and zoom step")
    func columnsKeepRoom() {
        for factor in [1.0, 1.5, 2.0] {
            var last: CGFloat = 0
            for width in stride(from: 520.0, through: 1920.0, by: 20.0) {
                let column = MeetingsWeekLogic.columnWidth(pageWidth: CGFloat(width) / CGFloat(factor))
                #expect(column > 0, "width \(width) at \(factor)x")
                #expect(column >= last)
                last = column
            }
        }
    }
}

@Suite("Folder panel facts")
struct FolderPanelFactsTests {
    private let calendar = Calendar(identifier: .gregorian)
    private var now: Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: 10, hour: 13, minute: 35))!
    }

    private func folder(_ id: Int64, _ name: String, _ parent: Int64?) -> MeetingFolder {
        MeetingFolder(id: id, name: name, parentID: parent, createdAt: "")
    }

    private func meeting(_ id: Int64, _ title: String, _ start: String, minutes: Double, folder: Int64?) -> FolderMeetingRow {
        FolderMeetingRow(id: id, title: title, startTime: start, durationSeconds: minutes * 60, folderID: folder)
    }

    @Test("Totals, average, longest, next, weeks, people, tasks and recent meetings read from the rows")
    func statsFromRows() {
        let folders = [folder(1, "Client projects", nil), folder(2, "Halvik", 1)]
        let meetings = [
            meeting(1, "Kickoff", "2026-12-03T10:00:00", minutes: 65, folder: 2),
            meeting(2, "Planning", "2026-12-10T09:53:00", minutes: 25, folder: 1),
            meeting(3, "Retro", "2026-12-04T15:15:00", minutes: 45, folder: 1),
            meeting(4, "Future sync", "2026-12-11T10:00:00", minutes: 30, folder: 1),
            meeting(5, "Elsewhere", "2026-12-10T11:03:00", minutes: 24, folder: nil),
        ]
        let tasks = FolderPanelLogic.tasks(meetings: meetings, notesByMeeting: [
            2: "- [ ] Draft the release note 2026-12-11\n- [x] Done thing\n- [ ] Send the budget 2026-12-14",
        ], calendar: calendar)
        let stats = FolderPanelLogic.stats(root: 1, folders: folders, meetings: meetings,
                                           peopleByMeeting: [1: ["Jordan Vale"], 2: ["Jordan Vale", "Avery Quinn"], 3: ["Avery Quinn", "Jordan Vale"]],
                                           tasks: tasks, now: now, calendar: calendar)
        #expect(stats.meetingCount == 4)
        #expect(stats.totalDuration == (65 + 25 + 45 + 30) * 60)
        #expect(stats.averageDuration == (165 * 60) / 4)
        #expect(stats.longestTitle == "Kickoff")
        #expect(stats.nextTitle == "Future sync")
        #expect(stats.subfolders.map(\.name) == ["Halvik"])
        #expect(stats.subfolders.first?.count == 1)
        #expect(stats.perWeek.count == 8)
        #expect(stats.perWeek.last?.count == 2)
        #expect(stats.people.first?.name == "Jordan Vale")
        #expect(stats.openTasks.map(\.title) == ["Draft the release note", "Send the budget"])
        #expect(stats.recent.first?.title == "Future sync")
    }

    @Test("The next meeting reads a coming event of a subfolder, with no stored meeting for it")
    func nextFromComingEvent() {
        func day(_ dayOfMonth: Int, _ hour: Int, _ minute: Int = 0) -> Date {
            calendar.date(from: DateComponents(year: 2026, month: 12, day: dayOfMonth,
                                               hour: hour, minute: minute))!
        }
        func occurrence(_ series: String, _ eventID: String, _ start: Date) -> CalendarOccurrenceReference {
            CalendarOccurrenceReference(provider: .eventKit, calendarID: nil, eventID: eventID,
                                        seriesID: series, originalStartTime: start)
        }
        func record(_ id: Int64, _ title: String, _ start: Date, _ folderID: Int64?,
                    _ series: String) -> MeetingRecord {
            MeetingRecord(id: id, title: title,
                          startTime: ISO8601DateFormatter().string(from: start),
                          durationSeconds: 1_800, rawTranscript: "", formattedNotes: "",
                          wordCount: 0, folderID: folderID, calendarEventID: nil,
                          calendarOccurrence: occurrence(series, "event-\(id)", start),
                          micAudioPath: nil, systemAudioPath: nil, status: .completed)
        }
        func event(_ id: String, _ title: String, _ start: Date, _ series: String) -> UnifiedCalendarEvent {
            UnifiedCalendarEvent(id: id, title: title, startDate: start,
                                 endDate: start.addingTimeInterval(3_600), isAllDay: false,
                                 source: .eventKit,
                                 calendarOccurrence: occurrence(series, id, start))
        }
        let folders = [folder(1, "Client projects", nil), folder(2, "Brennix Labs", 1),
                       folder(3, "Halvik", 1)]
        let meetings = [
            meeting(11, "Brennix Labs onboarding", "2026-12-08T10:30:00", minutes: 35, folder: 2),
            meeting(12, "Halvik kickoff", "2026-12-09T11:00:00", minutes: 65, folder: 3),
        ]
        let seriesMeetings = [
            record(21, "Brennix Labs onboarding", day(8, 10, 30), 2, "brennix-training"),
            record(22, "Halvik kickoff", day(9, 11), 3, "halvik-launch"),
        ]
        // No stored meeting stands for either coming event. The training event stands in a
        // subfolder of Client projects, the Halvik event a day later in the same parent.
        let upcoming = [
            event("training-next", "Brennix Labs training", day(11, 10), "brennix-training"),
            event("halvik-next", "Halvik launch", day(12, 9), "halvik-launch"),
        ]
        func stats(_ root: Int64?) -> FolderPanelStats {
            FolderPanelLogic.stats(root: root, folders: folders, meetings: meetings,
                                   peopleByMeeting: [:], tasks: [], now: now, calendar: calendar,
                                   upcoming: upcoming, seriesMeetings: seriesMeetings, knownAs: [:])
        }
        let subfolder = stats(2)
        #expect(subfolder.nextTitle == "Brennix Labs training")
        #expect(subfolder.nextDate == day(11, 10))
        let parent = stats(1)
        #expect(parent.nextTitle == "Brennix Labs training")
        #expect(parent.nextDate == day(11, 10))
        let sibling = stats(3)
        #expect(sibling.nextTitle == "Halvik launch")
        #expect(sibling.nextDate == day(12, 9))
        #expect(stats(nil).nextDate == nil)
    }

    @Test("The panel cache key holds every value the stats read")
    func statsKeyHoldsItsInputs() {
        let folders = [folder(1, "Client projects", nil), folder(2, "Halvik", 1)]
        let subtree = [meeting(1, "Kickoff", "2026-12-03T10:00:00", minutes: 65, folder: 2)]
        func key(folders: [MeetingFolder], subtree: [FolderMeetingRow],
                 person: String? = nil, revision: Int = 3,
                 day: Date? = nil) -> String {
            FolderPanelLogic.statsKey(
                root: 1, subtree: subtree, folders: folders,
                peopleByMeeting: [1: ["Jordan Vale"]], upcoming: [],
                seriesMeetings: [], knownAs: [:], personFilterID: person,
                readingRevision: revision, libraryAnnouncements: 0,
                day: day ?? now, calendar: calendar)
        }
        let base = key(folders: folders, subtree: subtree)
        #expect(key(folders: folders, subtree: subtree) == base)
        #expect(key(folders: folders, subtree: subtree, revision: 4) != base)
        #expect(key(folders: folders, subtree: subtree, person: "person-a") != base)
        #expect(key(folders: [folder(1, "Client projects", nil),
                              folder(2, "Renamed", 1)], subtree: subtree) != base)
        #expect(key(folders: folders,
                    subtree: [meeting(1, "Renamed kickoff", "2026-12-03T10:00:00",
                                      minutes: 65, folder: 2)]) != base)
        let nextDay = calendar.date(byAdding: .day, value: 1, to: now) ?? now
        #expect(key(folders: folders, subtree: subtree, day: nextDay) != base)
    }

    @Test("Week bars take the shared chart domain, with a stub for an empty week")
    func weekBarsTakeTheChartDomain() {
        let bars = FolderPanelLogic.weekBars(counts: [3, 0, 2, 1], fullHeight: 36, zeroHeight: 2)
        #expect(bars.map(\.fraction) == [1, 0, 2.0 / 3.0, 1.0 / 3.0])
        #expect(abs(bars[0].height - 36) < 0.01)
        #expect(bars[1].height == 2)
        #expect(abs(bars[2].height - 24) < 0.01)
        #expect(abs(bars[3].height - 12) < 0.01)
        #expect(FolderPanelLogic.weekBarWidth(slotWidth: 100, maximum: 24) == 24)
        #expect(abs(FolderPanelLogic.weekBarWidth(slotWidth: 20, maximum: 24)
            - 20 * (1 - 2 * CGFloat(TranscriberChartMetrics.barSlotInset))) < 0.01)
    }

    @Test("A folder with no meetings leaves every line out")
    func emptyFolderLeavesLinesOut() {
        let stats = FolderPanelLogic.stats(root: 1, folders: [folder(1, "Empty", nil)], meetings: [],
                                           peopleByMeeting: [:], tasks: [], now: now, calendar: calendar)
        #expect(stats.meetingCount == 0)
        #expect(stats.longestTitle == nil)
        #expect(stats.nextDate == nil)
        #expect(stats.people.isEmpty)
        #expect(stats.openTasks.isEmpty)
        #expect(stats.recent.isEmpty)
        #expect(stats.perWeek.allSatisfy { $0.count == 0 })
    }
}
