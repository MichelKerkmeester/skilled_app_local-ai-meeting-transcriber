// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Note Faults Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Where the note meets what stands around it, read from the drawn page.
import AppKit
import SwiftUI
import Testing
@testable import TranscriberApp

@MainActor
@Suite("MeetingDetail note surroundings", .serialized)
struct MeetingDetailNoteSurroundingsTests {
    private func page(width: CGFloat, height: CGFloat, notes: String,
                      render: NotesEditorRenderState? = nil) async throws -> MeetingPageProbe {
        try await MeetingPageProbe.make(width: width, height: height, notesRender: render) { library, id in
            try library.store.updateMeetingNotes(id: id, formattedNotes: notes)
        }
    }

    @Test("A short note in a narrow window has Details at the gap a long note has")
    func shortNoteLeavesNoGapAboveDetails() async throws {
        var gaps: [CGFloat] = []
        for lines in [1, 40] {
            let notes = "## Summary\n" + (1...lines).map { "Line \($0) of the note." }.joined(separator: "\n\n")
            let narrow = try await page(width: 620, height: 800, notes: notes)
            defer { narrow.close() }
            let bottom = try #require(narrow.noteTextBottom)
            let details = try #require(narrow.textFrame(MeetingCopy.Detail.detailsTitle))
            gaps.append(details.minY - bottom)
        }
        #expect(abs(gaps[0] - gaps[1]) <= 2, "short \(gaps[0]), long \(gaps[1])")
    }

    @Test("A menu of the note lies over the drag handle of the right column")
    func menuLiesOverTheColumnEdge() async throws {
        let notes = "## Summary\nPlain words stand here and there in one line of the note."
        // An open menu hides the rest of the page from the accessibility tree, so the column's edge
        // is read before the menu opens: the pane's padding left of its title.
        let closed = try await page(width: 764, height: 600, notes: notes)
        defer { closed.close() }
        await closed.settle(20)
        let edge = try #require(closed.textFrame(MeetingCopy.Detail.detailsTitle)).minX - TranscriberTheme.spacing20
        var render = NotesEditorRenderState()
        render.selectionBubbleIndex = 1
        render.selectionBubbleRange = NSRange(location: 0, length: 11)
        render.textColorOpen = true
        let open = try await page(width: 764, height: 600, notes: notes, render: render)
        defer { open.close() }
        await open.settle(20)
        // The handle is not in the accessibility tree either, so it is read from the picture as a
        // thin upright bright line.
        let first = try #require(open.textFrame("Default")), last = try #require(open.textFrame("Violet"))
        #expect(first.minX < edge - 8, "the menu \(first) does not reach the edge \(edge)")
        let image = try #require(open.snapshot())
        let scale = CGFloat(image.pixelsWide) / 764
        func light(_ x: Int, _ y: Int) -> CGFloat {
            image.colorAt(x: x, y: y)?.usingColorSpace(.sRGB)?.brightnessComponent ?? 0
        }
        let side = Int(4 * scale)
        var longest = 0
        for x in Int((edge - 3) * scale)...Int((edge + 3) * scale) {
            var run = 0
            for y in Int(first.minY * scale)..<min(Int(last.maxY * scale), image.pixelsHigh) {
                let here = light(x, y)
                run = here > light(x - side, y) + 0.08 && here > light(x + side, y) + 0.08 ? run + 1 : 0
                longest = max(longest, run)
            }
        }
        #expect(CGFloat(longest) / scale < 16, "a handle \(CGFloat(longest) / scale) points tall shows on the menu")
    }

    @Test("A related meeting beside a note shows day and time under a whole title")
    func relatedRowShowsDayTimeAndWholeTitle() throws {
        let title = "Quillet quarterly planning and review with partners"
        let start = "2025-10-07T10:23:00Z"
        let model = ContextRailModel(shared: ContextRailModel.relatedRows(from: [(1, title, start, 1_440)]))
        let probe = RenderedViewProbe(TranscriberDetailsRelatedRows(model: model).frame(width: 248),
                                      width: 248, height: 200)
        defer { probe.close() }
        let date = try #require(ContextRailModel.parseStart(start))
        let shown = TranscriberDateFormatting.listDateTime(date)
        #expect(probe.strings.contains { $0.contains(shown) }, "\(probe.strings)")
        // The row grows past its one line height when the title takes a second line.
        let row = try #require(probe.nodes.first { ($0.label ?? "").hasPrefix(title) })
        #expect(row.frame.height > rem(MeetingPageMetrics.railRelatedRowHeight) + 2,
                "the title stands on one cut line: \(row.frame)")
        let menu = try #require(MeetingRelatedMenu.sections(model: model) { _ in }.first?.actions.first)
        #expect(menu.subtitle == shown && menu.valueText == nil)
    }
}
