// ───────────────────────────────────────────────────────────────
// MODULE: Update Notes Command Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
import TranscriberCore

private final class UpdateNotesCommandTestBundle: NSObject {}

/// Runs the built `transcriber-cli` on a temporary library, so a notes round trip is tested at
/// the command boundary an agent uses. Every call names its own store and support folder.
@Suite("Update notes command", .serialized)
struct UpdateNotesCommandTests {
    private struct Result {
        let code: Int32
        let stdout: String
        let stderr: String
        var json: [String: Any]? {
            (try? JSONSerialization.jsonObject(with: Data(stdout.utf8))) as? [String: Any]
        }
    }

    private struct Fixture {
        let directory: URL
        let support: URL
        let dbPath: String
        let store: DictationStore
        let meetingID: Int64

        init(formattedNotes: String, rawTranscript: String = "Invented transcript line.") throws {
            directory = FileManager.default.temporaryDirectory
                .appendingPathComponent("update-notes-command-\(UUID().uuidString)", isDirectory: true)
            support = directory.appendingPathComponent("support", isDirectory: true)
            try FileManager.default.createDirectory(at: support, withIntermediateDirectories: true)
            dbPath = directory.appendingPathComponent("transcriber.db").path
            store = DictationStore(databaseURL: URL(fileURLWithPath: dbPath))
            try store.migrateIfNeeded()
            let start = Date(timeIntervalSince1970: 1_775_000_000)
            meetingID = try store.insertMeeting(
                title: "Invented planning notes",
                calendarEventID: nil,
                startTime: start,
                endTime: start.addingTimeInterval(300),
                rawTranscript: rawTranscript,
                formattedNotes: formattedNotes,
                micAudioPath: nil,
                systemAudioPath: nil
            )
        }

        func close() {
            try? FileManager.default.removeItem(at: directory)
        }
    }

    private func runCLI(
        _ arguments: [String],
        fixture: Fixture,
        stdin: String? = nil
    ) throws -> Result {
        let directory = Bundle(for: UpdateNotesCommandTestBundle.self).bundleURL.deletingLastPathComponent()
        let binary = directory.appendingPathComponent("transcriber-cli")
        try #require(FileManager.default.isExecutableFile(atPath: binary.path))
        let process = Process(), output = Pipe(), errors = Pipe(), input = Pipe()
        process.executableURL = binary
        process.arguments = ["meetings"] + arguments + [
            "--db-path", fixture.dbPath,
            "--support-dir", fixture.support.path,
        ]
        var environment = ProcessInfo.processInfo.environment
        environment.removeValue(forKey: "TRANSCRIBER_DB_PATH")
        environment.removeValue(forKey: "TRANSCRIBER_SUPPORT_DIR")
        process.environment = environment
        process.standardOutput = output
        process.standardError = errors
        process.standardInput = input
        try process.run()
        if let stdin {
            input.fileHandleForWriting.write(Data(stdin.utf8))
        }
        try input.fileHandleForWriting.close()
        let data = output.fileHandleForReading.readDataToEndOfFile()
        let stderrData = errors.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        return Result(
            code: process.terminationStatus,
            stdout: String(decoding: data, as: UTF8.self),
            stderr: String(decoding: stderrData, as: UTF8.self)
        )
    }

    private func readNotes(_ fixture: Fixture) throws -> String {
        let result = try runCLI(["get", "\(fixture.meetingID)"], fixture: fixture)
        #expect(result.code == 0, "exit \(result.code), stdout \(result.stdout), stderr \(result.stderr)")
        let json = try #require(result.json)
        let data = try #require(json["data"] as? [String: Any])
        return try #require(data["formattedNotes"] as? String)
    }

    private func writeNotes(_ fixture: Fixture, _ notes: String) throws -> Result {
        try runCLI(["update-notes", "\(fixture.meetingID)", "--stdin"], fixture: fixture, stdin: notes)
    }

    private func storedNotes(_ fixture: Fixture) throws -> String {
        try #require(try fixture.store.meeting(id: fixture.meetingID)?.formattedNotes)
    }

    @Test("read change one line and write back keeps every mark")
    func readChangeOneLineWriteBack() throws {
        let stored = """
        # Launch plan

        - **Send** <span data-color="blue">Friday</span> plan to [Mia](https://example.invalid/plan) today
        - **Bold** <u>under</u> [link](https://example.invalid/plan) ~~old~~ `code` <span data-color="green">green</span>
        - Plain line
        """
        let fixture = try Fixture(formattedNotes: stored)
        defer { fixture.close() }

        let read = try readNotes(fixture)
        #expect(read == """
        # Launch plan

        - **Send** Friday plan to [Mia](https://example.invalid/plan) today
        - **Bold** <u>under</u> [link](https://example.invalid/plan) ~~old~~ `code` green
        - Plain line
        """)
        #expect(!read.contains("data-color"))

        let changed = read.replacingOccurrences(of: "today", with: "tomorrow")
        let written = try writeNotes(fixture, changed)
        #expect(written.code == 0, "exit \(written.code), stdout \(written.stdout), stderr \(written.stderr)")

        let expected = """
        # Launch plan

        - **Send** <span data-color="blue">Friday</span> plan to [Mia](https://example.invalid/plan) tomorrow
        - **Bold** <u>under</u> [link](https://example.invalid/plan) ~~old~~ `code` <span data-color="green">green</span>
        - Plain line
        """
        #expect(try storedNotes(fixture) == expected)
        #expect(try readNotes(fixture) == changed)
        #expect(try fixture.store.meeting(id: fixture.meetingID)?.rawTranscript == "Invented transcript line.")
        let payload = try #require(written.json?["data"] as? [String: Any])
        #expect((payload["formattedNotes"] as? String)?.contains("data-color") == false)
    }

    @Test("a word that occurs twice keeps the color of its own place")
    func repeatedWordKeepsItsOwnColor() throws {
        let stored = "- Ask <span data-color=\"blue\">Mia</span> then tell <span data-color=\"coral\">Mia</span> about the plan"
        let fixture = try Fixture(formattedNotes: stored)
        defer { fixture.close() }

        let read = try readNotes(fixture)
        #expect(read == "- Ask Mia then tell Mia about the plan")
        let changed = read.replacingOccurrences(of: "about the plan", with: "before Friday")
        let written = try writeNotes(fixture, changed)
        #expect(written.code == 0, "exit \(written.code), stdout \(written.stdout), stderr \(written.stderr)")
        #expect(try storedNotes(fixture)
            == "- Ask <span data-color=\"blue\">Mia</span> then tell <span data-color=\"coral\">Mia</span> before Friday")
    }

    @Test("a line that moved keeps its colors at its new place")
    func movedLineKeepsItsColors() throws {
        let stored = """
        - First line
        - <span data-color="blue">Moved</span> line
        - Last line
        """
        let fixture = try Fixture(formattedNotes: stored)
        defer { fixture.close() }

        let read = try readNotes(fixture)
        let moved = """
        - Moved line
        - First line
        - Last line
        """
        let written = try writeNotes(fixture, moved)
        #expect(written.code == 0, "exit \(written.code), stdout \(written.stdout), stderr \(written.stderr)")
        #expect(try storedNotes(fixture) == """
        - <span data-color="blue">Moved</span> line
        - First line
        - Last line
        """)
        #expect(try readNotes(fixture) == moved)
    }

    @Test("bold and links follow the written line while the words and their color stay")
    func otherMarksFollowTheWrittenLine() throws {
        let stored = """
        - Send <span data-color="blue">Friday</span> plan
        - **Ask** <span data-color="green">Mia</span> about [this](https://example.invalid/old)
        - Same words
        """
        let fixture = try Fixture(formattedNotes: stored)
        defer { fixture.close() }

        let changed = """
        - **Send** Friday plan
        - Ask Mia about [this](https://example.invalid/new)
        - **Same** words
        """
        let written = try writeNotes(fixture, changed)
        #expect(written.code == 0, "exit \(written.code), stdout \(written.stdout), stderr \(written.stderr)")
        #expect(try storedNotes(fixture) == """
        - **Send** <span data-color="blue">Friday</span> plan
        - Ask <span data-color="green">Mia</span> about [this](https://example.invalid/new)
        - **Same** words
        """)
        #expect(try readNotes(fixture) == changed)
    }

    @Test("a deleted line takes its colors with it and leaves the other lines whole")
    func deletedLineTakesItsColors() throws {
        let stored = """
        - Keep <span data-color="green">this</span>
        - <span data-color="coral">Delete me</span>
        - Keep plain
        """
        let fixture = try Fixture(formattedNotes: stored)
        defer { fixture.close() }

        let kept = """
        - Keep this
        - Keep plain
        """
        let written = try writeNotes(fixture, kept)
        #expect(written.code == 0, "exit \(written.code), stdout \(written.stdout), stderr \(written.stderr)")
        #expect(try storedNotes(fixture) == """
        - Keep <span data-color="green">this</span>
        - Keep plain
        """)
    }

    @Test("an empty stored note takes the new body and a blank body stays refused")
    func emptyNote() throws {
        let empty = try Fixture(formattedNotes: "")
        defer { empty.close() }
        #expect(try readNotes(empty) == "")
        let written = try writeNotes(empty, "Invented new note.")
        #expect(written.code == 0, "exit \(written.code), stdout \(written.stdout), stderr \(written.stderr)")
        #expect(try storedNotes(empty) == "Invented new note.")

        let colored = try Fixture(formattedNotes: "Keep <span data-color=\"blue\">this</span>")
        defer { colored.close() }
        for blank in ["", "  \n\t\n"] {
            let refused = try writeNotes(colored, blank)
            #expect(refused.code == 1, "exit \(refused.code), stdout \(refused.stdout), stderr \(refused.stderr)")
            #expect(refused.stdout.isEmpty)
            #expect(refused.stderr.contains("Meeting notes cannot be empty."))
            #expect(try storedNotes(colored) == "Keep <span data-color=\"blue\">this</span>")
        }
    }
}
