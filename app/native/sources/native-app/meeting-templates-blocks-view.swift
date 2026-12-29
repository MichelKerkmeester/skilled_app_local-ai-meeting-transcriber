// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Templates Blocks View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The Templates page as blocks: a list of the kinds the app offers, one card per section of the
// stored text, and a live example beside them. The cards edit the stored string through the
// ranges a pure reader gives them, so opening the page or switching to the text never rewrites
// a word. The example is built from the draft alone, invented samples and saved notes. No model
// runs for it.
// MARK: - 1. IMPORTS
import AppKit
import Observation
import SwiftUI
import TranscriberCore

// MARK: - 2. METRICS
/// Local lengths of the block workspace, in unzoomed points read through `rem(_:)`.
enum TemplateBlocksMetrics {
    /// How tall a palette row stands, one regular control.
    static let paletteRowHeight: CGFloat = TranscriberControlSize.regular.height
    static let paletteRowGap: CGFloat = TranscriberStep.space8
    static let hintWidth: CGFloat = 190
    /// How far below its row centre the hint card stands, so its top clears the card text
    /// beside the palette and its arrow still points at the row.
    static let hintCenterOffset: CGFloat = TranscriberStep.space24
    /// The height allowance one body line takes in a card editor. It stands a little over
    /// the font line height, so the caret and the last line stand whole at every zoom.
    static let cardBodyLineHeight: CGFloat = 20
    /// The room above and below the whole note text, so it stands apart from its heading
    /// above and the first card below.
    static let wholeNoteVerticalInset: CGFloat = TranscriberStep.space10
    static let cardInset: CGFloat = TranscriberStep.space10
    /// The room between a card heading and the first line of its body.
    static let cardHeadingBodySpacing: CGFloat = TranscriberStep.space10
    /// The height of a card holding one body line. The drop slot takes the same height, so
    /// the column does not jump while a block is dragged over it.
    static var oneLineCardHeight: CGFloat {
        cardInset * 2 + gripHeight + cardHeadingBodySpacing + cardBodyLineHeight
    }
    /// The width of the grip slot in a card heading. The dots take 9 points of it and the
    /// hit shape reaches 4 points wider on each side, so the heading name stands clear of
    /// the grip.
    static let gripWidth: CGFloat = 16
    /// The height of the grip row in a card heading, at the heading line height, so the
    /// grip and the name share one middle line.
    static let gripHeight: CGFloat = 20
    static let tagChipHeight: CGFloat = TranscriberControlSize.compact.height
    /// How far the plate of a block stands left of the instructions edge, into the column
    /// inset, so its grip hangs in the margin and its icon stands one step in.
    static let plateHang: CGFloat = TranscriberStep.space16
    /// Where the block icons stand from the instructions edge, in unzoomed points.
    static let iconEdge: CGFloat = TranscriberStep.space20
    /// Where headings, instruction words, samples and the head of the note stand from
    /// the instructions edge, in unzoomed points, so every column of text shares one edge.
    static let textEdge: CGFloat = TranscriberStep.space32 + TranscriberStep.space8
    /// The room between the example head and the meeting title under it.
    static let exampleTitleGap: CGFloat = TranscriberStep.space8
    /// The room between the meeting title block and the first example section.
    static let exampleFirstSectionGap: CGFloat = 28
    /// The room between one example section and the next.
    static let exampleSectionGap: CGFloat = TranscriberStep.space20
    static let moveDuration = 0.18
    static let dragSourceOpacity = 0.5
}

// MARK: - 3. MODE AND EXAMPLE CHOICE
/// Which face of the draft the editor column shows. Both faces edit the same draft.
enum TemplateBlocksMode: String, CaseIterable, Hashable, Sendable {
    case blocks
    case text

    var title: String {
        switch self {
        case .blocks: return "Blocks"
        case .text: return "Text"
        }
    }

    var symbol: String {
        switch self {
        case .blocks: return "square.grid.2x2"
        case .text: return "doc.text"
        }
    }
}

/// One saved meeting the example can read. A menu entry carries no notes text. The
/// chosen meeting carries its notes, read for that choice alone.
struct TemplateBlockExampleMeeting: Equatable, Identifiable, Sendable {
    let id: Int64
    let title: String
    let dateLabel: String
    let lengthLabel: String
    let notes: String
}

/// Where the example takes its lines from. An invented meeting is the start, and a meeting of
/// this Mac shows only when the person picks it.
enum TemplateBlockExampleChoice: Equatable, Hashable, Sendable {
    case invented(fixtureID: String)
    case saved(meetingID: Int64)

    static var initial: TemplateBlockExampleChoice {
        .invented(fixtureID: MeetingTemplateSkeleton.defaultFixture.id)
    }
}

// MARK: - 4. WORKSPACE STATE
/// The transient state of the block workspace that the page bar and its keys also reach: the
/// drag in flight and the card the caret chose. Frame maps stay in view
/// state, because they change with layout rather than with the person.
@Observable
final class TemplateBlocksWorkspaceState {
    var dragCardIndex: Int?
    var dragTranslation: CGSize = .zero
    var dragOrigin: CGPoint = .zero
    var dragInsertionIndex: Int?
    var dragCancelled = false
    var chosenBlockIndex: Int?
    /// The block the pointer stands on, whose plate and actions show.
    var hoveredBlockIndex: Int?
    /// Where the insert menu between blocks stands open, by the block it precedes.
    var openInsertIndex: Int?
    /// The insert menu row a picture holds selected, by its action id, or nil for the first.
    var insertMenuSelectedID: String?
    /// True while the example stands in the editor place on a folded page.
    var showsFoldedExample = false

    var isDraggingBlock: Bool { dragCardIndex != nil }

    func reset() {
        dragCardIndex = nil
        dragTranslation = .zero
        dragOrigin = .zero
        dragInsertionIndex = nil
        dragCancelled = false
        chosenBlockIndex = nil
        hoveredBlockIndex = nil
        openInsertIndex = nil
        insertMenuSelectedID = nil
        showsFoldedExample = false
    }

    /// Drops the drag without a change. The gesture that still runs reads the cancelled mark.
    func cancelDrag() {
        dragCancelled = true
        dragInsertionIndex = nil
    }

    func endDrag() {
        dragCardIndex = nil
        dragTranslation = .zero
        dragOrigin = .zero
        dragInsertionIndex = nil
        dragCancelled = false
    }
}

// MARK: - 5. LOGIC
/// The pure rules of the block workspace: where the panels stand at a width, how the example is
/// built from a document and a choice, and where a drag would land. Kept apart from the views
/// so each rule is checked without a window.
enum TemplateBlocksLogic {
    struct Panels: Equatable {
        /// The block list stands beside the editor.
        var showsPalette: Bool
        /// The example stands beside the editor instead of behind its button.
        var showsExampleInline: Bool
    }

    /// The editor and the example stand from the two column breakpoint. Under it the
    /// example folds behind its button. Blocks are added from the menus between them, so
    /// no palette panel stands beside the editor.
    static func panels(width: CGFloat, mode: TemplateBlocksMode,
                       factor: CGFloat = TranscriberTheme.zoom.factor) -> Panels {
        let threePanels = !TranscriberPageGrid.isBelow(TranscriberPageGrid.twoColumnBreakpoint,
                                                       width: width, factor: factor)
        return Panels(showsPalette: false,
                      showsExampleInline: threePanels)
    }

    /// The plain words a block body shows in Blocks, without the breaks it ends with. A line
    /// that holds only a code becomes the guidance words of the kind that code fills, since
    /// codes stand in Text only. An unknown code stays as written, so nothing is hidden that
    /// Text would not explain.
    static func displayText(body: String, heading: String) -> String {
        let shown = TemplateBlockDocument.bodyLines(TemplateBlockDocument.displayBody(body)).map { line in
            guidance(forCodeLine: line, heading: heading) ?? line
        }.joined(separator: "\n")
        return withoutTrailingBreaks(shown)
    }

    /// The guidance words a line holding only a code shows, or nil when the line holds no code.
    private static func guidance(forCodeLine line: String, heading: String) -> String? {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        guard trimmed.hasPrefix("{{"), trimmed.hasSuffix("}}"), !trimmed.contains(" ") else { return nil }
        let token = String(trimmed.dropFirst(2).dropLast(2))
        switch token {
        case "summary": return TemplateBlockDocument.displayBody(TemplateBlockKind.summary.guidanceLine)
        case "action_items": return TemplateBlockDocument.displayBody(TemplateBlockKind.actionItems.guidanceLine)
        case "decisions": return TemplateBlockDocument.displayBody(TemplateBlockKind.decisions.guidanceLine)
        default: return line
        }
    }

    /// The shown words with each untouched guidance line put back as the code it stands for.
    /// A break typed after the words, or words typed and undone, leaves the stored code lines
    /// byte for byte, since the write reads the guidance the code gave it.
    static func restoringCodes(in displayed: String, storedBody: String, heading: String) -> String {
        let storedLines = TemplateBlockDocument.bodyLines(TemplateBlockDocument.displayBody(storedBody))
        var lines = TemplateBlockDocument.bodyLines(displayed)
        for index in lines.indices where storedLines.indices.contains(index) {
            guard lines[index] == guidance(forCodeLine: storedLines[index], heading: heading) else { continue }
            lines[index] = storedLines[index]
        }
        return lines.joined(separator: "\n")
    }

    /// The invented sample lines a block shows in its real form under its words, or nil for
    /// a heading of its own, which has no sample to borrow.
    static func sampleLines(forHeading heading: String) -> [String]? {
        guard let kind = TemplateBlockKind.kind(forHeading: heading) else { return nil }
        return MeetingTemplateSkeleton.inventedLines(for: kind)
    }

    /// The body lines of `displayed` written in one form, with the marker of that form on
    /// every written line and the breaks of the stored body between them.
    static func bodyWithForm(displayed: String, format: TemplateBlockFormat, lineBreak: String) -> String {
        TemplateBlockDocument.bodyLines(displayed).map { line in
            var text = line
            for marker in ["- [ ] ", "- [x] ", "- [X] ", "- "] where text.hasPrefix(marker) {
                text = String(text.dropFirst(marker.count))
                break
            }
            guard !text.trimmingCharacters(in: .whitespaces).isEmpty, let marker = format.marker else { return text }
            return marker + text
        }.joined(separator: lineBreak)
    }

    /// The app-filled chips the lead part of a layout carries, in the order its lines stand.
    static func topChips(in lead: String) -> [MeetingTemplatePlaceholder] {
        var chips: [MeetingTemplatePlaceholder] = []
        for rawLine in TemplateBlockDocument.bodyLines(lead) {
            let line = rawLine.trimmingCharacters(in: .whitespaces)
            for placeholder in chipCodes(in: line) where !chips.contains(placeholder) {
                chips.append(placeholder)
            }
        }
        return chips
    }

    /// The codes a lead line stands for as chips, in the order written, or none when the line
    /// holds words of its own. A line of several codes and the marks between them is all chips.
    private static func chipCodes(in line: String) -> [MeetingTemplatePlaceholder] {
        let found = MeetingTemplatePlaceholder.appFilled
            .compactMap { code in line.range(of: code.token).map { (code, $0.lowerBound) } }
            .sorted { $0.1 < $1.1 }
            .map(\.0)
        guard let first = found.first else { return [] }
        let rest = found.reduce(line) { $0.replacingOccurrences(of: $1.token, with: "") }
            .trimmingCharacters(in: CharacterSet(charactersIn: found.count > 1 ? "#: ·|,/-–" : "#: "))
        let named = found.count == 1 && (rest.lowercased() == first.rawValue || rest == "Attendees")
        return rest.isEmpty || named ? found : []
    }

    /// The lead lines that are not chip lines, with each code read as its place in the note.
    static func topLiteralLines(in lead: String) -> [String] {
        TemplateBlockDocument.bodyLines(lead).compactMap { rawLine in
            let line = rawLine.trimmingCharacters(in: .whitespaces)
            if line.isEmpty || !chipCodes(in: line).isEmpty { return nil }
            var text = line
            for placeholder in MeetingTemplatePlaceholder.appFilled {
                text = text.replacingOccurrences(of: placeholder.token, with: placeholder.rawValue)
            }
            return text
        }
    }

    static func blockCountText(_ count: Int) -> String {
        count == 1 ? "1 block" : "\(count) blocks"
    }

    /// The name a form shows: the three forms a block body can take.
    static func formTitle(_ format: TemplateBlockFormat) -> String {
        switch format {
        case .tasks: return "Checklist"
        case .bullets: return "Bullets"
        case .plain: return "Text"
        }
    }

    /// Whether the draft's blocks come from its layout, which needs a layout worth the name.
    static func hasLayout(skeleton: String) -> Bool {
        MeetingTemplatesPageLogic.normalizedSkeletonText(skeleton) != nil
    }

    /// Why Blocks is unavailable for this stored text, or nil when it can be read as blocks. A
    /// text the document editor cannot hold unchanged is edited as text only.
    static func unavailableReason(source: String) -> String? {
        TemplateLayoutText.canEditAsDocument(source)
            ? nil
            : "Blocks are not available for this text. Edit it as text."
    }

    /// Where Return on a focused block adds it: after the chosen card, or at the end.
    static func returnInsertIndex(chosen: Int?, count: Int) -> Int {
        guard let chosen, chosen >= 0 else { return count }
        return min(chosen + 1, count)
    }

    /// The insertion place a pointer height lands on, given the frames of the cards.
    static func insertionIndex(pointerY: CGFloat, cardFrames: [Int: CGRect], count: Int) -> Int {
        for index in 0..<count {
            guard let frame = cardFrames[index] else { continue }
            if pointerY < frame.midY { return index }
        }
        return count
    }

    static func movedAnnouncement(title: String, position: Int, count: Int) -> String {
        "\(title) moved to place \(position) of \(count)."
    }

    static func announce(_ message: String) {
        AccessibilityNotification.Announcement(message).post()
    }

    /// The one icon table a block and its insert menu row share, so a kind never wears one
    /// glyph on its block and another in the menu.
    static func icon(for kind: TemplateBlockKind) -> TranscriberPhosphorName {
        switch kind {
        case .summary: return .textAlignLeft
        case .actionItems: return .listChecks
        case .decisions: return .checkSquare
        case .questions: return .chatCircleDots
        case .quotes: return .quotes
        case .numbers: return .chartBar
        case .perPerson: return .users
        case .timeline: return .clock
        }
    }

    /// The stored symbol name that draws the same glyph in a menu row as the block wears.
    static func symbol(for kind: TemplateBlockKind) -> String {
        switch kind {
        case .summary: return "text.alignleft"
        case .actionItems: return "checklist"
        case .decisions: return "checkmark.square"
        case .questions: return "bubble.left"
        case .quotes: return "quote.bubble"
        case .numbers: return "chart.bar"
        case .perPerson: return "person.2"
        case .timeline: return "clock"
        }
    }

    /// The words that stand outside the sections of a stored text, before its first heading.
    /// Blocks shows only these as the instructions for the whole note, and the blocks show
    /// the rest, so no section stands twice and the stored text keeps every byte in Text.
    static func instructionsLead(in text: String) -> String {
        TemplateBlockDocument(source: text).leadText
    }

    /// The stored text with its lead part replaced by the shown words, keeping the breaks
    /// the lead stands with and every byte after it.
    static func replacingInstructionsLead(in text: String, with shown: String) -> String {
        let document = TemplateBlockDocument(source: text)
        let core = withoutTrailingBreaks(shown)
        var written = core + trailingBreakRun(of: document.leadText)
        // A lead typed where none stood ends with a break, so the first heading
        // after it still stands on its own line.
        if !core.isEmpty, written == core, document.leadRange.upperBound < text.endIndex {
            written += document.lineBreak
        }
        return document.source.replacingCharacters(in: document.leadRange, with: written)
    }

    /// The length the closing sentence of a shown body reads, or nil when its closing
    /// words are none of the sentences a length writes.
    static func length(ofDisplayedBody body: String) -> TemplateBlockLength? {
        TemplateBlockLength.recognized(in: body)
    }

    /// The shown body with its closing sentence rewritten for a length. A body whose
    /// closing words differ comes back untouched, so the menu never rewrites them.
    static func bodyWithLength(displayed: String, length: TemplateBlockLength) -> String {
        length.applying(to: displayed)
    }

    /// The faint line a heading of its own shows, since no sample of its kind stands for it.
    static let genericSampleLine = "A point from the meeting, in its own words."

    // MARK: Example sections

    enum ExampleLine: Equatable, Sendable {
        case text(String)
        case bullet(String)
        case task(title: String, due: String?, owner: String?, isChecked: Bool)
        case note(String)
    }

    struct ExampleSection: Equatable, Identifiable, Sendable {
        let id: String
        let heading: String
        let lines: [ExampleLine]
        /// The block this section reads.
        let blockIndex: Int?
    }

    /// One written line of a note or a sample in the example. A task line keeps its
    /// due date and owner from the marks after it, when they stand there to be kept.
    static func exampleLine(_ raw: String) -> ExampleLine? {
        let line = raw.trimmingCharacters(in: .whitespaces)
        guard !line.isEmpty else { return nil }
        if line.hasPrefix("- [ ] ") || line.hasPrefix("- [x] ") || line.hasPrefix("- [X] ") {
            let checked = !line.hasPrefix("- [ ] ")
            let rest = String(line.dropFirst(6))
            let parts = rest.components(separatedBy: " · ").map {
                $0.trimmingCharacters(in: .whitespaces)
            }
            if parts.count >= 3 {
                return .task(title: parts[0], due: parts[1],
                             owner: parts.dropFirst(2).joined(separator: " · "),
                             isChecked: checked)
            }
            if parts.count == 2 {
                if looksLikeDueDate(parts[1]) {
                    return .task(title: parts[0], due: parts[1], owner: nil, isChecked: checked)
                }
                return .task(title: parts[0], due: nil, owner: parts[1], isChecked: checked)
            }
            return .task(title: rest, due: nil, owner: nil, isChecked: checked)
        }
        if line.hasPrefix("- ") { return .bullet(String(line.dropFirst(2))) }
        if line.hasPrefix("* ") { return .bullet(String(line.dropFirst(2))) }
        return .text(line)
    }

    private static func looksLikeDueDate(_ text: String) -> Bool {
        let digits = text.filter { !$0.isWhitespace }
        return digits.count >= 6 && digits.allSatisfy { $0.isNumber || $0 == "." || $0 == "-" || $0 == "/" }
    }

    private static func exampleLines(_ rawLines: [String]) -> [ExampleLine] {
        rawLines.compactMap(exampleLine)
    }

    /// The heading a kind line set belongs to, beside the two headings that ask for tasks.
    private static func inventedLines(forHeading heading: String) -> [String]? {
        if let kind = TemplateBlockKind.kind(forHeading: heading) {
            return MeetingTemplateSkeleton.inventedLines(for: kind)
        }
        let folded = heading.trimmingCharacters(in: .whitespaces).lowercased()
        if folded == "next steps" || folded == "action items" || folded == "actions" {
            return MeetingTemplateSkeleton.inventedTaskLines
        }
        return nil
    }

    /// The sections of the example for the blocks of `source`, level with their cards. A saved
    /// meeting contributes the lines under a heading of the same name. An invented meeting
    /// contributes its sample lines for the kinds, the filled layout lines for its own headings,
    /// and the model line where neither stands.
    static func exampleSections(
        source: String,
        choice: TemplateBlockExampleChoice,
        savedNotes: String?
    ) -> [ExampleSection] {
        let document = TemplateBlockDocument(source: source)
        var sections: [ExampleSection] = []
        func addSection(heading: String, lines: [ExampleLine], blockIndex: Int? = nil) {
            sections.append(ExampleSection(id: "\(sections.count)-\(heading)",
                                           heading: heading, lines: lines,
                                           blockIndex: blockIndex))
        }
        let savedSections: [String: [ExampleLine]]
        if case .saved = choice, let savedNotes {
            let notesDocument = TemplateBlockDocument(source: savedNotes)
            var mapped: [String: [ExampleLine]] = [:]
            for block in notesDocument.blocks {
                let key = block.title.trimmingCharacters(in: .whitespaces).lowercased()
                mapped[key] = exampleLines(TemplateBlockDocument.bodyLines(block.body(in: savedNotes)))
            }
            savedSections = mapped
        } else {
            savedSections = [:]
        }
        let fixture: MeetingTemplatePreviewFixture
        switch choice {
        case .invented(let fixtureID):
            fixture = MeetingTemplatesPageLogic.fixture(id: fixtureID)
        case .saved:
            fixture = MeetingTemplateSkeleton.defaultFixture
        }
        for (index, block) in document.blocks.enumerated() {
            let body = block.body(in: source)
            let lines: [ExampleLine]
            switch choice {
            case .saved:
                let key = block.title.trimmingCharacters(in: .whitespaces).lowercased()
                if let saved = savedSections[key], !saved.isEmpty {
                    lines = saved
                } else {
                    lines = [.note("Not in this meeting.")]
                }
            case .invented:
                if let invented = inventedLines(forHeading: block.title) {
                    lines = exampleLines(invented)
                } else {
                    // A filled placeholder can hold several tasks, so its lines stand
                    // apart again before each one reads as a row of its own.
                    let filled = TemplateBlockDocument.bodyLines(body)
                        .filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
                        .map { MeetingTemplateSkeleton.preview(skeleton: $0, fixture: fixture) }
                        .flatMap { TemplateBlockDocument.bodyLines($0) }
                    let filledLines = exampleLines(filled)
                    lines = filledLines.isEmpty
                        ? [.note(MeetingTemplateSkeleton.modelWritesLine)]
                        : filledLines
                }
            }
            addSection(heading: block.title, lines: lines, blockIndex: index)
        }
        return sections
    }

    /// The head of the example for a saved meeting: its date as the meetings list reads and its
    /// length as minutes and hours.
    static func savedDateLabel(startTime: String) -> String {
        let formats = ["yyyy-MM-dd'T'HH:mm:ssXXXXX", "yyyy-MM-dd HH:mm:ss", "yyyy-MM-dd'T'HH:mm:ss.SSSXXXXX",
                       "yyyy-MM-dd"]
        for format in formats {
            let parser = DateFormatter()
            parser.locale = Locale(identifier: "en_GB")
            parser.dateFormat = format
            if let date = parser.date(from: startTime) {
                let printer = DateFormatter()
                printer.locale = Locale(identifier: "en_GB")
                printer.dateFormat = "dd.M.yyyy 'at' HH:mm"
                return printer.string(from: date)
            }
        }
        return startTime
    }

    static func lengthLabel(seconds: Double) -> String {
        let minutes = Int((seconds / 60).rounded())
        if minutes >= 60 {
            let hours = minutes / 60
            let rest = minutes % 60
            return rest == 0 ? "\(hours) h" : "\(hours) h \(rest) min"
        }
        return "\(max(minutes, 0)) min"
    }

    /// The initials a task owner chip wears, from the first letters of its first two words.
    /// A short mark such as JV or SO already reads as initials and stands whole.
    static func ownerInitials(_ owner: String) -> String {
        let words = owner.components(separatedBy: .whitespaces).filter { !$0.isEmpty }
        if words.count == 1, let word = words.first, word.count <= 2 {
            return word.uppercased()
        }
        let letters = words.prefix(2).compactMap { $0.first }
        return letters.isEmpty ? owner : String(letters).uppercased()
    }

    /// The name the shared person chip reads its initials from. A short mark such as JV is
    /// two initials already, so its letters stand as two words for the chip to take.
    static func avatarName(_ owner: String) -> String {
        let mark = owner.trimmingCharacters(in: .whitespaces)
        guard mark.count == 2, mark.allSatisfy({ $0.isLetter }) else { return owner }
        return mark.map { String($0) }.joined(separator: " ")
    }

    /// How many lines `text` takes in an editor `width` points wide. The caller passes the
    /// shown text, which carries no trailing breaks, so every line it holds stands in the
    /// text view, a line of spaces at its end included. A blank line in the middle counts
    /// as a line. Before any width is measured a line takes 44 characters, so the first
    /// layout errs tall, never cut.
    static func wrappedLineCount(text: String, width: CGFloat, fontSize: CGFloat = 13,
                                 factor: CGFloat = TranscriberTheme.zoom.factor) -> Int {
        var lines = text.components(separatedBy: "\n").map {
            $0.hasSuffix("\r") ? String($0.dropLast()) : $0
        }
        while lines.last == "" {
            lines.removeLast()
        }
        guard !lines.isEmpty else { return 1 }
        guard width > 0 else {
            return lines.map { 1 + max($0.count - 1, 0) / 44 }.reduce(0, +)
        }
        let font = TranscriberTheme.nativeFont(size: fontSize, scale: factor)
        var rows = 0
        for line in lines {
            if line.isEmpty {
                rows += 1
                continue
            }
            let lineWidth = NSAttributedString(string: line, attributes: [.font: font]).size().width
            rows += max(1, Int(ceil(lineWidth / width)))
        }
        return rows
    }

    /// The height of a card body editor holding `text` in `width` points: one line
    /// allowance per wrapped line, so the caret and a wrapped last line always stand
    /// whole at every zoom. Card bodies read at the callout size, the whole note at the
    /// body size, so the count takes the size it measures for. Breaks a person types at
    /// the end stand in the editor while the keyboard is in it, so the caller adds the
    /// count the editor reports for them.
    static func editorBodyHeight(text: String, width: CGFloat, fontSize: CGFloat = 13,
                                 factor: CGFloat = TranscriberTheme.zoom.factor,
                                 trailingBreaks: Int = 0) -> CGFloat {
        let rows = wrappedLineCount(text: text, width: width, fontSize: fontSize, factor: factor)
            + max(0, trailingBreaks)
        return CGFloat(rows) * TemplateBlocksMetrics.cardBodyLineHeight * factor
    }

    /// The text as a read only card shows it, without the blank lines a stored block ends
    /// with. The stored string keeps them, and the shown text drops the empty room at its
    /// foot, so no blank lines stand under the last words.
    static func withoutTrailingBlankLines(_ text: String) -> String {
        var trimmed = text
        while let last = trimmed.last, last == "\n" || last == "\r" || last == " " || last == "\t" {
            trimmed.removeLast()
        }
        return trimmed
    }

    /// The text as an editable card shows it: the line breaks a stored block ends with are
    /// left off, since the next card or heading owns them and the text view would lay them
    /// out as blank lines under the last words. Spaces on a last line stay, because the
    /// text view lays that line out and the caret can stand on it.
    static func withoutTrailingBreaks(_ text: String) -> String {
        var scalars = Array(text.unicodeScalars)
        while let last = scalars.last, last == "\n" || last == "\r" {
            scalars.removeLast()
        }
        return String(String.UnicodeScalarView(scalars))
    }

    /// The run of line breaks `text` ends with, kept whole so a write can put back the
    /// breaks the shown text left off.
    static func trailingBreakRun(of text: String) -> String {
        var run: [Unicode.Scalar] = []
        for scalar in text.unicodeScalars.reversed() {
            guard scalar == "\n" || scalar == "\r" else { break }
            run.insert(scalar, at: 0)
        }
        return String(String.UnicodeScalarView(run))
    }

    /// How many line breaks `text` ends with, for text whose breaks stand in one kind
    /// while the stored text keeps its own kind.
    static func trailingBreakCount(in text: String) -> Int {
        var count = 0
        for scalar in text.unicodeScalars.reversed() {
            guard scalar == "\n" else { break }
            count += 1
        }
        return count
    }

    /// How many break sequences `text` ends with. A CRLF pair counts as one break.
    static func trailingBreakSequenceCount(in text: String) -> Int {
        let scalars = Array(text.unicodeScalars)
        var index = scalars.count
        var count = 0
        while index > 0 {
            let scalar = scalars[index - 1]
            if scalar == "\n" {
                count += 1
                index -= 1
                if index > 0, scalars[index - 1] == "\r" {
                    index -= 1
                }
            } else if scalar == "\r" {
                count += 1
                index -= 1
            } else {
                break
            }
        }
        return count
    }
}

// MARK: - 6. KEPT EDITOR
/// An editor column that stays while the other face shows. It takes no room and no events.
private struct TemplateBlocksKept: ViewModifier {
    let isShown: Bool

    func body(content: Content) -> some View {
        content
            .frame(height: isShown ? nil : 0, alignment: .top)
            .opacity(isShown ? 1 : 0)
            .allowsHitTesting(isShown)
            .accessibilityHidden(!isShown)
    }
}

// MARK: - 7. WORKSPACE
/// The three panels of the Templates page in Blocks mode: the block list, the editor column and
/// the example, separated by hairlines. At a folded width the example swaps with the editor.
struct TemplateBlocksWorkspace: View {
    @Binding var source: String
    @Binding var prompt: String
    var hasLayout: Bool
    var isReadOnly: Bool
    var pageWidth: CGFloat
    @Binding var mode: TemplateBlocksMode
    @Binding var exampleChoice: TemplateBlockExampleChoice
    var savedMeetings: [TemplateBlockExampleMeeting]
    var exampleOverride: TemplateBlockExampleMeeting?
    /// The notes of the chosen saved meeting, read for this choice alone. The saved
    /// list carries only the words its menu shows.
    var chosenMeeting: TemplateBlockExampleMeeting? = nil
    /// True in a picture that holds the pointer over the head of the note.
    var pictureTopHovered = false
    var state: TemplateBlocksWorkspaceState
    /// The chosen widths of the block list and the example in unzoomed points, held by the
    /// page. Nil follows the fluid standard, so a missing or broken stored width never
    /// strands a panel.
    var storedBlocksWidth: CGFloat? = nil
    var storedExampleWidth: CGFloat? = nil
    /// The width a pull holds the block list or the example at in unzoomed points, or nil
    /// while that edge stands free. A pull changes this alone, so the panel on the far side
    /// of the edge keeps its width and layout until the release writes the choice.
    var previewBlocksWidth: CGFloat? = nil
    var previewExampleWidth: CGFloat? = nil
    /// The height from the top of a held edge where a picture holds the pointer, in unzoomed
    /// points, or nil while neither edge stands held in a picture.
    var previewHeldY: CGFloat? = nil
    var onPreviewBlocksWidth: (CGFloat?) -> Void = { _ in }
    var onPreviewExampleWidth: (CGFloat?) -> Void = { _ in }
    /// Runs on a release or an arrow step with the chosen width in unzoomed points.
    var onCommitBlocksWidth: (CGFloat) -> Void = { _ in }
    var onCommitExampleWidth: (CGFloat) -> Void = { _ in }
    /// Runs on a double click or the Reset width action, where the host forgets the width.
    var onResetBlocksWidth: () -> Void = {}
    var onResetExampleWidth: () -> Void = {}
    var onRemoveBlock: (String, Int, Bool) -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var cardFrames: [Int: CGRect] = [:]
    @State private var editorFrame: CGRect = .zero
    @State private var workspaceOrigin: CGPoint = .zero
    /// The height of the scrolling area, so the example surface fills the window height
    /// even when the cards end above it.
    @State private var viewportHeight: CGFloat = 0

    private var panels: TemplateBlocksLogic.Panels {
        TemplateBlocksLogic.panels(width: pageWidth, mode: mode)
    }

    private var showsFoldedExample: Bool {
        !panels.showsExampleInline && state.showsFoldedExample
    }

    /// The zoom factor the drawn widths stand at. The page width the workspace is offered
    /// already stands in drawn points, so every stored width converts through this factor.
    private var factor: CGFloat { TranscriberTheme.zoom.factor }

    /// The three panel widths the page stands at now, pulled or at rest.
    private var fit: TemplatePanelLayout.Widths {
        TemplatePanelLayout.fit(pageWidth: pageWidth,
                                storedBlocks: previewBlocksWidth ?? storedBlocksWidth,
                                storedExample: previewExampleWidth ?? storedExampleWidth,
                                showsPalette: panels.showsPalette,
                                showsExampleInline: panels.showsExampleInline,
                                factor: factor)
    }

    private func drawn(_ unzoomed: CGFloat) -> CGFloat {
        TemplatePanelLayout.drawnWidth(unzoomed, factor: factor)
    }

    /// The edge between the editor and the example. A pull moves the example and the editor
    /// and stops where the editor keeps its least width.
    private func exampleDivider(_ fit: TemplatePanelLayout.Widths) -> some View {
        let page = pageWidth / factor
        return TranscriberPanelWidthDivider(
            value: drawn(fit.example),
            minimum: drawn(TemplatePanelLayout.exampleLeast),
            maximum: drawn(TemplatePanelLayout.exampleMaximum(pageWidth: pageWidth, blocks: fit.blocks, factor: factor)),
            standard: drawn(TemplatePanelLayout.standardExample(pageUnzoomed: page)),
            side: .trailing,
            label: "Example panel width",
            previewValue: previewExampleWidth == nil ? nil : drawn(fit.example),
            heldLabel: { shown in
                TemplatePanelLayout.exampleReadout(editor: page - fit.blocks - shown / factor,
                                                   example: shown / factor)
            },
            previewHeldY: previewHeldY.map { rem($0) },
            onPreview: { onPreviewExampleWidth($0.map { $0 / factor }) },
            onCommit: { onCommitExampleWidth($0 / factor) },
            onReset: onResetExampleWidth)
            .frame(maxHeight: .infinity)
    }

    var body: some View {
        let content = HStack(alignment: .top, spacing: 0) {
            ScrollView {
                HStack(alignment: .top, spacing: 0) {
                    if showsFoldedExample {
                        examplePanel
                            .frame(maxWidth: .infinity, alignment: .leading)
                    } else {
                        TemplateBlockCardsColumn(
                            source: $source,
                            prompt: $prompt,
                            hasLayout: hasLayout,
                            isReadOnly: isReadOnly,
                            state: state,
                            cardFrames: $cardFrames,
                            editorFrame: $editorFrame,
                            onRemoveBlock: onRemoveBlock,
                            onInsertAfterChosen: insertTextAfterChosen,
                            onInsertAt: insertText(at:text:),
                            onDragChanged: updateCardDrag,
                            onDragEnded: endCardDrag,
                            pictureTopHovered: pictureTopHovered
                        )
                        .frame(maxWidth: panels.showsExampleInline
                               ? rem(TranscriberPageGrid.readingColumn) : .infinity,
                               alignment: .leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        if panels.showsExampleInline {
                            examplePanel
                                .equatable()
                                .frame(width: drawn(fit.example),
                                       alignment: .leading)
                        }
                    }
                }
                .frame(maxWidth: .infinity, minHeight: viewportHeight, alignment: .topLeading)
                .background(alignment: .topTrailing) {
                    if panels.showsExampleInline, !showsFoldedExample {
                        // The example panel stands on the raised surface, one step lighter
                        // than the editor, for the full height of the scrolling content.
                        Rectangle()
                            .fill(TranscriberTheme.backgroundRaised)
                            .frame(width: drawn(fit.example))
                    }
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { viewportHeight = $0 }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { workspaceOrigin = $0.origin }
        // The example edge stands on the boundary of the editor and the example, over the
        // scrolling pair, so its plate stays beside the pointer at the middle of the window
        // and its grip zone takes no width from the fit.
        .overlay(alignment: .topLeading) {
            if panels.showsExampleInline, !showsFoldedExample, pageWidth > 0 {
                ZStack(alignment: .topLeading) {
                    // The boundary rule stands inside the width the fit names, at the trailing edge
                    // of the editor, under the edge that stands on the same boundary.
                    Rectangle()
                        .fill(TranscriberTheme.listHairline)
                        .frame(width: TranscriberTheme.hairline)
                        .frame(maxHeight: .infinity)
                        .offset(x: pageWidth - drawn(fit.example) - TranscriberTheme.hairline)
                        .allowsHitTesting(false)
                    exampleDivider(fit)
                        .offset(x: pageWidth - drawn(fit.example)
                                - rem(TranscriberPaneDividerMetrics.verticalEdgeWidth) / 2)
                }
            }
        }

        ZStack(alignment: .topLeading) {
            content
            if state.isDraggingBlock {
                dragGhost
                    .position(x: state.dragOrigin.x + state.dragTranslation.width - workspaceOrigin.x,
                              y: state.dragOrigin.y + state.dragTranslation.height - workspaceOrigin.y)
                    .zIndex(TranscriberLayer.raised.zIndex)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private var document: TemplateBlockDocument {
        TemplateBlockDocument(source: source)
    }

    private var examplePanel: TemplateBlockExamplePanel {
        TemplateBlockExamplePanel(
            source: source,
            choice: exampleChoice,
            savedMeetings: savedMeetings,
            overrideMeeting: exampleOverride,
            chosenMeeting: chosenMeeting,
            chosenBlockIndex: state.chosenBlockIndex,
            onChoice: { exampleChoice = $0 }
        )
    }

    @ViewBuilder
    private var dragGhost: some View {
        let kindTitle = state.dragCardIndex
            .flatMap { document.blocks.indices.contains($0) ? document.blocks[$0].title : nil } ?? ""
        let kind = state.dragCardIndex.flatMap {
            document.blocks.indices.contains($0)
                ? TemplateBlockKind.kind(forHeading: document.blocks[$0].title) : nil
        }
        HStack(spacing: TranscriberTheme.spacing8) {
            TranscriberGripDots()
                .foregroundStyle(TranscriberTheme.textPrimary)
            if let kind {
                TranscriberIcon(TemplateBlocksLogic.icon(for: kind), size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textTertiary)
            }
            Text(kindTitle)
                .font(TranscriberTheme.calloutMedium())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .transcriberCut(kindTitle)
            TranscriberIcon(.handPalm, size: TranscriberTheme.glyphMedium)
                .foregroundStyle(TranscriberTheme.textPrimary)
        }
        .padding(.horizontal, TranscriberTheme.spacing12)
        .frame(height: rem(TranscriberControlSize.regular.height))
        .background(TranscriberTheme.backgroundRaised, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
        .overlay {
            RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline)
        }
        .accessibilityHidden(true)
    }

    // MARK: Insertions

    private func insertTextAfterChosen(_ text: String) {
        let index = TemplateBlocksLogic.returnInsertIndex(chosen: state.chosenBlockIndex, count: document.blocks.count)
        insertText(at: index, text: text)
    }

    /// Inserts one block text before the block at `index`, or at the end, and chooses it.
    private func insertText(at index: Int, text: String) {
        guard !isReadOnly else { return }
        withAnimation(TranscriberMotion.animation(.easeOut(duration: TemplateBlocksMetrics.moveDuration), reduceMotion: reduceMotion)) {
            source = document.insertingBlock(text, at: index)
        }
        state.chosenBlockIndex = index
    }

    // MARK: Drag

    private func updateDrag(translation: CGSize, origin: CGPoint) {
        guard !state.dragCancelled else { return }
        state.dragTranslation = translation
        let pointer = CGPoint(x: origin.x + translation.width, y: origin.y + translation.height)
        guard editorFrame.contains(pointer) else {
            state.dragInsertionIndex = nil
            return
        }
        state.dragInsertionIndex = TemplateBlocksLogic.insertionIndex(
            pointerY: pointer.y, cardFrames: cardFrames, count: document.blocks.count)
    }

    private func updateCardDrag(index: Int, translation: CGSize) {
        guard let frame = cardFrames[index] else { return }
        if state.dragCardIndex != index {
            state.dragCardIndex = index
            state.dragOrigin = CGPoint(x: frame.minX + TranscriberTheme.spacing12 + rem(TemplateBlocksMetrics.gripWidth) / 2, y: frame.midY)
            state.dragCancelled = false
        }
        updateDrag(translation: translation, origin: state.dragOrigin)
    }

    private func endCardDrag(index: Int, translation: CGSize) {
        updateCardDrag(index: index, translation: translation)
        defer { state.endDrag() }
        guard !state.dragCancelled, state.dragCardIndex == index,
              let insertion = state.dragInsertionIndex,
              insertion != index, insertion != index + 1 else { return }
        let target = insertion > index ? insertion - 1 : insertion
        let movedTitle = document.blocks[index].title
        let total = document.blocks.count
        withAnimation(TranscriberMotion.animation(.easeOut(duration: TemplateBlocksMetrics.moveDuration), reduceMotion: reduceMotion)) {
            source = document.movingBlock(at: index, to: target)
        }
        state.chosenBlockIndex = target
        TemplateBlocksLogic.announce(TemplateBlocksLogic.movedAnnouncement(
            title: movedTitle, position: target + 1, count: total))
    }
}

// MARK: - 8. CARDS COLUMN
/// A plain multiline editor whose text starts at its frame edge. The text view takes no
/// container inset and no line fragment padding, so its first line starts where a heading
/// beside it starts, at rest and while a person types. The caller sets the height, at one
/// line allowance per wrapped line.
private struct TemplateBlockTextEditor: NSViewRepresentable {
    @Binding var text: String
    var fontSize: CGFloat
    var isFocused: Bool
    var onFocusChange: (Bool) -> Void
    var onTrailingBreaksChange: (Int) -> Void = { _ in }
    let accessibilityLabel: String

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeNSView(context: Context) -> NSScrollView {
        let scroll = TemplateBlockEditorScrollView()
        scroll.drawsBackground = false
        scroll.borderType = .noBorder
        scroll.hasVerticalScroller = false
        scroll.hasHorizontalScroller = false
        scroll.autohidesScrollers = true
        scroll.automaticallyAdjustsContentInsets = false
        let editor = TemplateBlockTextView()
        editor.delegate = context.coordinator
        editor.isRichText = false
        editor.allowsUndo = true
        editor.drawsBackground = false
        editor.isVerticallyResizable = true
        editor.isHorizontallyResizable = false
        editor.minSize = NSSize(width: 0, height: 0)
        editor.maxSize = NSSize(width: CGFloat.greatestFiniteMagnitude,
                                height: CGFloat.greatestFiniteMagnitude)
        editor.autoresizingMask = [.width]
        editor.textContainer?.widthTracksTextView = true
        editor.textContainerInset = .zero
        editor.textContainer?.lineFragmentPadding = 0
        editor.isAutomaticQuoteSubstitutionEnabled = false
        editor.isAutomaticDashSubstitutionEnabled = false
        editor.isAutomaticTextReplacementEnabled = false
        editor.string = text
        scroll.documentView = editor
        style(editor, coordinator: context.coordinator)
        editor.onFocusChange = { [weak coordinator = context.coordinator] focused in
            DispatchQueue.main.async { coordinator?.parent.onFocusChange(focused) }
        }
        editor.onDidResignFocus = { [weak editor, weak coordinator = context.coordinator] in
            guard let editor else { return }
            coordinator?.removeTrailingBreaks(in: editor)
        }
        context.coordinator.editor = editor
        NotificationCenter.default.addObserver(
            context.coordinator, selector: #selector(Coordinator.storageDidProcessEditing(_:)),
            name: NSTextStorage.didProcessEditingNotification, object: editor.textStorage)
        return scroll
    }

    func updateNSView(_ scroll: NSScrollView, context: Context) {
        guard let editor = scroll.documentView as? TemplateBlockTextView else { return }
        context.coordinator.parent = self
        style(editor, coordinator: context.coordinator)
        show(text, in: editor, coordinator: context.coordinator)
        context.coordinator.reportTrailingBreaks(in: editor)
        (scroll as? TemplateBlockEditorScrollView)?.fitText()
        if isFocused, editor.window?.firstResponder !== editor {
            if let window = editor.window {
                window.makeFirstResponder(editor)
            } else {
                DispatchQueue.main.async { [weak editor, weak coordinator = context.coordinator] in
                    guard let editor, coordinator?.parent.isFocused == true,
                          editor.window?.firstResponder !== editor else { return }
                    editor.window?.makeFirstResponder(editor)
                }
            }
        }
    }

    func sizeThatFits(_ proposal: ProposedViewSize, nsView: NSScrollView, context: Context) -> CGSize? {
        CGSize(width: proposal.width ?? 0, height: proposal.height ?? 0)
    }

    private func style(_ editor: NSTextView, coordinator: Coordinator) {
        editor.setAccessibilityLabel(accessibilityLabel)
        let font = TranscriberTheme.nativeFont(size: fontSize)
        let ink = NSColor(TranscriberTheme.textPrimary)
        editor.font = font
        editor.textColor = ink
        editor.insertionPointColor = ink
        // The room between two lines fills the line up to the allowance the card height counts.
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineSpacing = max(0, rem(TemplateBlocksMetrics.cardBodyLineHeight)
            - NSLayoutManager().defaultLineHeight(for: font))
        editor.defaultParagraphStyle = paragraph
        editor.typingAttributes = [.font: font, .foregroundColor: ink, .paragraphStyle: paragraph]
        // An input method owns the attributes of the text it is composing, so the stored
        // text takes the new face only once no composition stands in it.
        guard !editor.hasMarkedText(), coordinator.styledFont != font,
              let storage = editor.textStorage, storage.length > 0 else { return }
        coordinator.styledFont = font
        // Attribute writes alone never change the stored text.
        coordinator.isApplying = true
        storage.setAttributes(editor.typingAttributes,
                              range: NSRange(location: 0, length: storage.length))
        coordinator.isApplying = false
    }

    private func show(_ newText: String, in editor: NSTextView, coordinator: Coordinator) {
        guard !editor.hasMarkedText(), editor.string != newText else { return }
        let shownCore = TemplateBlocksLogic.withoutTrailingBreaks(editor.string)
        let newCore = TemplateBlocksLogic.withoutTrailingBreaks(newText)
        if shownCore == newCore {
            // Breaks typed at the end stand in the editor while it holds the keyboard.
            // Leaving the editor takes them out as a step undo can reverse, so this
            // update keeps what was typed and the stored core stays unchanged.
            return
        }
        let selection = editor.selectedRange()
        let length = (editor.string as NSString).length
        coordinator.isApplying = true
        editor.undoManager?.disableUndoRegistration()
        editor.textStorage?.replaceCharacters(in: NSRange(location: 0, length: length), with: newText)
        if let storage = editor.textStorage, storage.length > 0 {
            storage.setAttributes(editor.typingAttributes,
                                  range: NSRange(location: 0, length: storage.length))
        }
        editor.undoManager?.enableUndoRegistration()
        coordinator.isApplying = false
        let newLength = (newText as NSString).length
        let clamped = NSRange(location: min(selection.location, newLength),
                              length: min(selection.length, max(0, newLength - selection.location)))
        editor.setSelectedRange(clamped)
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: TemplateBlockTextEditor
        var isApplying = false
        var styledFont: NSFont?
        var reportedTrailingBreaks = 0
        weak var editor: NSTextView?

        init(_ parent: TemplateBlockTextEditor) {
            self.parent = parent
        }

        deinit {
            NotificationCenter.default.removeObserver(self)
        }

        func textDidChange(_ notification: Notification) {
            guard !isApplying, let editor = notification.object as? NSTextView else { return }
            writeEditorText(in: editor)
        }

        /// Storage edits carry the write as well, since an undo does not always reach
        /// the delegate as a change report.
        @objc func storageDidProcessEditing(_ notification: Notification) {
            guard !isApplying, let editor else { return }
            writeEditorText(in: editor)
        }

        /// Undo can land the editor back on the text the binding last read, so the
        /// write stands on every change and never waits for a difference.
        private func writeEditorText(in editor: NSTextView) {
            parent.text = editor.string
            reportTrailingBreaks(in: editor)
        }

        /// The box grows by the breaks standing at the end of the shown text, so the
        /// caller hears each count the editor reaches.
        func reportTrailingBreaks(in editor: NSTextView) {
            let count = TemplateBlocksLogic.trailingBreakSequenceCount(in: editor.string)
            guard count != reportedTrailingBreaks else { return }
            reportedTrailingBreaks = count
            parent.onTrailingBreaksChange(count)
        }

        /// Breaks with no word after them leave the view with the keyboard. The removal
        /// registers as its own undo step and writes nothing back, so the stored text
        /// keeps the breaks it stands with.
        func removeTrailingBreaks(in editor: NSTextView) {
            guard !editor.hasMarkedText(), let storage = editor.textStorage else { return }
            let run = TemplateBlocksLogic.trailingBreakRun(of: editor.string)
            let length = (editor.string as NSString).length
            let runLength = (run as NSString).length
            guard runLength > 0, runLength <= length else { return }
            let range = NSRange(location: length - runLength, length: runLength)
            editor.breakUndoCoalescing()
            isApplying = true
            if editor.shouldChangeText(in: range, replacementString: "") {
                storage.replaceCharacters(in: range, with: "")
                editor.didChangeText()
            }
            isApplying = false
            editor.breakUndoCoalescing()
            reportedTrailingBreaks = 0
            let report = parent.onTrailingBreaksChange
            DispatchQueue.main.async { report(0) }
        }
    }
}

/// The scroll view of a card or whole note editor. The page around the card scrolls, so a
/// wheel turn over the card goes on to the page.
private final class TemplateBlockEditorScrollView: NSScrollView {
    override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        fitText()
    }

    /// A text view keeps a former, larger height, which would leave it something to scroll.
    /// The box the caller sets holds the whole shown text, so the text view is held to it.
    func fitText() {
        guard let text = documentView as? NSTextView else { return }
        let height = max(text.minSize.height, contentSize.height)
        if text.frame.height > height + 0.5 {
            text.setFrameSize(NSSize(width: text.frame.width, height: height))
        }
    }

    override func scrollWheel(with event: NSEvent) {
        nextResponder?.scrollWheel(with: event)
    }
}

/// The text view of a card or whole note editor, reporting when it takes and leaves the
/// keyboard so the page can mark the card it stands in.
private final class TemplateBlockTextView: NSTextView {
    var onFocusChange: ((Bool) -> Void)?
    var onDidResignFocus: (() -> Void)?

    override func becomeFirstResponder() -> Bool {
        let tookFocus = super.becomeFirstResponder()
        if tookFocus { onFocusChange?(true) }
        return tookFocus
    }

    override func resignFirstResponder() -> Bool {
        let leftFocus = super.resignFirstResponder()
        if leftFocus {
            onFocusChange?(false)
            onDidResignFocus?()
        }
        return leftFocus
    }
}

/// The editor column: the instructions for the whole note, then one card per block of the stored
/// text. A card edits only its heading words and its body lines. The lead part of a layout that
/// holds words stands as its own first card, which cannot be moved.
struct TemplateBlockCardsColumn: View {
    @Binding var source: String
    @Binding var prompt: String
    var hasLayout: Bool
    var isReadOnly: Bool
    var state: TemplateBlocksWorkspaceState
    @Binding var cardFrames: [Int: CGRect]
    @Binding var editorFrame: CGRect
    var onRemoveBlock: (String, Int, Bool) -> Void
    var onInsertAfterChosen: (String) -> Void
    var onInsertAt: (Int, String) -> Void = { _, _ in }
    var onDragChanged: (Int, CGSize) -> Void
    var onDragEnded: (Int, CGSize) -> Void
    /// True in a picture that holds the pointer over the head of the note.
    var pictureTopHovered = false
    @FocusState private var focusedCard: Int?
    @FocusState private var gripFocus: Int?
    @FocusState private var insertFocus: Int?
    @FocusState private var topControlFocused: Bool
    @FocusState private var wholeNoteFocused: Bool
    @State private var wholeNoteHovered = false
    @State private var hoveredInsertIndex: Int?
    @State private var topEditing = false
    @State private var topFocused = false
    @State private var topHovered = false
    @State private var wholeNoteTrailingBreaks = 0
    @State private var topCardTrailingBreaks = 0
    @State private var cardTrailingBreaks: [Int: Int] = [:]
    /// The width the column took at its last measure, so a card body can count its wrapped
    /// lines before the next layout pass.
    @State private var measuredWidth: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var document: TemplateBlockDocument {
        TemplateBlockDocument(source: source)
    }

    private var showsTopCard: Bool {
        hasLayout && !document.leadText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// Where the detail words of a block stand inside its plate: past the grip slot, the
    /// icon and the room between them, so they share the text edge of the headings.
    private var detailLeading: CGFloat {
        rem(TemplateBlocksMetrics.gripWidth) + TranscriberTheme.spacing8
            + TranscriberTheme.glyphMedium + TranscriberTheme.spacing4
    }

    /// The words that stand outside the sections, in the text Blocks shows as instructions.
    /// A layout decides the blocks, so the instructions are the lead of the prompt. Without
    /// one they are the lead of the stored text itself.
    private var instructionsLeadText: String {
        TemplateBlocksLogic.instructionsLead(in: hasLayout ? prompt : source)
    }

    private var instructionsLeadIsEmpty: Bool {
        instructionsLeadText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// The width a block body wraps in: the column less the room before its text edge,
    /// the room after it to the plate edge, and the padding inside the field while the
    /// block is chosen.
    private var cardBodyWidth: CGFloat {
        let leftToText = TranscriberTheme.spacing20 - rem(TemplateBlocksMetrics.plateHang)
            + TranscriberTheme.spacing12 + detailLeading
        let rightFromText = rem(TemplateBlocksMetrics.plateHang) + TranscriberTheme.spacing20
            + TranscriberTheme.spacing12
        return measuredWidth - leftToText - rightFromText - TranscriberTheme.spacing8 * 2
    }

    /// The width the whole note text wraps in. The text stands under its heading with no
    /// side inset of its own.
    private var wholeNoteWidth: CGFloat {
        measuredWidth - TranscriberTheme.spacing20 * 2
    }

    /// The width the top of the note wraps in, at the text edge inside the column padding.
    private var topCardBodyWidth: CGFloat {
        measuredWidth - TranscriberTheme.spacing20 * 2 - rem(TemplateBlocksMetrics.textEdge)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // In Blocks the instructions are only the words outside the sections. The
            // sections stand as blocks below, and the whole stored text stands in Text.
            // A read only template with no such words shows no instructions part at all.
            if !(isReadOnly && instructionsLeadIsEmpty) {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
                    HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing8) {
                        Text("Instructions")
                            .font(TranscriberTheme.calloutSemibold())
                            .foregroundStyle(TranscriberTheme.textPrimary)
                        Spacer(minLength: TranscriberTheme.spacing8)
                        if !TranscriberPageGrid.isBelow(360, width: measuredWidth) {
                            Text("For the whole note")
                                .font(TranscriberTheme.caption())
                                .foregroundStyle(TranscriberTheme.textTertiary)
                                .transcriberCut("For the whole note")
                        }
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("Instructions, for the whole note")

                    if instructionsLeadIsEmpty && !isReadOnly {
                        Text(TemplatesCopy.Page.noInstructions)
                            .font(TranscriberTheme.caption())
                            .foregroundStyle(TranscriberTheme.textRow)
                    }
                    if hasLayout {
                        wholeNoteEditor(text: promptLeadBinding, label: "Instructions", stored: instructionsLeadText)
                    } else {
                        wholeNoteEditor(text: leadBinding, label: "Instructions", stored: document.leadText)
                    }
                }
            }

            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                if showsTopCard {
                    topSection
                }

                ForEach(Array(document.blocks.enumerated()), id: \.offset) { index, block in
                    if state.isDraggingBlock {
                        dropSlot(before: index)
                    } else if index > 0 {
                        insertRow(before: index)
                    }
                    blockView(index: index, block: block)
                }
                if state.isDraggingBlock {
                    dropSlot(before: document.blocks.count)
                }

                if document.blocks.isEmpty,
                   source.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                   prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text("Add a block to start.")
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textRow)
                }
            }
            .padding(.top, TranscriberTheme.spacing20)

            if !isReadOnly {
                addBlockMenu
                    .padding(.leading, rem(TemplateBlocksMetrics.iconEdge))
                    .padding(.top, TranscriberTheme.spacing12)
            }
        }
        .padding(.horizontal, TranscriberTheme.spacing20)
        .padding(.top, TranscriberTheme.spacing16)
        .padding(.bottom, TranscriberTheme.spacing24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame in
            editorFrame = frame
            measuredWidth = frame.width
        }
        .onChange(of: focusedCard) { _, focused in
            if let focused { state.chosenBlockIndex = focused }
        }
    }

    // MARK: Whole note and top card

    private var leadBinding: Binding<String> {
        leadBinding(text: $source)
    }

    /// The lead of the prompt, which a layout stands beside as the instructions.
    private var promptLeadBinding: Binding<String> {
        leadBinding(text: $prompt)
    }

    /// A binding to the lead part of a stored text alone. The shown text leaves the lead
    /// breaks off, and the write puts them back, so the stored lead keeps every break it
    /// stands with and every byte after it keeps its place.
    private func leadBinding(text: Binding<String>) -> Binding<String> {
        Binding(
            get: { TemplateBlocksLogic.withoutTrailingBreaks(TemplateBlocksLogic.instructionsLead(in: text.wrappedValue)) },
            set: { shown in
                text.wrappedValue = TemplateBlocksLogic.replacingInstructionsLead(in: text.wrappedValue, with: shown)
            }
        )
    }

    private func wholeNoteEditor(text: Binding<String>, label: String, stored: String) -> some View {
        Group {
            if isReadOnly {
                // Read only text stands plain under its heading, with no well to show.
                Text(TemplateBlocksLogic.withoutTrailingBlankLines(stored))
                    .font(TranscriberTheme.body())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                    .padding(.vertical, rem(TemplateBlocksMetrics.wholeNoteVerticalInset))
            } else {
                // Plain text at rest, as an editable table cell stands. The pointer shows
                // the hairline edge and the keyboard the raised well, and the vertical
                // inset is the same in every state so the words never move.
                let shape = RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                // The shown text leaves the trailing breaks off, and the write puts them
                // back, so the stored text keeps every break it stands with. Breaks typed
                // at the end leave with the shown text, so they never add to the stored run.
                let shown = Binding<String>(
                    get: { TemplateBlocksLogic.withoutTrailingBreaks(text.wrappedValue) },
                    set: { text.wrappedValue = TemplateBlocksLogic.withoutTrailingBreaks($0)
                        + TemplateBlocksLogic.trailingBreakRun(of: text.wrappedValue) }
                )
                TemplateBlockTextEditor(text: shown, fontSize: TranscriberStep.text13, isFocused: wholeNoteFocused,
                                        onFocusChange: { wholeNoteFocused = $0 },
                                        onTrailingBreaksChange: { wholeNoteTrailingBreaks = $0 },
                                        accessibilityLabel: label)
                    .frame(height: TemplateBlocksLogic.editorBodyHeight(text: TemplateBlocksLogic.withoutTrailingBreaks(stored), width: wholeNoteWidth, fontSize: TranscriberStep.text13, trailingBreaks: wholeNoteTrailingBreaks))
                    .padding(.vertical, rem(TemplateBlocksMetrics.wholeNoteVerticalInset))
                    .background(wholeNoteFocused ? TranscriberTheme.backgroundRaised : Color.clear, in: shape)
                    .overlay {
                        if !wholeNoteFocused, wholeNoteHovered {
                            shape.strokeBorder(TranscriberTheme.listBorder, lineWidth: TranscriberTheme.hairline)
                                .allowsHitTesting(false)
                        }
                    }
                    .transcriberFocusRing(shape, isFocused: wholeNoteFocused,
                                          placement: .inside, showsForPointer: true)
                    .onHover { wholeNoteHovered = $0 }
                    .accessibilityLabel(label)
            }
        }
    }

    /// The head of the note: the filled title, date and people as chips, with any other
    /// lead words under them. At rest no code shows. A tap opens the lead as plain text,
    /// and the keyboard leaving it closes it again.
    private var topSection: some View {
        let lead = document.leadText
        let chips = TemplateBlocksLogic.topChips(in: lead)
        let literals = TemplateBlocksLogic.topLiteralLines(in: lead)
        return VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            if topEditing, !isReadOnly {
                TemplateBlockTextEditor(text: leadBinding, fontSize: 13, isFocused: topFocused,
                                        onFocusChange: { focused in
                                            topFocused = focused
                                            if !focused { topEditing = false }
                                        },
                                        onTrailingBreaksChange: { topCardTrailingBreaks = $0 },
                                        accessibilityLabel: "Top of the note")
                    .frame(height: TemplateBlocksLogic.editorBodyHeight(text: TemplateBlocksLogic.withoutTrailingBreaks(lead), width: topCardBodyWidth, trailingBreaks: topCardTrailingBreaks))
            } else if isReadOnly {
                topRestingContent(chips: chips, literals: literals)
                    .textSelection(.enabled)
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel("Top of the note")
            } else {
                Button(action: openTopEditor) {
                    topRestingContent(chips: chips, literals: literals)
                }
                .transcriberTriggerPress()
                .focusable()
                .focused($topControlFocused)
                .onKeyPress(keys: [.return, .space]) { _ in
                    openTopEditor()
                    return .handled
                }
                .transcriberFocusRing(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall),
                                      isFocused: topControlFocused)
                .transcriberPointer(.text)
                .onHover { topHovered = $0 }
                .accessibilityLabel("Top of the note")
                .accessibilityHint("Opens the top of the note as text")
            }
        }
        .padding(.leading, rem(TemplateBlocksMetrics.textEdge))
        .padding(.top, TranscriberTheme.spacing16)
        .padding(.bottom, TranscriberTheme.spacing4)
        .background(alignment: .top) {
            Rectangle()
                .fill(TranscriberTheme.listHairline)
                .frame(height: TranscriberTheme.hairline)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func topRestingContent(chips: [MeetingTemplatePlaceholder], literals: [String]) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing6) {
            if let title = chips.first(where: { $0 == .title }) {
                topChip(title)
            }
            let rest = chips.filter { $0 != .title }
            if !rest.isEmpty {
                HStack(spacing: TranscriberTheme.spacing6) {
                    ForEach(Array(rest.enumerated()), id: \.offset) { position, chip in
                        if position > 0 {
                            Text("·")
                                .font(TranscriberTheme.caption())
                                .foregroundStyle(TranscriberTheme.textTertiary)
                        }
                        topChip(chip)
                    }
                }
            }
            ForEach(Array(literals.enumerated()), id: \.offset) { _, line in
                Text(line)
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textRow)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    private func openTopEditor() {
        guard !isReadOnly else { return }
        topEditing = true
        topFocused = true
    }

    private func topChip(_ placeholder: MeetingTemplatePlaceholder) -> some View {
        let label: String
        let symbol: TranscriberPhosphorName
        switch placeholder {
        case .title: label = "Title"; symbol = .fileText
        case .date: label = "Date"; symbol = .calendarBlank
        case .attendees: label = "People"; symbol = .users
        default: label = placeholder.rawValue; symbol = .fileText
        }
        let primary = placeholder == .title
        return HStack(spacing: TranscriberTheme.spacing4) {
            TranscriberIcon(symbol, size: TranscriberTheme.glyphSmall)
            Text(label)
        }
        .font(primary ? TranscriberTheme.captionSemibold() : TranscriberTheme.caption())
        .foregroundStyle(primary ? TranscriberTheme.textPrimary : TranscriberTheme.textLabel)
        .padding(.horizontal, TranscriberTheme.spacing6)
        .padding(.vertical, TranscriberTheme.spacing2)
        .background(pictureTopHovered || topHovered ? TranscriberTheme.backgroundHover : TranscriberTheme.backgroundRaised,
                    in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
        .accessibilityLabel(label)
    }

    // MARK: Block cards

    private func isChosen(_ index: Int) -> Bool {
        state.chosenBlockIndex == index
    }

    private func blockView(index: Int, block: TemplateBlockDocument.Block) -> some View {
        let body = block.body(in: source)
        let shown = TemplateBlocksLogic.withoutTrailingBreaks(
            TemplateBlocksLogic.displayText(body: body, heading: block.title))
        let format = TemplateBlockDocument.format(ofBody: body)
        let isDragSource = state.dragCardIndex == index
        let chosen = isChosen(index)
        let hovered = state.hoveredBlockIndex == index
        let focused = focusedCard == index || gripFocus == index
        let showsChrome = !isReadOnly && (chosen || hovered || focused)
        let showsPlate = chosen || hovered || focused
        let narrowActions = showsChrome && measuredWidth / TranscriberTheme.zoom.factor < 520
        return VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
                if isReadOnly {
                    Color.clear
                        .frame(width: rem(TemplateBlocksMetrics.gripWidth),
                               height: rem(TemplateBlocksMetrics.gripHeight))
                        .accessibilityHidden(true)
                } else {
                    gripMenu(index: index, title: block.title)
                        .opacity(showsChrome ? 1 : 0)
                }
                HStack(alignment: .center, spacing: TranscriberTheme.spacing4) {
                    TranscriberIcon(blockIcon(heading: block.title), size: TranscriberTheme.glyphMedium)
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .accessibilityHidden(true)
                    if isReadOnly {
                        Text(block.title)
                            .font(TranscriberTheme.paneTitle())
                            .foregroundStyle(TranscriberTheme.textPrimary)
                            .transcriberCut(block.title)
                            .transcriberHelp(block.title)
                    } else {
                        TextField(block.title, text: headingBinding(index: index, block: block))
                            .textFieldStyle(.plain)
                            .font(TranscriberTheme.paneTitle())
                            // The field takes its font's one line height, so its height follows
                            // the zoom with the font at every step.
                            .frame(height: TranscriberFieldStyle.singleLineHeight(
                                for: TranscriberTheme.nativeFont(size: TranscriberStep.text16, weight: .semibold)))
                            .foregroundStyle(TranscriberTheme.textPrimary)
                            .accessibilityLabel("Heading")
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Spacer(minLength: TranscriberTheme.spacing8)
                if showsChrome, measuredWidth / TranscriberTheme.zoom.factor >= 520 {
                    blockActions(index: index, format: format)
                }
            }
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing6) {
                if chosen, !isReadOnly {
                    Text("Instruction")
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                    let shape = RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                    TemplateBlockTextEditor(text: bodyBinding(index: index, storedBody: body),
                                            fontSize: 13, isFocused: focusedCard == index,
                                            onFocusChange: { focused in
                                                if focused { focusedCard = index }
                                            },
                                            onTrailingBreaksChange: { cardTrailingBreaks[index] = $0 },
                                            accessibilityLabel: "\(block.title) text")
                        .frame(height: TemplateBlocksLogic.editorBodyHeight(text: shown, width: cardBodyWidth, trailingBreaks: cardTrailingBreaks[index] ?? 0))
                        .padding(.horizontal, TranscriberTheme.spacing8)
                        .padding(.vertical, TranscriberTheme.spacing6)
                        .background(focusedCard == index ? TranscriberTheme.backgroundDeep : Color.clear, in: shape)
                        .overlay {
                            shape.strokeBorder(focusedCard == index ? TranscriberTheme.borderStrong : TranscriberTheme.surfaceBorder,
                                                 lineWidth: TranscriberTheme.hairline)
                        }
                    HStack(spacing: TranscriberTheme.spacing8) {
                        Text("Form")
                            .font(TranscriberTheme.caption())
                            .foregroundStyle(TranscriberTheme.textTertiary)
                        formMenu(index: index, format: format)
                        if let length = TemplateBlocksLogic.length(ofDisplayedBody: shown) {
                            Text("Length")
                                .font(TranscriberTheme.caption())
                                .foregroundStyle(TranscriberTheme.textTertiary)
                            lengthMenu(index: index, length: length, format: format)
                        }
                        if narrowActions {
                            copyBlockButton(index)
                            removeBlockButton(index)
                        }
                    }
                } else if isReadOnly {
                    Text(TemplateBlocksLogic.withoutTrailingBlankLines(shown))
                        .font(TranscriberTheme.callout())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .topLeading)
                        .textSelection(.enabled)
                } else {
                    Text(TemplateBlocksLogic.withoutTrailingBlankLines(shown))
                        .font(TranscriberTheme.callout())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .topLeading)
                }
                sampleView(heading: block.title)
            }
            .padding(.leading, detailLeading)
            if narrowActions, !chosen {
                HStack(spacing: TranscriberTheme.spacing2) {
                    formMenu(index: index, format: format)
                    copyBlockButton(index)
                    removeBlockButton(index)
                }
                .padding(.leading, detailLeading)
            }
        }
        .padding(.horizontal, TranscriberTheme.spacing12)
        .padding(.vertical, TranscriberTheme.spacing12)
        .background(showsPlate ? (chosen ? TranscriberTheme.surfaceSelected : TranscriberTheme.backgroundHover) : Color.clear,
                    in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
        // The plate and its grip hang left into the column inset, so the icon stands one
        // step in from the instructions edge and every word column shares the text edge.
        .padding(.leading, -rem(TemplateBlocksMetrics.plateHang))
        .frame(maxWidth: .infinity, alignment: .leading)
        .opacity(isDragSource ? TemplateBlocksMetrics.dragSourceOpacity : 1)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(accessibilityText(index: index, block: block, format: format))
        .onHover { hovering in
            state.hoveredBlockIndex = hovering ? index : nil
            if hovering { state.openInsertIndex = nil }
        }
        .simultaneousGesture(TapGesture().onEnded {
            if !isReadOnly { state.chosenBlockIndex = index }
        })
        .transcriberPointer(isReadOnly ? .arrow : .hand)
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame in
            cardFrames[index] = frame
        }
    }

    private func blockIcon(heading: String) -> TranscriberPhosphorName {
        TemplateBlockKind.kind(forHeading: heading).map { TemplateBlocksLogic.icon(for: $0) } ?? .textAlignLeft
    }

    /// The actions a block shows on hover, keyboard focus or while chosen: its form, a copy
    /// of the block and its removal. The grip at the left carries the same moves.
    private func blockActions(index: Int, format: TemplateBlockFormat) -> some View {
        HStack(spacing: TranscriberTheme.spacing2) {
            if !isChosen(index), measuredWidth / TranscriberTheme.zoom.factor >= 600 {
                formMenu(index: index, format: format)
            }
            copyBlockButton(index)
            removeBlockButton(index)
        }
    }

    private func copyBlockButton(_ index: Int) -> some View {
        Button { copyBlock(index) } label: {
            TranscriberIcon(.copy, size: TranscriberTheme.glyphSmall)
                .frame(width: rem(TranscriberControlSize.compact.height),
                       height: rem(TranscriberControlSize.compact.height))
                .contentShape(Rectangle())
        }
        .transcriberIconButton(help: "Copy block", size: .compact)
        .accessibilityLabel("Copy block")
    }

    private func removeBlockButton(_ index: Int) -> some View {
        Button { removeBlock(index) } label: {
            TranscriberIcon(.trash, size: TranscriberTheme.glyphSmall)
                .frame(width: rem(TranscriberControlSize.compact.height),
                       height: rem(TranscriberControlSize.compact.height))
                .contentShape(Rectangle())
        }
        .transcriberIconButton(help: "Remove block", size: .compact)
        .accessibilityLabel("Remove block")
    }

    private func formMenu(index: Int, format: TemplateBlockFormat) -> some View {
        TranscriberMenuTrigger(
            itemID: "template-block-form-\(index)",
            title: "Form",
            sections: [TranscriberActionSection(id: "form", title: "Form", actions: [
                TranscriberAction(id: "form-text", title: "Text", symbol: "doc.text",
                                  isChosen: format == .plain) { setBlockForm(index, .plain) },
                TranscriberAction(id: "form-bullets", title: "Bullets", symbol: "list.bullet",
                                  isChosen: format == .bullets) { setBlockForm(index, .bullets) },
                TranscriberAction(id: "form-checklist", title: "Checklist", symbol: "checklist",
                                  isChosen: format == .tasks) { setBlockForm(index, .tasks) },
            ])],
            kind: .quiet
        ) {
            HStack(spacing: TranscriberTheme.spacing4) {
                Text(TemplateBlocksLogic.formTitle(format))
                TranscriberTriggerCaret(size: TranscriberTheme.glyphSmall)
            }
            .font(TranscriberTheme.caption())
            .foregroundStyle(TranscriberTheme.textRow)
            .padding(.horizontal, TranscriberTheme.spacing6)
            .frame(height: rem(TranscriberControlSize.compact.height))
            .contentShape(Rectangle())
        }
        .accessibilityLabel("Form, \(TemplateBlocksLogic.formTitle(format))")
    }

    private func setBlockForm(_ index: Int, _ format: TemplateBlockFormat) {
        let current = document
        guard current.blocks.indices.contains(index) else { return }
        let body = current.blocks[index].body(in: current.source)
        let displayed = TemplateBlocksLogic.displayText(body: body, heading: current.blocks[index].title)
        let restored = TemplateBlocksLogic.restoringCodes(
            in: TemplateBlocksLogic.withoutTrailingBreaks(displayed), storedBody: body,
            heading: current.blocks[index].title)
        var written = TemplateBlocksLogic.bodyWithForm(
            displayed: restored, format: format,
            lineBreak: TemplateBlockDocument.lineBreak(in: body))
        let trailing = TemplateBlocksLogic.trailingBreakCount(
            in: TemplateBlockDocument.displayBody(body))
        if trailing > 0 {
            written += String(repeating: TemplateBlockDocument.lineBreak(in: body), count: trailing)
        }
        source = current.replacingBody(at: index, with: written)
    }

    /// The length a block shows, read from the closing sentence of its shown words. A
    /// block whose closing words differ shows no length menu at all.
    private func lengthMenu(index: Int, length: TemplateBlockLength, format: TemplateBlockFormat) -> some View {
        // A checklist reads its one line length per task, as the drawing names it.
        let shownTitle = format == .tasks && length == .oneLine ? "One line per task" : length.menuTitle
        return TranscriberMenuTrigger(
            itemID: "template-block-length-\(index)",
            title: "Length",
            sections: [TranscriberActionSection(id: "length", title: "Length", actions:
                TemplateBlockLength.allCases.map { option in
                    TranscriberAction(id: "length-\(option.rawValue)", title: option.menuTitle, symbol: "",
                                      isChosen: option == length) { setBlockLength(index, option) }
                })],
            kind: .quiet
        ) {
            HStack(spacing: TranscriberTheme.spacing4) {
                Text(shownTitle)
                TranscriberTriggerCaret(size: TranscriberTheme.glyphSmall)
            }
            .font(TranscriberTheme.caption())
            .foregroundStyle(TranscriberTheme.textRow)
            .padding(.horizontal, TranscriberTheme.spacing6)
            .frame(height: rem(TranscriberControlSize.compact.height))
            .contentShape(Rectangle())
        }
        .accessibilityLabel("Length, \(shownTitle)")
    }

    /// Rewrites only the closing sentence of the block, in the form its lines already take.
    private func setBlockLength(_ index: Int, _ length: TemplateBlockLength) {
        let current = document
        guard current.blocks.indices.contains(index) else { return }
        let body = current.blocks[index].body(in: current.source)
        let displayed = TemplateBlocksLogic.displayText(body: body, heading: current.blocks[index].title)
        let restored = TemplateBlocksLogic.restoringCodes(
            in: TemplateBlocksLogic.withoutTrailingBreaks(displayed), storedBody: body,
            heading: current.blocks[index].title)
        let lengthed = TemplateBlocksLogic.bodyWithLength(displayed: restored, length: length)
        var written = TemplateBlocksLogic.bodyWithForm(
            displayed: lengthed, format: TemplateBlockDocument.format(ofBody: body),
            lineBreak: TemplateBlockDocument.lineBreak(in: body))
        let trailing = TemplateBlocksLogic.trailingBreakCount(
            in: TemplateBlockDocument.displayBody(body))
        if trailing > 0 {
            written += String(repeating: TemplateBlockDocument.lineBreak(in: body), count: trailing)
        }
        source = current.replacingBody(at: index, with: written)
    }

    private func copyBlock(_ index: Int) {
        let current = document
        guard current.blocks.indices.contains(index) else { return }
        source = current.insertingBlock(current.blocks[index].text(in: current.source), at: index + 1)
        state.chosenBlockIndex = index + 1
    }

    /// The faint sample a block writes, in its real form: a paragraph, bullets or tasks.
    /// A heading of its own has no sample of a kind, so it shows one generic faint line.
    @ViewBuilder
    private func sampleView(heading: String) -> some View {
        let lines = TemplateBlocksLogic.sampleLines(forHeading: heading)
            ?? [TemplateBlocksLogic.genericSampleLine]
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing6) {
            ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                sampleLine(line)
            }
        }
        .padding(.top, TranscriberTheme.spacing6)
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private func sampleLine(_ raw: String) -> some View {
        let line = raw.trimmingCharacters(in: .whitespaces)
        if line.hasPrefix("- [ ] ") || line.hasPrefix("- [x] ") || line.hasPrefix("- [X] ") {
            HStack(alignment: .center, spacing: TranscriberTheme.spacing6) {
                NotesTickFace(isOn: line != "- [ ] " && !line.hasPrefix("- [ ] "))
                    .foregroundStyle(TranscriberTheme.textRow)
                Text(String(line.dropFirst(6)))
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textRow)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } else if line.hasPrefix("- ") || line.hasPrefix("* ") {
            HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing6) {
                Text("•")
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                Text(String(line.dropFirst(2)))
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textRow)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } else {
            Text(line)
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textRow)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func accessibilityText(index: Int, block: TemplateBlockDocument.Block,
                                   format: TemplateBlockFormat) -> String {
        let parts = [block.title, format.label ?? "plain text",
                     "block \(index + 1) of \(document.blocks.count)"]
        return parts.joined(separator: ", ")
    }

    private func headingBinding(index: Int, block: TemplateBlockDocument.Block) -> Binding<String> {
        let current = document
        let title = block.title
        return Binding(
            get: { title },
            set: { source = current.renaming(at: index, to: $0) }
        )
    }

    private func bodyBinding(index: Int, storedBody: String) -> Binding<String> {
        let current = document
        return Binding(
            get: { TemplateBlocksLogic.withoutTrailingBreaks(
                TemplateBlocksLogic.displayText(body: current.blocks[index].body(in: current.source),
                                                heading: current.blocks[index].title)) },
            set: { displayed in
                // The shown text leaves the trailing breaks off, and the write puts them
                // back in the stored break kind, so the stored body keeps every break.
                // Breaks typed at the end leave with the shown text, so they never add
                // to the stored run.
                let core = TemplateBlocksLogic.withoutTrailingBreaks(displayed)
                // A guidance line the person left untouched writes back as its code, so a
                // break typed after it or words typed and undone keep the stored bytes.
                let restored = TemplateBlocksLogic.restoringCodes(
                    in: core, storedBody: storedBody, heading: current.blocks[index].title)
                var written = TemplateBlockDocument.writtenBody(displayed: restored, storedBody: storedBody)
                let trailing = TemplateBlocksLogic.trailingBreakCount(
                    in: TemplateBlockDocument.displayBody(storedBody))
                if trailing > 0 {
                    written += String(repeating: TemplateBlockDocument.lineBreak(in: storedBody),
                                       count: trailing)
                }
                source = current.replacingBody(at: index, with: written)
            }
        )
    }

    // MARK: Grip, move and remove

    private func gripMenu(index: Int, title: String) -> some View {
        let count = document.blocks.count
        let upEnabled = index > 0
        let downEnabled = index < count - 1
        return TranscriberMenuTrigger(
            itemID: "template-block-grip-\(index)",
            title: "Block actions, \(title)",
            sections: [TranscriberActionSection(id: "block", actions: [
                TranscriberAction(id: "move-up", title: "Move up", symbol: "arrow.up",
                                  isEnabled: upEnabled) { moveBlock(index, direction: .up) },
                TranscriberAction(id: "move-down", title: "Move down", symbol: "arrow.down",
                                  isEnabled: downEnabled) { moveBlock(index, direction: .down) },
                TranscriberAction(id: "remove", title: "Remove", symbol: "trash", role: .destructive) {
                    removeBlock(index)
                },
            ])]
        ) {
            TranscriberGripDots()
                .foregroundStyle(TranscriberTheme.textRow)
                .frame(width: rem(TemplateBlocksMetrics.gripWidth),
                       height: rem(TemplateBlocksMetrics.gripHeight))
                .contentShape(Rectangle().inset(by: -TranscriberTheme.spacing4))
                .dragHandCursor(isDragging: .constant(state.dragCardIndex == index), isVisible: true)
        }
        .focusable()
        .focused($gripFocus, equals: index)
        .accessibilityLabel("Block actions, \(title)")
        .accessibilityHint("Move up, move down or remove this block")
        .onKeyPress(.upArrow) {
            guard moveBlock(index, direction: .up) else { return .ignored }
            return .handled
        }
        .onKeyPress(.downArrow) {
            guard moveBlock(index, direction: .down) else { return .ignored }
            return .handled
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 4, coordinateSpace: .global)
                .onChanged { value in onDragChanged(index, value.translation) }
                .onEnded { value in onDragEnded(index, value.translation) })
    }

    @discardableResult
    private func moveBlock(_ index: Int, direction: MeetingTemplatesPageLogic.MoveDirection) -> Bool {
        let current = document
        guard let target = MeetingTemplatesPageLogic.destinationIndex(
            from: index, direction: direction, count: current.blocks.count) else { return false }
        withAnimation(TranscriberMotion.animation(.easeOut(duration: TemplateBlocksMetrics.moveDuration), reduceMotion: reduceMotion)) {
            source = current.movingBlock(at: index, to: target)
        }
        state.chosenBlockIndex = target
        TemplateBlocksLogic.announce(TemplateBlocksLogic.movedAnnouncement(
            title: current.blocks[index].title, position: target + 1, count: current.blocks.count))
        return true
    }

    private func removeBlock(_ index: Int) {
        let current = document
        guard current.blocks.indices.contains(index) else { return }
        let removed = current.blocks[index].text(in: current.source)
        withAnimation(TranscriberMotion.animation(.easeOut(duration: TemplateBlocksMetrics.moveDuration), reduceMotion: reduceMotion)) {
            source = current.removingBlock(at: index)
        }
        let remaining = current.blocks.count - 1
        state.chosenBlockIndex = remaining > 0 ? min(index, remaining - 1) : nil
        onRemoveBlock(removed, index, hasLayout)
    }

    // MARK: Drop slot and add menu

    @ViewBuilder
    private func dropSlot(before index: Int) -> some View {
        if state.isDraggingBlock, state.dragInsertionIndex == index {
            let title = state.dragCardIndex.flatMap {
                document.blocks.indices.contains($0) ? document.blocks[$0].title : nil
            } ?? "block"
            // The drop target ink is accentText, the token of the shared drop line and of
            // the Insights card drop mark, over its resting tint fill.
            HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
                TranscriberIcon(.plus, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.accentText)
                Text("Drop \(title) here")
                    .font(TranscriberTheme.calloutMedium())
                    .foregroundStyle(TranscriberTheme.accentText)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, TranscriberTheme.spacing12)
            .frame(height: rem(TemplateBlocksMetrics.oneLineCardHeight))
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(TranscriberTheme.accentSubtle,
                        in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
            .transcriberDashedDropOutline(radius: TranscriberTheme.cornerMedium)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Drop \(title) here")
        }
    }

    /// The plus between two blocks. It stands on a hairline and opens the same menu of
    /// kinds as Add a block, with an icon, the name and one line on what the kind writes.
    private func insertRow(before index: Int) -> some View {
        let hovered = hoveredInsertIndex == index || state.openInsertIndex == index
        let focused = insertFocus == index
        let shown = hovered || focused
        return ZStack {
            HStack(spacing: TranscriberTheme.spacing8) {
                Rectangle()
                    .fill(TranscriberTheme.borderStrong)
                    .frame(height: TranscriberTheme.hairline)
                Rectangle()
                    .fill(TranscriberTheme.borderStrong)
                    .frame(height: TranscriberTheme.hairline)
            }
            .opacity(shown ? 1 : 0)
            TranscriberMenuTrigger(
                itemID: "template-block-insert-\(index)",
                title: "Add a block",
                sections: [kindsSection(insertAt: index)],
                selectedID: state.insertMenuSelectedID,
                centersPanel: true
            ) {
                TranscriberIcon(.plus, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textRow)
                    .padding(.horizontal, TranscriberTheme.spacing6)
                    .background(TranscriberTheme.backgroundBase)
                    .contentShape(Rectangle())
                    .opacity(shown ? 1 : 0)
            }
            .allowsHitTesting(shown)
            .focusable()
            .focused($insertFocus, equals: index)
            .onKeyPress(keys: [.return, .space]) { _ in
                let itemID = "template-block-insert-\(index)"
                let registry = TranscriberMenuTriggerRegistry.shared
                if !registry.open(matching: { $0 == itemID }, in: NSApp.keyWindow) {
                    registry.open(matching: { $0 == itemID })
                }
                return .handled
            }
            .transcriberFocusRing(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall), isFocused: focused)
            .accessibilityLabel("Add a block here")
        }
        .frame(height: TranscriberTheme.spacing16)
        .frame(maxWidth: .infinity)
        .onHover { hovering in
            hoveredInsertIndex = hovering ? index : nil
        }
    }

    /// The menu of kinds with icon, name and one line. With an index it inserts before
    /// that block, and without one after the chosen block.
    private func kindsSection(insertAt index: Int?) -> TranscriberActionSection {
        TranscriberActionSection(id: "kinds", actions:
            TemplateBlockKind.allCases.map { kind in
                TranscriberAction(id: "add-\(kind.rawValue)", title: kind.title,
                                  symbol: TemplateBlocksLogic.symbol(for: kind),
                                  subtitle: TemplateBlockDocument.displayBody(kind.guidanceLine)) {
                    insert(kind.blockText(lineBreak: document.lineBreak), at: index)
                }
            } + [TranscriberAction(id: "add-blank", title: "Blank block", symbol: "doc.text",
                                   subtitle: TemplateBlockKind.blankGuidanceLine) {
                insert(TemplateBlockKind.blankBlockText(lineBreak: document.lineBreak), at: index)
            }])
    }

    private func insert(_ text: String, at index: Int?) {
        if let index {
            onInsertAt(index, text)
        } else {
            onInsertAfterChosen(text)
        }
    }

    private var addBlockMenu: some View {
        TranscriberMenuTrigger(
            itemID: "template-block-add",
            title: "Add a block",
            sections: [kindsSection(insertAt: nil)],
            kind: .quiet
        ) {
            HStack(spacing: TranscriberTheme.spacing6) {
                TranscriberIcon(.plus, size: TranscriberTheme.glyphSmall)
                Text("Add a block")
                    .font(TranscriberTheme.callout())
            }
            .foregroundStyle(TranscriberTheme.textPrimary)
            .padding(.horizontal, TranscriberTheme.spacing8)
            .frame(height: rem(TranscriberControlSize.regular.height))
            .contentShape(Rectangle())
        }
        .accessibilityLabel("Add a block")
    }
}

// MARK: - 9. EXAMPLE PANEL
/// The live example beside the editor. It follows every change to the draft, and it is made
/// only from the template text, the invented samples and the notes of the chosen meeting.
struct TemplateBlockExamplePanel: View, Equatable {
    var source: String
    var choice: TemplateBlockExampleChoice
    var savedMeetings: [TemplateBlockExampleMeeting]
    var overrideMeeting: TemplateBlockExampleMeeting?
    /// The notes of the chosen saved meeting, read for this choice alone.
    var chosenMeeting: TemplateBlockExampleMeeting? = nil
    /// The card the caret chose, whose section stands in the example.
    var chosenBlockIndex: Int? = nil
    var onChoice: (TemplateBlockExampleChoice) -> Void

    /// Two examples are the same while the page draws them the same, so a pull of the other
    /// edge leaves this panel standing without a new layout. The choice callback reaches
    /// the same page either way and takes no part in the comparison.
    static func == (lhs: TemplateBlockExamplePanel, rhs: TemplateBlockExamplePanel) -> Bool {
        lhs.source == rhs.source
            && lhs.choice == rhs.choice
            && lhs.savedMeetings == rhs.savedMeetings
            && lhs.overrideMeeting == rhs.overrideMeeting
            && lhs.chosenMeeting == rhs.chosenMeeting
            && lhs.chosenBlockIndex == rhs.chosenBlockIndex
    }

    /// The meeting the panel shows. A saved meeting that went away falls back to an invented one.
    private var effectiveChoice: TemplateBlockExampleChoice {
        if overrideMeeting != nil { return choice }
        if case .saved(let meetingID) = choice,
           chosenMeeting?.id != meetingID,
           !savedMeetings.contains(where: { $0.id == meetingID }) {
            return .initial
        }
        return choice
    }

    private var savedMeeting: TemplateBlockExampleMeeting? {
        if let overrideMeeting { return overrideMeeting }
        if case .saved(let meetingID) = effectiveChoice {
            if let chosenMeeting, chosenMeeting.id == meetingID { return chosenMeeting }
            return savedMeetings.first { $0.id == meetingID }
        }
        return nil
    }

    private var fixture: MeetingTemplatePreviewFixture {
        if case .invented(let fixtureID) = effectiveChoice {
            return MeetingTemplatesPageLogic.fixture(id: fixtureID)
        }
        return MeetingTemplateSkeleton.defaultFixture
    }

    private var meetingTitle: String {
        savedMeeting?.title ?? fixture.title
    }

    private var dateLine: String {
        if let savedMeeting {
            return "\(savedMeeting.dateLabel) · \(savedMeeting.lengthLabel)"
        }
        let date = MeetingTemplatesPageLogic.previewDateLabel(fixture.date) ?? "Date not recorded"
        return "\(date) · \(MeetingTemplateSkeleton.previewLength(for: fixture.id))"
    }

    private var sections: [TemplateBlocksLogic.ExampleSection] {
        TemplateBlocksLogic.exampleSections(
            source: source,
            choice: effectiveChoice,
            savedNotes: savedMeeting?.notes)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
                Text("Example")
                    .font(TranscriberTheme.calloutSemibold())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                Spacer(minLength: TranscriberTheme.spacing8)
                sourceMenu
            }
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                Text(meetingTitle)
                    .font(TranscriberTheme.paneTitle())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberCut(meetingTitle, lines: 2)
                    .transcriberHelp(meetingTitle)
                Text(dateLine)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .transcriberCut(dateLine)
            }
            .padding(.top, rem(TemplateBlocksMetrics.exampleTitleGap))
            if sections.isEmpty {
                Text(MeetingTemplateSkeleton.modelWritesLine)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textRow)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, rem(TemplateBlocksMetrics.exampleFirstSectionGap))
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(sections.enumerated()), id: \.offset) { index, section in
                        sectionView(section)
                            .padding(.top, sectionGap(before: index, in: sections))
                    }
                }
                .padding(.top, rem(TemplateBlocksMetrics.exampleFirstSectionGap))
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, TranscriberTheme.spacing20)
        .padding(.top, TranscriberTheme.spacing16)
        .padding(.bottom, TranscriberTheme.spacing24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Example, \(meetingTitle), \(dateLine)")
    }

    private var sourceMenu: some View {
        TranscriberMenuTrigger(
            itemID: "template-example-source",
            title: "Example meeting",
            sections: sourceSections,
            kind: .secondary
        ) {
            HStack(spacing: TranscriberTheme.spacing6) {
                TranscriberIcon(.waveform, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textTertiary)
                Text(meetingTitle)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberCut(meetingTitle)
                    .transcriberHelp(meetingTitle)
            }
            .padding(.horizontal, TranscriberTheme.spacing8)
            .frame(height: rem(TranscriberControlSize.regular.height))
            .contentShape(Rectangle())
        }
        .accessibilityLabel("Example meeting, \(meetingTitle)")
    }

    private var sourceSections: [TranscriberActionSection] {
        var sections = [TranscriberActionSection(id: "invented", title: "Invented meetings", actions:
            MeetingTemplateSkeleton.fixtures.map { fixture in
                TranscriberAction(id: "example-\(fixture.id)", title: fixture.title, symbol: "",
                                  isChosen: effectiveChoice == .invented(fixtureID: fixture.id)) {
                    onChoice(.invented(fixtureID: fixture.id))
                }
            })]
        if !savedMeetings.isEmpty {
            sections.append(TranscriberActionSection(id: "saved", title: "Recent meetings", actions:
                savedMeetings.map { meeting in
                    TranscriberAction(id: "example-saved-\(meeting.id)", title: meeting.title, symbol: "",
                                      isChosen: effectiveChoice == .saved(meetingID: meeting.id),
                                      subtitle: meeting.dateLabel) {
                        onChoice(.saved(meetingID: meeting.id))
                    }
                }))
        }
        return sections
    }

    /// The room above a section, so a heading keeps more room over it than under it and
    /// the section headings keep the pitch of the cards beside them.
    private func sectionGap(before index: Int, in sections: [TemplateBlocksLogic.ExampleSection]) -> CGFloat {
        guard index > 0 else { return 0 }
        return rem(TemplateBlocksMetrics.exampleSectionGap)
    }

    private func sectionView(_ section: TemplateBlocksLogic.ExampleSection) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(section.heading)
                .font(TranscriberTheme.paneTitle())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .transcriberCut(section.heading)
                .transcriberHelp(section.heading)
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                ForEach(Array(section.lines.enumerated()), id: \.offset) { _, line in
                    lineView(line)
                }
            }
            .padding(.top, TranscriberTheme.spacing6)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func lineView(_ line: TemplateBlocksLogic.ExampleLine) -> some View {
        switch line {
        case .text(let text):
            attributed(text)
                .foregroundStyle(TranscriberTheme.textRow)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        case .bullet(let text):
            HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing8) {
                Text("•")
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                attributed(text)
                    .foregroundStyle(TranscriberTheme.textRow)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        case .task(let title, let due, let owner, let isChecked):
            HStack(alignment: .center, spacing: TranscriberTheme.spacing6) {
                // The tick face of the notes page, so a task wears one face on both surfaces.
                NotesTickFace(isOn: isChecked)
                    .accessibilityHidden(true)
                // The title alone takes the remaining width, so it keeps one line while
                // the date and chip stand at the trailing edge.
                attributed(title)
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if let due {
                    Text(due)
                        .font(TranscriberTheme.caption())
                        .monospacedDigit()
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .transcriberCut(due)
                }
                if let owner, !owner.isEmpty {
                    // The filled person chip the notes task chips wear.
                    TranscriberAvatar(name: TemplateBlocksLogic.avatarName(owner),
                                      size: TranscriberAvatarSize.chip.side,
                                      fontSize: TranscriberAvatarSize.chip.initialsSize)
                        .transcriberHelp(owner)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            // A task row carries the same room above and below as a task row on the notes
            // page, so neighbouring tasks stand a control height apart.
            .padding(.vertical, TranscriberTheme.spacing4)
        case .note(let text):
            Text(text)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textRow)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// One example line as reading text, with the bold the writer marked. The runs are
    /// joined as text, so a marked name keeps its semibold over the line font.
    private func attributed(_ text: String) -> Text {
        var result: Text?
        for (index, part) in text.components(separatedBy: "**").enumerated() {
            let segment = Text(part)
                .font(index % 2 == 1 ? TranscriberTheme.calloutSemibold() : TranscriberTheme.callout())
            result = result.map { $0 + segment } ?? segment
        }
        return result ?? Text(text).font(TranscriberTheme.callout())
    }
}
