// ───────────────────────────────────────────────────────────────
// MODULE: Removal And Speech Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// What a key does to a name, what VoiceOver hears in a search, and what a delete leaves behind.
import AppKit
import Foundation
import Observation
import SQLite3
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

@MainActor
@Observable
private final class PanelHolder {
    var selected: String? = "open"
    var query = ""
}

private struct HeldPanel: View {
    let holder: PanelHolder
    let sections: [TranscriberActionSection]

    var body: some View {
        @Bindable var holder = holder
        TranscriberActionPanel(sections: sections, selectedID: holder.selected, query: $holder.query, onRun: { _ in })
    }
}

/// Keeps what would be said to VoiceOver.
@MainActor
private final class Heard {
    private(set) var lines: [String] = []
    private let voice = TranscriberToastSpeech.say

    init() {
        TranscriberToastSpeech.forget()
        TranscriberToastSpeech.say = { [weak self] in self?.lines.append($0) }
    }

    func stop() { TranscriberToastSpeech.say = voice }
}

@MainActor
@Suite("Removal and speech", .serialized)
struct RemovalAndSpeechTests {
    private func temporaryDirectory() -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("removal-speech-\(UUID().uuidString)")
    }

    private func makeController(_ directory: URL) throws -> TranscriberController {
        let store = DictationStore(databaseURL: directory.appendingPathComponent("test.db"))
        try store.migrateIfNeeded()
        return TranscriberController(
            runtime: RuntimePaths(repoRoot: directory, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store, configStore: makeTestConfigStore(supportDirectory: directory))
    }

    private func source(_ path: String) throws -> String {
        try String(contentsOf: URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/\(path)"), encoding: .utf8)
    }

    /// Makes every delete from one table fail inside the store.
    private func blockDeletes(from table: String, at database: URL) throws {
        var db: OpaquePointer?
        try #require(sqlite3_open_v2(database.path, &db, SQLITE_OPEN_READWRITE, nil) == SQLITE_OK)
        defer { sqlite3_close(db) }
        let sql = "CREATE TRIGGER forced_delete BEFORE DELETE ON \(table) BEGIN SELECT RAISE(ABORT, 'forced'); END"
        try #require(sqlite3_exec(db, sql, nil, nil, nil) == SQLITE_OK)
    }

    @Test("Command-R renames on the meeting page as in the list, and Control-Command-R writes the summary")
    func renameKeyIsOneKey() throws {
        let state = MeetingDetailChromeState(status: .completed, documentMode: .notes)
        let items = MeetingDetailActionLogic.groups(state).flatMap(\.items)
        let rename = try #require(items.first { $0.id == .rename })
        #expect(rename.shortcut == MeetingsBottomEdge.renameShortcut)
        #expect(rename.symbol == "pencil")
        #expect(MeetingDetailShortcuts.regenerate == TranscriberShortcut("r", [.command, .control]))
        #expect(MeetingDetailShortcuts.pageShortcuts.contains(MeetingsBottomEdge.renameShortcut))
        #expect(Set(MeetingDetailShortcuts.pageShortcuts).count == MeetingDetailShortcuts.pageShortcuts.count)
        #expect(MeetingCopy.Delete.title == "Delete this meeting?")
    }

    @Test("Global search says how many rows a typed query found and which row the arrows choose")
    func searchSpeaks() async {
        let heard = Heard()
        defer { heard.stop() }
        let rows = ["Alpha standup", "Beta review"].map {
            GlobalSearchResult(kind: .meeting, sourceID: $0, date: Date(), title: $0, excerpt: "",
                               appName: "", bundleID: "", mediaAvailable: false)
        }
        let model = GlobalSearchPresentation()
        await model.refreshResponse(GlobalSearchRequest(text: "a"), typed: true) { _ in .init(results: rows) }
        #expect(heard.lines.last?.hasPrefix("2 results") == true, "\(heard.lines)")
        model.move(1)
        #expect(heard.lines.last == model.results.last.map { "\($0.title), 2 of 2" }, "\(heard.lines)")
    }

    @Test("The action panel says the row the arrows choose and the count after typing")
    func panelSpeaks() async {
        let heard = Heard()
        defer { heard.stop() }
        let holder = PanelHolder()
        let sections = [TranscriberActionSection(id: "one", actions: [
            TranscriberAction(id: "open", title: "Open meeting", symbol: "doc") {},
            TranscriberAction(id: "move", title: "Move to folder", symbol: "folder") {},
        ])]
        let probe = RenderedViewProbe(AnyView(HeldPanel(holder: holder, sections: sections)), width: 400, height: 400)
        defer { probe.close() }
        await probe.settle()
        holder.selected = "move"
        await probe.settle()
        #expect(heard.lines == ["Move to folder, 2 of 2"], "\(heard.lines)")
        holder.query = "move"
        await probe.settle()
        #expect(heard.lines.last?.hasPrefix("1 result") == true, "\(heard.lines)")
    }

    @Test("A deleted folder is said, and a delete that fails names the folder and offers Try again")
    func folderDeleteSpeaks() throws {
        let directory = temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let controller = try makeController(directory)
        let gone = try controller.dictationStore.createFolder(name: "Workshops")
        let kept = try controller.dictationStore.createFolder(name: "Halvik")
        controller.syncAppState()
        controller.deleteFolder(id: gone)
        #expect(controller.appState.filingNotice?.message.contains("Workshops") == true)
        #expect(controller.appState.filingNotice?.failed == false)

        try blockDeletes(from: "meeting_folders", at: controller.dictationStore.resolvedDatabaseURL)
        controller.deleteFolder(id: kept)
        let notice = controller.appState.filingNotice
        #expect(notice?.failed == true)
        #expect(notice?.title?.contains("Halvik") == true, "\(String(describing: notice?.title))")
        #expect(controller.appState.folders.contains { $0.id == kept })
    }

    @Test("A deleted template is said by name")
    func templateDeleteSpeaks() throws {
        let directory = temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let controller = try makeController(directory)
        controller.updateConfig {
            $0.customMeetingTemplates = [CustomMeetingTemplate(id: "t1", name: "Follow-up", prompt: "## Summary",
                                                               icon: "person.2.fill")]
        }
        controller.deleteCustomMeetingTemplate(id: "t1")
        #expect(controller.appState.filingNotice?.message.contains("Follow-up") == true)
    }

    @Test("A deleted chat is said by name, and a delete that fails names the chat that stays")
    func chatDeleteSpeaks() async throws {
        let heard = Heard()
        defer { heard.stop() }
        let directory = temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let database = directory.appendingPathComponent("test.db")
        try DictationStore(databaseURL: database).migrateIfNeeded()
        let chats = MeetingChatStore(databaseURL: database)
        let first = try chats.createSession(scope: .init(selection: .meetings([])), title: "Budget questions")
        let second = try chats.createSession(scope: .init(selection: .meetings([])), title: "Launch plan")
        let coordinator = MeetingChatCoordinator(databaseURL: database)
        coordinator.selectChat(id: first.id)
        for _ in 0..<200 where coordinator.sessions.count < 2 { try await Task.sleep(for: .milliseconds(10)) }
        await coordinator.deleteChat(id: first.id)
        #expect(heard.lines.contains { $0.contains("Budget questions") }, "\(heard.lines)")

        try blockDeletes(from: "meeting_chat_sessions", at: database)
        await coordinator.deleteChat(id: second.id)
        #expect(coordinator.errorMessage?.contains("Launch plan") == true, "\(coordinator.errorMessage ?? "nil")")
    }

    @Test("Both chat delete dialogs name the chat and say what goes")
    func chatDialogsNameTheChat() throws {
        for file in ["meeting-chat-view.swift", "chat-popover-chrome.swift"] {
            let code = try source(file)
            #expect(code.contains("ChatPopoverCopy.deleteChatTitle("), "\(file)")
            #expect(code.contains("ChatPopoverCopy.deleteChatMessage"), "\(file)")
        }
    }

    @Test("A delete in the Dictionary passes the cursor to the neighbouring word")
    func deleteKeepsThePlace() async throws {
        let library = SampleLibrary.preview()
        DictionaryBrowserState.shared.reset()
        let probe = RenderedViewProbe(AnyView(DictionaryView(appState: library.controller.appState,
                                                             controller: library.controller)),
                                      width: 1225, height: 900, actsAsKey: true)
        defer {
            DictionaryBrowserState.shared.reset()
            probe.close()
            try? FileManager.default.removeItem(at: library.support)
        }
        await probe.settle(30)
        let words = library.controller.appState.config.customWords
        let names = Set(words.map { $0.replacement ?? $0.word })
        /// The word rows from the top of the list down, by the name each starts with.
        func rows() -> [(name: String, node: RenderedAccessibilityNode)] {
            var found: [(String, RenderedAccessibilityNode)] = []
            for node in probe.nodes.sorted(by: { $0.frame.midY > $1.frame.midY }) {
                guard let name = names.first(where: { node.label?.hasPrefix("\($0), ") == true }),
                      !found.contains(where: { $0.0 == name }) else { continue }
                found.append((name, node))
            }
            return found
        }
        let before = rows()
        try #require(before.count > 3, "\(probe.strings)")
        #expect(before[2].node.press(), "the word row takes no press")
        await probe.settle(20)
        try #require(rows().filter(\.node.isSelected).map(\.name) == [before[2].name],
                     "\(rows().filter(\.node.isSelected).map(\.name))")
        library.controller.removeCustomWords(ids: Set(words.filter { ($0.replacement ?? $0.word) == before[2].name }.map(\.id)))
        await probe.settle(20)
        let chosen = rows().filter(\.node.isSelected).map(\.name)
        #expect(chosen == [before[3].name], "\(chosen), rows were \(before.map(\.name))")
    }

    @Test("Deleting a voice sample raises the notice, and a filtered page with no match counts nothing")
    func pagesUseTheNotice() throws {
        #expect(try source("people-view.swift").contains("requestDeleteVoiceSample("))
        #expect(try source("folders-page.swift").contains("context.rows.isEmpty && (!foldersQuery.isEmpty || hasListFilters)"))
    }
}
