// ───────────────────────────────────────────────────────────────
// MODULE: Drag Parts Resize Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import Observation
import SwiftUI
import Testing
@testable import TranscriberCore
@testable import TranscriberApp

private extension PerformanceCounters.Name {
    static let insightsCardMeasures = PerformanceCounters.Name(rawValue: "insightsCardMeasures")
}

private struct InsightsMeasureMetrics: Equatable {
    let idealWidth: CGFloat
    let idealHeight: CGFloat
    let wrappedHeight: CGFloat
    let fold: CGFloat
    let zoom: CGFloat
}

/// A child with invented figures. Every answer, including an ideal answer, counts as a request.
private struct InsightsMeasureProbe: Layout {
    let metrics: InsightsMeasureMetrics
    let scope: String

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        PerformanceCounters.count(.insightsCardMeasures, scope: scope)
        let ideal = CGSize(width: metrics.idealWidth * metrics.zoom,
                           height: (metrics.idealHeight + metrics.fold) * metrics.zoom)
        guard proposal.width?.isFinite == true else {
            return CGSize(width: ideal.width, height: proposal.height ?? ideal.height)
        }
        let width = max(0, proposal.width!)
        let lines = max(1, (ideal.width / max(width, 1)).rounded(.up))
        let height = (metrics.wrappedHeight * lines + metrics.fold) * metrics.zoom
        return CGSize(width: width, height: proposal.height ?? height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {}
}

/// A card that folds or loads by itself, so nothing describes the flow around it again.
private struct InsightsGrowingCard: View {
    @MainActor @Observable
    final class Model { var height: CGFloat = 40 }
    let model: Model

    var body: some View { Color.clear.frame(height: model.height) }
}

private final class InsightsSizeBox {
    var size: CGSize?
}

/// Isolates one size and place pair for each width, so the counter reads the flow's work rather
/// than the host's pass count.
private struct InsightsSinglePassLayout: Layout {
    let box: InsightsSizeBox
    let revision: Int

    struct ProposalKey: Equatable {
        let width: CGFloat?

        init(_ proposal: ProposedViewSize) {
            width = proposal.width?.isFinite == true ? proposal.width : nil
        }
    }

    struct PlacementKey: Equatable {
        let bounds: CGRect
    }

    struct Cache {
        var revision: Int?
        var proposal: ProposalKey?
        var size: CGSize?
        var placement: PlacementKey?
    }

    func makeCache(subviews: Subviews) -> Cache {
        Cache(revision: nil, proposal: nil, size: nil, placement: nil)
    }

    func updateCache(_ cache: inout Cache, subviews: Subviews) {
        cache = makeCache(subviews: subviews)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) -> CGSize {
        let key = ProposalKey(proposal)
        if cache.revision == revision, cache.proposal == key, let size = cache.size {
            box.size = size
            return size
        }
        let size = subviews[0].sizeThatFits(proposal)
        cache.revision = revision
        cache.proposal = key
        cache.size = size
        box.size = size
        return size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) {
        let placedProposal = ProposedViewSize(width: bounds.width, height: bounds.height)
        let key = PlacementKey(bounds: bounds)
        guard cache.revision != revision || cache.placement != key else { return }
        if cache.revision != revision {
            cache.proposal = nil
            cache.size = nil
        }
        subviews[0].place(at: bounds.origin, anchor: .topLeading, proposal: placedProposal)
        cache.revision = revision
        cache.placement = key
    }
}

private struct InsightsFlowHost: View {
    let cards: [InsightsCard]
    let metrics: [InsightsMeasureMetrics]
    let gap: CGFloat
    let scope: String
    let box: InsightsSizeBox
    let revision: Int

    var body: some View {
        InsightsSinglePassLayout(box: box, revision: revision) {
            InsightsCardFlowLayout(cards: cards, columns: 2, gap: gap) {
                ForEach(0..<cards.count, id: \.self) { index in
                    InsightsMeasureProbe(metrics: metrics[index], scope: scope) {}
                }
            }
        }
    }
}

@MainActor
@Suite("Drag parts resize", .serialized)
struct DragPartsResizeTests {
    private let cards: [InsightsCard] = [.apps, .meetingTypes]
    private let gap: CGFloat = 12

    private func metrics(zoom: CGFloat = 1, fold: CGFloat = 0, dataShift: CGFloat = 0)
        -> [InsightsMeasureMetrics] {
        [
            InsightsMeasureMetrics(idealWidth: 180 + dataShift, idealHeight: 80 + dataShift,
                                   wrappedHeight: 45 + dataShift, fold: fold, zoom: zoom),
            InsightsMeasureMetrics(idealWidth: 220 + dataShift, idealHeight: 95 + dataShift,
                                   wrappedHeight: 55 + dataShift, fold: fold, zoom: zoom),
        ]
    }

    private func host(_ content: InsightsFlowHost, width: CGFloat)
        -> (window: NSWindow, view: NSHostingView<InsightsFlowHost>) {
        _ = NSApplication.shared
        let view = NSHostingView(rootView: content)
        view.sizingOptions = []
        let frame = NSRect(x: -20_000, y: -20_000, width: width, height: 500)
        let window = NSWindow(contentRect: frame, styleMask: [.borderless], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = view
        view.frame = NSRect(origin: .zero, size: frame.size)
        view.layoutSubtreeIfNeeded()
        return (window, view)
    }

    private func settle(_ view: NSView) async {
        for _ in 0..<8 {
            view.layoutSubtreeIfNeeded()
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(10))
        }
    }

    private func resize(_ window: NSWindow, _ view: NSHostingView<InsightsFlowHost>, width: CGFloat) {
        let frame = NSRect(x: window.frame.origin.x, y: window.frame.origin.y,
                           width: width, height: window.frame.height)
        window.setFrame(frame, display: false)
        view.frame = NSRect(origin: .zero, size: window.contentRect(forFrameRect: frame).size)
        view.layoutSubtreeIfNeeded()
    }

    private func close(_ window: NSWindow) {
        window.contentView = nil
        window.close()
    }

    private func expectFreshSize(cards: [InsightsCard], metrics: [InsightsMeasureMetrics], gap: CGFloat,
                                 width: CGFloat, revision: Int, live: InsightsSizeBox) async throws {
        let fresh = InsightsSizeBox()
        let content = InsightsFlowHost(cards: cards, metrics: metrics, gap: gap,
                                       scope: UUID().uuidString, box: fresh, revision: revision)
        let (window, view) = host(content, width: width)
        defer { close(window) }
        await settle(view)
        let expected = try #require(fresh.size)
        let actual = try #require(live.size)
        #expect(abs(actual.width - expected.width) < 0.001)
        #expect(abs(actual.height - expected.height) < 0.001)
    }

    @Test("a width step asks each ordinary child once for its height and once for its place")
    func widthStepMeasuresOnce() async throws {
        let scope = UUID().uuidString
        let box = InsightsSizeBox()
        let initial = metrics()
        let content = InsightsFlowHost(cards: cards, metrics: initial, gap: gap,
                                       scope: scope, box: box, revision: 0)
        let (window, view) = host(content, width: 320)
        defer { close(window) }
        await settle(view)

        let before = PerformanceCounters.value(.insightsCardMeasures, scope: scope)
        resize(window, view, width: 400)
        await settle(view)
        // Once for its height at the new width, and once by SwiftUI for the place it gets.
        #expect(PerformanceCounters.value(.insightsCardMeasures, scope: scope) - before == 2 * cards.count)
        try await expectFreshSize(cards: cards, metrics: initial, gap: gap,
                                  width: 400, revision: 0, live: box)
    }

    @Test("data, a fold and zoom match a fresh flow at the same width")
    func changesMatchFreshFlow() async throws {
        let scope = UUID().uuidString
        let box = InsightsSizeBox()
        var current = metrics()
        var revision = 0
        let content = InsightsFlowHost(cards: cards, metrics: current, gap: gap,
                                       scope: scope, box: box, revision: revision)
        let (window, view) = host(content, width: 360)
        defer { close(window) }
        await settle(view)

        current = metrics(dataShift: 25)
        revision += 1
        view.rootView = InsightsFlowHost(cards: cards, metrics: current, gap: gap,
                                         scope: scope, box: box, revision: revision)
        await settle(view)
        try await expectFreshSize(cards: cards, metrics: current, gap: gap,
                                  width: 360, revision: revision, live: box)

        current = metrics(fold: 30, dataShift: 25)
        revision += 1
        view.rootView = InsightsFlowHost(cards: cards, metrics: current, gap: gap,
                                         scope: scope, box: box, revision: revision)
        await settle(view)
        try await expectFreshSize(cards: cards, metrics: current, gap: gap,
                                  width: 360, revision: revision, live: box)

        current = metrics(zoom: 1.5, fold: 30, dataShift: 25)
        revision += 1
        view.rootView = InsightsFlowHost(cards: cards, metrics: current, gap: gap,
                                         scope: scope, box: box, revision: revision)
        await settle(view)
        try await expectFreshSize(cards: cards, metrics: current, gap: gap,
                                  width: 360, revision: revision, live: box)
    }

    @Test("a card that grows by itself makes the flow grow")
    func selfChangingCardReachesTheFlow() async throws {
        let card = InsightsGrowingCard.Model()
        let box = InsightsSizeBox()
        let content = VStack(spacing: 0) {
            InsightsCardFlowLayout(cards: cards, columns: 2, gap: gap) {
                InsightsGrowingCard(model: card)
                Color.clear.frame(height: 20)
            }
            .onGeometryChange(for: CGSize.self) { $0.size } action: { box.size = $0 }
            Spacer(minLength: 0)
        }
        let host = NSHostingView(rootView: content)
        host.frame = NSRect(x: 0, y: 0, width: 360, height: 700)
        func settledHeight(is wanted: CGFloat) async throws -> CGFloat? {
            let deadline = ContinuousClock.now + .seconds(3)
            while box.size?.height != wanted, ContinuousClock.now < deadline {
                host.layoutSubtreeIfNeeded()
                try await Task.sleep(for: .milliseconds(20))
            }
            return box.size?.height
        }
        #expect(try await settledHeight(is: 40) == 40)
        card.height = 130
        #expect(try await settledHeight(is: 130) == 130)
        card.height = 60
        #expect(try await settledHeight(is: 60) == 60)
    }

    @Test("drop geometry keeps the first height and decides both halves")
    func dropGeometryKeepsBothHalves() throws {
        let source = try appSource("sidebar-order.swift")
        let row = try block(in: source, from: "struct SidebarDropModifier: ViewModifier {",
                            to: "// MARK: - 6a. SHARED DROP FEEDBACK")
        let section = try block(in: source, from: "struct SidebarSectionDropModifier: ViewModifier {",
                                to: "// MARK: - 7. SIDEBAR TAB DROP DELEGATE")
        for content in [row, section] {
            #expect(content.contains(".onGeometryChange(for: CGFloat.self) { $0.size.height }"))
            #expect(!content.contains("GeometryReader"))
            #expect(!content.contains(".background {"))
        }
        #expect(row.contains("@State private var rowHeight: CGFloat = 36"))
        #expect(row.contains("action: { rowHeight = $0 }"))
        #expect(row.contains("target: tab, rowHeight: rowHeight"))
        #expect(section.contains("@State private var sectionHeight: CGFloat = SidebarMetrics.rowHeight"))
        #expect(section.contains("action: { sectionHeight = $0 }"))
        #expect(section.contains("target: section, sectionHeight: sectionHeight"))
        #expect(source.contains("info.location.y >= rowHeight / 2"))
        #expect(source.contains("info.location.y >= sectionHeight / 2"))

        let height: CGFloat = 120
        func after(_ y: CGFloat) -> Bool { y >= height / 2 }
        #expect(!after(30))
        #expect(after(90))
        let upper = SidebarOrder.inserting(.app, relativeTo: .library, after: after(30), in: "")
        let lower = SidebarOrder.inserting(.app, relativeTo: .library, after: after(90), in: "")
        #expect(SidebarOrder.sectionOrder(from: upper).firstIndex(of: .app)!
            < SidebarOrder.sectionOrder(from: upper).firstIndex(of: .library)!)
        #expect(SidebarOrder.sectionOrder(from: lower).firstIndex(of: .app)!
            > SidebarOrder.sectionOrder(from: lower).firstIndex(of: .library)!)
    }

    @Test("a layout report installs no geometry tracking without a listener")
    func nilLayoutReportInstallsNothing() throws {
        let source = try appSource("insights-view.swift")
        let report = try block(in: source, from: "private struct InsightsLayoutReport: ViewModifier {",
                               to: "// MARK: - 12. Insights CARDS SHELL")
        #expect(report.contains("if let report"))
        #expect(report.contains("} else {\n            content\n        }"))
        #expect(!report.contains("report?(id"))
    }

    private func appSource(_ name: String) throws -> String {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent("sources/native-app/\(name)"), encoding: .utf8)
    }

    private func block(in source: String, from start: String, to end: String) throws -> String {
        let startRange = try #require(source.range(of: start))
        let suffix = source[startRange.lowerBound...]
        let endRange = try #require(suffix.range(of: end))
        return String(suffix[..<endRange.lowerBound])
    }
}
