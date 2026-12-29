// ───────────────────────────────────────────────────────────────
// MODULE: Whole Task Repair Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// What a person is told when a step of a task fails, waits or finishes.
import AppKit
import AVFoundation
import Foundation
import SQLite3
import SwiftUI
import Testing
@testable import TranscriberApp
@testable import TranscriberCore

@MainActor
@Suite("Whole task repairs", .serialized)
struct WholeTaskRepairTests {
    private let providerError = NSError(domain: "synthetic", code: 1,
                                        userInfo: [NSLocalizedDescriptionKey: "Synthetic provider error 401."])
    private let transcript = "[00:00:01] You: synthetic opening line"

    private func failedNotes() -> String {
        MeetingSummaryClient.summaryFailureNotes(transcript: transcript, meetingTitle: "Planning", error: providerError)
    }

    private func makeController() throws -> (TranscriberController, DictationStore, URL) {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("transcriber-whole-task-\(UUID().uuidString)", isDirectory: true)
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

    private func makeMeeting(in store: DictationStore, title: String = "Planning", notes: String = "") throws -> Int64 {
        let start = Date(timeIntervalSince1970: 1_775_000_000)
        return try store.insertMeeting(
            title: title, calendarEventID: nil, startTime: start, endTime: start.addingTimeInterval(120),
            rawTranscript: transcript, formattedNotes: notes, micAudioPath: nil, systemAudioPath: nil)
    }

    /// Writes a picture for a person to judge, only when a folder for pictures is named.
    private func picture(_ name: String, _ view: some View, width: CGFloat, height: CGFloat) async throws {
        guard let folder = ProcessInfo.processInfo.environment["TRANSCRIBER_TASK_SHOTS"] else { return }
        let host = NSHostingView(rootView: view.frame(width: width, height: height)
            .background(TranscriberTheme.backgroundBase).environment(\.colorScheme, .dark))
        host.appearance = NSAppearance(named: .darkAqua)
        host.frame = NSRect(x: 0, y: 0, width: width, height: height)
        let window = NSWindow(contentRect: host.frame, styleMask: [.borderless], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.appearance = NSAppearance(named: .darkAqua)
        window.contentView = host
        defer { window.close() }
        for _ in 0..<40 {
            host.layoutSubtreeIfNeeded()
            try? await Task.sleep(for: .milliseconds(25))
        }
        let bitmap = try #require(host.bitmapImageRepForCachingDisplay(in: host.bounds))
        host.cacheDisplay(in: host.bounds, to: bitmap)
        try #require(bitmap.representation(using: .png, properties: [:]))
            .write(to: URL(fileURLWithPath: folder).appendingPathComponent("\(name).png"))
    }

    // MARK: - Failed summary

    @Test("a failed summary shows a notice with a way on, and the raw error folded away")
    func failedSummaryReadsAsAFailure() async throws {
        let (controller, store, root) = try makeController()
        defer { try? FileManager.default.removeItem(at: root) }
        let id = try makeMeeting(in: store, notes: failedNotes())
        controller.syncAppState()
        let meeting = try #require(try store.meeting(id: id))

        #expect(MeetingSummaryClient.summaryFailureReason(in: meeting.formattedNotes) == "Synthetic provider error 401.")
        #expect(MeetingsStateLabel.of(meeting, liveMeetingID: nil)?.text == "Summary failed")

        let view = MeetingDetailView(meeting: meeting, controller: controller, appState: controller.appState)
        let probe = RenderedViewProbe(view, width: 1_000, height: 720)
        await probe.settle(20)
        defer { probe.close() }
        #expect(probe.node(containing: "Try again") != nil)
        #expect(probe.node(containing: "The transcript is kept below") != nil)
        #expect(probe.node(containing: "Synthetic provider error") == nil, "The raw error stands in the open")
        #expect(probe.strings.filter { $0 == "Summary failed" }.count <= 1,
                "The outline still lists the heading that is out of sight")
        #expect(try store.meeting(id: id)?.formattedNotes == failedNotes(), "The stored text changed")

        try await picture("01-summary-failed", view, width: 1_000, height: 720)
        try await picture("01-summary-failed-narrow", view, width: 560, height: 720)
        try await picture("01-summary-failed-list",
                          MeetingsView(appState: controller.appState, controller: controller,
                                       chrome: MeetingsListChrome()), width: 1_100, height: 560)
    }

    @Test("the notes leave the app's words over a failed summary out of sight and keep a person's line")
    func failureWordsStayStoredAndOutOfSight() {
        let notes = failedNotes()
        let page = NotesBlockPage(document: NotesBlockDocument.parse(notes), presentation: .rendered)
        #expect(!page.shownText.contains("could not generate"))
        #expect(!page.shownText.contains("Synthetic provider error"))
        #expect(page.shownText.contains("synthetic opening line"))
        #expect(page.document.serialized() == notes)

        let typed = notes.replacingOccurrences(of: "\n\n## Raw Transcript", with: "\n\nCall Jordan\n\n## Raw Transcript")
        let edited = NotesBlockPage(document: NotesBlockDocument.parse(typed), presentation: .rendered)
        #expect(edited.shownText.contains("Call Jordan"))
    }

    // MARK: - Import

    @Test("the banner of an import names the import and its cancel")
    func importBannerNamesTheImport() async throws {
        let words = MeetingStartCopy.banner(isImporting: true)
        #expect(words.title == "Importing audio")
        #expect(words.cancelHelp == "Cancel import")
        #expect(MeetingStartCopy.banner(isImporting: false).title == "Starting")
        try await picture("02-import-banner",
                          TranscriberNotice(style: .progress, presentation: .banner, title: words.title,
                                            message: "Transcribing audio · 40%", actionTitle: "Cancel", action: {},
                                            dismissHelp: words.cancelHelp).padding(16),
                          width: 700, height: 120)
    }

    @Test("an import is dated by the recording, then by the file, and by now only without both")
    func importIsDatedByTheRecording() async throws {
        let now = Date(timeIntervalSince1970: 1_790_000_000)
        let recorded = now.addingTimeInterval(-90 * 86_400)
        let copied = now.addingTimeInterval(-86_400)
        func start(_ embedded: Date?, _ file: Date?) -> Date {
            AudioFileImportController.recordedStart(embedded: embedded, fileCreated: file, duration: 600, now: now)
        }
        #expect(start(recorded, copied) == recorded)
        #expect(start(nil, copied) == copied)
        #expect(start(Date(timeIntervalSince1970: 0), copied) == copied)
        #expect(start(now.addingTimeInterval(3_600), nil) == now.addingTimeInterval(-600))
        #expect(start(nil, now) == now.addingTimeInterval(-600))

        let file = FileManager.default.temporaryDirectory.appendingPathComponent("synthetic-\(UUID().uuidString).wav")
        defer { try? FileManager.default.removeItem(at: file) }
        try Data("synthetic".utf8).write(to: file)
        let old = Date(timeIntervalSince1970: 1_700_000_000)
        try FileManager.default.setAttributes([.creationDate: old], ofItemAtPath: file.path)
        let found = await AudioFileImportController.recordedStart(of: file, duration: 60, now: Date())
        #expect(abs(found.timeIntervalSince(old)) < 1)
    }

    // MARK: - Speech

    @Test("a toast is said once by the bar that draws it")
    func toastIsSaidOnce() async throws {
        let earlier = TranscriberToastSpeech.say
        defer { TranscriberToastSpeech.say = earlier }
        var said: [String] = []
        TranscriberToastSpeech.say = { said.append($0) }
        TranscriberToastSpeech.forget()
        let probe = RenderedViewProbe(
            TranscriberActionBar(title: "Meetings", toast: "Not saved, the notes changed meanwhile"),
            width: 700, height: 80)
        await probe.settle()
        defer { probe.close() }
        #expect(said == ["Not saved, the notes changed meanwhile"])
        for page in ["activity-list-components.swift", "dictionary-view.swift"] {
            let source = try String(contentsOf: Self.sources.appendingPathComponent(page), encoding: .utf8)
            let show = try #require(source.range(of: "func showToast(_ text: String) {"))
            #expect(!source[show.upperBound...].prefix(220).contains("Announcement"), "\(page) says its toast again")
        }
    }

    private static var sources: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app")
    }

    @Test("the end countdown is said at its start, at ten and at five")
    func countdownIsSaidThreeTimes() {
        let notice = MeetingNotificationController()
        defer { notice.close() }
        var said: [String] = []
        notice.announce = { said.append($0) }
        #expect(notice.showEndCountdown(totalSeconds: 30, onKeepRecording: {}, onStopNow: {}))
        for second in stride(from: 29, through: 1, by: -1) { notice.updateEndCountdown(remainingSeconds: second) }
        #expect(said == ["Recording stops in 30 seconds.", "Recording stops in 10 seconds.",
                         "Recording stops in 5 seconds."])
    }

    // MARK: - Words of a failure

    @Test("a failed transcription says what is kept")
    func failedStopSaysWhatIsKept() {
        let words = MeetingStopFailureWords.of(keptAudio: true, audioWaits: false, keptText: true, keptNotes: false,
                                               reason: "Synthetic reason.")
        #expect(words.title == "The meeting could not be transcribed")
        #expect(words.message.hasPrefix("The audio is kept with the meeting."))
        #expect(words.message.contains("The text so far is kept"))
        #expect(words.message.hasSuffix("Reason: Synthetic reason."))
        let nothing = MeetingStopFailureWords.of(keptAudio: false, audioWaits: false, keptText: false,
                                                 keptNotes: false, reason: "x")
        #expect(nothing.message.hasPrefix("No audio or text could be kept."))
    }

    @Test("a start during the first download says how far it is")
    func startDuringDownloadSaysHowFar() throws {
        let (controller, _, root) = try makeController()
        defer { try? FileManager.default.removeItem(at: root) }
        let fallback = "Download a transcription model before recording a meeting."
        #expect(controller.missingModelMessage(otherwise: fallback) == fallback)
        controller.appState.modelLibrary.downloadingModels = ["synthetic-model"]
        controller.appState.modelLibrary.downloadProgress = ["synthetic-model": 0.4]
        #expect(controller.missingModelMessage(otherwise: fallback)
                == "The transcription model is still downloading, 40 percent. Try again when it is ready.")
    }

    @Test("a folder rename that fails says so")
    func failedFolderRenameSaysSo() throws {
        let (controller, store, root) = try makeController()
        defer { try? FileManager.default.removeItem(at: root) }
        let id = try store.createFolder(name: "Clients")
        controller.syncAppState()
        // A folder table that refuses the write stands for a library that cannot take it.
        try refuseFolderWrites(root.appendingPathComponent("transcriber.db"))
        controller.renameFolder(id: id, name: "Customers")
        #expect(controller.appState.filingNotice?.title == "Couldn't rename Clients")
        #expect(controller.appState.filingNotice?.failed == true)
    }

    private func refuseFolderWrites(_ database: URL) throws {
        var db: OpaquePointer?
        try #require(sqlite3_open(database.path, &db) == SQLITE_OK)
        defer { sqlite3_close(db) }
        try #require(sqlite3_exec(db, "CREATE TRIGGER refuse_rename BEFORE UPDATE OF name ON meeting_folders "
                                  + "BEGIN SELECT RAISE(ABORT, 'synthetic refusal'); END", nil, nil, nil) == SQLITE_OK)
    }

    // MARK: - Undo

    @Test("Command-Z takes a rename of a folder back")
    func folderRenameUndoes() throws {
        let (controller, store, root) = try makeController()
        defer { try? FileManager.default.removeItem(at: root) }
        let manager = UndoManager()
        controller.filingUndoManager = { manager }
        let id = try store.createFolder(name: "Clients")
        controller.syncAppState()
        controller.renameFolder(id: id, name: "Customers")
        #expect(manager.undoActionName == "Rename Folder")
        manager.undo()
        #expect(try store.listFolders().first { $0.id == id }?.name == "Clients")
    }

    @Test("one rename of a meeting is one step of undo, however often it saved")
    func meetingRenameUndoesInOneStep() throws {
        let (controller, store, root) = try makeController()
        defer { try? FileManager.default.removeItem(at: root) }
        let manager = UndoManager()
        var steps = 0
        controller.filingUndoManager = { steps += 1; return manager }
        let id = try makeMeeting(in: store)
        for title in ["Plan", "Planning w", "Planning week"] {
            controller.updateMeetingTitle(id: id, title: title, typing: true)
        }
        controller.endTitleRename()
        #expect(steps == 1)
        #expect(manager.undoActionName == "Rename Meeting")
        manager.undo()
        #expect(try store.meeting(id: id)?.title == "Planning")
    }

    // MARK: - Calendar

    @Test("a task that cannot be ticked on Calendar says why, in the words of Meetings")
    func calendarTickSaysWhy() async throws {
        let (controller, store, root) = try makeController()
        defer { try? FileManager.default.removeItem(at: root) }
        let id = try makeMeeting(in: store, notes: "Plain line, no task")
        let words = await controller.toggleCalendarTask(meetingID: id, line: 0)
        #expect(words == "Not saved, the notes changed meanwhile")
        try await picture("09-calendar-tick",
                          TranscriberActionBar(title: CalendarCopy.Shared.calendar, toast: words,
                                               hintLabel: CalendarCopy.Page.moveByDay,
                                               hintShortcut: TranscriberShortcut("←→")),
                          width: 900, height: 80)
        try await picture("10-calendar-hint",
                          TranscriberActionBar(title: CalendarCopy.Shared.calendar, hintLabel: CalendarCopy.Page.moveByDay,
                                               hintShortcut: TranscriberShortcut("←→"), primaryLabel: "Join"),
                          width: 900, height: 80)
        #expect(CalendarCopy.Page.moveByDay == "Previous or next day")
        #expect(CalendarCopy.Page.moveByWeek == "Previous or next week")
    }
}
