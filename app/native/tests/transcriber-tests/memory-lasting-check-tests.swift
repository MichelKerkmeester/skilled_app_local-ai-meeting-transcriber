// ───────────────────────────────────────────────────────────────
// MODULE: Memory Lasting Check Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import SwiftUI
import Testing
@testable import TranscriberApp

@MainActor
@Suite("Memory lasting check")
struct MemoryLastingCheckTests {
    @Test("many pages, meetings, tabs, panels and sheets release their state and counters")
    func repeatedOpenAndCloseReturnsToBaseline() async throws {
        _ = NSApplication.shared

        // Pages: the notes page opens and closes, and the page and its editor are released.
        for _ in 0..<30 {
            weak var page: NotesBlockEditorSession?
            weak var editor: NotesBlockEditorController?
            autoreleasepool {
                let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 760, height: 500),
                                      styleMask: [.borderless], backing: .buffered, defer: false)
                window.isReleasedWhenClosed = false
                let session = NotesBlockEditorSession(markdown: "Alpha\n\nBeta\n", width: 720)
                page = session
                editor = session.controller
                window.contentView = session.controller.scrollView
                window.contentView = nil
                window.close()
            }
            #expect(page == nil)
            #expect(editor == nil)
        }

        // Meetings: the recording and player of a meeting open and close, and the caches stay bounded.
        let recording = try SilentRecording.write(seconds: 0.2)
        defer { try? FileManager.default.removeItem(at: recording) }
        let support = FileManager.default.temporaryDirectory
            .appendingPathComponent("memory-lasting-check-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: support) }
        let waveformCache = RecordingWaveformCache(supportDirectory: support)
        let gapCache = MeetingSilencePlaybackCache()
        let firstWaveform = try await waveformCache.waveform(for: recording)
        let firstGaps = try await gapCache.gaps(for: recording)
        let waveformCount = await waveformCache.cachedWaveformCount
        let gapCount = await gapCache.cachedRecordingCount
        for _ in 0..<30 {
            weak var meetingPlayer: MeetingPlaybackModel?
            do {
                let player = MeetingPlaybackModel()
                meetingPlayer = player
                try player.load(url: recording)
                player.toggle()
                player.stop()
                player.tick()
                player.unload()
                _ = try await waveformCache.waveform(for: recording)
                _ = try await gapCache.gaps(for: recording)
            }
            #expect(meetingPlayer == nil)
        }
        let finalWaveform = try await waveformCache.waveform(for: recording)
        let finalGaps = try await gapCache.gaps(for: recording)
        #expect(finalWaveform == firstWaveform)
        #expect(finalGaps == firstGaps)
        #expect(await waveformCache.cachedWaveformCount == waveformCount)
        #expect(await gapCache.cachedRecordingCount == gapCount)

        // Terminal tabs: each tab and its session register and release their observers.
        let center = LifetimeObserverCenter()
        let tabs = TerminalTabStore(notificationCenter: center)
        let observerBaseline = center.activeCount
        for _ in 0..<100 {
            weak var session: AgentTerminalSession?
            do {
                let tab = tabs.addTab(kind: .shell)
                session = tab.session
                tabs.closeTab(id: tab.id)
            }
            #expect(session == nil)
        }
        #expect(center.activeCount == observerBaseline)

        // Floating panels: the shared menu panel opens and closes and releases its window.
        let request = TranscriberMenuPanelRequest(title: "Invented menu", sections: [], variant: .list)
        let previousRenderFlag = ProcessInfo.processInfo.environment["TRANSCRIBER_SCREENSHOT_RENDER"]
        setenv("TRANSCRIBER_SCREENSHOT_RENDER", "1", 1)
        defer {
            if let previousRenderFlag { setenv("TRANSCRIBER_SCREENSHOT_RENDER", previousRenderFlag, 1) }
            else { unsetenv("TRANSCRIBER_SCREENSHOT_RENDER") }
        }
        for _ in 0..<25 {
            weak var panelWindow: NSWindow?
            autoreleasepool {
                TranscriberMenuPanelHost.shared.present(request, anchor: .pointer(CGPoint(x: 160, y: 160)))
                panelWindow = TranscriberMenuPanelHost.shared.window
                #expect(TranscriberMenuPanelHost.shared.isOpen)
                TranscriberMenuPanelHost.shared.close(notify: false)
            }
            #expect(!TranscriberMenuPanelHost.shared.isOpen)
            #expect(panelWindow == nil)
            await Task.yield()
        }

        // Sheets: the discard confirmation opens on a sheet host and ends with its answer.
        let parent = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 800, height: 560),
                              styleMask: [.titled], backing: .buffered, defer: false)
        parent.isReleasedWhenClosed = false
        defer { parent.close() }
        for _ in 0..<25 {
            var responses: [NSApplication.ModalResponse] = []
            autoreleasepool {
                let alert = TranscriberController.discardAlert(
                    for: MeetingDiscardSheet(kind: .live, meetingTitle: "Invented review")).alert
                alert.beginSheetModal(for: parent) { responses.append($0) }
                #expect(alert.window.sheetParent === parent)
                parent.endSheet(alert.window, returnCode: .alertFirstButtonReturn)
            }
            for _ in 0..<200 where responses.isEmpty {
                try await Task.sleep(for: .milliseconds(1))
            }
            #expect(responses == [.alertFirstButtonReturn])
            #expect(parent.attachedSheet == nil)
        }
    }
}

private final class LifetimeObserverCenter: NotificationCenter, @unchecked Sendable {
    private let lock = NSLock()
    private var active: Set<ObjectIdentifier> = []

    var activeCount: Int {
        lock.lock()
        defer { lock.unlock() }
        return active.count
    }

    override func addObserver(forName name: NSNotification.Name?, object obj: Any?, queue: OperationQueue?,
                              using block: @escaping @Sendable (Notification) -> Void) -> any NSObjectProtocol {
        let token = super.addObserver(forName: name, object: obj, queue: queue, using: block)
        lock.lock()
        active.insert(ObjectIdentifier(token as AnyObject))
        lock.unlock()
        return token
    }

    override func removeObserver(_ observer: Any) {
        lock.lock()
        active.remove(ObjectIdentifier(observer as AnyObject))
        lock.unlock()
        super.removeObserver(observer)
    }
}
