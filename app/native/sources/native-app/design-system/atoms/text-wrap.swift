// ───────────────────────────────────────────────────────────────
// MODULE: Text Wrap
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The two wrap modes of the app's own texts. SwiftUI fills each line and lets the rest fall on
// the next, so a heading or a dialog text can end with one lonely word. Balance narrows the text
// to the narrowest width that keeps the line count, which evens the lines; pretty narrows only as
// far as a lonely short last word needs, and leaves the text alone when no better break fits.
// Both keep the words a real Text — VoiceOver, copying, bold parts and links stay — and report
// the size the plain text would report, so the container around them never moves and left-aligned
// words stay on the left edge while centred words stay centred. A text is measured once per text,
// width and zoom: the chosen width is cached per width, and a width already measured costs nothing.
import SwiftUI

// MARK: - 1. MODE

extension TranscriberTextWrap {
    /// What the wrap does to the line breaks of a text that wraps.
    enum Mode: Equatable, Sendable {
        /// The narrowest width that keeps the line count: the lines come out as even as the words allow.
        case balance
        /// The widest width that keeps the line count and joins a lonely short last word, when one stands.
        case pretty
    }
}

// MARK: - 2. LOGIC

/// The width search, over measurements of the real text. A height stands for a line count: one
/// line more or less always moves the height by far more than the tolerance, so equal heights
/// mean equal line counts whatever the font and the line spacing are.
enum TranscriberTextWrapLogic {
    /// Heights within this distance count as the same line count.
    static let heightTolerance: CGFloat = 0.5
    /// The search stops when the width interval left is this narrow.
    static let widthTolerance: CGFloat = 0.25
    /// A last word at least this share of the line is not short, and pretty leaves it alone.
    static let shortWordShare: CGFloat = 0.5

    /// The word ranges of a text: runs of non-whitespace, so a probe can cut the text at a word
    /// edge and keep every other character, hard line breaks included, exactly as it stands.
    static func words(in text: String) -> [Range<String.Index>] {
        var ranges: [Range<String.Index>] = []
        var start: String.Index?
        for index in text.indices {
            if text[index].isWhitespace {
                if let s = start { ranges.append(s..<index); start = nil }
            } else if start == nil {
                start = index
            }
        }
        if let start { ranges.append(start..<text.endIndex) }
        return ranges
    }

    /// The narrowest width in [floor, full] at which the text keeps the height it has at `full`.
    /// `floor` is the widest word: below it a word would break mid-word or overflow its line.
    /// `height` answers the height of the whole text at a width.
    static func balanced(full: CGFloat, heightAtFull: CGFloat, idealWidth: CGFloat, floor: CGFloat,
                         height: (CGFloat) -> CGFloat) -> CGFloat {
        guard idealWidth > full, floor < full else { return full }
        if height(floor) <= heightAtFull + heightTolerance { return floor }
        var lo = floor, hi = full
        while hi - lo > widthTolerance {
            let mid = (lo + hi) / 2
            if height(mid) <= heightAtFull + heightTolerance { hi = mid } else { lo = mid }
        }
        // The interval invariant holds the height at `hi`; a width that lost it falls back.
        return height(hi) <= heightAtFull + heightTolerance ? hi : full
    }

    /// The widest width that keeps the line count and joins a lonely short last word, else `full`.
    /// `prefixHeight` answers the height of the text without its last word: while that height is
    /// a line less than the whole text's, the last word stands alone on the last line. The search
    /// runs only inside the widths that keep the line count, where the answer moves one way.
    static func pretty(full: CGFloat, heightAtFull: CGFloat, idealWidth: CGFloat, floor: CGFloat,
                       lastWordWidth: CGFloat, height: (CGFloat) -> CGFloat,
                       prefixHeight: (CGFloat) -> CGFloat) -> CGFloat {
        guard idealWidth > full, floor < full else { return full }
        guard lastWordWidth < full * shortWordShare else { return full }
        guard heightAtFull - prefixHeight(full) > heightTolerance else { return full }
        let balance = balanced(full: full, heightAtFull: heightAtFull, idealWidth: idealWidth,
                               floor: floor, height: height)
        func joined(_ width: CGFloat) -> Bool {
            height(width) - prefixHeight(width) <= heightTolerance
        }
        guard joined(balance) else { return full }
        var lo = balance, hi = full
        while hi - lo > widthTolerance {
            let mid = (lo + hi) / 2
            if joined(mid) { lo = mid } else { hi = mid }
        }
        // Both guards hold at `lo` by the interval invariant; a width that lost either falls back.
        guard joined(lo), height(lo) <= heightAtFull + heightTolerance else { return full }
        return lo
    }
}

// MARK: - 3. METRICS

private enum TranscriberTextWrapMetrics {
    /// Cached sizes and chosen widths kept per layout before the cache starts over.
    static let cacheLimit = 256
}

// MARK: - 4. LOG

#if DEBUG
/// What the wrap measured, so a test can count the work and read the chosen width.
/// A release build compiles this out, as the zoom's read counter does.
enum TranscriberTextWrapLog {
    /// Engine measurements the wrap asked for, counting cache misses only.
    nonisolated(unsafe) static var measurements = 0
    /// The last width choice: the width offered and the width chosen.
    nonisolated(unsafe) static var lastChoice: (width: CGFloat, chosen: CGFloat)?

    static func reset() {
        measurements = 0
        lastChoice = nil
    }
}
#endif

// MARK: - 5. LAYOUT

/// Wraps the real text and measures it at candidate widths through hidden probes standing beside
/// it. The probes cut the text at word edges: one holds every word on a line of its own, so its
/// ideal width is the widest word and sets the floor of the search; pretty reads the text without
/// its last word and the last word alone. The probes are never placed, so they draw nothing.
private struct TranscriberTextWrapLayout: Layout {
    let mode: TranscriberTextWrap.Mode
    let alignment: TextAlignment
    /// Everything that changes a measurement — the words, the font, the zoom, the spacing — so a
    /// change invalidates the cache instead of reusing a width measured for other words.
    let context: String
    /// How many probes stand beside the text: 2 for balance, 4 for pretty.
    let probes: Int

    struct Cache {
        var sizes: [String: CGSize] = [:]
        var chosen: [String: CGFloat] = [:]
    }

    func makeCache(subviews: Subviews) -> Cache { Cache() }

    /// The size of one subview at a width, cached per text, probe and width. A nil width asks for
    /// the ideal size, which for the word probe is the widest word and for the text is one line.
    private func measure(_ probe: Int, _ width: CGFloat?, subviews: Subviews, cache: inout Cache) -> CGSize {
        let key = "\(context)|\(probe)|\(width.map { "\($0)" } ?? "ideal")"
        if let found = cache.sizes[key] { return found }
        #if DEBUG
        TranscriberTextWrapLog.measurements += 1
        #endif
        let size = subviews[probe].sizeThatFits(ProposedViewSize(width: width, height: nil))
        if cache.sizes.count >= TranscriberTextWrapMetrics.cacheLimit { cache.sizes.removeAll() }
        cache.sizes[key] = size
        return size
    }

    /// The width the text is placed at for this proposal: the proposal itself, or the width the
    /// mode searched out. No proposal, or a text that fits on one line, keeps the proposal.
    private func chosenWidth(proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) -> CGFloat {
        guard let full = proposal.width, full.isFinite, full > 0 else {
            return measure(0, nil, subviews: subviews, cache: &cache).width
        }
        let key = "\(context)|\(full)"
        if let found = cache.chosen[key] { return found }
        let ideal = measure(0, nil, subviews: subviews, cache: &cache)
        var chosen = full
        if ideal.width > full {
            let heightAtFull = measure(0, full, subviews: subviews, cache: &cache).height
            let floor = measure(1, nil, subviews: subviews, cache: &cache).width
            func height(_ width: CGFloat) -> CGFloat {
                measure(0, width, subviews: subviews, cache: &cache).height
            }
            switch mode {
            case .balance:
                chosen = TranscriberTextWrapLogic.balanced(full: full, heightAtFull: heightAtFull,
                                                           idealWidth: ideal.width, floor: floor, height: height)
            case .pretty:
                if probes >= 4 {
                    let lastWordWidth = measure(3, nil, subviews: subviews, cache: &cache).width
                    func prefixHeight(_ width: CGFloat) -> CGFloat {
                        measure(2, width, subviews: subviews, cache: &cache).height
                    }
                    chosen = TranscriberTextWrapLogic.pretty(full: full, heightAtFull: heightAtFull,
                                                             idealWidth: ideal.width, floor: floor,
                                                             lastWordWidth: lastWordWidth, height: height,
                                                             prefixHeight: prefixHeight)
                }
            }
        }
        if cache.chosen.count >= TranscriberTextWrapMetrics.cacheLimit { cache.chosen.removeAll() }
        cache.chosen[key] = chosen
        #if DEBUG
        TranscriberTextWrapLog.lastChoice = (full, chosen)
        #endif
        return chosen
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) -> CGSize {
        // The container keeps exactly the size the plain text would report; only the breaks change.
        _ = chosenWidth(proposal: proposal, subviews: subviews, cache: &cache)
        return subviews[0].sizeThatFits(proposal)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) {
        let chosen = chosenWidth(proposal: proposal, subviews: subviews, cache: &cache)
        // A parent that gives less room than the text reported keeps the old behaviour: the text
        // wraps at the room it gets. The chosen width never exceeds what the text reported.
        let width = min(chosen, bounds.width)
        let point: CGPoint
        let anchor: UnitPoint
        switch alignment {
        case .center:
            point = CGPoint(x: bounds.midX, y: bounds.minY)
            anchor = .top
        case .trailing:
            point = CGPoint(x: bounds.maxX, y: bounds.minY)
            anchor = .topTrailing
        default:
            point = CGPoint(x: bounds.minX, y: bounds.minY)
            anchor = .topLeading
        }
        subviews[0].place(at: point, anchor: anchor, proposal: ProposedViewSize(width: width, height: nil))
    }

    /// Where the real text's frame starts inside the bounds at the width it is placed at, so the
    /// guides below can answer for the text alone.
    private func placedOrigin(in bounds: CGRect, size: CGSize) -> CGPoint {
        switch alignment {
        case .center: return CGPoint(x: bounds.midX - size.width / 2, y: bounds.minY)
        case .trailing: return CGPoint(x: bounds.maxX - size.width, y: bounds.minY)
        default: return CGPoint(x: bounds.minX, y: bounds.minY)
        }
    }

    /// The guides of the real text only. A layout combines the guides of every subview when it
    /// answers none itself, and the measuring probes stand unplaced beside the text, so the
    /// default would move the baselines and edges a parent aligns to, such as the first text
    /// baseline of a notice row beside its glyph.
    func explicitAlignment(of guide: HorizontalAlignment, in bounds: CGRect, proposal: ProposedViewSize,
                           subviews: Subviews, cache: inout Cache) -> CGFloat? {
        let width = min(chosenWidth(proposal: proposal, subviews: subviews, cache: &cache), bounds.width)
        let size = subviews[0].sizeThatFits(ProposedViewSize(width: width, height: nil))
        let origin = placedOrigin(in: bounds, size: size)
        return subviews[0].dimensions(in: ProposedViewSize(width: width, height: nil))[guide]
            + origin.x - bounds.minX
    }

    func explicitAlignment(of guide: VerticalAlignment, in bounds: CGRect, proposal: ProposedViewSize,
                           subviews: Subviews, cache: inout Cache) -> CGFloat? {
        let width = min(chosenWidth(proposal: proposal, subviews: subviews, cache: &cache), bounds.width)
        let size = subviews[0].sizeThatFits(ProposedViewSize(width: width, height: nil))
        let origin = placedOrigin(in: bounds, size: size)
        return subviews[0].dimensions(in: ProposedViewSize(width: width, height: nil))[guide]
            + origin.y - bounds.minY
    }
}

// MARK: - 6. VIEW

/// A text whose line breaks the mode chooses, for the app's own short texts: headings, dialog
/// texts, empty states, notices, setting descriptions, help and tooltips that wrap. The words stay
/// a real Text, so VoiceOver, copying, bold parts and links work as in a plain Text, and the view
/// reports the size the plain text would report. A text with a line limit is cut text and keeps
/// its limit untouched; meeting notes, the transcript, the editor, chat messages, the terminal,
/// input fields, tables, list rows and anything a person writes never take this part.
struct TranscriberTextWrap: View {
    let mode: Mode
    private let content: Text
    private let floorProbe: Text
    private let prefixProbe: Text?
    private let lastWordProbe: Text?
    private let seed: String

    init(_ text: String, mode: Mode) {
        let ranges = TranscriberTextWrapLogic.words(in: text)
        self.mode = mode
        self.content = Text(text)
        // Every word on a line of its own: the ideal width of this probe is the widest word.
        self.floorProbe = Text(ranges.map { String(text[$0]) }.joined(separator: "\n"))
        if mode == .pretty, ranges.count > 1 {
            self.prefixProbe = Text(String(text[..<ranges[ranges.count - 2].upperBound]))
            self.lastWordProbe = Text(String(text[ranges[ranges.count - 1]]))
        } else {
            self.prefixProbe = nil
            self.lastWordProbe = nil
        }
        self.seed = text
    }

    init(_ text: AttributedString, mode: Mode) {
        let plain = String(text.characters)
        let ranges = TranscriberTextWrapLogic.words(in: plain)
        // A range of the plain string maps to the same characters of the attributed string, so a
        // probe cuts the attributed text at a word edge and keeps every attribute on the way.
        func slice(_ range: Range<String.Index>) -> AttributedString {
            let lower = plain.distance(from: plain.startIndex, to: range.lowerBound)
            let upper = plain.distance(from: plain.startIndex, to: range.upperBound)
            let from = text.index(text.startIndex, offsetByCharacters: lower)
            let to = text.index(text.startIndex, offsetByCharacters: upper)
            return AttributedString(text[from..<to])
        }
        self.mode = mode
        self.content = Text(text)
        self.floorProbe = Text(ranges.map { slice($0) }.reduce(into: AttributedString()) { result, word in
            if !result.characters.isEmpty { result += AttributedString("\n") }
            result += word
        })
        if mode == .pretty, ranges.count > 1 {
            // One contiguous cut up to the end of the word before the last, so hard line breaks
            // and every space between the earlier words stay exactly as they stand.
            self.prefixProbe = Text(slice(plain.startIndex..<ranges[ranges.count - 2].upperBound))
            self.lastWordProbe = Text(slice(ranges[ranges.count - 1]))
        } else {
            self.prefixProbe = nil
            self.lastWordProbe = nil
        }
        self.seed = plain
    }

    @Environment(\.multilineTextAlignment) private var alignment
    @Environment(\.lineLimit) private var lineLimit
    @Environment(\.font) private var font
    @Environment(\.lineSpacing) private var lineSpacing
    @Environment(\.textCase) private var textCase

    @ViewBuilder
    var body: some View {
        if lineLimit != nil {
            // Cut text keeps its limit; the modes are for text that wraps whole.
            content
        } else {
            let context = "\(seed)|\(mode)|\(TranscriberTheme.zoom.factor)|\(String(describing: font))|\(lineSpacing)|\(String(describing: textCase))"
            TranscriberTextWrapLayout(mode: mode, alignment: alignment, context: context,
                                      probes: prefixProbe == nil ? 2 : 4) {
                content
                floorProbe
                    .hidden()
                    .accessibilityHidden(true)
                    .allowsHitTesting(false)
                if let prefixProbe {
                    prefixProbe
                        .hidden()
                        .accessibilityHidden(true)
                        .allowsHitTesting(false)
                }
                if let lastWordProbe {
                    lastWordProbe
                        .hidden()
                        .accessibilityHidden(true)
                        .allowsHitTesting(false)
                }
            }
        }
    }
}
