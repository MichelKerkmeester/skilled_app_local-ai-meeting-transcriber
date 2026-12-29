// ───────────────────────────────────────────────────────────────
// MODULE: List Search Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import QuartzCore
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

// MARK: - 1. REGIONAL FORMATTING AND PREPARED CACHES

@Suite("List search", .serialized)
struct ListSearchTests {
    private func folder(_ id: Int64, _ name: String, parent: Int64? = nil) -> MeetingFolder {
        MeetingFolder(id: id, name: name, parentID: parent, createdAt: "2026-01-01T00:00:00Z")
    }

    private func row(_ id: Int64, _ title: String, folder: Int64?,
                     event: String? = nil,
                     occurrence: CalendarOccurrenceReference? = nil) -> FolderMeetingRow {
        FolderMeetingRow(id: id, title: title, startTime: "2026-12-10T10:00:00",
                         durationSeconds: 600, folderID: folder,
                         calendarEventID: event, calendarOccurrence: occurrence)
    }

    private func record(_ id: Int64, _ title: String, folder: Int64?,
                        event: String? = nil,
                        occurrence: CalendarOccurrenceReference? = nil) -> MeetingRecord {
        MeetingRecord(id: id, title: title, startTime: "2026-12-10T10:00:00",
                      durationSeconds: 600, rawTranscript: "", formattedNotes: "",
                      wordCount: 0, folderID: folder, calendarEventID: event,
                      calendarOccurrence: occurrence)
    }

    @Test("ListSearch.region rebuilds rows and week when the regional formatting changes")
    @MainActor
    func region() async throws {
        let box = FoldersContentCacheBox()
        let place = folder(1, "Client projects")
        let meeting = row(7, "Weekly sync", folder: 1)
        let loaded = record(7, "Weekly sync", folder: 1)
        var input = FoldersContentInput()
        input.folders = [place]
        input.folderBrowserMeetings = [meeting]
        input.meetingRows = [loaded]
        input.nowMinute = Date(timeIntervalSince1970: 1_800_000_000)
        input.timeZoneIdentifier = "UTC"
        input.localeIdentifier = "en_US"
        input.calendarIdentifier = .gregorian
        input.firstWeekday = 2
        input.formattingRevision = 0

        var contentBuilds = 0
        _ = box.content(for: input) { contentBuilds += 1; return FoldersContent() }
        #expect(contentBuilds == 1)
        _ = box.content(for: input) { contentBuilds += 1; return FoldersContent() }
        #expect(contentBuilds == 1)

        var weekBuilds = 0
        _ = box.weekContent(for: input) { weekBuilds += 1; return FoldersWeekContent() }
        #expect(weekBuilds == 1)

        // A clock convention change can keep the locale identifier and the minute alike.
        var regionChanged = input
        regionChanged.formattingRevision = 1
        #expect(regionChanged != input)
        _ = box.content(for: regionChanged) { contentBuilds += 1; return FoldersContent() }
        #expect(contentBuilds == 2)
        _ = box.weekContent(for: regionChanged) { weekBuilds += 1; return FoldersWeekContent() }
        #expect(weekBuilds == 2)

        var localeChanged = input
        localeChanged.localeIdentifier = "en_GB"
        #expect(localeChanged != input)
        var calendarChanged = input
        calendarChanged.calendarIdentifier = .buddhist
        #expect(calendarChanged != input)
        var weekdayChanged = input
        weekdayChanged.firstWeekday = 1
        #expect(weekdayChanged != input)

        // The prepared rows follow the input formatting.
        func rowsInput(_ locale: String, _ revision: Int) -> FoldersRowsInput {
            FoldersRowsInput(folders: [place], meetings: [meeting], browserPeople: [:],
                             summaries: [], localeIdentifier: locale, timeZoneIdentifier: "UTC",
                             calendarIdentifier: .gregorian, firstWeekday: 2,
                             formattingRevision: revision)
        }
        var rowBuilds = 0
        let rowsUS = rowsInput("en_US", 0)
        _ = box.rowContent(for: rowsUS) { rowBuilds += 1; return FoldersPreparedRows() }
        #expect(rowBuilds == 1)
        _ = box.rowContent(for: rowsInput("en_US", 1)) { rowBuilds += 1; return FoldersPreparedRows() }
        #expect(rowBuilds == 2)

        let date = Date(timeIntervalSince1970: 1_800_000_000)
        let zone = try #require(TimeZone(identifier: "UTC"))
        let us = FoldersPageText.dateTime(date, locale: Locale(identifier: "en_US"), timeZone: zone)
        let gb = FoldersPageText.dateTime(date, locale: Locale(identifier: "en_GB"), timeZone: zone)
        #expect(us != gb)

        // The system locale report advances the revision even when the identifier stays equal.
        let before = FoldersFormattingRevision.shared.revision
        NotificationCenter.default.post(name: NSLocale.currentLocaleDidChangeNotification, object: nil)
        var advanced = false
        for _ in 0..<100 where !advanced {
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(1))
            advanced = FoldersFormattingRevision.shared.revision > before
        }
        #expect(advanced)
    }

    @Test("ListSearch.weekBound keeps at most five prepared weeks")
    @MainActor
    func weekBound() {
        let box = FoldersContentCacheBox()
        let calendar = FoldersFormatting.calendar(
            calendarIdentifier: .gregorian, firstWeekday: 2, timeZoneIdentifier: "UTC")
        let locale = Locale(identifier: "en_US_POSIX")
        let start = calendar.date(from: DateComponents(year: 2026, month: 1, day: 5))!
        let before = PerformanceCounters.value(.foldersWeekDaysBuilds)
        var peak = 0
        for index in 0..<500 {
            let week = calendar.date(byAdding: .day, value: index * 7, to: start)!
            _ = box.preparedWeek(for: week, events: [], calendar: calendar, locale: locale)
            peak = max(peak, box.preparedWeekCount)
        }
        #expect(peak <= 5, "kept \(peak) prepared weeks")
        #expect(box.preparedWeekCount <= 5)

        let builds = PerformanceCounters.value(.foldersWeekDaysBuilds) - before
        let neighbour = calendar.date(byAdding: .day, value: 499 * 7 - 7, to: start)!
        _ = box.preparedWeek(for: neighbour, events: [], calendar: calendar, locale: locale)
        #expect(PerformanceCounters.value(.foldersWeekDaysBuilds) - before == builds,
                "the neighbour week was prepared again")

        let old = calendar.date(byAdding: .day, value: 100 * 7, to: start)!
        _ = box.preparedWeek(for: old, events: [], calendar: calendar, locale: locale)
        #expect(PerformanceCounters.value(.foldersWeekDaysBuilds) - before == builds + 1,
                "a week far behind stayed in the cache")
        #expect(box.preparedWeekCount <= 5)

        var input = FoldersContentInput()
        input.nowMinute = Date(timeIntervalSince1970: 1_800_000_000)
        _ = box.weekContent(for: input) { FoldersWeekContent() }
        #expect(box.preparedWeekCount == 0, "a week input change kept prepared weeks")
    }

    @Test("ListSearch.projection keeps the matching rules, ordering and match cap")
    func projection() {
        let folders = [folder(1, "Client projects"), folder(2, "Café reviews", parent: 1)]
        let meetings = [
            FolderMeetingRow(id: 1, title: "Agenda planning", startTime: "2026-12-10T10:00:00",
                             durationSeconds: 60, folderID: 1),
            FolderMeetingRow(id: 2, title: "Café agenda", startTime: "2026-12-11T10:00:00",
                             durationSeconds: 60, folderID: 2),
            FolderMeetingRow(id: 3, title: "Loose agenda", startTime: "2026-12-12T10:00:00",
                             durationSeconds: 60, folderID: nil),
        ]
        let summaries = FolderSummaryLogic.summaries(
            meetings: meetings, folders: folders, now: Date(timeIntervalSince1970: 1_800_000_000))
        let index = FoldersTreeIndex(
            folders: folders, summaries: summaries, meetings: meetings,
            sort: FolderSort(key: .lastMeeting, ascending: false), revision: 1)
        let state = FoldersPageState(open: [nil, 1, 2])
        let all = index.project(query: "agenda", state: state, scope: .all)
        #expect(all.rows.compactMap { $0.meeting?.id } == [3, 2, 1])
        #expect(all.matchIDs == ["meeting:1", "meeting:2", "meeting:3"])
        #expect(all.selection?.item == .meeting(3))
        let accented = index.project(query: "cafe", state: state, scope: .all)
        #expect(accented.rows.compactMap { $0.meeting?.id } == [2])
        #expect(accented.matchIDs == ["meeting:2"])
        let folderName = index.project(query: "Client", state: FoldersPageState(), scope: .all)
        #expect(folderName.rows.map(\.item) == [.folder(1)])
        #expect(folderName.rows.first?.isOpen == false)
        #expect(folderName.rows.first?.folder?.id == 1)
        let scoped = index.project(query: "agenda", state: state, scope: .folder(1))
        #expect(Set(scoped.matchIDs) == ["meeting:1", "meeting:2"])
        let unfiled = index.project(query: "agenda", state: state, scope: .unfiled)
        #expect(unfiled.matchIDs == ["meeting:3"])
        let clear = index.project(query: "  ", state: FoldersPageState(open: [1]), scope: .all)
        #expect(clear.matchIDs.isEmpty)
        #expect(clear.rows.map(\.item) == [.unfiled, .folder(1), .folder(2), .meeting(1)])
        // The original scoped order above the cap fills two hundred ids at most.
        var many: [FolderMeetingRow] = []
        for id in 1...260 {
            many.append(FolderMeetingRow(
                id: Int64(id), title: "Agenda \(id)", startTime: "2026-12-10T10:00:00",
                durationSeconds: 60, folderID: nil))
        }
        let capped = FoldersTreeIndex(folders: [], summaries: [], meetings: many,
                                      sort: nil, revision: 2)
            .project(query: "agenda", state: FoldersPageState(open: [nil]), scope: .all)
        #expect(capped.matchIDs.count == GlobalSearchIndex.maximumSummaryCount)
        #expect(capped.matchIDs.first == "meeting:1")
    }

    @Test("ListSearch.decoration publishes title rows first and ignores stale completions")
    @MainActor
    func decoration() async throws {
        let place = folder(1, "Client projects")
        let meetings = [
            FolderMeetingRow(id: 1, title: "Agenda planning", startTime: "2026-12-10T10:00:00",
                             durationSeconds: 60, folderID: 1),
            FolderMeetingRow(id: 2, title: "Agenda review", startTime: "2026-12-11T10:00:00",
                             durationSeconds: 60, folderID: 1),
        ]
        let summaries = FolderSummaryLogic.summaries(
            meetings: meetings, folders: [place], now: Date(timeIntervalSince1970: 1_800_000_000))
        let index = FoldersTreeIndex(
            folders: [place], summaries: summaries, meetings: meetings, sort: nil, revision: 1)
        let input = BrowserSearchInput(
            index: index, state: FoldersPageState(open: [nil, 1]), filterKey: "all")
        let search = BrowserSearch()
        var pending: [(String, [String], CheckedContinuation<[String: GlobalSearchMatchSummary], Error>)] = []
        search.update(input: input) { query, ids in
            try await withCheckedThrowingContinuation { continuation in
                pending.append((query, ids, continuation))
            }
        }
        search.query = "ag"
        // Title rows are there at once, before any decoration lands.
        #expect(search.result.rows.compactMap { $0.meeting?.id } == [2, 1])
        #expect(search.result.matchIDs == ["meeting:1", "meeting:2"])
        #expect(search.matchCounts.isEmpty)
        for _ in 0..<100 where pending.count < 1 { try? await Task.sleep(for: .milliseconds(1)) }
        #expect(pending.count == 1)
        #expect(pending[0].0 == "ag")

        search.query = "age"
        for _ in 0..<100 where pending.count < 2 { try? await Task.sleep(for: .milliseconds(1)) }
        #expect(pending.count == 2)
        #expect(pending[1].0 == "age")
        pending[1].2.resume(returning: ["meeting:1": GlobalSearchMatchSummary(count: 2, excerpt: "")])
        for _ in 0..<100 where search.matchCounts.isEmpty { try? await Task.sleep(for: .milliseconds(1)) }
        #expect(search.matchCounts == [1: 2])
        // The older read completes last and must write nothing.
        pending[0].2.resume(returning: ["meeting:1": GlobalSearchMatchSummary(count: 9, excerpt: "")])
        try await Task.sleep(for: .milliseconds(20))
        #expect(search.matchCounts == [1: 2])

        // Clearing drops the stale decoration and lists everything again.
        search.query = ""
        #expect(search.matchCounts.isEmpty)
        #expect(search.result.rows.compactMap { $0.meeting?.id } == [2, 1])
        #expect(search.result.matchIDs.isEmpty)
    }

    @Test("ListSearch.series keys the panel statistics by the effective loaded records")
    @MainActor
    func series() {
        let box = FoldersContentCacheBox()
        let place = folder(1, "Client projects")
        let browserRow = row(7, "Weekly sync", folder: 1, event: "evt")
        let startA = Date(timeIntervalSince1970: 1_790_000_000)
        let occurrenceA = CalendarOccurrenceReference(
            provider: .eventKit, calendarID: "cal", eventID: "evt", seriesID: "series",
            originalStartTime: startA)
        let occurrenceB = CalendarOccurrenceReference(
            provider: .eventKit, calendarID: "cal", eventID: "evt", seriesID: "series",
            originalStartTime: startA.addingTimeInterval(86_400))
        let loadedA = record(7, "Weekly sync", folder: 1, event: "evt", occurrence: occurrenceA)
        let loadedB = record(7, "Weekly sync", folder: 1, event: "evt", occurrence: occurrenceB)
        let seriesA = FoldersSeriesLogic.effective(folderBrowserMeetings: [browserRow], loaded: [loadedA])
        let seriesB = FoldersSeriesLogic.effective(folderBrowserMeetings: [browserRow], loaded: [loadedB])
        #expect(seriesA.first?.calendarOccurrence == occurrenceA)
        #expect(seriesB.first?.calendarOccurrence == occurrenceB)
        let meetings = [browserRow]
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let calendar = FoldersFormatting.calendar(
            calendarIdentifier: .gregorian, firstWeekday: 2, timeZoneIdentifier: "UTC")
        func statsInput(_ keys: [FoldersSeriesKey]) -> FoldersStatsKeyInput {
            FoldersStatsKeyInput(
                root: 1, meetings: meetings, folders: [place], peopleByMeeting: [:],
                todayBandEvents: [], calendarMeetingNames: [:],
                folderBrowserMeetings: [browserRow], personFilterID: nil,
                readingRevision: 0, libraryAnnouncements: 0, nowMinute: now,
                timeZoneIdentifier: "UTC", series: keys)
        }
        let inputA = statsInput(FoldersSeriesLogic.keys(seriesA))
        let inputB = statsInput(FoldersSeriesLogic.keys(seriesB))
        #expect(inputA != inputB)
        var builds = 0
        let keyA = box.statsKey(for: inputA) {
            builds += 1
            return FolderPanelLogic.statsKey(
                root: 1, subtree: meetings, folders: [place], peopleByMeeting: [:],
                upcoming: [], seriesMeetings: seriesA, knownAs: [:], personFilterID: nil,
                readingRevision: 0, libraryAnnouncements: 0, day: now, calendar: calendar)
        }
        #expect(builds == 1)
        let keyB = box.statsKey(for: inputB) {
            builds += 1
            return FolderPanelLogic.statsKey(
                root: 1, subtree: meetings, folders: [place], peopleByMeeting: [:],
                upcoming: [], seriesMeetings: seriesB, knownAs: [:], personFilterID: nil,
                readingRevision: 0, libraryAnnouncements: 0, day: now, calendar: calendar)
        }
        #expect(builds == 2, "the changed loaded occurrence kept the old statistics key")
        #expect(keyB != keyA)
        let uncached = FolderPanelLogic.statsKey(
            root: 1, subtree: meetings, folders: [place], peopleByMeeting: [:],
            upcoming: [], seriesMeetings: seriesB, knownAs: [:], personFilterID: nil,
            readingRevision: 0, libraryAnnouncements: 0, day: now, calendar: calendar)
        #expect(keyB == uncached)
    }
}

/// The burst counts rebuilds while six letters are typed with short settles between them, and a
/// busy Mac stretches the settles, so it runs with the speed group on a quiet Mac.
@Suite("List search burst", .serialized)
struct QuietListSearchBurstTests {
    @Test("ListSearch.burst updates the search with counts without rebuilding the browser")
    @MainActor
    func burst() async throws {
        let fixture = try SearchViewFixture()
        defer { fixture.close() }
        try fixture.prepare()
        fixture.hostDashboard()
        try await fixture.settle(900)
        fixture.showList()
        try await fixture.settle(500)
        let field = try #require(fixture.views().compactMap { $0 as? NSTextField }
            .first { $0.isEditable })
        fixture.window.makeFirstResponder(field)
        fixture.draw()
        try await fixture.settle(120)
        let editor = try #require(fixture.window.firstResponder as? NSTextView)
        // Settle the field focus before the measured burst: the first editing change turns
        // SwiftUI's focus state on.
        editor.selectAll(nil)
        editor.insertText("x", replacementRange: editor.selectedRange())
        fixture.draw()
        try await fixture.settle(150)
        editor.selectAll(nil)
        editor.insertText("", replacementRange: editor.selectedRange())
        fixture.draw()
        try await fixture.settle(200)
        fixture.draw()
        try await fixture.settle(150)
        let before = fixture.counters()
        for letter in "agenda" {
            editor.insertText(String(letter), replacementRange: editor.selectedRange())
            fixture.draw()
            try await fixture.settle(20)
        }
        try await fixture.settle(400)
        let delta = fixture.delta(from: before)
        #expect(editor.string == "agenda")
        #expect(delta["foldersSearchProjections"] == 6,
                "six letters projected \(delta["foldersSearchProjections"] ?? 0) times")
        #expect(delta["foldersTreeIndexBuilds", default: 0] == 0,
                "the letters rebuilt the tree index")
        #expect(delta["foldersTreeRowsBuilds", default: 0] == 0,
                "the letters rebuilt the tree rows")
        #expect(delta["foldersContentBuild", default: 0] == 0,
                "the letters rebuilt the page content")
        #expect(delta["foldersPageBodyRuns", default: 0] == 0,
                "the letters ran the page shell body")
        #expect(delta["foldersContextRuns", default: 0] == 0,
                "the letters built the page context")
        #expect(delta["foldersSummariesBuilds", default: 0] == 0,
                "the letters built folder summaries")
        #expect(delta["foldersFilterRuns", default: 0] == 0,
                "the letters filtered the library")
        #expect(delta["foldersWeekEventsBuilds", default: 0] == 0,
                "the letters prepared the week events")
        #expect(delta["foldersWeekDaysBuilds", default: 0] == 0,
                "the letters prepared the week days")
        #expect(delta["meetingsWeekTimelineBodyRuns", default: 0] == 0,
                "the letters described the week strip again")
        #expect(delta["foldersMeetingRowRuns", default: 0] == 0,
                "the letters prepared meeting rows again")
        #expect(delta["foldersPlaceRowRuns", default: 0] == 0,
                "the letters prepared folder rows again")
        #expect(delta["foldersColumnWidthsMeasured", default: 0] == 0,
                "the letters measured the columns again")
        #expect(delta["folderStatsKeyBuild", default: 0] == 0,
                "the letters built the panel statistics key")
        editor.selectAll(nil)
        editor.insertText("", replacementRange: editor.selectedRange())
        fixture.draw()
        try await fixture.settle(200)
        #expect(editor.string == "")
    }
}

// MARK: - 2. HOSTED VIEW FIXTURE

@MainActor
private final class SearchViewFixture {
    let home: URL
    private(set) var controller: TranscriberController!
    private var store: DictationStore!
    private(set) var window: NSWindow!
    private(set) var host: NSHostingView<AnyView>!
    let presentation = makeSidebarPresentation()
    private var previousDefaults: [String: Any]?
    private var originalSidebarWidth: CGFloat?

    var state: AppState { controller.appState }

    init() throws {
        home = FileManager.default.temporaryDirectory
            .appendingPathComponent("list-search-probe-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(
            at: home.appendingPathComponent("Library/Preferences"), withIntermediateDirectories: true)
        let defaults = UserDefaults.standard
        previousDefaults = defaults.volatileDomain(forName: UserDefaults.argumentDomain)
        var values = previousDefaults ?? [:]
        values[TranscriberZoom.preferenceKey] = TranscriberZoomStep.percent150.rawValue
        values[MeetingsFolderBrowserMemory.storageKey] =
            #"{"defaults":{"iconSize":"medium","sort":{"key":"lastMeeting","ascending":false}},"folders":{"all":{"pickedView":"list","sort":{"key":"lastMeeting","ascending":false},"iconSize":"medium"}}}"#
        values[MeetingsFolderBrowserMemory.storageKey + ".responsive"] = true
        defaults.setVolatileDomain(values, forName: UserDefaults.argumentDomain)
    }

    func prepare() throws {
        let support = home.appendingPathComponent("library", isDirectory: true)
        try FileManager.default.createDirectory(at: support, withIntermediateDirectories: true)
        let store = DictationStore(databaseURL: support.appendingPathComponent("transcriber.db"))
        try store.migrateIfNeeded()
        self.store = store
        let place = try store.createFolder(name: "Invented projects")
        let start = Date(timeIntervalSince1970: 1_750_000_000)
        let titles = ["Agenda planning", "Agenda review", "Agenda retro", "Budget sync", "Client update"]
        for (index, title) in titles.enumerated() {
            _ = try store.insertMeeting(
                title: title, calendarEventID: nil,
                startTime: start.addingTimeInterval(Double(index) * 3_600),
                endTime: start.addingTimeInterval(Double(index) * 3_600 + 1_800),
                rawTranscript: "agenda notes \(title)",
                formattedNotes: "## Summary\n\nAgenda notes \(index).",
                micAudioPath: nil, systemAudioPath: nil, savedRecordingPath: nil,
                folderID: index == 4 ? nil : place)
        }
        MainThreadReads.shared.keep(store.resolvedDatabaseURL)
        let configStore = makeTestConfigStore(supportDirectory: support)
        var config = AppConfig()
        config.hasCompletedOnboarding = true
        config.meetingHookEnabled = false
        config.autoExportMarkdownEnabled = false
        config.iCloudSyncEnabled = false
        configStore.save(config)
        controller = TranscriberController(
            runtime: RuntimePaths(repoRoot: support, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store, configStore: configStore, downloadedBackendOptions: { [] })
        controller.calendarReader = CalendarReader(
            availableCalendars: { [] }, upcomingEvents: { _, _, _, _ in [] })
        controller.calendarAccountStore = CalendarAccountStore(defaults: nil, initialAccounts: [])
        controller.calendarWriteConsentStore = CalendarWriteConsentStore(defaults: nil)
        controller.syncAppState()
    }

    func hostDashboard() {
        let dashboard = DashboardRootView(
            appState: state, controller: controller, sidebarPresentation: presentation)
            .environment(\.meetingsTodayNow, Date(timeIntervalSince1970: 1_800_000_000))
        host = NSHostingView(rootView: AnyView(dashboard))
        let size = NSSize(width: 2160, height: 1269)
        window = PinnedScaleWindow(
            contentRect: NSRect(x: -20_000, y: -20_000, width: size.width, height: size.height),
            styleMask: [.titled, .resizable, .fullSizeContentView], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.appearance = NSAppearance(named: .darkAqua)
        window.contentView = host
        host.frame = NSRect(origin: .zero, size: size)
        originalSidebarWidth = TranscriberPanelWidthStore.live.storedWidth(
            panel: TranscriberPanelWidthID.sidebar)
    }

    func showList() {
        controller.showMeetingsHome()
        draw()
    }

    func draw() {
        host.layoutSubtreeIfNeeded()
        window.displayIfNeeded()
        CATransaction.flush()
    }

    func settle(_ milliseconds: Int) async throws {
        try await Task.sleep(for: .milliseconds(milliseconds))
    }

    func views(_ view: NSView? = nil) -> [NSView] {
        let root = view ?? host
        return [root!] + root!.subviews.flatMap { views($0) }
    }

    private static let counterNames = [
        "foldersSearchProjections", "foldersTreeIndexBuilds", "foldersTreeRowsBuilds",
        "foldersContentBuild", "foldersPageBodyRuns", "foldersContextRuns",
        "foldersSummariesBuilds", "foldersFilterRuns", "foldersWeekEventsBuilds",
        "foldersWeekDaysBuilds", "meetingsWeekTimelineBodyRuns", "foldersMeetingRowRuns",
        "foldersPlaceRowRuns", "foldersColumnWidthsMeasured", "folderStatsKeyBuild",
    ]

    func counters() -> [String: Int] {
        Dictionary(uniqueKeysWithValues: Self.counterNames.map {
            ($0, PerformanceCounters.value(PerformanceCounters.Name(rawValue: $0)))
        })
    }

    func delta(from before: [String: Int]) -> [String: Int] {
        let after = counters()
        var result: [String: Int] = [:]
        for name in Self.counterNames {
            result[name] = (after[name] ?? 0) - (before[name] ?? 0)
        }
        return result
    }

    func close() {
        if let originalSidebarWidth {
            TranscriberPanelWidthStore.live.setWidth(
                originalSidebarWidth, panel: TranscriberPanelWidthID.sidebar)
        } else {
            TranscriberPanelWidthStore.live.clear(panel: TranscriberPanelWidthID.sidebar)
        }
        if let window {
            window.contentView = nil
            window.close()
        }
        if let previousDefaults {
            UserDefaults.standard.setVolatileDomain(previousDefaults, forName: UserDefaults.argumentDomain)
        }
        MainThreadReads.shared.stop()
        try? FileManager.default.removeItem(at: home)
    }
}
