// ───────────────────────────────────────────────────────────────
// MODULE: Insights Ranking Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The story, the ranking and what may leave this Mac. Every name is invented.
import AppKit
import Foundation
import Testing
@testable import TranscriberCore
@testable import TranscriberApp

@MainActor
@Suite("Insights ranking", .serialized)
struct InsightsRankingTests {
    private static var utc: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }

    private static func day(_ month: Int, _ day: Int, hour: Int = 12) -> Date {
        utc.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour))!
    }

    private static let now = day(12, 10)

    private static func snapshot(current: Double, earlier: Double?, meetings: Int = 3) -> InsightsSnapshot {
        let start = day(11, 11, hour: 0)
        let days = (0..<30).map { index -> InsightsDailyActivity in
            let date = utc.date(byAdding: .day, value: index, to: start)!
            return InsightsDailyActivity(date: date, words: 100, meetings: 0, meetingSeconds: index == 1 ? current : 0)
        }
        let totals = InsightsTotals(dictationWords: 100, dictationSessions: 2, meetingWords: 10, meetings: meetings,
                                    averageWPM: 100, meetingDurationSeconds: current)
        return InsightsSnapshot(range: .thirtyDays, generatedAt: now, lifetime: totals, selected: totals,
                                dailyActivity: days, currentStreakDays: 1, longestStreakDays: 1, activeDaysInRange: 30,
                                dictationWords: [], meetingWords: [], earlierMeetingSeconds: earlier)
    }

    private static func meeting(_ id: Int64, seconds: Double, people: [(String, String)] = [], folder: (Int64, String)? = nil,
                                template: (String, String)? = nil, speech: [(String?, Double)] = [],
                                date: Date? = nil) -> InsightsRankingMeeting {
        InsightsRankingMeeting(id: id, title: "Meeting \(id)", date: date ?? day(12, 9), seconds: seconds,
                               folderID: folder?.0, folderName: folder?.1, templateID: template?.0,
                               templateName: template?.1,
                               people: people.map { InsightsRankingPerson(id: $0.0, name: $0.1) },
                               speech: speech.map { InsightsRankingSpeech(personID: $0.0, seconds: $0.1) })
    }

    // MARK: - Story

    @Test("the story says how meeting time changed against the period before")
    func storySentences() {
        #expect(InsightsStory.headline(seconds: 760 * 60, earlier: 880 * 60) == "You spent 2 hours less in meetings.")
        #expect(InsightsStory.headline(seconds: 880 * 60, earlier: 820 * 60) == "You spent 1 hour more in meetings.")
        #expect(InsightsStory.headline(seconds: 3600, earlier: 3600 - 40 * 60) == "You spent 40 minutes more in meetings.")
        #expect(InsightsStory.headline(seconds: 3600, earlier: 3600 + 14 * 60) == "You spent about the same time in meetings.")

        let story = InsightsStory.make(snapshot: Self.snapshot(current: 760 * 60, earlier: 880 * 60),
                                       range: .thirtyDays, calendar: Self.utc)
        #expect(story.headline == "You spent 2 hours less in meetings.")
        #expect(story.detail == "You recorded 12h 40m in the last 30 days, down from 14h 40m between 12.10 and 10.11.")
        #expect(story.caption == "Meeting hours per week")
    }

    @Test("without an earlier meeting, in All time or with none the story states what it has")
    func storyWithoutComparison() {
        let first = InsightsStory.make(snapshot: Self.snapshot(current: 3600, earlier: nil), range: .thirtyDays, calendar: Self.utc)
        #expect(first.detail == "You recorded 1h in the last 30 days.")
        #expect(!first.points.isEmpty)

        let all = InsightsStory.make(snapshot: Self.snapshot(current: 3600, earlier: 60), range: .allTime, calendar: Self.utc)
        #expect(all.detail == "You recorded 1h in all time.")
        #expect(all.caption == "Meeting hours per month")

        let none = InsightsStory.make(snapshot: Self.snapshot(current: 0, earlier: 60, meetings: 0),
                                      range: .thirtyDays, calendar: Self.utc)
        #expect(none.headline == "No meetings in this period.")
        #expect(none.detail == nil)
        #expect(none.points.isEmpty)
    }

    @Test("weeks start on Monday, are clipped to the range and keep a silent week")
    func weeksClipToTheRange() {
        let story = InsightsStory.make(snapshot: Self.snapshot(current: 3600, earlier: nil), range: .thirtyDays, calendar: Self.utc)
        #expect(story.points.map(\.axisLabel) == ["11.11 – 15.11", "16.11 – 22.11", "23.11 – 29.11", "30.11 – 06.12", "07.12 – 10.12"])
        #expect(story.points.map(\.valueText) == ["1h", "0m", "0m", "0m", "0m"])
        #expect(InsightsBucketUnit.story(for: .sevenDays) == .day)
        #expect(InsightsBucketUnit.story(for: .twelveMonths) == .month)
    }

    @Test("the chart axis counts whole hours, or minutes under an hour")
    func chartAxis() {
        #expect(TranscriberLineChartLogic.axis(for: [195 * 60], intervals: 2).ticks.map(\.text) == ["0h", "2h", "4h"])
        #expect(TranscriberLineChartLogic.axis(for: [125 * 60], intervals: 3).ticks.map(\.text) == ["0h", "1h", "2h", "3h"])
        #expect(TranscriberLineChartLogic.axis(for: [1800], intervals: 3).ticks.map(\.text) == ["0m", "10m", "20m", "30m"])
    }

    @Test("a value label that would touch a neighbour waits for the pointer")
    func valueLabelsGiveWay() {
        let frames = [CGRect(x: 0, y: 0, width: 30, height: 14), CGRect(x: 20, y: 0, width: 30, height: 14),
                      CGRect(x: 100, y: 0, width: 30, height: 14)]
        #expect(TranscriberLineChartLogic.standingLabels(frames) == [2])
    }

    @Test("the fold is one preference of its own")
    func foldIsKept() {
        #expect(InsightsPageLogic.storyFoldedKey == "insights.storyFolded.v1")
    }

    // MARK: - Ranking

    private static let library = InsightsRankingSource(meetings: [
        meeting(1, seconds: 3600, people: [("a", "Avery Quinn"), ("j", "Jordan Vale"), ("me", "Owner Person")],
                folder: (7, "Client projects"), template: ("standup", "Standup"), speech: [("j", 30), (nil, 70)]),
        meeting(2, seconds: 1800, people: [("j", "Jordan Vale")]),
        meeting(3, seconds: 5400, people: [("s", "Sam Ortega")], folder: (7, "Client projects")),
    ], ownerPersonIDs: ["me"])

    @Test("people rank by time together, then by name, and the known owner is left out")
    func peopleRank() {
        let rows = InsightsRanking.rows(Self.library, segment: .people)
        #expect(rows.map(\.name) == ["Jordan Vale", "Sam Ortega", "Avery Quinn"])
        #expect(rows.map(\.time) == ["1h 30m", "1h 30m", "1h"])
        #expect(rows.map(\.meetings) == [2, 1, 1])
        #expect(rows[2].fraction > 0.66 && rows[2].fraction < 0.67)
        #expect(InsightsRanking.rows(InsightsRankingSource(), segment: .people).isEmpty)
    }

    @Test("two people with one name stay two rows")
    func sameNameStaysTwoRows() {
        let source = InsightsRankingSource(meetings: [
            Self.meeting(1, seconds: 60, people: [("one", "Sam"), ("two", "Sam")]),
        ])
        #expect(InsightsRanking.rows(source, segment: .people).count == 2)
    }

    @Test("folders and templates rank with Unfiled and Unclassified and only real ones open")
    func foldersAndTemplates() {
        let folders = InsightsRanking.rows(Self.library, segment: .folders)
        #expect(folders.map(\.name) == ["Client projects", "Unfiled"])
        #expect(folders.map(\.target) == [.folder(7), nil])
        let templates = InsightsRanking.rows(Self.library, segment: .templates)
        #expect(templates.map(\.name) == ["Unclassified", "Standup"])
        #expect(templates.map(\.target) == [nil, .template("standup")])
    }

    @Test("talk time counts all speech of the meetings with voice data")
    func talkTime() {
        let meetings = InsightsRanking.meetings(Self.library, segment: .people, row: "j")
        #expect(meetings.map(\.id) == [1, 2])
        #expect(InsightsRanking.talkShare(meetings, personID: "j") == 0.3)
        #expect(InsightsRanking.talkShare([meetings[1]], personID: "j") == nil)
    }

    @Test("tasks count the items written for exactly that name, or all of them")
    func tasksClosed() {
        let notes = ["""
        ## Action items
        - [x] Send the notes {owner=Jordan Vale}
        - [ ] Book the room {owner=Jordan Vale}
        - [x] Draft the plan {owner=Jordan}
        - [ ] Nobody's task
        """]
        #expect(InsightsRanking.tasks(notes: notes, owner: "Jordan Vale") == (1, 2))
        #expect(InsightsRanking.tasks(notes: notes, owner: nil) == (2, 4))
        #expect(InsightsRanking.tasks(notes: [""], owner: "Jordan Vale") == (0, 0))
    }

    @Test("a row's details hold its figures, weeks and three latest meetings")
    func details() throws {
        let rows = InsightsRanking.rows(Self.library, segment: .people)
        let detail = InsightsRanking.detail(Self.library, segment: .people, row: rows[0], notes: [],
                                            range: .thirtyDays, now: Self.now, calendar: Self.utc)
        #expect(detail.talkText == "30%")
        #expect(detail.tasksText == "No tasks")
        #expect(detail.weeks.map(\.axisLabel) == ["09.11", "16.11", "23.11", "30.11", "07.12"])
        #expect(detail.weeks.last?.valueText == "1h 30m")
        #expect(detail.last.count == 2)
        #expect(InsightsRankingDetail.meetingsLine(9, range: .thirtyDays) == "9 meetings in 30 days")

        let sam = InsightsRanking.detail(Self.library, segment: .people, row: rows[1], notes: [],
                                         range: .thirtyDays, now: Self.now, calendar: Self.utc)
        #expect(sam.talkText == "Not measured")
    }

    @Test("the memo keeps rows and figures while their key stands and rebuilds when it moves")
    @MainActor func memoKeepsByKey() throws {
        let memo = InsightsRankingMemo()
        let rows = memo.rows(source: Self.library, segment: .people)
        #expect(rows.map(\.name) == ["Jordan Vale", "Sam Ortega", "Avery Quinn"])
        #expect(memo.rows(source: Self.library, segment: .people) == rows)
        #expect(memo.meetingIDs(source: Self.library, segment: .people, rowID: rows[0].id) == [1, 2])

        let detail = memo.detail(source: Self.library, segment: .people, row: rows[0],
                                 notes: [], range: .thirtyDays, now: Self.now)
        #expect(detail == InsightsRanking.detail(Self.library, segment: .people, row: rows[0],
                                                  notes: [], range: .thirtyDays, now: Self.now))
        #expect(memo.detail(source: Self.library, segment: .people, row: rows[0],
                            notes: [], range: .thirtyDays, now: Self.now) == detail)

        var changed = Self.library
        changed = InsightsRankingSource(meetings: changed.meetings + [
            Self.meeting(9, seconds: 7200, people: [("s", "Sam Ortega")]),
        ], ownerPersonIDs: changed.ownerPersonIDs)
        let rebuilt = memo.rows(source: changed, segment: .people)
        #expect(rebuilt.first?.name == "Sam Ortega")
        let withNotes = memo.detail(source: Self.library, segment: .people, row: rows[0],
                                    notes: ["## Action items\n- [x] Done {owner=Jordan Vale}"], range: .thirtyDays, now: Self.now)
        #expect(withNotes.tasksText == "1 of 1")
    }

    @Test("Up and Down move through the list and stop at its ends")
    func keyboardMovement() {
        let rows = InsightsRanking.rows(Self.library, segment: .people)
        #expect(InsightsRanking.row(after: nil, by: 1, in: rows) == rows[0].id)
        #expect(InsightsRanking.row(after: rows[0].id, by: 1, in: rows) == rows[1].id)
        #expect(InsightsRanking.row(after: rows[0].id, by: -1, in: rows) == rows[0].id)
        #expect(InsightsRanking.row(after: rows[2].id, by: 1, in: rows) == rows[2].id)
        let label = InsightsRankingRowLabel(place: 2, row: rows[1], segment: .people, face: .row, nameWidth: 10)
        #expect(label.spoken == "2, Sam Ortega, 1h 30m")
    }

    @Test("streak colours mark the current run, earlier days and the days still to come")
    func streakColouring() throws {
        // Thirty days to 10.12, with the last six days dictated to.
        let start = Self.day(11, 11, hour: 0)
        let days = (0..<30).map { index -> TranscriberCalendarHeatmapDay in
            TranscriberCalendarHeatmapDay(date: start.addingTimeInterval(Double(index) * 86_400),
                                          value: index >= 24 ? 100 : (index % 7 == 0 ? 50 : 0))
        }
        let run = TranscriberCalendarHeatmapLogic.currentRun(days: days, now: Self.now, calendar: Self.utc)
        #expect(run.count == 6)
        func state(_ index: Int) -> TranscriberCalendarStreakState {
            TranscriberCalendarHeatmapLogic.streakState(for: days[index], run: run, now: Self.now, calendar: Self.utc)
        }
        #expect(state(21) == .past)
        #expect(state(23) == .empty)
        #expect(state(24) == .current)
        #expect(state(29) == .today)
        let empty = TranscriberCalendarHeatmapDay(date: days[0].date, value: 0)
        #expect(TranscriberCalendarHeatmapLogic.streakState(for: empty, run: run, now: Self.now, calendar: Self.utc) == .empty)
        // No dictation today leaves no current run at all.
        #expect(TranscriberCalendarHeatmapLogic.currentRun(days: Array(days.dropLast()), now: Self.now, calendar: Self.utc).isEmpty)

        let weeks = TranscriberCalendarHeatmapLogic.weeks(from: days, calendar: Self.utc)
        let upcoming = TranscriberCalendarHeatmapLogic.upcoming(weeks: weeks, month: nil, now: Self.now, calendar: Self.utc)
        #expect(upcoming.values.map { Self.utc.component(.day, from: $0) }.sorted() == [11, 12, 13])
    }

    // MARK: - Store

    private func makeStore() throws -> DictationStore {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("transcriber-ranking-test-\(UUID().uuidString).db")
        let store = DictationStore(databaseURL: url)
        try store.migrateIfNeeded()
        return store
    }

    private func insert(_ store: DictationStore, _ title: String, start: Date, minutes: Double,
                        people: [String], template: String? = nil, folder: Int64? = nil) throws -> Int64 {
        let id = try store.insertMeeting(title: title, calendarEventID: nil, startTime: start,
                                         endTime: start.addingTimeInterval(minutes * 60), rawTranscript: "one two",
                                         formattedNotes: "", micAudioPath: nil, systemAudioPath: nil,
                                         selectedTemplateName: template, folderID: folder)
        try store.attachCalendarMeetingParticipants(meetingID: id, participants: people.map {
            MeetingParticipantDraft(participantIdentifier: "calendar:\($0)", displayName: $0)
        })
        return id
    }

    @Test("the store reads the period's meetings, leaves removed people and deleted meetings out")
    func storeReadsRankingAndEarlierPeriod() throws {
        let store = try makeStore()
        let folder = try store.createFolder(name: "Client projects")
        let kept = try insert(store, "Kept", start: Self.day(12, 9), minutes: 30,
                              people: ["Avery Quinn", "Jordan Vale"], folder: folder)
        let gone = try insert(store, "Gone", start: Self.day(12, 8), minutes: 30, people: ["Jordan Vale"])
        _ = try insert(store, "Earlier", start: Self.day(10, 20), minutes: 45, people: ["Lena Mori"])
        try store.deleteMeeting(id: gone)
        try store.removeMeetingParticipant(meetingID: kept, participantIdentifier: "calendar:Avery Quinn")

        let snapshot = try store.insightsSnapshot(range: .thirtyDays, now: Self.now, calendar: Self.utc)
        #expect(snapshot.earlierMeetingSeconds == 2_700.0)
        #expect(snapshot.dailyActivity.reduce(0) { $0 + $1.meetingSeconds } == snapshot.selected.meetingDurationSeconds)
        #expect(try store.insightsSnapshot(range: .allTime, now: Self.now, calendar: Self.utc).earlierMeetingSeconds == nil)

        let source = try store.insightsRankingSource(range: .thirtyDays, now: Self.now, calendar: Self.utc)
        #expect(source.meetings.map(\.title) == ["Kept"])
        #expect(source.meetings.first?.folderName == "Client projects")
        #expect(InsightsRanking.rows(source, segment: .people).map(\.name) == ["Jordan Vale"])
        #expect(source.ownerPersonIDs.isEmpty)
        #expect(try store.insightsMeetingNotes(ids: [kept, gone]) == [""])
    }

    // MARK: - Privacy

    @Test("no name of a person or folder reaches Save image, Copy image, Copy summary or the card order")
    func namesStayOnThisMac() throws {
        let store = try makeStore()
        let folder = try store.createFolder(name: "Zorvane account")
        _ = try insert(store, "Halvik standup with Jordan Vale", start: Self.day(12, 9), minutes: 30,
                       people: ["Jordan Vale", "Avery Quinn"], template: "One on one with Sam Ortega", folder: folder)
        let snapshot = try store.insightsSnapshot(range: .thirtyDays, now: Self.now, calendar: Self.utc)
        let summary = InsightsPageLogic.summaryText(snapshot: snapshot, rangeLabel: "30 days", now: Self.now, calendar: Self.utc)
        let image = InsightsShareContent.make(snapshot: snapshot, rangeLabel: "30 days").textLines.joined(separator: "\n")
        let encoded = String(decoding: try JSONEncoder().encode(InsightsCardLayout()), as: UTF8.self)
        for name in ["Jordan", "Avery", "Sam Ortega", "Zorvane"] {
            #expect(!summary.contains(name))
            #expect(!image.contains(name))
            #expect(!encoded.contains(name))
        }
        let line = InsightsCopy.Page.summaryMeetingsByType + "\(InsightsCopy.Page.customType(1)) 1"
        #expect(summary.contains(line))
        // Save image and Copy image draw the same content, so the rendered picture is held to
        // the same rule as its text lines.
        let rendered = try #require(InsightsShareRenderer.render(snapshot: snapshot, rangeLabel: "30 days"))
        #expect(rendered.size == InsightsShareRenderer.size)
        #expect(try #require(InsightsShareRenderer.pngData(for: rendered)).count > 8_000)
    }

    @Test("a copied summary keeps the app's own template names")
    func ownTemplateNamesStay() {
        let rows = [MeetingTemplates.auto.title, "Stand-up", "Weekly with Jordan", "Unclassified"].map {
            InsightsBreakdownRow(id: $0, name: $0, sessions: 1, words: 1, fraction: 1, percentage: "25%", isFolded: false)
        }
        #expect(InsightsPageLogic.exportedTypeNames(rows)
            == ["Auto", "Stand-up", InsightsCopy.Page.customType(1), "Unclassified"])
    }
}
