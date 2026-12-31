// ───────────────────────────────────────────────────────────────
// MODULE: Bot CLI Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
#if DEBUG
import Foundation
import Testing
@testable import TranscriberCLI
@testable import TranscriberCore

@Suite("BotCLI", .serialized)
struct BotCLITests {

    private func tempFolder(_ name: String) throws -> URL {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent(name + "-" + UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.resolvingSymlinksInPath()
    }

    private static var appRoot: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
    }

    private static func source(_ relativePath: String) throws -> String {
        try String(contentsOf: appRoot.appendingPathComponent(relativePath), encoding: .utf8)
    }

    /// True when the occurrence sits inside a `#if DEBUG` block that no `#endif` closes first.
    private static func insideDebugBlock(_ source: String, _ occurrence: String) -> Bool {
        guard let range = source.range(of: occurrence) else { return false }
        let before = String(source[..<range.lowerBound])
        let after = String(source[range.upperBound...])
        guard let ifRange = before.range(of: "#if DEBUG", options: .backwards),
              after.range(of: "#endif") != nil else { return false }
        let between = String(before[ifRange.upperBound...])
        return !between.contains("#endif") && !between.contains("#if ")
    }

    // MARK: - Compile-out proof on the sources

    @Test("every bot entry sits inside #if DEBUG, so a Release build compiles the mode out")
    func entriesAreDebugOnly() throws {
        let entry = try Self.source("native/sources/native-app/app-entry.swift")
        #expect(Self.insideDebugBlock(entry, "if BotMode.isRequested"))
        // The bot mode is checked before the speed walk.
        let bot = try #require(entry.range(of: "if BotMode.isRequested"))
        let speed = try #require(entry.range(of: "if SpeedWalk.isRequested"))
        #expect(bot.lowerBound < speed.lowerBound)

        let cli = try Self.source("native/sources/transcriber-cli/cli.swift")
        #expect(Self.insideDebugBlock(cli, "all.append(BotCommand.self)"))
        #expect(Self.insideDebugBlock(cli, "arguments.first == \"bot\""))

        let sharing = try Self.source("native/sources/transcriber-core/meeting-sharing.swift")
        #expect(Self.insideDebugBlock(sharing, "case bot"))
        #expect(Self.insideDebugBlock(sharing, "case .bot: return .refuse"))

        for file in ["native/sources/native-app/bot-mode.swift",
                     "native/sources/transcriber-cli/bot-command.swift",
                     "native/sources/transcriber-core/bot-session.swift"] {
            let source = try Self.source(file)
            let trimmed = source.trimmingCharacters(in: .whitespacesAndNewlines)
            #expect(trimmed.contains("#if DEBUG"))
            #expect(trimmed.hasSuffix("#endif"))
            // Nothing but the header comments stands before the DEBUG gate.
            let gate = try #require(trimmed.range(of: "#if DEBUG"))
            let head = String(trimmed[..<gate.lowerBound])
            #expect(!head.contains("struct ") && !head.contains("enum ") && !head.contains("import "))
        }
    }

    // MARK: - Home and picture refusals

    @Test("the command line refuses the real home and the real Library/Application Support before launching")
    func homeRefusal() throws {
        let account = try tempFolder("bot-account")
        let realSupport = account.appendingPathComponent("Library/Application Support", isDirectory: true)
        try FileManager.default.createDirectory(at: realSupport, withIntermediateDirectories: true)
        #expect(BotCLI.homeRefusal(home: account, accountHome: account) != nil)
        #expect(BotCLI.homeRefusal(home: realSupport, accountHome: account) != nil)
        #expect(BotCLI.homeRefusal(home: realSupport.appendingPathComponent("Skilled Transcriber"), accountHome: account) != nil)
        let throwaway = try tempFolder("bot-throwaway")
        #expect(BotCLI.homeRefusal(home: throwaway, accountHome: account) == nil)
        let refusal = try #require(BotCLI.homeRefusal(home: realSupport, accountHome: account))
        #expect(refusal.code == BotReply.safetyCode)
        #expect(refusal.exitCode == 13)
    }

    @Test("a picture path must be a new .png inside the session home")
    func picturePathRules() throws {
        let home = try tempFolder("bot-picture-home")
        let inside = home.appendingPathComponent("shot.png").path
        #expect(try BotCLI.picturePath(inside, home: home, force: false).path == inside)
        // Outside the home is a safety refusal, whatever the name.
        let outside = try tempFolder("bot-picture-outside").appendingPathComponent("shot.png").path
        #expect(throws: BotCLIFailure.self) { try BotCLI.picturePath(outside, home: home, force: false) }
        do {
            _ = try BotCLI.picturePath(outside, home: home, force: false)
        } catch let failure as BotCLIFailure {
            #expect(failure.code == BotReply.safetyCode)
            #expect(failure.exitCode == 13)
        }
        // Not a .png is invalid input.
        #expect(throws: BotCLIFailure.self) {
            try BotCLI.picturePath(home.appendingPathComponent("shot.txt").path, home: home, force: false)
        }
        // An existing file needs --force.
        let existing = home.appendingPathComponent("exists.png")
        try Data("x".utf8).write(to: existing)
        #expect(throws: BotCLIFailure.self) { try BotCLI.picturePath(existing.path, home: home, force: false) }
        #expect(try BotCLI.picturePath(existing.path, home: home, force: true).path == existing.path)
    }

    // MARK: - Session pointer

    @Test("no pointer file means no session, with exit 9 and a fix that names bot start")
    func missingPointer() throws {
        let missing = try tempFolder("bot-no-pointer").appendingPathComponent(BotSession.pointerFileName)
        #expect(throws: BotCLIFailure.self) { try BotCLI.readPointer(missing) }
        do {
            _ = try BotCLI.readPointer(missing)
        } catch let failure as BotCLIFailure {
            #expect(failure.code == BotReply.unavailableCode)
            #expect(failure.exitCode == 9)
            #expect(failure.fix?.contains("bot start") == true)
        }
    }

    @Test("a pointer file round-trips, and a dead process reads as gone")
    func pointerRoundTrip() throws {
        let folder = try tempFolder("bot-pointer")
        let url = folder.appendingPathComponent(BotSession.pointerFileName)
        let pointer = BotPointer(session: "s-1", token: "token", home: folder.path,
                                 notice: "com.skilled.transcriber.bot.s-1", pid: 4242)
        try JSONEncoder().encode(pointer).write(to: url)
        let read = try BotCLI.readPointer(url)
        #expect(read.session == "s-1")
        #expect(read.token == "token")
        #expect(BotCLI.processAlive(Int(getpid())))
        // A process that has exited reads as gone.
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/true")
        try task.run()
        task.waitUntilExit()
        #expect(!BotCLI.processAlive(Int(task.processIdentifier)))
    }

    // MARK: - Request shapes

    @Test("every command the design names exists and encodes")
    func commandShapes() throws {
        #expect(BotRequest.Command.allCases.map(\.rawValue)
            == ["status", "tree", "find", "click", "snapshot", "navigate", "stop"])
        for command in BotRequest.Command.allCases {
            let request = BotRequest(command: command, token: "t", replyPath: "/tmp/x/reply.json")
            let decoded = BotRequest.decode(userInfo: try request.userInfo())
            #expect(decoded?.command == command)
        }
    }
}
#endif
