// ───────────────────────────────────────────────────────────────
// MODULE: Pending Delete Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import SQLite3
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

/// A library and settings in a folder of their own, never the person's.
@MainActor
private struct Library {
    let directory: URL
    let store: DictationStore
    let controller: TranscriberController

    init(directory: URL = FileManager.default.temporaryDirectory
        .appendingPathComponent("pending-delete-\(UUID().uuidString)", isDirectory: true)) throws {
        _ = NSApplication.shared
        self.directory = directory
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        store = DictationStore(databaseURL: directory.appendingPathComponent("test.db"))
        try store.migrateIfNeeded()
        controller = TranscriberController(
            runtime: RuntimePaths(repoRoot: directory, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store, configStore: makeTestConfigStore(supportDirectory: directory))
        // No test waits eight seconds: the seconds end only where a test ends them.
        controller.pendingDeletes.wait = { _ in try await Task.sleep(for: .seconds(3600)) }
        controller.filingUndoManager = { nil }
    }

    func meeting(_ title: String, folder: Int64? = nil) throws -> Int64 {
        let now = Date()
        let id = try store.insertMeeting(
            title: title, calendarEventID: nil, startTime: now, endTime: now.addingTimeInterval(60),
            rawTranscript: "[00:00:00] You: synthetic", formattedNotes: "Notes of \(title)",
            micAudioPath: nil, systemAudioPath: nil)
        if let folder { try store.moveMeeting(id: id, toFolder: folder) }
        return id
    }

    var shownMeetings: Set<Int64> {
        Set(controller.appState.folderBrowserMeetings.map(\.id))
            .union(controller.appState.meetingRows.map(\.id))
    }
}

@MainActor
private final class RowPlace {
    var first = CGRect.zero
}

private struct FloatProbe: View {
    let pending: PendingDeletes
    let place: RowPlace

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(0..<40, id: \.self) { row in
                    Text("Row \(row)")
                        .frame(maxWidth: .infinity)
                        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { if row == 0 { place.first = $0 } }
                }
            }
        }
        .pendingDeleteNotice(pending)
    }
}

@Suite("Pending delete", .serialized)
@MainActor
struct PendingDeleteTests {
    @Test("A deleted meeting leaves the lists at once, stays stored, and Undo restores folder and selection")
    func meetingUndo() throws {
        let library = try Library()
        let controller = library.controller
        let folder = try library.store.createFolder(name: "Harbour")
        let id = try library.meeting("Standup", folder: folder)
        controller.syncAppState()
        controller.appState.selectedMeetingID = id
        controller.appState.foldersPage.chosen = .meeting(id)
        controller.appState.foldersPage.open = [folder]

        #expect(controller.requestDeleteMeeting(id: id))
        #expect(!library.shownMeetings.contains(id))
        #expect(controller.appState.timelineRows.isEmpty)
        #expect(controller.appState.totalMeetingCount == 0)
        #expect(controller.appState.meetingCountsByFolder[folder] == nil)
        #expect(controller.appState.selectedMeetingID == nil)
        #expect(try library.store.meeting(id: id)?.formattedNotes == "Notes of Standup")
        #expect(controller.pendingDeletes.message == "Meeting deleted")

        controller.pendingDeletes.undo()
        #expect(library.shownMeetings.contains(id))
        #expect(controller.appState.selectedMeetingID == id)
        #expect(controller.appState.foldersPage.chosen == .meeting(id))
        #expect(try library.store.meeting(id: id)?.folderID == folder)
        #expect(controller.pendingDeletes.message == nil)
    }

    @Test("A meeting marked Do not share keeps the mark through a delete and Undo")
    func doNotShareSurvivesUndo() throws {
        let library = try Library()
        let controller = library.controller
        let folder = try library.store.createFolder(name: "Harbour")
        let id = try library.meeting("Standup", folder: folder)
        _ = try library.store.setDoNotShare(true, meetingIDs: [id])
        controller.syncAppState()

        #expect(controller.requestDeleteMeeting(id: id))
        controller.pendingDeletes.undo()
        #expect(try library.store.meeting(id: id)?.doNotShare == true)
        #expect(controller.appState.meetingRows.first { $0.id == id }?.doNotShare == true)
        #expect(library.store.meetingSharingState(id: id) == .marked)
    }

    @Test("Two deletes within the seconds share one notice, one undo and one end")
    func twoMeetings() throws {
        let library = try Library()
        let controller = library.controller
        let ids = [try library.meeting("One"), try library.meeting("Two")]
        controller.syncAppState()
        for id in ids { controller.requestDeleteMeeting(id: id) }
        #expect(controller.pendingDeletes.message == "2 meetings deleted")
        #expect(library.shownMeetings.isEmpty)
        controller.pendingDeletes.undo()
        #expect(library.shownMeetings == Set(ids))

        for id in ids { controller.requestDeleteMeeting(id: id) }
        controller.pendingDeletes.commit()
        for id in ids { #expect(try library.store.meeting(id: id) == nil) }
    }

    @Test("A meeting that records or processes is never touched")
    func liveMeetingStays() throws {
        let library = try Library()
        let controller = library.controller
        let busy = try library.meeting("Busy")
        try library.store.updateMeetingStatus(id: busy, status: .processing)
        controller.syncAppState()
        #expect(!controller.requestDeleteMeeting(id: busy))
        #expect(controller.pendingDeletes.isEmpty)

        let later = try library.meeting("Later")
        controller.syncAppState()
        #expect(controller.requestDeleteMeeting(id: later))
        try library.store.updateMeetingStatus(id: later, status: .recording)
        controller.pendingDeletes.commit()
        #expect(try library.store.meeting(id: later)?.status == .recording)
        #expect(library.shownMeetings.contains(later))
    }

    @Test("A deleted folder's meetings show unfiled and its subfolder moves up until Undo")
    func folder() throws {
        let library = try Library()
        let controller = library.controller
        let parent = try library.store.createFolder(name: "Clients")
        let doomed = try library.store.createFolder(name: "Harbour", parentID: parent)
        let child = try library.store.createFolder(name: "Quay", parentID: doomed)
        let id = try library.meeting("Standup", folder: doomed)
        controller.syncAppState()

        controller.requestDeleteFolder(id: doomed)
        #expect(!controller.appState.folders.contains { $0.id == doomed })
        #expect(controller.appState.folders.first { $0.id == child }?.parentID == parent)
        #expect(controller.appState.folderBrowserMeetings.first { $0.id == id }?.folderID == nil)
        #expect(controller.appState.meetingCountsByFolder[parent] == nil)
        #expect(try library.store.listFolders().contains { $0.id == doomed })
        #expect(try library.store.meeting(id: id)?.folderID == doomed)

        controller.pendingDeletes.undo()
        #expect(controller.appState.folders.first { $0.id == child }?.parentID == doomed)
        #expect(controller.appState.folderBrowserMeetings.first { $0.id == id }?.folderID == doomed)

        controller.requestDeleteFolder(id: doomed)
        controller.pendingDeletes.commit()
        #expect(!(try library.store.listFolders()).contains { $0.id == doomed })
        #expect(try library.store.meeting(id: id)?.folderID == nil)
    }

    @Test("A word and a template leave the pages and stay in the stored settings until the end")
    func settingsItems() throws {
        let library = try Library()
        let controller = library.controller
        let word = CustomWord(word: "Skilled", replacement: nil)
        let template = CustomMeetingTemplate(id: "synthetic", name: "Weekly", prompt: "Summarize", icon: "doc")
        controller.updateConfig {
            $0.customWords = [word]
            $0.customMeetingTemplates = [template]
        }

        controller.requestRemoveCustomWords(ids: [word.id], words: 1)
        controller.requestDeleteMeetingTemplate(id: template.id)
        #expect(controller.appState.config.customWords.isEmpty)
        #expect(controller.appState.config.customMeetingTemplates.isEmpty)
        #expect(controller.pendingDeletes.message == "2 items deleted")
        let stored = makeTestConfigStore(supportDirectory: library.directory).load()
        #expect(stored.customWords.map(\.id) == [word.id])
        #expect(stored.customMeetingTemplates.map(\.id) == [template.id])

        controller.pendingDeletes.commit()
        let after = makeTestConfigStore(supportDirectory: library.directory).load()
        #expect(after.customWords.isEmpty)
        #expect(after.customMeetingTemplates.isEmpty)
    }

    @Test("A deleted chat leaves the history and Undo brings it back")
    func chat() async throws {
        let library = try Library()
        let controller = library.controller
        let chats = MeetingChatStore(databaseURL: library.store.resolvedDatabaseURL)
        let session = try chats.createSession(scope: MeetingChatScope(selection: .meetings([])), title: "Synthetic")
        let coordinator = MeetingChatCoordinator(databaseURL: library.store.resolvedDatabaseURL)
        await coordinator.refreshHistory()

        controller.requestDeleteChat(id: session.id, in: coordinator)
        #expect(!coordinator.sessions.contains { $0.id == session.id })
        #expect(try chats.sessions().contains { $0.id == session.id })
        controller.pendingDeletes.undo()
        #expect(coordinator.sessions.contains { $0.id == session.id })

        controller.requestDeleteChat(id: session.id, in: coordinator)
        controller.pendingDeletes.commit()
        #expect(!(try chats.sessions()).contains { $0.id == session.id })
    }

    @Test("Command-Z takes the delete back")
    func commandZ() throws {
        let library = try Library()
        let controller = library.controller
        // A test has no run loop that closes a group per event, so each press is grouped by hand.
        let manager = UndoManager()
        manager.groupsByEvent = false
        controller.pendingDeletes.undoManager = { manager }
        let id = try library.meeting("Standup")
        controller.syncAppState()
        func delete() {
            manager.beginUndoGrouping()
            controller.requestDeleteMeeting(id: id)
            manager.endUndoGrouping()
        }

        delete()
        #expect(manager.canUndo)
        manager.undo()
        #expect(controller.pendingDeletes.isEmpty)
        #expect(library.shownMeetings.contains(id))

        delete()
        controller.pendingDeletes.commit()
        // Nothing is left that Command-Z could bring back.
        if manager.canUndo { manager.undo() }
        #expect(try library.store.meeting(id: id) == nil)
    }

    @Test("The seconds do not run while the pointer or VoiceOver is on the notice")
    func holding() async throws {
        let library = try Library()
        let pending = library.controller.pendingDeletes
        pending.wait = { _ in }
        let id = try library.meeting("Standup")
        library.controller.syncAppState()
        pending.hold(true, by: "pointer")
        library.controller.requestDeleteMeeting(id: id)
        for _ in 0..<20 { await Task.yield() }
        #expect(try library.store.meeting(id: id) != nil)
        pending.hold(false, by: "pointer")
        for _ in 0..<200 where !pending.isEmpty { await Task.yield() }
        #expect(try library.store.meeting(id: id) == nil)
    }

    @Test("The calendar, a person's meetings and the template menus leave a waiting item out")
    func sharedReads() throws {
        let library = try Library()
        let controller = library.controller
        let id = try library.meeting("Standup")
        controller.updateConfig {
            $0.customMeetingTemplates = [CustomMeetingTemplate(id: "synthetic", name: "Weekly", prompt: "Summarize", icon: "doc")]
        }
        controller.syncAppState()
        let day = (start: Date().addingTimeInterval(-3_600), end: Date().addingTimeInterval(3_600))
        #expect(try library.store.meetings(startingFrom: day.start, to: day.end).map(\.id) == [id])

        controller.requestDeleteMeeting(id: id)
        controller.requestDeleteMeetingTemplate(id: "synthetic")
        #expect(try library.store.meetings(startingFrom: day.start, to: day.end, excludingPending: true).isEmpty)
        // A read that decides something still finds it.
        #expect(try library.store.meetings(startingFrom: day.start, to: day.end).map(\.id) == [id])
        #expect(!controller.availableMeetingTemplates().contains { $0.id == "synthetic" })
        #expect(controller.customMeetingTemplates().isEmpty)
        // The row itself stays stored, and the reads that clean up files still see it.
        #expect(try library.store.recentMeetings(limit: nil).map(\.id) == [id])

        controller.pendingDeletes.undo()
        #expect(try library.store.meetings(startingFrom: day.start, to: day.end, excludingPending: true).map(\.id) == [id])
        #expect(controller.availableMeetingTemplates().contains { $0.id == "synthetic" })
    }

    @Test("The notice moves no row, and the list can scroll its last row clear of it")
    func noticeFloats() async throws {
        let library = try Library()
        // A list of its own: its made-up item stands in no library.
        let pending = PendingDeletes()
        pending.wait = { _ in try await Task.sleep(for: .seconds(3600)) }
        let rows = RowPlace()
        let host = NSHostingView(rootView: FloatProbe(pending: pending, place: rows))
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 600, height: 400),
                              styleMask: [.borderless], backing: .buffered, defer: true)
        window.contentView = host
        func settle() async throws {
            for _ in 0..<10 {
                host.layoutSubtreeIfNeeded()
                try await Task.sleep(for: .milliseconds(20))
            }
        }
        func scrollable() -> CGFloat {
            func find(_ view: NSView) -> NSScrollView? {
                (view as? NSScrollView) ?? view.subviews.lazy.compactMap(find).first
            }
            guard let scroll = find(host), let document = scroll.documentView else { return 0 }
            return document.frame.height + scroll.contentInsets.bottom
        }
        try await settle()
        let (before, length) = (rows.first, scrollable())

        pending.add(PendingDelete(kind: .dictation, ids: ["1"], commit: {}))
        try await settle()
        #expect(rows.first == before)
        #expect(scrollable() > length + 20, "\(scrollable()) against \(length)")

        pending.undo()
        try await settle()
        #expect(rows.first == before)
        #expect(scrollable() == length)
    }

    @Test("Turning private mode on or off ends only the waiting chats")
    func privacy() throws {
        let library = try Library()
        let controller = library.controller
        let id = try library.meeting("Standup")
        let chats = MeetingChatStore(databaseURL: library.store.resolvedDatabaseURL)
        let session = try chats.createSession(scope: MeetingChatScope(selection: .meetings([])), title: "Synthetic")
        controller.syncAppState()
        controller.requestDeleteMeeting(id: id)
        controller.requestDeleteChat(id: session.id, in: MeetingChatCoordinator(databaseURL: library.store.resolvedDatabaseURL))

        controller.resetChatForPrivacyTransition()
        #expect(!(try chats.sessions()).contains { $0.id == session.id })
        #expect(try library.store.meeting(id: id) != nil)
        #expect(controller.pendingDeletes.message == "Meeting deleted")
        controller.pendingDeletes.undo()
        #expect(library.shownMeetings.contains(id))
    }

    @Test("A delete asked or an undo pressed while a commit runs counts")
    func duringCommit() {
        let pending = PendingDeletes()
        pending.wait = { _ in try await Task.sleep(for: .seconds(3600)) }
        var ran: [String] = []
        func entry(_ id: String, then: @escaping @MainActor () -> Void = {}) -> PendingDelete {
            PendingDelete(kind: .dictation, ids: [id], commit: { ran.append(id); then() })
        }
        // As under an alert: another delete arrives while the first one runs.
        pending.add(entry("1") { pending.add(entry("3")) })
        pending.add(entry("2"))
        pending.commit()
        #expect(ran == ["1", "2"])
        #expect(pending.ids(.dictation) == ["3"])
        pending.undo()

        ran = []
        pending.add(entry("4") { pending.undo() })
        pending.add(entry("5"))
        pending.commit()
        #expect(ran == ["4"])
        #expect(pending.isEmpty)
    }

    @Test("An item another writer removed leaves the notice")
    func vanished() throws {
        let library = try Library()
        let controller = library.controller
        let folder = try library.store.createFolder(name: "Harbour")
        controller.syncAppState()
        controller.requestDeleteFolder(id: folder)
        try library.store.deleteFolder(id: folder)
        controller.syncAppState()
        #expect(controller.pendingDeletes.isEmpty)
    }

    @Test("A removed cleanup prompt, style or app rule ends its wait and the pages hear of it")
    func vanishedSettings() throws {
        let library = try Library()
        let controller = library.controller
        controller.updateConfig {
            $0.customTranscriptCleanupPrompts = [CustomTranscriptCleanupPrompt(id: "prompt", name: "Plain", prompt: "Tidy")]
            $0.dictationFormattingTemplates = [DictationFormattingTemplate(id: "style", name: "Short", formatting: .unchanged)]
            $0.dictationAppFormattingRules = [DictationAppFormattingRule(bundleID: "com.example.notes", appName: "Notes")]
        }
        controller.requestDeleteCleanupPrompt(id: "prompt")
        controller.requestRemoveDictationFormattingTemplate(id: "style")
        controller.requestRemoveDictationFormattingApp(bundleID: "com.example.notes")
        let before = controller.pendingDeletes.generation
        controller.updateConfig {
            $0.customTranscriptCleanupPrompts = []
            $0.dictationFormattingTemplates = []
            $0.dictationAppFormattingRules = []
        }
        #expect(controller.pendingDeletes.isEmpty)
        #expect(controller.pendingDeletes.generation > before)

        let pending = PendingDeletes()
        var heard = 0
        pending.changed = { heard += 1 }
        pending.wait = { _ in try await Task.sleep(for: .seconds(3600)) }
        pending.add(PendingDelete(kind: .word, ids: ["gone"], commit: {}))
        pending.forgetVanished { _ in true }
        #expect(heard == 2)
    }

    @Test("Creating a waiting meeting from its calendar event takes the delete back and opens it")
    func createFromCalendarDuringWait() throws {
        let library = try Library()
        let controller = library.controller
        let start = Date().addingTimeInterval(3_600)
        let event = UnifiedCalendarEvent(
            id: "synthetic-event", title: "Planning", startDate: start,
            endDate: start.addingTimeInterval(1_800), isAllDay: false, source: .eventKit)
        controller.createMeetingFromCalendarEvent(event, folderID: nil)
        let id = try #require(library.store.recentMeetings(limit: nil).first?.id)
        let other = try library.meeting("Standup")
        controller.syncAppState()
        controller.requestDeleteMeeting(id: id)
        controller.requestDeleteMeeting(id: other)

        controller.createMeetingFromCalendarEvent(event, folderID: nil)
        #expect(try library.store.recentMeetings(limit: nil).count == 2)
        #expect(!controller.pendingDeletes.hides(.meeting, id))
        #expect(controller.pendingDeletes.hides(.meeting, other))
        #expect(controller.appState.meetingsNavigationState == .document(id))
        #expect(controller.appState.selectedMeetingID == id)
    }

    @Test("An open search preview of a waiting item empties, a spoken command's too")
    func searchPreview() async throws {
        let library = try Library()
        let controller = library.controller
        let id = try library.meeting("Standup")
        let now = Date()
        try library.store.insertDictation(text: "synthetic words", durationSeconds: 1, startedAt: now, endedAt: now)
        let dictation = try #require(library.store.recentDictations(limit: 1).first?.id)
        let worker = controller.globalSearchWorker
        func result(_ kind: GlobalSearchKind, _ sourceID: Int64) -> GlobalSearchResult {
            GlobalSearchResult(kind: kind, sourceID: String(sourceID), date: now, title: "", excerpt: "",
                               appName: "", bundleID: "", mediaAvailable: false)
        }
        controller.requestDeleteMeeting(id: id)
        controller.requestDeleteDictation(id: dictation)
        await worker.hide(controller.hiddenSearchResults)
        for waiting in [result(.meeting, id), result(.dictation, dictation), result(.command, dictation)] {
            let preview = GlobalSearchPreview()
            preview.show("synthetic words", source: waiting)
            _ = await preview.refresh { try await worker.destination(for: $0) }
            #expect(preview.text == nil)
        }
        controller.pendingDeletes.undo()
        await worker.hide(controller.hiddenSearchResults)
        #expect(try await worker.destination(for: result(.dictation, dictation)) != nil)
    }

    @Test("A normal quit really deletes what still waits")
    func quit() async throws {
        let library = try Library()
        let id = try library.meeting("Standup")
        library.controller.syncAppState()
        library.controller.requestDeleteMeeting(id: id)
        await library.controller.shutdown(discardScreenRecording: {}, cleanupAudioDevices: {})
        #expect(try library.store.meeting(id: id) == nil)
    }

    @Test("A process killed during the seconds leaves everything stored")
    func killed() async throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("pending-delete-killed", isDirectory: true)
        try? FileManager.default.removeItem(at: directory)
        defer { try? FileManager.default.removeItem(at: directory) }
        await #expect(processExitsWith: .signal(SIGKILL)) { [path = directory.path as String] in
            try await MainActor.run {
                let library = try Library(directory: URL(fileURLWithPath: path, isDirectory: true))
                let folder = try library.store.createFolder(name: "Harbour")
                let id = try library.meeting("Standup", folder: folder)
                library.controller.updateConfig { $0.customWords = [CustomWord(word: "Skilled", replacement: nil)] }
                library.controller.syncAppState()
                library.controller.requestDeleteMeeting(id: id)
                library.controller.requestDeleteFolder(id: folder)
                let word = library.controller.config.customWords[0].id
                library.controller.requestRemoveCustomWords(ids: [word], words: 1)
                // Only a library with all three waiting reaches the kill; anything else exits cleanly and fails.
                if library.shownMeetings.isEmpty, library.controller.appState.folders.isEmpty,
                   library.controller.appState.config.customWords.isEmpty {
                    kill(getpid(), SIGKILL)
                }
            }
        }
        let store = DictationStore(databaseURL: directory.appendingPathComponent("test.db"))
        let folders = try store.listFolders()
        #expect(folders.map(\.name) == ["Harbour"])
        #expect(try store.recentMeetings(limit: 10).map(\.folderID) == folders.map { Optional($0.id) })
        #expect(makeTestConfigStore(supportDirectory: directory).load().customWords.map(\.word) == ["Skilled"])
    }
}
