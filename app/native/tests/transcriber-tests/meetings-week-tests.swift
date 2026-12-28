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
        #expect(MeetingsWeekLogic.usesShortRange(pageWidth: 799))
        #expect(!MeetingsWeekLogic.usesShortRange(pageWidth: 800))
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

    @Test("The month grid starts on the Monday of the week holding the first")
    func monthGrid() {
        let grid = MeetingsWeekLogic.monthDays(containing: day(12, 10), calendar: calendar)
        #expect(grid.first == day(11, 30))
        #expect(grid.last == calendar.date(from: DateComponents(year: 2027, month: 1, day: 3)))
        #expect(grid.count % 7 == 0)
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
