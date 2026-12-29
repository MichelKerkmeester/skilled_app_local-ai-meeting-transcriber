// ───────────────────────────────────────────────────────────────
// MODULE: Notes Markup Merge
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import TranscriberCore

/// Puts the stored text colors back on notes that were read without them and written again. Words
/// that stayed the same in the same order keep their color, changed words lose it. Every other mark
/// is part of what a reader sees, so it always follows the incoming text: only a color may differ.
public enum NotesMarkupMerge {
    public static func merging(incoming: String, over stored: String) -> String {
        guard !stored.isEmpty else { return incoming }
        let oldLines = sourceLines(stored)
        let newLines = sourceLines(incoming)
        guard !newLines.isEmpty else { return incoming }

        var oldToNew: [Int: Int] = [:]
        var newToOld: [Int: Int] = [:]
        var newByKey: [String: [Int]] = [:]
        for (index, line) in newLines.enumerated() {
            newByKey[line.key, default: []].append(index)
        }
        var occurrences: [String: Int] = [:]
        for (index, line) in oldLines.enumerated() {
            let occurrence = occurrences[line.key, default: 0]
            guard let candidates = newByKey[line.key], occurrence < candidates.count else { continue }
            let target = candidates[occurrence]
            oldToNew[index] = target
            newToOld[target] = index
            occurrences[line.key] = occurrence + 1
        }

        var rendered = newLines.map(\.content)
        for (oldIndex, newIndex) in oldToNew {
            let old = oldLines[oldIndex]
            let new = newLines[newIndex]
            guard !old.isInert, !new.isInert else {
                if old.content == new.content { rendered[newIndex] = old.content }
                continue
            }
            rendered[newIndex] = NotesColorMarkup.removing(from: old.content) == new.content
                ? old.content
                : mergingLine(old: old.content, contentPlain: old.plain, new: new.content, newPlain: new.plain)
        }

        let oldUnmatched = oldLines.indices.filter { oldToNew[$0] == nil && !oldLines[$0].isInert }
        let newUnmatched = newLines.indices.filter { newToOld[$0] == nil && !newLines[$0].isInert }
        for (oldIndex, newIndex) in pairedChangedLines(
            oldIndices: oldUnmatched, newIndices: newUnmatched, oldLines: oldLines, newLines: newLines
        ) {
            let old = oldLines[oldIndex]
            let new = newLines[newIndex]
            rendered[newIndex] = mergingLine(old: old.content, contentPlain: old.plain, new: new.content, newPlain: new.plain)
        }

        var output = ""
        output.reserveCapacity(incoming.utf8.count)
        for index in newLines.indices {
            output += rendered[index]
            output += newLines[index].terminator
        }
        return output
    }

    // MARK: - 1. LINES

    private struct SourceLine {
        let content: String
        let terminator: String
        let isInert: Bool
        let key: String
        let plain: String
    }

    private static func sourceLines(_ text: String) -> [SourceLine] {
        var lines: [SourceLine] = []
        var fence: Character?
        var fenceLength = 0
        for raw in splitLines(text) {
            let trimmed = raw.content.drop(while: { $0 == " " })
            let mark = trimmed.prefix(while: { $0 == "`" || $0 == "~" })
            let isInert: Bool
            if let open = fence {
                isInert = true
                if mark.count >= fenceLength, mark.first == open { fence = nil }
            } else if mark.count >= 3 {
                isInert = true
                fence = mark.first
                fenceLength = mark.count
            } else {
                isInert = false
            }
            if isInert {
                lines.append(SourceLine(
                    content: raw.content,
                    terminator: raw.terminator,
                    isInert: true,
                    key: "code:" + raw.content,
                    plain: raw.content
                ))
            } else {
                let plain = visiblePlain(raw.content)
                lines.append(SourceLine(
                    content: raw.content,
                    terminator: raw.terminator,
                    isInert: false,
                    key: "text:" + plain,
                    plain: plain
                ))
            }
        }
        return lines
    }

    private static func splitLines(_ text: String) -> [(content: String, terminator: String)] {
        guard !text.isEmpty else { return [] }
        let source = text as NSString
        let length = source.length
        var lines: [(content: String, terminator: String)] = []
        var location = 0
        while location < length {
            var cursor = location
            while cursor < length, source.character(at: cursor) != 10 { cursor += 1 }
            if cursor < length {
                let contentEnd = cursor > location && source.character(at: cursor - 1) == 13 ? cursor - 1 : cursor
                lines.append((
                    source.substring(with: NSRange(location: location, length: contentEnd - location)),
                    source.substring(with: NSRange(location: contentEnd, length: cursor + 1 - contentEnd))
                ))
                location = cursor + 1
            } else {
                lines.append((source.substring(with: NSRange(location: location, length: length - location)), ""))
                location = length
            }
        }
        return lines
    }

    private static func visiblePlain(_ content: String) -> String {
        NotesInlineParser.parse(NotesColorMarkup.removing(from: content)).plainText
    }

    private static func pairedChangedLines(
        oldIndices: [Int],
        newIndices: [Int],
        oldLines: [SourceLine],
        newLines: [SourceLine]
    ) -> [(Int, Int)] {
        guard !oldIndices.isEmpty, !newIndices.isEmpty else { return [] }
        let oldWords = oldIndices.map { wordTokens(oldLines[$0].plain) }
        let newWords = newIndices.map { wordTokens(newLines[$0].plain) }
        var similarity = [[Double]](repeating: [Double](repeating: 0, count: newIndices.count), count: oldIndices.count)
        for i in oldIndices.indices {
            for j in newIndices.indices {
                similarity[i][j] = tokenSimilarity(oldWords[i], newWords[j])
            }
        }
        let rows = oldIndices.count
        let columns = newIndices.count
        var score = [[Double]](repeating: [Double](repeating: 0, count: columns + 1), count: rows + 1)
        for i in 1...rows {
            for j in 1...columns {
                var best = max(score[i - 1][j], score[i][j - 1])
                let match = similarity[i - 1][j - 1]
                if match >= 0.3 {
                    best = max(best, score[i - 1][j - 1] + match)
                }
                score[i][j] = best
            }
        }
        var pairs: [(Int, Int)] = []
        var i = rows
        var j = columns
        while i > 0, j > 0 {
            let match = similarity[i - 1][j - 1]
            if match >= 0.3, abs(score[i][j] - (score[i - 1][j - 1] + match)) < 0.000_001 {
                pairs.append((oldIndices[i - 1], newIndices[j - 1]))
                i -= 1
                j -= 1
            } else if score[i - 1][j] >= score[i][j - 1] {
                i -= 1
            } else {
                j -= 1
            }
        }
        return Array(pairs.reversed())
    }

    private static func wordTokens(_ plain: String) -> [String] {
        tokens(plain).filter(\.isWord).map(\.text)
    }

    private static func tokenSimilarity(_ old: [String], _ new: [String]) -> Double {
        guard !old.isEmpty, !new.isEmpty else { return 0 }
        var counts: [String: Int] = [:]
        for token in old { counts[token, default: 0] += 1 }
        var common = 0
        for token in new {
            guard let count = counts[token], count > 0 else { continue }
            common += 1
            counts[token] = count - 1
        }
        return Double(common) / Double(max(old.count, new.count))
    }

    // MARK: - 2. INLINE MARKS

    private struct InlineMarks: Equatable {
        var styles: NotesInlineStyle = []
        var link: String?
        var color: String?
    }

    private struct Token {
        let text: String
        let kind: Int
        let range: NSRange
        let isWord: Bool
    }

    private static func tokens(_ text: String) -> [Token] {
        let source = text as NSString
        var tokens: [Token] = []
        var offset = 0
        var start = 0
        var kind = -1
        var buffer = ""
        func flush() {
            guard kind >= 0 else { return }
            tokens.append(Token(
                text: buffer,
                kind: kind,
                range: NSRange(location: start, length: offset - start),
                isWord: kind == 0
            ))
            buffer = ""
            kind = -1
        }
        while offset < source.length {
            let range = source.rangeOfComposedCharacterSequence(at: offset)
            let piece = source.substring(with: range)
            let nextKind = characterKind(piece)
            if nextKind != kind {
                flush()
                start = offset
                kind = nextKind
            }
            buffer += piece
            offset = NSMaxRange(range)
        }
        flush()
        return tokens
    }

    private static func characterKind(_ piece: String) -> Int {
        if piece.allSatisfy(\.isWhitespace) { return 2 }
        if piece.allSatisfy({ isWordCharacter($0) }) { return 0 }
        return 1
    }

    private static func isWordCharacter(_ character: Character) -> Bool {
        if character.isLetter || character.isNumber { return true }
        if character == "_" || character == "'" || character == "’" || character == "-" { return true }
        return character.unicodeScalars.allSatisfy { scalar in
            let category = scalar.properties.generalCategory
            return category == .nonspacingMark || category == .spacingMark || category == .enclosingMark
        }
    }

    private static func marks(for content: NotesInlineContent) -> [InlineMarks] {
        var marks: [InlineMarks] = []
        marks.reserveCapacity(content.plainUTF16Length)
        for run in content.runs {
            let mark = InlineMarks(styles: run.styles, link: run.link, color: run.color)
            let length = (run.text as NSString).length
            for _ in 0..<length { marks.append(mark) }
        }
        return marks
    }

    private static func mergingLine(old: String, contentPlain oldPlain: String, new: String, newPlain: String) -> String {
        let oldContent = NotesInlineParser.parse(old)
        let newContent = NotesInlineParser.parse(new)
        guard !oldContent.containsUnmodeledSyntax, !newContent.containsUnmodeledSyntax else { return new }
        let oldText = oldContent.plainText
        let newText = newContent.plainText
        guard !oldText.isEmpty, !newText.isEmpty else { return new }
        guard oldPlain == oldText, newPlain == newText else { return new }

        var merged = marks(for: newContent)
        let oldMarks = marks(for: oldContent)
        let oldTokens = tokens(oldText)
        let newTokens = tokens(newText)
        for (oldIndex, newIndex) in tokenPairs(oldTokens, newTokens) {
            let oldToken = oldTokens[oldIndex]
            let newToken = newTokens[newIndex]
            let length = oldToken.range.length
            guard length == newToken.range.length else { continue }
            for offset in 0..<length {
                let oldOffset = oldToken.range.location + offset
                let newOffset = newToken.range.location + offset
                guard oldOffset < oldMarks.count, newOffset < merged.count else { continue }
                let stored = oldMarks[oldOffset]
                if merged[newOffset].color == nil { merged[newOffset].color = stored.color }
            }
        }
        let runs = makeRuns(newText, marks: merged)
        let content = NotesInlineContent(
            runs: runs,
            spans: [],
            anchors: newContent.anchors,
            containsUnmodeledSyntax: false
        )
        // Writing the line out again may respell a mark. The line as it came in wins then.
        let line = content.canonicalMarkdown
        return NotesColorMarkup.removing(from: line) == NotesColorMarkup.removing(from: new) ? line : new
    }

    private static func tokenPairs(_ old: [Token], _ new: [Token]) -> [(Int, Int)] {
        guard !old.isEmpty, !new.isEmpty else { return [] }
        var lengths = [[Int]](repeating: [Int](repeating: 0, count: new.count + 1), count: old.count + 1)
        for i in stride(from: old.count - 1, through: 0, by: -1) {
            for j in stride(from: new.count - 1, through: 0, by: -1) {
                if old[i].kind == new[j].kind, old[i].text == new[j].text {
                    lengths[i][j] = 1 + lengths[i + 1][j + 1]
                } else {
                    lengths[i][j] = max(lengths[i + 1][j], lengths[i][j + 1])
                }
            }
        }
        var pairs: [(Int, Int)] = []
        var i = 0
        var j = 0
        while i < old.count, j < new.count {
            if old[i].kind == new[j].kind, old[i].text == new[j].text,
               lengths[i][j] == 1 + lengths[i + 1][j + 1] {
                pairs.append((i, j))
                i += 1
                j += 1
            } else if lengths[i + 1][j] >= lengths[i][j + 1] {
                i += 1
            } else {
                j += 1
            }
        }
        return pairs
    }

    private static func makeRuns(_ text: String, marks: [InlineMarks]) -> [NotesInlineRun] {
        guard !marks.isEmpty else { return [] }
        let source = text as NSString
        var runs: [NotesInlineRun] = []
        var offset = 0
        while offset < source.length {
            let range = source.rangeOfComposedCharacterSequence(at: offset)
            let piece = source.substring(with: range)
            let mark = marks[min(offset, max(0, marks.count - 1))]
            if let last = runs.indices.last,
               runs[last].styles == mark.styles, runs[last].link == mark.link, runs[last].color == mark.color {
                runs[last].text += piece
            } else {
                runs.append(NotesInlineRun(text: piece, styles: mark.styles, link: mark.link, color: mark.color))
            }
            offset = NSMaxRange(range)
        }
        return runs
    }
}
