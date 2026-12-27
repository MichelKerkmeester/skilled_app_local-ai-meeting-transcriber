// ───────────────────────────────────────────────────────────────
// MODULE: Zoom Sheet Fit Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import CoreGraphics
import Foundation
import TranscriberCore
import SwiftUI
import Testing
@testable import TranscriberApp

// A sheet grows with the zoom, so its ceiling has to be the window that presents it and not the
// display. The two only agree when the window fills the display, and the dashboard opens smaller
// than that. These cases hold the sheet sizes to both ceilings and prove a sheet can read the
// window size the dashboard publishes.

@MainActor
@Suite("Zoom sheet fit", .serialized)
struct ZoomSheetFitTests {
    /// The visible frame of the fixture display.
    private static let visibleFrame = CGSize(width: 1470, height: 919)

    /// The content size the dashboard opens with. A zoom step raises the window minimum and grows
    /// the window to it, but never grows the window towards the display, so this stays the real
    /// parent for the sheets a user meets.
    private static let openingWindowContent = CGSize(width: 1120, height: 790)

    private static let zoomedFactors: [CGFloat] = [1.75, 2]

    /// Every sheet that sizes itself from the zoom, with the size its base resolves to at actual
    /// size. Where the zoomed frame offers a range, the widest value it allows is the one tested,
    /// because that is the overhang the user can reach.
    private struct Sheet: Sendable {
        let name: String
        let base: CGSize
    }

    private static let sheets: [Sheet] = [
        Sheet(name: "diagnostic incident report", base: CGSize(width: 720, height: 460)),
        Sheet(name: "granola import", base: CGSize(width: 620, height: 620)),
        Sheet(name: "granola export guide", base: CGSize(width: 1048, height: 0)),
        Sheet(name: "insights share", base: CGSize(width: 880, height: 530)),
        Sheet(name: "meeting screen source picker", base: CGSize(width: 700, height: 540)),
        Sheet(name: "meeting templates manager", base: CGSize(width: 760, height: 520)),
        Sheet(name: "meeting template editor", base: CGSize(width: 480, height: 420)),
        Sheet(name: "people review minimum", base: CGSize(width: 480, height: 420)),
        Sheet(name: "people review ideal", base: CGSize(width: 560, height: 520)),
        Sheet(name: "transcript cleanup presets", base: CGSize(width: 760, height: 560))
    ]

    /// The smallest content size the dashboard window may have at a factor.
    private func windowMinimum(factor: CGFloat) -> CGSize {
        DashboardWindowLayout.minimumContentSize(factor: factor, visible: Self.visibleFrame)
    }

    /// The dashboard window as it really is at a factor: it opens at `openingWindowContent` and a
    /// zoom step grows it only as far as its own minimum.
    private func presentingWindow(factor: CGFloat) -> CGSize {
        let minimum = windowMinimum(factor: factor)
        return CGSize(
            width: max(Self.openingWindowContent.width, minimum.width),
            height: max(Self.openingWindowContent.height, minimum.height)
        )
    }

    /// The production sizing path for a sheet, kept in one place so every case below follows the
    /// same function the views call.
    private func sheetSize(_ base: CGSize, factor: CGFloat, presenting: CGSize?) -> CGSize {
        TranscriberZoomWindowSizing.sheetContentSize(base: base, factor: factor,
                                                screen: Self.visibleFrame, presenting: presenting)
    }

    private func fits(_ size: CGSize, in limit: CGSize) -> Bool {
        size.width <= limit.width && size.height <= limit.height
    }

    private func describe(_ size: CGSize) -> String {
        "\(Int(size.width.rounded())) by \(Int(size.height.rounded()))"
    }

    @Test("a sheet that fits the window minimum at actual size still fits it at every zoom step")
    func fitsWindowMinimumWhenItFitsAtActualSize() {
        for sheet in Self.sheets {
            guard fits(sheetSize(sheet.base, factor: 1, presenting: nil), in: windowMinimum(factor: 1)) else {
                continue
            }
            for factor in Self.zoomedFactors {
                let size = sheetSize(sheet.base, factor: factor, presenting: nil)
                let limit = windowMinimum(factor: factor)
                #expect(fits(size, in: limit),
                        "\(sheet.name) is \(describe(size)) at \(factor), over the window minimum \(describe(limit))")
            }
        }
    }

    @Test("a sheet that fits the presenting window at actual size stays inside it when zoomed")
    func fitsPresentingWindowWhenItFitsAtActualSize() {
        for sheet in Self.sheets {
            guard fits(sheetSize(sheet.base, factor: 1, presenting: nil), in: presentingWindow(factor: 1)) else {
                continue
            }
            for factor in Self.zoomedFactors {
                let limit = presentingWindow(factor: factor)
                let size = sheetSize(sheet.base, factor: factor, presenting: limit)
                #expect(fits(size, in: limit),
                        "\(sheet.name) is \(describe(size)) at \(factor), over the presenting window \(describe(limit))")
            }
        }
    }

    @Test("no sheet is smaller at a zoom step than at actual size")
    func neverSmallerThanActualSize() {
        for sheet in Self.sheets {
            let actual = sheetSize(sheet.base, factor: 1, presenting: presentingWindow(factor: 1))
            #expect(actual == sheet.base, "\(sheet.name) is \(describe(actual)), not its base at actual size")
            for factor in Self.zoomedFactors {
                let size = sheetSize(sheet.base, factor: factor, presenting: presentingWindow(factor: factor))
                #expect(size.width >= sheet.base.width && size.height >= sheet.base.height,
                        "\(sheet.name) shrank to \(describe(size)) at \(factor)")
            }
        }
    }

    @MainActor
    final class Seen {
        var size: CGSize?
        var appeared = false
    }

    private struct SheetProbe: View {
        let seen: Seen
        @PresentingWindowSize private var presentingContentSize

        var body: some View {
            Color.clear
                .frame(width: 300, height: 200)
                .onAppear {
                    seen.appeared = true
                    seen.size = presentingContentSize
                }
        }
    }

    private struct SheetHost: View {
        let seen: Seen
        @State private var isPresented = false

        var body: some View {
            Color.clear
                .frame(width: 900, height: 700)
                .onAppear { isPresented = true }
                .sheet(isPresented: $isPresented) { SheetProbe(seen: seen) }
        }
    }

    /// The shape the dashboard uses: an ancestor publishes the window size and a view below it
    /// presents the sheet. Publishing below the presentation would leave the sheet without a value,
    /// so this case fails if the two are ever swapped.
    private struct SheetPresenter: View {
        let seen: Seen
        @State private var model = PresentingContentSize(CGSize(width: 640, height: 480))

        var body: some View {
            SheetHost(seen: seen)
                .environment(\.presentingContentSize, model)
        }
    }

    private struct SizeReader: View {
        let scope: String
        @PresentingWindowSize private var window

        var body: some View {
            let _ = PerformanceCounters.count(.windowSizeReaderRuns, scope: scope)
            Color.clear.frame(width: window?.width ?? 0, height: 10)
        }
    }

    private struct HeightReader: View {
        let scope: String
        @PresentingWindowSize private var window

        var body: some View {
            let _ = PerformanceCounters.count(.windowHeightReaderRuns, scope: scope)
            Color.clear.frame(width: 10, height: _window.height ?? 0)
        }
    }

    /// Runs whenever the inherited page width or window size is a new value. It names both, because a
    /// view is only woken for the values it reads.
    private struct InheritedValuesReader: View {
        let scope: String
        @Environment(\.self) private var values

        var body: some View {
            let _ = PerformanceCounters.count(.inheritedValuesReaderRuns, scope: scope)
            let _ = (values.transcriberPageWidth, values.presentingContentSize)
            Color.clear.opacity(values.isEnabled ? 1 : 0.5)
        }
    }

    @Test("a new window size reaches the parts that read it and no others")
    func aNewSizeReachesItsReadersOnly() async throws {
        let scope = "window-size-\(UUID().uuidString)"
        let model = PresentingContentSize(CGSize(width: 900, height: 700))
        let host = NSHostingView(rootView: VStack {
            SizeReader(scope: scope)
            HeightReader(scope: scope)
            InheritedValuesReader(scope: scope)
        }.environment(\.presentingContentSize, model))
        host.frame = NSRect(x: 0, y: 0, width: 1_200, height: 900)
        func counts() -> [Int] {
            [PerformanceCounters.Name.windowSizeReaderRuns, .windowHeightReaderRuns, .inheritedValuesReaderRuns]
                .map { PerformanceCounters.value($0, scope: scope) }
        }
        /// Draws until the wanted reader ran and three draws in a row ran nothing, or for three seconds.
        func runs(until isReached: ([Int]) -> Bool) async throws -> [Int] {
            let deadline = ContinuousClock.now + .seconds(3)
            var quiet = 0
            while quiet < 3, ContinuousClock.now < deadline {
                let before = counts()
                host.layoutSubtreeIfNeeded()
                try await Task.sleep(for: .milliseconds(30))
                quiet = isReached(counts()) && counts() == before ? quiet + 1 : 0
            }
            return counts()
        }
        let first = try await runs { $0.allSatisfy { $0 > 0 } }
        try #require(first.allSatisfy { $0 > 0 }, "a reader is not counted")
        model.size = CGSize(width: 880, height: 700)
        let narrower = try await runs { $0[0] > first[0] }
        #expect(narrower[0] > first[0], "the reader of the size kept the old one")
        #expect(narrower[1] == first[1], "a width step ran the reader of the height")
        #expect(narrower[2] == first[2], "a width step changed a value every view inherits")
        model.size = CGSize(width: 880, height: 640)
        let lower = try await runs { $0[1] > narrower[1] }
        #expect(lower[1] > narrower[1], "the reader of the height kept the old one")
        #expect(lower[2] == first[2], "a height step changed a value every view inherits")
    }

    @Test("the page gutter is the same for the width a container says and for its own")
    func containerWidthKeepsTheGutter() {
        for factor: CGFloat in [0.8, 1, 1.25, 1.5, 2] {
            let widest = TranscriberFluidLength.gutterStandsFrom(factor: factor)
            for width in stride(from: CGFloat(1), through: 4_000, by: 7) {
                #expect(TranscriberFluidLength.pageGutter.points(width: min(width, widest), factor: factor)
                        == TranscriberFluidLength.pageGutter.points(width: width, factor: factor))
            }
        }
    }

    @Test("a wide page container changes no inherited value on a width step")
    func aWidePageStandsStill() async throws {
        let scope = "page-width-\(UUID().uuidString)"
        let widest = TranscriberFluidLength.gutterStandsFrom()
        let host = NSHostingView(rootView: InheritedValuesReader(scope: scope).transcriberPageContainer())
        host.sizingOptions = []
        // Without a window the page never hears its own width.
        let window = NSWindow(contentRect: NSRect(x: -20_000, y: -20_000, width: widest + 400, height: 300),
                              styleMask: [.borderless], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = host
        defer {
            window.contentView = nil
            window.close()
        }
        func runs(width: CGFloat, until isReached: (Int) -> Bool = { _ in true }) async throws -> Int {
            window.setContentSize(NSSize(width: width, height: 300))
            let count = { PerformanceCounters.value(.inheritedValuesReaderRuns, scope: scope) }
            let deadline = ContinuousClock.now + .seconds(3)
            var quiet = 0
            while quiet < 5, ContinuousClock.now < deadline {
                let before = count()
                host.layoutSubtreeIfNeeded()
                try await Task.sleep(for: .milliseconds(30))
                quiet = isReached(count()) && count() == before ? quiet + 1 : 0
            }
            return count()
        }
        // Once before the width is known and once with it.
        let wide = try await runs(width: widest + 400) { $0 > 1 }
        try #require(wide > 1, "the reader never got the width of the page")
        #expect(try await runs(width: widest + 300) == wide, "a step of a wide page woke its parts")
        #expect(try await runs(width: widest - 100) { $0 > wide } > wide, "a narrow page kept the wide width")
    }

    @Test("a sheet reads the window size an ancestor publishes to the view that presents it")
    func sheetReadsThePublishedWindowSize() {
        _ = NSApplication.shared
        let seen = Seen()
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 900, height: 700),
                              styleMask: [.titled, .resizable], backing: .buffered, defer: false)
        window.contentView = NSHostingView(rootView: SheetPresenter(seen: seen))
        window.makeKeyAndOrderFront(nil)
        defer { window.close() }
        let deadline = Date().addingTimeInterval(5)
        while seen.size == nil && Date() < deadline {
            RunLoop.current.run(mode: .default, before: Date().addingTimeInterval(0.05))
        }
        #expect(seen.appeared, "no sheet was presented, so this case proved nothing")
        #expect(seen.size == CGSize(width: 640, height: 480),
                "the sheet read \(String(describing: seen.size)) instead of what the window published")
    }
}

private extension PerformanceCounters.Name {
    static let windowSizeReaderRuns = PerformanceCounters.Name(rawValue: "windowSizeReaderRuns")
    static let windowHeightReaderRuns = PerformanceCounters.Name(rawValue: "windowHeightReaderRuns")
    static let inheritedValuesReaderRuns = PerformanceCounters.Name(rawValue: "inheritedValuesReaderRuns")
}
