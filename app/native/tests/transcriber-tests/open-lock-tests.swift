// ───────────────────────────────────────────────────────────────
// MODULE: Open Lock Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Proof of the load-time open lock of HeadlessPresentationTestSupport: every way a test
// process could open a browser, an application or a settings page is asked for an invented
// address, and the ask is read back from the lock's record. Every address here is invented.
import AppKit
import Foundation
import HeadlessPresentationTestSupport
import ServiceManagement
import SwiftUI
import Testing
@testable import TranscriberApp

@Suite("Open lock")
struct OpenLockTests {
    /// An address no provider answers, so a lock that failed would open nothing real either.
    private static let address = URL(string: "https://openlock.example.com/proof")!
    private static let application = URL(fileURLWithPath: "/Applications/Calculator.app")

    /// The asks since `before`, as selector and address pairs.
    private func asks(since before: Int) -> [(selector: String, url: String)] {
        TranscriberOpenLockAsks().suffix(TranscriberOpenLockAskCount() - before).map {
            (($0["selector"] as? String) ?? "", ($0["url"] as? String) ?? "")
        }
    }

    @Test("the lock stands before the first test asks anything")
    func lockIsInstalled() {
        #expect(TranscriberOpenLockIsActive())
        #expect(TranscriberOpenLockAskCount() >= 0)
    }

    @Test("every workspace way is recorded and opens nothing")
    func workspaceWaysAreRecorded() throws {
        try #require(TranscriberOpenLockIsActive(), "the lock is incomplete, so nothing may be asked")
        let before = TranscriberOpenLockAskCount()
        let configuration = NSWorkspace.OpenConfiguration()
        let workspace = NSWorkspace.shared
        #expect(workspace.open(Self.address))
        workspace.open(Self.address, configuration: configuration, completionHandler: { _, _ in })
        workspace.open([Self.address], withApplicationAt: Self.application, configuration: configuration,
                       completionHandler: { _, _ in })
        workspace.openApplication(at: Self.application, configuration: configuration, completionHandler: { _, _ in })
        workspace.openApplication(at: Self.application, configuration: configuration)
        workspace.activateFileViewerSelecting([Self.address])
        SMAppService.openSystemSettingsLoginItems()
        let asked = asks(since: before)
        try #require(asked.count == 7, "every way asked once: \(asked)")
        #expect(asked.map(\.selector) == [
            "openURL:",
            "openURL:configuration:completionHandler:",
            "openURLs:withApplicationAtURL:configuration:completionHandler:",
            "openApplicationAtURL:configuration:completionHandler:",
            "openApplicationAtURL:configuration:completionHandler:",
            "activateFileViewerSelectingURLs:",
            "SMAppService.openSystemSettingsLoginItems",
        ])
        #expect(asked.allSatisfy { $0.url.contains("openlock.example.com") || $0.url.contains("Calculator.app") || $0.url.contains("System Settings") })
        #expect(asked[2].url.contains("openlock.example.com"))
    }

    @Test("a process that would open is recorded and never runs, and another process runs")
    func processWaysAreRecorded() throws {
        try #require(TranscriberOpenLockIsActive(), "the lock is incomplete, so nothing may be asked")
        let before = TranscriberOpenLockAskCount()
        let direct = Process()
        direct.executableURL = URL(fileURLWithPath: "/usr/bin/open")
        direct.arguments = [Self.address.absoluteString]
        try direct.run()
        #expect(!direct.isRunning, "a stopped process never launches")
        // The permission relaunch calls /usr/bin/open inside a shell script. The marker
        // proves the script never ran: a shell that ran would have written it.
        let marker = FileManager.default.temporaryDirectory
            .appendingPathComponent("open-lock-marker-\(UUID().uuidString)")
        let shell = Process()
        shell.executableURL = URL(fileURLWithPath: "/bin/sh")
        shell.arguments = ["-c", "/usr/bin/open -a Calculator; /usr/bin/touch '\(marker.path)'"]
        try shell.run()
        #expect(!shell.isRunning, "a stopped shell never launches")
        #expect(!FileManager.default.fileExists(atPath: marker.path))
        let plain = Process()
        plain.executableURL = URL(fileURLWithPath: "/usr/bin/true")
        try plain.run()
        plain.waitUntilExit()
        #expect(plain.terminationStatus == 0)
        let asked = asks(since: before)
        try #require(asked.count == 2, "both opens asked once: \(asked)")
        #expect(asked.map(\.selector) == ["Process.launchAndReturnError:", "Process.launchAndReturnError:"])
        #expect(asked[0].url.contains("/usr/bin/open"))
        #expect(asked[0].url.contains("openlock.example.com"))
        #expect(asked[1].url.contains("/usr/bin/open"))
        #expect(asked[1].url.contains("/bin/sh"))
    }

    @Test("SwiftUI's openURL and Link end in the lock")
    @MainActor
    func swiftUIWaysAreRecorded() async throws {
        try #require(TranscriberOpenLockIsActive(), "the lock is incomplete, so nothing may be asked")
        let before = TranscriberOpenLockAskCount()
        struct AskView: View {
            @Environment(\.openURL) private var openURL
            let address: URL
            var body: some View {
                VStack {
                    Button("ask openURL") { _ = openURL(address) }
                    Link("ask Link", destination: address)
                }
            }
        }
        let probe = RenderedViewProbe(AskView(address: Self.address), width: 400, height: 200)
        defer { probe.close() }
        await probe.settle()
        let button = try #require(probe.node(containing: "ask openURL"))
        #expect(button.press())
        let link = try #require(probe.node(containing: "ask Link"))
        #expect(link.press())
        await probe.settle()
        let asked = asks(since: before)
        #expect(asked.count >= 2, "openURL and Link each asked once: \(asked)")
        #expect(asked.filter { $0.url.contains("openlock.example.com") }.count >= 2)
    }

    @Test("the lock lives in the test target only")
    func lockStaysOutOfTheApp() throws {
        let target = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        let native = target.deletingLastPathComponent().deletingLastPathComponent()
        #expect(target.lastPathComponent == "transcriber-tests")
        #expect(FileManager.default.fileExists(
            atPath: target.deletingLastPathComponent()
                .appendingPathComponent("headless-presentation-test-support/WorkspaceOpenLock.m").path))
        let sources = try #require(FileManager.default.enumerator(
            at: native.appendingPathComponent("sources"), includingPropertiesForKeys: nil))
        for case let file as URL in sources where file.pathExtension == "swift" {
            let text = try String(contentsOf: file, encoding: .utf8)
            #expect(!text.contains("TranscriberOpenLock"), "\(file.lastPathComponent) names the lock")
            #expect(!text.contains("WorkspaceOpenLock"), "\(file.lastPathComponent) names the lock")
        }
    }
}
