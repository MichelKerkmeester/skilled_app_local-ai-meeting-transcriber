// ───────────────────────────────────────────────────────────────
// MODULE: Shared Part Repair Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Faults of shared parts that a reader found on the drawn pages: a title lost to a time, a name cut
// beside empty cells, a second line cut, edges that do not meet and words drawn as buttons.
import AppKit
import SwiftUI
import Testing
@testable import TranscriberApp

private func appSource(_ name: String) throws -> String {
    try String(contentsOf: URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .appendingPathComponent("sources/native-app/\(name)"), encoding: .utf8)
}

@Suite("Event card repairs")
struct EventCardRepairTests {
    @Test("A short time never takes the room of the title's first letter")
    func shortTimeGivesWay() {
        for width in stride(from: CGFloat(30), through: 90, by: 1) {
            let row = TranscriberEventCardLineLayout.rowLayout(
                title: "Quillet review", startText: "8:53", actionLabel: nil, showsGlyph: false,
                availableWidth: width, titleSize: TranscriberStep.text13, titleWeight: .semibold)
            guard row.showsTime else { continue }
            let fragment = ("Q…" as NSString).size(withAttributes: [
                .font: TranscriberTheme.nativeFont(size: TranscriberStep.text13, weight: .semibold)]).width
            #expect(row.titleRoom + 1 >= fragment, "width \(width) leaves \(row.titleRoom)")
        }
    }
}

@Suite("Folder tree row repairs")
struct FolderTreeRowRepairTests {
    @MainActor
    private func nameWidth(emptyCells: Bool) async -> CGFloat {
        final class Box { var width: CGFloat = 0 }
        let box = Box()
        let row = TranscriberFolderTreeRowLayout(
            gap: 8, horizontalInset: 8, trailingInset: 8,
            trailing: [.init(width: 100, alignment: .leading), .init(width: 100, alignment: .trailing)],
            intrinsicNameWidth: 200) {
            Color.clear.frame(maxWidth: .infinity)
                .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { box.width = $0 }
            ForEach(0..<2, id: \.self) { _ in
                ZStack { if !emptyCells { Color.clear.frame(width: 20, height: 10) } }
            }
        }
        .frame(width: 500, height: 32)
        let probe = RenderedViewProbe(row, width: 500, height: 32)
        defer { probe.close() }
        await probe.settle()
        return box.width
    }

    @Test("A name runs into the empty cells after it and stops at a filled one")
    @MainActor
    func nameUsesEmptyCells() async {
        let filled = await nameWidth(emptyCells: false)
        let empty = await nameWidth(emptyCells: true)
        #expect(abs(filled - 268) < 0.5, "name column \(filled)")
        #expect(abs(empty - 484) < 0.5, "name over the empty cells \(empty)")
    }
}

@Suite("Action bar and drag repairs")
struct ActionBarRepairTests {
    @Test("The plate's second line wraps and does not end in dots")
    @MainActor
    func dragDetailWraps() {
        _ = NSApplication.shared
        func height(_ detail: String) -> CGFloat {
            NSHostingView(rootView: TranscriberDragPlate(title: "Zorvane", glyph: .folderSimple, detail: detail))
                .fittingSize.height
        }
        #expect(height("Only folders at the same level can swap places. Open the parent first.")
                > height("Not here"))
    }

    @Test("A page whose rows end further in moves the bar's last button with them")
    @MainActor
    func trailingInsetMovesTheLastButton() async throws {
        func edge(_ inset: CGFloat?) async throws -> CGFloat {
            let probe = RenderedViewProbe(TranscriberActionBar(title: "Meetings", onActions: {}, trailingInset: inset),
                                          width: 600, height: 60)
            defer { probe.close() }
            await probe.settle()
            return try #require(probe.nodes.first { ($0.label ?? "").hasPrefix("Actions") }).frame.maxX
        }
        let usual = try await edge(nil)
        let further = try await edge(TranscriberStep.space16)
        #expect(abs(usual - further - TranscriberTheme.spacing4) < 0.5)
    }

    @Test("A hint nothing can press is words, not a button")
    @MainActor
    func noteHintIsNotAButton() async throws {
        let probe = RenderedViewProbe(TranscriberActionBar(title: "Moving", hintLabel: "Drop to move",
                                                           hintIsNote: true, showsActions: false),
                                      width: 600, height: 60)
        defer { probe.close() }
        await probe.settle()
        #expect(probe.nodes.contains { $0.text.contains("Drop to move") })
        #expect(!probe.nodes.contains { $0.role == "AXButton" && $0.text.contains("Drop to move") })
        #expect(try appSource("folder-drag-views.swift").contains("hintIsNote: true"))
    }
}

@Suite("Sidebar repairs")
struct SidebarRepairTests {
    @Test("A rail too low for a row under its upper cue drops that cue")
    @MainActor
    func lowRailKeepsItsRow() {
        let reach = SidebarScrollReach()
        // The rail's row is a large control and each cue is 24 high.
        let row = TranscriberTheme.largeControlHeight
        let least = row + 3 * TranscriberTheme.spacing24
        reach.cuedRowHeight = row
        reach.listHeight = least - 2
        reach.content = CGRect(x: 0, y: -100, width: 68, height: 600)
        #expect(reach.above && !reach.cuedAbove)
        reach.listHeight = least
        #expect(reach.cuedAbove)
        // A list that names no row keeps its cue at any height.
        reach.cuedRowHeight = 0
        reach.listHeight = least - 2
        #expect(reach.cuedAbove)
    }

    @Test("The rail names its row, the empty caret slot and the filing card stand on the shared lines")
    func sidebarEdges() throws {
        let source = try appSource("design-system/organisms/sidebar-view.swift")
        #expect(source.contains("cuedRowHeight: SidebarViewMetrics.railItem.height"))
        #expect(source.contains("Color.clear\n                    .frame(width: sidebarRowHorizontalPadding)"))
        #expect(source.contains(".padding(.horizontal, TranscriberTheme.spacing20)\n                .padding(.vertical, TranscriberTheme.spacing8)"))
    }
}

@Suite("PersonCard repairs")
struct PersonCardRepairTests {
    @Test("The card writes a date as the rows beside it do")
    @MainActor
    func cardDate() async {
        let last = Date(timeIntervalSince1970: 1_760_000_000)
        let probe = RenderedViewProbe(TranscriberPersonCard(name: "Avery Quinn", count: 3, last: last, folders: []),
                                      width: 320, height: 240)
        defer { probe.close() }
        await probe.settle()
        let words = probe.nodes.flatMap(\.text).joined(separator: " ")
        #expect(words.contains("Last meeting · \(TranscriberDateFormatting.listDateTime(last))"), "\(words)")
    }
}

/// Counts how often its body is read, to show that a row holds one copy of each part.
private struct CountedPart: View {
    final class Count { var runs = 0 }
    let count: Count

    var body: some View {
        count.runs += 1
        return Color.clear.frame(width: 80, height: 10)
    }
}

@Suite("Badge, chip, notice and row part repairs")
struct BadgeAndPartRepairTests {
    @Test("A chip beside a field or a button takes their height")
    @MainActor
    func chipHeight() {
        _ = NSApplication.shared
        let chip = TranscriberChoiceChip(title: "Product", size: .regular) {}
        #expect(NSHostingView(rootView: chip).fittingSize.height == TranscriberTheme.controlHeight)
    }

    @Test("The badge height and a titled notice use the shared steps")
    func sharedSteps() throws {
        #expect(try appSource("design-system/atoms/badge.swift").contains("height: CGFloat = TranscriberStep.space20"))
        let notice = try appSource("design-system/molecules/notice.swift")
        #expect(notice.contains("title == nil ? m.captionSemibold() : m.caption(),"))
    }

    @Test("A row keeps one copy of each part whether it fits on one line or not", arguments: [CGFloat(400), 100])
    @MainActor
    func oneCopy(width: CGFloat) async {
        let count = CountedPart.Count()
        let row = TranscriberLineElseLayout(fallback: .stack, spacing: 8) {
            CountedPart(count: count)
            CountedPart(count: count)
        }
        .frame(width: width)
        let probe = RenderedViewProbe(row, width: width, height: 80)
        defer { probe.close() }
        await probe.settle()
        #expect(count.runs == 2)
    }

    @Test("A row too narrow for its parts takes the form it names")
    func rowForms() {
        func parts(_ fallback: TranscriberLineElseLogic.Fallback, room: CGFloat) -> [[Int]] {
            TranscriberLineElseLogic.lines(widths: [50, 60, 40], room: room, spacing: 10,
                                           fallback: fallback, pushesLast: true).map(\.parts)
        }
        #expect(parts(.stack, room: 170) == [[0, 1, 2]])
        #expect(parts(.stack, room: 169) == [[0], [1], [2]])
        #expect(parts(.wrap, room: 130) == [[0, 1], [2]])
        #expect(parts(.firstAlone, room: 130) == [[0], [1, 2]])
        #expect(parts(.secondToLastBelow, room: 130) == [[0, 2], [1]])
    }

    @Test("The rows that have a second form build their parts once")
    func rowsBuildOnce() throws {
        for (file, rows) in [("person-card-view.swift", 2), ("meeting-chat-view.swift", 2), ("shortcuts-view.swift", 1)] {
            let source = try appSource(file)
            #expect(source.components(separatedBy: "TranscriberLineElseLayout(").count - 1 == rows, "\(file)")
        }
    }
}

@Suite("Table repairs")
struct TableRepairTests {
    @Test("A sortable column head says what a press sorts by")
    func sortTooltip() throws {
        let table = try appSource("design-system/organisms/editable-table.swift")
        #expect(table.contains(".transcriberHelp(\"Sort by \\(column.title.lowercased())\")"))
    }
}

@Suite("Settings stepper and dictionary tag repairs")
struct SettingsAndTagRepairTests {
    @Test("A step button takes the shared hover plate and focus ring")
    func stepperButtons() throws {
        let settings = try appSource("settings-view.swift")
        #expect(settings.contains(".transcriberIconButton(help: label, size: .regular, tone: .quiet, disabledPlate: false)"))
    }

    @Test("The read panel's tags are the group a keyboard can walk and delete from")
    func paneTags() throws {
        let pane = try appSource("dictionary-word-detail-view.swift")
        #expect(pane.contains("TranscriberTagGroup(title: DictionaryPageCopy.WordDetail.tags,"))
        #expect(!pane.contains("TranscriberRemovableTag("))
    }
}

@Suite("GlobalSearch and chat part repairs")
struct GlobalSearchRepairTests {
    @Test("A note shows its explanation under the title")
    @MainActor
    func noteDetail() async {
        let note = TranscriberEmptyState(symbol: "magnifyingglass", title: "No matches",
                                         detail: "Try other words.", layout: .note).lineLimit(1)
        let probe = RenderedViewProbe(note, width: 400, height: 160)
        defer { probe.close() }
        await probe.settle()
        #expect(probe.nodes.flatMap(\.text).contains("Try other words."))
        let search = try? appSource("global-search-panel.swift")
        #expect(search?.contains("title: title, detail: detail, layout: .note") == true)
    }

    @Test("A working chat header button is not painted as switched off")
    func headerIconInk() throws {
        let chrome = try appSource("chat-popover-chrome.swift")
        #expect(chrome.contains("isEnabled ? TranscriberTheme.textRow : TranscriberTheme.textTertiary)\n                .frame(width: metrics.controlSize"))
    }

    @Test("A scope chip is as wide as its title up to the whole row, and the picker hangs from its button")
    func scopeRow() throws {
        let title = "Zorvane quarterly planning with the whole launch team"
        let roomy = ChatPageScopeLogic.startChipWidth(title: title, showsIcon: true, scale: 1, rowWidth: 600)
        #expect(roomy > 250)
        #expect(ChatPageScopeLogic.startChipWidth(title: title, showsIcon: true, scale: 1, rowWidth: 180) == 180)
        let chat = try appSource("meeting-chat-view.swift")
        let row = try #require(chat.range(of: "private func startScopeRow("))
        let chips = try #require(chat.range(of: "startScopeChips(scope: scope, choices: choices)", range: row.upperBound..<chat.endIndex))
        #expect(chat[row.upperBound..<chips.lowerBound].contains("measured.scopeRowBottom = bottom"))
    }
}
