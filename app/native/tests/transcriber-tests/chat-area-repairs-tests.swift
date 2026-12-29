// ───────────────────────────────────────────────────────────────
// MODULE: Chat Area Repair Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
@testable import TranscriberApp

/// Faults readers found on Chat, Insights, the Terminal page and the recorder.
@Suite("Chat area repairs")
struct ChatAreaRepairTests {
    private static func source(_ file: String) throws -> String {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent("Sources/native-app/" + file),
                          encoding: .utf8)
    }

    @MainActor
    @Test("The floating Ask panel without a header has a cross")
    func headerlessPanelCloses() throws {
        #expect(MeetingChatView.showsPanelClose(
            floats: true, showsHeader: false, isFoldedAway: false))
        #expect(!MeetingChatView.showsPanelClose(
            floats: true, showsHeader: true, isFoldedAway: false))
        #expect(!MeetingChatView.showsPanelClose(
            floats: true, showsHeader: false, isFoldedAway: true))
        #expect(!MeetingChatView.showsPanelClose(
            floats: false, showsHeader: false, isFoldedAway: false))
        let view = try Self.source("meeting-chat-view.swift")
        #expect(view.contains("isFoldedAway: isFoldedAway) ? onEscape : nil"))
        let chrome = try Self.source("chat-popover-chrome.swift")
        #expect(chrome.contains("TranscriberCloseButton(action: onClose)"))
    }

    @Test("A line chart keeps every week label that has the plain gap")
    func lineChartKeepsWeekLabels() throws {
        // Five weeks 120 apart under labels 75 wide, the last one a short week.
        let labels = (0..<5).map { (index: $0, centre: CGFloat($0) * 120, width: CGFloat(75)) }
        #expect(TranscriberBarChartLogic.clearTicks(labels, gap: 8).count == 4)
        let ticks = TranscriberBarChartLogic.clearTicks(labels, gap: 8, widensBesideLast: false)
        #expect(ticks.count == 5)
        let chart = try Self.source("design-system/organisms/line-chart.swift")
        #expect(chart.contains("widensBesideLast: false"))
    }

    @Test("The folded Terminal list stands the dropdown gap under its button")
    func foldedListStandsUnderItsButton() {
        let top = TerminalPageLayoutLogic.overlayListTop(barHeight: 56, buttonHeight: 28, gap: 8)
        #expect(top == -6)
    }

    @Test("A narrow Terminal list keeps the month whole")
    func monthStaysWhole() throws {
        let list = try Self.source("terminal-meeting-list.swift")
        #expect(list.contains("monthHeading(section)"))
        #expect(list.contains("TranscriberListSectionHeader(title: section.title)\n"))
    }

    @Test("The empty Shell says each thing once and Privacy mode has one set of words")
    func terminalWords() {
        #expect(TerminalCopy.Screen.shellDetail.hasSuffix("You choose which agent to run, if any."))
        #expect(TerminalCopy.Page.privateTitle == AgentTerminalScreenPolicy.disabledTitle)
        #expect(AgentTerminalScreenPolicy.disabledDetail.hasPrefix(TerminalCopy.Page.privateDetail))
    }

    @Test("A donut name is not cut beside the ring, and the hidden skill note is no search field")
    func donutAndSkillNote() throws {
        let donut = try Self.source("design-system/organisms/donut-chart.swift")
        #expect(donut.contains("ViewThatFits(in: .horizontal)"))
        #expect(donut.contains("wholeNames: true"))
        let skills = try Self.source("chat-skills-manager-view.swift")
        #expect(skills.contains("TranscriberIcon(.info, size: TranscriberTheme.glyphSmall)"))
    }

    @Test("The story sentence wraps beside its caption instead of being cut")
    func storySentenceWraps() throws {
        let view = try Self.source("insights-view.swift")
        #expect(view.contains("panelCaption(detail).lineLimit(2).fixedSize(horizontal: false, vertical: true)"))
    }

    @Test("Mark hangs over the recorder card's left line by its padding")
    func markStandsOnTheLine() throws {
        #expect(MeetingRecorderLayout.markHang == MeetingRecorderLayout.gap)
        #expect(try Self.source("meeting-recorder-view.swift").contains("hang: Layout.markHang"))
    }
}
