// ───────────────────────────────────────────────────────────────
// MODULE: Models Compare Diff
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation

// MARK: - 1. RUNS
/// One stretch of a comparison text as the column draws it. A differing run
/// is one word, or one changed phrase of neighbouring words, that the other
/// column does not hold in the same place. A dictionary name run is a
/// differing run that belongs to a name from the dictionary.
struct ModelsCompareRun: Equatable {
    let text: String
    let isDiffering: Bool
    let isDictionaryName: Bool

    init(_ text: String, isDiffering: Bool = false, isDictionaryName: Bool = false) {
        self.text = text
        self.isDiffering = isDiffering
        self.isDictionaryName = isDictionaryName
    }
}

/// The two texts of one comparison beside each other. The counts name the
/// differing words of each column, and the dictionary counts name the ones
/// among them that a dictionary name holds.
struct ModelsCompareAlignment: Equatable {
    let leftRuns: [ModelsCompareRun]
    let rightRuns: [ModelsCompareRun]
    let leftDifferenceCount: Int
    let rightDifferenceCount: Int
    let leftDictionaryNameCount: Int
    let rightDictionaryNameCount: Int

    /// The words of one column as VoiceOver reads them. A differing word
    /// carries its mark in words, so the difference survives without colour.
    static func spokenLabel(side: String, modelName: String, runs: [ModelsCompareRun],
                            seconds: Double?) -> String {
        var words: [String] = []
        for run in runs {
            if run.isDiffering {
                let note = run.isDictionaryName ? ModelsCopy.Compare.differsDictionaryNote : ModelsCopy.Compare.differsNote
                words.append(run.text + note)
            } else {
                words.append(run.text)
            }
        }
        let spoken = words.joined().split(whereSeparator: \.isWhitespace).joined(separator: " ")
        let time = seconds.map { ", \($0.formatted(.number.precision(.fractionLength(0...1)))) seconds" } ?? ""
        return "\(modelName), \(side)\(time): \(spoken)"
    }
}

// MARK: - 2. ALIGNMENT
/// Word alignment of the two texts of one minute. Words match by their
/// letters alone, so case and punctuation never count as a difference.
enum ModelsCompareDiff {
    private struct WordToken {
        let text: String
        let range: Range<String.Index>
        let key: String
    }

    /// Aligns the words of both texts. The longest common subsequence holds
    /// the words both texts share in order. Every other word differs.
    static func align(left: String, right: String, dictionaryNames: [String]) -> ModelsCompareAlignment {
        let leftWords = tokens(in: left)
        let rightWords = tokens(in: right)
        let matched = matchedPairs(left: leftWords, right: rightWords)
        let leftMatched = Set(matched.map(\.left))
        let rightMatched = Set(matched.map(\.right))
        let differingLeft = Set(leftWords.indices.filter { !leftMatched.contains($0) })
        let differingRight = Set(rightWords.indices.filter { !rightMatched.contains($0) })
        let dictionaryLeft = dictionaryIndices(words: leftWords, differing: differingLeft,
                                               names: dictionaryNames)
        let dictionaryRight = dictionaryIndices(words: rightWords, differing: differingRight,
                                                names: dictionaryNames)
        return ModelsCompareAlignment(
            leftRuns: joinedDiffering(runs(in: left, words: leftWords, differing: differingLeft, dictionary: dictionaryLeft)),
            rightRuns: joinedDiffering(runs(in: right, words: rightWords, differing: differingRight, dictionary: dictionaryRight)),
            leftDifferenceCount: differingLeft.count,
            rightDifferenceCount: differingRight.count,
            leftDictionaryNameCount: dictionaryLeft.count,
            rightDictionaryNameCount: dictionaryRight.count
        )
    }

    /// The word tokens of one text with the ranges they stand at.
    private static func tokens(in text: String) -> [WordToken] {
        var tokens: [WordToken] = []
        var wordStart: String.Index?
        var previous: String.Index?
        var index = text.startIndex
        while index < text.endIndex {
            let character = text[index]
            if isWordCharacter(character, in: text, at: index, after: previous) {
                if wordStart == nil { wordStart = index }
                previous = index
            } else if let found = wordStart {
                tokens.append(WordToken(text: String(text[found..<index]),
                                        range: found..<index, key: key(of: text[found..<index])))
                wordStart = nil
                previous = nil
            }
            index = text.index(after: index)
        }
        if let wordStart {
            tokens.append(WordToken(text: String(text[wordStart..<text.endIndex]),
                                    range: wordStart..<text.endIndex,
                                    key: key(of: text[wordStart..<text.endIndex])))
        }
        return tokens
    }


    /// A letter or digit belongs to a word. An apostrophe belongs when words
    /// stand on both sides of it, as in a name with an apostrophe inside.
    private static func isWordCharacter(_ character: Character, in text: String,
                                        at index: String.Index, after previous: String.Index?) -> Bool {
        if character.isLetter || character.isNumber { return true }
        guard character == "'", previous != nil else { return false }
        let next = text.index(after: index)
        return next < text.endIndex && (text[next].isLetter || text[next].isNumber)
    }

    private static func key(of word: Substring) -> String {
        word.filter { $0.isLetter || $0.isNumber }.lowercased()
    }

    /// The matched word pairs of the longest common subsequence.
    private static func matchedPairs(left: [WordToken], right: [WordToken]) -> [(left: Int, right: Int)] {
        let leftCount = left.count
        let rightCount = right.count
        guard leftCount > 0, rightCount > 0 else { return [] }
        // lengths[row][column] is the common run from that word on. One table
        // holds the whole minute at once, which stays small next to a pass.
        var lengths = [[Int]](repeating: [Int](repeating: 0, count: rightCount + 1),
                              count: leftCount + 1)
        for row in stride(from: leftCount - 1, through: 0, by: -1) {
            for column in stride(from: rightCount - 1, through: 0, by: -1) {
                if left[row].key == right[column].key, !left[row].key.isEmpty {
                    lengths[row][column] = lengths[row + 1][column + 1] + 1
                } else {
                    lengths[row][column] = max(lengths[row + 1][column], lengths[row][column + 1])
                }
            }
        }
        var pairs: [(left: Int, right: Int)] = []
        var row = 0
        var column = 0
        while row < leftCount, column < rightCount {
            if left[row].key == right[column].key, !left[row].key.isEmpty {
                pairs.append((row, column))
                row += 1
                column += 1
            } else if lengths[row + 1][column] >= lengths[row][column + 1] {
                row += 1
            } else {
                column += 1
            }
        }
        return pairs
    }

    /// The differing word indices that a dictionary name holds. A name is a
    /// run of words, so every word of a matching run at a differing place is
    /// part of the mark.
    private static func dictionaryIndices(words: [WordToken], differing: Set<Int>,
                                          names: [String]) -> Set<Int> {
        var marked: Set<Int> = []
        for name in names {
            let nameKeys = tokens(in: name).map(\.key).filter { !$0.isEmpty }
            guard !nameKeys.isEmpty, nameKeys.count <= words.count else { continue }
            for start in 0...(words.count - nameKeys.count) {
                let span = start..<(start + nameKeys.count)
                guard words[span].map(\.key) == nameKeys else { continue }
                for index in span where differing.contains(index) {
                    marked.insert(index)
                }
            }
        }
        return marked
    }

    /// The runs of one text in reading order. Separators stand in plain runs
    /// between the word runs, so the text reads as it was written.
    private static func runs(in text: String, words: [WordToken], differing: Set<Int>,
                             dictionary: Set<Int>) -> [ModelsCompareRun] {
        var result: [ModelsCompareRun] = []
        var cursor = text.startIndex
        for (index, word) in words.enumerated() {
            if cursor < word.range.lowerBound {
                append(ModelsCompareRun(String(text[cursor..<word.range.lowerBound])), to: &result)
            }
            append(ModelsCompareRun(word.text, isDiffering: differing.contains(index),
                                    isDictionaryName: dictionary.contains(index)), to: &result)
            cursor = word.range.upperBound
        }
        if cursor < text.endIndex {
            append(ModelsCompareRun(String(text[cursor..<text.endIndex])), to: &result)
        }
        return result
    }

    /// Neighbouring differing words join under one mark, so a changed phrase
    /// reads as one difference while the counts still count its words. The
    /// join is unbreakable, so the plate never splits across a line.
    private static func joinedDiffering(_ runs: [ModelsCompareRun]) -> [ModelsCompareRun] {
        var result: [ModelsCompareRun] = []
        var index = 0
        while index < runs.count {
            let run = runs[index]
            guard run.isDiffering else {
                result.append(run)
                index += 1
                continue
            }
            var text = run.text
            var isDictionaryName = run.isDictionaryName
            var next = index
            while next + 2 < runs.count {
                let separator = runs[next + 1]
                let word = runs[next + 2]
                guard !separator.isDiffering, word.isDiffering,
                      !separator.text.isEmpty,
                      separator.text.allSatisfy({ $0 == " " || $0 == "\t" }) else { break }
                text += "\u{00A0}" + word.text
                isDictionaryName = isDictionaryName || word.isDictionaryName
                next += 2
            }
            result.append(ModelsCompareRun(text, isDiffering: true, isDictionaryName: isDictionaryName))
            index = next + 1
        }
        return result
    }

    /// Plain runs merge into one, so a long matching stretch draws as one run.
    private static func append(_ run: ModelsCompareRun, to runs: inout [ModelsCompareRun]) {
        guard !run.text.isEmpty else { return }
        if let last = runs.last, !last.isDiffering, !run.isDiffering {
            runs[runs.count - 1] = ModelsCompareRun(last.text + run.text)
        } else {
            runs.append(run)
        }
    }
}
