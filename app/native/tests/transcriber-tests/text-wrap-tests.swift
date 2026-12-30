// ───────────────────────────────────────────────────────────────
// MODULE: Text Wrap Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The rule of the two wrap modes, the places that take them and the places that never do, the
// measuring a width step costs, and the reading that must stay whole: VoiceOver, copying, bold
// parts and links. Pictures before and after stand with the lane, not here.
import AppKit
import SwiftUI
import Testing
@testable import TranscriberApp

// MARK: - 1. HELPERS

@MainActor
private func fitting(_ view: some View, width: CGFloat) -> CGSize {
    let hosted = NSHostingView(rootView: AnyView(view.frame(width: width).fixedSize(horizontal: false, vertical: true)))
    hosted.frame = NSRect(x: 0, y: 0, width: width, height: 600)
    _ = hosted.fittingSize
    hosted.layoutSubtreeIfNeeded()
    return hosted.fittingSize
}

@MainActor
private func idealWidth(_ view: some View) -> CGFloat {
    NSHostingView(rootView: AnyView(view)).fittingSize.width
}

/// The lines the system text engine draws at a width, read through AppKit with the standard
/// line break strategy, which is the strategy SwiftUI's Text applies by default on this system.
/// The font matches the `.system(size: 13)` the hosted views take, so both engines agree.
private func groundTruthLines(_ text: String, width: CGFloat) -> [String] {
    let store = NSTextStorage()
    let style = NSMutableParagraphStyle()
    style.lineBreakStrategy = .standard
    let length = (text as NSString).length
    let attributed = NSMutableAttributedString(string: text)
    attributed.addAttribute(.paragraphStyle, value: style, range: NSRange(location: 0, length: length))
    attributed.addAttribute(.font, value: NSFont.systemFont(ofSize: 13), range: NSRange(location: 0, length: length))
    store.setAttributedString(attributed)
    let manager = NSLayoutManager()
    store.addLayoutManager(manager)
    let container = NSTextContainer(size: NSSize(width: width, height: 10_000))
    container.lineFragmentPadding = 0
    manager.addTextContainer(container)
    manager.ensureLayout(for: container)
    var lines: [String] = []
    var glyph = 0
    let full = text as NSString
    while glyph < manager.numberOfGlyphs {
        var effective = NSRange()
        _ = manager.lineFragmentRect(forGlyphAt: glyph, effectiveRange: &effective)
        let range = manager.characterRange(forGlyphRange: effective, actualGlyphRange: nil)
        lines.append(full.substring(with: range).trimmingCharacters(in: .whitespacesAndNewlines))
        let next = NSMaxRange(effective)
        if next <= glyph { break }
        glyph = next
    }
    return lines
}

/// A greedy wrapper over word widths, for testing the pure search without hosting a view.
private func greedyLineCount(wordWidths: [CGFloat], space: CGFloat, width: CGFloat) -> Int {
    var lines = 1
    var used = 0.0
    for (index, word) in wordWidths.enumerated() {
        let needed = index == 0 ? word : used + space + word
        if index > 0, needed > width {
            lines += 1
            used = word
        } else {
            used = needed
        }
    }
    return lines
}

private func simulatedHeight(wordWidths: [CGFloat], space: CGFloat, lineHeight: CGFloat, width: CGFloat) -> CGFloat {
    CGFloat(greedyLineCount(wordWidths: wordWidths, space: space, width: width)) * lineHeight
}

// MARK: - 2. LOGIC

@Suite("Text wrap logic")
struct TextWrapLogicTests {
    private let words: [CGFloat] = [30, 40, 50, 20]
    private let space: CGFloat = 5
    private let lineHeight: CGFloat = 16

    private func height(_ width: CGFloat) -> CGFloat {
        simulatedHeight(wordWidths: words, space: space, lineHeight: lineHeight, width: width)
    }

    private func height(_ width: CGFloat, words: [CGFloat]) -> CGFloat {
        simulatedHeight(wordWidths: words, space: space, lineHeight: lineHeight, width: width)
    }

    @Test("words are the runs between whitespace, hard breaks included")
    func wordRanges() {
        let text = "aa bb\ncc "
        let ranges = TranscriberTextWrapLogic.words(in: text)
        #expect(ranges.map { String(text[$0]) } == ["aa", "bb", "cc"])
        #expect(TranscriberTextWrapLogic.words(in: "").isEmpty)
        #expect(TranscriberTextWrapLogic.words(in: "   ").isEmpty)
    }

    @Test("balance keeps the line count and finds the narrowest even width")
    func balanceNarrows() {
        // At 130 the greedy lines are [w1 w2 w3][w4]; the narrowest two-line width is 75, [w1 w2][w3 w4].
        let full: CGFloat = 130
        let base = height(full)
        #expect(base == 2 * lineHeight)
        let chosen = TranscriberTextWrapLogic.balanced(full: full, heightAtFull: base, idealWidth: 155,
                                                       floor: 50, height: height)
        #expect(abs(chosen - 75) < 0.5)
        #expect(height(chosen) == base)
    }

    @Test("balance leaves a text on one line and a text narrower than its widest word alone")
    func balanceNoOps() {
        #expect(TranscriberTextWrapLogic.balanced(full: 200, heightAtFull: lineHeight, idealWidth: 155,
                                                  floor: 50, height: height) == 200)
        #expect(TranscriberTextWrapLogic.balanced(full: 130, heightAtFull: 2 * lineHeight, idealWidth: 155,
                                                  floor: 200, height: height) == 130)
    }

    @Test("pretty joins a lonely short last word at the widest width that keeps the line count")
    func prettyJoins() {
        // At 130 the last word stands alone; just below 130 the line above gives it company.
        let full: CGFloat = 130
        let base = height(full)
        func prefixHeight(_ width: CGFloat) -> CGFloat {
            simulatedHeight(wordWidths: Array(words.dropLast()), space: space, lineHeight: lineHeight, width: width)
        }
        let chosen = TranscriberTextWrapLogic.pretty(full: full, heightAtFull: base, idealWidth: 155, floor: 50,
                                                     lastWordWidth: 20, height: height, prefixHeight: prefixHeight)
        #expect(chosen < full)
        #expect(chosen > 129)
        #expect(height(chosen) == base)
        #expect(greedyLineCount(wordWidths: words, space: space, width: chosen) == 2)
    }

    @Test("pretty leaves a last word that is not short, a last line already full, and a break with no room")
    func prettyNoOps() {
        func prefixHeight(_ width: CGFloat, words: [CGFloat]) -> CGFloat {
            simulatedHeight(wordWidths: Array(words.dropLast()), space: space, lineHeight: lineHeight, width: width)
        }
        // The last word fills half the line or more, so it is not short.
        let wide: [CGFloat] = [30, 40, 50, 90]
        #expect(TranscriberTextWrapLogic.pretty(full: 130, heightAtFull: height(130, words: wide), idealWidth: 225,
                                                floor: 90, lastWordWidth: 90, height: { height($0, words: wide) },
                                                prefixHeight: { prefixHeight($0, words: wide) }) == 130)
        // The last line already holds two words at 100.
        #expect(TranscriberTextWrapLogic.pretty(full: 100, heightAtFull: height(100), idealWidth: 155, floor: 50,
                                                lastWordWidth: 20, height: height,
                                                prefixHeight: { prefixHeight($0, words: words) }) == 100)
        // Pulling a word down would add a line at every narrower width, so no better break fits.
        let tall: [CGFloat] = [60, 60, 60]
        #expect(TranscriberTextWrapLogic.pretty(full: 130, heightAtFull: height(130, words: tall), idealWidth: 190,
                                                floor: 60, lastWordWidth: 60, height: { height($0, words: tall) },
                                                prefixHeight: { prefixHeight($0, words: tall) }) == 130)
    }
}

// MARK: - 3. PLACES

@Suite("Text wrap places")
struct TextWrapPlacesTests {
    static var sourcesURL: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app")
    }

    private static func sources() throws -> [String: String] {
        var result: [String: String] = [:]
        for path in try FileManager.default.subpathsOfDirectory(atPath: sourcesURL.path) where path.hasSuffix(".swift") {
            result[path] = try String(contentsOf: sourcesURL.appendingPathComponent(path), encoding: .utf8)
        }
        return result
    }

    /// The shared parts whose wrapping texts take the part, and no others.
    private static let allowed: Set<String> = [
        "design-system/atoms/text-wrap.swift",
        "design-system/atoms/hover-tip.swift",
        "design-system/organisms/dialog.swift",
        "design-system/organisms/setting-row.swift",
        "design-system/molecules/empty-state.swift",
        "design-system/molecules/notice.swift",
        "design-system/molecules/form-parts.swift",
    ]

    @Test("only the shared parts that wrap take the part")
    func whitelist() throws {
        let users = Set(try Self.sources().filter { $0.value.contains("TranscriberTextWrap") }.keys)
        #expect(users == Self.allowed, "unexpected users: \(users.subtracting(Self.allowed).sorted())")
    }

    @Test("notes, transcript, editor, chat, terminal, inputs, tables and list rows stay plain")
    func excludedAreas() throws {
        let excluded = ["notes", "transcript", "editor", "chat", "terminal", "table", "list-row", "field", "input"]
        for (path, text) in try Self.sources() {
            let name = (path as NSString).lastPathComponent
            guard excluded.contains(where: { name.contains($0) }) else { continue }
            #expect(!text.contains("TranscriberTextWrap"), "\(path) takes the wrap part")
        }
    }
}

// MARK: - 4. MEASURING

@Suite("Text wrap measuring", .serialized)
@MainActor
struct TextWrapMeasuringTests {
    private let text = "Keep editing your notes or return to Meetings. Processing continues in the background."

    @MainActor
    private final class WidthBox: ObservableObject {
        @Published var width: CGFloat = 240
    }

    private struct Driver: View {
        @ObservedObject var box: WidthBox
        let text: String
        let mode: TranscriberTextWrap.Mode

        var body: some View {
            TranscriberTextWrap(text, mode: mode)
                .font(.system(size: 13))
                .frame(width: box.width)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// One layout pass may ask for this many engine measurements at a new width; the search is a
    /// binary search over two probes, so the count stays logarithmic in the width range.
    private static let stepBudget = 64

    private func settle() {
        RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.05))
    }

    private func layout(_ host: NSHostingView<Driver>) {
        _ = host.fittingSize
        host.layoutSubtreeIfNeeded()
        settle()
    }

    @Test("a width already measured costs nothing, and a width step is bounded")
    func cachedAndBounded() {
        let box = WidthBox()
        let host = NSHostingView(rootView: Driver(box: box, text: text, mode: .pretty))
        host.frame = NSRect(x: 0, y: 0, width: 240, height: 600)
        TranscriberTextWrapLog.reset()
        layout(host)
        let first = TranscriberTextWrapLog.measurements
        #expect(first > 0)
        layout(host)
        #expect(TranscriberTextWrapLog.measurements == first, "the same width measured again")

        var counts: [Int] = []
        for step in 1...6 {
            box.width = 240 + CGFloat(step * 10)
            let before = TranscriberTextWrapLog.measurements
            layout(host)
            counts.append(TranscriberTextWrapLog.measurements - before)
        }
        print("TextWrapMeasuring pretty width-step counts: \(counts)")
        #expect(counts.allSatisfy { $0 <= Self.stepBudget }, "a width step cost \(counts)")

        // Back at a width already measured, the cache answers and nothing is measured.
        box.width = 240
        let before = TranscriberTextWrapLog.measurements
        layout(host)
        #expect(TranscriberTextWrapLog.measurements == before, "a measured width measured again")
    }

    @Test("a text on one line measures nothing per new width")
    func oneLineText() {
        let box = WidthBox()
        box.width = 300
        let host = NSHostingView(rootView: Driver(box: box, text: "Short one", mode: .balance))
        host.frame = NSRect(x: 0, y: 0, width: 300, height: 600)
        TranscriberTextWrapLog.reset()
        layout(host)
        var counts: [Int] = []
        for step in 1...4 {
            box.width = 300 + CGFloat(step * 20)
            let before = TranscriberTextWrapLog.measurements
            layout(host)
            counts.append(TranscriberTextWrapLog.measurements - before)
        }
        print("TextWrapMeasuring one-line width-step counts: \(counts)")
        #expect(counts.allSatisfy { $0 <= 1 })
    }
}

// MARK: - 5. READING

@Suite("Text wrap reading", .serialized)
@MainActor
struct TextWrapReadingTests {
    private let meeting = "Harbour planning walk through"

    /// Real app copy in English, with invented German and Portuguese samples of the same shape,
    /// the app's copy being English only.
    private var samples: [(String, String)] {
        [
            ("en", MeetingCopy.Delete.message(meetingTitle: meeting)),
            ("en", StopRecordingWarning(meetingTitle: meeting).message),
            ("de", "Das Meeting wird gelöscht. Die Notizen, das Transkript und die Aufnahme bleiben erhalten."),
            ("pt", "A reunião será excluída. As notas, a transcrição e a gravação ficam guardadas."),
        ]
    }

    private func longestWordWidth(_ text: String) -> CGFloat {
        let words = TranscriberTextWrapLogic.words(in: text).map { String(text[$0]) }
        return words.map { idealWidth(Text($0).font(.system(size: 13))) }.max() ?? 0
    }

    @Test("the container keeps the size the plain text reports")
    func passThrough() {
        let widths: [CGFloat] = [130, 180, 240, 320]
        for text in samples.map({ $0.1 }) + ["Short one"] {
            for width in widths {
                let plain = fitting(Text(text).font(.system(size: 13)), width: width)
                let balanced = fitting(TranscriberTextWrap(text, mode: .balance).font(.system(size: 13)), width: width)
                let pretty = fitting(TranscriberTextWrap(text, mode: .pretty).font(.system(size: 13)), width: width)
                #expect(balanced == plain, "balance moved the container of \(text.prefix(20)) at \(width)")
                #expect(pretty == plain, "pretty moved the container of \(text.prefix(20)) at \(width)")
            }
        }
        var attributed = AttributedString("This meeting repeats every week.")
        if let range = attributed.range(of: "repeats") { attributed[range].font = .system(size: 13).bold() }
        if let range = attributed.range(of: "week.") { attributed[range].link = URL(string: "https://example.com") }
        let plain = fitting(Text(attributed), width: 180)
        let wrapped = fitting(TranscriberTextWrap(attributed, mode: .pretty), width: 180)
        #expect(wrapped == plain)
    }

    @Test("balance keeps the line count over real texts at three widths")
    func balanceKeepsLines() throws {
        let widths: [CGFloat] = [180, 240, 320]
        for (language, text) in samples {
            for width in widths {
                let plain = fitting(Text(text).font(.system(size: 13)), width: width)
                let oneLine = fitting(Text(text).font(.system(size: 13)), width: 10_000).height
                guard plain.height > oneLine else { continue }
                TranscriberTextWrapLog.reset()
                let wrapped = fitting(TranscriberTextWrap(text, mode: .balance).font(.system(size: 13)), width: width)
                #expect(wrapped == plain, "\(language) balance changed the size at \(width)")
                let choice = try #require(TranscriberTextWrapLog.lastChoice)
                #expect(choice.chosen <= width)
                let floor = longestWordWidth(text)
                #expect(choice.chosen >= floor - 0.5, "\(language) balance went below the widest word")
                // The narrowest width that keeps the line count: one point below adds a line.
                if choice.chosen - 1 > floor {
                    let below = fitting(Text(text).font(.system(size: 13)), width: choice.chosen - 1)
                    #expect(below.height > plain.height, "\(language) balance stopped above the narrowest width")
                }
            }
        }
    }

    @Test("pretty and balance add no line over the longer settings and notice texts")
func wrapAddsNoLine() {
        let texts = [
            ProgressStatusRow.processingDetail,
            DictationsCopy.Formatting.footnote,
            DictationsCopy.Formatting.activeFootnote,
            MeetingCopy.Delete.message(meetingTitle: meeting),
            StopRecordingWarning(meetingTitle: meeting).message,
        ]
        let widths: [CGFloat] = [200, 240, 280]
        for text in texts {
            for width in widths {
                let plain = fitting(Text(text).font(.system(size: 13)), width: width)
                let oneLine = fitting(Text(text).font(.system(size: 13)), width: 10_000).height
                guard plain.height > oneLine else { continue }
                let pretty = fitting(TranscriberTextWrap(text, mode: .pretty).font(.system(size: 13)), width: width)
                #expect(pretty.height == plain.height, "pretty added a line for \(text.prefix(24)) at \(width)")
                let balanced = fitting(TranscriberTextWrap(text, mode: .balance).font(.system(size: 13)), width: width)
                #expect(balanced.height == plain.height, "balance added a line for \(text.prefix(24)) at \(width)")
            }
        }
    }

    @Test("the wrap view answers the guides a parent aligns to with the text's own")
func guidesMatchPlain() throws {
        // A layout that answers no guide itself lets the parent combine the guides of every
        // subview, probes included, which moves baselines and centres. The wrap view answers
        // with the real text's guides, so a row beside a glyph and a centred stack keep the
        // geometry the plain text gives them.
        let plain = guideCapture(wrapped: false)
        let wrapped = guideCapture(wrapped: true)
        let plainFirst = try #require(plain.first)
        let wrappedFirst = try #require(wrapped.first)
        #expect(abs(wrappedFirst - plainFirst) < 0.01, "first baseline \(wrappedFirst) vs \(plainFirst)")
        let plainLast = try #require(plain.last)
        let wrappedLast = try #require(wrapped.last)
        #expect(abs(wrappedLast - plainLast) < 0.01, "last baseline \(wrappedLast) vs \(plainLast)")
        let plainCenter = try #require(plain.centerX)
        let wrappedCenter = try #require(wrapped.centerX)
        #expect(abs(wrappedCenter - plainCenter) < 0.01, "centre \(wrappedCenter) vs \(plainCenter)")

        // The row itself keeps the height and width the plain text gives it.
        let title = "Summaries may send data to Custom LLM"
        func row(_ text: AnyView) -> some View {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("\u{26A0}").font(.system(size: 13))
                text
                Spacer(minLength: 8)
            }
        }
        let plainRow = fitting(row(AnyView(Text(title).font(.system(size: 13).bold())
            .fixedSize(horizontal: false, vertical: true))), width: 700)
        let wrappedRow = fitting(row(AnyView(TranscriberTextWrap(title, mode: .balance)
            .font(.system(size: 13).bold()).fixedSize(horizontal: false, vertical: true))), width: 700)
        #expect(wrappedRow == plainRow, "the baseline row changed: \(wrappedRow) vs \(plainRow)")
    }

    /// The guides a baseline row and a centred stack read from the view, plain or wrapped.
    @MainActor
    private func guideCapture(wrapped: Bool) -> (first: CGFloat?, last: CGFloat?, centerX: CGFloat?) {
        final class Box: @unchecked Sendable {
            var first: CGFloat?
            var last: CGFloat?
            var centerX: CGFloat?
        }
        let box = Box()
        let title = "Summaries may send data to Custom LLM"
        let base: AnyView = wrapped
            ? AnyView(TranscriberTextWrap(title, mode: .balance).font(.system(size: 13).bold()))
            : AnyView(Text(title).font(.system(size: 13).bold()))
        let first = base.fixedSize(horizontal: false, vertical: true)
            .alignmentGuide(.firstTextBaseline) { d in
                box.first = d[.firstTextBaseline]
                return d[.firstTextBaseline]
            }
        let last = base.fixedSize(horizontal: false, vertical: true)
            .alignmentGuide(.lastTextBaseline) { d in
                box.last = d[.lastTextBaseline]
                return d[.lastTextBaseline]
            }
        let center = base.fixedSize(horizontal: false, vertical: true)
            .alignmentGuide(HorizontalAlignment.center) { d in
                box.centerX = d[HorizontalAlignment.center]
                return d[HorizontalAlignment.center]
            }
        let host = NSHostingView(rootView: VStack(spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("\u{26A0}").font(.system(size: 13))
                first
                Spacer(minLength: 8)
            }
            HStack(alignment: .lastTextBaseline, spacing: 8) {
                Text("\u{26A0}").font(.system(size: 13))
                last
                Spacer(minLength: 8)
            }
            VStack(alignment: .center, spacing: 2) {
                Text("head").font(.system(size: 13))
                center
            }
        })
        host.frame = NSRect(x: 0, y: 0, width: 700, height: 200)
        host.layoutSubtreeIfNeeded()
        RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.1))
        return (box.first, box.last, box.centerX)
    }

    @Test("pretty joins a lonely short last word and adds no line")
    func prettyJoinsOrphan() throws {
        let text = "Keep editing your notes or return to Meetings. Processing continues in the background."
        let width: CGFloat = 240
        let atFull = groundTruthLines(text, width: width)
        #expect(atFull.count == 3)
        #expect(atFull.last?.split(separator: " ").count == 1, "the sample must stand with a lonely last word")
        TranscriberTextWrapLog.reset()
        let wrapped = fitting(TranscriberTextWrap(text, mode: .pretty).font(.system(size: 13)), width: width)
        let plain = fitting(Text(text).font(.system(size: 13)), width: width)
        #expect(wrapped.height == plain.height, "pretty added a line")
        let choice = try #require(TranscriberTextWrapLog.lastChoice)
        #expect(choice.chosen < width)
        let atChosen = groundTruthLines(text, width: choice.chosen)
        #expect(atChosen.count == atFull.count, "pretty changed the line count")
        #expect(atChosen.last?.split(separator: " ").count ?? 0 >= 2, "the last word still stands alone")
    }

    @Test("pretty leaves a text whose last line already holds words exactly as it stands")
    func prettyLeavesWholeLines() throws {
        let text = "This meeting repeats every week."
        let width: CGFloat = 180
        let atFull = groundTruthLines(text, width: width)
        #expect(atFull.last?.split(separator: " ").count ?? 0 >= 2)
        TranscriberTextWrapLog.reset()
        _ = fitting(TranscriberTextWrap(text, mode: .pretty).font(.system(size: 13)), width: width)
        let choice = try #require(TranscriberTextWrapLog.lastChoice)
        let atChosen = groundTruthLines(text, width: choice.chosen)
        #expect(atChosen == atFull, "pretty re-broke a text that needed nothing")
    }

    @Test("VoiceOver reads the whole text and the link, and no probe leaks")
    func voiceOverReadsWholeText() {
        var attributed = AttributedString("This meeting repeats every week.")
        if let range = attributed.range(of: "repeats") { attributed[range].font = .system(size: 13).bold() }
        if let range = attributed.range(of: "week.") { attributed[range].link = URL(string: "https://example.com") }
        let probe = RenderedViewProbe(
            TranscriberTextWrap(attributed, mode: .pretty)
                .frame(width: 180)
                .fixedSize(horizontal: false, vertical: true),
            width: 180, height: 100)
        defer { probe.close() }
        let texts = probe.nodes.flatMap { [$0.label, $0.value].compactMap { $0 } }
        #expect(texts.contains("This meeting repeats every week."), "VoiceOver lost the whole text: \(texts)")
        #expect(texts.contains("week."), "the link lost its own node: \(texts)")
        #expect(texts.allSatisfy { !$0.contains("\n") }, "a measuring probe leaked into VoiceOver: \(texts)")
    }
}
