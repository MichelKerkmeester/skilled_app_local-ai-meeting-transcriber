// ───────────────────────────────────────────────────────────────
// MODULE: Bot Safety Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Phase 7 safety stand-ins and the order-3 repairs: every proof here uses invented files
// and recorded stand-ins. No test touches the real microphone, clipboard, Keychain, network,
// a browser or a visible window.
#if DEBUG
import AppKit
import Foundation
import Testing
@testable import TranscriberApp
@testable import TranscriberCLI
@testable import TranscriberCore

@MainActor
@Suite("BotSafety", .serialized)
struct BotSafetyTests {

    // MARK: - Helpers

    private func tempFolder(_ name: String) throws -> URL {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent(name + "-" + UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.resolvingSymlinksInPath()
    }

    /// A home the way the command line makes one: a real transcriber-bot- folder inside the
    /// temporary folder with session.json holding this session's token.
    private func botHome(session: String = "s-test", token: String = "token") throws -> (home: URL, verified: BotHomeGuard.Verified) {
        let home = FileManager.default.temporaryDirectory
            .appendingPathComponent(BotSession.replyFolderPrefix + "safety-" + UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: home, withIntermediateDirectories: false,
                                                attributes: [.posixPermissions: 0o700])
        let resolved = home.resolvingSymlinksInPath()
        let file = BotSessionFile(session: session, token: token,
                                  notice: BotSession.noticeName(session: session).rawValue,
                                  created: "2026-01-01T00:00:00Z")
        try JSONEncoder().encode(file).write(to: resolved.appendingPathComponent(BotSession.sessionFileName))
        let verified = BotHomeGuard.Verified(home: resolved, session: session, token: token,
                                             notice: BotSession.noticeName(session: session).rawValue)
        return (resolved, verified)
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

    private func deadLauncherPID() throws -> pid_t {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/true")
        try task.run()
        task.waitUntilExit()
        return pid_t(task.processIdentifier)
    }

    // MARK: - A1. The redirects refuse and prove

    @Test("the temporary-folder proof refuses any folder outside the home and accepts one strictly inside")
    func temporaryFolderProof() throws {
        let home = try tempFolder("bot-proof-home")
        let inside = home.appendingPathComponent("tmp", isDirectory: true)
        try FileManager.default.createDirectory(at: inside, withIntermediateDirectories: true)
        try BotMode.proveTemporaryFolder(home: home, actual: inside)
        #expect(throws: BotRefusal.self) { try BotMode.proveTemporaryFolder(home: home, actual: home) }
        #expect(throws: BotRefusal.self) {
            try BotMode.proveTemporaryFolder(home: home, actual: URL(fileURLWithPath: "/tmp", isDirectory: true))
        }
        #expect(throws: BotRefusal.self) {
            try BotMode.proveTemporaryFolder(home: home, actual: URL(fileURLWithPath: "/", isDirectory: true))
        }
    }

    @Test("the preference proof refuses any store but the isolated one")
    func preferenceProof() throws {
        let home = try tempFolder("bot-proof-prefs")
        let isolated = try #require(UserDefaults(suiteName: home.appendingPathComponent("preferences/standard").path))
        let other = try #require(UserDefaults(suiteName: home.appendingPathComponent("preferences/other").path))
        try BotMode.provePreferences(home: home, isolated: isolated, standard: isolated)
        #expect(throws: BotRefusal.self) { try BotMode.provePreferences(home: home, isolated: isolated, standard: other) }
    }

    @Test("both redirects refuse with exit 13 when the home cannot hold their folder, before any swizzle")
    func redirectsRefuseBeforeSwizzling() throws {
        let file = try tempFolder("bot-redirect").appendingPathComponent("not-a-folder")
        try Data("x".utf8).write(to: file)
        let redirects: [@MainActor (URL) throws -> Void] = [BotMode.redirectTemporaryFolder, BotMode.redirectPreferences]
        for redirect in redirects {
            do {
                try redirect(file)
                Issue.record("a redirect accepted a home that is a regular file")
            } catch let refusal as BotRefusal {
                #expect(refusal.exitCode == 13)
            } catch {
                Issue.record("wrong error type: \(error)")
            }
        }
        // No swizzle ran: the shared stores still answer normally in this host.
        #expect(UserDefaults.standard != nil)
        #expect(!FileManager.default.temporaryDirectory.path.isEmpty)
    }

    @Test("no code path falls back to the account's standard store or stays silent")
    func noSilentFallback() throws {
        let mode = try Self.source("native/sources/native-app/bot-mode.swift")
        #expect(!mode.contains("?? .standard"))
        #expect(mode.contains("the session refuses the account's standard store"))
        #expect(!mode.contains("try? FileManager.default.removeItem"))
        let session = try Self.source("native/sources/transcriber-core/bot-session.swift")
        // The token travels in a distributed notice other processes of the same user can read.
        #expect(session.contains("distributed notice"))
    }

    // MARK: - A2. One guarded remover for every home removal

    @Test("the remover takes down a real home with this session's token and nothing else")
    func removerAcceptsOwnHome() throws {
        let (home, verified) = try botHome()
        let result = BotSession.removeHome(home: home, token: verified.token, session: verified.session)
        #expect(result.status == .removed)
        #expect(!FileManager.default.fileExists(atPath: home.path))
    }

    @Test("the remover refuses a wrong token, a wrong session and a missing session file")
    func removerRefusesWrongMarkers() throws {
        let (home, verified) = try botHome()
        defer { try? FileManager.default.removeItem(at: home) }
        #expect(BotSession.removeHome(home: home, token: "wrong", session: verified.session).status == .refused)
        #expect(BotSession.removeHome(home: home, token: verified.token, session: "s-other").status == .refused)
        #expect(FileManager.default.fileExists(atPath: home.path))
        let (noFile, noFileVerified) = try botHome()
        try FileManager.default.removeItem(at: noFile.appendingPathComponent(BotSession.sessionFileName))
        defer { try? FileManager.default.removeItem(at: noFile) }
        #expect(BotSession.removeHome(home: noFile, token: noFileVerified.token).status == .refused)
        #expect(FileManager.default.fileExists(atPath: noFile.path))
    }

    @Test("the remover refuses a link, a wrong name, a folder outside the temporary folder and the real library area")
    func removerRefusesImpostors() throws {
        // A link that wears a bot name and points at a real folder.
        let target = try tempFolder("bot-removal-target")
        defer { try? FileManager.default.removeItem(at: target) }
        let link = FileManager.default.temporaryDirectory
            .appendingPathComponent(BotSession.replyFolderPrefix + "link-" + UUID().uuidString)
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: target)
        defer { try? FileManager.default.removeItem(at: link) }
        #expect(BotSession.removeHome(home: link, token: "token").status == .refused)
        #expect(FileManager.default.fileExists(atPath: target.path))

        // A real folder with a session file but no bot prefix.
        let plain = try tempFolder("bot-removal-plain")
        defer { try? FileManager.default.removeItem(at: plain) }
        let file = BotSessionFile(session: "s-test", token: "token",
                                  notice: "com.skilled.transcriber.bot.s-test", created: "2026-01-01T00:00:00Z")
        try JSONEncoder().encode(file).write(to: plain.appendingPathComponent(BotSession.sessionFileName))
        #expect(BotSession.removeHome(home: plain, token: "token").status == .refused)
        #expect(FileManager.default.fileExists(atPath: plain.path))

        // A real bot home that lies outside the temporary folder the caller passes.
        let (home, verified) = try botHome()
        defer { try? FileManager.default.removeItem(at: home) }
        let elsewhere = try tempFolder("bot-removal-elsewhere")
        defer { try? FileManager.default.removeItem(at: elsewhere) }
        #expect(BotSession.removeHome(home: home, token: verified.token, session: verified.session,
                                      temporaryDirectory: elsewhere).status == .refused)
        #expect(FileManager.default.fileExists(atPath: home.path))

        // A bot-named folder inside the real library area of an invented account.
        let account = try tempFolder("bot-removal-account")
        defer { try? FileManager.default.removeItem(at: account) }
        let realArea = account.appendingPathComponent("Library/Application Support", isDirectory: true)
            .appendingPathComponent(BotSession.replyFolderPrefix + "s-1", isDirectory: true)
        try FileManager.default.createDirectory(at: realArea, withIntermediateDirectories: true)
        try JSONEncoder().encode(file).write(to: realArea.appendingPathComponent(BotSession.sessionFileName))
        #expect(BotSession.removeHome(home: realArea, token: "token", accountHome: account,
                                      temporaryDirectory: account).status == .refused)
        #expect(FileManager.default.fileExists(atPath: realArea.path))
    }

    @Test("a missing home reads as already absent only when the caller allows it")
    func removerAbsentRules() throws {
        let missing = FileManager.default.temporaryDirectory
            .appendingPathComponent(BotSession.replyFolderPrefix + "gone-" + UUID().uuidString, isDirectory: true)
        #expect(BotSession.removeHome(home: missing, token: "token").status == .refused)
        #expect(BotSession.removeHome(home: missing, token: "token", allowAbsent: true).status == .alreadyAbsent)
    }

    @Test("the stop path refuses a pointer that names an arbitrary folder")
    func stopRefusesArbitraryPointer() throws {
        let arbitrary = try tempFolder("bot-stop-arbitrary")
        defer { try? FileManager.default.removeItem(at: arbitrary) }
        let result = BotCLI.removeHome(home: arbitrary, token: "token", session: "s-test", allowAbsent: true)
        #expect(result.status == .refused)
        #expect(FileManager.default.fileExists(atPath: arbitrary.path))
    }

    // MARK: - A3. Keep and reopen reach the app

    @Test("an automatic ending keeps a home the caller asked to keep and removes one it did not")
    func automaticEndingKeepRules() throws {
        let dead = try deadLauncherPID()
        let (keptHome, keptVerified) = try botHome()
        defer { try? FileManager.default.removeItem(at: keptHome) }
        let keeping = BotSessionRunner(verified: keptVerified, idleSeconds: 3600,
                                       launcherPID: dead, automaticKeepHome: true)
        var keptEnded: Bool?
        keeping.onEndSession = { keptEnded = $0 }
        keeping.watchdogTick()
        #expect(keptEnded == false)
        #expect(FileManager.default.fileExists(atPath: keptHome.path))

        let (goneHome, goneVerified) = try botHome()
        let removing = BotSessionRunner(verified: goneVerified, idleSeconds: 3600,
                                        launcherPID: dead, automaticKeepHome: false)
        var goneEnded: Bool?
        removing.onEndSession = { goneEnded = $0 }
        removing.watchdogTick()
        #expect(goneEnded == true)
        #expect(removing.lastHomeRemoval?.status == .removed)
        #expect(!FileManager.default.fileExists(atPath: goneHome.path))
    }

    @Test("an explicit stop removes the home unless it is told to keep it")
    func stopKeepOverride() async throws {
        let (keptHome, keptVerified) = try botHome()
        defer { try? FileManager.default.removeItem(at: keptHome) }
        let keeping = BotSessionRunner(verified: keptVerified, idleSeconds: 3600, launcherPID: getpid())
        var keptEnded: Bool?
        keeping.onEndSession = { keptEnded = $0 }
        let keptReply = keeping.answer(BotRequest(command: .stop, token: "token", replyPath: "x", keep: true))
        #expect(keptReply.ok)
        try await Task.sleep(for: .milliseconds(600))
        #expect(keptEnded == false)
        #expect(FileManager.default.fileExists(atPath: keptHome.path))

        let (goneHome, goneVerified) = try botHome()
        let removing = BotSessionRunner(verified: goneVerified, idleSeconds: 3600, launcherPID: getpid())
        var goneEnded: Bool?
        removing.onEndSession = { goneEnded = $0 }
        let goneReply = removing.answer(BotRequest(command: .stop, token: "token", replyPath: "x", keep: false))
        #expect(goneReply.ok)
        try await Task.sleep(for: .milliseconds(600))
        #expect(goneEnded == true)
        #expect(!FileManager.default.fileExists(atPath: goneHome.path))
    }

    @Test("the ending refuses a home that fails verification and leaves it standing")
    func endingRefusesForeignHome() throws {
        let plain = try tempFolder("bot-ending-plain")
        defer { try? FileManager.default.removeItem(at: plain) }
        let verified = BotHomeGuard.Verified(home: plain, session: "s-test", token: "token",
                                             notice: "com.skilled.transcriber.bot.s-test")
        let runner = BotSessionRunner(verified: verified, idleSeconds: 3600, launcherPID: getpid())
        var ended: Bool?
        runner.onEndSession = { ended = $0 }
        runner.endSession(removeHome: true)
        #expect(ended == false)
        #expect(runner.lastHomeRemoval?.status == .refused)
        #expect(FileManager.default.fileExists(atPath: plain.path))
    }

    // MARK: - A4. The app check refuses before launching

    @Test("the app check refuses the installed roots, the owner's bundle and unmarked executables")
    func appValidation() throws {
        let account = try tempFolder("bot-app-account")
        defer { try? FileManager.default.removeItem(at: account) }

        // The installed roots refuse before the file is even looked at.
        for path in ["/Applications/Invented.app/Contents/MacOS/Invented",
                     account.appendingPathComponent("Applications/Invented.app/Contents/MacOS/Invented").path] {
            do {
                _ = try BotCLI.validateAppExecutable(path, accountHome: account)
                Issue.record("validateAppExecutable accepted \(path)")
            } catch let failure as BotCLIFailure {
                #expect(failure.code == BotReply.safetyCode)
                #expect(failure.exitCode == 13)
            }
        }

        // A marked executable under the invented ~/Applications still refuses.
        let appExec = account.appendingPathComponent("Applications/Invented.app/Contents/MacOS/Invented")
        try FileManager.default.createDirectory(at: appExec.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data(BotSession.binaryMarker.utf8).write(to: appExec)
        try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: appExec.path)
        #expect(throws: BotCLIFailure.self) { try BotCLI.validateAppExecutable(appExec.path, accountHome: account) }

        // A loose marked executable passes; an unmarked or non-executable one refuses.
        let loose = try tempFolder("bot-app-loose")
        defer { try? FileManager.default.removeItem(at: loose) }
        let marked = loose.appendingPathComponent("InventedDebug")
        try Data(BotSession.binaryMarker.utf8).write(to: marked)
        try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: marked.path)
        #expect(try BotCLI.validateAppExecutable(marked.path, accountHome: account).path == marked.path)

        let unmarked = loose.appendingPathComponent("InventedRelease")
        try Data("no bot marker here".utf8).write(to: unmarked)
        try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: unmarked.path)
        do {
            _ = try BotCLI.validateAppExecutable(unmarked.path, accountHome: account)
            Issue.record("validateAppExecutable accepted an unmarked executable")
        } catch let failure as BotCLIFailure {
            #expect(failure.code == BotReply.safetyCode)
        }

        let notExecutable = loose.appendingPathComponent("InventedData")
        try Data(BotSession.binaryMarker.utf8).write(to: notExecutable)
        #expect(throws: BotCLIFailure.self) { try BotCLI.validateAppExecutable(notExecutable.path, accountHome: account) }

        // An enclosing app with the owner's bundle id refuses; another identity passes.
        for (bundleID, accepted) in [("com.skilled.transcriber", false), ("com.skilled.transcriber.bot.invented", true)] {
            let bundle = loose.appendingPathComponent("Invented\(accepted ? "Bot" : "Owner").app", isDirectory: true)
            let exec = bundle.appendingPathComponent("Contents/MacOS/Invented")
            try FileManager.default.createDirectory(at: exec.deletingLastPathComponent(), withIntermediateDirectories: true)
            try Data(BotSession.binaryMarker.utf8).write(to: exec)
            try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: exec.path)
            let plist = """
            <?xml version="1.0" encoding="UTF-8"?>
            <plist version="1.0"><dict><key>CFBundleIdentifier</key><string>\(bundleID)</string></dict></plist>
            """
            try Data(plist.utf8).write(to: bundle.appendingPathComponent("Contents/Info.plist"))
            if accepted {
                #expect(try BotCLI.validateAppExecutable(exec.path, accountHome: account).path == exec.path)
            } else {
                do {
                    _ = try BotCLI.validateAppExecutable(exec.path, accountHome: account)
                    Issue.record("validateAppExecutable accepted the owner's bundle id")
                } catch let failure as BotCLIFailure {
                    #expect(failure.code == BotReply.safetyCode)
                }
            }
        }
    }

    @Test("the launch environment carries keep, reopen and the binary marker")
    func launchEnvironmentKeys() throws {
        let cli = try Self.source("native/sources/transcriber-cli/bot-command.swift")
        #expect(cli.contains("environment[BotSession.keepEnvironmentKey]"))
        #expect(cli.contains("environment[BotSession.reopenedEnvironmentKey]"))
        #expect(cli.contains("environment[BotSession.markerEnvironmentKey] = BotSession.binaryMarker"))
        let mode = try Self.source("native/sources/native-app/bot-mode.swift")
        #expect(mode.contains("BotSession.keepEnvironmentKey"))
        #expect(mode.contains("BotSession.reopenedEnvironmentKey"))
        #expect(mode.contains("BotSession.markerEnvironmentKey"))
    }

    // MARK: - B1. One choke point per kind

    @Test("every external-effect kind answers through its choke point: a recorded stand-in or a plain refusal")
    func kindChokePoints() {
        BotSafetyCore.reset()
        defer { BotSafetyCore.reset() }
        let standInKinds: Set<BotSafetyKind> = [.link, .browser, .systemSettings, .clipboard, .paste, .notification, .terminal]
        for kind in BotSafetyKind.allCases {
            let decision = BotSafetyGate.decision(for: kind, detail: "invented \(kind.rawValue)")
            switch decision {
            case .standIn(let event):
                #expect(event.kind == kind)
                #expect(standInKinds.contains(kind), "\(kind) stands in without a documented stand-in")
                let reply = BotSafetyGate.reply(for: decision, id: "t")
                #expect(reply?.ok == true)
                #expect(reply?.safetyEvent?.kind == kind)
                #expect(reply?.action?.hasPrefix("would") == true)
            case .refuse(let event):
                #expect(event.kind == kind)
                #expect(!standInKinds.contains(kind), "\(kind) refuses although its stand-in exists")
                let reply = BotSafetyGate.reply(for: decision, id: "t")
                #expect(reply?.ok == false)
                #expect(reply?.failure?.code == BotReply.safetyCode)
            case .allow:
                Issue.record("\(kind) is allowed with no choke point")
            }
        }
        BotSafetyCore.reset()
    }

    @Test("the click classifier stand-s in for links, browsers, settings, clipboard, paste, notifications and the terminal, and refuses the rest")
    func clickClassifier() {
        BotSafetyCore.reset()
        defer { BotSafetyCore.reset() }
        let standIns: [BotSafetyKind: String] = [
            .link: "Open meeting link https://invented.invalid/meeting",
            .browser: "Open in browser",
            .systemSettings: "Open System Settings",
            .clipboard: "Copy to clipboard",
            .paste: "Paste into the other app",
            .notification: "Notify when the meeting ends",
            .terminal: "Open the terminal",
        ]
        for (kind, label) in standIns {
            let decision = BotSafetyGate.decision(identifier: "invented.\(kind.rawValue)", label: label)
            guard case .standIn(let event) = decision else {
                Issue.record("\(kind) did not stand in for \"\(label)\": \(decision)"); continue
            }
            #expect(event.kind == kind)
        }
        let refusals: [BotSafetyKind: String] = [
            .recording: "Start meeting",
            .screenCapture: "Screen capture sources",
            .systemAudio: "System audio capture",
            .dictation: "Start dictation",
            .globalShortcuts: "Global shortcut",
            .keychain: "Sign in with Keychain",
            .google: "Connect Google",
            .microsoft: "Connect Microsoft",
            .iCloud: "iCloud sync",
            .modelDownload: "Download model",
            .hook: "Run hook script",
            .loginItems: "Launch at login",
            .dock: "Dock icon",
            .menuBar: "Menu bar extra",
            .filePanel: "Choose file",
            .network: "Summary backend network",
            .appleScript: "Run AppleScript",
            .unknown: "A brand new control nobody catalogued",
        ]
        for (kind, label) in refusals {
            let decision = BotSafetyGate.decision(identifier: "invented.\(kind.rawValue)", label: label)
            guard case .refuse(let event) = decision else {
                Issue.record("\(kind) did not refuse \"\(label)\": \(decision)"); continue
            }
            #expect(event.kind == kind)
            #expect(event.refused)
        }
        // Local invented controls stay clickable.
        #expect(BotSafetyGate.decision(identifier: "dashboard.sidebar.toggle") == .allow)
        #expect(BotSafetyGate.decision(identifier: "probe.ask") == .allow)
        #expect(BotSafetyGate.decision(identifier: "Invented meeting 1") == .allow)
        BotSafetyCore.reset()
    }

    @Test("the workspace backstops record and refuse without opening anything")
    func workspaceBackstops() {
        BotSafetyCore.reset()
        defer { BotSafetyCore.reset() }
        BotSafetyCore.isActive = true
        let workspace = NSWorkspace.shared
        let url = URL(string: "https://invented.invalid/meeting")!
        #expect(!workspace.bot_openURL(url))
        #expect(!workspace.bot_openFile("/invented/path"))
        workspace.bot_activateFileViewerSelectingURLs([url])
        workspace.bot_selectFile("/invented/path", inFileViewerRootedAtPath: "/invented")
        var completionError: Error?
        workspace.bot_openApplicationAtURL(URL(fileURLWithPath: "/invented/App.app"),
                                           configuration: NSWorkspace.OpenConfiguration()) { _, error in
            completionError = error
        }
        #expect(completionError != nil)
        let kinds = BotSafetyCore.recorder.events.map(\.kind)
        #expect(kinds.contains(.link))
        #expect(kinds.contains(.filePanel))
        BotSafetyCore.reset()
    }

    @Test("the clipboard backstops answer without reading or writing the real clipboard")
    func clipboardBackstops() {
        BotSafetyCore.reset()
        defer { BotSafetyCore.reset() }
        BotSafetyCore.isActive = true
        let board = NSPasteboard.general
        // Only the replacement implementations are called here; the real selectors are never sent.
        #expect(!board.bot_setString("invented", forType: .string))
        #expect(!board.bot_setData(Data("x".utf8), forType: .string))
        #expect(board.bot_stringForType(.string) == nil)
        #expect(board.bot_dataForType(.string) == nil)
        #expect(board.bot_changeCount() == 0)
        #expect(board.bot_clearContents() == 0)
        #expect(board.bot_prepareForNewContentsWithOptions([]) == 0)
        #expect(!board.bot_writeObjects([]))
        #expect(!BotSafetyCore.recorder.events.isEmpty)
        #expect(BotSafetyCore.recorder.events.allSatisfy { $0.kind == .clipboard })
        BotSafetyCore.reset()
    }

    @Test("the panel and alert backstops cancel without showing a window")
    func panelAndAlertBackstops() {
        BotSafetyCore.reset()
        defer { BotSafetyCore.reset() }
        BotSafetyCore.isActive = true
        let panel = NSSavePanel()
        #expect(panel.bot_runModal() == NSApplication.ModalResponse.cancel.rawValue)
        var response: NSApplication.ModalResponse?
        panel.bot_beginWithCompletionHandler { response = $0 }
        #expect(response == .cancel)
        let alert = NSAlert()
        #expect(alert.bot_runModal() == NSApplication.ModalResponse.cancel.rawValue)
        let kinds = BotSafetyCore.recorder.events.map(\.kind)
        #expect(kinds.contains(.filePanel))
        #expect(kinds.contains(.notification))
        BotSafetyCore.reset()
    }

    @Test("the network choke point answers every request only while the session is active")
    func networkChokePoint() {
        BotSafetyCore.reset()
        defer { BotSafetyCore.reset() }
        let request = URLRequest(url: URL(string: "https://invented.invalid/")!)
        BotSafetyCore.isActive = true
        #expect(BotURLProtocol.canInit(with: request))
        BotSafetyCore.isActive = false
        #expect(!BotURLProtocol.canInit(with: request))
        BotSafetyCore.reset()
    }

    @Test("the keychain refuses before any SecItem call while the session is active")
    func keychainRefusal() {
        BotSafetyCore.reset()
        defer { BotSafetyCore.reset() }
        BotSafetyCore.isActive = true
        let vault = KeychainCredentialVault(servicePrefix: "invented.bot.",
                                            supportDirectory: URL(fileURLWithPath: "/invented/support"))
        #expect(throws: BotSafetyError.self) { try vault.read("invented-account") }
        #expect(throws: BotSafetyError.self) { try vault.write(Data("x".utf8), account: "invented-account") }
        #expect(throws: BotSafetyError.self) { try vault.remove("invented-account") }
        #expect(!BotSafetyCore.recorder.events.isEmpty)
        #expect(BotSafetyCore.recorder.events.allSatisfy { $0.kind == .keychain })
        BotSafetyCore.reset()
    }

    @Test("the controller factory answers stand-ins for capture, calendar, hook, login, export and download kinds")
    func factoryStandIns() {
        BotSafetyCore.reset()
        defer { BotSafetyCore.reset() }
        BotSafetyCore.isActive = true
        #expect(ControllerExternalServices.refuseMeetingStart(title: "Invented meeting"))
        #expect(ControllerExternalServices.refuseDictationStart())
        #expect(ControllerExternalServices.refuseScreenCapture())
        #expect(ControllerExternalServices.refuseControllerStart())
        // The stand-in recorder throws before any audio unit exists.
        #expect(throws: BotSafetyError.self) { try ControllerExternalServices.dictationRecorder.start() }
        ControllerExternalServices.audioDuckingController.beginDictationDucking(enabled: true)
        let login = ControllerExternalServices.launchAtLoginManager
        #expect(login.registrationState == .disabled)
        #expect(throws: BotSafetyError.self) { try login.setEnabled(true) }
        ControllerExternalServices.meetingHookDispatcher.dispatchCompletedMeetingHook(
            meetingID: 1, completedAt: Date(), details: nil, config: AppConfig())
        ControllerExternalServices.meetingMarkdownAutoExporter.recordMeetingLookupFailure(meetingID: 1, error: nil)
        let reader = ControllerExternalServices.calendarReader
        #expect(reader.availableCalendars().first?.id == "invented-calendar")
        #expect(CalendarMonitor.refusesBotRead("probe"))
        let options = ControllerExternalServices.downloadedBackendOptions
        #expect(options().isEmpty)
        let kinds = BotSafetyCore.recorder.events.map(\.kind)
        for kind in [BotSafetyKind.recording, .dictation, .screenCapture, .globalShortcuts, .microphone,
                     .systemAudio, .loginItems, .hook, .export, .calendarRead] {
            #expect(kinds.contains(kind), "the recorder holds no \(kind) event")
        }
        BotSafetyCore.reset()
    }

    @Test("the calendar transport stand-in refuses before any request is sent")
    func calendarTransportStandIn() async {
        BotSafetyCore.reset()
        defer { BotSafetyCore.reset() }
        BotSafetyCore.isActive = true
        let transport = ControllerExternalServices.calendarHTTPTransport
        for (url, kind) in [("https://invented.invalid/calendar", BotSafetyKind.network),
                            ("https://graph.microsoft.com/invented", BotSafetyKind.microsoft),
                            ("https://www.googleapis.com/invented", BotSafetyKind.google)] {
            do {
                _ = try await transport(URLRequest(url: URL(string: url)!))
                Issue.record("the calendar transport answered \(url)")
            } catch let error as BotSafetyError {
                #expect(error.kind == kind)
            } catch {
                Issue.record("wrong error for \(url): \(error)")
            }
        }
        BotSafetyCore.reset()
    }

    @Test("the shell guard throws before a process object exists")
    func shellGuard() async {
        BotSafetyCore.reset()
        defer { BotSafetyCore.reset() }
        BotSafetyCore.isActive = true
        do {
            _ = try await ComputerUseBrowserAutomation.runProcess(URL(fileURLWithPath: "/usr/bin/true"), arguments: [])
            Issue.record("runProcess started a process in bot mode")
        } catch let error as BotSafetyError {
            #expect(error.kind == .appleScript)
        } catch {
            Issue.record("wrong error: \(error)")
        }
        BotSafetyCore.reset()
    }

    @Test("the paste guard posts no key event and writes no clipboard")
    func pasteGuard() {
        BotSafetyCore.reset()
        defer { BotSafetyCore.reset() }
        BotSafetyCore.isActive = true
        var posted = false
        PasteController.typeText("invented", post: { _ in posted = true })
        #expect(!posted)
        var finished = false
        PasteController.paste(text: "invented", onPasteFinished: { _ in finished = true })
        #expect(finished)
        var copied: String?
        copied = PasteController.copySelectedText(simulateCopyAction: { true })
        #expect(copied == nil)
        #expect(!BotSafetyCore.recorder.events.isEmpty)
        #expect(BotSafetyCore.recorder.events.allSatisfy { $0.kind == .paste || $0.kind == .clipboard })
        BotSafetyCore.reset()
    }

    @Test("the terminal, hook, music and sensor guards sit at their call sites")
    func callSiteGuardsPresent() throws {
        let terminal = try Self.source("native/sources/native-app/agent-terminal-view.swift")
        #expect(terminal.contains("BotSafetyCore.isActive"))
        #expect(terminal.contains(".terminal"))
        let hook = try Self.source("native/sources/native-app/meeting-hook-runner.swift")
        #expect(hook.contains("BotSafetyCore.isActive"))
        let music = try Self.source("native/sources/native-app/music-control.swift")
        #expect(music.contains("BotSafetyCore.isActive"))
        let sensor = try Self.source("native/sources/native-app/control-center-sensor-attribution-monitor.swift")
        #expect(sensor.contains("BotSafetyCore.isActive"))
        let navigation = try Self.source("native/sources/native-app/bot-mode.swift")
        // The destinations that would reach outside refuse before they open.
        #expect(navigation.contains("case .chat:"))
        #expect(navigation.contains("case .models:"))
        #expect(navigation.contains("case .shortcuts:"))
    }

    // MARK: - B2. The call-site inventory

    /// Every external call site in the app and core, as `relative path` + unit separator +
    /// the trimmed line. A new call site fails this test until it is catalogued here and
    /// passes one of the choke points above.
    private static let inventoryPatterns = [
        "NSWorkspace.shared.open(",
        "NSWorkspace.shared.openFile",
        "NSWorkspace.shared.activateFileViewerSelecting",
        "NSWorkspace.shared.selectFile",
        "NSWorkspace.shared.openApplication",
        "NSPasteboard.general",
        "SecItem",
        "RegisterEventHotKey",
        "CGEventTap",
        "SCContentFilter",
        "SCStream",
        "AVCaptureDevice",
        "SMAppService",
        "Process()",
        "NSAppleScript",
        "osascript",
        "UNUserNotificationCenter",
        "CKContainer",
        "URLSession",
        "NSOpenPanel(",
        "NSSavePanel(",
        ".post(tap:",
    ]

    private static let inventoryAllowlist = """
native-app/about-acknowledgements.swift\u{1F}NSWorkspace.shared.open(url)
native-app/about-view.swift\u{1F}NSWorkspace.shared.selectFile(nil, inFileViewerRootedAtPath: appDataPath)
native-app/about-view.swift\u{1F}if let url = URL(string: coffeeURL) { NSWorkspace.shared.open(url) }
native-app/about-view.swift\u{1F}if let url = URL(string: githubURL) { NSWorkspace.shared.open(url) }
native-app/agent-terminal-screen.swift\u{1F}let panel = NSOpenPanel()
native-app/app-delegate.swift\u{1F}NSWorkspace.shared.open(url)
native-app/appearance-view.swift\u{1F}let panel = NSOpenPanel()
native-app/appearance-view.swift\u{1F}let panel = NSSavePanel()
native-app/audio-file-import-controller.swift\u{1F}let panel = NSOpenPanel()
native-app/bodhan-model-store.swift\u{1F}let (data, response) = try await URLSession.shared.data(from: url)
native-app/calendar-client.swift\u{1F}let (data, response) = try await URLSession.shared.data(for: request)
native-app/calendar-event-editing.swift\u{1F}NSWorkspace.shared.open(joinURL)
native-app/calendar-event-editing.swift\u{1F}NSWorkspace.shared.open(link)
native-app/calendar-integration-views.swift\u{1F}NSWorkspace.shared.open(fallback)
native-app/calendar-integration-views.swift\u{1F}NSWorkspace.shared.open(url)
native-app/calendar-integration-views.swift\u{1F}if !NSWorkspace.shared.open(url),
native-app/calendar-screen-panel-view.swift\u{1F}Button { NSWorkspace.shared.open(link) } label: {
native-app/calendar-screen-panel-view.swift\u{1F}footIcon(.arrowSquareOut, openWords) { NSWorkspace.shared.open(link) }
native-app/chat-page-view.swift\u{1F}NSPasteboard.general.clearContents()
native-app/chat-page-view.swift\u{1F}NSPasteboard.general.setString(MeetingChatExporter.clipboardText(turn: turn), forType: .string)
native-app/chat-page-view.swift\u{1F}NSPasteboard.general.setString(MeetingChatExporter.clipboardText(turn: turn, useEditedDraft: true), forType: .string)
native-app/chat-skills-manager-view.swift\u{1F}let panel = NSOpenPanel()
native-app/chatgpt-auth-manager.swift\u{1F}NSWorkspace.shared.open(url)
native-app/chatgpt-auth-manager.swift\u{1F}load: @escaping (URLRequest) async throws -> (Data, URLResponse) = { try await URLSession.shared.data(for: $0) }) {
native-app/chatgpt-responses-client.swift\u{1F}let configuration = URLSessionConfiguration.ephemeral
native-app/chatgpt-responses-client.swift\u{1F}let session = URLSession(configuration: ChatGPTResponsesTransport.sessionConfiguration())
native-app/chatgpt-responses-client.swift\u{1F}static func sessionConfiguration() -> URLSessionConfiguration {
native-app/ck-sync-engine.swift\u{1F}container: CKContainer? = nil,
native-app/ck-sync-engine.swift\u{1F}let created = CKContainer(identifier: identifier)
native-app/ck-sync-engine.swift\u{1F}private func resolvedContainer() throws -> CKContainer {
native-app/ck-sync-engine.swift\u{1F}private var container: CKContainer?
native-app/claude-code-sign-in-launcher.swift\u{1F}guard NSWorkspace.shared.open(scriptURL) else { throw LaunchError.couldNotOpenTerminal }
native-app/cleanup-model-catalog.swift\u{1F}private static func fetch(_ url: URL, session: URLSession) async throws -> Data {
native-app/cleanup-model-catalog.swift\u{1F}static func fetchLatest(session: URLSession = .shared,
native-app/computer-use-browser-automation.swift\u{1F}let process = Process()
native-app/computer-use-browser-automation.swift\u{1F}return try await runProcess(URL(fileURLWithPath: \"/usr/bin/osascript\"), arguments: [\"-e\", script])
native-app/computer-use-executor.swift\u{1F})?.post(tap: .cghidEventTap)
native-app/computer-use-executor.swift\u{1F}NSWorkspace.shared.openApplication(at: url, configuration: configuration) { app, error in
native-app/computer-use-executor.swift\u{1F}event?.post(tap: .cghidEventTap)
native-app/computer-use-executor.swift\u{1F}keyDown?.post(tap: .cghidEventTap)
native-app/computer-use-executor.swift\u{1F}keyUp?.post(tap: .cghidEventTap)
native-app/computer-use-executor.swift\u{1F}mouseDown.post(tap: .cghidEventTap)
native-app/computer-use-executor.swift\u{1F}mouseUp.post(tap: .cghidEventTap)
native-app/computer-use-planner-client.swift\u{1F}let (bytes, response) = try await URLSession.shared.bytes(for: urlRequest)
native-app/control-center-sensor-attribution-monitor.swift\u{1F}let process = Process()
native-app/controller+dictation-formatting.swift\u{1F}let panel = NSOpenPanel()
native-app/controller-external-services.swift\u{1F}return { NSWorkspace.shared.open($0) }
native-app/controller.swift\u{1F}\"microphone_granted\": AVCaptureDevice.authorizationStatus(for: .audio) == .authorized ? \"true\" : \"false\",
native-app/controller.swift\u{1F}&& AVCaptureDevice.authorizationStatus(for: .audio) == .authorized
native-app/controller.swift\u{1F}AVCaptureDevice.authorizationStatus(for: .audio) == .notDetermined { return true }
native-app/controller.swift\u{1F}NSPasteboard.general.clearContents()
native-app/controller.swift\u{1F}NSPasteboard.general.setString(message, forType: .string)
native-app/controller.swift\u{1F}NSWorkspace.shared.activateFileViewerSelecting([failedDictationAudioURL(record)])
native-app/controller.swift\u{1F}NSWorkspace.shared.activateFileViewerSelecting([url])
native-app/controller.swift\u{1F}NSWorkspace.shared.open(ContributionSocialShare.linkedInURL(wordCount: wordCount))
native-app/controller.swift\u{1F}NSWorkspace.shared.open(ContributionSocialShare.tweetURL(wordCount: wordCount))
native-app/controller.swift\u{1F}NSWorkspace.shared.open([url], withApplicationAt: applicationURL, configuration: configuration) { _, error in
native-app/controller.swift\u{1F}NSWorkspace.shared.open(url)
native-app/controller.swift\u{1F}if response == .alertFirstButtonReturn { NSWorkspace.shared.activateFileViewerSelecting([audio]) }
native-app/controller.swift\u{1F}if response == .alertSecondButtonReturn { NSWorkspace.shared.activateFileViewerSelecting([kept.url]) }
native-app/controller.swift\u{1F}let pasteboard = NSPasteboard.general
native-app/controller.swift\u{1F}microphone: AVCaptureDevice.authorizationStatus(for: .audio) == .authorized,
native-app/controller.swift\u{1F}private let dictationDevFaults = DictationDevFaults.fromProcess()
native-app/controller.swift\u{1F}var pasteboard = NSPasteboard.general
native-app/core-audio-system-recorder.swift\u{1F}NSWorkspace.shared.open(url)
native-app/design-system/organisms/meeting-now-overlay.swift\u{1F}let access = AVCaptureDevice.authorizationStatus(for: .audio)
native-app/dictionary-view.swift\u{1F}let panel = NSOpenPanel()
native-app/dictionary-view.swift\u{1F}let panel = NSSavePanel()
native-app/floating-meeting-transcript-panel.swift\u{1F}NSPasteboard.general.clearContents()
native-app/floating-meeting-transcript-panel.swift\u{1F}NSPasteboard.general.setString(text, forType: .string)
native-app/global-search-panel.swift\u{1F}NSPasteboard.general.clearContents()
native-app/global-search-panel.swift\u{1F}NSPasteboard.general.setString(text, forType: .string)
native-app/google-calendar-auth-manager.swift\u{1F}openBrowser: @escaping @MainActor (URL) -> Void = { NSWorkspace.shared.open($0) }) {
native-app/google-calendar-auth-manager.swift\u{1F}let (data, response) = try await URLSession.shared.data(for: request)
native-app/google-calendar-client.swift\u{1F}let (data, response) = try await URLSession.shared.data(for: request)
native-app/hotkey-monitor.swift\u{1F}guard RegisterEventHotKey(
native-app/icloud-sync-engine.swift\u{1F}container: CKContainer,
native-app/icloud-sync-engine.swift\u{1F}private let container: CKContainer
native-app/identity-launch.swift\u{1F}case .microphone: AVCaptureDevice.authorizationStatus(for: .audio) == .notDetermined
native-app/identity-launch.swift\u{1F}case .microphone: AVCaptureDevice.requestAccess(for: .audio) { _ in }
native-app/identity-launch.swift\u{1F}open: (URL) -> Void = { NSWorkspace.shared.open($0) }) {
native-app/insights-view.swift\u{1F}NSPasteboard.general.clearContents()
native-app/insights-view.swift\u{1F}NSPasteboard.general.setString(text, forType: .string)
native-app/insights-view.swift\u{1F}let panel = NSSavePanel()
native-app/interaction-permission-monitor.swift\u{1F}AVCaptureDevice.requestAccess(for: .audio) { _ in }
native-app/interaction-permission-monitor.swift\u{1F}NSWorkspace.shared.open(url)
native-app/interaction-permission-monitor.swift\u{1F}if AVCaptureDevice.authorizationStatus(for: .audio) == .notDetermined {
native-app/interaction-permission-monitor.swift\u{1F}microphone: AVCaptureDevice.authorizationStatus(for: .audio) == .authorized,
native-app/iphone-bridge-card.swift\u{1F}NSPasteboard.general.clearContents()
native-app/iphone-bridge-card.swift\u{1F}NSPasteboard.general.setString(deepLinkURL.absoluteString, forType: .string)
native-app/launch-at-login-manager.swift\u{1F}SMAppService.openSystemSettingsLoginItems()
native-app/launch-at-login-manager.swift\u{1F}let service = SMAppService.mainApp
native-app/launch-at-login-manager.swift\u{1F}switch SMAppService.mainApp.status {
native-app/live-recording-transcript-pane.swift\u{1F}NSPasteboard.general.clearContents()
native-app/live-recording-transcript-pane.swift\u{1F}NSPasteboard.general.setString(copyText, forType: .string)
native-app/live-transcript-view.swift\u{1F}NSPasteboard.general.clearContents()
native-app/live-transcript-view.swift\u{1F}NSPasteboard.general.setString(copyText, forType: .string)
native-app/live-transcript-view.swift\u{1F}NSPasteboard.general.setString(trimmed, forType: .string)
native-app/local-vqe-processor.swift\u{1F}let (downloadedURL, _) = try await URLSession.shared.download(from: downloadURL)
native-app/media-playback-controller.swift\u{1F}event.post(tap: .cghidEventTap)
native-app/meeting-assertion-auto-stop.swift\u{1F}let config = URLSessionConfiguration.ephemeral
native-app/meeting-assertion-auto-stop.swift\u{1F}let session = URLSession(configuration: config)
native-app/meeting-audio-warning-notice.swift\u{1F}NSWorkspace.shared.open(soundSettings)
native-app/meeting-capture-status.swift\u{1F}ask: () async -> Bool = { await AVCaptureDevice.requestAccess(for: .audio) }
native-app/meeting-capture-status.swift\u{1F}status: AVAuthorizationStatus = AVCaptureDevice.authorizationStatus(for: .audio),
native-app/meeting-chat-exporter.swift\u{1F}do { try save(markdown: content, destination: destination, pdf: format == .pdf); ProductAnalytics.event(.chat, .result_action, fields: [.action: .export]); NSWorkspace.shared.open(destination) }
native-app/meeting-chat-exporter.swift\u{1F}let panel = NSSavePanel()
native-app/meeting-chat-view.swift\u{1F}NSPasteboard.general.clearContents()
native-app/meeting-chat-view.swift\u{1F}NSPasteboard.general.setString(MeetingChatExporter.clipboardText(turn: turn), forType: .string)
native-app/meeting-chat-view.swift\u{1F}NSPasteboard.general.setString(MeetingChatExporter.clipboardText(turn: turn, useEditedDraft: true), forType: .string)
native-app/meeting-chat-view.swift\u{1F}if NSPasteboard.general.setString(text, forType: .string) {
native-app/meeting-chat-view.swift\u{1F}let panel = NSOpenPanel()
native-app/meeting-exporter.swift\u{1F}DispatchQueue.main.async { NSWorkspace.shared.open(url) }
native-app/meeting-exporter.swift\u{1F}NSWorkspace.shared.open(url)
native-app/meeting-exporter.swift\u{1F}let panel = NSSavePanel()
native-app/meeting-hook-runner.swift\u{1F}let process = Process()
native-app/meeting-screen-recording-controller.swift\u{1F}@ObservationIgnored private var filter: SCContentFilter?
native-app/meeting-screen-recording-controller.swift\u{1F}filter: SCContentFilter(desktopIndependentWindow: window), isDisplay: false,
native-app/meeting-screen-recording-controller.swift\u{1F}filter: SCContentFilter(display: display, excludingWindows: []), isDisplay: true,
native-app/meeting-screen-source-picker.swift\u{1F}let config = SCStreamConfiguration()
native-app/meeting-screen-source-picker.swift\u{1F}let filter: SCContentFilter
native-app/meeting-sharing-actions.swift\u{1F}NSWorkspace.shared.activateFileViewerSelecting([file])
native-app/meeting-summary-client.swift\u{1F}let (data, response) = try await URLSession.shared.data(for: request)
native-app/meeting-summary-client.swift\u{1F}send: { try await URLSession.shared.data(for: $0) }
native-app/meeting-summary-client.swift\u{1F}try await URLSession.shared.data(for: request)
native-app/meeting-templates-manager-view.swift\u{1F}let panel = NSOpenPanel()
native-app/meeting-templates-manager-view.swift\u{1F}let panel = NSSavePanel()
native-app/meeting-templates-view.swift\u{1F}let panel = NSOpenPanel()
native-app/meeting-templates-view.swift\u{1F}let panel = NSSavePanel()
native-app/meeting-text-generation-client.swift\u{1F}var load: @Sendable (URLRequest) async throws -> (Data, URLResponse) = { try await URLSession.shared.data(for: $0) }
native-app/meeting-transcript-view.swift\u{1F}NSPasteboard.general.clearContents()
native-app/meeting-transcript-view.swift\u{1F}NSPasteboard.general.setString(trimmed, forType: .string)
native-app/meetings-view.swift\u{1F}NSPasteboard.general.clearContents()
native-app/meetings-view.swift\u{1F}guard NSPasteboard.general.setString(copy.text, forType: .string) else { return }
native-app/microsoft-calendar-auth.swift\u{1F}openBrowser: @escaping (URL) -> Void = { NSWorkspace.shared.open($0) }
native-app/mistral-realtime-client.swift\u{1F}private let session: URLSession
native-app/mistral-realtime-client.swift\u{1F}private let task: URLSessionWebSocketTask
native-app/mistral-realtime-client.swift\u{1F}session = URLSession(configuration: .ephemeral)
native-app/music-control.swift\u{1F}NSWorkspace.shared.openApplication(at: appURL, configuration: config)
native-app/music-control.swift\u{1F}let process = Process()
native-app/music-control.swift\u{1F}process.executableURL = URL(fileURLWithPath: \"/usr/bin/osascript\")
native-app/new-meeting-contact-view.swift\u{1F}NSWorkspace.shared.open(url)
native-app/notes-block-editor.swift\u{1F}var clipboard = NSPasteboard.general
native-app/onboarding-view.swift\u{1F}?? AVCaptureDevice.default(for: .audio)?.localizedName
native-app/onboarding-view.swift\u{1F}AVCaptureDevice.requestAccess(for: .audio) { _ in
native-app/onboarding-view.swift\u{1F}_microphoneRefused = State(initialValue: AVCaptureDevice.authorizationStatus(for: .audio) == .denied
native-app/onboarding-view.swift\u{1F}if AVCaptureDevice.default(for: .audio) == nil {
native-app/onboarding-view.swift\u{1F}if NSWorkspace.shared.open(url) {
native-app/onboarding-view.swift\u{1F}let initialMicGranted = AVCaptureDevice.authorizationStatus(for: .audio) == .authorized
native-app/onboarding-view.swift\u{1F}let microphoneStatus = AVCaptureDevice.authorizationStatus(for: .audio)
native-app/onboarding-view.swift\u{1F}|| AVCaptureDevice.authorizationStatus(for: .audio) == .restricted)
native-app/openai-transcription-client.swift\u{1F}let socket = URLSession.shared.webSocketTask(with: request)
native-app/openai-transcription-client.swift\u{1F}private var socket: URLSessionWebSocketTask?
native-app/paste-controller.swift\u{1F}commandDown.post(tap: .cghidEventTap)
native-app/paste-controller.swift\u{1F}commandUp.post(tap: .cghidEventTap)
native-app/paste-controller.swift\u{1F}static func typeText(_ text: String, post: (CGEvent) -> Void = { $0.post(tap: .cghidEventTap) }) {
native-app/permission-restart-recovery.swift\u{1F}case .microphone: return AVCaptureDevice.authorizationStatus(for: .audio) == .authorized
native-app/permission-restart-recovery.swift\u{1F}let helper = Process()
native-app/post-install-checker.swift\u{1F}NSWorkspace.shared.openApplication(at: destinationURL, configuration: config) { _, error in
native-app/post-install-checker.swift\u{1F}let process = Process()
native-app/screen-video-recorder.swift\u{1F}final class ScreenVideoRecorder: NSObject, SCStreamOutput, SCStreamDelegate, @unchecked Sendable {
native-app/screen-video-recorder.swift\u{1F}func start(filter: SCContentFilter, width: Int, height: Int, sourceRect: CGRect? = nil) async throws {
native-app/screen-video-recorder.swift\u{1F}func stream(_ stream: SCStream, didOutputSampleBuffer sampleBuffer: CMSampleBuffer, of type: SCStreamOutputType) {
native-app/screen-video-recorder.swift\u{1F}func stream(_ stream: SCStream, didStopWithError error: Error) {
native-app/screen-video-recorder.swift\u{1F}let attachments = CMSampleBufferGetSampleAttachmentsArray(sampleBuffer, createIfNecessary: false) as? [[SCStreamFrameInfo: Any]],
native-app/screen-video-recorder.swift\u{1F}let config = SCStreamConfiguration()
native-app/screen-video-recorder.swift\u{1F}let stream = SCStream(filter: filter, configuration: config, delegate: self)
native-app/screen-video-recorder.swift\u{1F}private let collection = OSAllocatedUnfairLock<(stream: SCStream?, cutoff: CMTime?)>(initialState: (nil, nil))
native-app/search-results-view.swift\u{1F}NSPasteboard.general.clearContents()
native-app/search-results-view.swift\u{1F}NSPasteboard.general.setString(
native-app/search-results-view.swift\u{1F}NSPasteboard.general.setString(record.rawText, forType: .string)
native-app/settings-view.swift\u{1F}NSWorkspace.shared.open(url)
native-app/settings-view.swift\u{1F}let panel = NSOpenPanel()
native-app/speed-walk.swift\u{1F}Self.setPreferencesForThisProcess()
native-app/speed-walk.swift\u{1F}private static func setPreferencesForThisProcess() {
native-app/system-audio-recorder.swift\u{1F}NSLocalizedDescriptionKey: \"No display found for SCStream\",
native-app/system-audio-recorder.swift\u{1F}final class SystemAudioRecorder: NSObject, SCStreamOutput, SCStreamDelegate, SystemAudioCapturing, SystemAudioDiagnosticsProviding {
native-app/system-audio-recorder.swift\u{1F}fputs(\"[system-audio] SCStream capture started\\n\", stderr)
native-app/system-audio-recorder.swift\u{1F}fputs(\"[system-audio] SCStream ended: \\(error)\\n\", stderr)
native-app/system-audio-recorder.swift\u{1F}fputs(\"[system-audio] SCStream start failed: \\(error)\\n\", stderr)
native-app/system-audio-recorder.swift\u{1F}fputs(\"[system-audio] unsupported SCStream integer PCM format rate=\\(asbd.mSampleRate) channels=\\(asbd.mChannelsPerFrame) bits=\\(asbd.mBitsPerChannel) flags=\\(asbd.mFormatFlags)\\n\", stderr)
native-app/system-audio-recorder.swift\u{1F}func stream(_ stream: SCStream, didOutputSampleBuffer sampleBuffer: CMSampleBuffer, of type: SCStreamOutputType) {
native-app/system-audio-recorder.swift\u{1F}func stream(_ stream: SCStream, didStopWithError error: Error) {
native-app/system-audio-recorder.swift\u{1F}let config = SCStreamConfiguration()
native-app/system-audio-recorder.swift\u{1F}let filter = SCContentFilter(display: display, excludingWindows: [])
native-app/system-audio-recorder.swift\u{1F}let stream = SCStream(filter: filter, configuration: config, delegate: self)
native-app/system-audio-recorder.swift\u{1F}private var stream: SCStream?
native-app/transcript-bubble.swift\u{1F}NSPasteboard.general.clearContents()
native-app/transcript-bubble.swift\u{1F}NSPasteboard.general.setString(trimmed, forType: .string)
native-app/transcript-cleanup-client.swift\u{1F}send: Send = { try await URLSession.shared.data(for: $0) }
transcriber-core/claude-code-summarizer.swift\u{1F}let process = Process()
transcriber-core/credential-vault.swift\u{1F}guard status == errSecSuccess || status == errSecItemNotFound else { throw CredentialVaultError.refused(status) }
transcriber-core/credential-vault.swift\u{1F}if status == errSecItemNotFound {
transcriber-core/credential-vault.swift\u{1F}if status == errSecItemNotFound { return nil }
transcriber-core/credential-vault.swift\u{1F}let status = SecItemCopyMatching(query as CFDictionary, &result)
transcriber-core/credential-vault.swift\u{1F}let status = SecItemDelete(query(account) as CFDictionary)
transcriber-core/credential-vault.swift\u{1F}status = SecItemAdd(item as CFDictionary, nil)
transcriber-core/credential-vault.swift\u{1F}var status = SecItemUpdate(query as CFDictionary, values as CFDictionary)
transcriber-core/hugging-face-model-manifest-resolver.swift\u{1F}let configuration = configuration.copy() as? URLSessionConfiguration ?? configuration
transcriber-core/hugging-face-model-manifest-resolver.swift\u{1F}private let session: URLSession
transcriber-core/hugging-face-model-manifest-resolver.swift\u{1F}public init(configuration: URLSessionConfiguration = .default) {
transcriber-core/hugging-face-model-manifest-resolver.swift\u{1F}session = URLSession(configuration: configuration)
transcriber-core/identity-migration.swift\u{1F}if status == errSecItemNotFound || status == errSecMissingEntitlement { return nil }
transcriber-core/identity-migration.swift\u{1F}let status = SecItemCopyMatching(query as CFDictionary, &result)
transcriber-core/mistral-transcription-client.swift\u{1F}func urlSession(_ session: URLSession, task: URLSessionTask,
transcriber-core/mistral-transcription-client.swift\u{1F}func urlSession(_ session: URLSession, task: URLSessionTask, didSendBodyData bytesSent: Int64,
transcriber-core/mistral-transcription-client.swift\u{1F}let session = URLSession(configuration: configuration)
transcriber-core/mistral-transcription-client.swift\u{1F}private final class UploadDelegate: NSObject, URLSessionTaskDelegate, @unchecked Sendable {
transcriber-core/mistral-transcription-client.swift\u{1F}private let configuration: URLSessionConfiguration
transcriber-core/mistral-transcription-client.swift\u{1F}public final class MistralURLSessionTransport: NSObject, MistralHTTPTransport, URLSessionTaskDelegate, @unchecked Sendable {
transcriber-core/mistral-transcription-client.swift\u{1F}transport: any MistralHTTPTransport = MistralURLSessionTransport(),
transcriber-core/model-download-coordinator.swift\u{1F}_ session: URLSession,
transcriber-core/model-download-coordinator.swift\u{1F}completionHandler: @escaping (URLSession.ResponseDisposition) -> Void
transcriber-core/model-download-coordinator.swift\u{1F}dataTask: URLSessionDataTask,
transcriber-core/model-download-coordinator.swift\u{1F}func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
transcriber-core/model-download-coordinator.swift\u{1F}func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
transcriber-core/model-download-coordinator.swift\u{1F}let configuration = URLSessionConfiguration.default
transcriber-core/model-download-coordinator.swift\u{1F}private extension URLSessionConfiguration {
transcriber-core/model-download-coordinator.swift\u{1F}private final class ModelDownloadSessionDelegate: NSObject, URLSessionDataDelegate, @unchecked Sendable {
transcriber-core/model-download-coordinator.swift\u{1F}private let session: URLSession
transcriber-core/model-download-coordinator.swift\u{1F}public init(configuration: URLSessionConfiguration) {
transcriber-core/model-download-coordinator.swift\u{1F}session = URLSession(configuration: configuration, delegate: delegate, delegateQueue: nil)
transcriber-core/model-download-coordinator.swift\u{1F}static var modelDownload: URLSessionConfiguration {
transcriber-core/model-mirror-manifest-resolver.swift\u{1F}let configuration = configuration.copy() as? URLSessionConfiguration ?? configuration
transcriber-core/model-mirror-manifest-resolver.swift\u{1F}private let session: URLSession
transcriber-core/model-mirror-manifest-resolver.swift\u{1F}public init(configuration: URLSessionConfiguration = .default) {
transcriber-core/model-mirror-manifest-resolver.swift\u{1F}session = URLSession(configuration: configuration)
transcriber-core/nemotron35-model-store.swift\u{1F}configuration: URLSessionConfiguration = .default
transcriber-core/nemotron35-model-store.swift\u{1F}guard let revision = await fetchRemoteRevision(session: URLSession(configuration: configuration)) else {
transcriber-core/nemotron35-model-store.swift\u{1F}public static func fetchRemoteRevision(session: URLSession = .shared) async -> String? {
"""

    @Test("every external call site is catalogued, so a new one fails until it passes a choke point")
    func callSiteInventory() throws {
        let sourcesRoot = Self.appRoot.appendingPathComponent("native/sources", isDirectory: true)
        let separator = "\u{1F}"
        var actual: Set<String> = []
        for root in ["native-app", "transcriber-core"] {
            let directory = sourcesRoot.appendingPathComponent(root, isDirectory: true)
            guard let enumerator = FileManager.default.enumerator(at: directory, includingPropertiesForKeys: nil) else {
                Issue.record("no source folder at \(directory.path)")
                continue
            }
            for case let file as URL in enumerator where file.pathExtension == "swift" {
                let relative = String(file.path.dropFirst(sourcesRoot.path.count + 1))
                let content = try String(contentsOf: file, encoding: .utf8)
                for rawLine in content.split(separator: "\n", omittingEmptySubsequences: false) {
                    let line = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
                    if line.isEmpty || line.hasPrefix("//") { continue }
                    for pattern in Self.inventoryPatterns where rawLine.contains(pattern) {
                        actual.insert(relative + separator + line)
                    }
                }
            }
        }
        let expected = Set(Self.inventoryAllowlist.split(separator: "\n").map {
            $0.trimmingCharacters(in: .whitespacesAndNewlines)
        }.filter { !$0.isEmpty })
        let uncatalogued = actual.subtracting(expected).sorted()
        let stale = expected.subtracting(actual).sorted()
        #expect(uncatalogued.isEmpty, "uncatalogued external call sites: \(uncatalogued)")
        #expect(stale.isEmpty, "catalogue entries that no longer exist: \(stale)")
        #expect(!actual.isEmpty)
    }
}
#endif
