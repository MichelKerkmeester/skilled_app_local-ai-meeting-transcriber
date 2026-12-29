// ───────────────────────────────────────────────────────────────
// MODULE: Speed Walk
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import CoreGraphics
import Foundation
import QuartzCore
import SwiftUI
import TranscriberCore

// MARK: - 1. ENTRY

struct SpeedWalkError: Error, CustomStringConvertible {
    let description: String

    init(_ message: String) {
        description = message
    }
}

/// Runs the hidden release walk when the speed script launches the app with `TRANSCRIBER_SPEED_MODE`.
/// Normal app launches take no part of this path and create no speed window.
@MainActor
enum SpeedWalk {
    static var isRequested: Bool {
        ProcessInfo.processInfo.environment["TRANSCRIBER_SPEED_MODE"] != nil
    }

    static func run() {
        let app = NSApplication.shared
        app.setActivationPolicy(.prohibited)
        Task { @MainActor in
            do {
                try await SpeedWalker().run()
                exit(0)
            } catch {
                FileHandle.standardError.write(Data("speed-walk: \(error)\n".utf8))
                exit(1)
            }
        }
        app.run()
    }
}

// MARK: - 2. CREDENTIALS

/// Keeps the invented home free of the login Keychain and the real settings file.
private final class SpeedCredentialVault: CredentialVault, @unchecked Sendable {
    private let lock = NSLock()
    private var values: [String: Data] = [:]

    func read(_ account: String) throws -> Data? {
        lock.lock()
        defer { lock.unlock() }
        return values[account]
    }

    func write(_ data: Data, account: String) throws {
        lock.lock()
        defer { lock.unlock() }
        values[account] = data
    }

    func remove(_ account: String) throws {
        lock.lock()
        defer { lock.unlock() }
        values.removeValue(forKey: account)
    }
}

// MARK: - 3. RESULT SHAPES

private struct FixtureSummary: Codable {
    let meetings: Int
    let folders: Int
    let dictations: Int
    let chats: Int
    let longChatTurns: Int
    let longestTranscriptCharacters: Int

    enum CodingKeys: String, CodingKey {
        case meetings, folders, dictations, chats
        case longChatTurns = "long_chat_turns"
        case longestTranscriptCharacters = "longest_transcript_characters"
    }
}

private struct SettingsSummary: Codable {
    let zoomPercent: Int
    let windowWidth: Int
    let windowHeight: Int
    let meetingsView: String
    let chatHistoryOpen: Bool

    enum CodingKeys: String, CodingKey {
        case zoomPercent = "zoom_percent"
        case windowWidth = "window_width"
        case windowHeight = "window_height"
        case meetingsView = "meetings_view"
        case chatHistoryOpen = "chat_history_open"
    }
}

private struct HiddenSummary: Codable {
    let visibleWindowsOnScreen: Int
    let windowVisible: Bool
    let appActive: Bool
    let frontmostIsSelf: Bool
    let frontmostBundleBefore: String
    let frontmostBundleAfter: String
    let pointerBefore: [Double]
    let pointerAfter: [Double]
    let pointerMoved: Bool

    enum CodingKeys: String, CodingKey {
        case visibleWindowsOnScreen = "visible_windows_on_screen"
        case windowVisible = "window_visible"
        case appActive = "app_active"
        case frontmostIsSelf = "frontmost_is_self"
        case frontmostBundleBefore = "frontmost_bundle_before"
        case frontmostBundleAfter = "frontmost_bundle_after"
        case pointerBefore = "pointer_before"
        case pointerAfter = "pointer_after"
        case pointerMoved = "pointer_moved"
    }
}

private struct MissedFrames: Codable {
    let median: Int
    let p95: Int
    let worst: Int
}

private struct ActionResult: Codable {
    let name: String
    let goalMs: Double
    let visibleGoalMs: Double
    let medianMs: Double
    let p95Ms: Double
    let worstMs: Double
    let medianFrames: Int
    let p95Frames: Int
    let worstFrames: Int
    let missed60: MissedFrames
    let missed144: MissedFrames
    let firstFrameMedianMs: Double
    let firstFrameP95Ms: Double
    let firstFrameWorstMs: Double
    let firstFrameMedianFrames: Int
    let firstFrameP95Frames: Int
    let firstFrameWorstFrames: Int
    let firstFrameMissed60: MissedFrames
    let firstFrameMissed144: MissedFrames
    let samples: Int

    enum CodingKeys: String, CodingKey {
        case name, samples
        case goalMs = "goal_ms"
        case visibleGoalMs = "visible_goal_ms"
        case medianMs = "median_ms"
        case p95Ms = "p95_ms"
        case worstMs = "worst_ms"
        case medianFrames = "median_frames"
        case p95Frames = "p95_frames"
        case worstFrames = "worst_frames"
        case missed60 = "missed_60"
        case missed144 = "missed_144"
        case firstFrameMedianMs = "first_frame_median_ms"
        case firstFrameP95Ms = "first_frame_p95_ms"
        case firstFrameWorstMs = "first_frame_worst_ms"
        case firstFrameMedianFrames = "first_frame_median_frames"
        case firstFrameP95Frames = "first_frame_p95_frames"
        case firstFrameWorstFrames = "first_frame_worst_frames"
        case firstFrameMissed60 = "first_frame_missed_60"
        case firstFrameMissed144 = "first_frame_missed_144"
    }
}

private struct WalkResult: Codable {
    let mode: String
    let iterations: Int
    let displayHz: Double
    let frameMs: Double
    let fixture: FixtureSummary
    let settings: SettingsSummary
    let hidden: HiddenSummary
    let actions: [ActionResult]

    enum CodingKeys: String, CodingKey {
        case mode, iterations, fixture, settings, hidden, actions
        case displayHz = "display_hz"
        case frameMs = "frame_ms"
    }
}

private struct ProfileResult: Codable {
    let action: String
    let iterations: Int
    let seconds: Double
}

// MARK: - 4. WALKER

@MainActor
private final class SpeedWalker {
    private var home: URL!
    private var support: URL!
    private var controller: TranscriberController!
    private var store: DictationStore!
    private var window: NSWindow!
    private var host: NSHostingView<AnyView>!
    private var folders: [Int64] = []
    private var subfolders: [Int64] = []
    private var meetings: [Int64] = []
    private var longest: Int64 = 0
    private var middle: Int64 = 0
    private var firstChatID: UUID!
    private var longChatID: UUID!
    private var chatCoordinator: MeetingChatCoordinator!
    private let sidebarStore = TranscriberPanelWidthStore.live
    private var originalSidebarWidth: CGFloat?
    private var searchEditor: NSTextView?
    private var displayHz: Double = 60
    private var frameMs: Double = 1000.0 / 60.0
    private var frontmostBefore = ""
    private var pointerBefore = NSPoint.zero
    private var resultURL: URL?
    private var checkpointDir: URL?
    private var iterations = 30
    private var idleMinutes = 0.0
    private var mode = "walk"
    private var searchProbe = SearchProbeState()

    private struct SearchProbeState {
        var query = ""
        var trimmed = ""
        var rows = 0
        var matchIDs: [String] = []
        var countsTotal = 0
        var landed = true
    }

    private var state: AppState { controller.appState }

    func run() async throws {
        let environment = ProcessInfo.processInfo.environment
        mode = environment["TRANSCRIBER_SPEED_MODE"] ?? "walk"
        guard mode == "walk" || mode == "profile" else {
            throw SpeedWalkError("unknown TRANSCRIBER_SPEED_MODE \(mode)")
        }
        guard let homePath = environment["TRANSCRIBER_SPEED_HOME"], !homePath.isEmpty else {
            throw SpeedWalkError("TRANSCRIBER_SPEED_HOME is missing")
        }
        let expectedHome = URL(fileURLWithPath: homePath, isDirectory: true).resolvingSymlinksInPath()
        let actualHome = URL(fileURLWithPath: NSHomeDirectory(), isDirectory: true).resolvingSymlinksInPath()
        let userHome = FileManager.default.homeDirectoryForCurrentUser.resolvingSymlinksInPath()
        guard actualHome.path == expectedHome.path, userHome.path == expectedHome.path else {
            throw SpeedWalkError("the speed app is not in its own home")
        }
        let supportRoot = TranscriberPaths.applicationSupportRoot.resolvingSymlinksInPath()
        guard supportRoot.path.hasPrefix(expectedHome.path) else {
            throw SpeedWalkError("the app support folder is outside the speed home")
        }
        home = expectedHome
        support = AppIdentity.supportDirectoryURL
        guard support.resolvingSymlinksInPath().path.hasPrefix(expectedHome.path) else {
            throw SpeedWalkError("the support folder is outside the speed home")
        }
        resultURL = environment["TRANSCRIBER_SPEED_RESULT"].map { URL(fileURLWithPath: $0) }
        checkpointDir = environment["TRANSCRIBER_SPEED_CHECKPOINT_DIR"].map {
            URL(fileURLWithPath: $0, isDirectory: true)
        }
        iterations = max(1, Int(environment["TRANSCRIBER_SPEED_ITERATIONS"] ?? "30") ?? 30)
        idleMinutes = max(0, Double(environment["TRANSCRIBER_SPEED_IDLE_MINUTES"] ?? "0") ?? 0)
        displayHz = Double(max(60, NSScreen.main?.maximumFramesPerSecond ?? 60))
        frameMs = 1000.0 / displayHz
        SpeedMarks.frameMilliseconds = frameMs
        Self.setPreferencesForThisProcess()
        guard TranscriberTheme.zoom.step == .percent150 else {
            throw SpeedWalkError("the invented zoom preference did not take")
        }
        frontmostBefore = NSWorkspace.shared.frontmostApplication?.bundleIdentifier ?? ""
        pointerBefore = NSEvent.mouseLocation
        try prepare()
        try await settle(1_500)
        controller.syncAppState()
        draw()
        try await settle(1_500)
        chatCoordinator = controller.meetingChatCoordinator
        chatCoordinator.reload()
        try await settle(500)
        originalSidebarWidth = sidebarStore.storedWidth(panel: TranscriberPanelWidthID.sidebar)
        _ = try hiddenSummary()
        if mode == "profile" {
            try await profile(environment: environment)
            return
        }
        try await checkpoint("start")
        var measured: [(SpeedAction, [SpeedSample])] = []
        for action in SpeedAction.allCases + SpeedAction.widenedCases {
            let samples = try await walk(action)
            try await finish(action)
            measured.append((action, samples))
        }
        try await checkpoint("after_walk")
        try await openAndCloseFifty()
        try await checkpoint("after_50_meetings")
        if idleMinutes > 0 {
            try await sleep(seconds: idleMinutes * 60)
            try await checkpoint("after_idle")
        }
        let hidden = try hiddenSummary()
        try writeResult(measured, hidden: hidden)
    }

    private static func setPreferencesForThisProcess() {
        var values = UserDefaults.standard.volatileDomain(forName: UserDefaults.argumentDomain)
        values[TranscriberZoom.preferenceKey] = TranscriberZoomStep.percent150.rawValue
        values[MeetingsFolderBrowserMemory.storageKey] =
            #"{"defaults":{"iconSize":"medium","sort":{"key":"lastMeeting","ascending":false}},"folders":{"all":{"pickedView":"list","sort":{"key":"lastMeeting","ascending":false},"iconSize":"medium"}}}"#
        values[MeetingsFolderBrowserMemory.storageKey + ".responsive"] = true
        values[ChatPageLayoutPlan.startHistoryOpenKey] = true
        UserDefaults.standard.setVolatileDomain(values, forName: UserDefaults.argumentDomain)
    }

// MARK: - 5. FIXTURE

    private func prepare() throws {
        try FileManager.default.createDirectory(at: support, withIntermediateDirectories: true)
        let runtime = try RuntimePaths.resolve()
        AppFonts.registerIfNeeded(runtime: runtime)
        let store = DictationStore(databaseURL: support.appendingPathComponent("transcriber.db"))
        try store.migrateIfNeeded()
        self.store = store
        for index in 0..<8 {
            folders.append(try store.createFolder(name: "Invented folder \(index + 1)"))
        }
        for index in 0..<32 {
            subfolders.append(try store.createFolder(
                name: "Invented subfolder \(index + 1)",
                parentID: folders[index % folders.count]
            ))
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
                micAudioPath: nil, systemAudioPath: nil,
                savedRecordingPath: nil, folderID: folderID
            )
            meetings.append(id)
            if index % 2 == 0 {
                try store.attachMeetingParticipant(
                    meetingID: id,
                    participant: MeetingParticipantDraft(
                        participantIdentifier: "manual:\(index % people.count)",
                        displayName: people[index % people.count]
                    )
                )
            }
        }
        for index in 0..<240 {
            let when = start.addingTimeInterval(-Double(index) * 1_800)
            try store.insertDictation(
                text: "Invented dictation \(index) about the agenda and the plan for the week ahead, "
                    + "with a second sentence to wrap.",
                durationSeconds: 12, startedAt: when, endedAt: when.addingTimeInterval(12)
            )
        }
        longest = meetings[0]
        middle = meetings[160]
        MainThreadReads.shared.keep(store.resolvedDatabaseURL)

        let configStore = ConfigStore(supportDirectory: support, vault: SpeedCredentialVault())
        var config = AppConfig()
        config.hasCompletedOnboarding = true
        config.meetingHookEnabled = false
        config.autoExportMarkdownEnabled = false
        config.iCloudSyncEnabled = false
        _ = configStore.save(config)
        let controller = TranscriberController(
            runtime: runtime, dictationStore: store, configStore: configStore,
            downloadedBackendOptions: { [] }
        )
        controller.calendarReader = CalendarReader(
            availableCalendars: { [] }, upcomingEvents: { _, _, _, _ in [] }
        )
        controller.calendarAccountStore = CalendarAccountStore(defaults: nil, initialAccounts: [])
        controller.calendarWriteConsentStore = CalendarWriteConsentStore(defaults: nil)
        self.controller = controller

        let chats = MeetingChatStore(databaseURL: store.resolvedDatabaseURL)
        for index in 0..<200 {
            let session = try chats.createSession(
                scope: .init(selection: .meetings([meetings[index % meetings.count]])),
                title: "Invented chat \(index + 1)"
            )
            if index == 0 { firstChatID = session.id }
        }
        let longSession = try chats.createSession(
            scope: .init(selection: .meetings([meetings[0]])), title: "Invented long chat"
        )
        longChatID = longSession.id
        for ordinal in 0..<40 {
            let turn = try chats.beginTurn(
                sessionID: longSession.id,
                question: "Invented question \(ordinal + 1) about the agenda",
                scope: longSession.scope, provider: "test", model: "test"
            )
            let answer = String(repeating: "An invented answer sentence about the agenda and the plan. ",
                                count: 12)
            _ = try chats.finishTurn(
                turnID: turn.id, answer: answer, citations: [], dependencies: [],
                attemptID: turn.attemptID
            )
        }
        try chats.updateSession(id: longSession.id, title: "Invented long chat", scope: nil)

        let size = NSSize(width: 2160, height: 1269)
        host = NSHostingView(rootView: AnyView(
            DashboardRootView(
                appState: controller.appState, controller: controller,
                sidebarPresentation: Self.makeSidebarPresentation()
            )
        ))
        host.frame = NSRect(origin: .zero, size: size)
        window = NSWindow(
            contentRect: NSRect(origin: NSPoint(x: -100_000, y: -100_000), size: size),
            styleMask: [.titled, .resizable, .fullSizeContentView],
            backing: .buffered, defer: false
        )
        window.isReleasedWhenClosed = false
        window.appearance = NSAppearance(named: .darkAqua)
        window.contentView = host
        window.setFrameOrigin(NSPoint(x: -100_000, y: -100_000))
        BrowserSearch.observer = { [weak self] query, trimmed, rows, ids, counts, landed in
            guard let self else { return }
            self.searchProbe = SearchProbeState(
                query: query, trimmed: trimmed, rows: rows, matchIDs: ids,
                countsTotal: counts, landed: landed)
        }
    }

    private static func makeSidebarPresentation() -> DashboardSidebarPresentation {
        let suite = "transcriber-speed-sidebar"
        let defaults = UserDefaults(suiteName: suite) ?? .standard
        defaults.removePersistentDomain(forName: suite)
        return DashboardSidebarPresentation(store: defaults)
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

    private func draw() {
        host.layoutSubtreeIfNeeded()
        window.displayIfNeeded()
        CATransaction.flush()
    }

    private func settle(_ milliseconds: Int) async throws {
        try await Task.sleep(for: .milliseconds(milliseconds))
    }

    private func sleep(seconds: Double) async throws {
        let total = max(0, seconds)
        var remaining = total
        while remaining > 0 {
            let slice = min(remaining, 1)
            try await Task.sleep(for: .milliseconds(Int(slice * 1000)))
            remaining -= slice
        }
    }

    private func views(_ view: NSView) -> [NSView] {
        [view] + view.subviews.flatMap(views)
    }

    private func resizeWindow(width: CGFloat) {
        window.setFrame(
            NSRect(x: window.frame.minX, y: window.frame.minY,
                   width: width, height: window.frame.height),
            display: false
        )
    }

// MARK: - 6. ACTIONS

    private func walk(_ action: SpeedAction) async throws -> [SpeedSample] {
        if action.isOnePointStep { return try await walkOnePointSteps(action) }
        var samples: [SpeedSample] = []
        for index in 0..<iterations {
            try await reset(action, index: index)
            draw()
            try await settle(180)
            try await prepareStep(action, index: index)
            SpeedMarks.begin(action)
            try await perform(action, index: index)
            try await waitUntil("\(action.rawValue) result") {
                self.resultReached(action, index: index)
            }
            draw()
            _ = SpeedMarks.firstFrame()
            if !readyReached(action, index: index) {
                try await waitUntil("\(action.rawValue) ready") {
                    self.readyReached(action, index: index)
                }
                draw()
            }
            guard let sample = SpeedMarks.ready() else {
                throw SpeedWalkError("no speed sample for \(action.rawValue)")
            }
            samples.append(sample)
        }
        return samples
    }

    private func reset(_ action: SpeedAction, index: Int) async throws {
        switch action {
        case .goToMeetings:
            state.selectedTab = .people
        case .backToList:
            controller.showMeetingsHome()
            draw()
            try await settle(80)
            controller.showMeetingDocument(id: middle)
        case .openFolder, .openMeeting, .openLongestMeeting, .letterInListSearch, .searchBurst,
             .dragPanelEdgeStep, .dragPanelEdgeSteps, .resizeWindowStep, .resizeWindowSteps:
            controller.showMeetingsHome()
            if action == .dragPanelEdgeStep || action == .dragPanelEdgeSteps {
                sidebarStore.setWidth(240, panel: TranscriberPanelWidthID.sidebar)
            }
            if action == .resizeWindowStep || action == .resizeWindowSteps {
                resizeWindow(width: 2160)
            }
        case .openChat:
            state.selectedTab = .meetings
            controller.syncAppState()
        case .openLongChat:
            if state.selectedTab != .meetingChat {
                controller.showMeetingChatIndex()
                draw()
                try await settle(120)
            }
            chatCoordinator.selectChat(id: firstChatID)
        }
    }

    private func prepareStep(_ action: SpeedAction, index: Int) async throws {
        switch action {
        case .openLongChat:
            try await waitUntil("first chat ready") {
                self.chatCoordinator.turnsSessionID == self.firstChatID
            }
        case .letterInListSearch, .searchBurst:
            guard let field = views(host).compactMap({ $0 as? NSTextField })
                .first(where: { $0.isEditable }) else {
                throw SpeedWalkError("the list search field is missing")
            }
            window.makeFirstResponder(field)
            try await settle(30)
            guard let editor = window.firstResponder as? NSTextView else {
                throw SpeedWalkError("the list search editor is missing")
            }
            editor.selectAll(nil)
            editor.insertText("", replacementRange: editor.selectedRange())
            searchEditor = editor
            try await settle(100)
        default:
            break
        }
    }

    private func perform(_ action: SpeedAction, index: Int) async throws {
        switch action {
        case .goToMeetings:
            controller.showMeetingsHome()
        case .backToList:
            controller.stepPage(forward: false)
        case .openFolder:
            controller.openFolderBrowser(.folder(folders[index % 2]))
        case .openMeeting:
            controller.showMeetingDocument(id: middle)
        case .openLongestMeeting:
            controller.showMeetingDocument(id: longest)
        case .openChat:
            controller.showMeetingChatIndex()
        case .openLongChat:
            chatCoordinator.selectChat(id: longChatID)
        case .letterInListSearch:
            guard let editor = searchEditor else {
                throw SpeedWalkError("the list search editor is missing")
            }
            let letters = Array("agenda")
            let letter = String(letters[index % letters.count])
            editor.insertText(letter, replacementRange: editor.selectedRange())
        case .searchBurst:
            guard let editor = searchEditor else {
                throw SpeedWalkError("the list search editor is missing")
            }
            for letter in "invent" {
                editor.insertText(String(letter), replacementRange: editor.selectedRange())
            }
        case .dragPanelEdgeStep:
            let target: CGFloat = index % 2 == 0 ? 180 : 300
            sidebarStore.setWidth(target, panel: TranscriberPanelWidthID.sidebar)
        case .dragPanelEdgeSteps:
            sidebarStore.setWidth(dragStepTarget(0), panel: TranscriberPanelWidthID.sidebar)
        case .resizeWindowStep:
            let target = 2160 - CGFloat((index % 4) + 1) * 160
            resizeWindow(width: target)
        case .resizeWindowSteps:
            resizeWindow(width: resizeStepTarget(0))
        }
    }

    private func dragStepTarget(_ step: Int) -> CGFloat {
        240 - CGFloat(step + 1)
    }

    private func resizeStepTarget(_ step: Int) -> CGFloat {
        2160 - CGFloat(step + 1)
    }

    private func walkOnePointSteps(_ action: SpeedAction) async throws -> [SpeedSample] {
        var samples: [SpeedSample] = []
        for index in 0..<iterations {
            try await reset(action, index: index)
            draw()
            try await settle(180)
            for step in 0..<20 {
                SpeedMarks.begin(action)
                if action == .dragPanelEdgeSteps {
                    sidebarStore.setWidth(dragStepTarget(step), panel: TranscriberPanelWidthID.sidebar)
                } else {
                    resizeWindow(width: resizeStepTarget(step))
                }
                try await waitUntil("\(action.rawValue) result") {
                    self.resultReached(action, index: index, step: step)
                }
                draw()
                _ = SpeedMarks.firstFrame()
                if !readyReached(action, index: index, step: step) {
                    try await waitUntil("\(action.rawValue) ready") {
                        self.readyReached(action, index: index, step: step)
                    }
                    draw()
                }
                guard let sample = SpeedMarks.ready() else {
                    throw SpeedWalkError("no speed sample for \(action.rawValue)")
                }
                samples.append(sample)
            }
            try await finish(action)
        }
        return samples
    }

    private func expectedLetter(_ index: Int) -> String {
        let letters = Array("agenda")
        return String(letters[index % letters.count])
    }

    private func resultReached(_ action: SpeedAction, index: Int, step: Int = 0) -> Bool {
        switch action {
        case .goToMeetings:
            return state.selectedTab == .meetings && state.meetingsNavigationState == .folders
        case .backToList:
            return state.selectedTab == .meetings
                && state.meetingsNavigationState == .folders
                && state.folderBrowserLocation == .all
        case .openFolder:
            return state.selectedTab == .meetings
                && state.folderBrowserLocation == .folder(folders[index % 2])
        case .openMeeting:
            return state.meetingsNavigationState == .document(middle)
                && state.selectedMeetingRecord?.id == middle
        case .openLongestMeeting:
            return state.meetingsNavigationState == .document(longest)
                && state.selectedMeetingRecord?.id == longest
        case .openChat:
            return state.selectedTab == .meetingChat && state.chatPageMode == .chat
        case .openLongChat:
            return chatCoordinator.selectedSessionID == longChatID
        case .letterInListSearch:
            return searchEditor?.string == expectedLetter(index)
        case .searchBurst:
            return searchEditor?.string == "invent"
        case .dragPanelEdgeStep:
            let target: CGFloat = index % 2 == 0 ? 180 : 300
            return sidebarStore.storedWidth(panel: TranscriberPanelWidthID.sidebar) == target
        case .dragPanelEdgeSteps:
            return sidebarStore.storedWidth(panel: TranscriberPanelWidthID.sidebar) == dragStepTarget(step)
        case .resizeWindowStep:
            let target = 2160 - CGFloat((index % 4) + 1) * 160
            return abs(window.frame.width - target) < 1
        case .resizeWindowSteps:
            return abs(window.frame.width - resizeStepTarget(step)) < 1
        }
    }

    private func readyReached(_ action: SpeedAction, index: Int, step: Int = 0) -> Bool {
        switch action {
        case .openChat:
            return resultReached(action, index: index, step: step)
                && chatCoordinator.sessions.count >= 200
        case .openLongChat:
            return resultReached(action, index: index, step: step)
                && chatCoordinator.turnsSessionID == longChatID
                && chatCoordinator.turns.count >= 40
        case .letterInListSearch:
            let letter = expectedLetter(index)
            return resultReached(action, index: index, step: step)
                && searchProbe.trimmed == letter
                && searchProbe.landed
        case .searchBurst:
            return resultReached(action, index: index, step: step)
                && searchProbe.trimmed == "invent"
                && searchProbe.landed
                && searchProbe.rows > 0
                && !searchProbe.matchIDs.isEmpty
                && searchProbe.countsTotal > 0
        case .resizeWindowStep, .resizeWindowSteps:
            let target = action == .resizeWindowSteps
                ? resizeStepTarget(step)
                : 2160 - CGFloat((index % 4) + 1) * 160
            guard abs(window.frame.width - target) < 1,
                  abs(host.bounds.width - window.contentRect(forFrameRect: window.frame).width) < 1.5 else {
                return false
            }
            return views(host).compactMap({ $0 as? NSScrollView }).contains(where: { scroll in
                let inHost = scroll.convert(scroll.bounds, to: host)
                return inHost.width > 200 && abs(inHost.maxX - host.bounds.width) < 1.5
            })
        default:
            return resultReached(action, index: index, step: step)
        }
    }

    private func finish(_ action: SpeedAction) async throws {
        switch action {
        case .letterInListSearch, .searchBurst:
            if let editor = searchEditor {
                editor.selectAll(nil)
                editor.insertText("", replacementRange: editor.selectedRange())
            }
            window.makeFirstResponder(nil)
            searchEditor = nil
            controller.showMeetingsHome()
            draw()
            try await settle(120)
        case .dragPanelEdgeStep, .dragPanelEdgeSteps:
            if let originalSidebarWidth {
                sidebarStore.setWidth(originalSidebarWidth, panel: TranscriberPanelWidthID.sidebar)
            } else {
                sidebarStore.clear(panel: TranscriberPanelWidthID.sidebar)
            }
            draw()
            try await settle(80)
        case .resizeWindowStep, .resizeWindowSteps:
            resizeWindow(width: 2160)
            draw()
            try await settle(80)
        default:
            break
        }
    }

    private func waitUntil(
        _ label: String, timeoutSeconds: Double = 15, _ condition: () -> Bool
    ) async throws {
        let deadline = DispatchTime.now().uptimeNanoseconds
            + UInt64(timeoutSeconds * 1_000_000_000)
        while !condition() {
            if DispatchTime.now().uptimeNanoseconds > deadline {
                throw SpeedWalkError("timed out waiting for \(label)")
            }
            try await Task.sleep(for: .milliseconds(1))
        }
    }

    private func openAndCloseFifty() async throws {
        resizeWindow(width: 2160)
        controller.showMeetingsHome()
        draw()
        try await settle(500)
        let ids = Array(meetings[1..<51])
        for id in ids {
            controller.showMeetingDocument(id: id)
            draw()
            try await settle(60)
            controller.stepPage(forward: false)
            guard state.meetingsNavigationState == .folders else {
                throw SpeedWalkError("back stayed on meeting \(id)")
            }
            draw()
            try await settle(60)
        }
    }

// MARK: - 7. PROFILE

    private func profile(environment: [String: String]) async throws {
        let requested = environment["TRANSCRIBER_SPEED_PROFILE_ACTION"] ?? SpeedAction.goToMeetings.rawValue
        let actions = SpeedAction.allCases + SpeedAction.widenedCases
        guard let action = actions.first(where: { $0.rawValue == requested }) else {
            throw SpeedWalkError("unknown profile action \(requested)")
        }
        let seconds = max(1, Double(environment["TRANSCRIBER_SPEED_PROFILE_SECONDS"] ?? "12") ?? 12)
        for index in 0..<2 {
            try await reset(action, index: index)
            draw()
            try await settle(60)
            try await prepareStep(action, index: index)
            SpeedMarks.begin(action)
            try await perform(action, index: index)
            try await waitUntil("warmup result") { self.resultReached(action, index: index) }
            draw()
            _ = SpeedMarks.firstFrame()
            if !readyReached(action, index: index) {
                try await waitUntil("warmup ready") { self.readyReached(action, index: index) }
                draw()
            }
            _ = SpeedMarks.ready()
        }
        let readyURL = environment["TRANSCRIBER_SPEED_PROFILE_READY"].map { URL(fileURLWithPath: $0) }
        if let readyURL {
            try Data("ready\n".utf8).write(to: readyURL, options: .atomic)
        }
        let deadline = Date().addingTimeInterval(seconds)
        var count = 0
        while Date() < deadline {
            let index = count
            try await reset(action, index: index)
            draw()
            try await settle(10)
            try await prepareStep(action, index: index)
            SpeedMarks.begin(action)
            try await perform(action, index: index)
            try await waitUntil("profile result") { self.resultReached(action, index: index) }
            draw()
            _ = SpeedMarks.firstFrame()
            if !readyReached(action, index: index) {
                try await waitUntil("profile ready") { self.readyReached(action, index: index) }
                draw()
            }
            _ = SpeedMarks.ready()
            count += 1
        }
        if let resultURL {
            let result = ProfileResult(action: action.rawValue, iterations: count, seconds: seconds)
            try Self.write(result, to: resultURL)
        }
    }

// MARK: - 8. CHECKPOINTS AND RESULT

    private func checkpoint(_ name: String) async throws {
        guard let checkpointDir else { return }
        try FileManager.default.createDirectory(at: checkpointDir, withIntermediateDirectories: true)
        let marker = checkpointDir.appendingPathComponent("checkpoint-\(name)")
        let ack = checkpointDir.appendingPathComponent("ack-\(name)")
        try Data("\(getpid())\n".utf8).write(to: marker, options: .atomic)
        let deadline = DispatchTime.now().uptimeNanoseconds + 300_000_000_000
        while !FileManager.default.fileExists(atPath: ack.path) {
            if DispatchTime.now().uptimeNanoseconds > deadline {
                throw SpeedWalkError("timed out waiting for checkpoint \(name)")
            }
            try await Task.sleep(for: .milliseconds(50))
        }
    }

    private func hiddenSummary() throws -> HiddenSummary {
        let info = CGWindowListCopyWindowInfo(
            [.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID
        ) as? [[String: Any]] ?? []
        let ownPID = getpid()
        let ownVisible = info.filter {
            ($0[kCGWindowOwnerPID as String] as? pid_t) == ownPID
                && (($0[kCGWindowAlpha as String] as? Double) ?? 1) > 0
        }.count
        let front = NSWorkspace.shared.frontmostApplication
        let pointer = NSEvent.mouseLocation
        let moved = abs(pointer.x - pointerBefore.x) > 0.5 || abs(pointer.y - pointerBefore.y) > 0.5
        let active = NSApp.isActive
        let frontmostSelf = front?.processIdentifier == getpid()
        guard ownVisible == 0, !window.isVisible, !active, !frontmostSelf else {
            throw SpeedWalkError(
                "a speed window reached the screen or the app came forward"
            )
        }
        return HiddenSummary(
            visibleWindowsOnScreen: ownVisible, windowVisible: window.isVisible,
            appActive: active, frontmostIsSelf: frontmostSelf,
            frontmostBundleBefore: frontmostBefore,
            frontmostBundleAfter: front?.bundleIdentifier ?? "",
            pointerBefore: [Double(pointerBefore.x), Double(pointerBefore.y)],
            pointerAfter: [Double(pointer.x), Double(pointer.y)],
            pointerMoved: moved
        )
    }

    private func writeResult(_ measured: [(SpeedAction, [SpeedSample])], hidden: HiddenSummary) throws {
        guard let resultURL else { return }
        let actions = measured.map { pair in
            let action = pair.0
            let samples = pair.1
            let ready = samples.map(\.readyMs)
            let first = samples.map(\.firstFrameMs)
            return ActionResult(
                name: action.rawValue,
                goalMs: action.goalMilliseconds(frameMilliseconds: frameMs),
                visibleGoalMs: action.visibleGoalMilliseconds,
                medianMs: Self.median(ready),
                p95Ms: Self.percentile(ready, 0.95),
                worstMs: ready.max() ?? 0,
                medianFrames: Self.medianFrames(samples.map(\.framesToReady)),
                p95Frames: Self.percentileFrames(samples.map(\.framesToReady), 0.95),
                worstFrames: samples.map(\.framesToReady).max() ?? 0,
                missed60: Self.missed(ready, hertz: 60),
                missed144: Self.missed(ready, hertz: 144),
                firstFrameMedianMs: Self.median(first),
                firstFrameP95Ms: Self.percentile(first, 0.95),
                firstFrameWorstMs: first.max() ?? 0,
                firstFrameMedianFrames: Self.medianFrames(samples.map(\.framesToFirstFrame)),
                firstFrameP95Frames: Self.percentileFrames(samples.map(\.framesToFirstFrame), 0.95),
                firstFrameWorstFrames: samples.map(\.framesToFirstFrame).max() ?? 0,
                firstFrameMissed60: Self.missed(first, hertz: 60),
                firstFrameMissed144: Self.missed(first, hertz: 144),
                samples: samples.count
            )
        }
        let result = WalkResult(
            mode: mode, iterations: iterations, displayHz: displayHz, frameMs: frameMs,
            fixture: FixtureSummary(
                meetings: 320, folders: 40, dictations: 240, chats: 200,
                longChatTurns: 40, longestTranscriptCharacters: 140_000
            ),
            settings: SettingsSummary(
                zoomPercent: 150, windowWidth: 2160, windowHeight: 1269,
                meetingsView: "list", chatHistoryOpen: true
            ),
            hidden: hidden, actions: actions
        )
        try Self.write(result, to: resultURL)
    }

    private static func write<T: Encodable>(_ value: T, to url: URL) throws {
        try FileManager.default.createDirectory(
            at: url.deletingLastPathComponent(), withIntermediateDirectories: true
        )
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try encoder.encode(value).write(to: url, options: .atomic)
    }

    private static func median(_ values: [Double]) -> Double {
        let sorted = values.sorted()
        return sorted[sorted.count / 2]
    }

    private static func percentile(_ values: [Double], _ fraction: Double) -> Double {
        let sorted = values.sorted()
        let rank = Int((Double(sorted.count) * fraction).rounded(.up)) - 1
        return sorted[min(sorted.count - 1, max(0, rank))]
    }

    private static func missed(_ times: [Double], hertz: Double) -> MissedFrames {
        let values = times.map { max(0, Int((($0 * hertz / 1000).rounded(.up))) - 1) }
        return MissedFrames(
            median: medianFrames(values),
            p95: percentileFrames(values, 0.95),
            worst: values.max() ?? 0)
    }

    private static func medianFrames(_ values: [Int]) -> Int {
        let sorted = values.sorted()
        return sorted[sorted.count / 2]
    }

    private static func percentileFrames(_ values: [Int], _ fraction: Double) -> Int {
        let sorted = values.sorted()
        let rank = Int((Double(sorted.count) * fraction).rounded(.up)) - 1
        return sorted[min(sorted.count - 1, max(0, rank))]
    }
}
