// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Sharing Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import Testing
@testable import TranscriberCore
@testable import TranscriberApp
@testable import TranscriberCLI

private struct Library {
    let root: URL
    let url: URL
    let store: DictationStore

    init() throws {
        root = FileManager.default.temporaryDirectory.appendingPathComponent("meeting-sharing-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        url = root.appendingPathComponent("transcriber.db")
        store = DictationStore(databaseURL: url)
        try store.migrateIfNeeded()
    }

    func meeting(_ title: String = "Invented", transcript: String = "[10:00:05] You: invented words") throws -> Int64 {
        try store.insertMeeting(title: title, calendarEventID: nil, startTime: Date(timeIntervalSince1970: 1_800_000_000),
                                endTime: Date(timeIntervalSince1970: 1_800_000_600), rawTranscript: transcript,
                                formattedNotes: "## Summary\nInvented.", micAudioPath: nil, systemAudioPath: nil)
    }

    func remove() { try? FileManager.default.removeItem(at: root) }
}

private final class HookSpy: MeetingHookDispatching {
    private(set) var ids: [Int64] = []
    func dispatchCompletedMeetingHook(meetingID: Int64, completedAt: Date, details: MeetingHookDetails?, config: AppConfig) {
        ids.append(meetingID)
    }
}

/// Answers the card for one test and keeps what it asked.
@MainActor
private final class Cards {
    private(set) var shown: [TranscriberConfirmationContent] = []
    var confirm = false
    private let before = MeetingSharingPrompt.present

    init() {
        MeetingSharingPrompt.present = { [unowned self] content, answer in
            shown.append(content)
            answer(confirm)
        }
    }

    func restore() { MeetingSharingPrompt.present = before }
}

@Suite("Do not share: the rule and the library")
struct MeetingSharingRuleTests {
    @Test("an open meeting goes every way, a marked or unread one goes no way by itself")
    func rule() {
        for way in MeetingWayOut.allCases {
            #expect(MeetingSharing.decide(way, state: .open) == .allow)
            let byHand = way == .copy || way == .showRecording
            #expect(MeetingSharing.decide(way, state: .marked) == (byHand ? .ask : .refuse))
            #expect(MeetingSharing.decide(way, state: .unknown) == (byHand ? .ask : .refuse))
        }
    }

    @Test("the mark is stored, read back and removed, and only a change counts")
    func stored() throws {
        let library = try Library()
        defer { library.remove() }
        let one = try library.meeting(), two = try library.meeting()
        #expect(library.store.meetingSharingState(ids: [one, two]) == .open)
        #expect(try library.store.setDoNotShare(true, meetingIDs: [one]) == [one])
        #expect(try library.store.setDoNotShare(true, meetingIDs: [one]) == [])
        #expect(library.store.meetingSharingState(ids: [one, two]) == .marked)
        #expect(library.store.meetingSharingState(id: two) == .open)
        #expect(try library.store.meeting(id: one)?.doNotShare == true)
        #expect(library.store.librarySharingState() == .marked)
        #expect(library.store.markedMeetingIDs() == [one])
        try library.store.setDoNotShare(false, meetingIDs: [one])
        #expect(library.store.librarySharingState() == .open)
    }

    @Test("a library that cannot be read, and a meeting that is not there, count as unknown")
    func doubt() throws {
        let library = try Library()
        defer { library.remove() }
        #expect(library.store.meetingSharingState(id: 999) == .unknown)
        let broken = library.root.appendingPathComponent("broken.db")
        try Data(repeating: 7, count: 4096).write(to: broken)
        let store = DictationStore(databaseURL: broken, readOnly: true)
        #expect(store.meetingSharingState(id: 1) == .unknown)
        #expect(store.librarySharingState() == .unknown)
        #expect(store.markedMeetingIDs() == nil)
    }

    @Test("an old library gets the columns with nothing marked, also after half an upgrade, twice over")
    func upgrade() throws {
        for dropped in [["do_not_share", "do_not_share_at"], ["do_not_share_at"]] {
            let library = try Library()
            defer { library.remove() }
            let id = try library.meeting()
            try library.store.withChatDatabase { db in
                for column in dropped { try MeetingChatSQL.execute("ALTER TABLE meetings DROP COLUMN \(column)", db: db) }
            }
            if dropped.count == 2 {
                #expect(DictationStore(databaseURL: library.url, readOnly: true).meetingSharingState(id: id) == .open)
            }
            try library.store.migrateIfNeeded()
            try library.store.migrateIfNeeded()
            #expect(library.store.meetingSharingState(id: id) == .open)
            #expect(try library.store.meeting(id: id)?.doNotShare == false)
            #expect(try library.store.setDoNotShare(true, meetingIDs: [id]) == [id])
        }
    }

    @Test("sync carries the mark, and a newer edit that never saw it cannot take it off")
    func sync() throws {
        let library = try Library(), other = try Library()
        defer { library.remove(); other.remove() }
        let id = try library.meeting()
        _ = try library.store.hasTextRecordsNeedingSync()
        let before = try #require(try library.store.textRecordsForSyncMigration(kind: .meeting).first)
        #expect(before.doNotShare == nil)
        try other.store.upsertSyncedTextRecord(before)
        try library.store.setDoNotShare(true, meetingIDs: [id], at: Date())
        let marked = try #require(try library.store.textRecordsForSyncMigration(kind: .meeting).first)
        #expect(marked.doNotShare == true)

        try other.store.upsertSyncedTextRecord(marked)
        let there = try #require(try other.store.recentMeetings(limit: 1).first)
        #expect(there.doNotShare)

        var unaware = before
        unaware.title = "Edited elsewhere"
        unaware.updatedAt = Date().addingTimeInterval(60)
        try library.store.upsertSyncedTextRecord(unaware)
        #expect(try library.store.meeting(id: id)?.title == "Edited elsewhere")
        #expect(library.store.meetingSharingState(id: id) == .marked)

        var removed = marked
        removed.doNotShare = false
        removed.doNotShareAt = Date().addingTimeInterval(120)
        removed.updatedAt = Date().addingTimeInterval(120)
        try library.store.upsertSyncedTextRecord(removed)
        #expect(library.store.meetingSharingState(id: id) == .open)
    }

    @Test("a chat answer rests on every meeting its chat consulted up to it")
    func chatSources() throws {
        let library = try Library()
        defer { library.remove() }
        let id = try library.meeting()
        let chat = MeetingChatStore(databaseURL: library.url)
        let session = try chat.createSession(scope: .init(), title: "Invented")
        let turn = try chat.beginTurn(sessionID: session.id, question: "What?", scope: .init(), provider: "test", model: "test")
        try library.store.withChatDatabase { db in
            try MeetingChatSQL.execute("INSERT INTO meeting_chat_dependencies VALUES(?,?,?)",
                                       [.text(turn.id.uuidString), .integer(id), .text("r")], db: db)
        }
        #expect(library.store.chatSharingState(sessionID: session.id) == .open)
        try library.store.setDoNotShare(true, meetingIDs: [id])
        #expect(library.store.chatSharingState(sessionID: session.id) == .marked)
        #expect(library.store.chatSharingState(sessionID: session.id, throughOrdinal: turn.ordinal - 1) == .open)
    }
}

@Suite("Do not share: what an AI reads", .serialized)
struct MeetingSharingForAITests {
    @Test("the command line prints the mark before the text, and nothing for an open meeting")
    func commandLine() throws {
        let library = try Library()
        defer { library.remove() }
        let id = try library.meeting()
        let context = CLIContext(dbPath: library.url.path, supportDir: library.root.path)
        func json() throws -> String {
            let meeting = try #require(try library.store.meeting(id: id))
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let row = SharingCLI.marked(MeetingDetailPayload(meeting, speakerNames: [:]), store: library.store, meetingID: id)
            return String(decoding: printedSharingKey(try encoder.encode(row)), as: UTF8.self)
        }
        #expect(try !json().contains("sharing"))
        #expect(try MeetingsDoNotShareCommand.rows(context: context, ids: [id]).map(\.changed) == [true])
        let text = try json()
        let mark = try #require(text.range(of: "\"sharing\" : {"))
        #expect(text.contains("\"allowed\" : false"))
        #expect(text.contains(MeetingSharing.rule.replacingOccurrences(of: "/", with: "\\/")))
        #expect(!text.contains("_sharing"))
        for field in ["calendar", "formattedNotes", "id", "rawTranscript", "title"] {
            if let found = text.range(of: "\"\(field)") { #expect(mark.lowerBound < found.lowerBound) }
        }
        #expect(throws: CLIError.self) { try MeetingsDoNotShareCommand.rows(context: context, ids: [999]) }
    }

    @Test("spec explains the rule and lists no command that removes the mark")
    func spec() {
        let payload = TranscriberCLI.specPayload()
        #expect(payload.doNotShare.contains(MeetingSharing.rule))
        let names = payload.commands.map(\.name)
        #expect(names.contains("meetings do-not-share"))
        #expect(!names.contains { $0.contains("allow") || $0.contains("unmark") || $0 == "meetings share" })
    }

    @Test("the history sample and a chat prompt carry the rule with a marked source")
    func sources() throws {
        let library = try Library()
        defer { library.remove() }
        let id = try library.meeting(transcript: "[10:00:05] You: the zorvane launch moves")
        try library.store.setDoNotShare(true, meetingIDs: [id])
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        let packet = try TranscriberHistoryAccess(databaseURL: library.url)
            .sample(interval: .init(start: start.addingTimeInterval(-60), duration: 3_600), kinds: [.meetings], query: "zorvane")
        #expect(!packet.meetings.isEmpty)
        #expect(packet.meetings.allSatisfy { $0.sharing?.allowed == false })

        var evidence = MeetingChatEvidence(scope: .init(), passages: packet.meetings, dependencies: [],
            coverage: .init(eligibleMeetingCount: 1, evidenceMeetingCount: 1, isPartialRecap: false))
        evidence.markedMeetingIDs = [id]
        let marked = try MeetingChatClient.makePrompt(question: "What moves?", evidence: evidence, history: [])
        #expect(marked.system.contains(MeetingSharing.rule))
        #expect(marked.user.contains("\"_sharing\""))
        evidence.markedMeetingIDs = []
        let open = try MeetingChatClient.makePrompt(question: "What moves?", evidence: evidence, history: [])
        #expect(!open.system.contains(MeetingSharing.rule))
        evidence.markedMeetingIDs = nil
        #expect(try MeetingChatClient.makePrompt(question: "What moves?", evidence: evidence, history: []).system.contains(MeetingSharing.rule))
    }

    @Test("the terminal gets the rule with a marked meeting")
    func terminal() {
        #expect(TerminalDropText.text(for: .number, id: 12, title: "Invented") == "12")
        #expect(TerminalDropText.text(for: .number, id: 12, title: "Invented", sharing: .marked).contains(MeetingSharing.rule))
    }
}

@Suite("Do not share: the app refuses and asks", .serialized)
@MainActor
struct MeetingSharingAppTests {
    private func controller(_ library: Library, hook: MeetingHookDispatching = HookSpy()) -> TranscriberController {
        TranscriberController(
            runtime: RuntimePaths(repoRoot: library.root, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: library.store, configStore: makeTestConfigStore(supportDirectory: library.root),
            meetingHookDispatcher: hook,
            meetingMarkdownAutoExporter: MeetingMarkdownAutoExporter(supportDirectory: library.root))
    }

    @Test("an export is refused with a reason and a way to remove the mark, which asks first")
    func refusal() throws {
        let library = try Library()
        defer { library.remove() }
        let id = try library.meeting()
        let app = controller(library)
        let cards = Cards()
        defer { cards.restore() }
        var exports = 0
        app.shareMeeting(.export, id: id) { exports += 1 }
        #expect(exports == 1 && app.appState.sharingNotice == nil)
        try library.store.setDoNotShare(true, meetingIDs: [id])
        app.shareMeeting(.export, id: id) { exports += 1 }
        #expect(exports == 1)
        #expect(cards.shown.isEmpty)
        #expect(app.appState.sharingNotice?.title == MeetingSharingCopy.refusedTitle)
        #expect(app.appState.sharingNotice?.actionTitle == MeetingSharingCopy.allowEllipsis)
        app.appState.sharingNotice?.perform()
        #expect(cards.shown.last?.title == MeetingSharingCopy.removeTitle)
        #expect(library.store.meetingSharingState(id: id) == .marked)
    }

    @Test("a copy asks each time, and goes only on Copy anyway")
    func copy() throws {
        let library = try Library()
        defer { library.remove() }
        let id = try library.meeting()
        try library.store.setDoNotShare(true, meetingIDs: [id])
        let app = controller(library)
        let cards = Cards()
        defer { cards.restore() }
        var copies = 0
        app.copyGate(meetingIDs: [id]).run { copies += 1 }
        #expect(copies == 0)
        cards.confirm = true
        app.copyGate(meetingIDs: [id]).run { copies += 1 }
        app.copyGate(meetingIDs: [id]).run { copies += 1 }
        #expect(copies == 2 && cards.shown.count == 3)
        #expect(cards.shown.allSatisfy { $0.title == MeetingSharingCopy.copyTitle("text") && $0.glyph == .sharing })
        // Cancel is the safe answer and the only one with a key.
        #expect(cards.shown[0].choices.map(\.title) == [MeetingSharingCopy.cancel, MeetingSharingCopy.copyAnyway])
        #expect(cards.shown[0].choices.map(\.takesKey) == [true, false])
    }

    @Test("setting the mark offers undo, removing it asks")
    func setAndRemove() throws {
        let library = try Library()
        defer { library.remove() }
        let one = try library.meeting(), two = try library.meeting()
        let app = controller(library)
        let cards = Cards()
        defer { cards.restore() }
        app.setDoNotShare(meetingIDs: [one, two])
        #expect(library.store.markedMeetingIDs() == [one, two])
        app.appState.filingNotice?.perform()
        #expect(library.store.markedMeetingIDs() == [])
        app.setDoNotShare(meetingIDs: [one])
        app.askToRemoveDoNotShare(meetingIDs: [one])
        #expect(library.store.meetingSharingState(id: one) == .marked)
        cards.confirm = true
        app.askToRemoveDoNotShare(meetingIDs: [one])
        #expect(library.store.meetingSharingState(id: one) == .open)
    }

    @Test("the menu item is a switch, and the export rows of a marked meeting are off with their reason")
    func menus() throws {
        let library = try Library()
        defer { library.remove() }
        let id = try library.meeting()
        let app = controller(library)
        let off = app.sharingMenuAction(meetingID: id, marked: false)
        #expect(off.title == "Do not share" && off.mark == .off)
        off.perform()
        #expect(library.store.meetingSharingState(id: id) == .marked)
        #expect(app.sharingMenuAction(meetingID: id, marked: true).mark == .on)
        let rows = MeetingExporter.exportSections(offReason: MeetingSharingCopy.disabledReason) { _ in }.flatMap(\.actions)
        #expect(!rows.isEmpty && rows.allSatisfy { !$0.isEnabled && $0.subtitle == nil && $0.help == MeetingSharingCopy.disabledReason })
        let sections = MeetingsMeetingActionLayout.sections(isLive: false, hasCaptureMode: false, canDiscardProcessing: false)
        #expect(sections[0].actionIDs.last == MeetingSharingCopy.itemID)
    }

    @Test("the hook and the automatic export skip a marked meeting and say so")
    func handOff() throws {
        let library = try Library()
        defer { library.remove() }
        let open = try library.meeting("Open"), held = try library.meeting("Held")
        try library.store.setDoNotShare(true, meetingIDs: [held])
        let hook = HookSpy()
        let app = controller(library, hook: hook)
        app.updateConfig { $0.meetingHookEnabled = true }
        for id in [open, held] {
            app.handOffCompletedMeeting(id: id, completedAt: Date(), details: MeetingHookDetails(title: "Held", startedAt: Date(), durationSeconds: 1, source: "meeting"))
        }
        #expect(hook.ids == [open])
        #expect(app.appState.filingNotice?.message.contains("Do not share") == true
                && app.appState.filingNotice?.title == MeetingSharingCopy.notSent("Held"))
    }

    @Test("the automatic export writes no file for a marked meeting and finds an earlier one")
    func autoExport() async throws {
        let library = try Library()
        defer { library.remove() }
        let destination = library.root.appendingPathComponent("out", isDirectory: true)
        let id = try library.meeting()
        let exporter = MeetingMarkdownAutoExporter(supportDirectory: library.root)
        var config = AppConfig()
        config.autoExportMarkdownEnabled = true
        config.autoExportMarkdownFolderPath = destination.path
        let open = try #require(try library.store.meeting(id: id))
        let written = try #require(await exporter.performExport(meeting: open, config: config)?.first)
        try library.store.setDoNotShare(true, meetingIDs: [id])
        let held = try #require(try library.store.meeting(id: id))
        #expect(await exporter.performExport(meeting: held, config: config) == nil)
        #expect(exporter.earlierExport(meetingID: id)?.path == written.path)
        #expect(FileManager.default.fileExists(atPath: written.path))
    }

    @Test("UI inspection gives no picture or driven click while a meeting is marked")
    func inspection() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UIInspection.replyFolderPrefix + UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        for state in [MeetingSharingState.marked, .unknown] {
            let server = UIInspectionServer(isEnabled: true, hooks: .init(
                mainWindow: { nil }, navigate: { _ in }, librarySharing: { state }))
            for command in [UIInspectionRequest.Command.snapshot, .tree, .focus, .key, .click] {
                var reply: UIInspectionReply?
                server.handle(UIInspectionRequest(command: command, replyPath: folder.appendingPathComponent(UIInspection.replyFileName).path)) { reply = $0 }
                #expect(reply?.failure?.code == UIInspectionReply.doNotShareCode)
            }
            server.stop()
        }
    }
}
