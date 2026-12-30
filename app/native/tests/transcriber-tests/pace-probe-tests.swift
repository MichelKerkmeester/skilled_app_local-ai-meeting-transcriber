// ───────────────────────────────────────────────────────────────
// MODULE: Pace Probe Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

// Counts what the five slow interactions rebuild and prepare again on the real dashboard over an
// invented library. Nothing here measures milliseconds. Every counter is exact in a debug build,
// so a repair is pinned by a count of views and preparations. The fixture mirrors the hidden
// release walk: 320 meetings in 40 folders, 240 dictations and 200 chats, at 150 percent.

@Suite("Speed pace", .serialized)
struct QuietPaceTests {
    @Test("the five actions against the counters")
    @MainActor
    func fiveActions() async throws {
        let fixture = try PaceFixture()
        defer { fixture.close() }
        try fixture.prepare()
        fixture.hostDashboard()
        fixture.draw()
        try await fixture.settle(1_500)

        // One letter in the list search.
        fixture.showList()
        try await fixture.settle(500)
        let searchField = try #require(fixture.views().compactMap { $0 as? NSTextField }.first { $0.isEditable })
        fixture.window.makeFirstResponder(searchField)
        try await fixture.settle(100)
        let editor = try #require(fixture.window.firstResponder as? NSTextView)
        editor.selectAll(nil)
        editor.insertText("", replacementRange: editor.selectedRange())
        try await fixture.settle(300)
        let beforeLetter = fixture.counters()
        editor.insertText("a", replacementRange: editor.selectedRange())
        fixture.draw()
        try await fixture.settle(300)
        fixture.report("a letter in the list search", before: beforeLetter)
        editor.selectAll(nil)
        editor.insertText("", replacementRange: editor.selectedRange())
        fixture.window.makeFirstResponder(nil)
        try await fixture.settle(300)

        // Back to the list from a meeting page.
        fixture.showList()
        try await fixture.settle(800)
        fixture.controller.showMeetingDocument(id: fixture.middle)
        fixture.draw()
        try await fixture.settle(800)
        let beforeBack = fixture.counters()
        fixture.controller.stepPage(forward: false)
        fixture.draw()
        try await fixture.settle(350)
        fixture.report("back to the list", before: beforeBack)

        // Open Chat from Meetings.
        fixture.showList()
        try await fixture.settle(800)
        let beforeChat = fixture.counters()
        fixture.controller.showMeetingChatIndex()
        fixture.draw()
        try await fixture.settle(500)
        fixture.report("open Chat", before: beforeChat)

        // One step of dragging the sidebar edge.
        fixture.showList()
        try await fixture.settle(800)
        fixture.sidebarStore.setWidth(240, panel: TranscriberPanelWidthID.sidebar)
        fixture.draw()
        try await fixture.settle(300)
        let beforeDrag = fixture.counters()
        fixture.sidebarStore.setWidth(180, panel: TranscriberPanelWidthID.sidebar)
        fixture.draw()
        try await fixture.settle(250)
        fixture.report("a step of dragging a panel edge", before: beforeDrag)

        // One step of resizing the window.
        fixture.resize(width: 2160)
        fixture.draw()
        try await fixture.settle(300)
        let beforeResize = fixture.counters()
        fixture.resize(width: 2000)
        fixture.draw()
        try await fixture.settle(250)
        fixture.report("a step of resizing the window", before: beforeResize)
    }

    @Test("a letter in the list search reuses the prepared library")
    @MainActor
    func listSearchReusesTheLibrary() async throws {
        let fixture = try PaceFixture()
        defer { fixture.close() }
        try fixture.prepare()
        fixture.hostDashboard()
        fixture.draw()
        try await fixture.settle(1_500)
        fixture.showList()
        try await fixture.settle(800)
        let field = try #require(fixture.views().compactMap { $0 as? NSTextField }.first { $0.isEditable })
        fixture.window.makeFirstResponder(field)
        try await fixture.settle(100)
        let editor = try #require(fixture.window.firstResponder as? NSTextView)
        editor.selectAll(nil)
        editor.insertText("", replacementRange: editor.selectedRange())
        try await fixture.settle(300)

        let before = fixture.counters()
        editor.insertText("g", replacementRange: editor.selectedRange())
        fixture.draw()
        try await fixture.settle(350)
        let delta = fixture.delta(from: before)
        fixture.report("a letter in the list search", before: before)
        #expect(delta["foldersContentBuild", default: 0] == 0,
                "the letter rebuilt the page content")
        #expect(delta["foldersTreeRowsBuilds", default: 0] == 0,
                "the letter rebuilt the tree rows")
        #expect(delta["foldersTreeIndexBuilds", default: 0] == 0,
                "the letter rebuilt the tree index")
        #expect(delta["foldersSearchProjections", default: 0] == 1,
                "the letter did not project the query once")
        #expect(delta["foldersWeekEventsBuilds", default: 0] == 0,
                "a letter in the search prepared the week again")
        #expect(delta["foldersWeekDaysBuilds", default: 0] == 0,
                "a letter in the search prepared the day columns again")
        #expect(delta["foldersSummariesBuilds", default: 0] == 0,
                "a letter in the search built the folder summaries again")
        #expect(delta["foldersFilterRuns", default: 0] == 0,
                "a letter in the search filtered the library again")
        #expect(delta["foldersColumnWidthsMeasured", default: 0] == 0,
                "a letter in the search measured the columns again")
        #expect(delta["foldersMeetingRowRuns", default: 0] == 0,
                "a letter in the search prepared meeting rows again")
        #expect(delta["foldersPlaceRowRuns", default: 0] == 0,
                "a letter in the search prepared folder rows again")
        #expect(delta["meetingsWeekTimelineBodyRuns", default: 0] == 0,
                "a letter in the search described the week strip again")
        #expect(delta["folderStatsKeyBuild", default: 0] == 0,
                "a letter in the search built the panel stats key again")
    }


    @Test("back to the list reuses the prepared rows and week")
    @MainActor
    func backToListReusesPreparedRows() async throws {
        let fixture = try PaceFixture()
        defer { fixture.close() }
        try fixture.prepare()
        fixture.hostDashboard()
        fixture.draw()
        try await fixture.settle(1_500)
        fixture.showList()
        try await fixture.settle(800)
        fixture.controller.showMeetingDocument(id: fixture.middle)
        fixture.draw()
        try await fixture.settle(800)

        let before = fixture.counters()
        fixture.controller.stepPage(forward: false)
        fixture.draw()
        try await fixture.settle(400)
        let delta = fixture.delta(from: before)
        fixture.report("back to the list", before: before)
        #expect(delta["foldersContentBuild", default: 0] == 0,
                "back to the list rebuilt the page content")
        #expect(delta["foldersWeekEventsBuilds", default: 0] == 0,
                "back to the list prepared the week events again")
        #expect(delta["foldersWeekDaysBuilds", default: 0] == 0,
                "back to the list prepared the day columns again")
        #expect(delta["foldersColumnWidthsMeasured", default: 0] == 0,
                "back to the list measured the columns again")
        #expect(delta["foldersMeetingRowRuns", default: 0] == 0,
                "back to the list prepared meeting rows again")
        #expect(delta["foldersPlaceRowRuns", default: 0] == 0,
                "back to the list prepared folder rows again")
        #expect(delta["chatBodyRuns", default: 0] == 0,
                "back to the list ran the hidden folded composer body")
    }

    @Test("a minute that passes rebuilds no rows, a day that passes does")
    @MainActor
    func passingMinuteKeepsRows() async throws {
        let fixture = try PaceFixture()
        defer { fixture.close() }
        try fixture.prepare()
        fixture.hostDashboard()
        fixture.draw()
        try await fixture.settle(1_500)
        fixture.showList()
        try await fixture.settle(800)
        let start = fixture.clock

        let beforeMinute = fixture.counters()
        fixture.setClock(start.addingTimeInterval(60))
        fixture.draw()
        try await fixture.settle(400)
        let minute = fixture.delta(from: beforeMinute)
        fixture.report("a minute passes", before: beforeMinute)
        for name in ["foldersContentBuild", "foldersMeetingRowRuns", "foldersPlaceRowRuns",
                     "foldersSummariesBuilds", "foldersWeekEventsBuilds", "foldersTreeIndexBuilds"] {
            #expect(minute[name, default: 0] == 0, "a passing minute ran \(name) \(minute[name, default: 0]) times")
        }

        let beforeDay = fixture.counters()
        fixture.setClock(start.addingTimeInterval(86_400))
        fixture.draw()
        try await fixture.settle(400)
        let day = fixture.delta(from: beforeDay)
        fixture.report("a day passes", before: beforeDay)
        #expect(day["foldersContentBuild", default: 0] >= 1, "a passing day kept the page content")
        #expect(day["foldersMeetingRowRuns", default: 0] > 0, "a passing day kept the row words")
    }

    @Test("open Chat builds the history once and keeps the hidden composer still")
    @MainActor
    func openChatBuildsOnce() async throws {
        let fixture = try PaceFixture()
        defer { fixture.close() }
        try fixture.prepare()
        fixture.hostDashboard()
        fixture.draw()
        try await fixture.settle(1_800)
        fixture.showList()
        try await fixture.settle(800)

        let before = fixture.counters()
        fixture.controller.showMeetingChatIndex()
        fixture.draw()
        try await fixture.settle(500)
        let delta = fixture.delta(from: before)
        fixture.report("open Chat", before: before)
        #expect((delta["chatPageBodyRuns"] ?? 0) <= 1,
                "open Chat described the page more than once")
        #expect((delta["chatHistorySectionsBuilds"] ?? 0) <= 1,
                "open Chat grouped the chat history more than once")
        #expect(delta["chatFoldedBodyRuns", default: 0] == 0,
                "open Chat ran the hidden folded composer body")
        #expect((delta["chatPageConversationBodyRuns"] ?? 0) <= 1,
                "open Chat described the conversation column more than once")
    }

    @Test("a prepared week is the plain value both the strip and the Calendar can draw")
    func preparedWeekIsPlain() {
        let calendar = Calendar(identifier: .gregorian)
        let weekStart = calendar.date(from: DateComponents(year: 2026, month: 12, day: 7))!
        let start = calendar.date(from: DateComponents(year: 2026, month: 12, day: 8, hour: 10))!
        let card = TodayCard(id: .meeting(1), kind: .recorded(.completed), title: "Invented card",
                             start: start, end: start.addingTimeInterval(1_800))
        let prepared = MeetingsWeekLogic.prepareWeek(
            events: [card], weekStart: weekStart, calendar: calendar,
            locale: Locale(identifier: "en_US_POSIX"))
        #expect(prepared.weekStart == weekStart)
        #expect(prepared.weekTitle == MeetingsWeekLogic.weekTitle(of: weekStart, calendar: calendar))
        #expect(prepared.rangeTitle == MeetingsWeekLogic.rangeTitle(of: weekStart, calendar: calendar))
        #expect(prepared.shortRangeTitle
            == MeetingsWeekLogic.rangeTitle(of: weekStart, calendar: calendar, short: true))
        #expect(prepared.days.map(\.date) == MeetingsWeekLogic.days(of: weekStart, calendar: calendar))
        let tuesday = prepared.days[1]
        #expect(tuesday.number == 8)
        #expect(tuesday.shown.map(\.id) == [.meeting(1)])
        #expect(tuesday.overflow == 0)
        #expect(!tuesday.weekdayShort.isEmpty)
        #expect(!tuesday.accessibilityLabel.isEmpty)
    }

    @Test("dragging a panel edge reuses the prepared rows and week")
    @MainActor
    func panelDragReusesPreparedRows() async throws {
        let fixture = try PaceFixture()
        defer { fixture.close() }
        try fixture.prepare()
        fixture.hostDashboard()
        fixture.draw()
        try await fixture.settle(1_500)
        fixture.showList()
        try await fixture.settle(800)
        fixture.sidebarStore.setWidth(240, panel: TranscriberPanelWidthID.sidebar)
        fixture.draw()
        try await fixture.settle(300)

        let before = fixture.counters()
        fixture.sidebarStore.setWidth(180, panel: TranscriberPanelWidthID.sidebar)
        fixture.draw()
        try await fixture.settle(300)
        let delta = fixture.delta(from: before)
        fixture.report("a step of dragging a panel edge", before: before)
        #expect(delta["foldersMeetingRowRuns", default: 0] == 0,
                "a panel drag prepared meeting rows again")
        #expect(delta["foldersPlaceRowRuns", default: 0] == 0,
                "a panel drag prepared folder rows again")
        #expect(delta["foldersWeekEventsBuilds", default: 0] == 0,
                "a panel drag prepared the week events again")
        #expect(delta["foldersWeekDaysBuilds", default: 0] == 0,
                "a panel drag prepared the day columns again")
        #expect(delta["foldersColumnWidthsMeasured", default: 0] == 0,
                "a panel drag measured the columns again")
    }

    @Test("a width step reuses the prepared rows and week")
    @MainActor
    func widthStepReusesPreparedRows() async throws {
        let fixture = try PaceFixture()
        defer { fixture.close() }
        try fixture.prepare()
        fixture.hostDashboard()
        fixture.draw()
        try await fixture.settle(1_500)
        fixture.showList()
        try await fixture.settle(800)
        fixture.resize(width: 2160)
        fixture.draw()
        try await fixture.settle(300)

        let before = fixture.counters()
        fixture.resize(width: 2000)
        fixture.draw()
        try await fixture.settle(300)
        let delta = fixture.delta(from: before)
        fixture.report("a step of resizing the window", before: before)
        #expect(delta["foldersMeetingRowRuns", default: 0] == 0,
                "a width step prepared meeting rows again")
        #expect(delta["foldersPlaceRowRuns", default: 0] == 0,
                "a width step prepared folder rows again")
        #expect(delta["foldersWeekEventsBuilds", default: 0] == 0,
                "a width step prepared the week events again")
        #expect(delta["foldersWeekDaysBuilds", default: 0] == 0,
                "a width step prepared the day columns again")
        #expect(delta["foldersColumnWidthsMeasured", default: 0] == 0,
                "a width step measured the columns again")
    }
}

// MARK: - Counters reported

private enum PaceCounter: String, CaseIterable {
    case dashboardBodyRuns
    case sidebarBodyRuns
    case meetingsViewBodyRuns
    case foldersPageBodyRuns
    case foldersContextRuns
    case foldersContentBuild
    case folderStatsKeyBuild
    case foldersColumnWidthsMeasured
    case foldersFilterRuns
    case foldersSummariesBuilds
    case foldersTreeRowsBuilds
    case foldersTreeIndexBuilds
    case foldersSearchProjections
    case foldersWeekEventsBuilds
    case foldersWeekDaysBuilds
    case foldersMeetingRowRuns
    case foldersPlaceRowRuns
    case folderTreeRowBodyRuns
    case meetingsWeekTimelineBodyRuns
    case meetingsWeekHeaderRuns
    case meetingsWeekDayColumnBodyRuns
    case meetingsWeekBlockBodyRuns
    case chatPageBodyRuns
    case chatHistorySidebarBodyRuns
    case chatHistorySectionsBuilds
    case chatBodyRuns
    case chatFoldedBodyRuns
    case chatPageConversationBodyRuns

    var name: PerformanceCounters.Name {
        PerformanceCounters.Name(rawValue: rawValue)
    }
}

// MARK: - The fixture

@MainActor
private final class PaceFixture {
    let home: URL
    private(set) var controller: TranscriberController!
    private var store: DictationStore!
    private(set) var window: NSWindow!
    private(set) var host: NSHostingView<AnyView>!
    let presentation = makeSidebarPresentation()
    var sidebarStore: TranscriberPanelWidthStore { .live }
    var state: AppState { controller.appState }
    private var meetings: [Int64] = []
    var middle: Int64 = 0
    private var previousDefaults: [String: Any]?
    private var originalSidebarWidth: CGFloat?

    init() throws {
        home = FileManager.default.temporaryDirectory
            .appendingPathComponent("pace-probe-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(
            at: home.appendingPathComponent("Library/Preferences"), withIntermediateDirectories: true)
        let defaults = UserDefaults.standard
        previousDefaults = defaults.volatileDomain(forName: UserDefaults.argumentDomain)
        var values = previousDefaults ?? [:]
        values[TranscriberZoom.preferenceKey] = TranscriberZoomStep.percent150.rawValue
        values[MeetingsFolderBrowserMemory.storageKey] =
            #"{"defaults":{"iconSize":"medium","sort":{"key":"lastMeeting","ascending":false}},"folders":{"all":{"pickedView":"list","sort":{"key":"lastMeeting","ascending":false},"iconSize":"medium"}}}"#
        values[MeetingsFolderBrowserMemory.storageKey + ".responsive"] = true
        values[ChatPageLayoutPlan.startHistoryOpenKey] = true
        defaults.setVolatileDomain(values, forName: UserDefaults.argumentDomain)
    }

    func prepare() throws {
        let support = home.appendingPathComponent("library", isDirectory: true)
        try FileManager.default.createDirectory(at: support, withIntermediateDirectories: true)
        let store = DictationStore(databaseURL: support.appendingPathComponent("transcriber.db"))
        try store.migrateIfNeeded()
        self.store = store
        var folders: [Int64] = []
        var subfolders: [Int64] = []
        for index in 0..<8 {
            folders.append(try store.createFolder(name: "Invented folder \(index + 1)"))
        }
        for index in 0..<32 {
            subfolders.append(try store.createFolder(
                name: "Invented subfolder \(index + 1)", parentID: folders[index % folders.count]))
        }
        let places = folders + subfolders
        let start = Date(timeIntervalSince1970: 1_750_000_000)
        let people = ["Ada Example", "Bram Sample", "Cleo Invented", "Dani Placeholder", "Eli Fixture"]
        for index in 0..<320 {
            let characters = index == 0 ? 140_000 : 1_000 + index * 40
            let when = start.addingTimeInterval(-Double(index) * 5_400)
            let folderID: Int64? = index % 5 == 0 ? nil : places[index % places.count]
            let id = try store.insertMeeting(
                title: "Invented meeting \(index)", calendarEventID: nil,
                startTime: when, endTime: when.addingTimeInterval(1_800),
                rawTranscript: Self.transcript(characters: characters),
                formattedNotes: index == 319 ? ""
                    : "## Summary\n\nInvented notes \(index).\n\n- [ ] An invented task\n- A second line",
                micAudioPath: nil, systemAudioPath: nil, savedRecordingPath: nil, folderID: folderID)
            meetings.append(id)
            if index % 2 == 0 {
                try store.attachMeetingParticipant(
                    meetingID: id,
                    participant: MeetingParticipantDraft(
                        participantIdentifier: "manual:\(index % people.count)",
                        displayName: people[index % people.count]))
            }
        }
        middle = meetings[160]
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
        controller.calendarReader = CalendarReader(availableCalendars: { [] }, upcomingEvents: { _, _, _, _ in [] })
        controller.calendarAccountStore = CalendarAccountStore(defaults: nil, initialAccounts: [])
        controller.calendarWriteConsentStore = CalendarWriteConsentStore(defaults: nil)

        let chats = MeetingChatStore(databaseURL: store.resolvedDatabaseURL)
        for index in 0..<200 {
            _ = try chats.createSession(
                scope: .init(selection: .meetings([meetings[index % meetings.count]])),
                title: "Invented chat \(index + 1)")
        }
    }

    /// The clock the page reads. It stands still, so no test falls on a passing minute, and a
    /// test moves it on purpose.
    private(set) var clock = TodayOverviewMemory.minuteStart(Date())

    private func dashboard() -> AnyView {
        AnyView(DashboardRootView(appState: state, controller: controller, sidebarPresentation: presentation)
            .environment(\.meetingsTodayNow, clock))
    }

    func setClock(_ moment: Date) {
        clock = moment
        host.rootView = dashboard()
    }

    func hostDashboard() {
        host = NSHostingView(rootView: dashboard())
        let size = NSSize(width: 2160, height: 1269)
        window = PinnedScaleWindow(
            contentRect: NSRect(x: -20_000, y: -20_000, width: size.width, height: size.height),
            styleMask: [.titled, .resizable, .fullSizeContentView], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.appearance = NSAppearance(named: .darkAqua)
        window.contentView = host
        host.frame = NSRect(origin: .zero, size: size)
        originalSidebarWidth = sidebarStore.storedWidth(panel: TranscriberPanelWidthID.sidebar)
    }

    func showList() {
        controller.showMeetingsHome()
        draw()
    }

    func resize(width: CGFloat) {
        let size = NSSize(width: width, height: 1269)
        window.setFrame(
            NSRect(x: -20_000, y: -20_000, width: width, height: size.height), display: false)
        host.frame = NSRect(origin: .zero, size: window.contentRect(forFrameRect: window.frame).size)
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

    func counters() -> [PaceCounter: Int] {
        Dictionary(uniqueKeysWithValues: PaceCounter.allCases.map {
            ($0, PerformanceCounters.value($0.name))
        })
    }

    func delta(from before: [PaceCounter: Int]) -> [String: Int] {
        let after = counters()
        var result: [String: Int] = [:]
        for counter in PaceCounter.allCases {
            result[counter.rawValue] = (after[counter] ?? 0) - (before[counter] ?? 0)
        }
        return result
    }

    func report(_ action: String, before: [PaceCounter: Int]) {
        let values = delta(from: before)
        let parts = PaceCounter.allCases.compactMap { counter -> String? in
            let value = values[counter.rawValue] ?? 0
            return value != 0 ? "\(counter.rawValue)=\(value)" : nil
        }
        print("PACE \(action): \(parts.joined(separator: " "))")
    }

    func close() {
        if let originalSidebarWidth {
            sidebarStore.setWidth(originalSidebarWidth, panel: TranscriberPanelWidthID.sidebar)
        } else {
            sidebarStore.clear(panel: TranscriberPanelWidthID.sidebar)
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

    private static func transcript(characters: Int) -> String {
        var text = ""
        var line = 0
        while text.count < characters {
            let speaker = line % 2 == 0 ? "You" : "Others"
            text += String(format: "[%02d:%02d:%02d] ", line / 360, line / 6 % 60, line * 10 % 60)
                + "\(speaker): an invented sentence about the agenda and the plan, number \(line).\n"
            line += 1
        }
        return text
    }
}
