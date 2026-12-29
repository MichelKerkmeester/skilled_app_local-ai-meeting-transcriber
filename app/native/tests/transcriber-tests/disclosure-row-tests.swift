// ───────────────────────────────────────────────────────────────
// MODULE: Disclosure Row Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import SwiftUI
import Testing
@testable import TranscriberApp

private func relatedModel(count: Int) -> ContextRailModel {
    let rows = (1...count).map {
        ContextRailModel.Related(meetingID: Int64($0), title: "Beta readiness review \($0)",
                                 whenLabel: "3 Oct", durationLabel: "41 min")
    }
    return ContextRailModel(folderTitle: "Product launch", related: rows)
}

@Suite("Disclosure rows take the whole width", .serialized)
@MainActor
struct DisclosureRowTests {
    @Test("The folder's meetings fold from their whole head row, which speaks its state")
    func relatedFolderHead() async throws {
        let probe = RenderedViewProbe(
            TranscriberDetailsRelatedRows(model: relatedModel(count: 2), onOpenFolder: {})
                .frame(width: 320).padding(20),
            width: 360, height: 420)
        defer { probe.close() }
        await probe.settle()
        let head = try #require(probe.node(label: "In Product launch"))
        #expect(head.frame.width >= 320, "the head is \(head.frame.width) wide")
        #expect(head.frame.height >= 28, "the head is \(head.frame.height) high")
        #expect(head.value == "Expanded")
        #expect(probe.node(containing: "Beta readiness review 1") != nil)
        #expect(head.press())
        await probe.settle()
        #expect(probe.node(label: "In Product launch")?.value == "Collapsed")
        #expect(probe.node(containing: "Beta readiness review 1") == nil)
    }

    @Test("The folder stays one click away as the last row of its meetings")
    func relatedFolderOpens() async throws {
        var opened = 0
        let probe = RenderedViewProbe(
            TranscriberDetailsRelatedRows(model: relatedModel(count: 2), onOpenFolder: { opened += 1 })
                .frame(width: 320).padding(20),
            width: 360, height: 420)
        defer { probe.close() }
        await probe.settle()
        let open = try #require(probe.node(containing: "Open Product launch"))
        #expect(open.frame.width >= 320)
        #expect(open.press())
        #expect(opened == 1)
    }

    @Test("A fold on a page or a sheet is clickable over its whole row")
    func styledDisclosure() async throws {
        let probe = RenderedViewProbe(
            DisclosureGroup("Merged people") { Text("Avery Quinn") }
                .disclosureGroupStyle(TranscriberDisclosureStyle())
                .frame(width: 400),
            width: 400, height: 120)
        defer { probe.close() }
        await probe.settle()
        let row = try #require(probe.node(containing: "Merged people"))
        #expect(row.frame.width >= 399, "the row is \(row.frame.width) wide")
    }
}

@MainActor
private final class CutTexts {
    var texts: [String] = []
}

@Suite("Button labels stay whole while there is room", .serialized)
@MainActor
struct ButtonLabelRoomTests {
    static let zooms: [TranscriberZoomStep] = [.percent100, .percent110, .percent125, .percent150, .percent200]

    /// The texts a hosted view reports as cut. A hosted window has no pointer, so the view is told
    /// to measure as a hover would.
    private func cutTexts(_ view: some View, width: CGFloat, height: CGFloat,
                          expecting title: String) async -> [String] {
        var measured: Set<String> = []
        let cut = CutTexts()
        TranscriberCutTextLog.observer = { full, _ in measured.insert(full) }
        defer { TranscriberCutTextLog.observer = nil }
        // A tooltip that only explains reads like a cut one, so the cut texts are taken from
        // what each text publishes about itself.
        let probe = RenderedViewProbe(view.environment(\.transcriberMeasuresCut, true)
            .onPreferenceChange(TranscriberCutTextKey.self) { texts in
                MainActor.assumeIsolated { cut.texts = texts }
            },
                                      width: width, height: height)
        defer { probe.close() }
        await probe.settle()
        // A view that measured nothing would report nothing cut and pass for no reason.
        #expect(measured.contains(title), "\(title) was not measured")
        return cut.texts.sorted()
    }

    @Test("Show more keeps its words in the details pane", arguments: zooms)
    func showMore(zoom: TranscriberZoomStep) async {
        let before = TranscriberTheme.zoom.step
        TranscriberTheme.zoom.set(zoom)
        defer { TranscriberTheme.zoom.set(before) }
        let pane = TranscriberDetailPane(title: "Details", storedWidth: rem(320)) {
            TranscriberDetailsRelatedRows(model: relatedModel(count: 9), onOpenFolder: {})
        } empty: {
            EmptyView()
        }
        let cut = await cutTexts(pane, width: rem(320), height: rem(700), expecting: "Show more")
        #expect(!cut.contains("Show more"), "cut at \(zoom.rawValue) percent: \(cut)")
    }

    @Test("Section heads and tabs keep their words in a wide container", arguments: zooms)
    func headsAndTabs(zoom: TranscriberZoomStep) async {
        let before = TranscriberTheme.zoom.step
        TranscriberTheme.zoom.set(zoom)
        defer { TranscriberTheme.zoom.set(before) }
        let view = VStack(alignment: .leading) {
            TranscriberListSectionHeader(title: "With the same people", count: 12)
            TranscriberUnderlineTabs(options: ["Notes", "Transcript", "Recording"],
                                     selection: .constant("Notes"), accessibilityLabel: "View",
                                     title: { $0 })
        }
        let cut = await cutTexts(view, width: rem(700), height: rem(200), expecting: "With the same people")
        #expect(cut.isEmpty, "cut at \(zoom.rawValue) percent: \(cut)")
    }

    @Test("No button of any size cuts its label in a wide container", arguments: zooms)
    func everyButton(zoom: TranscriberZoomStep) async {
        let before = TranscriberTheme.zoom.step
        TranscriberTheme.zoom.set(zoom)
        defer { TranscriberTheme.zoom.set(before) }
        let titles = ["Show more", "Show more meetings", "Join & transcribe", "Open meeting", "Add person",
                      "Retry locally", "Discard", "Keep audio", "Compare two on a recording", "Today"]
        let sizes: [TranscriberControlSize] = [.compact, .regular, .large]
        let kinds: [TranscriberButtonStyle.Kind] = [.quiet, .secondary]
        let view = VStack(alignment: .leading) {
            ForEach(Array(titles.enumerated()), id: \.offset) { index, title in
                Button {} label: { TranscriberButtonLabel(title) }
                    .buttonStyle(.transcriber(kinds[index % 2], size: sizes[index % 3]))
            }
        }
        let cut = await cutTexts(view, width: rem(600), height: rem(600), expecting: titles[0])
        #expect(cut.isEmpty, "cut at \(zoom.rawValue) percent: \(cut)")
    }
}
