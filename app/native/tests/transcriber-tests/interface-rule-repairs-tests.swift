// ───────────────────────────────────────────────────────────────
// MODULE: Interface Rule Repairs Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Faults the eye found in the drawn pages: lines cut without a word, a cue over a row, one thing
// under two names and signs that say something else than the control does.
import AppKit
import Foundation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

@MainActor
@Suite("Interface rule repairs", .serialized)
struct InterfaceRuleRepairsTests {
    private func day(_ day: Int, _ hour: Int = 0, _ minute: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    private func source(_ path: String) throws -> String {
        try String(contentsOf: URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/\(path)"), encoding: .utf8)
    }

    private func makeController(_ directory: URL) throws -> TranscriberController {
        let store = DictationStore(databaseURL: directory.appendingPathComponent("test.db"))
        try store.migrateIfNeeded()
        return TranscriberController(
            runtime: RuntimePaths(repoRoot: directory, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store, configStore: makeTestConfigStore(supportDirectory: directory))
    }

    private func temporaryDirectory() -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("interface-repairs-\(UUID().uuidString)")
    }

    /// The rail at 200 percent in a low window: the centred row stands whole and in its own ink.
    @Test("A list too low for a cue above draws nothing over its centred row", arguments: [false, true])
    func cueLeavesALowList(tall: Bool) async throws {
        TranscriberTheme.zoom.set(.percent200)
        defer { TranscriberTheme.zoom.set(.actualSize) }
        let row = rem(32)
        let height = tall ? rem(200) : rem(90)
        let width: CGFloat = 136
        let list = SidebarFadingScroll(surface: .black, cue: .caret, cuesAbove: true, cuedRowHeight: row) {
            VStack(spacing: 0) {
                ForEach(0..<20, id: \.self) { _ in Color.white.frame(height: row).modifier(SidebarWholeRow()) }
            }
        }
        let probe = RenderedViewProbe(list.background(Color.black), width: width, height: height)
        defer { probe.close() }
        await probe.settle()
        let scroll = try #require(probe.scrollViews.first)
        // Row 5 stands in the middle of the window, as the rail centres its current page.
        let top = (scroll.frame.height - row) / 2
        scroll.contentView.scroll(to: NSPoint(x: 0, y: 5 * row - top))
        scroll.reflectScrolledClipView(scroll.contentView)
        await probe.settle()
        let picture = try #require(probe.snapshot())
        let scale = CGFloat(picture.pixelsWide) / width
        func ink(_ x: CGFloat, _ y: CGFloat) -> CGFloat {
            picture.colorAt(x: Int(x * scale), y: Int(y * scale))?
                .usingColorSpace(.sRGB)?.brightnessComponent ?? -1
        }
        if tall {
            // With room the cue stays: the top of the list is not a row in its own ink.
            #expect(ink(4, 4) < 0.9)
        } else {
            for y in stride(from: top + 1, to: top + row - 1, by: 2) {
                for x in stride(from: width / 2 - 16, through: width / 2 + 16, by: 2) {
                    let value = ink(x, y)
                    #expect(value > 0.95, "covered at \(x), \(y): \(value)")
                    if value <= 0.95 { return }
                }
            }
        }
    }

    @Test("A join button draws the sign of its own action, never a fixed microphone")
    func joinSignsFollowTheAction() throws {
        for file in ["calendar-screen-grid-view.swift", "calendar-screen-panel-view.swift", "calendar-screen-head.swift"] {
            let text = try source(file)
            #expect(!text.contains("symbol: .microphone"), "\(file) fixes the microphone")
        }
    }

    @Test("A terminal with no meetings offers nothing to drag")
    func emptyTerminalHasNoDragHint() async {
        let probe = RenderedViewProbe(TerminalMeetingList(
            items: [], query: .constant(""), selectedID: .constant(nil), onInsert: { _, _ in }),
            width: 320, height: 500)
        defer { probe.close() }
        await probe.settle()
        #expect(!probe.strings.contains { $0.contains("Drag into the shell") }, "\(probe.strings)")
    }

    @Test("Insights writes color as the rest of the app does")
    func insightsWritesColor() {
        for card in InsightsCard.allCases {
            #expect(!InsightsCopy.CardEditing.panelSubtitle(card).lowercased().contains("colour"))
        }
    }

    @Test("A search of the whole library says so without the word in")
    func rootSearchSentence() {
        let search = MeetingsEmptyCause.query("Zorvane", scope: "All meetings", isWholeLibrary: true, hasFilters: false)
        #expect(search.detail == "Searched all meetings.")
        #expect(MeetingsEmptyCause.filters.detail(in: "All meetings") == "Searched all meetings.")
        #expect(MeetingsEmptyCause.filters.detail(in: "Workshops") == "Searched in Workshops.")
    }

    @Test("An empty category has one name in the table, the pane and the edit menu")
    func oneNameForNoCategory() throws {
        #expect(DictionaryPageCopy.WordDetail.none == DictionaryPageCopy.noCategory)
        let pane = try source("dictionary-word-detail-view.swift")
        #expect(pane.contains("empty: DictionaryPageCopy.noCategory"))
    }

    @Test("The folded example of a narrow Templates page wears a sign for looking, not for sound")
    func exampleSignMeansPreview() throws {
        let text = try source("meeting-templates-view.swift")
        #expect(!text.contains("TranscriberIcon(.waveform"))
    }

    @Test("A Chat start page with no meetings names the next step and offers it")
    func emptyChatOffersAMeeting() async throws {
        let directory = temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let controller = try makeController(directory)
        controller.syncAppState()
        let coordinator = controller.meetingChatCoordinator
        coordinator.startDraft(scope: .init(selection: .all))
        let probe = RenderedViewProbe(AnyView(MeetingChatView(
            appState: controller.appState, controller: controller, coordinator: coordinator, surface: .page)),
            width: 900, height: 800)
        defer { probe.close() }
        await probe.settle(12)
        #expect(probe.strings.contains { $0.contains("Record a meeting first") }, "\(probe.strings)")
        #expect(probe.node(label: TranscriberCreationActions.newMeetingTitle) != nil)
        // Nothing is asked about meetings that are not there.
        #expect(!probe.strings.contains { $0.contains(ChatCopy.ScopePicker.suggestions) }, "\(probe.strings)")
        #expect(!probe.strings.contains { $0.contains("these meetings") }, "\(probe.strings)")
    }
}
