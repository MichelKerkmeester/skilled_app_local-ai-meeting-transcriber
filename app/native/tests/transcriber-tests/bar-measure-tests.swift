// ───────────────────────────────────────────────────────────────
// MODULE: Bar Measure Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

// Chat and page bars: one layout pass asks each child once per distinct proposal, across
// the sizing pass and the placing pass that follow it, and a new message count for one
// chat redraws only that chat's row, never the whole history sidebar.

@Suite("BarMeasure", .serialized)
@MainActor
struct BarMeasureTests {
    @Test("the question grid asks each of its four children once across sizing and placing")
    func questionGridAsksOnce() async throws {
        let before = PerformanceCounters.value(.barMeasureRequests)
        let grid = ChatQuestionGridLayout(spacing: 8) {
            Text("First invented question")
            Text("Second invented question")
            Text("Third invented question")
            Text("Fourth invented question")
        }
        let probe = RenderedViewProbe(grid, width: 640, height: 160)
        defer { probe.close() }
        let requests = PerformanceCounters.value(.barMeasureRequests) - before
        #expect(requests == 4, "one grid pass asked its children \(requests) times, not once each")
        #expect(probe.node(containing: "First invented question") != nil, "the first question was not drawn")
        await probe.settle(4, milliseconds: 10)
        #expect(probe.node(containing: "Fourth invented question") != nil, "the fourth question was not drawn")
    }

    @Test("the two column layout asks each of its four children once across sizing and placing")
    func twoColumnAsksOnce() async throws {
        let before = PerformanceCounters.value(.barMeasureRequests)
        let layout = ChatTwoColumnLayout(spacing: 12, minimumColumnWidth: 120) {
            Text("First invented card with a title that wraps here")
            Text("Second invented card")
            Text("Third invented card with a title that also wraps")
            Text("Fourth invented card")
        }
        let probe = RenderedViewProbe(layout, width: 480, height: 240)
        defer { probe.close() }
        let requests = PerformanceCounters.value(.barMeasureRequests) - before
        #expect(requests == 4, "one two-column pass asked its children \(requests) times, not once each")
        #expect(probe.node(containing: "Second invented card") != nil, "the second card was not drawn")
    }

    @Test("the page bar asks for its control and measure widths once across sizing and placing")
    func pageBarAsksOnce() async throws {
        let before = PerformanceCounters.value(.barMeasureRequests)
        let bar = TranscriberPageBar(title: "Invented page", facts: "37 invented meetings") {
            Text("Control")
        }
        let probe = RenderedViewProbe(bar, width: 900, height: 80)
        defer { probe.close() }
        let requests = PerformanceCounters.value(.barMeasureRequests) - before
        #expect(requests == 2, "one page bar pass measured \(requests) widths, not the control and measure once each")
        #expect(probe.node(containing: "Invented page") != nil, "the page title was not drawn")
    }

    @Test("one new message count redraws only its row, with fresh words, and no sidebar pass")
    func oneCountRedrawsOneRow() async throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("bar-counts-\(UUID()).db")
        defer { try? FileManager.default.removeItem(at: url) }
        let meetings = DictationStore(databaseURL: url)
        try meetings.migrateIfNeeded()
        let chats = MeetingChatStore(databaseURL: url)
        var sessions: [MeetingChatSession] = []
        for title in ["First chat", "Second chat", "Third chat"] {
            sessions.append(try chats.createSession(scope: .init(), title: title))
        }
        // One message in the second chat, so its row starts with a known count.
        _ = try chats.beginTurn(sessionID: sessions[1].id, question: "First question?",
                                scope: .init(), provider: "test", model: "test")
        let coordinator = MeetingChatCoordinator(databaseURL: url)
        await coordinator.waitForIdle()
        coordinator.reload()
        let view = ChatHistorySidebar(coordinator: coordinator)
            .frame(width: 320, height: 480)
        let probe = RenderedViewProbe(AnyView(view), width: 320, height: 480)
        defer { probe.close() }
        await probe.settle(30, milliseconds: 20)

        // Wait until the first counts have landed, so the change below is the only count move.
        var settled = false
        for _ in 0..<40 {
            if PerformanceCounters.value(.chatHistoryRowBodyRuns) > 0,
               probe.nodes.contains(where: { ($0.label ?? "").contains("1 message") }) {
                settled = true
                break
            }
            await probe.settle(4, milliseconds: 20)
        }
        #expect(settled, "the first message counts never landed on the rows")

        _ = try chats.beginTurn(sessionID: sessions[1].id, question: "Second question?",
                                scope: .init(), provider: "test", model: "test")
        coordinator.reload()
        // The reload publishes the sessions at once; the counts land after, on the worker.
        // Synchronous layout passes take the sessions pass, repeated until the row and sidebar
        // counters stand still: a lazy stack can hand row bodies to a later pass, and those
        // bodies must not land inside the measured window. The snapshot stands between this
        // work and the counts landing, so only the counts publication is measured below.
        // No pass yields to the run loop, which would let the counts land before the snapshot.
        for _ in 0..<10 {
            let sidebarMark = PerformanceCounters.value(.chatHistorySidebarBodyRuns)
            let rowsMark = PerformanceCounters.value(.chatHistoryRowBodyRuns)
            probe.window.contentView?.layoutSubtreeIfNeeded()
            probe.window.displayIfNeeded()
            CATransaction.flush()
            probe.window.contentView?.layoutSubtreeIfNeeded()
            if PerformanceCounters.value(.chatHistorySidebarBodyRuns) == sidebarMark
                && PerformanceCounters.value(.chatHistoryRowBodyRuns) == rowsMark { break }
        }
        let sidebarBefore = PerformanceCounters.value(.chatHistorySidebarBodyRuns)
        let rowsBefore = PerformanceCounters.value(.chatHistoryRowBodyRuns)
        for _ in 0..<40 {
            await probe.settle(4, milliseconds: 20)
            if probe.nodes.contains(where: { ($0.label ?? "").contains("2 messages") }) { break }
        }
        let sidebarPasses = PerformanceCounters.value(.chatHistorySidebarBodyRuns) - sidebarBefore
        let rowPasses = PerformanceCounters.value(.chatHistoryRowBodyRuns) - rowsBefore
        #expect(sidebarPasses == 0, "one new count ran the whole sidebar body \(sidebarPasses) times")
        #expect(rowPasses == 1, "one new count redrew \(rowPasses) history rows, not only its own")
        #expect(probe.nodes.contains(where: { ($0.label ?? "").contains("2 messages") }),
                "the row never showed its new count of 2 messages")
    }
}
