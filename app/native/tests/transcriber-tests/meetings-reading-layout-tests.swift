// ───────────────────────────────────────────────────────────────
// MODULE: Meetings Reading Layout Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import Observation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

@Suite("Meetings reading layout")
@MainActor
struct MeetingsReadingLayoutTests {
    private static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.firstWeekday = 2
        calendar.timeZone = .current
        return calendar
    }

    private static func date(_ month: Int, _ day: Int, _ hour: Int = 10) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour))!
    }

    private static func row(_ id: Int64, _ month: Int, _ day: Int, minutes: Double = 30) -> FolderMeetingRow {
        FolderMeetingRow(id: id, title: "Meeting \(id)",
                         startTime: ISO8601DateFormatter().string(from: date(month, day)),
                         durationSeconds: minutes * 60, folderID: nil)
    }

    @Test("Desk parts today, the rest of the week, last week and months, newest first with sums")
    func deskGroups() {
        let rows = [Self.row(1, 12, 10, minutes: 25), Self.row(2, 12, 10, minutes: 24), Self.row(3, 12, 8),
                    Self.row(4, 12, 1), Self.row(5, 11, 3)]
        let groups = MeetingsReadingLayout.groups(rows, by: .desk, sort: .default, now: Self.date(12, 10, 13),
                                                  calendar: Self.calendar)
        #expect(groups.map(\.title).prefix(3) == ["Today", "Earlier this week", "Last week"])
        #expect(groups.count == 4)
        #expect(groups[0].facts == "2 meetings · \(FolderBrowserLogic.recordedLabel(49 * 60) ?? "")")
    }

    @Test("Cards group this week as one, and an oldest first sort turns the groups")
    func cardGroups() {
        let rows = [Self.row(1, 12, 10), Self.row(2, 12, 8), Self.row(3, 12, 1)]
        let now = Self.date(12, 10, 13)
        let newest = MeetingsReadingLayout.groups(rows, by: .cards, sort: .default, now: now, calendar: Self.calendar)
        #expect(newest.map(\.title) == ["This week", "Last week"])
        let oldest = MeetingsReadingLayout.groups(rows, by: .cards, sort: FolderSort(key: .lastMeeting, ascending: true),
                                                  now: now, calendar: Self.calendar)
        #expect(oldest.map(\.title) == ["Last week", "This week"])
        #expect(oldest.last?.rows.map(\.id) == [2, 1])
    }

    @Test("A meeting with an unreadable start stands in a last group")
    func unreadableStart() {
        let broken = FolderMeetingRow(id: 9, title: "Broken", startTime: "", durationSeconds: 0, folderID: nil)
        let groups = MeetingsReadingLayout.groups([broken, Self.row(1, 12, 10)], by: .cards, sort: .default,
                                                  now: Self.date(12, 10, 13), calendar: Self.calendar)
        #expect(groups.last?.title == "No date")
    }

    @Test("Month headings format once per month and follow the given language")
    func monthHeadingsFormatOnceAndFollowLanguage() {
        let rows = (1...8).map { index in
            FolderMeetingRow(id: Int64(index), title: "Meeting \(index)",
                             startTime: String(format: "2025-%02d-%02dT10:00:00Z", index <= 4 ? 9 : 10, min(index, 28)),
                             durationSeconds: 1_800, folderID: nil)
        }
        let scope = "reading-months-\(UUID().uuidString)"
        let english = MeetingsReadingLayout.groups(rows, by: .desk, sort: .default, now: Self.date(3, 1, 13),
                                                   calendar: Self.calendar, locale: Locale(identifier: "en_US"),
                                                   scope: scope)
        #expect(PerformanceCounters.value(.readingMonthTitlesFormatted, scope: scope) == 2)
        #expect(english.map(\.title).contains("September 2025"))
        let french = MeetingsReadingLayout.groups(rows, by: .desk, sort: .default, now: Self.date(3, 1, 13),
                                                  calendar: Self.calendar, locale: Locale(identifier: "fr_FR"))
        #expect(french.map(\.title) != english.map(\.title))
    }

    private static let notes = """
    # Planning

    ## Summary
    The team ships on **Friday**.

    ## Decisions
    - Ship to partners first.

    ## Action items
    - [ ] Draft the note {owner=Sami Orr, due=2026-12-11}
    - [x] Check the import
    A line that is no task.

    ## Open questions
    - Who tests?
    """

    @Test("Notes part into summary, decisions, action items and the rest without losing a line")
    func readNotes() {
        let read = MeetingsReadingNotes.read(Self.notes)
        #expect(read.summary == "The team ships on **Friday**.")
        #expect(read.cardText == "The team ships on Friday.")
        #expect(read.decisions == ["Ship to partners first."])
        #expect(read.actions.map(\.isDone) == [false, true])
        #expect(read.openCount == 1)
        #expect(read.footLabel == "1 open")
        #expect(read.rest.contains("A line that is no task."))
        #expect(read.rest.contains("Who tests?"))
        #expect(!read.rest.contains("Draft the note"))
        #expect(!read.rest.contains("# Planning"))
    }

    @Test("Only the heading of the whole note is left out, a part with subheadings keeps its name")
    func headingsKeepTheirParts() {
        let nested = MeetingsReadingNotes.read("# Planning\n\n## Risks\n### Budget\nToo high.\n## Empty\n## Next\nAsk Sam.")
        #expect(nested.rest == "## Risks\n### Budget\nToo high.\n## Next\nAsk Sam.")
        // Two headings of one level name two parts, and a title with words of its own stays.
        #expect(MeetingsReadingNotes.read("# Risks\n## Budget\nToo high.\n# Next\nAsk Sam.").rest.contains("# Risks"))
        #expect(MeetingsReadingNotes.read("# Planning\nWith Sam.\n## Next\nAsk Sam.").rest.contains("# Planning"))
        #expect(MeetingsReadingNotes.read("# Planning\nWith Sam.").rest == "# Planning\nWith Sam.")
    }

    @Test("Bringing a chosen row into view ends when the row stands there and when a newer choice comes")
    @MainActor
    func bringEnds() async {
        let rows = MeetingsAppearedRows()
        var scrolls = 0
        await rows.bring(7) { scrolls += 1; if scrolls == 3 { rows.note(7) } }
        #expect(scrolls == 4)
        rows.leave(7)
        scrolls = 0
        let older = Task { @MainActor in await rows.bring(7) { scrolls += 1 } }
        while scrolls == 0 { await Task.yield() }
        older.cancel()
        await older.value
        #expect(scrolls <= 2)
    }

    @Test("A card foot reads All done when every task is ticked and nothing without tasks")
    func footLabels() {
        #expect(MeetingsReadingNotes.read("## Action items\n- [x] Done").footLabel == "All done")
        #expect(MeetingsReadingNotes.read("## Summary\nWords.").footLabel == nil)
        #expect(!MeetingsReadingNotes.read("Plain agenda words.").hasParts)
    }

    @Test("Arrows walk the grid across groups")
    func gridMoves() {
        let counts = [4, 2]
        func target(_ index: Int, _ direction: TranscriberTileGridDirection) -> Int? {
            MeetingsReadingLayout.gridTarget(index, counts: counts, columns: 3, direction: direction)
        }
        #expect(target(0, .down) == 3)
        #expect(target(2, .down) == 3)
        #expect(target(3, .down) == 4)
        #expect(target(5, .up) == 3)
        #expect(target(0, .up) == nil)
        #expect(target(0, .left) == nil)
        #expect(target(5, .right) == nil)
    }

    @Test("The number of cards in a line follows the page")
    func cardColumns() {
        #expect(MeetingsCardsMetrics.columns(page: 925, factor: 1) == 3)
        #expect(MeetingsCardsMetrics.columns(page: 700, factor: 1) == 2)
        #expect(MeetingsCardsMetrics.columns(page: 320, factor: 1) == 1)
        #expect(MeetingsDeskMetrics.isFolded(page: 759, factor: 1))
        #expect(!MeetingsDeskMetrics.isFolded(page: 760, factor: 1))
        #expect(MeetingsDeskMetrics.listWidth(page: 925, factor: 1) == 284)
    }

    @Test("A tick saves against the text that was read and never over newer notes")
    func tickIsGuarded() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("tick-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let store = DictationStore(databaseURL: root.appendingPathComponent("test.db"))
        try store.migrateIfNeeded()
        let start = Self.date(12, 10)
        let id = try store.insertMeeting(
            title: "Invented", calendarEventID: nil, startTime: start, endTime: start.addingTimeInterval(600),
            rawTranscript: "", formattedNotes: "## Action items\n- [ ] One", micAudioPath: nil, systemAudioPath: nil)
        let read = try #require(try store.meeting(id: id)).formattedNotes
        let line = try #require(MeetingsReadingNotes.read(read).actions.first).line
        let next = try #require(MeetingNotesCheckbox.toggled(read, line: line))
        try store.updateMeetingNotes(id: id, formattedNotes: next, expected: read)
        #expect(try store.meeting(id: id)?.formattedNotes == next)
        #expect(throws: (any Error).self) {
            try store.updateMeetingNotes(id: id, formattedNotes: read, expected: read)
        }
        #expect(try store.meeting(id: id)?.formattedNotes == next)
    }

    @Test("The notes of a meeting are read once until the library announces a change")
    func memoryReadsOnce() {
        let memory = MeetingsReadingMemory()
        var reads = 0
        let read: () -> MeetingRecord? = { reads += 1; return nil }
        #expect(memory.entry(id: 1, known: nil, announcements: 0, read: read) == nil)
        #expect(reads == 1)
    }

    // Fails while the notes are parsed on the main thread as a row appears: the first ask must
    // come back empty, and the count must land when its batch is read off the main thread.
    @Test("A meeting's notes land after its row, read in a batch off the main thread")
    func memoryReadsInBatches() async throws {
        let memory = MeetingsReadingMemory()
        let record = MeetingRecord(id: 9, title: "Invented meeting",
                                   startTime: ISO8601DateFormatter().string(from: Self.date(12, 10)),
                                   durationSeconds: 1_500, rawTranscript: "",
                                   formattedNotes: "## Action items\n- [ ] One\n- [ ] Two",
                                   wordCount: 0, folderID: nil, status: .completed)
        #expect(memory.entry(id: 9, known: record, announcements: 0, read: { record }) == nil)
        var landed: MeetingsReadingMemory.Entry?
        for _ in 0..<200 {
            if let entry = memory.entry(id: 9, known: record, announcements: 0, read: { record }) {
                landed = entry
                break
            }
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(landed?.notes.openCount == 2)
    }

    @Test("A facts line glues each middle dot to the word before it")
    func factsLineGluesDots() {
        let line = MeetingsReadingLayout.factsLine(
            ["10.12.2026 9:53", "25m", "Client projects and regional workshops"])
        #expect(line.components(separatedBy: " ")
            == ["10.12.2026", "9:53\u{00A0}·", "25m\u{00A0}·", "Client", "projects", "and", "regional", "workshops"])
        #expect(MeetingsReadingLayout.factsLine([nil, "25m", ""]) == "25m")
    }

    // Fails while a row without a held record reads the library in the drawing pass: the first
    // ask answers nil and lands through the loader, once.
    @Test("A row without a held record loads through the batch loader")
    @MainActor
    func memoryLoadsThroughLoader() async throws {
        let memory = MeetingsReadingMemory()
        let counter = LoaderCounter()
        let record = MeetingRecord(id: 9, title: "Invented meeting",
                                   startTime: ISO8601DateFormatter().string(from: Self.date(12, 10)),
                                   durationSeconds: 1_500, rawTranscript: "",
                                   formattedNotes: "## Action items\n- [ ] One\n- [ ] Two",
                                   wordCount: 0, folderID: nil, status: .completed)
        memory.recordLoader = { _ in await counter.next(record) }
        #expect(memory.loadedEntry(id: 9, known: nil, announcements: 0) == nil)
        var landed: MeetingsReadingMemory.Entry?
        for _ in 0..<200 {
            if let entry = memory.loadedEntry(id: 9, known: nil, announcements: 0) {
                landed = entry
                break
            }
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(landed?.notes.openCount == 2)
        #expect(await counter.loads == 1)
    }

    @Test("A tick stores the flipped entry at once, so the pane and the counts stay as left")
    func memoryTickedStays() async throws {
        let memory = MeetingsReadingMemory()
        let record = MeetingRecord(id: 9, title: "Invented meeting",
                                   startTime: ISO8601DateFormatter().string(from: Self.date(12, 10)),
                                   durationSeconds: 1_500, rawTranscript: "",
                                   formattedNotes: "## Action items\n- [ ] One\n- [ ] Two",
                                   wordCount: 0, folderID: nil, status: .completed)
        var landed: MeetingsReadingMemory.Entry?
        for _ in 0..<200 {
            if let entry = memory.entry(id: 9, known: record, announcements: 0, read: { record }) {
                landed = entry
                break
            }
            try await Task.sleep(for: .milliseconds(10))
        }
        let held = try #require(landed)
        let line = try #require(held.notes.actions.first).line
        let fresh = MeetingRecord(id: 9, title: "Invented meeting",
                                  startTime: record.startTime, durationSeconds: 1_500, rawTranscript: "",
                                  formattedNotes: try #require(
                                      MeetingNotesCheckbox.toggled(record.formattedNotes, line: line)),
                                  wordCount: 0, folderID: nil, status: .completed)
        #expect(memory.storeTicked(record: fresh, line: line, announcements: 0))
        let after = memory.entry(id: 9, known: fresh, announcements: 0, read: { fresh })
        #expect(after?.notes.openCount == 1)
        #expect(after?.notes.footLabel == "1 open")
        #expect(after?.record.formattedNotes == fresh.formattedNotes)
        #expect(!memory.storeTicked(record: fresh, line: 99, announcements: 0),
                "a line the held notes do not hold stores nothing")
    }

    @Test("A card fits its summary once per entry, width and face, never per draw")
    func cardFitKeptPerEntry() {
        let notes = MeetingsReadingNotes.read("""
        ## Summary
        The team ships the beta on Friday and collects feedback for two weeks. The export path stays until the migration is over and the partner list gets one last check.
        """)
        let record = MeetingRecord(id: 9, title: "Invented meeting",
                                   startTime: ISO8601DateFormatter().string(from: Self.date(12, 10)),
                                   durationSeconds: 1_500, rawTranscript: "",
                                   formattedNotes: "## Summary\nInvented words stand here.",
                                   wordCount: 0, folderID: nil, status: .completed)
        let entry = MeetingsReadingMemory.Entry(record: record, notes: notes)
        let font = AppFonts.font(size: TranscriberTheme.textSize(MeetingsCardsMetrics.summaryTextSize))
        let width = MeetingsCardsMetrics.summaryWidth(page: 925, columns: 3)
        #expect(entry.cardText(textWidth: width, font: font)
            == notes.cardText(textWidth: width, font: font))
        _ = entry.cardText(textWidth: width, font: font)
        _ = entry.cardText(textWidth: width, font: font)
        #expect(entry.cardFits.count == 1, "three draws fit once")
        let wider = width + 120
        #expect(entry.cardText(textWidth: wider, font: font)
            == notes.cardText(textWidth: wider, font: font))
        #expect(entry.cardFits.count == 2, "a new width fits once more")
        let other = MeetingsReadingMemory.Entry(record: record, notes: notes)
        _ = other.cardText(textWidth: width, font: font)
        #expect(other.cardFits.count == 1, "a new entry fits for itself")
    }

    @Test("Widths hold from the fold to a wide page")
    func widthsHold() {
        #expect(MeetingsDeskMetrics.listWidth(page: 759, factor: 1) == 759)
        #expect(MeetingsDeskMetrics.listWidth(page: 760, factor: 1) == 284)
        #expect(MeetingsDeskMetrics.listWidth(page: 1_724, factor: 1) == 344)
        #expect(MeetingsCardsMetrics.columns(page: 1_040, factor: 1) == 4)
        #expect(MeetingsCardsMetrics.columns(page: 1_724, factor: 1) == 5)
        #expect(MeetingsReadingBar<EmptyView>.countLeavesBelow == 700)
        #expect(TranscriberPageBarPlan.plan(available: 500, least: 220, controls: 400, gap: 12).wraps)
        #expect(!TranscriberPageBarPlan.plan(available: 900, least: 220, controls: 400, gap: 12).wraps)
    }

    @Test("Group lengths read without a padded minute")
    func groupLengthPadding() {
        let rows = [Self.row(1, 12, 10, minutes: 65), Self.row(2, 12, 10, minutes: 60)]
        let groups = MeetingsReadingLayout.groups(rows, by: .desk, sort: .default,
                                                   now: Self.date(12, 10, 13), calendar: Self.calendar)
        #expect(groups.first?.facts == "2 meetings · 2h 5m")
        #expect(MeetingsReadingLayout.lengthLabel(65 * 60) == "1h 5m")
        #expect(MeetingsReadingLayout.lengthLabel(25 * 60) == "25m")
        #expect(MeetingsReadingLayout.lengthLabel(0) == nil)
    }

    // Fails while a card cuts its summary at a character count: at the drawn card width the
    // first whole sentence fits in two lines and the next one does not stand beside it.
    @Test("A card stops after the last whole sentence that fits in two lines")
    func cardStopsAtWholeSentences() {
        let notes = MeetingsReadingNotes.read("""
        ## Summary
        The team ships the beta on Friday and collects feedback for two weeks. The export path stays until the migration is over and the partner list gets one last check.
        """)
        let font = AppFonts.font(size: TranscriberTheme.textSize(MeetingsCardsMetrics.summaryTextSize))
        let width = MeetingsCardsMetrics.summaryWidth(page: 925, columns: 3)
        #expect(notes.cardText(textWidth: width, font: font)
            == "The team ships the beta on Friday and collects feedback for two weeks.")
        #expect(notes.summarySentences.count == 2)
    }

    @Test("A card leaves out every line that only divides, and the reading summary keeps it")
    func cardLeavesOutDividerLines() {
        for divider in ["***", "---", "___", "* * *", "- - -", "_ _ _"] {
            let notes = MeetingsReadingNotes.read("## Summary\n\(divider)\nThe team met to align on the plan.")
            #expect(notes.summarySentences == ["The team met to align on the plan."], "divider \(divider)")
            #expect(notes.summary.contains(divider), "divider \(divider)")
        }
    }

    @Test("A bold line and a list line are no dividers for a card")
    func cardKeepsBoldAndListLines() {
        let bold = MeetingsReadingNotes.read("## Summary\n**The team** met to align.")
        #expect(bold.summarySentences == ["The team met to align."])
        let list = MeetingsReadingNotes.read("## Summary\n- The team met to align.")
        #expect(list.summarySentences == ["The team met to align."])
    }

    @Test("A first sentence too long for two lines stands whole for the card to cut")
    func firstSentenceStandsWhole() {
        let long = "The team ships the beta on Friday and collects feedback for two weeks from every partner team in every region we serve today. A second sentence follows it here."
        let notes = MeetingsReadingNotes.read("## Summary\n\(long)")
        let font = AppFonts.font(size: TranscriberTheme.textSize(MeetingsCardsMetrics.summaryTextSize))
        #expect(notes.cardText(textWidth: 120, font: font)
            == "The team ships the beta on Friday and collects feedback for two weeks from every partner team in every region we serve today.")
        let short = MeetingsReadingNotes.read("## Summary\nShort one. Short two.")
        #expect(short.cardText(textWidth: 400, font: font) == "Short one. Short two.")
    }

    private static func readingRecord(notes: String) -> MeetingRecord {
        MeetingRecord(id: 9, title: "Zorvane quarterly planning",
                      startTime: ISO8601DateFormatter().string(from: date(12, 10, 9)),
                      durationSeconds: 1_500, rawTranscript: "", formattedNotes: notes,
                      wordCount: 0, folderID: nil, status: .completed)
    }

    private static func readingLinks() -> [TranscriberPersonLink] {
        ["Avery Quinn", "Jordan Vale", "Sam Ortega"].map { name in
            TranscriberPersonLink(
                person: MeetingParticipantDraft(participantIdentifier: "drawing-\(name)",
                                                displayName: name, emailAddress: nil),
                card: { TranscriberPersonCard(name: name, count: 1, last: nil, folders: []) },
                open: {}, filter: {}, rename: {})
        }
    }

    private static func readingProbe(width: CGFloat, notes: String,
                                     showsSummaryHeading: Bool) -> RenderedViewProbe<MeetingsReadingArea> {
        RenderedViewProbe(MeetingsReadingArea(
            entry: .init(record: readingRecord(notes: notes),
                         notes: MeetingsReadingNotes.read(notes)),
            links: readingLinks(), marks: [], folderName: "Client projects",
            showsSummaryHeading: showsSummaryHeading,
            onCopySummary: { _ in true }, onToggle: { _ in }),
            width: width, height: rem(500))
    }

    // Fails while the faces stand at the top right of a narrow reading area and squeeze the
    // title onto three lines, the summary stands without its heading there, and a task wraps
    // beside its date and face.
    @Test("At a narrow width the title takes the width and a task stands on one line")
    @MainActor
    func readingHeadStacksAtNarrowWidth() throws {
        let notes = "## Summary\nThe team ships on Friday.\n\n## Action items\n"
            + "- [ ] Draft the release note {owner=Sam Ortega, due=2026-12-11}"
        let probe = Self.readingProbe(width: rem(284), notes: notes, showsSummaryHeading: true)
        defer { probe.close() }
        let title = try #require(probe.node(containing: "Zorvane quarterly planning"))
        #expect(title.frame.height <= rem(56))
        // The title's accessibility frame reports its longest line, so the width it
        // takes is measured against that line in the title face: squeezed beside the
        // faces, the first line would break after one word.
        let titleFont = NSFont.systemFont(ofSize: 20 * TranscriberTheme.zoom.factor, weight: .semibold)
        let firstLineWidth = ("Zorvane quarterly" as NSString).size(withAttributes: [.font: titleFont]).width
        #expect(title.frame.width >= firstLineWidth - 2 * TranscriberTheme.zoom.factor,
                "first title line \(title.frame.width) of \(firstLineWidth)")
        let facts = try #require(probe.node(containing: "10.12.2026"))
        #expect(title.frame.minY > facts.frame.minY)
        let heading = try #require(probe.node(label: MeetingsCopy.Reading.summary))
        let summary = try #require(probe.node(containing: "The team ships on Friday"))
        #expect(heading.frame.minY > summary.frame.minY)
        let task = try #require(probe.node(containing: "Draft the release note"))
        #expect(task.frame.height <= rem(34))
    }

    @Test("At a wide width the title stands on one line and no summary heading stands")
    @MainActor
    func readingHeadStaysBesideAtWideWidth() throws {
        let notes = "## Summary\nThe team ships on Friday."
        let probe = Self.readingProbe(width: rem(620), notes: notes, showsSummaryHeading: false)
        defer { probe.close() }
        let title = try #require(probe.node(containing: "Zorvane quarterly planning"))
        #expect(title.frame.height <= rem(40))
        #expect(probe.node(label: MeetingsCopy.Reading.summary) == nil)
        let facts = try #require(probe.node(containing: "10.12.2026"))
        #expect(title.frame.minY > facts.frame.minY)
    }

    @Test("A meeting with no notes says so in the reading area")
    @MainActor
    func readingAreaNamesMissingNotes() throws {
        let probe = Self.readingProbe(width: rem(284), notes: "", showsSummaryHeading: true)
        defer { probe.close() }
        #expect(probe.strings.contains(MeetingsCopy.Reading.noNotesYet))
        let title = try #require(probe.node(containing: "Zorvane quarterly planning"))
        #expect(title.frame.height <= rem(56))
    }

    // MARK: - DRAWN VIEW PROBES

    private static func timedRow(_ id: Int64, _ title: String, _ day: Int, _ hour: Int, _ minute: Int,
                                 minutes: Double) -> FolderMeetingRow {
        FolderMeetingRow(id: id, title: title,
                         startTime: ISO8601DateFormatter().string(from: calendar.date(from: DateComponents(
                             year: 2026, month: 12, day: day, hour: hour, minute: minute))!),
                         durationSeconds: minutes * 60, folderID: 1)
    }

    private static func record(_ row: FolderMeetingRow, notes: String) -> MeetingRecord {
        MeetingRecord(id: row.id, title: row.title, startTime: row.startTime,
                      durationSeconds: row.durationSeconds, rawTranscript: "",
                      formattedNotes: notes, wordCount: 0, folderID: row.folderID, status: .completed)
    }

    private static func probeSource(groups: [MeetingsReadingLayout.Group], now: Date,
                                    records: [Int64: MeetingRecord],
                                    markedID: Int64? = nil,
                                    select: @escaping (Int64) -> Void = { _ in }) -> MeetingsReadingSource {
        let notesByID = records.mapValues { MeetingsReadingNotes.read($0.formattedNotes) }
        return MeetingsReadingSource(
            groups: groups, now: now, markedID: markedID, matchCounts: [:],
            entry: { id in records[id].map { MeetingsReadingMemory.Entry(record: $0, notes: notesByID[id]!) } },
            record: { records[$0] },
            prefetch: { _ in },
            links: { _ in [] },
            marks: { _ in [.tag("Recorded", .neutral)] },
            folderName: { _ in "Client projects" },
            menuSections: { _ in [] },
            select: select, mark: { _ in }, open: { _ in },
            drag: FolderDragSession(),
            menuClosed: {})
    }

    private static func close(_ value: CGFloat, _ expected: CGFloat) -> Bool {
        abs(value - expected) <= 1
    }

    // Fails while the Desk words stand off the search edge and the counts stand on two edges.
    // At the drawn width the row words and the heading words share one edge with the search field.
    // The heading facts and the row badge share the other edge.
    @Test("Desk words and counts share the bar edges, and VoiceOver reads the row whole")
    @MainActor
    func deskWordsShareEdges() throws {
        let rows = [
            Self.timedRow(1, "Halvik launch standup", 10, 11, 3, minutes: 60),
            Self.timedRow(2, "Zorvane quarterly planning", 10, 9, 53, minutes: 65),
        ]
        let now = Self.date(12, 10, 13)
        let groups = MeetingsReadingLayout.groups(rows, by: .desk, sort: .default, now: now,
                                                   calendar: Self.calendar)
        let records: [Int64: MeetingRecord] = [
            1: Self.record(rows[0], notes: "## Summary\nReady.\n\n## Action items\n- [ ] One\n- [ ] Two"),
            2: Self.record(rows[1], notes: "## Summary\nReady.\n\n## Action items\n- [ ] One\n- [ ] Two\n- [x] Done"),
        ]
        let probe = RenderedViewProbe(MeetingsDeskList(source: Self.probeSource(
            groups: groups, now: now, records: records)), width: rem(300), height: rem(500))
        defer { probe.close() }
        let container = try #require(probe.node(label: MeetingsCopy.Shared.meetings))
        let heading = try #require(probe.node(containing: "Today, 2 meetings"))
        let zorvane = try #require(probe.node(containing: "Zorvane quarterly planning"))
        #expect(!(zorvane.label ?? "").contains("1h 05m"))
        #expect((zorvane.label ?? "").contains("1h 5m"))
        #expect((zorvane.label ?? "").contains("Recorded, 2 open"))
        #expect(Self.close(zorvane.frame.minX - container.frame.minX, rem(12)))
        #expect(Self.close(heading.frame.minX + rem(10) - container.frame.minX, rem(20)))
        #expect(Self.close(container.frame.maxX - zorvane.frame.maxX, rem(12)))
        #expect(Self.close(heading.frame.maxX - rem(10), zorvane.frame.maxX - rem(8)))
        #expect(Self.close(zorvane.frame.height, rem(44)))
    }

    // Fails while a Desk row has tap gestures only: the key loop walk, which stands in for Tab,
    // reaches no row and nothing selects one. A focused row selects its meeting.
    @Test("Tab reaches a Desk row and selects its meeting",
          .enabled("Keyboard navigation is off on this Mac") {
              await MainActor.run { NSApplication.shared.isFullKeyboardAccessEnabled }
          })
    func tabReachesDeskRow() async throws {
        final class Log { var selected: [Int64] = [] }
        let log = Log()
        let rows = [
            Self.timedRow(1, "Halvik launch standup", 10, 11, 3, minutes: 60),
            Self.timedRow(2, "Zorvane quarterly planning", 10, 9, 53, minutes: 65),
        ]
        let now = Self.date(12, 10, 13)
        let groups = MeetingsReadingLayout.groups(rows, by: .desk, sort: .default, now: now,
                                                    calendar: Self.calendar)
        let records: [Int64: MeetingRecord] = [
            1: Self.record(rows[0], notes: "Ready."),
            2: Self.record(rows[1], notes: "Ready."),
        ]
        let probe = RenderedViewProbe(MeetingsDeskList(source: Self.probeSource(
            groups: groups, now: now, records: records, select: { log.selected.append($0) })),
            width: rem(400), height: rem(500))
        defer { probe.close() }
        await probe.settle(8)
        for _ in 0..<8 where log.selected.isEmpty {
            if let start = (probe.window.firstResponder as? NSView) ?? probe.window.contentView {
                probe.window.selectKeyView(following: start)
            }
            await probe.settle(4)
        }
        #expect(!log.selected.isEmpty, "Tab never selected a Desk row")
        #expect(log.selected.first.map { rows.map(\.id).contains($0) } == true,
                "Tab selected a meeting the list does not draw")
    }

    // Fails while the grid stands on the fluid gutter with wide gaps and short cards: at the
    // drawn width heading, search field and cards share both edges, the gaps are the drawn
    // ones and a card is the drawn height.
    @Test("Cards share the bar edges with the drawn gaps and height, and VoiceOver reads each card")
    @MainActor
    func cardsShareEdges() throws {
        let rows = [
            Self.timedRow(1, "Halvik launch standup", 10, 11, 3, minutes: 24),
            Self.timedRow(2, "Zorvane quarterly planning", 10, 9, 53, minutes: 65),
            Self.timedRow(3, "Vantor budget review", 9, 14, 0, minutes: 36),
        ]
        let now = Self.date(12, 10, 13)
        let groups = MeetingsReadingLayout.groups(rows, by: .cards, sort: .default, now: now,
                                                   calendar: Self.calendar)
        let records: [Int64: MeetingRecord] = [
            1: Self.record(rows[0], notes: "## Summary\nThe store page copy is ready. Screenshots follow tomorrow.\n\n## Action items\n- [ ] One\n- [ ] Two"),
            2: Self.record(rows[1], notes: "## Summary\nThe team ships the beta on Friday and collects feedback for two weeks. The export path stays until the migration is over.\n\n## Action items\n- [ ] One\n- [ ] Two"),
            3: Self.record(rows[2], notes: "## Summary\nTravel is under budget. The tools budget moves to January.\n\n## Action items\n- [x] Done"),
        ]
        let probe = RenderedViewProbe(MeetingsCardsGrid(source: Self.probeSource(
            groups: groups, now: now, records: records), width: rem(925)), width: rem(925), height: rem(660))
        defer { probe.close() }
        let container = try #require(probe.node(label: MeetingsCopy.Shared.meetings))
        let heading = try #require(probe.node(containing: "This week, 3 meetings"))
        let first = try #require(probe.node(containing: "Halvik launch standup"))
        let second = try #require(probe.node(containing: "Zorvane quarterly planning"))
        let third = try #require(probe.node(containing: "Vantor budget review"))
        #expect((heading.label ?? "").contains("2h 5m"))
        #expect((second.label ?? "").contains("1h 5m"))
        #expect(!(second.label ?? "").contains("1h 05m"))
        #expect((first.label ?? "").contains("Client projects, 2 open"))
        #expect((third.label ?? "").contains("All done"))
        #expect(Self.close(first.frame.minX - container.frame.minX, rem(20)))
        #expect(Self.close(container.frame.maxX - third.frame.maxX, rem(20)))
        #expect(Self.close(second.frame.minX - first.frame.maxX, rem(12)))
        #expect(Self.close(first.frame.height, rem(148)))
        #expect(Self.close(heading.frame.minX + rem(10) - container.frame.minX, rem(20)))
        #expect(Self.close(heading.frame.minY - first.frame.maxY, rem(12)))
    }

    // Fails while the scroll to a chosen meeting or the view change ignores Reduce Motion.
    // Both go through the shared motion, and the chosen row is already in view at once.
    @Test("A scroll to the chosen meeting lands at once under Reduce Motion")
    @MainActor
    func scrollLandsUnderReduceMotion() async throws {
        let packageRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        for file in ["meetings-desk-view.swift", "meetings-cards-view.swift"] {
            let source = try String(contentsOf: packageRoot
                .appendingPathComponent("sources/native-app/\(file)"), encoding: .utf8)
            #expect(source.components(separatedBy: "TranscriberMotion.perform").count == 2,
                    "\(file) must scroll through the shared motion")
        }
        let viewSource = try String(contentsOf: packageRoot
            .appendingPathComponent("sources/native-app/meetings-view.swift"), encoding: .utf8)
        let changeStart = try #require(viewSource.range(of: "func setFolderView"))
        let changeEnd = try #require(viewSource.range(of: "func setFolderSort", range: changeStart.upperBound..<viewSource.endIndex))
        #expect(viewSource[changeStart.lowerBound..<changeEnd.lowerBound]
            .contains("TranscriberMotion.perform"),
                "a view change must take its motion from the shared setting")

        // The shared motion a view change runs through follows the forced setting at once
        // and still runs its change in the same call.
        var changes = 0
        TranscriberMotion.setting.forced = true
        #expect(TranscriberMotion.prefersReducedMotion)
        #expect(TranscriberMotion.perform { changes += 1; return changes } == 1)
        TranscriberMotion.setting.forced = false
        #expect(!TranscriberMotion.prefersReducedMotion)
        #expect(TranscriberMotion.perform { changes += 1; return changes } == 2)

        TranscriberMotion.setting.forced = true
        defer { TranscriberMotion.setting.forced = nil }
        let rows = (0..<30).map { index in
            Self.timedRow(Int64(index + 1), "Invented meeting \(index + 1)", 10, 9, index % 60, minutes: 25)
        }
        let now = Self.date(12, 10, 13)
        let groups = MeetingsReadingLayout.groups(rows, by: .desk, sort: .default, now: now,
                                                   calendar: Self.calendar)
        let records = Dictionary(uniqueKeysWithValues: rows.map { ($0.id, Self.record($0, notes: "")) })
        let model = ReadingProbeSelection()
        let probe = RenderedViewProbe(DeskScrollProbe(groups: groups, now: now, records: records, model: model),
                                      width: rem(300), height: rem(300))
        defer { probe.close() }
        await probe.settle()
        let scroll = try #require(probe.scrollViews.first)
        let before = scroll.contentView.bounds.origin.y
        // Rows stand newest first, so the oldest meeting stands last: the far jump.
        model.markedID = rows.first?.id
        // The scroll hops through a task before it lands, so settle until it has had
        // its rounds rather than a fixed few.
        await probe.settle(20, milliseconds: 25)
        let after = scroll.contentView.bounds.origin.y
        // Twenty-nine rows of the two-line step stand above the chosen row, less the
        // 300-point viewport that already shows the last of them.
        #expect(after > before + rem(900), "scroll moved from \(before) to \(after)")
        let chosen = try #require(probe.nodes.first { ($0.label ?? "").hasPrefix("Invented meeting 1,") },
                                  "chosen row labels: \(probe.strings)")
        let viewport = scroll.convert(scroll.bounds, to: nil)
        #expect(chosen.frame.intersects(viewport))
    }
}

private actor LoaderCounter {
    private(set) var loads = 0

    func next(_ record: MeetingRecord) -> MeetingRecord {
        loads += 1
        return record
    }
}

@MainActor @Observable
private final class ReadingProbeSelection {
    var markedID: Int64?
}

private struct DeskScrollProbe: View {
    let groups: [MeetingsReadingLayout.Group]
    let now: Date
    let records: [Int64: MeetingRecord]
    let model: ReadingProbeSelection

    var body: some View {
        MeetingsDeskList(source: MeetingsReadingSource(
            groups: groups, now: now, markedID: model.markedID, matchCounts: [:],
            entry: { id in records[id].map { MeetingsReadingMemory.Entry(
                record: $0, notes: MeetingsReadingNotes.read($0.formattedNotes)) } },
            record: { records[$0] },
            prefetch: { _ in },
            links: { _ in [] },
            marks: { _ in [] },
            folderName: { _ in "Unfiled" },
            menuSections: { _ in [] },
            select: { _ in }, mark: { _ in }, open: { _ in },
            drag: FolderDragSession(),
            menuClosed: {}))
    }
}
