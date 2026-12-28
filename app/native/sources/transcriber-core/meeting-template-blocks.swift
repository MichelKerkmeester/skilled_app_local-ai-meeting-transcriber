// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Template Blocks
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// MARK: - 1. IMPORTS
import Foundation

// MARK: - 2. BLOCK KIND
/// One kind the block list offers. The kind names a section the person adds, and its hint says
/// in one sentence what the section writes, so the list needs no other explanation of itself.
package enum TemplateBlockKind: String, CaseIterable, Hashable, Sendable {
    case summary
    case actionItems
    case decisions
    case questions
    case quotes
    case numbers
    case perPerson
    case timeline

    package var title: String {
        switch self {
        case .summary: return "Summary"
        case .actionItems: return "Action items"
        case .decisions: return "Decisions"
        case .questions: return "Questions"
        case .quotes: return "Quotes"
        case .numbers: return "Numbers"
        case .perPerson: return "Per person"
        case .timeline: return "Timeline"
        }
    }

    package var hint: String {
        switch self {
        case .summary: return "A short overview of the meeting."
        case .actionItems: return "Lists each task and who will do it."
        case .decisions: return "Lists what was agreed."
        case .questions: return "Lists questions left open."
        case .quotes: return "Keeps exact wording and names the speaker."
        case .numbers: return "Keeps figures and what they count."
        case .perPerson: return "Sorts points by who said them."
        case .timeline: return "Puts events in the order they came up."
        }
    }

    /// The guidance line an added block starts with, written as the starters write their lines,
    /// so a new section reads as an instruction the model can follow at once.
    package var guidanceLine: String {
        switch self {
        case .summary: return "Write a short overview of the meeting."
        case .actionItems: return "- [ ] Each task, with who will do it."
        case .decisions: return "- What was agreed, and who agreed it."
        case .questions: return "- Questions left open, and who they are for."
        case .quotes: return "- Exact wording, with the speaker named."
        case .numbers: return "- Figures, with what they count."
        case .perPerson: return "- One point for each person, under their name."
        case .timeline: return "- What happened, in the order it came up."
        }
    }

    /// The heading of a plain new block the person gives a title of their own.
    package static let blankTitle = "New section"
    package static let blankGuidanceLine = "Say what belongs here."

    /// The stored text of a new block of this kind, with its heading on its own line.
    package func blockText(lineBreak: String = "\n") -> String {
        "## \(title)\(lineBreak)\(guidanceLine)\(lineBreak)"
    }

    package static func blankBlockText(lineBreak: String = "\n") -> String {
        "## \(blankTitle)\(lineBreak)\(blankGuidanceLine)\(lineBreak)"
    }

    /// The kind a heading names, compared without case, or nil when the heading is its own.
    package static func kind(forHeading heading: String) -> TemplateBlockKind? {
        let folded = heading.trimmingCharacters(in: .whitespaces).lowercased()
        if folded == "next steps" || folded == "actions" { return .actionItems }
        return allCases.first { $0.title.lowercased() == folded }
    }
}

// MARK: - 3. LINE FORMAT
/// How the written lines of a block read: every line a task, every line a bullet, or neither.
package enum TemplateBlockFormat: String, Equatable, Sendable {
    case tasks
    case bullets
    case plain

    package var label: String? {
        switch self {
        case .tasks: return "Tasks"
        case .bullets: return "Bullets"
        case .plain: return nil
        }
    }

    /// The marker every written line of this format carries, written back unchanged.
    package var marker: String? {
        switch self {
        case .tasks: return "- [ ] "
        case .bullets: return "- "
        case .plain: return nil
        }
    }
}

// MARK: - 4. DOCUMENT
/// A template string read as a lead part and heading blocks. The lead and the blocks partition
/// the string, so joined they give it back byte for byte, and every edit below touches only the
/// range it names plus the line breaks a heading needs to stand on its own line.
package struct TemplateBlockDocument: Equatable, Sendable {
    package struct Block: Equatable, Identifiable, Sendable {
        package let ordinal: Int
        package let level: Int
        package let title: String
        /// The whole block, from its heading line to the next heading or the end of the string.
        package let range: Range<String.Index>
        /// The heading line without its line break.
        package let headingRange: Range<String.Index>
        /// Where the title words stand inside the heading line.
        package let titleRange: Range<String.Index>

        package var id: String { "\(ordinal)-\(level)-\(title)" }

        /// The lines under the heading, as stored.
        package func body(in source: String) -> String {
            guard headingRange.upperBound < source.endIndex else { return "" }
            let start = source.index(after: headingRange.upperBound)
            guard start <= range.upperBound else { return "" }
            return String(source[start..<range.upperBound])
        }

        package func text(in source: String) -> String { String(source[range]) }
    }

    package let source: String
    package let leadRange: Range<String.Index>
    package let blocks: [Block]

    package init(source: String) {
        self.source = source
        var blocks: [Block] = []
        var inFence = false
        for line in Self.lines(in: source) {
            let content = String(source[line.contentRange])
            if content.trimmingCharacters(in: .whitespaces).hasPrefix("```") {
                inFence.toggle()
                continue
            }
            guard !inFence, let heading = Self.heading(in: content) else { continue }
            let titleStart = source.index(line.contentRange.lowerBound, offsetBy: heading.markerLength,
                                          limitedBy: line.contentRange.upperBound) ?? line.contentRange.upperBound
            var titleEnd = line.contentRange.upperBound
            while titleEnd > titleStart {
                let before = source.index(before: titleEnd)
                if source[before] == " " || source[before] == "\t" {
                    titleEnd = before
                } else {
                    break
                }
            }
            blocks.append(Block(ordinal: blocks.count, level: heading.level, title: heading.title,
                                range: line.contentRange.lowerBound..<line.contentRange.lowerBound,
                                headingRange: line.contentRange,
                                titleRange: titleStart..<titleEnd))
        }
        // Each block runs to the next heading, so the ranges partition the string with no
        // gap. The stored ranges are set once the starts are known.
        var ranged: [Block] = []
        for (index, block) in blocks.enumerated() {
            let end = index + 1 < blocks.count ? blocks[index + 1].range.lowerBound : source.endIndex
            ranged.append(Block(ordinal: index, level: block.level, title: block.title,
                                range: block.range.lowerBound..<end,
                                headingRange: block.headingRange, titleRange: block.titleRange))
        }
        self.blocks = ranged
        self.leadRange = source.startIndex..<(ranged.first?.range.lowerBound ?? source.endIndex)
    }

    /// The text before the first block, as stored.
    package var leadText: String { String(source[leadRange]) }

    /// The lead and block texts in order, which joined give the stored string back.
    package var parts: [String] {
        [leadText] + blocks.map { String(source[$0.range]) }
    }

    /// The line break the string itself uses, so an edit adds breaks in the same kind.
    package var lineBreak: String { Self.lineBreak(in: source) }

    package static func lineBreak(in text: String) -> String {
        text.contains("\r\n") ? "\r\n" : "\n"
    }

    private struct Line {
        let contentRange: Range<String.Index>
    }

    private struct Heading {
        let level: Int
        let title: String
        let markerLength: Int
    }

    private static func heading(in content: String) -> Heading? {
        let level: Int
        let markerLength: Int
        if content.hasPrefix("### ") {
            level = 3
            markerLength = 4
        } else if content.hasPrefix("## ") {
            level = 2
            markerLength = 3
        } else {
            return nil
        }
        let title = String(content.dropFirst(markerLength)).trimmingCharacters(in: .whitespaces)
        guard !title.isEmpty else { return nil }
        return Heading(level: level, title: title, markerLength: markerLength)
    }

    private static func lines(in source: String) -> [Line] {
        var result: [Line] = []
        var start = source.startIndex
        var index = source.startIndex
        while index < source.endIndex {
            let character = source[index]
            if character == "\n" || character == "\r" || character == "\r\n" {
                result.append(Line(contentRange: start..<index))
                start = source.index(after: index)
                index = start
            } else {
                index = source.index(after: index)
            }
        }
        result.append(Line(contentRange: start..<source.endIndex))
        return result
    }

    private func isLineStart(in text: String, at index: String.Index) -> Bool {
        guard index > text.startIndex else { return true }
        let before = text[text.index(before: index)]
        return before == "\n" || before == "\r" || before == "\r\n"
    }

    private func endsWithBreak(_ text: String) -> Bool {
        guard let last = text.last else { return false }
        return last == "\n" || last == "\r" || last == "\r\n"
    }
}

// MARK: - 5. EDITS
extension TemplateBlockDocument {
    /// The block at `index` with its body replaced. The heading line and every other byte stay.
    package func replacingBody(at index: Int, with body: String) -> String {
        guard blocks.indices.contains(index) else { return source }
        let block = blocks[index]
        guard block.headingRange.upperBound < source.endIndex else {
            // The heading is the last line with no break after it, so the body follows it.
            var text = source
            text.insert(contentsOf: lineBreak + body, at: block.headingRange.upperBound)
            return text
        }
        let bodyStart = source.index(after: block.headingRange.upperBound)
        var replacement = body
        if block.range.upperBound < source.endIndex, !replacement.isEmpty,
           !endsWithBreak(replacement) {
            replacement += lineBreak
        }
        return source.replacingCharacters(in: bodyStart..<block.range.upperBound, with: replacement)
    }

    /// The text of the block at `index` with `title` in place of its heading words. The marker,
    /// the trailing spaces and every other byte stay.
    package func renaming(at index: Int, to title: String) -> String {
        guard blocks.indices.contains(index) else { return source }
        let clean = title.components(separatedBy: CharacterSet.newlines)
            .joined(separator: " ").trimmingCharacters(in: .whitespaces)
        guard !clean.isEmpty else { return source }
        return source.replacingCharacters(in: blocks[index].titleRange, with: clean)
    }

    /// The block at `index` replaced whole, as a drag or an insert writes it. Only the breaks a
    /// heading needs to stand on its own line are added around it.
    package func replacingBlock(at index: Int, with text: String) -> String {
        guard blocks.indices.contains(index) else { return source }
        let range = blocks[index].range
        var replacement = text
        if !isLineStart(inSourceAt: range.lowerBound), !replacement.hasPrefix("\n"),
           !replacement.hasPrefix("\r") {
            replacement = lineBreak + replacement
        }
        if range.upperBound < source.endIndex, !replacement.isEmpty, !endsWithBreak(replacement) {
            replacement += lineBreak
        }
        return source.replacingCharacters(in: range, with: replacement)
    }

    private func isLineStart(inSourceAt index: String.Index) -> Bool {
        isLineStart(in: source, at: index)
    }

    /// `text` inserted as a new block before the block at `index`, or at the end when `index` is
    /// the block count. Existing bytes keep their place and order around it.
    package func insertingBlock(_ text: String, at index: Int) -> String {
        let target = min(max(index, 0), blocks.count)
        let point = target < blocks.count ? blocks[target].range.lowerBound : source.endIndex
        var inserted = text
        if !inserted.isEmpty, !isLineStart(inSourceAt: point),
           !inserted.hasPrefix("\n"), !inserted.hasPrefix("\r") {
            inserted = lineBreak + inserted
        }
        if point < source.endIndex, !inserted.isEmpty {
            if !endsWithBreak(inserted) { inserted += lineBreak }
            if !inserted.hasSuffix(lineBreak + lineBreak) { inserted += lineBreak }
        }
        return source.replacingCharacters(in: point..<point, with: inserted)
    }

    /// The string without the block at `index`. The bytes around the gap keep their breaks.
    package func removingBlock(at index: Int) -> String {
        guard blocks.indices.contains(index) else { return source }
        return source.replacingCharacters(in: blocks[index].range, with: "")
    }

    /// The block at `index` standing at `target` instead, read back from the string the removal
    /// leaves, so its own bytes move unchanged.
    package func movingBlock(at index: Int, to target: Int) -> String {
        guard blocks.indices.contains(index), target >= 0, target < blocks.count else { return source }
        let text = blocks[index].text(in: source)
        let shortened = TemplateBlockDocument(source: removingBlock(at: index))
        return shortened.insertingBlock(text, at: target)
    }

    /// The format the written lines of `body` read as: tasks or bullets only when every written
    /// line carries that marker, and plain otherwise. Blank lines carry no vote.
    package static func format(ofBody body: String) -> TemplateBlockFormat {
        let written = bodyLines(body).filter {
            !$0.trimmingCharacters(in: .whitespaces).isEmpty
        }
        guard !written.isEmpty else { return .plain }
        if written.allSatisfy({ $0.hasPrefix("- [ ] ") }) { return .tasks }
        if written.allSatisfy({ $0.hasPrefix("- ") }) { return .bullets }
        return .plain
    }

    /// The marker shared by every written line of `body`, or nil when the lines are mixed.
    package static func sharedMarker(inBody body: String) -> String? {
        format(ofBody: body).marker
    }

    /// The body as an editor shows it: line breaks as one kind, and a marker shared by every
    /// written line taken off, since the format label already says it.
    package static func displayBody(_ body: String) -> String {
        let marker = sharedMarker(inBody: body)
        return bodyLines(body).map { line in
            guard let marker, line.hasPrefix(marker) else { return line }
            return String(line.dropFirst(marker.count))
        }.joined(separator: "\n")
    }

    /// The body as it is stored again: the shared marker back on every written line that lacks
    /// it, in the line break kind the stored body used. A line the person left blank stays blank.
    package static func writtenBody(displayed: String, storedBody: String) -> String {
        let breakStyle = lineBreak(in: storedBody)
        let marker = sharedMarker(inBody: storedBody)
        let lines = displayed.components(separatedBy: "\n").map { line in
            let clean = line.hasSuffix("\r") ? String(line.dropLast()) : line
            guard let marker, !clean.trimmingCharacters(in: .whitespaces).isEmpty,
                  !clean.hasPrefix(marker) else { return clean }
            return marker + clean
        }
        return lines.joined(separator: breakStyle)
    }

    /// The lines of a body without their breaks, in either break kind.
    package static func bodyLines(_ body: String) -> [String] {
        body.components(separatedBy: "\n").map {
            $0.hasSuffix("\r") ? String($0.dropLast()) : $0
        }
    }

    /// The stored string with `token` at the end of the body of the block at `index`, on a line
    /// of its own when the body does not end with a break.
    package func insertingToken(_ token: String, atBlock index: Int) -> String {
        guard blocks.indices.contains(index) else { return source }
        let block = blocks[index]
        let body = block.body(in: source)
        let needsBreak = !body.isEmpty && !endsWithBreak(body)
        let newBody = body + (needsBreak ? lineBreak : "") + token
        return replacingBody(at: index, with: newBody)
    }
}

// MARK: - 6. LENGTH
/// How long the lines of one section run. No stored field holds it: the command line writes it
/// as a closing sentence of the last line, and the editor reads and writes that same sentence,
/// so a template whose closing words differ keeps them untouched and shows no length.
package enum TemplateBlockLength: String, CaseIterable, Equatable, Sendable {
    case oneLine = "one-line"
    case aFewLines = "a-few-lines"
    case short
    case long
    case asNeeded = "as-needed"

    /// The closing sentence this length adds to the last line, with its leading space, or nil
    /// when the length adds none.
    package var closingSentence: String? {
        switch self {
        case .oneLine: return " Keep each point to one line."
        case .aFewLines: return " Keep each point to a few lines."
        case .short: return " Keep it short."
        case .long: return " Write the detail the meeting holds."
        case .asNeeded: return nil
        }
    }

    /// The words a length menu shows for this length.
    package var menuTitle: String {
        switch self {
        case .oneLine: return "One line each"
        case .aFewLines: return "A few lines each"
        case .short: return "Short"
        case .long: return "Long"
        case .asNeeded: return "As needed"
        }
    }

    /// The length a text ends with, from its closing sentence, or nil when its closing words
    /// are none of the four sentences a length writes. A text that holds only the sentence
    /// without words before it has no leading space to carry.
    package static func recognized(in text: String) -> TemplateBlockLength? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return allCases.first { length in
            guard let sentence = length.closingSentence else { return false }
            let words = sentence.trimmingCharacters(in: .whitespaces)
            return trimmed == words || trimmed.hasSuffix(sentence)
        }
    }

    /// The text with its closing sentence replaced by this length's sentence, or with that
    /// sentence taken away for a length that adds none. A text whose closing words differ
    /// comes back untouched, since only a recognized sentence is this length's to write.
    package func applying(to text: String) -> String {
        guard let current = TemplateBlockLength.recognized(in: text),
              let sentence = current.closingSentence else {
            return text.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let words = sentence.trimmingCharacters(in: .whitespaces)
        let core = trimmed == words ? "" : String(trimmed.dropLast(sentence.count))
        return (core + (closingSentence ?? "")).trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
