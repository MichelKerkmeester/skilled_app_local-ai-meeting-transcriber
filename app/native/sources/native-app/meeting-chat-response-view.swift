// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Chat Response View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import TranscriberCore

/// Transcriber owns source validation and link policy; the design system owns Markdown layout.
/// The answer reaches the block parser as written, so fenced code stays verbatim and a `<br>`
/// can break a table cell's line. The link and tag policy runs on each run of inline text.
struct MeetingChatAnswerView: View {
    let answer: String
    let citations: [MeetingChatCitation]
    /// Find in chat's words, marked in the answer as they are in the question. Empty marks none.
    var highlightTerms: [String] = []
    /// On the Chat page each citation mark stands as a small plate that chooses its source in
    /// the pane. The window and the panel keep the underlined number that opens the popover.
    var marksAsPills = false
    /// The source key whose mark stands bright. Nil brightens none.
    var selectedSourceKey: String? = nil
    /// The answer's text role. Nil keeps the reading role of the window and the panel. The
    /// Chat page passes the callout role its framed answer stands at.
    var textFont: Font? = nil
    /// Draws the answer in its own bordered box, as the Chat page frames it. Off elsewhere.
    var framed = false

    /// The inputs one block's processed text reads: its text, its citations in order, the
    /// chosen source, the find words, the pill choice, the zoom the code and pill fonts
    /// follow and the contrast setting the theme reads. A change in any of them makes a
    /// different key, so nothing stale can match.
    private struct ProcessedKey: Equatable {
        let text: String
        let citationKeys: [String]
        let selectedKey: String?
        let terms: [String]
        let marksAsPills: Bool
        let zoomFactor: CGFloat
        let zoomStepFactor: CGFloat
        let increasesContrast: Bool
    }

    /// The processed text of the blocks of recent answers, newest first, so a redraw
    /// that leaves an answer as it was does not parse its Markdown again. A streamed
    /// answer still processes once per new piece of text, since each piece makes a
    /// new key.
    @MainActor private static var recentProcessed: [(key: ProcessedKey, value: AttributedString)] = []
    @MainActor private static let recentProcessedLimit = 32

    /// One block's text with its citations, plates and find marks applied, from the
    /// kept few answers or processed now.
    @MainActor static func processed(_ text: String, citations: [MeetingChatCitation],
                                             highlightTerms: [String], marksAsPills: Bool,
                                             selectedSourceKey: String?) -> AttributedString {
        let key = ProcessedKey(text: text, citationKeys: citations.map(\.sourceKey),
                               selectedKey: selectedSourceKey, terms: highlightTerms,
                               marksAsPills: marksAsPills,
                               zoomFactor: TranscriberTheme.zoom.factor,
                               zoomStepFactor: TranscriberTheme.zoom.step.factor,
                               increasesContrast: TranscriberTheme.increasesContrast)
        if let hit = recentProcessed.firstIndex(where: { $0.key == key }) {
            let entry = recentProcessed.remove(at: hit)
            recentProcessed.insert(entry, at: 0)
            return entry.value
        }
        let attributed = MeetingChatView.attributedAnswer(text, citations: citations)
        let marked = marksAsPills ? pillMarks(attributed, selectedKey: selectedSourceKey) : attributed
        let value = TranscriberSearchHighlightLogic.highlighted(marked, terms: highlightTerms)
        recentProcessed.insert((key, value), at: 0)
        if recentProcessed.count > recentProcessedLimit { recentProcessed.removeLast() }
        return value
    }

    var body: some View {
        let response = TranscriberMarkdownResponse(Self.displayText(answer)) { text in
            Self.processed(text, citations: citations, highlightTerms: highlightTerms,
                           marksAsPills: marksAsPills, selectedSourceKey: selectedSourceKey)
        }
        .font(textFont ?? TranscriberTheme.reading())
        if framed {
            response
                .padding(TranscriberTheme.spacing8)
                .background(TranscriberTheme.backgroundRaised, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
                .overlay(RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                    .stroke(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline).allowsHitTesting(false))
        } else {
            response
        }
    }

    /// The answer as displayed: a line that reads only "Next steps" stands in the stronger voice
    /// of a heading at the text size, as the answers themselves lay it out. Every other line
    /// stands as written.
    static func displayText(_ answer: String) -> String {
        answer.components(separatedBy: "\n").map { line in
            line.trimmingCharacters(in: .whitespaces) == "Next steps" ? "**Next steps**" : line
        }.joined(separator: "\n")
    }

    /// The citation runs as small plates without their underline: a space of the plate fill
    /// on each side of the number, and the number without the brackets its stored text
    /// carries. Text runs take a fill but no corner rounding, so the plate is square like
    /// every marked run in the app. Only the chosen source stands on the selected surface step
    /// in the primary ink. The others take the raised chip fill in the secondary ink.
    static func pillMarks(_ attributed: AttributedString, selectedKey: String? = nil) -> AttributedString {
        var result = AttributedString()
        for run in attributed.runs {
            var piece = AttributedString(attributed[run.range])
            guard run.link != nil else {
                result.append(piece)
                continue
            }
            let key = String(run.link!.path.dropFirst())
            let chosen = key == selectedKey
            let number = Self.markNumber(in: String(piece.characters))
            var padded = AttributedString(" ")
            var drawn = AttributedString(number)
            drawn.link = run.link
            padded.append(drawn)
            padded.append(AttributedString(" "))
            piece = padded
            piece.underlineStyle = nil
            piece.backgroundColor = chosen ? TranscriberTheme.surfaceSelected : TranscriberTheme.surfacePrimary
            piece.foregroundColor = chosen ? TranscriberTheme.textPrimary : TranscriberTheme.textSecondary
            piece.font = TranscriberTheme.metadata()
            result.append(piece)
        }
        return result
    }

    /// The number a citation mark stands for: its stored run text without the brackets
    /// around it. A run without both brackets stands as written.
    static func markNumber(in text: String) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        guard trimmed.hasPrefix("["), trimmed.hasSuffix("]"), trimmed.count > 2 else { return text }
        return String(trimmed.dropFirst().dropLast())
    }
}

// Preserve the app's parser-facing tests while keeping implementation in the reusable package.
typealias MeetingChatMarkdownBlock = TranscriberMarkdownBlock

extension TranscriberMetrics {
    /// The AI Elements tokens every Chat surface draws answers with at this scale: the raised
    /// surface, the hairline edge, the accent text, the notes' reading heading scale and its
    /// inks, the exported Markdown heading and block spacing roles, and the theme's monospaced
    /// face for code, so code follows the zoom as the text beside it does.
    var chatElements: TranscriberChatTheme {
        TranscriberChatTheme(surface: TranscriberTheme.backgroundRaised, border: TranscriberTheme.surfaceBorder,
                        accent: TranscriberTheme.accentText, focus: TranscriberTheme.accentText, muted: TranscriberTheme.textSecondary,
                        textFont: { font(size: $0, weight: $1) },
                        heading: title3(), subheading: headline(),
                        headingFont: { level in
                            let step = MeetingNotesHeadingScale.step(level: level, onPage: false)
                            return font(size: step.size, weight: step.weight)
                        },
                        headingIsSecondary: { MeetingNotesHeadingScale.step(level: $0, onPage: false).secondaryInk },
                        codeFont: { font(size: $0, design: .monospaced) },
                        metric: { rem($0) },
                        headingSpacing: { level in markdownHeadingTop(level: level) },
                        blockSpacing: markdownBlockSpacing,
                        blankHeight: markdownBlankHeight)
    }
}

extension MeetingChatView {
    /// A link to a chat source, in the current scheme or the one earlier builds rendered.
    static func isCitation(_ url: URL) -> Bool {
        url.scheme == "transcriber-citation" || url.scheme == LegacyIdentityTable.citationScheme
    }

    static func attributedAnswer(_ raw: String, citations: [MeetingChatCitation]) -> AttributedString {
        var markdown = MeetingChatClient.displayText(raw)
        for (index, source) in citations.enumerated() { markdown = markdown.replacingOccurrences(of: "[[\(source.sourceKey)]]", with: "[[\(index + 1)]](transcriber-citation:///\(source.sourceKey))") }
        var attributed = (try? AttributedString(markdown: markdown, options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace))) ?? AttributedString(markdown)
        for run in Array(attributed.runs) {
            if let link = run.link, !Self.isCitation(link) || !citations.contains(where: { String(link.path.dropFirst()) == $0.sourceKey }) { attributed[run.range].link = nil }
        }
        for run in Array(attributed.runs) where run.link != nil {
            attributed[run.range].underlineStyle = .single
        }
        for run in Array(attributed.runs) where run.inlinePresentationIntent?.contains(.code) == true {
            attributed[run.range].font = TranscriberTheme.inlineCode()
        }
        return attributed
    }
}
