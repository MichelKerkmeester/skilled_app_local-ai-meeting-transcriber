// ───────────────────────────────────────────────────────────────
// MODULE: File Import Command Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
import TranscriberCore
@testable import TranscriberCLI

@Suite("File import command", .serialized)
struct FileImportCommandTests {
    private struct Fixture {
        let root: URL
        let input: URL
        let databaseURL: URL
        let context: CLIContext

        init() throws {
            root = FileManager.default.temporaryDirectory
                .appendingPathComponent("transcriber-file-import-cli-\(UUID().uuidString)", isDirectory: true)
            input = root.appendingPathComponent("input", isDirectory: true)
            try FileManager.default.createDirectory(at: input, withIntermediateDirectories: true)
            databaseURL = root.appendingPathComponent("transcriber.db")
            let store = DictationStore(databaseURL: databaseURL)
            try store.migrateIfNeeded()
            context = CLIContext(dbPath: databaseURL.path, supportDir: root.path)
        }

        func remove() { try? FileManager.default.removeItem(at: root) }

        func write(_ name: String, _ text: String) throws -> String {
            let url = input.appendingPathComponent(name)
            try FileManager.default.createDirectory(at: input, withIntermediateDirectories: true)
            try Data(text.utf8).write(to: url)
            return url.path
        }

        var store: DictationStore { DictationStore(databaseURL: databaseURL) }
    }

    @Test("A preview without yes writes nothing and with yes stores and reads back")
    func previewAndWrite() throws {
        let fixture = try Fixture()
        defer { fixture.remove() }
        let path = try fixture.write("2026-12-28 Planning.md", "---\ntitle: Planning\n---\n\nBody text\n\n## Raw Transcript\n\n[00:00:05] You: Hello")
        let preview = try ImportCLI.run(context: fixture.context, paths: [path], yes: false)
        #expect(!preview.0.written)
        #expect(preview.0.confirmationRequired)
        #expect(preview.0.confirmationCommand?.contains("--yes") == true)
        #expect(preview.0.items.count == 1)
        #expect(preview.0.readyCount == 1)
        #expect(preview.0.targetFolder == "Imported")
        #expect(try fixture.store.listFolders().isEmpty)
        #expect(try fixture.store.recentMeetings(limit: 10).isEmpty)

        let written = try ImportCLI.run(context: fixture.context, paths: [path], yes: true)
        #expect(written.0.written)
        #expect(written.0.imported == 1)
        #expect(written.0.skippedMeetings == 0)
        #expect(written.0.verified == true)
        let meetingID = try #require(written.0.meetingIDs?.first)
        let meeting = try #require(try fixture.store.meeting(id: meetingID))
        #expect(meeting.source == .fileImport)
        #expect(meeting.title == "Planning")
        #expect(meeting.rawTranscript == "[00:00:05] You: Hello")
        #expect(try fixture.store.listFolders().first?.name == "Imported")
        #expect(try fixture.store.listFolders().first?.parentID == nil)
    }

    @Test("Repeating the same file says it was imported before and adds nothing")
    func repeatSkips() throws {
        let fixture = try Fixture()
        defer { fixture.remove() }
        let path = try fixture.write("notes.md", "---\ntitle: Notes\ndate: 2026-12-28\n---\n\nBody")
        let first = try ImportCLI.run(context: fixture.context, paths: [path], yes: true)
        #expect(first.0.imported == 1)

        let preview = try ImportCLI.run(context: fixture.context, paths: [path], yes: false)
        let item = try #require(preview.0.items.first)
        #expect(item.alreadyImported)
        #expect(!item.ready)
        #expect(item.warnings.contains { $0.code == "duplicate" })
        #expect(preview.0.readyCount == 0)

        let second = try ImportCLI.run(context: fixture.context, paths: [path], yes: true)
        #expect(second.0.written)
        #expect(!second.0.confirmationRequired)
        #expect(second.0.imported == 0)
        #expect(second.0.skippedMeetings == 1)
        #expect(try fixture.store.recentMeetings(limit: 10).count == 1)
    }

    @Test("A same name file with other text is previewed with a warning and added as a new meeting")
    func sameNameOtherText() throws {
        let fixture = try Fixture()
        defer { fixture.remove() }
        let path = try fixture.write("notes.md", "---\ntitle: First\ndate: 2026-12-28\n---\n\nOne")
        _ = try ImportCLI.run(context: fixture.context, paths: [path], yes: true)
        _ = try fixture.write("notes.md", "---\ntitle: Second\ndate: 2026-12-28\n---\n\nTwo")
        let preview = try ImportCLI.run(context: fixture.context, paths: [path], yes: false)
        let item = try #require(preview.0.items.first)
        #expect(!item.alreadyImported)
        #expect(item.sameNameOtherContent)
        #expect(item.ready)
        #expect(item.warnings.contains { $0.code == "sameNameOtherContent" })
        let written = try ImportCLI.run(context: fixture.context, paths: [path], yes: true)
        #expect(written.0.imported == 1)
        #expect(try fixture.store.recentMeetings(limit: 10).count == 2)
    }

    @Test("A missing path and an empty list are refused")
    func refusals() throws {
        let fixture = try Fixture()
        defer { fixture.remove() }
        #expect(throws: CLIError.self) {
            _ = try ImportCLI.run(context: fixture.context, paths: [], yes: false)
        }
        let missing = fixture.input.appendingPathComponent("missing.md").path
        do {
            _ = try ImportCLI.run(context: fixture.context, paths: [missing], yes: false)
            Issue.record("A missing path must be refused.")
        } catch let error as CLIError {
            #expect(error.errorBody.code == "invalid_input")
        }
    }

    @Test("The command spec lists import")
    func specEntry() {
        let commands = TranscriberCLI.specPayload().commands
        let entry = commands.first { $0.name == "import" }
        #expect(entry != nil)
        #expect(entry?.usage.contains("--yes") == true)
        let parsed = try? ImportCommand.parse(["notes.md", "--yes"])
        #expect(parsed?.yes == true)
        #expect(parsed?.paths == ["notes.md"])
    }
}
