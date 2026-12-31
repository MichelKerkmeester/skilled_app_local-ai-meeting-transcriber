// ───────────────────────────────────────────────────────────────
// MODULE: Bot Mode Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
#if DEBUG
import AppKit
import Foundation
import Testing
@testable import TranscriberApp
@testable import TranscriberCore

@MainActor
@Suite("BotMode", .serialized)
struct BotModeTests {

    // MARK: - Helpers

    private func tempFolder(_ name: String) throws -> URL {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent(name + "-" + UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.resolvingSymlinksInPath()
    }

    private func syntheticVerified() throws -> BotHomeGuard.Verified {
        // A home the way the command line makes one: a real transcriber-bot- folder inside the
        // temporary folder, holding session.json with this session's token, so the one guarded
        // remover accepts it and every other folder refuses it.
        let home = FileManager.default.temporaryDirectory
            .appendingPathComponent(BotSession.replyFolderPrefix + "tests-" + UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: home, withIntermediateDirectories: false,
                                                attributes: [.posixPermissions: 0o700])
        let resolved = home.resolvingSymlinksInPath()
        let file = BotSessionFile(session: "s-test", token: "token",
                                  notice: "com.skilled.transcriber.bot.s-test",
                                  created: "2026-01-01T00:00:00Z")
        try JSONEncoder().encode(file).write(to: resolved.appendingPathComponent(BotSession.sessionFileName))
        return BotHomeGuard.Verified(home: resolved, session: "s-test",
                                     token: "token", notice: "com.skilled.transcriber.bot.s-test")
    }

    /// A folder that looks like a home but fails the remover's checks: no bot prefix, no
    /// session file. The ending must refuse it and leave it standing.
    private func plainVerified() throws -> BotHomeGuard.Verified {
        let home = try tempFolder("bot-mode-plain")
        return BotHomeGuard.Verified(home: home, session: "s-test",
                                     token: "token", notice: "com.skilled.transcriber.bot.s-test")
    }

    private func baseIdentityInputs(home: String, accountHome: String = "/Users/owner") -> BotHomeGuard.IdentityInputs {
        BotHomeGuard.IdentityInputs(
            environment: [BotSession.modeEnvironmentKey: "1",
                          BotSession.homeEnvironmentKey: home,
                          BotSession.sessionEnvironmentKey: "token",
                          BotSession.noticeEnvironmentKey: "com.skilled.transcriber.bot.s-test",
                          BotSession.markerEnvironmentKey: BotSession.binaryMarker],
            accountHome: accountHome,
            processHome: home,
            bundleIdentifier: nil,
            markerToken: "token",
            markerIsRegularFile: true
        )
    }

    /// A small window with a titled button that carries an identifier, never ordered in.
    private func probeWindow() -> (NSWindow, NSButton) {
        _ = NSApplication.shared
        let window = NSWindow(contentRect: NSRect(x: -100_000, y: -100_000, width: 320, height: 200),
                              styleMask: [.titled, .closable], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        let content = NSView(frame: NSRect(x: 0, y: 0, width: 320, height: 200))
        let button = NSButton(title: "Ask", target: nil, action: nil)
        button.frame = NSRect(x: 20, y: 20, width: 80, height: 30)
        button.setAccessibilityIdentifier("probe.ask")
        content.addSubview(button)
        window.contentView = content
        return (window, button)
    }

    private func replyFolder() throws -> URL {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent(BotSession.replyFolderPrefix + UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: false,
                                                attributes: [.posixPermissions: 0o700])
        return folder
    }

    // MARK: - Home guard

    @Test("the guard accepts a home that is the process home with its own marker")
    func guardAcceptsOwnHome() throws {
        let home = try tempFolder("bot-guard")
        let verified = try BotHomeGuard.verifyIdentity(baseIdentityInputs(home: home.path))
        #expect(verified.home.path == home.path)
        #expect(verified.session == "s-test")
        #expect(verified.token == "token")
        // Paths inside that home pass the path check.
        try BotHomeGuard.verifyPaths(home: verified.home, accountHome: "/Users/owner",
                                     supportRoot: home.path + "/tmp/x/Application Support",
                                     supportDirectory: home.path + "/support",
                                     databasePath: home.path + "/support/transcriber.db")
    }

    @Test("the guard refuses the account home and any path under the real Library/Application Support")
    func guardRefusesRealLibraryArea() throws {
        let home = try tempFolder("bot-guard")
        var inputs = baseIdentityInputs(home: home.path)
        inputs.processHome = "/Users/owner"
        inputs.environment[BotSession.homeEnvironmentKey] = "/Users/owner"
        #expect(throws: BotRefusal.self) { try BotHomeGuard.verifyIdentity(inputs) }

        inputs = baseIdentityInputs(home: home.path)
        inputs.environment[BotSession.homeEnvironmentKey] = "/Users/owner/Library/Application Support/Skilled Transcriber"
        inputs.processHome = "/Users/owner/Library/Application Support/Skilled Transcriber"
        #expect(throws: BotRefusal.self) { try BotHomeGuard.verifyIdentity(inputs) }

        let verified = try BotHomeGuard.verifyIdentity(baseIdentityInputs(home: home.path))
        #expect(throws: BotRefusal.self) {
            try BotHomeGuard.verifyPaths(home: verified.home, accountHome: "/Users/owner",
                                         supportRoot: "/Users/owner/Library/Application Support",
                                         supportDirectory: home.path + "/support",
                                         databasePath: home.path + "/support/transcriber.db")
        }
        #expect(throws: BotRefusal.self) {
            try BotHomeGuard.verifyPaths(home: verified.home, accountHome: "/Users/owner",
                                         supportRoot: home.path + "/tmp/x",
                                         supportDirectory: "/Users/owner/Library/Application Support/Skilled Transcriber",
                                         databasePath: home.path + "/support/transcriber.db")
        }
    }

    @Test("the guard refuses a home whose support folder or database lies outside it")
    func guardRefusesOutsideHome() throws {
        let home = try tempFolder("bot-guard")
        let verified = try BotHomeGuard.verifyIdentity(baseIdentityInputs(home: home.path))
        #expect(throws: BotRefusal.self) {
            try BotHomeGuard.verifyPaths(home: verified.home, accountHome: "/Users/owner",
                                         supportRoot: home.path + "/tmp/x",
                                         supportDirectory: "/tmp/elsewhere/support",
                                         databasePath: home.path + "/support/transcriber.db")
        }
        #expect(throws: BotRefusal.self) {
            try BotHomeGuard.verifyPaths(home: verified.home, accountHome: "/Users/owner",
                                         supportRoot: home.path + "/tmp/x",
                                         supportDirectory: home.path + "/support",
                                         databasePath: "/tmp/elsewhere/transcriber.db")
        }
        var inputs = baseIdentityInputs(home: home.path)
        inputs.processHome = "/tmp/other-home"
        #expect(throws: BotRefusal.self) { try BotHomeGuard.verifyIdentity(inputs) }
    }

    @Test("the guard refuses a library the session did not make: no marker, a link, a wrong token")
    func guardRefusesForeignLibrary() throws {
        let home = try tempFolder("bot-guard")
        var inputs = baseIdentityInputs(home: home.path)
        inputs.markerIsRegularFile = false
        inputs.markerToken = nil
        #expect(throws: BotRefusal.self) { try BotHomeGuard.verifyIdentity(inputs) }
        inputs = baseIdentityInputs(home: home.path)
        inputs.markerToken = "another-session"
        #expect(throws: BotRefusal.self) { try BotHomeGuard.verifyIdentity(inputs) }
    }

    @Test("the guard refuses a home whose binary marker is missing or wrong")
    func guardRefusesMissingMarker() throws {
        let home = try tempFolder("bot-guard")
        var inputs = baseIdentityInputs(home: home.path)
        inputs.environment[BotSession.markerEnvironmentKey] = nil
        #expect(throws: BotRefusal.self) { try BotHomeGuard.verifyIdentity(inputs) }
        inputs = baseIdentityInputs(home: home.path)
        inputs.environment[BotSession.markerEnvironmentKey] = "com.skilled.transcriber.bot.debug-marker-v0"
        #expect(throws: BotRefusal.self) { try BotHomeGuard.verifyIdentity(inputs) }
        inputs = baseIdentityInputs(home: home.path)
        #expect(try BotHomeGuard.verifyIdentity(inputs).token == "token")
    }

    @Test("the guard refuses the owner's bundle id and a notice name outside the bot prefix")
    func guardRefusesOwnerIdentity() throws {
        let home = try tempFolder("bot-guard")
        var inputs = baseIdentityInputs(home: home.path)
        inputs.bundleIdentifier = "com.skilled.transcriber"
        #expect(throws: BotRefusal.self) { try BotHomeGuard.verifyIdentity(inputs) }
        inputs = baseIdentityInputs(home: home.path)
        inputs.bundleIdentifier = "com.skilled.transcriber.bot"
        #expect(try BotHomeGuard.verifyIdentity(inputs).token == "token")
        inputs = baseIdentityInputs(home: home.path)
        inputs.environment[BotSession.noticeEnvironmentKey] = "com.skilled.transcriber.uiInspection.request"
        #expect(throws: BotRefusal.self) { try BotHomeGuard.verifyIdentity(inputs) }
        inputs = baseIdentityInputs(home: home.path)
        inputs.environment[BotSession.sessionEnvironmentKey] = nil
        #expect(throws: BotRefusal.self) { try BotHomeGuard.verifyIdentity(inputs) }
    }

    // MARK: - Hiddenness

    @Test("the hiddenness check stops the session only on signals the session itself can cause, and reports the pointer")
    func hiddenCheck() throws {
        let clean = BotHiddenProof.State(windowsOnScreen: 0, windowVisible: false, appActive: false,
                                         frontmostIsSelf: false, frontmostUnchanged: true, pointerMoved: false)
        let hidden = try BotHiddenProof.check(clean)
        #expect(hidden.windowsOnScreen == 0)
        #expect(hidden.frontmostUnchanged)
        for state in [
            BotHiddenProof.State(windowsOnScreen: 1, windowVisible: false, appActive: false, frontmostIsSelf: false, frontmostUnchanged: true, pointerMoved: false),
            BotHiddenProof.State(windowsOnScreen: 0, windowVisible: true, appActive: false, frontmostIsSelf: false, frontmostUnchanged: true, pointerMoved: false),
            BotHiddenProof.State(windowsOnScreen: 0, windowVisible: false, appActive: true, frontmostIsSelf: false, frontmostUnchanged: true, pointerMoved: false),
            BotHiddenProof.State(windowsOnScreen: 0, windowVisible: false, appActive: false, frontmostIsSelf: true, frontmostUnchanged: false, pointerMoved: false),
        ] {
            #expect(throws: BotRefusal.self) { try BotHiddenProof.check(state) }
        }
        // The person at the Mac moves their own pointer; input is posted inside the session
        // process, never through the WindowServer, so a movement between two samples is theirs.
        // It is reported in the reply and must not stop the session while they work.
        let moved = BotHiddenProof.State(windowsOnScreen: 0, windowVisible: false, appActive: false,
                                         frontmostIsSelf: false, frontmostUnchanged: true, pointerMoved: true)
        #expect(try BotHiddenProof.check(moved).pointerMoved)
    }

    @Test("the pointer does not move across what the session posts, measured at the input calls")
    func pointerUnmovedAcrossInput() throws {
        // The spans are the input calls themselves, measured short in this host, so the
        // measurement says what this process posted and not what the person did.
        let (window, button) = probeWindow()
        defer { window.close() }
        final class Target: NSObject {
            var hits = 0
            @objc func hit(_ sender: Any?) { hits += 1 }
        }
        let target = Target()
        button.target = target
        button.action = #selector(Target.hit(_:))
        let before = NSEvent.mouseLocation
        #expect(AXReader.canPress(button))
        _ = AXReader.press(button)
        #expect(!BotHiddenProof.pointerMoved(from: before, to: NSEvent.mouseLocation))
        #expect(target.hits == 1)
        let beforeMouse = NSEvent.mouseLocation
        for event in UIInspector.mouseEvents(at: UIPoint(x: 40, y: 30), in: window) {
            window.sendEvent(event)
        }
        #expect(!BotHiddenProof.pointerMoved(from: beforeMouse, to: NSEvent.mouseLocation))
        final class HeadlessElement: NSObject {
            var hits = 0
            @objc func accessibilityPerformPress() -> Bool { hits += 1; return true }
        }
        let element = HeadlessElement()
        let beforeHeadless = NSEvent.mouseLocation
        #expect(BotSessionRunner.pressHeadlessElement(element))
        #expect(!BotHiddenProof.pointerMoved(from: beforeHeadless, to: NSEvent.mouseLocation))
        #expect(element.hits == 1)
        #expect(BotHiddenProof.pointerMoved(from: NSPoint(x: 10, y: 10), to: NSPoint(x: 20, y: 10)))
        #expect(!BotHiddenProof.pointerMoved(from: NSPoint(x: 10, y: 10), to: NSPoint(x: 10.4, y: 10.4)))
    }

    @Test("a window that is never ordered in stays off screen, and a planted visible window fails the proof")
    func hiddenCollect() throws {
        let (window, _) = probeWindow()
        defer { window.close() }
        let state = BotHiddenProof.collect(window: window, pointerBefore: NSEvent.mouseLocation,
                                           frontmostBefore: NSWorkspace.shared.frontmostApplication?.bundleIdentifier ?? "")
        #expect(state.windowsOnScreen == 0)
        #expect(!state.windowVisible)
        // A window ordered in — absorbed by the test host's guard, so it never reaches the
        // screen — still counts as visible, and the proof refuses it.
        window.orderFront(nil)
        let planted = BotHiddenProof.collect(window: window, pointerBefore: NSEvent.mouseLocation,
                                             frontmostBefore: "")
        #expect(planted.windowVisible)
        #expect(throws: BotRefusal.self) { try BotHiddenProof.check(planted) }
    }

    // MARK: - Watchdog

    @Test("the watchdog ends a session idle too long or whose caller went away before start")
    func watchdogReason() {
        let now = Date()
        #expect(BotWatchdog.reason(lastCommandAt: now, now: now, idleSeconds: 300,
                                   startCompleted: true, launcherAlive: false) == nil)
        #expect(BotWatchdog.reason(lastCommandAt: now.addingTimeInterval(-301), now: now, idleSeconds: 300,
                                   startCompleted: true, launcherAlive: true) != nil)
        #expect(BotWatchdog.reason(lastCommandAt: now.addingTimeInterval(-300), now: now, idleSeconds: 300,
                                   startCompleted: true, launcherAlive: true) == nil)
        #expect(BotWatchdog.reason(lastCommandAt: now, now: now, idleSeconds: 300,
                                   startCompleted: false, launcherAlive: false) != nil)
        #expect(BotWatchdog.reason(lastCommandAt: now, now: now, idleSeconds: 300,
                                   startCompleted: false, launcherAlive: true) == nil)
    }

    // MARK: - Channel

    @Test("the session notice name is its own and never a shared name")
    func noticeNamesAreOwn() {
        let name = BotSession.noticeName(session: "s-1").rawValue
        #expect(name.hasPrefix(BotSession.noticePrefix))
        #expect(name != UIInspection.requestNotification.rawValue)
        #expect(name != TranscriberNotifications.dataDidChange.rawValue)
        #expect(name != DictionaryChanges.crossProcessDidChange.rawValue)
        #expect(name != FolderChanges.crossProcessDidChange.rawValue)
        #expect(name != SpeakerNameChanges.crossProcessDidChange.rawValue)
        #expect(BotSession.bundleIdentifier != BotSession.ownerBundleIdentifier)
    }

    @Test("a reply goes only to reply.json inside a real transcriber-bot folder")
    func replyPathRule() throws {
        let folder = try replyFolder()
        let good = folder.appendingPathComponent(BotSession.replyFileName).path
        #expect(BotSession.isAcceptableReplyPath(good))
        #expect(!BotSession.isAcceptableReplyPath(folder.appendingPathComponent("other.json").path))
        #expect(!BotSession.isAcceptableReplyPath("reply.json"))
        let plain = try tempFolder("bot-plain")
        #expect(!BotSession.isAcceptableReplyPath(plain.appendingPathComponent(BotSession.replyFileName).path))
        let link = FileManager.default.temporaryDirectory
            .appendingPathComponent(BotSession.replyFolderPrefix + "link-" + UUID().uuidString)
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: plain)
        #expect(!BotSession.isAcceptableReplyPath(link.appendingPathComponent(BotSession.replyFileName).path))
    }

    @Test("a request without the session token is dropped unanswered, and a reply is written mode 0600")
    func serverTokenAndReply() throws {
        let server = BotSessionServer(session: "s-test", token: "token")
        defer { server.stop() }
        server.answer = { request in BotReply(id: request.id, action: "ok") }
        let folder = try replyFolder()
        let path = folder.appendingPathComponent(BotSession.replyFileName).path
        let foreign = BotRequest(command: .tree, token: "wrong", replyPath: path)
        #expect(server.handle(foreign) == nil)
        #expect(!FileManager.default.fileExists(atPath: path))
        let badPath = BotRequest(command: .tree, token: "token", replyPath: "/tmp/reply.json")
        #expect(server.handle(badPath) == nil)
        let mine = BotRequest(command: .tree, token: "token", replyPath: path)
        let reply = try #require(server.handle(mine))
        #expect(reply.ok)
        #expect(FileManager.default.fileExists(atPath: path))
        let attributes = try FileManager.default.attributesOfItem(atPath: path)
        #expect(attributes[.posixPermissions] as? Int == 0o600)
        // The first reply written wins; a second never replaces it.
        #expect(!BotSessionServer.write(BotReply(id: "second", action: "x"), to: path))
        let stored = try JSONDecoder().decode(BotReply.self, from: Data(contentsOf: URL(fileURLWithPath: path)))
        #expect(stored.id == mine.id)
    }

    @Test("a request survives the notice's userInfo, and a broken one reads as nothing")
    func requestRoundTrip() throws {
        let request = BotRequest(command: .click, token: "token", replyPath: "/tmp/x/reply.json",
                                 identifier: "probe.ask")
        let decoded = BotRequest.decode(userInfo: try request.userInfo())
        #expect(decoded?.identifier == "probe.ask")
        #expect(decoded?.token == "token")
        #expect(BotRequest.decode(userInfo: [BotSession.payloadKey: "{"]) == nil)
        #expect(BotRequest.decode(userInfo: nil) == nil)
    }

    @Test("the session opens no listening socket")
    func noListeningSocket() throws {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/sbin/lsof")
        // -a ANDs the selections: only this process's own listening TCP sockets count.
        task.arguments = ["-nP", "-a", "-p", String(getpid()), "-iTCP", "-sTCP:LISTEN"]
        let pipe = Pipe()
        task.standardOutput = pipe
        try task.run()
        task.waitUntilExit()
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        let output = String(decoding: data, as: UTF8.self)
        let listening = output.split(separator: "\n").filter { $0.contains("LISTEN") }
        #expect(listening.isEmpty, "listening sockets: \(listening)")
    }

    // MARK: - Diff and codes

    private final class DegenerateFrameElement: NSObject {
        @objc func accessibilityFrame() -> NSValue {
            NSValue(rect: NSRect(x: Double.nan, y: 0, width: 100, height: 20))
        }
    }

    @Test("a non-finite accessibility frame reads as no frame, and a degenerate number prints a mark")
    func degenerateFrames() {
        // The enhanced tree can hold elements with degenerate frames; reading them must not
        // trap the process or fail the JSON reply.
        #expect(AXReader.frame(DegenerateFrameElement()) == nil)
        #expect(UIRect.number(Double.nan) == "?")
        #expect(UIRect.number(Double.infinity) == "?")
        #expect(UIRect.number(1e30) == "?")
        #expect(UIRect.number(12) == "12")
        #expect(UIRect.number(12.5) == "12.5")
    }

    @Test("the diff lists what appeared and what disappeared")
    func diffLines() {
        let before = ["row \"A\" [0,0 100x20] #a", "row \"B\" [0,20 100x20] #b"]
        let after = ["row \"A\" [0,0 100x20] #a", "row \"B\" selected [0,20 100x20] #b"]
        #expect(BotDiff.lines(before: before, after: after)
            == ["+ row \"B\" selected [0,20 100x20] #b", "- row \"B\" [0,20 100x20] #b"])
        #expect(BotDiff.lines(before: before, after: before).isEmpty)
    }

    @Test("each failure code maps to its exit status")
    func exitCodes() {
        // Unknown codes fail safe.
        #expect(BotSession.exitCode(for: "ok") == 11)
        #expect(BotSession.exitCode(for: BotReply.notFoundCode) == 3)
        #expect(BotSession.exitCode(for: BotReply.invalidCode) == 4)
        #expect(BotSession.exitCode(for: BotReply.unavailableCode) == 9)
        #expect(BotSession.exitCode(for: BotReply.failedCode) == 11)
        #expect(BotSession.exitCode(for: BotReply.doNotShareCode) == 12)
        #expect(BotSession.exitCode(for: BotReply.safetyCode) == 13)
        #expect(BotSession.exitCode(for: BotReply.timeoutCode) == 14)
    }

    // MARK: - Click and snapshot on a probe window

    @Test("a click by id presses the control and answers what changed; an unknown id is not found")
    func clickById() throws {
        let (window, button) = probeWindow()
        defer { window.close() }
        final class Target: NSObject {
            var hits = 0
            @objc func hit(_ sender: Any?) { hits += 1 }
        }
        let target = Target()
        button.target = target
        button.action = #selector(Target.hit(_:))
        let runner = BotSessionRunner(verified: try syntheticVerified(), idleSeconds: 3600, launcherPID: getpid())
        runner.window = window
        runner.hiddenProof = { BotReply.Hidden(windowsOnScreen: 0, windowVisible: false, appActive: false,
                                               frontmostIsSelf: false, pointerMoved: false, frontmostUnchanged: true) }
        runner.onEndSession = { _ in }
        let reply = runner.answer(BotRequest(command: .click, token: "token", replyPath: "x",
                                             identifier: "probe.ask"))
        #expect(reply.ok)
        #expect(reply.action?.contains("probe.ask") == true)
        #expect(target.hits == 1)
        let missing = runner.answer(BotRequest(command: .click, token: "token", replyPath: "x",
                                               identifier: "nope"))
        #expect(missing.failure?.code == BotReply.notFoundCode)
    }

    @Test("a headless element that only answers the press selector is pressed by that selector")
    func headlessPressRoute() {
        // SwiftUI's headless nodes answer accessibilityPerformPress but cast to no
        // accessibility protocol and list no action names, so the shared reader misses them.
        final class HeadlessElement: NSObject {
            var hits = 0
            @objc func accessibilityPerformPress() -> Bool { hits += 1; return true }
        }
        let element = HeadlessElement()
        #expect(!AXReader.canPress(element))
        #expect(BotSessionRunner.pressHeadlessElement(element))
        #expect(element.hits == 1)
        #expect(!BotSessionRunner.pressHeadlessElement(NSObject()))
    }

    @Test("a snapshot writes a mode 0600 PNG inside the home, refuses a second write and any path outside it")
    func snapshotRules() throws {
        let (window, _) = probeWindow()
        defer { window.close() }
        let verified = try syntheticVerified()
        let runner = BotSessionRunner(verified: verified, idleSeconds: 3600, launcherPID: getpid())
        runner.window = window
        runner.hiddenProof = { BotReply.Hidden(windowsOnScreen: 0, windowVisible: false, appActive: false,
                                               frontmostIsSelf: false, pointerMoved: false, frontmostUnchanged: true) }
        runner.onEndSession = { _ in }
        let inside = verified.home.appendingPathComponent("shot.png").path
        let first = runner.answer(BotRequest(command: .snapshot, token: "token", replyPath: "x", out: inside))
        #expect(first.ok)
        #expect(FileManager.default.fileExists(atPath: inside))
        let attributes = try FileManager.default.attributesOfItem(atPath: inside)
        #expect(attributes[.posixPermissions] as? Int == 0o600)
        let second = runner.answer(BotRequest(command: .snapshot, token: "token", replyPath: "x", out: inside))
        #expect(second.failure?.code == BotReply.invalidCode)
        let forced = runner.answer(BotRequest(command: .snapshot, token: "token", replyPath: "x",
                                              out: inside, overwrite: true))
        #expect(forced.ok)
        let outside = runner.answer(BotRequest(command: .snapshot, token: "token", replyPath: "x",
                                               out: "/tmp/outside-bot-test.png"))
        #expect(outside.failure?.code == BotReply.safetyCode)
        #expect(!FileManager.default.fileExists(atPath: "/tmp/outside-bot-test.png"))
    }

    // MARK: - The invented fixture, hosted off screen

    @Test("the fixture hosts the real dashboard off screen: tree, find, navigate, snapshot and the sharing gate")
    func fixtureSession() async throws {
        BotSafetyCore.reset()
        defer { BotSafetyCore.reset() }
        let verified = try syntheticVerified()
        let support = try tempFolder("bot-fixture-support")
        let runner = BotSessionRunner(verified: verified, idleSeconds: 3600, launcherPID: getpid())
        var ended: Bool?
        runner.onEndSession = { ended = $0 }
        runner.hiddenProof = { BotReply.Hidden(windowsOnScreen: 0, windowVisible: false, appActive: false,
                                               frontmostIsSelf: false, pointerMoved: false, frontmostUnchanged: true) }
        try runner.prepare(support: support)
        runner.draw()
        runner.settle(0.3)
        defer {
            try? FileManager.default.removeItem(at: verified.home)
            try? FileManager.default.removeItem(at: support)
        }

        let navigated = runner.answer(BotRequest(command: .navigate, token: "token", replyPath: "x",
                                                 screen: "meetings"))
        #expect(navigated.ok)
        let tree = runner.answer(BotRequest(command: .tree, token: "token", replyPath: "x"))
        #expect(tree.ok)
        let lines = tree.lines ?? []
        #expect(!lines.isEmpty)
        #expect(lines.contains { $0.contains("Invented") })

        let found = runner.answer(BotRequest(command: .find, token: "token", replyPath: "x",
                                             text: "Invented meeting"))
        #expect(found.ok)
        #expect(!(found.lines ?? []).isEmpty)

        // The phase's core: one control clicked by its id, and the answer lists what changed.
        let clicked = runner.answer(BotRequest(command: .click, token: "token", replyPath: "x",
                                               identifier: "dashboard.sidebar.toggle"))
        if !clicked.ok { Issue.record("click reply: \(clicked)") }
        #expect(clicked.ok)
        #expect(clicked.action?.contains("accessibility press") == true)
        #expect(!(clicked.lines ?? []).isEmpty)

        let shot = verified.home.appendingPathComponent("page.png").path
        let snapshot = runner.answer(BotRequest(command: .snapshot, token: "token", replyPath: "x", out: shot))
        #expect(snapshot.ok)
        #expect(FileManager.default.fileExists(atPath: shot))

        // The Do not share gate: a marked meeting in the session's own store refuses tree and input.
        let meetings = try runner.store.recentMeetings(limit: 1)
        let markedID = try #require(meetings.first?.id)
        try runner.store.setDoNotShare(true, meetingIDs: [markedID])
        #expect(runner.store.librarySharingState() == .marked)
        let refused = runner.answer(BotRequest(command: .tree, token: "token", replyPath: "x"))
        #expect(refused.failure?.code == BotReply.doNotShareCode)
        let refusedClick = runner.answer(BotRequest(command: .click, token: "token", replyPath: "x",
                                                   identifier: "anything"))
        #expect(refusedClick.failure?.code == BotReply.doNotShareCode)
        try runner.store.setDoNotShare(false, meetingIDs: [markedID])
        #expect(runner.store.librarySharingState() == .open)

        // Stop ends the session and removes the home unless kept.
        let stopped = runner.answer(BotRequest(command: .stop, token: "token", replyPath: "x"))
        #expect(stopped.ok)
        try await Task.sleep(for: .milliseconds(600))
        #expect(ended == true)
        #expect(!FileManager.default.fileExists(atPath: verified.home.path))
    }
}
#endif
