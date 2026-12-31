// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Title Layout Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Observation
import SwiftUI
import Testing
@testable import TranscriberApp

@Suite("Meeting title layout")
@MainActor
struct MeetingTitleLayoutTests {
    private func width(of title: String, proposed: CGFloat, titleSize: CGFloat = 30) -> CGFloat {
        let column = VStack(alignment: .leading, spacing: 0) {
            MarqueeTitleTextField(text: .constant(title), titleSize: titleSize, onSubmit: {}, onTextChange: {})
            Text("below")
        }
        return NSHostingController(rootView: column)
            .sizeThatFits(in: CGSize(width: proposed, height: 400)).width
    }

    @Test("long titles fill the available width without widening standard or compact layouts",
          arguments: [CGFloat(260), 500, 900], [CGFloat(24), 30])
    func longTitleStaysInsideThePane(proposedWidth: CGFloat, titleSize: CGFloat) {
        let title = "Advanced Estate Planning Discussion with ASLG with Emma Osborne"
        #expect(abs(width(of: title, proposed: proposedWidth, titleSize: titleSize) - proposedWidth) < 0.5)
    }

    @Test("a short title takes no more room than a long one")
    func shortAndLongTitlesAgree() {
        #expect(width(of: "Standup", proposed: 500) == width(of: String(repeating: "Long title ", count: 12), proposed: 500))
    }

    @Test("the title row does not absorb extra height",
          arguments: [CGFloat(100), 400, 900], [CGFloat(24), 30])
    func titleHeightStaysBounded(proposedHeight: CGFloat, titleSize: CGFloat) {
        let row = MarqueeTitleTextField(
            text: .constant("A long meeting title"), titleSize: titleSize, onSubmit: {}, onTextChange: {}
        )
        let host = NSHostingController(rootView: row)
        let naturalHeight = host.sizeThatFits(in: CGSize(width: 500, height: 0)).height
        let size = host.sizeThatFits(in: CGSize(width: 500, height: proposedHeight))
        // Font metrics differ between the compact and standard titles (and SDKs).
        // The invariant is one readable line, independent of surplus parent height.
        let textHeight = NSHostingController(rootView: Text("A long meeting title")
            .font(TranscriberTheme.font(size: titleSize, weight: .bold)).fixedSize())
            .sizeThatFits(in: CGSize(width: 500, height: proposedHeight)).height
        #expect(abs(size.height - naturalHeight) < 0.5)
        #expect(size.height >= textHeight)
        #expect(size.height <= textHeight + 16)
    }

    @Test("the title field keeps one height through focus, width steps and a zoom step and back")
    @MainActor
    func titleFieldKeepsItsHeight() async throws {
        let zoom = TranscriberTheme.zoom
        let restingScale = zoom.scale
        defer { zoom.setScale(restingScale) }
        zoom.setScale(1)

        let fixture = TitleFieldFixture(width: 500)
        defer { fixture.close() }
        let rest = TranscriberFieldStyle.singleLineHeight(
            for: TranscriberTheme.nativeFont(size: TranscriberStep.text20, weight: .bold))
        fixture.draw(until: rest)
        #expect(abs(fixture.fieldHeightNow - rest) <= 0.5,
                "the title field at rest stood \(fixture.fieldHeightNow), not \(rest)")

        try fixture.focusAndType("Invented new title")
        fixture.draw(until: rest)
        #expect(abs(fixture.fieldHeightNow - rest) <= 0.5,
                "the focused title field stood \(fixture.fieldHeightNow), not \(rest)")

        fixture.blur()
        fixture.draw(until: rest)
        #expect(abs(fixture.fieldHeightNow - rest) <= 0.5,
                "the blurred title field stood \(fixture.fieldHeightNow), not \(rest)")

        for width in [CGFloat(900), 500] {
            fixture.setWidth(width)
            fixture.draw(until: rest)
            #expect(abs(fixture.fieldHeightNow - rest) <= 0.5,
                    "at width \(width) the title field stood \(fixture.fieldHeightNow), not \(rest)")
        }

        zoom.setScale(1.25)
        fixture.draw()
        let zoomed = fixture.fieldHeightNow
        #expect(abs(zoomed - rest) > 0.5, "the title field did not follow the zoom step")
        let freshZoomed = TitleFieldFixture(width: 500)
        defer { freshZoomed.close() }
        freshZoomed.draw(until: zoomed)
        #expect(abs(freshZoomed.fieldHeightNow - zoomed) <= 0.5,
                "hosted \(zoomed) at the zoom step, fresh \(freshZoomed.fieldHeightNow)")

        zoom.setScale(1)
        fixture.draw(until: rest)
        #expect(abs(fixture.fieldHeightNow - rest) <= 0.5,
                "after the zoom step back the title field stood \(fixture.fieldHeightNow), not \(rest)")
        let freshRest = TitleFieldFixture(width: 500)
        defer { freshRest.close() }
        freshRest.draw(until: rest)
        #expect(abs(freshRest.fieldHeightNow - rest) <= 0.5,
                "fresh \(freshRest.fieldHeightNow) at rest, hosted \(rest)")
    }

    @Test("the meeting header places its parts as a fresh header after a people change and width steps")
    @MainActor
    func headerMatchesFreshAfterPeopleAndWidthSteps() async throws {
        let model = HeaderProbeModel()
        let box = HeaderFrameBox()
        let fixture = HeaderProbeFixture(model: model, box: box, width: 500)
        defer { fixture.close() }

        func freshFrames(width: CGFloat, peopleWidth: CGFloat) async throws -> [String: CGRect] {
            let freshModel = HeaderProbeModel()
            freshModel.peopleWidth = peopleWidth
            let freshBox = HeaderFrameBox()
            let fresh = HeaderProbeFixture(model: freshModel, box: freshBox, width: width)
            defer { fresh.close() }
            try await fresh.settled()
            return freshBox.frames
        }
        func expectFrames(_ label: String, width: CGFloat, peopleWidth: CGFloat) async throws {
            try await fixture.settled()
            let expected = try await freshFrames(width: width, peopleWidth: peopleWidth)
            for name in ["header", "title", "meta", "people"] {
                guard let actual = box.frames[name], let want = expected[name] else {
                    #expect(false, "\(label): the frame of \(name) is missing")
                    continue
                }
                #expect(abs(actual.minX - want.minX) <= 0.5 && abs(actual.minY - want.minY) <= 0.5
                        && abs(actual.width - want.width) <= 0.5 && abs(actual.height - want.height) <= 0.5,
                        "\(label): \(name) hosted \(actual), fresh \(want)")
            }
        }

        try await fixture.settled()
        try await expectFrames("at rest", width: 500, peopleWidth: 120)

        // The people take a wide form at the same window width. Height and places must follow
        // to the frames a fresh header draws at the same width and form.
        model.peopleWidth = 380
        fixture.draw()
        try await expectFrames("wide people at the same width", width: 500, peopleWidth: 380)

        fixture.setWidth(700)
        fixture.draw()
        try await expectFrames("wide people at a wider width", width: 700, peopleWidth: 380)

        model.peopleWidth = 120
        fixture.setWidth(500)
        fixture.draw()
        try await expectFrames("narrow people wide again", width: 500, peopleWidth: 120)
    }
}

/// One hosted title field over an invented line, in a window outside every screen.
@MainActor
private final class TitleFieldFixture {
    private(set) var window: NSWindow!
    private(set) var host: NSHostingView<AnyView>!

    init(width: CGFloat) {
        _ = NSApplication.shared
        let root = VStack(alignment: .leading, spacing: 0) {
            MarqueeTitleTextField(text: .constant("Invented meeting title"), onSubmit: {}, onTextChange: {})
            Text("below")
        }
        host = NSHostingView(rootView: AnyView(root))
        window = PinnedScaleWindow(
            contentRect: NSRect(x: -20_000, y: -20_000, width: width, height: 300),
            styleMask: [.titled, .resizable, .fullSizeContentView], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.appearance = NSAppearance(named: .darkAqua)
        window.contentView = host
        host.frame = NSRect(origin: .zero, size: window.contentRect(forFrameRect: window.frame).size)
    }

    func draw() {
        host.layoutSubtreeIfNeeded()
        window.displayIfNeeded()
        CATransaction.flush()
    }

    /// Draws until the field stands at the expected height. A new host gives its field the height
    /// only with a later layout pass, which a busy machine can be late with. The wait turns the run
    /// loop without suspending, so no other test can change the shared zoom meanwhile.
    func draw(until height: CGFloat) {
        let deadline = Date(timeIntervalSinceNow: 2)
        draw()
        while abs(fieldHeightNow - height) > 0.5, Date() < deadline {
            RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.02))
            draw()
        }
    }

    func setWidth(_ width: CGFloat) {
        let frame = NSRect(x: -20_000, y: -20_000, width: width, height: 300)
        window.setFrame(frame, display: false)
        host.frame = NSRect(origin: .zero, size: window.contentRect(forFrameRect: window.frame).size)
    }

    private func fields(_ view: NSView) -> [NSTextField] {
        ((view as? NSTextField).map { $0.isEditable ? [$0] : [] } ?? []) + view.subviews.flatMap(fields)
    }

    var fieldHeight: CGFloat? { fields(host).first?.frame.height }
    var fieldHeightNow: CGFloat { fieldHeight ?? -1 }

    func focusAndType(_ title: String) throws {
        draw()
        let field = try #require(fields(host).first, "the title field is not hosted")
        _ = window.makeFirstResponder(field)
        let editor = try #require(field.currentEditor() as? NSTextView, "the title field took no keyboard")
        editor.selectAll(nil)
        editor.insertText(title, replacementRange: editor.selectedRange())
    }

    func blur() {
        window.makeFirstResponder(nil)
    }

    func close() {
        window.contentView = nil
        window.close()
    }
}

/// The width the people take in the header probe, changed without a new host.
@MainActor
@Observable
private final class HeaderProbeModel {
    var peopleWidth: CGFloat = 120
}

@MainActor
private final class HeaderFrameBox {
    var frames: [String: CGRect] = [:]
}

private struct HeaderFrameCell<Content: View>: View {
    let name: String
    let box: HeaderFrameBox
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame in
                box.frames[name] = frame
            }
    }
}

/// The meeting header over invented parts whose sizes follow their proposals, hosted outside
/// every screen. The title wraps, the people take the model's width, the meta line and the
/// times take fixed widths.
@MainActor
private final class HeaderProbeFixture {
    private(set) var window: NSWindow!
    private(set) var host: NSHostingView<AnyView>!

    static let titleWords = String(repeating: "invented ", count: 24)

    init(model: HeaderProbeModel, box: HeaderFrameBox, width: CGFloat) {
        _ = NSApplication.shared
        let root = VStack(alignment: .leading, spacing: 0) {
            HeaderFrameCell(name: "header", box: box) {
                MeetingHeaderBlock(gap: 12, collapsesPeople: false, peopleOnDateLine: false,
                                   dateLineSeparator: 24) {
                    HeaderFrameCell(name: "title", box: box) {
                        Text(Self.titleWords)
                            .font(.system(size: 17))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    HeaderFrameCell(name: "meta", box: box) {
                        Color.clear.frame(width: 260, height: 16)
                    }
                    HeaderFrameCell(name: "people", box: box) {
                        Color.clear.frame(width: model.peopleWidth, height: 20)
                    }
                    Color.clear.frame(width: 300, height: 40)
                    Color.clear.frame(width: 90, height: 16)
                }
            }
            Spacer(minLength: 0)
        }
        host = NSHostingView(rootView: AnyView(root))
        window = PinnedScaleWindow(
            contentRect: NSRect(x: -20_000, y: -20_000, width: width, height: 900),
            styleMask: [.titled, .resizable, .fullSizeContentView], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.appearance = NSAppearance(named: .darkAqua)
        window.contentView = host
        host.frame = NSRect(origin: .zero, size: window.contentRect(forFrameRect: window.frame).size)
    }

    func draw() {
        host.layoutSubtreeIfNeeded()
        window.displayIfNeeded()
        CATransaction.flush()
    }

    func settled() async throws {
        for _ in 0..<10 {
            draw()
            try await Task.sleep(for: .milliseconds(30))
        }
        draw()
    }

    func setWidth(_ width: CGFloat) {
        let frame = NSRect(x: -20_000, y: -20_000, width: width, height: 900)
        window.setFrame(frame, display: false)
        host.frame = NSRect(origin: .zero, size: window.contentRect(forFrameRect: window.frame).size)
    }

    func close() {
        window.contentView = nil
        window.close()
    }
}
