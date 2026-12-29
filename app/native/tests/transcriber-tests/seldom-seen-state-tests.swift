// ───────────────────────────────────────────────────────────────
// MODULE: Seldom Seen State Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The states and sizes a person meets rarely: empty places, very long figures, lost files and
// a silent microphone.
import AppKit
import Foundation
import SwiftUI
import Testing
@testable import TranscriberApp
@testable import TranscriberCore

@MainActor
@Suite("Seldom seen states", .serialized)
struct SeldomSeenStateTests {
    private let longFacts = "Principal programme manager for the northern research and development "
        + "partnerships at Zorvane Analytics International Holdings · Reykjavík office · 214 meetings"

    private func makeController() throws -> (TranscriberController, DictationStore, URL) {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("transcriber-seldom-seen-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let store = DictationStore(databaseURL: root.appendingPathComponent("transcriber.db"))
        try store.migrateIfNeeded()
        let configStore = makeTestConfigStore(supportDirectory: root)
        configStore.save(AppConfig())
        let controller = TranscriberController(
            runtime: RuntimePaths(repoRoot: root, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store, configStore: configStore)
        return (controller, store, root)
    }

    private func makeMeeting(in store: DictationStore, title: String = "Planning", notes: String = "",
                             start: Date = Date(timeIntervalSince1970: 1_775_000_000),
                             length: TimeInterval = 120) throws -> Int64 {
        try store.insertMeeting(
            title: title, calendarEventID: nil, startTime: start, endTime: start.addingTimeInterval(length),
            rawTranscript: "[00:00:01] You: synthetic line", formattedNotes: notes,
            micAudioPath: nil, systemAudioPath: nil)
    }

    private func failedNotes() -> String {
        MeetingSummaryClient.summaryFailureNotes(
            transcript: "[00:00:01] You: synthetic line", meetingTitle: "Planning",
            error: NSError(domain: "synthetic", code: 1))
    }

    /// Writes a picture for a person to judge, only when a folder for pictures is named. The window
    /// is never ordered in.
    private func picture(_ name: String, _ view: some View, width: CGFloat, height: CGFloat) async throws {
        guard let folder = ProcessInfo.processInfo.environment["TRANSCRIBER_TASK_SHOTS"] else { return }
        let host = NSHostingView(rootView: view.frame(width: width, height: height, alignment: .top)
            .background(TranscriberTheme.backgroundBase).environment(\.colorScheme, .dark))
        host.appearance = NSAppearance(named: .darkAqua)
        host.frame = NSRect(x: 0, y: 0, width: width, height: height)
        let window = NSWindow(contentRect: host.frame, styleMask: [.borderless], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.appearance = NSAppearance(named: .darkAqua)
        window.contentView = host
        defer { window.close() }
        try await write(host, name, folder: folder)
    }

    private func write(_ view: NSView, _ name: String, folder: String) async throws {
        for _ in 0..<40 {
            view.layoutSubtreeIfNeeded()
            try? await Task.sleep(for: .milliseconds(25))
        }
        let bitmap = try #require(view.bitmapImageRepForCachingDisplay(in: view.bounds))
        view.cacheDisplay(in: view.bounds, to: bitmap)
        try #require(bitmap.representation(using: .png, properties: [:]))
            .write(to: URL(fileURLWithPath: folder).appendingPathComponent("\(name).png"))
    }

    /// An alert drawn from its own window, which is laid out and never shown.
    private func alertPicture(_ name: String, title: String, message: String) async throws {
        guard let folder = ProcessInfo.processInfo.environment["TRANSCRIBER_TASK_SHOTS"] else { return }
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        alert.alertStyle = .warning
        alert.addButton(withTitle: "OK")
        // Light, so the words stand on the clear ground the picture keeps.
        alert.window.appearance = NSAppearance(named: .aqua)
        alert.layout()
        try await write(try #require(alert.window.contentView), name, folder: folder)
    }

    // MARK: - 1. Empty folder

    @Test("an empty folder draws no arrow and keeps its place")
    func emptyFolderHasNoArrow() async throws {
        let keys: [FoldersColumn] = [.name, .dateTime, .length]
        let layout = TranscriberTableColumnLayout(
            columns: keys.map { TranscriberTableColumn(key: $0, title: $0.title, alignsTrailing: $0 != .name) },
            widths: [.name: rem(320), .dateTime: rem(140), .length: rem(56)])
        func row(_ name: String, count: Int, hasContent: Bool) -> some View {
            TranscriberFolderTreeRow(
                content: TranscriberFolderTreeRowContent(
                    kind: .folder(isOpen: true, symbol: .folderSimple), depth: 0, name: name, count: count,
                    hasContent: hasContent, spoken: "\(name) folder"),
                layout: layout, isSelected: false, onSelect: {}, onOpen: {}, onToggle: {},
                marks: { EmptyView() }, people: { EmptyView() }, editor: EmptyView?.none)
        }
        let view = VStack(spacing: 0) {
            row("Clients", count: 3, hasContent: true)
            row("Archive", count: 0, hasContent: false)
        }
        let probe = RenderedViewProbe(view, width: 560, height: 80)
        await probe.settle()
        defer { probe.close() }
        #expect(probe.nodes.contains { $0.label == "Clients" })
        #expect(!probe.nodes.contains { $0.label == "Archive" }, "An arrow that opens nothing")
        try await picture("r3-1-empty-folder", view, width: 560, height: 80)
    }

    // MARK: - 2. Very long totals

    @Test("a hundred hours and more fit the length column in whole hours")
    func longTotalsFitTheColumn() async throws {
        let room = try #require(FoldersPageColumns.widths()[.length])
        let totals: [(Double, String)] = [(644_999, "179h"), (646_800, "180h"), (360_000, "100h"),
                                          (359_940, "99h 59m")]
        for (seconds, words) in totals {
            #expect(FoldersPageText.length(seconds) == words)
            #expect(TranscriberTableMeasurement.textWidth(words, size: TranscriberStep.text13, weight: .regular)
                    <= room)
        }
        let (controller, store, root) = try makeController()
        defer { try? FileManager.default.removeItem(at: root) }
        _ = try makeMeeting(in: store, length: 179 * 3600 + 600)
        controller.syncAppState()
        try await picture("r3-2-long-total",
                          MeetingsView(appState: controller.appState, controller: controller,
                                       chrome: MeetingsListChrome()), width: 900, height: 420)
    }

    // MARK: - 3. Long facts

    @Test("a long line of facts in a detail pane wraps whole")
    func longFactsWrapWhole() async throws {
        let pane = TranscriberDetailPane(title: "Jordan Vale", facts: longFacts, storedWidth: 280,
                                         content: { EmptyView() }, empty: { EmptyView() })
        let probe = RenderedViewProbe(pane, width: 280, height: 420)
        await probe.settle()
        defer { probe.close() }
        let facts = try #require(probe.node(containing: "Principal programme"))
        #expect(facts.frame.height > rem(60), "Cut after two lines: \(facts.frame.height)")
        try await picture("r3-3-person-facts", pane, width: 280, height: 420)
    }

    // MARK: - 4. Lost recording

    @Test("a recording that is gone offers no clock, speed or key")
    func lostRecordingOffersNothing() async throws {
        let player = MeetingRecordingPlayerView(recordingPath: "/synthetic/gone.m4a", isMissing: true)
        let probe = RenderedViewProbe(player, width: 700, height: 80)
        await probe.settle()
        defer { probe.close() }
        #expect(probe.node(containing: "Recording unavailable") != nil)
        #expect(!probe.strings.contains { $0.contains("00:00") }, "A clock of nothing")
        #expect(!probe.strings.contains { $0.localizedCaseInsensitiveContains("speed") })
        #expect(!probe.strings.contains { $0.contains("Space") })
        try await picture("r3-4-lost-recording", player.padding(16), width: 700, height: 80)
    }

    // MARK: - 5. Nobody met lately

    @Test("the contact column leaves while nobody was met in thirty days")
    func contactColumnLeaves() {
        let empty = PeopleTable.measure(for: [])
        let without = PeopleTable.layout(measurements: empty, tableWidth: 900, scale: 1, hidesContact: true)
        #expect(!without.shows(.contact))
        #expect(!PeopleTable.showsBarFootnote(without))
        #expect(PeopleTable.layout(measurements: empty, tableWidth: 900, scale: 1).shows(.contact))
    }

    // MARK: - 6. Silent microphone

    @Test("a warning about the microphone opens the sound settings from every place")
    func microphoneWarningOpensSettings() async throws {
        let (controller, _, root) = try makeController()
        defer { try? FileManager.default.removeItem(at: root) }
        let message = try #require(MeetingMicHealthState.micAllZeroWhileSystemActive.userMessage)
        controller.appState.activeMeetingAudioWarning = ActiveMeetingAudioWarning(
            meetingID: 1, message: message, opensSoundSettings: true)
        controller.appState.selectedTab = .calendar
        let places = VStack(spacing: 0) {
            MeetingAudioWarningNotice(appState: controller.appState, meetingID: 1)
            MeetingAudioWarningSidebarNotice(appState: controller.appState, meetingID: 1, isCollapsed: false)
        }
        controller.appState.selectedTab = .meetings
        controller.appState.meetingsNavigationState = .document(2)
        let probe = RenderedViewProbe(places, width: 700, height: 300)
        await probe.settle()
        defer { probe.close() }
        #expect(probe.strings.filter { $0 == MeetingAudioWarningRules.openSoundSettingsTitle }.count >= 2)
        try await picture("r3-6-silent-microphone", places.padding(16), width: 700, height: 300)

        let rail = RenderedViewProbe(
            MeetingAudioWarningSidebarNotice(appState: controller.appState, meetingID: 1, isCollapsed: true),
            width: 60, height: 40)
        await rail.settle()
        defer { rail.close() }
        #expect(rail.nodes.contains { $0.role == "AXButton" }, "The rail's mark takes no press")
    }

    // MARK: - 7. Empty library

    @Test("an empty library shows no dimmed actions in its bar")
    func emptyLibraryHasNoDimmedActions() async throws {
        let (controller, _, root) = try makeController()
        defer { try? FileManager.default.removeItem(at: root) }
        controller.syncAppState()
        let chrome = MeetingsListChrome()
        let view = MeetingsView(appState: controller.appState, controller: controller, chrome: chrome)
        let probe = RenderedViewProbe(view, width: 900, height: 500)
        await probe.settle(20)
        defer { probe.close() }
        let bar = try #require(chrome.bar)
        #expect(bar.primaryLabel == nil)
        #expect(bar.secondaryLabel == nil)
        try await picture("r3-7-empty-library", view, width: 900, height: 500)
    }

    // MARK: - Leftovers

    @Test("a row whose badge says the summary failed draws no warning beside it")
    func failedSummaryIsFlaggedOnce() async throws {
        let (controller, store, root) = try makeController()
        defer { try? FileManager.default.removeItem(at: root) }
        let id = try makeMeeting(in: store, notes: failedNotes())
        let meeting = try #require(try store.meeting(id: id))
        #expect(MeetingsListLogic.rowGlyph(for: meeting, recordingIsLive: false) == .symbol("waveform"))
        #expect(MeetingsListLogic.icon(for: meeting, recordingIsLive: false) == .symbol("waveform"))
        // Without a badge beside it the glyph is the only mark, so it stays.
        #expect(MeetingsListLogic.namedGlyph(for: meeting, recordingIsLive: false) != .symbol("waveform"))
        controller.syncAppState()
        try await picture("r3-leftover-list-row",
                          MeetingsView(appState: controller.appState, controller: controller,
                                       chrome: MeetingsListChrome()), width: 900, height: 420)
    }

    @Test("a task that moved in its notes is still found, and a failed tick offers another try")
    func calendarTickFindsAndRetries() async throws {
        let (controller, store, root) = try makeController()
        defer { try? FileManager.default.removeItem(at: root) }
        let id = try makeMeeting(in: store, notes: "## Action items\n- [ ] Send the draft")
        let meeting = try #require(try store.meeting(id: id))
        let task = try #require(CalendarPageModel.openTasks(of: meeting).first)
        try store.updateMeetingNotes(id: id, formattedNotes: "A new first line\n\n## Action items\n- [ ] Send the draft")
        #expect(await controller.toggleCalendarTask(task) == nil)
        #expect(try store.meeting(id: id)?.formattedNotes.contains("- [x] Send the draft") == true)

        var tries = 0
        let bar = TranscriberActionBar(title: CalendarCopy.Shared.calendar,
                                       toast: MeetingsTaskTick.changedMeanwhile,
                                       toastActionLabel: MeetingCopy.Detail.tryAgain,
                                       onToastAction: { tries += 1 }, toastWarns: true)
        let probe = RenderedViewProbe(bar, width: 900, height: 80)
        await probe.settle()
        defer { probe.close() }
        #expect(probe.node(label: "Warning") != nil)
        #expect(probe.node(containing: MeetingCopy.Detail.tryAgain) != nil)
        try await picture("r3-leftover-calendar-tick", bar, width: 900, height: 80)
    }

    // MARK: - Pictures of the last round

    @Test("pictures of the states a hidden window can show")
    func picturesOfTheLastRound() async throws {
        guard ProcessInfo.processInfo.environment["TRANSCRIBER_TASK_SHOTS"] != nil else { return }
        let (controller, store, root) = try makeController()
        defer { try? FileManager.default.removeItem(at: root) }
        _ = try makeMeeting(in: store, title: "Imported voice memo",
                            start: Date(timeIntervalSince1970: 1_700_000_000), length: 1_500)
        controller.syncAppState()
        try await picture("r2-3-import-date",
                          MeetingsView(appState: controller.appState, controller: controller,
                                       chrome: MeetingsListChrome()), width: 900, height: 420)
        for second in [30, 10, 5] {
            try await picture("r2-5-countdown-\(second)",
                              TranscriberCallNotice(model: TranscriberCallNoticeLogic.countdownModel(
                                  remainingSeconds: second, totalSeconds: 30, showsClose: false),
                                  onPrimary: {}, onSecondary: {}, onDismiss: {}).padding(16),
                              width: 520, height: 140)
        }
        let stop = MeetingStopFailureWords.of(keptAudio: true, audioWaits: false, keptText: true,
                                              keptNotes: false, reason: "The model could not read the audio.")
        try await alertPicture("r2-6-stop-failure", title: stop.title, message: stop.message)
        controller.appState.filingNotice = FilingNotice(
            title: FoldersCopy.Filing.renameFailedTitle("Clients"),
            message: FoldersCopy.Filing.renameFailedMessage("The library is read only."), failed: true) {}
        try await picture("r2-7-rename-failed", FilingNoticeBar(appState: controller.appState).padding(16),
                          width: 700, height: 130)
        controller.appState.modelLibrary.downloadingModels = ["synthetic-model"]
        controller.appState.modelLibrary.downloadProgress = ["synthetic-model": 0.4]
        try await alertPicture("r2-11-still-downloading", title: "Meeting failed to start",
                               message: controller.missingModelMessage(otherwise: ""))
    }
}
