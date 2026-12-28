// ───────────────────────────────────────────────────────────────
// MODULE: People Panel Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The Timeline weeks and jumps, the panel width rules, and the measured cost of a change of
// person and an Add press on an invented library. Every name and meeting here is invented.
import Foundation
import TranscriberCore
import Testing
@testable import TranscriberApp

private func panelTestCalendar() -> Calendar {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US_POSIX")
    calendar.timeZone = TimeZone(identifier: "UTC") ?? .gmt
    return calendar
}

private func panelTestDate(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 9) -> Date {
    panelTestCalendar().date(from: DateComponents(year: year, month: month, day: day, hour: hour)) ?? Date()
}

@Suite("Person timeline", .serialized)
struct PersonTimelineTests {
    private var now: Date { panelTestDate(2026, 12, 10, 13) }

    @Test("This month reaches from the week before it opens to the week after it closes")
    func thisMonthRange() {
        let calendar = panelTestCalendar()
        let range = PersonTimelinePeriod.thisMonth.range(now: now, calendar: calendar)
        // The span opens on Monday 23 November 2026 and closes on Monday 4 January 2027.
        #expect(range.from == panelTestDate(2026, 11, 23, 0))
        #expect(range.until == panelTestDate(2027, 1, 4, 0))
        #expect(calendar.component(.year, from: range.from) == 2026)
        #expect(calendar.component(.month, from: range.from) == 11)
        #expect(calendar.component(.day, from: range.from) == 23)
        #expect(calendar.component(.weekday, from: range.from) == 2)
        #expect(calendar.component(.year, from: range.until) == 2027)
        #expect(calendar.component(.month, from: range.until) == 1)
        #expect(calendar.component(.day, from: range.until) == 4)
    }

    @Test("Last month and Last year anchor on the month before and the same month a year ago")
    func otherAnchors() {
        let calendar = panelTestCalendar()
        let last = PersonTimelinePeriod.lastMonth.anchor(now: now, calendar: calendar)
        #expect(last.year == 2026 && last.month == 11)
        let year = PersonTimelinePeriod.lastYear.anchor(now: now, calendar: calendar)
        #expect(year.year == 2025 && year.month == 12)
        let picked = PersonTimelinePeriod.month(year: 2025, month: 6).anchor(now: now, calendar: calendar)
        #expect(picked.year == 2025 && picked.month == 6)
        let lastYearRange = PersonTimelinePeriod.lastYear.range(now: now, calendar: calendar)
        #expect(calendar.component(.day, from: lastYearRange.from) == 24)
        #expect(calendar.component(.month, from: lastYearRange.from) == 11)
        #expect(calendar.component(.year, from: lastYearRange.from) == 2025)
    }

    @Test("Meetings stand in ISO weeks with their dates and counts, newest first")
    func weeksStand() {
        let calendar = panelTestCalendar()
        let rows = [
            PersonTimelineRow(id: 1, title: "Zorvane quarterly planning", date: panelTestDate(2026, 12, 10, 9), line: nil),
            PersonTimelineRow(id: 2, title: "Halvik launch standup", date: panelTestDate(2026, 12, 9, 11), line: nil),
            PersonTimelineRow(id: 3, title: "Brennix Labs onboarding", date: panelTestDate(2026, 12, 8, 10), line: nil),
            PersonTimelineRow(id: 4, title: "Product planning", date: panelTestDate(2026, 12, 7, 10), line: nil),
            PersonTimelineRow(id: 5, title: "Zorvane design review", date: panelTestDate(2026, 12, 4, 14), line: nil),
            PersonTimelineRow(id: 6, title: "Partner feedback", date: panelTestDate(2026, 12, 2, 11), line: nil),
            PersonTimelineRow(id: 7, title: "Halvik launch review", date: panelTestDate(2026, 11, 27, 11), line: nil),
        ]
        let weeks = PersonTimelineLogic.weeks(of: rows, calendar: calendar, locale: Locale(identifier: "en_US_POSIX"))
        #expect(weeks.count == 3)
        #expect(weeks[0].number == 50)
        #expect(weeks[0].rangeLabel == "7 to 13 December")
        #expect(weeks[0].rows.count == 4)
        #expect(weeks[1].number == 49)
        #expect(weeks[1].rangeLabel == "30 November to 6 December")
        #expect(weeks[1].rows.count == 2)
        #expect(weeks[2].number == 48)
        #expect(weeks[2].rangeLabel == "23 to 29 November")
        #expect(weeks[2].rows.count == 1)
        #expect(PersonTimelineLogic.weeks(of: [], calendar: calendar).isEmpty)
    }

    @Test("Search keeps the rows it stands in and marks their hits")
    func searchMarks() {
        let rows = [
            PersonTimelineRow(id: 1, title: "Zorvane quarterly planning", date: panelTestDate(2026, 12, 10, 9), line: nil),
            PersonTimelineRow(id: 2, title: "Halvik launch standup", date: panelTestDate(2026, 12, 9, 11), line: nil),
            PersonTimelineRow(id: 3, title: "Partner feedback", date: panelTestDate(2026, 12, 2, 11), line: "Zorvane asked for the summary"),
        ]
        let kept = PersonTimelineLogic.filtered(rows, query: "Zorvane")
        #expect(kept.map(\.id) == [1, 3])
        let marked = PersonTimelineLogic.marked("Planning for Zorvane", query: "Zorvane")
        let plain = String(marked.characters)
        #expect(plain == "Planning for Zorvane")
        let needle = plain.range(of: "Zorvane")!
        let start = AttributedString.Index(needle.lowerBound, within: marked)!
        let end = AttributedString.Index(needle.upperBound, within: marked)!
        #expect(marked[start..<end].backgroundColor != nil)
        #expect(PersonTimelineLogic.filtered(rows, query: "  ").count == 3)
        #expect(PersonTimelineLogic.filtered(rows, query: "Vantor").isEmpty)
    }

    @Test("A chosen jump keeps its span only, and no jump keeps every row")
    func periodKeepsSpan() {
        let rows = [
            PersonTimelineRow(id: 1, title: "Zorvane later", date: panelTestDate(2026, 12, 10, 9), line: nil),
            PersonTimelineRow(id: 2, title: "Zorvane in the week before", date: panelTestDate(2026, 11, 27, 11), line: nil),
            PersonTimelineRow(id: 3, title: "Zorvane last year", date: panelTestDate(2025, 12, 12, 15), line: nil),
            PersonTimelineRow(id: 4, title: "Undated", date: nil, line: nil),
        ]
        let now = panelTestDate(2026, 12, 10, 13)
        let calendar = panelTestCalendar()
        #expect(PersonTimelineLogic.inPeriod(rows, period: nil, now: now, calendar: calendar).map(\.id) == [1, 2, 3, 4])
        #expect(PersonTimelineLogic.inPeriod(rows, period: .thisMonth, now: now, calendar: calendar).map(\.id) == [1, 2])
        #expect(PersonTimelineLogic.inPeriod(rows, period: .lastYear, now: now, calendar: calendar).map(\.id) == [3])
        let searched = PersonTimelineLogic.filtered(
            PersonTimelineLogic.inPeriod(rows, period: .thisMonth, now: now, calendar: calendar), query: "Zorvane")
        #expect(searched.map(\.id) == [1, 2])
    }

    @Test("Weeks either side of a year turn carry their years")
    func weekYears() {
        let calendar = panelTestCalendar()
        let rows = [
            PersonTimelineRow(id: 1, title: "New year", date: panelTestDate(2026, 1, 5, 9), line: nil),
            PersonTimelineRow(id: 2, title: "Year end", date: panelTestDate(2025, 12, 24, 9), line: nil),
        ]
        let weeks = PersonTimelineLogic.weeks(of: rows, calendar: calendar, locale: Locale(identifier: "en_US_POSIX"))
        #expect(weeks.count == 2)
        #expect(weeks[0].year == 2026)
        #expect(weeks[1].year == 2025)
    }

    @Test("An empty period says so in its own words")
    func emptyLines() {
        let calendar = panelTestCalendar()
        let locale = Locale(identifier: "en_US_POSIX")
        #expect(PersonTimelinePeriod.thisMonth.emptyLine(now: now, calendar: calendar, locale: locale)
                == PeopleCopy.Timeline.noMeetingsThisMonth)
        #expect(PersonTimelinePeriod.lastMonth.emptyLine(now: now, calendar: calendar, locale: locale)
                == PeopleCopy.Timeline.noMeetingsLastMonth)
        #expect(PersonTimelinePeriod.lastYear.emptyLine(now: now, calendar: calendar, locale: locale)
                == PeopleCopy.Timeline.noMeetingsLastYear)
        #expect(PersonTimelinePeriod.month(year: 2025, month: 6).emptyLine(now: now, calendar: calendar, locale: locale)
                == "No meetings in June 2025.")
        #expect(PersonTimelinePeriod.thisMonth.pickerTitle(now: now, calendar: calendar, locale: locale) == "Dec 2026")
    }
}

@Suite("People and dictionary panel widths", .serialized)
struct PeoplePanelWidthTests {
    @Test("A stored panel width stands inside its limits and the standard stands outside them")
    func resolvedWidths() {
        #expect(PeoplePanelLayout.paneWidth(page: 1200, factor: 1, chosenWidth: 400) == 400)
        #expect(PeoplePanelLayout.paneWidth(page: 1200, factor: 1, chosenWidth: 100)
                == PeoplePanelLayout.paneWidth(page: 1200, factor: 1))
        #expect(PeoplePanelLayout.paneWidth(page: 1200, factor: 1) >= PeoplePanelLayout.paneMinimumWidth)
        #expect(DictionaryPanelLayout.paneWidth(page: 1200, factor: 1, chosenWidth: 456) == 456)
        let pulled = PeoplePanelLayout.pullMaximum(page: 1120, factor: 1)
        #expect(pulled <= 720)
        #expect(pulled >= PeoplePanelLayout.paneMinimumWidth)
        #expect(TranscriberPanelWidthID.all.contains(TranscriberPanelWidthID.peoplePanel))
        #expect(TranscriberPanelWidthID.all.contains(TranscriberPanelWidthID.dictionaryPanel))
    }

    @Test("The search row spans the whole page in every panel state")
    func searchSharesTableWidth() {
        // Beside the panel, with no panel, and while a panel covers the page, the row
        // takes the whole page width. The panel never narrows it.
        #expect(PeoplePanelLayout.searchTableWidth(page: 1242) == 1242)
        #expect(PeoplePanelLayout.searchTableWidth(page: 300) == 300)
    }

    @Test("Both pages store one width per page in unzoomed points")
    @MainActor
    func storedPerPage() {
        let suite = UserDefaults(suiteName: "people-panel-width-\(UUID().uuidString)")!
        let store = TranscriberPanelWidthStore(defaults: suite)
        store.setWidth(456, panel: TranscriberPanelWidthID.peoplePanel)
        store.setWidth(356, panel: TranscriberPanelWidthID.dictionaryPanel)
        #expect(store.storedWidth(panel: TranscriberPanelWidthID.peoplePanel) == 456)
        #expect(store.storedWidth(panel: TranscriberPanelWidthID.dictionaryPanel) == 356)
        let reread = TranscriberPanelWidthStore(defaults: suite)
        #expect(reread.storedWidth(panel: TranscriberPanelWidthID.peoplePanel) == 456)
    }
}

/// The measured cost of the two acts the operator named, on an invented library of 60 people
/// and 300 meetings where the chosen person stands in every meeting.
enum PeoplePanelSpeedMeasure {
    struct Result {
        var personChangeMilliseconds: Double
        var addPressMilliseconds: Double
        var languageNamesMilliseconds: Double
        var languageCount: Int
        var meetingCount: Int
    }

    private static func milliseconds(_ runs: Int, _ work: () throws -> Void) rethrows -> Double {
        var samples: [Double] = []
        for _ in 0..<runs {
            let start = DispatchTime.now().uptimeNanoseconds
            try work()
            samples.append(Double(DispatchTime.now().uptimeNanoseconds - start) / 1_000_000)
        }
        samples.sort()
        return samples[samples.count / 2]
    }

    /// Seeds the library and times the panel read and the form draft of an Add press.
    static func run() throws -> Result {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("transcriber-people-panel-speed-\(UUID().uuidString).db")
        defer { try? FileManager.default.removeItem(at: url) }
        let store = DictationStore(databaseURL: url)
        try store.migrateIfNeeded()
        let start = panelTestDate(2026, 1, 5, 9)
        let notes = """
        ## Summary
        - Reviewed the invented plan for the week and agreed the next steps.
        ## Decisions
        - Checked the dictionary import and the partner summary.
        ## Action items
        - [ ] Book the invented review {owner=Jordan Vale, due=2026-12-15}
        - [ ] Send the invented summary {owner=Jordan Vale}
        """
        func meeting(_ index: Int) throws -> Int64 {
            let at = start.addingTimeInterval(Double(index) * 86_400)
            return try store.insertMeeting(title: "Invented meeting \(index + 1)", calendarEventID: nil,
                                           startTime: at, endTime: at.addingTimeInterval(1800),
                                           rawTranscript: "", formattedNotes: notes,
                                           micAudioPath: nil, systemAudioPath: nil, savedRecordingPath: nil)
        }
        func attach(_ meetingID: Int64, _ name: String, _ personID: String?) throws {
            try store.attachMeetingParticipant(meetingID: meetingID, participant: MeetingParticipantDraft(
                participantIdentifier: "person:\(name.lowercased())", displayName: name,
                emailAddress: nil, personID: personID))
        }
        let first = try meeting(0)
        var names: [String] = []
        var targetID: String?
        for index in 0..<60 {
            let name = index == 0 ? "Jordan Vale" : "Person \(index) Synthetic"
            names.append(name)
            try attach(first, name, targetID)
            if targetID == nil {
                targetID = try store.searchMeetingPeople(query: name).first?.personID
            }
        }
        guard let targetID else { throw SpeedError.noTarget }
        for index in 1..<300 {
            let id = try meeting(index)
            try attach(id, "Jordan Vale", targetID)
        }
        let others = Array(names.dropFirst())
        // One warm read, so the store and its schema are standing before the timed runs.
        _ = try PersonPanelLogic.read(databaseURL: url, personID: targetID, name: "Jordan Vale",
                                      others: others, now: panelTestDate(2026, 12, 10, 13))
        let changeMilliseconds = try milliseconds(3) {
            _ = try PersonPanelLogic.read(databaseURL: url, personID: targetID, name: "Jordan Vale",
                                          others: others, now: panelTestDate(2026, 12, 10, 13))
        }
        var details = PersonDetails()
        details.jobTitle = "Product designer"
        details.company = "Zorvane"
        details.email = "jordan.vale@example.com"
        details.customFields = [PersonCustomField(label: "Slack name", value: "@jordan", position: 0)]
        let addMilliseconds = milliseconds(20) {
            var draft = PersonDetailsDraft(details: details)
            var custom = PersonDetailsDraft.Custom()
            custom.group = .work
            draft.customFields.append(custom)
            _ = draft.outcome(today: panelTestDate(2026, 12, 10, 13))
        }
        let languageStart = DispatchTime.now().uptimeNanoseconds
        let languageCount = PersonDetailsLogic.systemLanguageNames.count
        let languageMilliseconds = Double(DispatchTime.now().uptimeNanoseconds - languageStart) / 1_000_000
        return Result(personChangeMilliseconds: changeMilliseconds,
                      addPressMilliseconds: addMilliseconds,
                      languageNamesMilliseconds: languageMilliseconds,
                      languageCount: languageCount, meetingCount: 300)
    }

    enum SpeedError: Error {
        case noTarget
    }

    /// The budget lines a run prints, so the numbers stand in its log.
    static func budgetLines(_ result: Result) -> [String] {
        [
            "BUDGET milliseconds a change of person on 60 people and 300 meetings \(result.personChangeMilliseconds)",
            "BUDGET milliseconds an Add press draft on 60 people and 300 meetings \(result.addPressMilliseconds)",
            "BUDGET milliseconds system language names first build \(result.languageNamesMilliseconds) count \(result.languageCount)",
        ]
    }
}

@Suite("People panel speed", .serialized)
struct PeoplePanelSpeedTests {
    @Test("A change of person and an Add press stay inside their bounds on 60 people and 300 meetings")
    func speedBounds() throws {
        let result = try PeoplePanelSpeedMeasure.run()
        for line in PeoplePanelSpeedMeasure.budgetLines(result) { print(line) }
        #expect(result.meetingCount == 300)
        #expect(result.languageCount > 100)
        #expect(result.personChangeMilliseconds < 2_000,
                "a change of person took \(result.personChangeMilliseconds) milliseconds")
        #expect(result.addPressMilliseconds < 100,
                "an Add press draft took \(result.addPressMilliseconds) milliseconds")
    }
}
