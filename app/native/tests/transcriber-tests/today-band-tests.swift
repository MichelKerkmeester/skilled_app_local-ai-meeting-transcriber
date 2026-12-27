// ───────────────────────────────────────────────────────────────
// MODULE: Today Band Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import EventKit
import Foundation
import HeadlessPresentationTestSupport
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

/// Stands in for macOS: the access it grants and the events it hands out only with that access.
private final class CalendarStub: @unchecked Sendable {
    private let lock = NSLock()
    private var stored: EKAuthorizationStatus
    private var asked = 0
    let events: [UnifiedCalendarEvent]

    init(_ status: EKAuthorizationStatus, events: [UnifiedCalendarEvent]) {
        stored = status
        self.events = events
    }

    var status: EKAuthorizationStatus { lock.withLock { stored } }
    var requests: Int { lock.withLock { asked } }

    var reader: CalendarReader {
        CalendarReader(
            availableCalendars: { [] },
            upcomingEvents: { _, _, _, _ in self.status == .fullAccess ? self.events : [] },
            accessStatus: { self.status },
            requestAccess: {
                self.lock.withLock {
                    self.asked += 1
                    self.stored = .fullAccess
                }
                return true
            })
    }
}

@Suite("Calendar access in the Today band")
@MainActor
struct TodayBandCalendarTests {
    /// Noon, so an hour either side stays on the same day.
    private let now = Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: Date())!

    private func event(_ id: String, days: Int = 0, hour: Int = 13) -> UnifiedCalendarEvent {
        let day = Calendar.current.date(byAdding: .day, value: days, to: now)!
        let start = Calendar.current.date(bySettingHour: hour, minute: 0, second: 0, of: day)!
        return UnifiedCalendarEvent(id: id, title: id, startDate: start, endDate: start.addingTimeInterval(1_800),
                                    isAllDay: false, source: .eventKit,
                                    meetingURL: URL(string: "https://meet.example.com/\(id)"))
    }

    private func makeController(_ stub: CalendarStub, accounts: [CalendarAccount] = []) -> TranscriberController {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("today-band-\(UUID().uuidString)", isDirectory: true)
        try? FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let store = DictationStore(databaseURL: root.appendingPathComponent("test.db"))
        try? store.migrateIfNeeded()
        let controller = TranscriberController(
            runtime: RuntimePaths(repoRoot: root, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store,
            configStore: makeTestConfigStore())
        controller.updateConfig { $0.onboardingUseCase = OnboardingUseCase.meetings.rawValue }
        controller.calendarReader = stub.reader
        controller.calendarAccountStore = CalendarAccountStore(defaults: nil, initialAccounts: accounts)
        return controller
    }

    private func overview(_ controller: TranscriberController) -> TodayOverview {
        TodayOverviewLogic.overview(meetings: [], upcoming: controller.appState.todayBandEvents, now: now, calendar: .current)
    }

    @Test("Without access the row names what is missing and offers the one way to mend it", arguments: [
        (EKAuthorizationStatus.notDetermined, MeetingsCopy.TodayOverview.calendarAccessNotGiven,
         MeetingsCopy.TodayOverview.allowAccess),
        (.denied, MeetingsCopy.TodayOverview.calendarAccessOff, MeetingsCopy.TodayOverview.openSystemSettings),
        (.restricted, MeetingsCopy.TodayOverview.calendarAccessOff, MeetingsCopy.TodayOverview.openSystemSettings),
        (.writeOnly, MeetingsCopy.TodayOverview.calendarAccessAddOnly, MeetingsCopy.TodayOverview.openSystemSettings),
    ])
    func noAccess(status: EKAuthorizationStatus, message: String, action: String) async {
        let controller = makeController(CalendarStub(status, events: [event("sync")]))
        await controller.refreshUpcomingCalendarEvents()
        #expect(controller.appState.calendarAccessNotice == CalendarAccessNotice(message: message, action: action))
        #expect(overview(controller).statusLine(calendar: controller.appState.calendarAccess)
            == MeetingsCopy.TodayOverview.nothingRecordedToday)
        #expect(overview(controller).closingLine(calendar: controller.appState.calendarAccess) == nil)
    }

    @Test("Nothing is claimed before the calendar was read")
    func beforeTheFirstRead() {
        let controller = makeController(CalendarStub(.denied, events: []))
        #expect(controller.appState.calendarAccessNotice == nil)
        #expect(overview(controller).closingLine(calendar: controller.appState.calendarAccess) == nil)
    }

    @Test("A closed row stays closed, also after a restart, and a dictation-only setup never sees it")
    func closedRow() async throws {
        let controller = makeController(CalendarStub(.denied, events: []))
        await controller.refreshUpcomingCalendarEvents()
        #expect(controller.appState.calendarAccessNotice != nil)
        controller.updateConfig { $0.showCalendarAccessRow = false }
        #expect(controller.appState.calendarAccessNotice == nil)
        let saved = try JSONEncoder().encode(controller.config)
        #expect(try JSONDecoder().decode(AppConfig.self, from: saved).showCalendarAccessRow == false)
        #expect(try JSONDecoder().decode(AppConfig.self, from: Data("{}".utf8)).showCalendarAccessRow)

        controller.updateConfig {
            $0.showCalendarAccessRow = true
            $0.onboardingUseCase = OnboardingUseCase.dictation.rawValue
        }
        #expect(controller.appState.calendarAccessNotice == nil)
    }

    @Test("The button asks while macOS still asks, and the events appear without a restart")
    func grant() async {
        let stub = CalendarStub(.notDetermined, events: [event("sync", days: 1)])
        let controller = makeController(stub)
        var opened = 0
        controller.openCalendarPrivacy = { opened += 1 }
        await controller.refreshUpcomingCalendarEvents()
        #expect(overview(controller).cards.isEmpty)

        await controller.grantCalendarAccess()

        #expect(stub.requests == 1)
        #expect(opened == 0)
        #expect(controller.appState.calendarAccessNotice == nil)
        #expect(controller.appState.todayBandEvents.map(\.id) == ["sync"])
    }

    @Test("The button opens System Settings when macOS no longer asks",
          arguments: [EKAuthorizationStatus.denied, .restricted, .writeOnly])
    func openSettings(status: EKAuthorizationStatus) async {
        let stub = CalendarStub(status, events: [])
        let controller = makeController(stub)
        var opened = 0
        controller.openCalendarPrivacy = { opened += 1 }

        await controller.grantCalendarAccess()

        #expect(opened == 1)
        #expect(stub.requests == 0)
    }

    @Test("A connected account that answers needs no access from macOS, and one that fails does not count")
    func connectedAccount() async {
        let account = CalendarAccount(id: "google:a@example.com", email: "a@example.com", provider: .google)
        let controller = makeController(CalendarStub(.denied, events: []), accounts: [account])
        let meeting = event("remote", days: 1)
        controller.calendarAccountFetcher = { _, _, _ in CalendarAccountFetchResult(events: [meeting]) }
        await controller.refreshUpcomingCalendarEvents()
        #expect(controller.appState.calendarAccessNotice == nil)
        #expect(controller.appState.todayBandEvents.map(\.id) == ["remote"])
        controller.calendarAccountFetcher = { _, _, _ in throw URLError(.userAuthenticationRequired) }
        await controller.refreshUpcomingCalendarEvents()
        #expect(controller.appState.calendarAccessNotice?.message == MeetingsCopy.TodayOverview.calendarAccessOff)
    }

    @Test("With nothing left today the band names the next meeting of the coming days, outside the reminder window")
    func nextOfTheComingDays() async {
        let stub = CalendarStub(.fullAccess, events: [event("far", days: 2), event("early", days: 1, hour: 9)])
        let controller = makeController(stub)
        await controller.refreshUpcomingCalendarEvents()
        #expect(controller.appState.upcomingCalendarEvents.isEmpty)
        #expect(overview(controller).isEmpty)
        #expect(overview(controller).closingLine(calendar: controller.appState.calendarAccess)?
            .hasPrefix(MeetingsCopy.TodayOverview.nextPrefix + "early, " + MeetingsCopy.TodayOverview.tomorrowWord + " ")
            == true)

        controller.appState.hiddenCalendarEventIDs = ["early"]
        #expect(overview(controller).nextLine?
            .hasPrefix(MeetingsCopy.TodayOverview.nextPrefix + "far, ") == true)
        controller.appState.hiddenCalendarEventIDs = ["early", "far"]
        #expect(overview(controller).nextLine == nil)
    }

    @Test("A finished day without another meeting says so, and only with a readable calendar")
    func closingWords() {
        let done = ListFixture.meeting(1, "Standup", start: ListFixture.date(hour: 9))
        let day = TodayOverviewLogic.overview(meetings: [done], upcoming: [], now: ListFixture.now, calendar: ListFixture.calendar)
        #expect(day.closingLine(calendar: CalendarAccessSnapshot(status: .fullAccess, accountReadable: false))
            == MeetingsCopy.TodayOverview.noMoreMeetingsToday)
        #expect(day.closingLine(calendar: CalendarAccessSnapshot(status: .denied, accountReadable: true))
            == MeetingsCopy.TodayOverview.noMoreMeetingsToday)
        #expect(day.closingLine(calendar: CalendarAccessSnapshot(status: .denied, accountReadable: false)) == nil)
        #expect(day.closingLine(calendar: nil) == nil)
    }
}

// MARK: - THE BAND ON THE PAGE
/// The Meetings page beside the sidebar, read off what it draws. The page treats a fixed noon as
/// now, so invented meetings fall on today at any hour of the run.
@MainActor
final class TodayBandPage {
    static let wide = CGSize(width: 1028, height: 762)
    static let narrow = CGSize(width: 663, height: 722)
    /// The page of a 1225 by 800 window at 150 percent.
    static let zoomed = CGSize(width: 930, height: 742)
    /// The page of a 1410 by 690 window at 150 percent.
    static let zoomedWide = CGSize(width: 1115, height: 632)

    let controller: TranscriberController
    let probe: RenderedViewProbe<AnyView>
    private let root: URL
    private let store: DictationStore
    let now = Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: Date())!
    private(set) var ids: [String: Int64] = [:]

    struct Seed {
        var title: String
        var minutesAgo: Double
        var status: MeetingStatus = .completed
    }

    init(_ meetings: [Seed], events: [String] = [], eventsHaveCalls: Bool = true, size: CGSize = TodayBandPage.wide,
         location: MeetingsFolderLocation = .all, view: FolderBrowserViewMode? = .desk, search: String? = nil,
         prepare: (TranscriberController) -> Void = { _ in }) throws {
        let now = self.now
        root = FileManager.default.temporaryDirectory
            .appendingPathComponent("today-band-page-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        store = DictationStore(databaseURL: root.appendingPathComponent("test.db"))
        try store.migrateIfNeeded()
        controller = TranscriberController(
            runtime: RuntimePaths(repoRoot: root, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store,
            configStore: makeTestConfigStore())
        controller.updateConfig {
            // Without a finished setup a click on a card opens the setup window, which outlives the
            // page and takes the keyboard from the windows of later tests.
            $0.hasCompletedOnboarding = true
            $0.onboardingUseCase = OnboardingUseCase.meetings.rawValue
            $0.calendarMeetingLinksOnly = eventsHaveCalls
        }
        for seed in meetings {
            let start = now.addingTimeInterval(-seed.minutesAgo * 60)
            let id = try store.insertMeeting(
                title: seed.title, calendarEventID: nil, startTime: start, endTime: start.addingTimeInterval(1_200),
                rawTranscript: "", formattedNotes: "", micAudioPath: nil, systemAudioPath: nil)
            if seed.status != .completed { try store.updateMeetingStatus(id: id, status: seed.status) }
            ids[seed.title] = id
        }
        controller.appState.upcomingCalendarEvents = events.enumerated().map { index, title in
            let start = now.addingTimeInterval(Double(index + 1) * 4_500)
            return UnifiedCalendarEvent(id: title, title: title, startDate: start, endDate: start.addingTimeInterval(1_200),
                                        isAllDay: false, source: .eventKit,
                                        meetingURL: eventsHaveCalls ? URL(string: "https://meet.example.com/\(index)") : nil)
        }
        controller.appState.isMeetingRecording = meetings.contains { $0.status == .recording }
        prepare(controller)
        controller.syncAppState()
        controller.openFolderBrowser(location)
        probe = RenderedViewProbe(AnyView(
            MeetingsView(appState: controller.appState, controller: controller)
                .environment(\.meetingsTodayNow, now)
                .environment(\.transcriberPresetSearch, search)
                // A test that names no view takes the folder view its width suits, which the band is read over.
                .environment(\.meetingsFolderBrowserRender, MeetingsFolderBrowserRenderState(
                    view: view ?? (MeetingsPaneWidths.resolve(pane: size.width / TranscriberTheme.zoom.factor).isNarrow
                        ? .desk : .desk)))
        ), width: size.width, height: size.height)
    }

    /// The root with more folders than one row of the narrow page holds beside the search.
    static func manyFolders(size: CGSize) throws -> TodayBandPage {
        try TodayBandPage([Seed(title: "Done", minutesAgo: 60)], events: ["Review"], size: size, location: .library, view: .desk) {
            for index in 1...8 { _ = $0.createFolder(name: "Folder \(index)") }
        }
    }

    /// How far under the top of the page the first meeting row of the list starts, on the day of
    /// the pictures: a finished, a processing and a live meeting with more coming up.
    static func firstRowTop(size: CGSize) async throws -> CGFloat {
        let page = try TodayBandPage([Seed(title: "Done", minutesAgo: 180), Seed(title: "Working", minutesAgo: 90, status: .processing),
                                      Seed(title: "Live", minutesAgo: 20, status: .recording)],
                                     events: ["Review", "Planning", "Handover"], size: size)
        defer { page.close() }
        page.record("Live")
        #expect(await page.reaches { page.card("Review") != nil && page.row("Live") != nil })
        await page.settle()
        // Screen coordinates grow upwards, so the top of the row is its greatest y.
        return page.probe.window.frame.maxY - frame(try #require(page.row("Live"))).maxY
    }

    var foldButton: RenderedAccessibilityNode? { button(TodayFinishedGroupLogic.foldTitle(isFolded: false)) }

    /// The person's way from the Meetings page to the places: the All folders button beside the search.
    @discardableResult
    func openFolders() async -> Bool {
        guard await reaches({ nodes.contains { $0.role == "AXButton" && ($0.label ?? "").contains("All folders") } })
        else { return false }
        return nodes.first { $0.role == "AXButton" && ($0.label ?? "").contains("All folders") }?.press() ?? false
    }

    func close() {
        probe.close()
        try? FileManager.default.removeItem(at: root)
    }

    var host: NSView { probe.window.contentView! }

    func settle(_ rounds: Int = 10) async {
        for _ in 0..<rounds {
            host.layoutSubtreeIfNeeded()
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(20))
        }
    }

    /// Waits for the page to draw it. The deadline is generous, so a busy machine only waits longer.
    func reaches(_ condition: () -> Bool) async -> Bool {
        for _ in 0..<150 {
            if condition() { return true }
            await settle(2)
        }
        return condition()
    }

    var nodes: [RenderedAccessibilityNode] { RenderedAccessibilityNode.all(host) }
    var labels: [String] { nodes.flatMap(\.text) }

    static func frame(_ node: RenderedAccessibilityNode) -> CGRect {
        let selector = NSSelectorFromString("accessibilityFrame")
        guard node.node.responds(to: selector) else { return .null }
        let read = unsafeBitCast(node.node.method(for: selector), to: (@convention(c) (AnyObject, Selector) -> CGRect).self)
        return read(node.node, selector)
    }

    var band: RenderedAccessibilityNode? {
        nodes.first { $0.label == MeetingsCopy.Shared.today && !$0.children.isEmpty }
    }
    var bandNodes: [RenderedAccessibilityNode] { band.map { RenderedAccessibilityNode.all($0.node) } ?? [] }
    var bandLabels: [String] { bandNodes.flatMap(\.text) }
    var bandHeight: CGFloat { band.map { Self.frame($0).height } ?? 0 }
    /// What the page keeps under the band.
    var roomBelow: CGFloat {
        guard let band else { return 0 }
        return Self.frame(band).minY - probe.window.frame.minY
    }

    func card(_ title: String) -> RenderedAccessibilityNode? {
        bandNodes.first { $0.label?.hasPrefix("\(title), ") == true }
    }

    func isSelected(_ title: String) -> Bool {
        guard let node = card(title)?.node else { return false }
        return (node.value(forKey: "accessibilitySelected") as? Bool) ?? false
    }

    /// Everything drawn right of the page, by name. The page clips what a wider child pushes out.
    var outside: [String] {
        let edge = probe.window.frame.maxX + 1
        return nodes.filter { !($0.label ?? "").isEmpty && Self.frame($0).maxX > edge && Self.frame($0).width > 0 }.compactMap(\.label)
    }

    /// A meeting row of the list below the band. The row is one control that hints "Open meeting":
    /// its title stands on one of its children when the row draws faces, and in its own label
    /// when it combines its texts.
    func row(_ title: String) -> RenderedAccessibilityNode? {
        let matches = { (node: RenderedAccessibilityNode) -> Bool in
            node.label == title || node.label?.hasPrefix("\(title), ") == true
        }
        return nodes.first { $0.help == "Open meeting" && RenderedAccessibilityNode.all($0.node).contains(where: matches) }
            ?? nodes.first(where: matches)
    }

    func isMarked(_ title: String) -> Bool {
        // The marked row is the selected control whose own texts name the meeting.
        nodes.contains { node in
            (node.node.value(forKey: "accessibilitySelected") as? Bool) == true
                && RenderedAccessibilityNode.all(node.node).contains {
                    $0.label == title || $0.label?.hasPrefix("\(title), ") == true
                }
        }
    }

    /// The named actions a card offers, as VoiceOver lists them.
    func actions(_ title: String) -> [String] {
        guard let node = card(title)?.node, node.responds(to: NSSelectorFromString("accessibilityCustomActions")) else { return [] }
        return (node.value(forKey: "accessibilityCustomActions") as? [NSAccessibilityCustomAction])?.map(\.name) ?? []
    }

    /// Lets one meeting record, as the controller publishes it.
    func record(_ title: String) {
        controller.appState.activeMeetingCaptureID = ids[title]
        controller.appState.activeMeetingCaptureMode = .call
        controller.appState.isMeetingRecording = true
    }

    func button(_ label: String) -> RenderedAccessibilityNode? {
        bandNodes.first { $0.label == label && $0.role == "AXButton" }
    }

    /// One click in the middle of a card or a finished row, through the window as the mouse sends it.
    func click(_ title: String, at place: (CGRect) -> CGPoint = { CGPoint(x: $0.midX, y: $0.midY) }) async throws {
        TranscriberHeadlessPresentationOrderInTransparent(probe.window)
        await settle(4)
        let point = probe.window.convertPoint(fromScreen: place(Self.frame(try #require(card(title)))))
        for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
            probe.window.sendEvent(try #require(NSEvent.mouseEvent(
                with: type, location: point, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                windowNumber: probe.window.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1)))
        }
        await settle(4)
    }

    /// The capture mode Command-L chose for an event, nil before any choice.
    func chosenMode(_ event: String) -> MeetingCaptureMode? {
        controller.appState.upcomingCalendarEvents.first { $0.id == event }
            .flatMap { controller.appState.eventCaptureModes[MeetingCaptureModeControl.choiceKey(for: $0)] }
    }

    /// Walks up from the list to the event, then runs its actions by key: Command-L, Shift-Command-M,
    /// and the arrows, Return and a listed shortcut with the Actions panel open.
    func checkEventKeys(_ event: String) async throws {
        #expect(await reaches { card(event) != nil })
        for _ in 0..<4 where !isSelected(event) { await key(.moveUp) }
        #expect(isSelected(event))

        #expect(await key(.shortcut(MeetingsBottomEdge.captureModeShortcut)))
        let first = try #require(chosenMode(event))

        #expect(await key(.shortcut(MeetingsBottomEdge.actionsShortcut)))
        #expect(await key(.shortcut(MeetingsBottomEdge.captureModeShortcut)))
        #expect(chosenMode(event) == first.toggled)

        #expect(await key(.shortcut(MeetingsBottomEdge.actionsShortcut)))
        // The join the card runs and its alternatives stand above the capture mode action.
        let alternatives = TodayEventPrimary.alternatives(
            hasMeetingURL: true, joinDefault: controller.config.meetingJoinDefaultAction, isRecordingBusy: false)
        for _ in 0...alternatives.count { #expect(await key(.moveDown)) }
        #expect(await key(.activate))
        #expect(chosenMode(event) == first)
        #expect(isSelected(event))

        #expect(!labels.contains { $0.contains("Target folder") })
        #expect(await key(.shortcut(MeetingsBottomEdge.moveShortcut)))
        #expect(await reaches { labels.contains { $0.contains("Target folder") } })
        #expect(await key(.escape))
    }

    /// Sends a command to the page as its key monitor does.
    @discardableResult
    func key(_ command: TranscriberListCommand) async -> Bool {
        func monitors(_ view: NSView) -> [TranscriberKeyMonitor.MonitorView] {
            ((view as? TranscriberKeyMonitor.MonitorView).map { [$0] } ?? []) + view.subviews.flatMap(monitors)
        }
        let used = monitors(host).contains { $0.configuration?.isActive == true && $0.configuration?.handler(command, .none) == true }
        await settle(4)
        return used
    }
}

@Suite("Today band on the Meetings page", .serialized)
@MainActor
struct TodayBandPageTests {
    typealias Seed = TodayBandPage.Seed
    private let foldTitle = TodayFinishedGroupLogic.foldTitle(isFolded: false)
    private let unfoldTitle = TodayFinishedGroupLogic.foldTitle(isFolded: true)

    @Test("Recorded, processing, live and upcoming meetings stand as cards in every view and at the root",
          arguments: [(MeetingsFolderLocation.all, FolderBrowserViewMode.desk), (.all, .cards), (.library, .desk)])
    func cards(location: MeetingsFolderLocation, view: FolderBrowserViewMode) async throws {
        let page = try TodayBandPage([Seed(title: "Done", minutesAgo: 180), Seed(title: "Working", minutesAgo: 90, status: .processing),
                                      Seed(title: "Live", minutesAgo: 20, status: .recording)],
                                     events: ["Review", "Planning"], location: location, view: view)
        defer { page.close() }
        page.record("Live")
        #expect(await page.reaches {
            page.card("Live")?.label?.contains(MeetingsCopy.TodayOverview.recording) == true
        })
        #expect(page.card("Working")?.label?.contains(MeetingsCopy.TodayOverview.processing) == true)
        #expect(page.card("Live")?.label?.contains(MeetingsCopy.TodayOverview.recording) == true)
        #expect(page.card("Review")?.label?.contains(MeetingsCopy.TodayOverview.comingUp) == true)
        #expect(page.card("Planning") != nil)
        #expect(page.card("Done") != nil)
        #expect(page.bandLabels.contains("Finished, 1 meeting"))
        #expect(!page.labels.contains { $0.hasPrefix(MeetingsCopy.TodayLine.upNext) })
        let band = try #require(page.band)
        #expect(TodayBandPage.frame(band).width >= TodayBandPage.wide.width - 40)
    }

    @Test("A folder shows its own meetings of today without events or a word about the calendar, and no band without one")
    func folder() async throws {
        var folders: [Int64] = []
        let page = try TodayBandPage([Seed(title: "Filed", minutesAgo: 90, status: .failed), Seed(title: "Loose", minutesAgo: 60, status: .failed)],
                                     events: ["Review"]) {
            folders = ["Team", "Quiet"].compactMap($0.createFolder)
            $0.appState.calendarAccess = CalendarAccessSnapshot(status: .denied, accountReadable: false)
        }
        defer { page.close() }
        try #require(folders.count == 2)
        page.controller.moveMeeting(id: try #require(page.ids["Filed"]), toFolder: folders[0])
        #expect(await page.reaches { page.card("Review") != nil && page.card("Loose") != nil })
        #expect(page.bandLabels.contains { $0.contains(MeetingsCopy.TodayOverview.calendarAccessOff) })

        page.controller.openFolderBrowser(.folder(folders[0]))
        #expect(await page.reaches { page.card("Filed") != nil && page.card("Loose") == nil })
        #expect(page.card("Review") == nil)
        #expect(!page.bandLabels.contains {
            $0.contains(MeetingsCopy.TodayOverview.calendarAccessOff)
                || $0.contains(MeetingsCopy.TodayOverview.calendarAccessAddOnly)
                || $0.contains(MeetingsCopy.TodayOverview.calendarAccessNotGiven)
                || $0.contains(MeetingsCopy.TodayOverview.noMoreMeetingsToday)
        })

        page.controller.openFolderBrowser(.folder(folders[1]))
        #expect(await page.reaches { page.band == nil })
    }

    @Test("Unfiled shows its own meetings of today and no events, and a search shows no band")
    func hidden() async throws {
        let page = try TodayBandPage([Seed(title: "Done", minutesAgo: 60)], events: ["Review"])
        defer { page.close() }
        #expect(await page.reaches { page.card("Review") != nil })
        page.controller.openFolderBrowser(.unfiled)
        #expect(await page.reaches { page.band != nil && page.card("Review") == nil })

        let search = try TodayBandPage([Seed(title: "Done", minutesAgo: 60)], events: ["Review"], search: "Done")
        defer { search.close() }
        #expect(await search.reaches { search.labels.contains { $0.hasPrefix("Done") } && search.band == nil })
    }

    @Test("A day without events keeps its finished meetings and says that nothing follows")
    func noEvents() async throws {
        let page = try TodayBandPage([Seed(title: "Done", minutesAgo: 60)]) {
            $0.appState.calendarAccess = CalendarAccessSnapshot(status: .fullAccess, accountReadable: false)
        }
        defer { page.close() }
        #expect(await page.reaches {
            page.bandLabels.contains {
                $0.contains(MeetingsCopy.TodayOverview.recordedCount(1) + " · "
                    + MeetingsCopy.TodayOverview.noMoreMeetingsToday)
            }
        })
        #expect(page.bandLabels.contains("Finished, 1 meeting"))
    }

    @Test("Without calendar access the recorded meetings stay beside one row, and closing it is remembered")
    func accessRow() async throws {
        let page = try TodayBandPage([Seed(title: "Done", minutesAgo: 60)]) {
            $0.appState.calendarAccess = CalendarAccessSnapshot(status: .denied, accountReadable: false)
        }
        defer { page.close() }
        var opened = 0
        page.controller.openCalendarPrivacy = { opened += 1 }
        page.controller.calendarReader = CalendarStub(.denied, events: []).reader
        #expect(await page.reaches {
            page.bandLabels.contains { $0.contains(MeetingsCopy.TodayOverview.calendarAccessOff) }
        })
        #expect(page.bandLabels.contains("Finished, 1 meeting"))
        #expect(page.button(MeetingsCopy.TodayOverview.openSystemSettings)?.press() == true)
        #expect(await page.reaches { opened == 1 })
        page.controller.updateConfig { $0.showCalendarAccessRow = false }
        #expect(await page.reaches {
            !page.bandLabels.contains { $0.contains(MeetingsCopy.TodayOverview.calendarAccessOff) }
        })
        #expect(page.band != nil)
    }

    @Test("Folded, the header alone takes the place of the cards, and the choice is saved")
    func fold() async throws {
        let page = try TodayBandPage([Seed(title: "Done", minutesAgo: 60)], events: ["Review", "Planning"])
        defer { page.close() }
        #expect(await page.reaches { page.button(foldTitle) != nil })
        let open = page.bandHeight
        #expect(page.button(foldTitle)?.press() == true)
        #expect(await page.reaches { page.button(unfoldTitle) != nil })
        #expect(page.controller.config.meetingsTodayFolded)
        #expect(page.controller.config.meetingsTodayRows == 2)
        // The drawn folded header: Today, the date and the counts, then Next with its
        // title, Join and the caret.
        #expect(page.bandLabels.contains(MeetingsCopy.Shared.today))
        #expect(page.bandLabels.contains { $0.contains(MeetingsCopy.TodayOverview.upcomingCount(2)) })
        #expect(page.bandLabels.contains(MeetingsCopy.TodayOverview.next))
        #expect(page.bandLabels.contains("Review"))
        #expect(page.button("Join & transcribe") != nil)
        #expect(!page.bandLabels.contains { $0.hasPrefix(MeetingsCopy.TodayLine.upNext) })
        #expect(page.card("Review") == nil)
        #expect(page.bandHeight <= 52 && page.bandHeight < open / 2)
        let saved = try JSONEncoder().encode(page.controller.config)
        #expect(try JSONDecoder().decode(AppConfig.self, from: saved).meetingsTodayFolded)
        #expect(page.button(unfoldTitle)?.press() == true)
        #expect(page.controller.config.meetingsTodayRows == 2)
        #expect(await page.reaches { page.card("Review") != nil })
        #expect(!page.bandLabels.contains { $0.hasPrefix(MeetingsCopy.TodayLine.upNext) })
    }

    /// The strip at the smallest width opens where the present time and the next meeting
    /// both stand inside the pane, not on the morning cards.
    @Test("The strip opens on the present time and the next meeting at the smallest width")
    func stripOpensOnNowAndNext() async throws {
        func at(_ hour: Int, _ minute: Int = 0) -> Date {
            Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 15,
                                                       hour: hour, minute: minute))!
        }
        let now = at(13, 35)
        let overview = TodayOverviewLogic.overview(
            meetings: [todayMeeting(1, "Zorvane quarterly planning", at: at(9, 53), minutes: 25, status: .completed),
                       todayMeeting(2, "Halvik launch standup", at: at(11, 3), minutes: 24, status: .completed)],
            upcoming: [todayEvent("Quillet weekly sync", at: at(14)),
                       todayEvent("Silparth hiring loop", at: at(16))],
            now: now, calendar: .current)
        let probe = RenderedViewProbe(todayBand(overview, now: now), width: rem(520), height: rem(300))
        defer { probe.close() }
        await probe.settle()
        let next = try #require(probe.nodes.first { ($0.label ?? "").hasPrefix("Quillet weekly sync,") },
                                "no card for the next meeting")
        #expect(next.frame.minX >= probe.window.frame.minX - 1
                && next.frame.maxX <= probe.window.frame.maxX + 1,
                "the next meeting stands at \(next.frame) in a window at \(probe.window.frame)")
        let morning = try #require(probe.nodes.first { ($0.label ?? "").hasPrefix("Zorvane quarterly planning,") },
                                   "no morning card")
        #expect(morning.frame.maxX < next.frame.minX,
                "the morning card at \(morning.frame) stands before the next meeting at \(next.frame)")
        // In one row Join stands in the header, which gives up words before a control leaves the page.
        let oneRow = RenderedViewProbe(todayBand(overview, now: now).environment(\.meetingsTodayTimelinePreview, .oneRow),
                                       width: rem(451), height: rem(300))
        defer { oneRow.close() }
        await oneRow.settle()
        let page = oneRow.window.frame
        let join = try #require(oneRow.nodes.first { $0.role == "AXButton" && ($0.label ?? "").hasPrefix("Join &") }).frame
        #expect(join.minX >= page.minX && join.maxX <= page.maxX, "Join at \(join) stands whole on the page \(page)")
        let caret = try #require(oneRow.nodes.first { $0.label == TodayFinishedGroupLogic.foldTitle(isFolded: false) }).frame
        #expect(caret.maxX <= page.maxX, "the caret at \(caret) stands on the page \(page)")
    }

    /// The folded header at the widths the pictures are judged by: the counts never touch
    /// Next, the glyph menus stand whole before Join with room inside their border, the
    /// hint words are gone before anything is pressed together, and the caret that opens
    /// the strip stands last at the right, after Join.
    @Test("Folded, the header keeps its counts clear of Next, its glyph menus whole and its caret last",
          arguments: [1120, 1000, 520])
    func foldedHeaderWidths(width: CGFloat) async throws {
        func at(_ hour: Int, _ minute: Int = 0) -> Date {
            Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 15,
                                                       hour: hour, minute: minute))!
        }
        let now = at(13, 35)
        let overview = TodayOverviewLogic.overview(
            meetings: [todayMeeting(1, "Zorvane quarterly planning", at: at(9, 53), minutes: 25, status: .completed),
                       todayMeeting(2, "Halvik launch standup", at: at(11, 3), minutes: 24, status: .completed)],
            upcoming: [todayEvent("Quillet weekly sync", at: at(14)),
                       todayEvent("Silparth hiring loop", at: at(16)),
                       todayEvent("Telodo roadmap sync", at: at(17))],
            now: now, calendar: .current)
        let models = MeetingModelMenu(
            scope: .upcomingEvent, final: .mistral, live: .off, hasOwnChoice: true,
            defaultFinal: .local(.parakeetMultilingual), defaultLive: .off,
            finalOptions: MeetingModelCatalog.finalOptions(compatible: [.parakeetMultilingual],
                                                            isDownloaded: { _ in true }, mistral: .ready, languages: []),
            liveOptions: MeetingModelCatalog.liveOptions(availableIDs: [], finalModelHasPreview: true,
                                                          mistral: .ready, languages: []),
            needsConsent: false)
        let probe = RenderedViewProbe(todayBand(overview, now: now, folded: true, foldedModels: models),
                                      width: rem(width), height: rem(300))
        defer { probe.close() }
        await probe.settle()
        let counts = try #require(probe.nodes.first {
            ($0.label ?? $0.value ?? "").contains(MeetingsCopy.TodayOverview.upcomingCount(3))
        }).frame
        // A plain text carries its words as its value, where a control carries them as its label.
        let next = try #require(probe.nodes.first {
            ($0.label ?? $0.value) == MeetingsCopy.TodayOverview.next
        }).frame
        if abs(counts.midY - next.midY) <= rem(4) {
            #expect(next.minX >= counts.maxX + rem(4), "\(width): Next clears the counts")
        } else {
            #expect(next.maxY < counts.minY || next.minY > counts.maxY,
                    "\(width): Next stands on its own row under the counts")
        }
        let join = try #require(probe.nodes.first {
            $0.role == "AXButton" && ($0.label ?? "").contains("Join & transcribe") == true
        }).frame
        #expect(join.maxX <= probe.window.frame.maxX + 1, "\(width): Join stands inside the pane")
        let fold = try #require(probe.nodes.first {
            $0.label == TodayFinishedGroupLogic.foldTitle(isFolded: true)
        }).frame
        #expect(fold.minX >= join.maxX - 1, "\(width): the caret stands after Join, last at the right")
        #expect(fold.maxX <= probe.window.frame.maxX + 1, "\(width): the caret stands inside the pane")
        #expect(fold.width >= rem(24) && fold.width <= rem(40), "\(width): the caret frame \(fold)")
        let calendar = try #require(probe.nodes.first {
            $0.label == MeetingsCopy.Shared.calendar && $0.role == "AXButton"
        }).frame
        #expect(calendar.minX >= probe.window.frame.minX && calendar.maxX <= join.minX,
                "\(width): Calendar stays whole before Join")
        let capture = try #require(probe.nodes.first {
            ($0.label ?? "").contains(MeetingsCopy.TodayLine.captureMode)
        }).frame
        let model = try #require(probe.nodes.first {
            ($0.label ?? "").contains("Transcription models")
        }).frame
        #expect(capture.width >= rem(50) && model.width >= rem(50),
                "\(width): the glyph menus stand whole, capture \(capture.width), model \(model.width)")
        #expect(capture.maxX <= join.minX + 1 && model.maxX <= join.minX + 1,
                "\(width): the glyph menus stand before Join")
        #expect(capture.maxX <= model.minX + 1, "\(width): capture stands before the models")
        #expect(!probe.strings.contains { $0.lowercased().contains("join next meeting") },
                "\(width): the hint words leave before anything is pressed together")
    }

    @Test("The arrows walk from the list into the band, through its cards and the finished group, and out again",
          arguments: [TodayBandPage.wide, TodayBandPage.narrow])
    func arrows(size: CGSize) async throws {
        let page = try TodayBandPage([Seed(title: "Done", minutesAgo: 180), Seed(title: "Failed call", minutesAgo: 90, status: .failed)],
                                     events: ["Review"], size: size)
        defer { page.close() }
        #expect(await page.reaches { page.card("Review") != nil })
        #expect(!page.isSelected("Failed call"))
        for _ in 0..<4 where !page.bandNodes.contains(where: { $0.label == "Finished, 1 meeting" && $0.node.value(forKey: "accessibilitySelected") as? Bool == true }) {
            await page.key(.moveUp)
        }
        #expect(await page.key(.shortcut(TranscriberShortcut(" "))))
        #expect(await page.reaches { page.card("Done") != nil })
        #expect(await page.key(.moveDown))
        #expect(page.isSelected("Done"))
        await page.key(.moveUp)
        await page.key(.moveUp)
        #expect(page.isSelected("Review"))
        await page.key(.shortcut(.leftArrow))
        #expect(page.isSelected("Failed call"))
        await page.key(.activate)
        #expect(page.controller.appState.meetingsNavigationState == .document(try #require(page.ids["Failed call"])))
    }

    @Test("The band stands above the search and the search above the list",
          arguments: [TodayBandPage.wide, TodayBandPage.narrow])
    func pageOrder(size: CGSize) async throws {
        let page = try TodayBandPage([Seed(title: "Older call", minutesAgo: 1_800)], events: ["Review"], size: size)
        defer { page.close() }
        #expect(await page.reaches { page.card("Review") != nil && page.row("Older call") != nil })
        let search = TodayBandPage.frame(try #require(page.nodes.first { $0.role == "AXTextField" }))
        let band = TodayBandPage.frame(try #require(page.band))
        let row = TodayBandPage.frame(try #require(page.row("Older call")))
        // Screen coordinates grow upwards, so above means a larger y. The band stands over the
        // search bar, and the bar over the meetings it narrows.
        #expect(band.minY >= search.maxY - 1)
        #expect(search.minY >= row.maxY - 1)
    }

    @Test("Down past the last stop of the band lands on the first row below")
    func leaveBand() async throws {
        let page = try TodayBandPage([Seed(title: "Failed call", minutesAgo: 90, status: .failed)])
        defer { page.close() }
        #expect(await page.reaches { page.card("Failed call") != nil })
        #expect(await page.key(.shortcut(MeetingsBottomEdge.todayShortcut)))
        #expect(page.isSelected("Failed call"))
        #expect(await page.key(.moveDown))
        #expect(!page.isSelected("Failed call"))
    }

    @Test("Command-T selects the card that records, a next one without a call, or the latest finished one")
    func commandT() async throws {
        let live = try TodayBandPage([Seed(title: "Live", minutesAgo: 20, status: .recording)], events: ["Review"])
        live.record("Live")
        #expect(await live.reaches { live.card("Live") != nil })
        await live.key(.shortcut(MeetingsBottomEdge.todayShortcut))
        #expect(live.isSelected("Live"))
        live.close()

        let noCall = try TodayBandPage([Seed(title: "Done", minutesAgo: 60)], events: ["Review"], eventsHaveCalls: false)
        #expect(await noCall.reaches { noCall.bandLabels.contains("next meeting") })
        await noCall.key(.shortcut(MeetingsBottomEdge.todayShortcut))
        #expect(noCall.isSelected("Review"))
        noCall.close()

        let done = try TodayBandPage([Seed(title: "First", minutesAgo: 180), Seed(title: "Last", minutesAgo: 60)])
        defer { done.close() }
        #expect(await done.reaches { done.band != nil })
        await done.key(.shortcut(MeetingsBottomEdge.todayShortcut))
        #expect(await done.reaches { done.isSelected("Last") })
    }

    @Test("The narrow page runs the shortcuts and the Actions panel of a selected event")
    func narrowEventKeys() async throws {
        let page = try TodayBandPage([Seed(title: "Done", minutesAgo: 60)], events: ["Review"], size: TodayBandPage.narrow, view: nil) {
            _ = $0.createFolder(name: "Target folder")
        }
        defer { page.close() }
        try await page.checkEventKeys("Review")
    }

    @Test("On the narrow page the shortcuts reach the row the page marks")
    func narrowRowKeys() async throws {
        let page = try TodayBandPage([Seed(title: "Done", minutesAgo: 60)], size: TodayBandPage.narrow, view: nil) {
            _ = $0.createFolder(name: "Target folder")
        }
        defer { page.close() }
        #expect(await page.reaches { page.band != nil })
        #expect(await page.key(.shortcut(MeetingsBottomEdge.moveShortcut)))
        #expect(await page.reaches { page.labels.contains { $0.contains("Target folder") } })
    }

    @Test("On the narrow List the arrows keep the marked meeting inside the window")
    func narrowListFollowsTheArrows() async throws {
        let seeds = (1...20).map { Seed(title: String(format: "Call %02d", $0), minutesAgo: 3_000 + Double($0) * 90) }
        let page = try TodayBandPage(seeds, size: TodayBandPage.narrow, view: nil)
        defer { page.close() }
        #expect(await page.reaches { page.row("Call 01") != nil })
        for _ in 0..<9 { #expect(await page.key(.moveDown)) }
        #expect(await page.reaches { page.isMarked("Call 09") })
        await page.settle(20)
        let row = TodayBandPage.frame(try #require(page.row("Call 09")))
        let window = page.probe.window.frame
        #expect(row.height > 0)
        #expect(row.minY >= window.minY - 1 && row.maxY <= window.maxY + 1, "the marked row stands at \(row) in \(window)")
        await page.key(.activate)
        #expect(page.controller.appState.meetingsNavigationState == .document(try #require(page.ids["Call 09"])))
    }

    @Test("On the Folders page the arrows walk the places, and a marked place reaches no meeting")
    func narrowListWalksPlaces() async throws {
        let page = try TodayBandPage([Seed(title: "Done", minutesAgo: 3_000)], size: TodayBandPage.narrow,
                                     location: .library, view: nil) {
            _ = $0.createFolder(name: "Target folder")
        }
        defer { page.close() }
        let folder = try #require(page.controller.appState.folders.first { $0.name == "Target folder" })
        #expect(await page.openFolders())
        #expect(await page.reaches { page.labels.contains { $0.contains("Target folder") } })
        #expect(await page.key(.moveDown))
        #expect(page.controller.appState.foldersPage.chosen == .unfiled)
        #expect(await page.key(.moveDown))
        #expect(page.controller.appState.foldersPage.chosen == .folder(folder.id))
        #expect(await page.key(.shortcut(MeetingsBottomEdge.deleteShortcut)) == false)
        #expect(await page.key(.activate))
        // A folder opens in place on this page, and no meeting opens with it.
        #expect(page.controller.appState.meetingsNavigationState == .folders)
        #expect(page.controller.appState.foldersPage.open.contains(folder.id))
    }

    @Test("A new folder on the Folders page opens its name field inside the window")
    func narrowNewFolderField() async throws {
        let page = try TodayBandPage([Seed(title: "Done", minutesAgo: 3_000)], size: TodayBandPage.narrow,
                                     location: .library, view: nil) {
            for index in 1...12 { _ = $0.createFolder(name: String(format: "Folder %02d", index)) }
        }
        defer { page.close() }
        #expect(await page.openFolders())
        #expect(await page.reaches { page.labels.contains { $0.contains("Folder 01") } })
        let plus = try #require(page.nodes.first { $0.role == "AXButton" && $0.label == "New folder" })
        #expect(plus.press())
        #expect(await page.reaches { (page.probe.window.firstResponder as? NSTextView)?.isFieldEditor == true })
        #expect(await page.reaches { (page.probe.window.firstResponder as? NSTextView)?.string == "New Folder" })
    }

    @Test("Back at the library root no words of a search are left")
    func rootHasNoSearch() async throws {
        let page = try TodayBandPage([Seed(title: "Done", minutesAgo: 60)], events: ["Review"], search: "zebra")
        defer { page.close() }
        #expect(await page.reaches { page.band == nil })
        page.controller.openFolderBrowser(.library)
        #expect(await page.reaches { page.band != nil })
    }

    @Test("With a folder marked on the Folders page no key and no action reaches a meeting", arguments: [
        TodayBandPage.narrow, TodayBandPage.wide,
    ])
    func placeMarked(size: CGSize) async throws {
        let page = try TodayBandPage([Seed(title: "Done", minutesAgo: 60)], size: size, location: .library, view: .desk) {
            _ = $0.createFolder(name: "Target folder")
        }
        defer { page.close() }
        let folder = try #require(page.controller.appState.folders.first { $0.name == "Target folder" })
        #expect(await page.openFolders())
        #expect(await page.reaches { page.labels.contains { $0.contains("Target folder") } })
        #expect(await page.key(.moveDown))
        #expect(await page.key(.moveDown))
        #expect(page.controller.appState.foldersPage.chosen == .folder(folder.id))
        for shortcut in [MeetingsBottomEdge.deleteShortcut, MeetingsBottomEdge.renameShortcut, MeetingsBottomEdge.moveShortcut] {
            #expect(await page.key(.shortcut(shortcut)) == false)
        }
        await page.key(.shortcut(MeetingsBottomEdge.actionsShortcut))
        #expect(await page.reaches { page.labels.contains { $0.contains("New folder") } })
        #expect(!page.labels.contains { $0.contains("Delete meeting") || $0.contains("Move to folder") })
        await page.key(.escape)
        await page.key(.activate)
        // The folder opens in place on this page, and no meeting opens with it.
        #expect(page.controller.appState.meetingsNavigationState == .folders)
        #expect(page.controller.appState.foldersPage.chosen == .folder(folder.id))
        #expect(page.controller.appState.foldersPage.open.contains(folder.id))
    }

    @Test("On the narrow Desk and Cards the shortcuts reach the marked meeting",
          arguments: [FolderBrowserViewMode.desk, .cards])
    func meetingMarked(view: FolderBrowserViewMode) async throws {
        let page = try TodayBandPage([Seed(title: "Done", minutesAgo: 60)], size: TodayBandPage.narrow, view: view) {
            _ = $0.createFolder(name: "Target folder")
        }
        defer { page.close() }
        #expect(await page.reaches { page.band != nil })
        await page.key(.moveDown)
        #expect(page.isMarked("Done"))
        #expect(await page.key(.shortcut(MeetingsBottomEdge.moveShortcut)))
        await page.key(.escape)
        await page.key(.escape)
        await page.key(.activate)
        #expect(page.controller.appState.meetingsNavigationState == .document(try #require(page.ids["Done"])))
    }

    @Test("Only the meeting that records can be stopped, paused or switched from its card and row",
          arguments: [TodayBandPage.wide, TodayBandPage.narrow])
    func leftOverRecording(size: CGSize) async throws {
        let page = try TodayBandPage([Seed(title: "Left over", minutesAgo: 30, status: .recording),
                                      Seed(title: "Real one", minutesAgo: 10, status: .recording)],
                                     events: ["Review"], size: size)
        defer { page.close() }
        #expect(await page.reaches { page.card("Left over") != nil })
        // With a call to join and nothing recording, the hint names the one press.
        page.controller.appState.isMeetingRecording = false
        #expect(await page.reaches { page.bandLabels.contains("join next meeting") })
        page.record("Real one")
        #expect(await page.reaches { page.actions("Real one").contains { $0.contains("Stop") } })
        let switchTitle = MeetingCaptureModeControl.switchTitle(from: .call)
        #expect(page.actions("Real one").contains(switchTitle))
        #expect(page.card("Left over") != nil)
        #expect(!page.actions("Left over").contains { $0.contains("Stop") || $0 == switchTitle })
        #expect(page.card("Left over")?.label?.contains(MeetingsCopy.TodayOverview.interrupted) == true)
        #expect(page.bandLabels.contains { $0.contains(MeetingsCopy.TodayOverview.interruptedCount(1)) })
        #expect(page.bandLabels.contains("next meeting"))

        // The rows stand newest first, so the first is the real one and the next the left-over one.
        await page.key(.shortcut(MeetingsBottomEdge.actionsShortcut))
        #expect(await page.reaches { page.labels.contains { $0.contains("Pause recording") } })
        #expect(page.labels.contains { $0.contains(MeetingsCopy.TodayOverview.stopRecording) })
        await page.key(.escape)
        await page.key(.moveDown)
        await page.key(.moveDown)
        await page.key(.shortcut(MeetingsBottomEdge.actionsShortcut))
        #expect(await page.reaches { page.labels.contains { $0.contains("Open Real one") } })
        #expect(!page.labels.contains {
            $0.contains("Pause recording") || $0.contains(MeetingsCopy.TodayOverview.stopRecording) || $0 == switchTitle
        })
        #expect(await page.key(.shortcut(MeetingsBottomEdge.captureModeShortcut)) == false)
        await page.key(.escape)

        await page.key(.shortcut(MeetingsBottomEdge.todayShortcut))
        #expect(page.isSelected("Real one"))
        #expect(!page.isSelected("Left over"))
    }

    /// No session runs behind the page, so the controls do nothing here and only the page can move.
    @Test("On the narrow page a click on Stop does not open the meeting, and a click on the card does")
    func controlClicks() async throws {
        let page = try TodayBandPage([Seed(title: "Live", minutesAgo: 20, status: .recording)], events: ["Review"], size: TodayBandPage.narrow)
        defer { page.close() }
        page.record("Live")
        #expect(await page.reaches { page.actions("Live").contains { $0.contains("Stop") } })
        // A second click inside the double-click time would count as a double click, which opens the meeting.
        func pause() async { try? await Task.sleep(for: .seconds(NSEvent.doubleClickInterval + 0.2)) }
        // The Stop button stands at the trailing edge of the live card in two rows.
        try await page.click("Live") { CGPoint(x: $0.maxX - 24, y: $0.midY) }
        #expect(page.controller.appState.meetingsNavigationState == .browser, "the Stop button")
        await pause()
        // The title area belongs to the card, and on the narrow page it opens the meeting.
        try await page.click("Live") { CGPoint(x: $0.minX + 18, y: $0.midY) }
        #expect(page.controller.appState.meetingsNavigationState == .document(try #require(page.ids["Live"])))
    }

    @Test("At the narrow width the band stands inside the page and every folder stands on the Folders page")
    func narrowIcons() async throws {
        let page = try TodayBandPage.manyFolders(size: TodayBandPage.narrow)
        defer { page.close() }
        #expect(await page.reaches { page.foldButton != nil })
        #expect(page.outside == [])
        #expect(await page.openFolders())
        #expect(await page.reaches {
            (1...8).allSatisfy { index in page.nodes.contains { $0.label?.hasPrefix("Folder \(index)") == true } }
        })
        #expect(page.outside == [])
    }

    @Test("One click opens a meeting where no preview shows it, and selects it where one does", arguments: ["Failed call", "Done"])
    func click(title: String) async throws {
        for (size, opens) in [(TodayBandPage.narrow, true), (TodayBandPage.wide, false)] {
            let page = try TodayBandPage([Seed(title: "Done", minutesAgo: 180), Seed(title: "Failed call", minutesAgo: 90, status: .failed)],
                                         events: ["Review"], size: size)
            defer { page.close() }
            #expect(await page.reaches { page.card("Review") != nil })
            #expect(page.bandNodes.first { $0.label == "Finished, 1 meeting" }?.press() == true)
            #expect(await page.reaches { page.card("Done") != nil })
            // The title area belongs to the card; its centre is the Join button.
            try await page.click("Review") { CGPoint(x: $0.minX + 18, y: $0.midY) }
            #expect(page.isSelected("Review"))
            #expect(page.controller.appState.meetingsNavigationState == .browser)
            try await page.click(title)
            if opens {
                #expect(page.controller.appState.meetingsNavigationState == .document(try #require(page.ids[title])))
            } else {
                #expect(page.isSelected(title))
                #expect(page.controller.appState.meetingsNavigationState == .browser)
            }
        }
    }

    /// The window keeps 38 points above the page, and the day may take the list no lower than
    /// 392 points of the window.
    @Test("At 1225 by 800 the first meeting row starts high enough under the band")
    func firstRowAtActualSize() async throws {
        let top = try await TodayBandPage.firstRowTop(size: TodayBandPage.wide)
        #expect(top <= 392 - 38, "the first row starts at \(top) of the page")
    }

    /// The drawn card of the next event is wide enough for its whole title and its short
    /// strip action beside it, so the button stands clear of the title it truncates. The
    /// title and button frames themselves cannot be read off the accessibility tree: the
    /// card combines its title and second line into one element and hides its trailing
    /// button from VoiceOver, so the card frame is measured against the title and action
    /// widths it must hold, in place of reading the source.
    @Test("The action button of an event card stands clear of the title in both forms of the band")
    func footerClearsTheTitle() async throws {
        let page = try TodayBandPage([Seed(title: "Done", minutesAgo: 180)], events: ["Review meeting"])
        defer { page.close() }
        #expect(await page.reaches { page.card("Review meeting") != nil })
        let card = TodayBandPage.frame(try #require(page.card("Review meeting")))
        let least = TodayStripLogic.cardWidth(holding: "Review meeting")
            + TodayStripLogic.cardWidth(holding: "Join")
        #expect(card.width >= rem(TodayOverviewBand.cardMinimumWidth) - 1, "\(card)")
        #expect(card.width >= rem(least) - 1, "title and Join both fit whole in \(card)")
        // In one row the Join leaves the card face for the header, with its full words
        // to VoiceOver, and the card keeps its title and start whole.
        page.controller.updateConfig { $0.meetingsTodayRows = 1 }
        #expect(await page.reaches { page.button("Join & transcribe") != nil })
        let oneRow = TodayBandPage.frame(try #require(page.card("Review meeting")))
        #expect(oneRow.width >= rem(TodayStripLogic.cardWidth(holding: "Review meeting")) - 1, "\(oneRow)")
    }

    @Test("A tight header drops the Command-T hint before the date shortens, then the counts, and drops the date last")
    func headerLadder() {
        typealias Form = TodayHeaderLogic.Form
        #expect(TodayHeaderLogic.forms(parts: 3) == [
            Form(date: .full, parts: 3, hint: .words),
            Form(date: .full, parts: 3, hint: .cap),
            Form(date: .full, parts: 3, hint: .none),
            Form(date: .short, parts: 3, hint: .none),
            Form(date: .full, parts: 2, hint: .words),
            Form(date: .full, parts: 2, hint: .cap),
            Form(date: .full, parts: 2, hint: .none),
            Form(date: .short, parts: 2, hint: .none),
            Form(date: .full, parts: 1, hint: .words),
            Form(date: .full, parts: 1, hint: .cap),
            Form(date: .full, parts: 1, hint: .none),
            Form(date: .short, parts: 1, hint: .none),
            Form(date: .full, parts: 0, hint: .words),
            Form(date: .full, parts: 0, hint: .cap),
            Form(date: .full, parts: 0, hint: .none),
            Form(date: .short, parts: 0, hint: .none),
            Form(date: .none, parts: 0, hint: .cap),
        ])
    }

    /// 588 points is the page at 150 percent in a window of 1225 points.
    @Test("At 150 percent a busy day keeps every count and the full date, the hint down to its cap")
    func headerKeepsTheHint() {
        let counts = [MeetingsCopy.TodayOverview.recordedCount(2), MeetingsCopy.TodayOverview.liveCount(1),
                      MeetingsCopy.TodayOverview.upcomingCount(3)]
        let dates: [TodayHeaderLogic.DateForm: String] = [.full: "Thursday, 9 October", .short: "Thu, 9 Oct"]
        let first = TodayHeaderLogic.forms(parts: 3).first { form in
            TodayHeaderLogic.rowWidth(
                date: dates[form.date], parts: Array(counts.prefix(form.parts)), finished: "Finished (1)",
                showsArrows: true, shortcut: form.hint == .none ? nil : MeetingsBottomEdge.todayShortcut.label,
                hintWords: form.hint == .words ? "next meeting" : nil, showsFold: true) <= 588
        }
        // The full date and every count stay; the hint has given up its words for them.
        #expect(first?.date == .full && first?.parts == 3)
        #expect(first?.hint != .words)
    }

    @Test("A named next meeting outlasts the counts, keeps the date and is cut before it moves down")
    func headerLadderWithNextMeeting() {
        typealias Form = TodayHeaderLogic.Form
        #expect(TodayHeaderLogic.forms(parts: 2, namesNext: true) == [
            Form(date: .full, parts: 2, hint: .none),
            Form(date: .full, parts: 1, hint: .none),
            Form(date: .full, parts: 0, hint: .none),
            Form(date: .full, parts: 0, hint: .none, shortensTitle: true),
        ])
        let time = MeetingsCopy.TodayOverview.tomorrowTime("9:30")
        let next = TodayNextLine(title: "Quillet weekly sync with the whole launch group", time: time)
        func width(_ shortens: Bool) -> CGFloat {
            TodayHeaderLogic.rowWidth(date: nil, parts: [], finished: nil, showsArrows: false, shortcut: nil,
                                      hintWords: nil, showsFold: false, next: next, shortensTitle: shortens)
        }
        #expect(width(true) < width(false))
        #expect(next.line == MeetingsCopy.TodayOverview.nextPrefix
            + "Quillet weekly sync with the whole launch group" + time)
    }

    @Test("The compact band caps its finished rows, and a low page holds one row of the strip")
    func compactRules() {
        #expect(TodayBandLayout.isCompact(height: TodayBandPage.zoomed.height, factor: 1.5))
        #expect(!TodayBandLayout.isCompact(height: TodayBandPage.wide.height, factor: 1))
        #expect(!TodayBandLayout.isCompact(height: TodayBandPage.narrow.height, factor: 1))
        // The strip holds its second row while the list under it keeps more than half the page.
        #expect(TodayBandLayout.holdsSecondRow(height: TodayBandPage.wide.height, factor: 1))
        #expect(TodayBandLayout.holdsSecondRow(height: TodayBandPage.narrow.height, factor: 1))
        #expect(!TodayBandLayout.holdsSecondRow(height: 300, factor: 1))
        #expect(TodayBandLayout.holdsSecondRow(height: 900, factor: 1.5))
        // A day wider than the strip scrolls sideways at the least hour width.
        let least = rem(TodayTimelineMetrics.leastHourWidth)
        #expect(TimelineStripLogic.hourWidth(viewport: 588, hours: 10, least: least) == least)
        #expect(TimelineStripLogic.contentWidth(hours: 10, hourWidth: least) > 588)
        #expect(TimelineStripLogic.hourWidth(viewport: 1000, hours: 10, least: least) == 100)
        #expect(TodayBandLayout.finishedRowLimit(isCompact: true) < TodayBandLayout.finishedRowLimit(isCompact: false))
    }

    @Test("A recording without a running capture counts as interrupted, not as live")
    func interrupted() {
        let card = TodayCard(id: .meeting(1), kind: .live, title: "Left over", start: Date(), end: Date())
        #expect(TodayOverviewLogic.isInterrupted(card, recordingID: nil))
        #expect(TodayOverviewLogic.isInterrupted(card, recordingID: 2))
        #expect(!TodayOverviewLogic.isInterrupted(card, recordingID: 1))
        #expect(TodayOverviewLogic.countLine(recorded: 1, live: 0, upcoming: 2, interrupted: 1)
            == [MeetingsCopy.TodayOverview.recordedCount(1), MeetingsCopy.TodayOverview.interruptedCount(1),
                MeetingsCopy.TodayOverview.upcomingCount(2)].joined(separator: " · "))
    }

    @Test("Paused stands on the live card in amber, and in one row its Stop stands in the header")
    func pausedShowsOnCardAndInHeader() async throws {
        let page = try TodayBandPage([Seed(title: "Standup", minutesAgo: 20, status: .recording)],
                                     events: ["Review"], size: TodayBandPage.wide)
        defer { page.close() }
        page.record("Standup")
        page.controller.appState.isMeetingRecordingPaused = true
        #expect(await page.reaches { page.card("Standup")?.label?.contains("Paused") == true })
        // The stored one row draws the header group instead of the sentence. Its Stop is
        // one button control in the header itself, not a word anywhere in the band: the
        // test fails when that control is missing there.
        page.controller.updateConfig { $0.meetingsTodayRows = 1 }
        #expect(await page.reaches {
            page.bandNodes.filter {
                $0.role == "AXButton" && $0.label == MeetingsCopy.TodayOverview.stopRecording
            }.count == 1
        })
        let stops = page.bandNodes.filter {
            $0.role == "AXButton" && $0.label == MeetingsCopy.TodayOverview.stopRecording
        }
        #expect(stops.count == 1)
        let stop = TodayBandPage.frame(try #require(stops.first))
        let band = TodayBandPage.frame(try #require(page.band))
        #expect(band.maxY - stop.midY <= rem(40), "Stop stands in the header of \(band), at \(stop)")
        #expect(page.controller.config.meetingsTodayRows == 1)
        page.controller.updateConfig { $0.meetingsTodayRows = 2 }
        #expect(await page.reaches {
            page.bandLabels.contains(MeetingsCopy.TodayOverview.selectSentence)
        })
    }

    @Test("On a very wide page a card and a meeting row stop growing",
          arguments: [FolderBrowserViewMode.desk])
    func veryWidePage(view: FolderBrowserViewMode) async throws {
        let page = try TodayBandPage([Seed(title: "Done", minutesAgo: 180)], events: ["Review"],
                                     size: CGSize(width: 3000, height: 900), view: view)
        defer { page.close() }
        #expect(await page.reaches { page.card("Review") != nil && page.row("Done") != nil })
        let card = TodayBandPage.frame(try #require(page.card("Review")))
        #expect(card.width <= rem(TodayOverviewBand.cardMaximumWidth) + 1)
        // The Desk list stands at the leading edge and stops at its fixed width, so its row
        // takes neither the middle of a 3000 point pane nor the pane's full width. The band
        // card of the same meeting stands over the list row, so the row is the lower element.
        let candidates = page.nodes.filter { ($0.label ?? "").hasPrefix("Done, ") }
        let rowNode = try #require(candidates.min { TodayBandPage.frame($0).minY < TodayBandPage.frame($1).minY })
        let title = TodayBandPage.frame(rowNode)
        let titleX = title.minX - page.probe.window.frame.minX
        #expect(title.width <= rem(MeetingsDeskMetrics.listWidth(page: 3000)) + 1,
                "the row at \(title) stops at the Desk list width")
        #expect(titleX >= 0 && titleX < 60, "the row stands at the leading edge, at \(titleX)")
    }

    @Test("The header names a next meeting only while one follows")
    func nextMeetingHintRule() {
        #expect(TodayFinishedGroupLogic.showsNextMeetingHint(upcomingCount: 1))
        #expect(!TodayFinishedGroupLogic.showsNextMeetingHint(upcomingCount: 0))
    }

    @Test("However many meetings a day has, the list keeps more than half of the page at 1225 by 800")
    func roomAtActualSize() async throws {
        let page = try TodayBandPage([Seed(title: "Done", minutesAgo: 180)], events: (1...16).map { "Event \($0)" })
        defer { page.close() }
        #expect(await page.reaches { page.card("Event 1") != nil })
        #expect(page.bandHeight <= 200)
        #expect(page.roomBelow >= page.host.bounds.height * 0.5)
    }

    @Test("A paused and resumed recording shows the sidebar's length on its card, not the time since the start")
    func liveClockWithoutPauses() async throws {
        let page = try TodayBandPage([Seed(title: "Standup", minutesAgo: 30, status: .recording)])
        defer { page.close() }
        let start = page.now.addingTimeInterval(-30 * 60)
        var recorded = MeetingRecordedTime(startedAt: start)
        recorded.setPaused(true, at: start.addingTimeInterval(10 * 60))
        recorded.setPaused(false, at: start.addingTimeInterval(25 * 60))
        #expect(TodayLiveClockLogic.clock(recorded: recorded, start: start, now: page.now, isPaused: false)
            == recorded.clock(at: page.now))
        #expect(recorded.clock(at: page.now) == "15:00")
        // Without a published recorded time the start stands in, and a paused length is not guessed.
        #expect(TodayLiveClockLogic.clock(recorded: nil, start: start, now: page.now, isPaused: false) == "30:00")
        #expect(TodayLiveClockLogic.clock(recorded: nil, start: start, now: page.now, isPaused: true) == nil)

        // The card ticks on the real clock, so a held reading keeps the drawn length still.
        var held = recorded
        held.setPaused(true, at: page.now)
        #expect(await page.reaches { page.card("Standup") != nil })
        page.record("Standup")
        page.controller.appState.meetingRecordedTime = held
        #expect(await page.reaches {
            page.card("Standup")?.label?.contains(MeetingsCopy.TodayOverview.liveTime("15:00")) == true
        })
    }

    @Test("A finished row of the band takes the list row's time and length columns")
    func finishedColumns() {
        let start = Date(timeIntervalSince1970: 1_765_447_200)
        let time = start.formatted(date: .omitted, time: .shortened)
        let done = TodayCard(id: .meeting(1), kind: .recorded(.completed), title: "Done",
                             start: start, end: start.addingTimeInterval(25 * 60))
        #expect(TodayFinishedGroupLogic.rowAccessories(for: done) == [.column(time, .time), .column("25m", .length)])
        // A note has no length and still keeps the column, so its time stays in line.
        let note = TodayCard(id: .meeting(2), kind: .recorded(.noteOnly), title: "Note", start: start, end: start)
        #expect(TodayFinishedGroupLogic.rowAccessories(for: note) == [.column(time, .time), .column("", .length)])
    }

    @Test("The panel's Interrupted row reads in the amber of the row and the card, though nothing runs it")
    func interruptedInk() {
        var state = TranscriberAction(id: "interrupted", title: "Interrupted", symbol: "record.circle", isEnabled: false)
        #expect(TranscriberActionPanelLogic.ink(of: state, resting: TranscriberTheme.textPrimary) == TranscriberTheme.textTertiary)
        state.stateTone = .warning
        #expect(TranscriberActionPanelLogic.ink(of: state, resting: TranscriberTheme.textPrimary) == TranscriberTheme.warningText)
    }
}

private func todayMeeting(_ id: Int64, _ title: String, at start: Date, minutes: Double,
                          status: MeetingStatus) -> MeetingRecord {
    MeetingRecord(id: id, title: title, startTime: ISO8601DateFormatter().string(from: start),
                  durationSeconds: minutes * 60, rawTranscript: "", formattedNotes: "", wordCount: 0,
                  folderID: nil, calendarEventID: nil, status: status)
}

private func todayEvent(_ title: String, at start: Date) -> UnifiedCalendarEvent {
    UnifiedCalendarEvent(id: title, title: title, startDate: start, endDate: start.addingTimeInterval(1_800),
                         isAllDay: false, source: .eventKit, meetingURL: URL(string: "https://meet.example.com/fixture"))
}

/// The band alone while nothing records, folded when it is given folded controls.
@MainActor
private func todayBand(_ overview: TodayOverview, now: Date, folded: Bool = false,
                       foldedModels: MeetingModelMenu? = nil, foldedExplanation: String? = nil) -> AnyView {
    AnyView(TodayOverviewBand(
        overview: overview,
        now: now,
        selection: nil,
        recordingID: nil,
        columns: TodayOverviewBand.columns(forWidth: 620),
        rowAction: { card in
            TodayCardActionLogic.resolve(kind: card.kind, hasMeetingURL: card.event?.meetingURL != nil,
                                         joinDefault: .joinAndRecord, isRecordingBusy: false)
        },
        isFolded: folded,
        onToggleFold: {},
        foldedCaptureMode: folded ? .call : nil,
        onSelectFoldedCaptureMode: { _ in },
        foldedModels: foldedModels,
        foldedExplanation: foldedExplanation,
        onOpenCalendar: {},
        onSelect: { _ in },
        onActivate: { _ in },
        onRunRowAction: { _, _ in },
        onToggleFinished: {}
    ))
}

@Suite("Today card of an interrupted meeting")
@MainActor
struct TodayInterruptedCardTests {
    @Test("A recording without an end reads the length it saved, as its row does")
    func interruptedCardReadsItsLength() async throws {
        let now = try #require(Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: Date()))
        let meeting = todayMeeting(1, "Halvik handover", at: now.addingTimeInterval(-7_200), minutes: 25,
                                   status: .recording)
        let overview = TodayOverviewLogic.overview(meetings: [meeting], upcoming: [], now: now, calendar: .current)
        #expect(overview.cards.first?.storedLength == 1_500)
        let probe = RenderedViewProbe(todayBand(overview, now: now), width: rem(620), height: rem(300))
        defer { probe.close() }
        await probe.settle()
        #expect(probe.strings.contains {
            $0.hasPrefix("Halvik handover, ") && $0.contains(" · 25m, " + MeetingsCopy.TodayOverview.interrupted)
        })
    }
}

@Suite("Today timeline layout")
struct TodayTimelineLayoutTests {
    private func day(_ hour: Int, _ minute: Int = 0) -> Date {
        ListFixture.date(hour: hour, minute: minute)
    }

    private func overview(now: Date) -> TodayOverview {
        TodayOverviewLogic.overview(
            meetings: [ListFixture.meeting(1, "Zorvane quarterly planning", start: day(9, 53), minutes: 25)],
            upcoming: [ListFixture.event("e1", "Quillet weekly sync", start: day(14))],
            now: now, calendar: ListFixture.calendar)
    }

    @Test("A card stands at its start on the hour axis, with a bar of its true length")
    func cardStandsAtItsStart() {
        let now = day(13, 35)
        let overview = overview(now: now)
        let dayLayout = TodayTimelineLayout.layout(
            overview: overview, now: now, recordingID: nil, viewportWidth: 880, rows: 2,
            idealWidth: { _ in 160 }, hasAction: { $0.kind == .upcoming })
        // The window runs 8 to 18 with half an hour label at each end, so the hours share
        // 840 of the 880 points and one hour is 84 points, starting 20 points in.
        #expect(dayLayout.strip.hourWidth == 84)
        #expect(dayLayout.axisLeading == 20)
        #expect(dayLayout.strip.contentWidth == 880)
        let zorvane = dayLayout.strip.frames.first { $0.id == .meeting(1) }
        #expect(abs((zorvane?.x ?? -1) - (20 + (1.0 + 53.0 / 60.0) * 84)) < 0.01)
        #expect(abs((zorvane?.barWidth ?? -1) - 25.0 / 60.0 * 84) < 0.01)
        let quillet = dayLayout.strip.frames.first { $0.id == .event("e1") }
        #expect(abs((quillet?.x ?? -1) - (20 + 6 * 84)) < 0.01)
        #expect(abs((quillet?.barWidth ?? -1) - 30.0 / 60.0 * 84) < 0.01)
        #expect(dayLayout.hours.count == 11)
        #expect(abs(dayLayout.nowX - (20 + (5.0 + 35.0 / 60.0) * 84)) < 0.01)
    }

    @Test("Two lanes take cards in start order, and the third at one time hides behind +N")
    func lanesAndOverflow() {
        let item = { (id: String, at: Double) in
            TimelineStripItem(id: id, startHour: at, endHour: at + 0.5, idealWidth: 150)
        }
        let layout = TimelineStripLogic.layout(
            items: [item("a", 1), item("b", 1), item("c", 1), item("d", 3)],
            rows: 2, viewport: 1000, hours: 10, leastHourWidth: 72, gap: 4,
            minimumWidth: 136, maximumWidth: 176, actionMaximumWidth: 360,
            oneRowMinimumWidth: 112, barLeastWidth: 4)
        #expect(layout.frames.map(\.lane) == [0, 1, 0])
        #expect(layout.frames[2].x == 300)
        #expect(layout.overflows.count == 1)
        #expect(layout.overflows.first?.ids == ["c"])
        #expect(layout.overflows.first?.x == 100)
    }

    /// A hidden meeting reaches the same sections its card carries on the strip, for a
    /// recorded, an upcoming and a live card: the strip menu is `menuSections(card)`, so
    /// the hidden ids, with their card prefix stripped and the select row dropped, are
    /// exactly the ids that card's own menu lists.
    @Test("A hidden meeting reaches the sections of its card, recorded, upcoming and live")
    func overflowSectionsMatchCardMenu() {
        func action(_ id: String) -> TranscriberAction { TranscriberAction(id: id, title: id, symbol: "x") {} }
        func sections(for card: TodayCard) -> [TranscriberActionSection] {
            switch card.kind {
            case .recorded:
                return [TranscriberActionSection(id: "meeting", title: card.title,
                                                 actions: [action("open"), action("copy-summary"), action("rename")])]
            case .upcoming:
                return [TranscriberActionSection(id: "event", title: card.title,
                                                 actions: [action("join-armed"), action("capture-mode"), action("models")]),
                        TranscriberActionSection(id: "event-add", actions: [action("add")])]
            case .live:
                return [TranscriberActionSection(id: "meeting", title: card.title,
                                                 actions: [action("open"), action("stop"), action("pause"),
                                                           action("capture-mode"), action("discard")])]
            }
        }
        let start = day(10)
        let cards = [
            TodayCard(id: .meeting(1), kind: .recorded(.completed), title: "Recorded one",
                      start: start, end: start.addingTimeInterval(1_800)),
            TodayCard(id: .event("e1"), kind: .upcoming, title: "Upcoming one",
                      start: start, end: start.addingTimeInterval(1_800)),
            TodayCard(id: .meeting(2), kind: .live, title: "Live one",
                      start: start, end: start.addingTimeInterval(1_800)),
        ]
        for card in cards {
            let hidden = TodayOverflowLogic.sections(ids: [card.id], cards: cards,
                                                     menuSections: sections, onSelect: { _ in })
            let prefix = TodayOverviewBand.menuItemID(card.id) + "-"
            let ids = hidden.flatMap(\.actions).map(\.id)
            #expect(ids.first == prefix + "select", "\(card.title) keeps its select row")
            #expect(Array(ids.dropFirst()) == sections(for: card).flatMap(\.actions).map { prefix + $0.id },
                    "\(card.title) reaches every action of its card")
            #expect(hidden.map(\.id) == sections(for: card).map { prefix + $0.id })
            #expect(hidden.first?.title == card.title)
        }
        let all = TodayOverflowLogic.sections(ids: cards.map(\.id), cards: cards,
                                              menuSections: sections, onSelect: { _ in })
        let allIDs = all.flatMap(\.actions).map(\.id)
        #expect(Set(allIDs).count == allIDs.count, "hidden meetings at one time never share an action id")
    }

    @Test("One row ends each card before the next start, and a card with too little room joins +N")
    func oneRowClampsAndOverflows() {
        let item = { (id: String, at: Double, width: CGFloat) in
            TimelineStripItem(id: id, startHour: at, endHour: at + 0.4, idealWidth: width)
        }
        let layout = TimelineStripLogic.layout(
            items: [item("a", 0, 176), item("b", 1.2, 176), item("c", 1.5, 176)],
            rows: 1, viewport: 1000, hours: 10, leastHourWidth: 72, gap: 4,
            minimumWidth: 136, maximumWidth: 176, actionMaximumWidth: 360,
            oneRowMinimumWidth: 112, barLeastWidth: 4)
        // The first card gives up its end, the second has too little room and hides, and the
        // last card keeps its preferred width. No start moves.
        #expect(layout.frames.map(\.id) == ["a", "c"])
        #expect(layout.frames.first?.width == 116)
        #expect(layout.frames.first?.x == 0)
        #expect(layout.frames.last?.width == 176)
        #expect(layout.overflows.first?.ids == ["b"])
    }

    /// The drawn day at the width of the pictures: the morning cards in their lanes, the
    /// next card with its short Join in the first lane, the card after it in the second
    /// lane because the Join card ends past its start, and the last card back in the first
    /// lane where the Join card has ended. Nothing hides behind the overflow control.
    @Test("The drawn day lays every card in its lane with nothing behind the overflow control")
    func drawnDayFrames() {
        let now = day(13, 35)
        let overview = TodayOverviewLogic.overview(
            meetings: [ListFixture.meeting(1, "Zorvane quarterly planning", start: day(9, 53), minutes: 25),
                       ListFixture.meeting(2, "Halvik launch standup", start: day(11, 3), minutes: 24)],
            upcoming: [ListFixture.event("e-quillet", "Quillet weekly sync", start: day(14), minutes: 30),
                       ListFixture.event("e-silparth", "Silparth hiring loop", start: day(16), minutes: 45),
                       ListFixture.event("e-telodo", "Telodo roadmap sync", start: day(17), minutes: 45)],
            now: now, calendar: ListFixture.calendar)
        let quilletWidth = TodayStripLogic.cardIdealWidth(title: "Quillet weekly sync",
                                                          actionLabel: "Join", showsGlyph: false)
        let dayLayout = TodayTimelineLayout.layout(
            overview: overview, now: now, recordingID: nil, viewportWidth: 880, rows: 2,
            idealWidth: { card in
                TodayStripLogic.cardIdealWidth(title: card.title,
                                               actionLabel: card.id == .event("e-quillet") ? "Join" : nil,
                                               showsGlyph: false)
            },
            hasAction: { $0.id == .event("e-quillet") })
        let frames = dayLayout.strip.frames
        #expect(frames.map(\.id) == [.meeting(1), .meeting(2), .event("e-quillet"), .event("e-silparth"), .event("e-telodo")])
        #expect(frames.map(\.lane) == [0, 1, 0, 1, 0])
        #expect(dayLayout.strip.overflows.isEmpty)
        let quillet = frames.first { $0.id == .event("e-quillet") }
        let telodo = frames.first { $0.id == .event("e-telodo") }
        #expect(abs((quillet?.width ?? -1) - quilletWidth) < 0.01)
        #expect(abs((telodo?.x ?? -1)
                    - (dayLayout.axisLeading + 9 * dayLayout.strip.hourWidth)) < 0.01)
        #expect((telodo?.width ?? 0) >= rem(TodayOverviewBand.cardMinimumWidth) - 1)
        // The width the Join card asks for stands without a glyph, and with one it would
        // ask for the glyph and the gap after it more.
        #expect(TodayStripLogic.cardIdealWidth(title: "Quillet weekly sync", actionLabel: "Join",
                                               showsGlyph: true)
                == quilletWidth + rem(TranscriberTheme.fixed.glyphSmall + TranscriberTheme.fixed.spacing6))
    }

    /// A day that really needs the overflow control: three cards at one time. The control stands
    /// in the first lane at that time, so the card of that lane joins it instead of lying under
    /// it, and the card of the second lane stays clear below it.
    @Test("Three cards at one time: the first lane gives way to the overflow control at that time")
    func crowdedDayFrames() {
        let now = day(13, 35)
        let overview = TodayOverviewLogic.overview(
            meetings: [ListFixture.meeting(1, "Zorvane quarterly planning", start: day(9, 53), minutes: 25)],
            upcoming: [ListFixture.event("e-quillet", "Quillet weekly sync", start: day(14), minutes: 30),
                       ListFixture.event("e-silparth", "Silparth hiring loop", start: day(14), minutes: 45),
                       ListFixture.event("e-telodo", "Telodo roadmap sync", start: day(14), minutes: 45)],
            now: now, calendar: ListFixture.calendar)
        let dayLayout = TodayTimelineLayout.layout(
            overview: overview, now: now, recordingID: nil, viewportWidth: 880, rows: 2,
            idealWidth: { card in
                TodayStripLogic.cardIdealWidth(title: card.title,
                                               actionLabel: card.id == .event("e-quillet") ? "Join" : nil,
                                               showsGlyph: false)
            },
            hasAction: { $0.id == .event("e-quillet") })
        let silparth = dayLayout.strip.frames.first { $0.id == .event("e-silparth") }
        #expect(dayLayout.strip.frames.map(\.id) == [.meeting(1), .event("e-silparth")])
        #expect(dayLayout.strip.frames.map(\.lane) == [0, 1])
        #expect(dayLayout.strip.overflows.first?.ids == [.event("e-quillet"), .event("e-telodo")])
        #expect(abs((dayLayout.strip.overflows.first?.x ?? -1) - (silparth?.x ?? -2)) < 0.01)
    }

    /// Hidden times closer than the width of a control become one control holding them all, and
    /// a card of the first lane that would start under it joins it, while a card that starts
    /// after the control stands.
    @Test("Hidden times closer than a control merge into one, and a first lane card starting under it joins")
    func closeOverflowsMerge() {
        let item = { (id: String, at: Double, width: CGFloat) in
            TimelineStripItem(id: id, startHour: at, endHour: at + 0.4, idealWidth: width)
        }
        let layout = TimelineStripLogic.layout(
            items: [item("a", 1, 136), item("b", 1, 176), item("c", 2, 150), item("f", 2.2, 150),
                    item("e", 2.4, 150), item("g", 4, 150)],
            rows: 2, viewport: 1000, hours: 10, leastHourWidth: 72, gap: 4,
            minimumWidth: 136, maximumWidth: 176, actionMaximumWidth: 360,
            oneRowMinimumWidth: 72, barLeastWidth: 4, overflowWidth: 48)
        // An hour is 100 points: a ends its first lane at 236, b its second at 276. At 200 and
        // 220 both lanes are taken, so c and f hide 20 points apart, inside one control width.
        // At 240 the first lane is free again, still inside that control, so e joins it. G at
        // 400 starts after the control and stands.
        #expect(layout.frames.map(\.id) == ["a", "b", "g"])
        #expect(layout.overflows.count == 1)
        #expect(layout.overflows.first?.x == 200)
        #expect(layout.overflows.first?.ids == ["c", "f", "e"])
    }

    /// A clamped card keeps the parts of its second line whole: a part that does not fit leaves
    /// with the separator before it, and the start always stands.
    @Test("A clamped card's second line keeps whole parts and drops the rest")
    func fittingMetaKeepsWholeParts() {
        let parts = [TranscriberEventCardMetaPart(text: "9:53", tone: .tertiary),
                     TranscriberEventCardMetaPart(text: "·", tone: .tertiary),
                     TranscriberEventCardMetaPart(text: "25m", tone: .secondary)]
        func width(_ text: String) -> CGFloat {
            rem(TodayHeaderLogic.textWidth(text, size: 11, weight: .medium))
        }
        let gap = rem(TranscriberTheme.fixed.spacing2)
        let start = width("9:53")
        let all = start + gap + width("·") + gap + width("25m")
        #expect(TodayStripLogic.fittingMeta(parts, availableWidth: all) == parts)
        #expect(TodayStripLogic.fittingMeta(parts, availableWidth: start + gap + width("·")) == [parts[0]])
        #expect(TodayStripLogic.fittingMeta(parts, availableWidth: start) == [parts[0]])
        #expect(TodayStripLogic.fittingMeta(parts, availableWidth: 0) == [parts[0]])
    }

    /// The time of now keeps clear room beside its line: the hour label it presses leaves,
    /// and the time of now stands in every case.
    @Test("The time of now keeps its clear room and the pressed hour label leaves")
    func nowLabelKeepsItsRoom() {
        func hidden(at now: Date) -> [Int] {
            TodayTimelineLayout.layout(
                overview: overview(now: now), now: now, recordingID: nil, viewportWidth: 880, rows: 2,
                idealWidth: { _ in 160 }, hasAction: { $0.kind == .upcoming }).hiddenHourIndices
        }
        // At 84 points an hour, 13:20 stands 28 points after 13:00, inside the room the
        // two texts and the least gap need, so that hour label leaves. At 14:00 sharp the
        // hour label on the line itself leaves.
        #expect(hidden(at: day(13, 20)) == [5])
        #expect(hidden(at: day(14)) == [6])
        let layout = TodayTimelineLayout.layout(
            overview: overview(now: day(13, 35)), now: day(13, 35), recordingID: nil,
            viewportWidth: 880, rows: 2, idealWidth: { _ in 160 },
            hasAction: { $0.kind == .upcoming })
        let nowWidth = rem(TodayHeaderLogic.textWidth("13:35", size: 11, weight: .medium))
        let kept = layout.hours.indices.filter { !layout.hiddenHourIndices.contains($0) }
        for index in kept {
            let hourX = layout.axisLeading + CGFloat(index) * layout.strip.hourWidth
            let hourText = "\(Calendar.current.component(.hour, from: layout.hours[index])):00"
            let hourWidth = rem(TodayHeaderLogic.textWidth(hourText, size: 11, weight: .medium))
            let room = abs(hourX - layout.nowX) - (nowWidth + hourWidth) / 2
            #expect(room >= rem(TodayTimelineMetrics.nowLabelGap) - 0.01,
                    "the hour at \(index) keeps clear room from the time of now")
        }
    }

    /// Both ends of the held line: it starts at the leading edge of its zone, runs to the
    /// trailing edge or to the wider width a host names, and stands at the foot of the zone.
    @Test("The held line runs from the leading edge to the trailing edge at the foot of its zone")
    func heldLineEnds() {
        let zone = CGSize(width: 900, height: 9)
        let frame = TranscriberPaneDividerLogic.heldLineFrame(
            zoneSize: zone, heldLineWidth: 900, lineHeight: 2)
        #expect(frame.minX == 0 && frame.maxX == 900)
        #expect(frame.maxY == zone.height && frame.height == 2)
        let wider = TranscriberPaneDividerLogic.heldLineFrame(
            zoneSize: zone, heldLineWidth: 1000, lineHeight: 2)
        #expect(wider.minX == 0 && wider.maxX == 1000)
        let plain = TranscriberPaneDividerLogic.heldLineFrame(
            zoneSize: zone, heldLineWidth: nil, lineHeight: 2)
        #expect(plain.minX == 0 && plain.maxX == 900)
    }

    @Test("A focused edge reports its focus loss when it leaves the page")
    func edgeReportsFocusLossOnLeaving() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
        let source = try String(
            contentsOf: root.appendingPathComponent(
                "native/sources/native-app/design-system/molecules/pane-divider.swift"),
            encoding: .utf8)
        #expect(source.contains(".transcriberPersonGivenFocus(isFocused: isFocused, clearFocus: { isFocused = false }"),
                "an edge takes its given focus from the shared gate")
        let gate = try String(
            contentsOf: root.appendingPathComponent(
                "native/sources/native-app/design-system/atoms/person-given-focus.swift"),
            encoding: .utf8)
        #expect(gate.contains(".onDisappear { if isFocused { onFocusChange?(false) } }"),
                "an edge that leaves while focused must hand the arrow keys back")
    }

    @Test("An interrupted bar ends at its saved length, and a note has no bar")
    func barEnds() {
        let now = day(12)
        let interrupted = TodayCard(id: .meeting(1), kind: .live, title: "Left over", start: day(9),
                                    end: now, storedLength: 1_800)
        #expect(TodayTimelineLayout.barEndHour(interrupted, recordingID: nil, now: now, windowStart: day(8)) == 1.5)
        #expect(TodayTimelineLayout.barEndHour(interrupted, recordingID: 2, now: now, windowStart: day(8)) == 1.5)
        #expect(TodayTimelineLayout.barEndHour(interrupted, recordingID: 1, now: now, windowStart: day(8)) == 4)
        let note = TodayCard(id: .meeting(2), kind: .recorded(.noteOnly), title: "Note", start: day(9), end: day(9))
        #expect(TodayTimelineLayout.barEndHour(note, recordingID: nil, now: now, windowStart: day(8)) == nil)
        #expect(TimelineStripLogic.barWidth(startHour: 1, endHour: 1, hourWidth: 88, least: 4) == 0)
        #expect(abs(TimelineStripLogic.barWidth(startHour: 1, endHour: 1.1, hourWidth: 88, least: 4) - 8.8) < 0.01)
    }

    @Test("The edge stops snap at their midpoints, arrows clamp at the ends, and stops round trip")
    func stops() {
        let stops = TodayTimelineStop.dividerStops()
        #expect(stops.map(\.label) == ["2 rows", "1 row", "Folded"])
        #expect(TodayTimelineStop.resolved(storedRows: 2, isFolded: false) == .twoRows)
        #expect(TodayTimelineStop.resolved(storedRows: 1, isFolded: false) == .oneRow)
        #expect(TodayTimelineStop.resolved(storedRows: 1, isFolded: true) == .folded)
        #expect(TodayTimelineStop.resolved(storedRows: 9, isFolded: false) == .twoRows)
        #expect(TodayTimelineStop.twoRows.dividerIndex() == 0)
        #expect(TodayTimelineStop.stop(forDividerIndex: 2) == .folded)
        #expect(TranscriberPaneDividerLogic.nearestIndex(offset: -10, stops: stops) == 0)
        #expect(TranscriberPaneDividerLogic.nearestIndex(offset: -40, stops: stops) == 1)
        #expect(TranscriberPaneDividerLogic.nearestIndex(offset: -200, stops: stops) == 2)
        #expect(TranscriberPaneDividerLogic.moved(index: 0, by: -1, count: 3) == 0)
        #expect(TranscriberPaneDividerLogic.moved(index: 2, by: 1, count: 3) == 2)
        #expect(TranscriberPaneDividerLogic.moved(index: 1, by: 1, count: 3) == 2)
    }

    @Test("The stored row count reads two when missing or invalid, and survives a round trip")
    func storedRowsRoundTrip() throws {
        #expect(try JSONDecoder().decode(AppConfig.self, from: Data("{}".utf8)).meetingsTodayRows == 2)
        #expect(try JSONDecoder().decode(AppConfig.self, from: Data(#"{"meetings_today_rows":1}"#.utf8)).meetingsTodayRows == 1)
        #expect(try JSONDecoder().decode(AppConfig.self, from: Data(#"{"meetings_today_rows":7}"#.utf8)).meetingsTodayRows == 2)
        var config = AppConfig()
        config.meetingsTodayRows = 1
        config.meetingsTodayFolded = true
        let saved = try JSONEncoder().encode(config)
        let read = try JSONDecoder().decode(AppConfig.self, from: saved)
        #expect(read.meetingsTodayRows == 1)
        #expect(read.meetingsTodayFolded)
    }
}

// Extends the process-wide zoom suite and so shares its opt-in gate.
extension TranscriberZoomGlobalTests {
    @Test("At the 620 pane the head picks the same form at 100 and 150 percent, the date among it")
    func headerFormFollowsPaneWidth() async throws {
        defer { setGlobalZoom(.actualSize) }
        let now = try #require(Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 15, hour: 10, minute: 30)))
        let meetings = [todayMeeting(1, "Quillet standup", at: now.addingTimeInterval(-9_000), minutes: 30, status: .recording),
                        todayMeeting(2, "Vantor budget review", at: now.addingTimeInterval(-5_400), minutes: 30, status: .processing),
                        todayMeeting(3, "Design handover", at: now.addingTimeInterval(-3_600), minutes: 30, status: .failed)]
        let overview = TodayOverviewLogic.overview(meetings: meetings,
                                                   upcoming: [todayEvent("Fixture review", at: now.addingTimeInterval(1_800))],
                                                   now: now, calendar: .current)
        let date = overview.day.formatted(.dateTime.weekday(.wide).day().month(.wide))
        var forms: [[Bool]] = []
        for step in [TranscriberZoomStep.percent100, .percent150] {
            setGlobalZoom(step)
            let probe = RenderedViewProbe(todayBand(overview, now: now), width: rem(620), height: rem(300))
            defer { probe.close() }
            await probe.settle()
            forms.append([probe.strings.contains(date),
                          probe.strings.contains { $0.contains(MeetingsCopy.TodayOverview.upcomingCount(1)) }])
        }
        #expect(forms == [[true, true], [true, true]])
    }

    @Test("At the 620 pane the head keeps the date and tomorrow's time, however long the meeting's name",
          arguments: ["Quillet weekly sync",
                      "Quarterly planning review with the whole Vantor launch group and its partners"])
    func headerNamesTomorrow(title: String) async throws {
        defer { setGlobalZoom(.actualSize) }
        // A fixed day, so the date beside the line is as wide on every run.
        let now = try #require(Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 15, hour: 12)))
        let start = try #require(Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 16, hour: 9, minute: 30)))
        let meetings = [todayMeeting(1, "Vantor budget review", at: now.addingTimeInterval(-9_000), minutes: 30, status: .processing),
                        todayMeeting(2, "Design handover", at: now.addingTimeInterval(-3_600), minutes: 30, status: .completed)]
        let overview = TodayOverviewLogic.overview(meetings: meetings, upcoming: [todayEvent(title, at: start)],
                                                   now: now, calendar: .current)
        let next = try #require(overview.next)
        #expect(next.title == title)
        #expect(next.time.hasPrefix(", " + MeetingsCopy.TodayOverview.tomorrowWord + " "))
        let day = overview.day.formatted(.dateTime.weekday(.wide).day().month(.wide))
        for step in [TranscriberZoomStep.percent100, .percent150] {
            setGlobalZoom(step)
            let probe = RenderedViewProbe(todayBand(overview, now: now), width: rem(620), height: rem(300))
            defer { probe.close() }
            await probe.settle()
            #expect(probe.strings.contains(day), "\(step.rawValue)%")
            let line = try #require(probe.nodes.first { ($0.label ?? "").hasSuffix(next.line) }).frame
            let head = try #require(probe.nodes.first { ($0.value ?? $0.label) == day }).frame
            #expect(abs(line.midY - head.midY) <= rem(4), "\(step.rawValue)%: the line stands beside the date")
            #expect(line.maxX <= probe.window.frame.maxX, "\(step.rawValue)%: \(line)")
        }
    }

    @Test("At the 620 pane the folded header keeps its long title and every control inside the pane")
    func foldedHeaderFitsAt620Pane() async throws {
        setGlobalZoom(.percent150)
        defer { setGlobalZoom(.actualSize) }
        let now = try #require(Calendar.current.date(bySettingHour: 10, minute: 0, second: 0, of: Date()))
        let title = "Quarterly planning review with the whole Vantor launch group and its partners"
        let overview = TodayOverviewLogic.overview(meetings: [], upcoming: [todayEvent(title, at: now.addingTimeInterval(1_800))],
                                                   now: now, calendar: .current)
        let models = MeetingModelMenu(
            scope: .upcomingEvent, final: .mistral, live: .off, hasOwnChoice: true,
            defaultFinal: .local(.parakeetMultilingual), defaultLive: .off,
            finalOptions: MeetingModelCatalog.finalOptions(compatible: [.parakeetMultilingual],
                                                           isDownloaded: { _ in true }, mistral: .ready, languages: []),
            liveOptions: MeetingModelCatalog.liveOptions(availableIDs: [], finalModelHasPreview: true,
                                                         mistral: .ready, languages: []),
            needsConsent: false)
        let probe = RenderedViewProbe(todayBand(overview, now: now, folded: true, foldedModels: models),
                                      width: rem(620), height: rem(300))
        defer { probe.close() }
        await probe.settle()

        // The folded header reads Next, so the words Up next stand nowhere.
        #expect(!probe.strings.contains { $0.hasPrefix(MeetingsCopy.TodayLine.upNext) })
        let name = try #require(probe.nodes.first { $0.label == title || $0.value == title }).frame
        let join = try #require(probe.nodes.first { $0.role == "AXButton" && $0.label?.contains("Join & transcribe") == true }).frame
        let fold = try #require(probe.node(label: TodayFinishedGroupLogic.foldTitle(isFolded: true))).frame
        #expect(name.width >= rem(FolderBrowserTodayLine.titleFloor) - 1)
        #expect(join.maxX <= probe.window.frame.maxX + 1, "Join stands inside the pane")
        #expect(fold.minX >= join.maxX - 1, "the caret stands after Join")
        #expect(fold.maxX <= probe.window.frame.maxX + 1)
        // Both glyph menus stand before Join, their modes in words to VoiceOver.
        #expect(probe.nodes.contains { ($0.label ?? "").contains(MeetingsCopy.TodayLine.captureMode) })
        #expect(probe.nodes.contains { ($0.label ?? "").contains("Transcription models") })
        let capture = try #require(probe.nodes.first {
            ($0.label ?? "").contains(MeetingsCopy.TodayLine.captureMode)
        }).frame
        let model = try #require(probe.nodes.first { ($0.label ?? "").contains("Transcription models") }).frame
        #expect(capture.maxX <= join.minX + 1 && model.maxX <= join.minX + 1, "the glyph menus stand before Join")
    }

    @Test("At 150 percent the band is one row of cards and the list keeps more than half of the page")
    func todayBandHeights() async throws {
        setGlobalZoom(.actualSize)
        defer { setGlobalZoom(.actualSize) }
        for step in [TranscriberZoomStep.percent100, .percent150] {
            setGlobalZoom(step)
            for count in [1, 3, 12] {
                let page = try TodayBandPage([.init(title: "Done", minutesAgo: 180), .init(title: "Working", minutesAgo: 90, status: .processing)],
                                             events: (1...count).map { "Event \($0)" },
                                             size: step == .percent150 ? TodayBandPage.zoomed : TodayBandPage.wide, view: nil)
                defer { page.close() }
                #expect(await page.reaches { page.card("Working") != nil })
                #expect(page.bandHeight <= rem(step == .percent150 ? 146 : 250), "\(step.rawValue)% with \(count) events: \(page.bandHeight)")
                #expect(page.roomBelow >= page.host.bounds.height * 0.5, "\(step.rawValue)% with \(count) events: \(page.roomBelow)")
            }
        }
    }

    @Test("At 150 percent the Icons view keeps its folders and the fold button of the band inside the window")
    func todayBandIconsZoomed() async throws {
        setGlobalZoom(.percent150)
        defer { setGlobalZoom(.actualSize) }
        let page = try TodayBandPage.manyFolders(size: TodayBandPage.zoomed)
        defer { page.close() }
        #expect(await page.reaches { page.foldButton != nil })
        #expect((1...8).allSatisfy { index in page.nodes.contains { $0.label?.hasPrefix("Folder \(index)") == true } })
        #expect(page.outside == [])
        #expect(await page.key(.shortcut(MeetingsBottomEdge.deleteShortcut)) == false)
    }

    @Test("At 150 percent in the 1225 by 800 window the band answers its keys, and one click opens a meeting")
    func todayBandActionsZoomed() async throws {
        setGlobalZoom(.percent150)
        defer { setGlobalZoom(.actualSize) }
        let page = try TodayBandPage([.init(title: "Working", minutesAgo: 90, status: .processing)], events: ["Review"],
                                     size: TodayBandPage.zoomed, view: nil) { _ = $0.createFolder(name: "Target folder") }
        defer { page.close() }
        try await page.checkEventKeys("Review")
        try await page.click("Review")
        #expect(page.controller.appState.meetingsNavigationState == .browser)
        try await page.click("Working")
        #expect(page.controller.appState.meetingsNavigationState == .document(try #require(page.ids["Working"])))
    }

    @Test("At 150 percent the head keeps the date in a 1225 and a 1410 point window",
          arguments: [TodayBandPage.zoomed, TodayBandPage.zoomedWide], [true, false])
    func headerKeepsDate(size: CGSize, comingUp: Bool) async throws {
        setGlobalZoom(.percent150)
        defer { setGlobalZoom(.actualSize) }
        let page = try TodayBandPage([.init(title: "Done", minutesAgo: 180),
                                      .init(title: "Working", minutesAgo: 90, status: .processing),
                                      .init(title: "Live one", minutesAgo: 20, status: .recording)],
                                     events: comingUp ? ["First", "Second", "Third"] : [], size: size, view: nil)
        defer { page.close() }
        #expect(await page.reaches { page.card("Working") != nil })
        if comingUp { page.record("Live one") }
        let day = page.now.formatted(.dateTime.weekday(.wide).day().month(.wide))
        #expect(await page.reaches { page.bandLabels.contains(day) }, "\(day) on \(size)")
        // The cards scroll sideways, so an event card may wait past the edge. Nothing else may.
        #expect(page.outside.filter { !$0.contains(MeetingsCopy.TodayOverview.comingUp) } == [])
        // The hint may leave for the date, the key it names does not.
        if comingUp { #expect(await page.key(.shortcut(MeetingsBottomEdge.todayShortcut))) }
    }

    @Test("At 150 percent the upcoming card stands whole where it starts, and its Join stands in the header, and the list keeps half of the short page")
    func upcomingFooterStaysInItsColumn() async throws {
        setGlobalZoom(.percent150)
        defer { setGlobalZoom(.actualSize) }
        // In one row the Join leaves the card face for the header, with its label and icon whole.
        for size in [TodayBandPage.zoomed, TodayBandPage.zoomedWide] {
            let page = try TodayBandPage([.init(title: "Done", minutesAgo: 180),
                                          .init(title: "Working", minutesAgo: 90, status: .processing)],
                                         events: ["Review", "Planning", "Handover"], size: size, view: nil)
            defer { page.close() }
            #expect(await page.reaches { page.card("Review") != nil })
            let card = TodayBandPage.frame(try #require(page.card("Review")))
            #expect(card.width >= rem(TodayTimelineMetrics.oneRowMinimumWidth) - 1, "\(card) on \(size)")
            #expect(card.maxX <= page.probe.window.frame.maxX + 1, "\(card) on \(size)")
            #expect(page.outside.filter { !$0.contains(MeetingsCopy.TodayOverview.comingUp) } == [],
                    "\(size)")
            #expect(page.button("Join & transcribe") != nil || page.bandLabels.contains { $0.contains("Join") }, "\(size)")
            #expect(page.bandHeight <= rem(146), "\(size): \(page.bandHeight)")
            #expect(page.roomBelow >= page.host.bounds.height * 0.5, "\(size): \(page.roomBelow)")
        }
    }

    @Test("At 150 percent the first meeting row of a 1225 by 800 window starts high enough under the band")
    func firstRowZoomed() async throws {
        setGlobalZoom(.percent150)
        defer { setGlobalZoom(.actualSize) }
        // The window keeps 58 points above the page at this zoom, and the day may take the list
        // no lower than 430 points of the window.
        let top = try await TodayBandPage.firstRowTop(size: TodayBandPage.zoomed)
        #expect(top <= 430 - 58, "the first row starts at \(top) of the page")
    }

    @Test("Folded on the 620 pane while a meeting records, Join only stays on the line of the title")
    func foldedHeaderStaysOneRow() async throws {
        setGlobalZoom(.percent150)
        defer { setGlobalZoom(.actualSize) }
        let title = "Quillet weekly sync"
        let page = try TodayBandPage([.init(title: "Done", minutesAgo: 180), .init(title: "Live", minutesAgo: 20, status: .recording)],
                                     events: [title, "Second", "Third"], size: TodayBandPage.zoomed) {
            $0.updateConfig { $0.meetingsTodayFolded = true }
        }
        defer { page.close() }
        page.record("Live")
        #expect(await page.reaches { page.button("Join only") != nil || page.bandLabels.contains { $0.contains("Join only") } })
        await page.settle()
        let name = TodayBandPage.frame(try #require(page.bandNodes.first { $0.label == title || $0.value == title }))
        let join = TodayBandPage.frame(try #require(page.bandNodes.first { $0.role == "AXButton" && $0.label?.contains("Join only") == true }))
        #expect(abs(name.midY - join.midY) <= rem(4), "the title and Join stand on one row")
        #expect(name.width >= rem(FolderBrowserTodayLine.titleFloor) - 1)
        #expect(!page.bandLabels.contains { $0.hasPrefix(MeetingsCopy.TodayLine.upNext) })
        #expect(page.outside == [])
        // The list may start one text line lower than on a quiet page, for the recording sentence.
        let top = page.probe.window.frame.maxY - TodayBandPage.frame(try #require(page.row("Live"))).maxY
        #expect(top <= 315 - 58, "the first row starts at \(top) of the page")
    }

    @Test("Folded on the 620 pane, the folded header keeps every control inside the page")
    func foldedHeaderFitsZoomed() async throws {
        setGlobalZoom(.percent150)
        defer { setGlobalZoom(.actualSize) }
        let page = try TodayBandPage([.init(title: "Done", minutesAgo: 60)],
                                     events: ["Quarterly planning review", "Second"],
                                     size: TodayBandPage.zoomed, view: nil) { $0.updateConfig { $0.meetingsTodayFolded = true } }
        defer { page.close() }
        #expect(await page.reaches { page.bandLabels.contains("Quarterly planning review") })
        #expect(page.bandLabels.contains(MeetingsCopy.Shared.today))
        #expect(!page.bandLabels.contains { $0.hasPrefix(MeetingsCopy.TodayLine.upNext) })
        #expect(page.button("Join & transcribe") != nil)
        #expect(page.outside == [])
    }
}
