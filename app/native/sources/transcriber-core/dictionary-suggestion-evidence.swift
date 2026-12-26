// ───────────────────────────────────────────────────────────────
// MODULE: Dictionary Suggestion Evidence
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// MARK: - 1. IMPORTS
import Foundation

// MARK: - 2. EVIDENCE
/// The place one heard word stands in saved meetings, read at the time it is shown. The
/// suggestion itself holds no meeting text, so a shown sentence can never outlive the meeting
/// it came from.
public struct DictionarySuggestionEvidence: Equatable, Sendable {
    /// One meeting that holds the heard word, with how often it stands there.
    public struct MeetingMatch: Equatable, Identifiable, Sendable {
        public let meetingID: Int64
        public let title: String
        public let startTime: String
        public let matchCount: Int

        public var id: Int64 { meetingID }

        public init(meetingID: Int64, title: String, startTime: String, matchCount: Int) {
            self.meetingID = meetingID
            self.title = title
            self.startTime = startTime
            self.matchCount = matchCount
        }
    }

    /// The newest place of the heard word: its line split around the heard form and the
    /// stretch of the meeting clock the line speaks in.
    public struct Place: Equatable, Sendable {
        public let meetingID: Int64
        public let title: String
        public let startTime: String
        public let before: String
        public let heard: String
        public let after: String
        public let startSeconds: Double
        public let endSeconds: Double
        /// The kept recording of the meeting, set only when the file is kept on this Mac.
        public let recordingPath: String?

        public var text: String { before + heard + after }

        public init(meetingID: Int64, title: String, startTime: String, before: String, heard: String,
                    after: String, startSeconds: Double, endSeconds: Double, recordingPath: String?) {
            self.meetingID = meetingID
            self.title = title
            self.startTime = startTime
            self.before = before
            self.heard = heard
            self.after = after
            self.startSeconds = startSeconds
            self.endSeconds = endSeconds
            self.recordingPath = recordingPath
        }
    }

    public let place: Place?
    public let matches: [MeetingMatch]

    public var totalMatches: Int { matches.reduce(0) { $0 + $1.matchCount } }
    public var meetingCount: Int { matches.count }

    public init(place: Place?, matches: [MeetingMatch]) {
        self.place = place
        self.matches = matches
    }

    public static let empty = DictionarySuggestionEvidence(place: nil, matches: [])
}

// MARK: - 3. WORD FIX REPORT
/// What one word fix changed, kept so the exact text it wrote can be checked before an undo
/// puts the earlier text back.
public struct DictionaryWordFixReport: Equatable, Sendable {
    public struct Entry: Equatable, Sendable {
        public let meetingID: Int64
        public let matchCount: Int
        public let original: String
        public let fixed: String

        public init(meetingID: Int64, matchCount: Int, original: String, fixed: String) {
            self.meetingID = meetingID
            self.matchCount = matchCount
            self.original = original
            self.fixed = fixed
        }
    }

    public let entries: [Entry]
    /// Meetings that were left as they were, because their text had changed or their
    /// recording was still running.
    public let skippedMeetingIDs: [Int64]

    public var changedMatchCount: Int { entries.reduce(0) { $0 + $1.matchCount } }
    public var changedMeetingCount: Int { entries.count }
    public var skippedCount: Int { skippedMeetingIDs.count }

    public init(entries: [Entry], skippedMeetingIDs: [Int64]) {
        self.entries = entries
        self.skippedMeetingIDs = skippedMeetingIDs
    }
}

/// What an undo put back and what it left, meeting by meeting.
public struct DictionaryWordFixUndoReport: Equatable, Sendable {
    public let restoredMeetingIDs: [Int64]
    public let skippedMeetingIDs: [Int64]

    public init(restoredMeetingIDs: [Int64], skippedMeetingIDs: [Int64]) {
        self.restoredMeetingIDs = restoredMeetingIDs
        self.skippedMeetingIDs = skippedMeetingIDs
    }
}

// MARK: - 4. EVIDENCE SEARCH
/// Finds a heard word in saved meeting transcripts. Only the body of a line is read, so a
/// word that stands in a clock time or a speaker label never counts as heard.
public enum DictionarySuggestionEvidenceSearch {
    /// One saved meeting as the search reads it. The recording path stands only for a kept
    /// recording file.
    public struct Meeting: Equatable, Sendable {
        public let id: Int64
        public let title: String
        public let startTime: String
        public let transcript: String
        public let recordingPath: String?

        public init(id: Int64, title: String, startTime: String, transcript: String, recordingPath: String?) {
            self.id = id
            self.title = title
            self.startTime = startTime
            self.transcript = transcript
            self.recordingPath = recordingPath
        }
    }

    /// The evidence of one heard word. The newest meeting that holds it gives the place, and
    /// every meeting found stands in `matches` in that same order. Every match is counted,
    /// so the totals a fix is labelled with are the counts the fix itself will change.
    public static func make(observed: String, meetings: [Meeting]) -> DictionarySuggestionEvidence {
        let heardTokens = tokens(of: observed)
        guard !heardTokens.isEmpty else { return .empty }
        let ordered = meetings.sorted { a, b in
            a.startTime == b.startTime ? a.id > b.id : a.startTime > b.startTime
        }
        var place: DictionarySuggestionEvidence.Place?
        var matches: [DictionarySuggestionEvidence.MeetingMatch] = []
        for meeting in ordered {
            let lines = parsedLines(meeting.transcript)
            var count = 0
            for (index, line) in lines.enumerated() {
                let found = occurrences(of: heardTokens, in: line.body)
                guard !found.isEmpty else { continue }
                count += found.count
                if place == nil, let occurrence = found.first {
                    let start = lineStartSeconds(lines: lines, index: index)
                    let end = lineEndSeconds(lines: lines, index: index, start: start)
                    place = DictionarySuggestionEvidence.Place(
                        meetingID: meeting.id, title: meeting.title, startTime: meeting.startTime,
                        before: String(line.body[..<occurrence.coreStart]),
                        heard: String(line.body[occurrence.coreStart..<occurrence.coreEnd]),
                        after: String(line.body[occurrence.coreEnd...]),
                        startSeconds: start, endSeconds: end,
                        recordingPath: meeting.recordingPath)
                }
            }
            if count > 0 {
                matches.append(DictionarySuggestionEvidence.MeetingMatch(
                    meetingID: meeting.id, title: meeting.title, startTime: meeting.startTime, matchCount: count))
            }
        }
        return DictionarySuggestionEvidence(place: place, matches: matches)
    }

    // MARK: - 4a. LINES

    private struct ParsedLine {
        let body: Substring
        let timeSeconds: Double?
    }

    private static func parsedLines(_ transcript: String) -> [ParsedLine] {
        transcript.split(separator: "\n", omittingEmptySubsequences: false).map { line in
            let (prefix, body) = MeetingTranscriptDictionary.splitSpeakerPrefix(line)
            return ParsedLine(body: body, timeSeconds: clockSeconds(in: prefix))
        }
    }

    /// The clock of a line prefix, with hours or minutes and seconds inside the brackets.
    private static func clockSeconds(in prefix: Substring) -> Double? {
        guard let open = prefix.firstIndex(of: "["), let close = prefix.firstIndex(of: "]"), open < close else { return nil }
        let inside = prefix[prefix.index(after: open)..<close]
        let fields = inside.split(separator: ":", omittingEmptySubsequences: false)
        let parts = fields.compactMap { Double($0) }
        guard fields.count == 2 || fields.count == 3, parts.count == fields.count,
              fields.allSatisfy({ !$0.isEmpty && $0.allSatisfy(\.isNumber) }) else { return nil }
        return parts.reduce(0) { $0 * 60 + $1 }
    }

    /// Where a line starts on the meeting clock. A line without a clock counts the words
    /// before it at the rate a spoken line runs, so its place still counts from the start.
    private static func lineStartSeconds(lines: [ParsedLine], index: Int) -> Double {
        if let time = lines[index].timeSeconds { return time }
        let wordsBefore = lines[..<index].reduce(0) { $0 + $1.body.split(whereSeparator: \.isWhitespace).count }
        return Double(wordsBefore) / wordsPerSecond
    }

    private static func lineEndSeconds(lines: [ParsedLine], index: Int, start: Double) -> Double {
        if index + 1 < lines.count {
            if let next = lines[index + 1].timeSeconds, next > start { return next }
            if lines[index + 1].timeSeconds == nil {
                let words = lines[index].body.split(whereSeparator: \.isWhitespace).count
                return max(start + 1, start + Double(max(words, 1)) / wordsPerSecond)
            }
        }
        let words = lines[index].body.split(whereSeparator: \.isWhitespace).count
        return start + max(2, Double(max(words, 1)) / wordsPerSecond)
    }

    private static let wordsPerSecond = 3.0

    // MARK: - 4b. WHOLE WORDS

    private struct Occurrence {
        let coreStart: String.Index
        let coreEnd: String.Index
    }

    /// The words of a phrase with boundary punctuation set aside, so a comma after a word
    /// never keeps it from counting as that word.
    private static func tokens(of text: String) -> [String] {
        text.split(whereSeparator: \.isWhitespace).compactMap { token in
            let parts = coreRange(in: token)
            guard let parts else { return nil }
            return String(token[parts]).lowercased()
        }
    }

    private static let boundaryPunctuation = CharacterSet(charactersIn: ".,!?;:\"'()[]{}")

    private static func coreRange(in token: Substring) -> Range<Substring.Index>? {
        var start = token.startIndex
        var end = token.endIndex
        while start < end, token[start].unicodeScalars.allSatisfy { boundaryPunctuation.contains($0) } {
            start = token.index(after: start)
        }
        while start < end {
            let beforeEnd = token.index(before: end)
            guard token[beforeEnd].unicodeScalars.allSatisfy({ boundaryPunctuation.contains($0) }) else { break }
            end = beforeEnd
        }
        guard start < end else { return nil }
        return start..<end
    }

    private struct WordToken {
        let core: String
        let range: Range<String.Index>
    }

    private static func wordTokens(in body: Substring) -> [WordToken] {
        var tokens: [WordToken] = []
        var start = body.startIndex
        func finish(_ end: String.Index) {
            let token = body[start..<end]
            if let core = coreRange(in: token) {
                tokens.append(WordToken(core: String(token[core]).lowercased(),
                                        range: core.lowerBound..<core.upperBound))
            }
        }
        for index in body.indices where body[index].isWhitespace {
            finish(index)
            start = body.index(after: index)
        }
        finish(body.endIndex)
        return tokens
    }

    /// Every place the heard phrase stands as whole words in one line body, in reading order
    /// and without overlap.
    private static func occurrences(of heard: [String], in body: Substring) -> [Occurrence] {
        let words = wordTokens(in: body)
        guard !heard.isEmpty, heard.count <= words.count else { return [] }
        var result: [Occurrence] = []
        var index = 0
        while index + heard.count <= words.count {
            if Array(words[index..<(index + heard.count)].map(\.core)) == heard {
                result.append(Occurrence(coreStart: words[index].range.lowerBound,
                                         coreEnd: words[index + heard.count - 1].range.upperBound))
                index += heard.count
            } else {
                index += 1
            }
        }
        return result
    }

    // MARK: - 4c. FIXING

    /// Replaces the heard phrase as whole words in the body of every line. Clock times and
    /// speaker labels stand in the prefix and never change.
    public static func replacing(observed: String, with replacement: String, in transcript: String) -> (text: String, count: Int) {
        let heard = tokens(of: observed)
        let written = replacement.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !heard.isEmpty, !written.isEmpty else { return (transcript, 0) }
        var count = 0
        let lines = transcript.split(separator: "\n", omittingEmptySubsequences: false).map { line -> String in
            let (prefix, body) = MeetingTranscriptDictionary.splitSpeakerPrefix(line)
            let found = occurrences(of: heard, in: body)
            guard !found.isEmpty else { return String(line) }
            count += found.count
            var fixed = String(prefix)
            var cursor = body.startIndex
            for occurrence in found {
                fixed += body[cursor..<occurrence.coreStart]
                fixed += written
                cursor = occurrence.coreEnd
            }
            fixed += body[cursor...]
            return fixed
        }
        return (lines.joined(separator: "\n"), count)
    }

    // MARK: - 4d. NEAR MATCHES

    /// One word a saved transcript holds that sounds near a dictionary word. The count says
    /// how often it stands in the text the pass read.
    public struct NearMatch: Equatable, Sendable {
        public let observed: String
        public let replacement: String
        public let occurrenceCount: Int

        public init(observed: String, replacement: String, occurrenceCount: Int) {
            self.observed = observed
            self.replacement = replacement
            self.occurrenceCount = occurrenceCount
        }
    }

    /// How far below its real strength a word may fall and still be offered.
    public static let nearMatchDrop = 0.10
    /// The weakest strength a near match may carry.
    public static let nearMatchFloor = 0.70

    /// The near matches of the dictionary words in one saved transcript. The matcher runs
    /// with each strength lowered, and a match under the real strength is offered. The pass
    /// only reports, so the text it read never changes.
    public static func nearMatches(in transcript: String, words: [CustomWord]) -> [NearMatch] {
        guard !transcript.isEmpty, !words.isEmpty else { return [] }
        let lowered = words.map { word -> CustomWord in
            var copy = word
            copy.matchingThreshold = max(word.matchingThreshold - nearMatchDrop, nearMatchFloor)
            return copy
        }
        var realStrength: [UUID: Double] = [:]
        for word in words where realStrength[word.id] == nil {
            realStrength[word.id] = word.matchingThreshold
        }
        let report = MeetingTranscriptDictionary.applyReporting(to: transcript, customWords: lowered)
        var order: [String] = []
        var counts: [String: NearMatch] = [:]
        for lineReplacement in report.replacements {
            let replacement = lineReplacement.replacement
            guard replacement.kind == .fuzzy, replacement.changesText,
                  let strength = realStrength[replacement.entryID],
                  replacement.similarity < strength,
                  replacement.heard.lowercased() != replacement.written.lowercased() else { continue }
            let key = "\(replacement.heard.lowercased())->\(replacement.written.lowercased())"
            if let existing = counts[key] {
                counts[key] = NearMatch(observed: existing.observed, replacement: existing.replacement,
                                        occurrenceCount: existing.occurrenceCount + 1)
            } else {
                order.append(key)
                counts[key] = NearMatch(observed: replacement.heard, replacement: replacement.written,
                                        occurrenceCount: 1)
            }
        }
        return order.compactMap { counts[$0] }
    }
}

// MARK: - 5. STORE EVIDENCE
extension DictationStore {
    /// The evidence of one heard word, read off the main thread. A recording path stands
    /// only when its file is kept, so sound is offered only from a recording that is there.
    public func dictionarySuggestionEvidence(observed: String) throws -> DictionarySuggestionEvidence {
        let meetings = try recentMeetings(limit: nil).map { meeting -> DictionarySuggestionEvidenceSearch.Meeting in
            let kept = meeting.savedRecordingPath.flatMap { path -> String? in
                let trimmed = path.trimmingCharacters(in: .whitespacesAndNewlines)
                return !trimmed.isEmpty && FileManager.default.fileExists(atPath: trimmed) ? trimmed : nil
            }
            return DictionarySuggestionEvidenceSearch.Meeting(
                id: meeting.id, title: meeting.title, startTime: meeting.startTime,
                transcript: meeting.rawTranscript, recordingPath: kept)
        }
        return DictionarySuggestionEvidenceSearch.make(observed: observed, meetings: meetings)
    }

    /// The evidence of several heard words from one read of the library, for the review
    /// queue beside the open suggestion. Words are keyed by the heard form as written.
    public func dictionarySuggestionEvidences(observedWords: [String]) throws -> [String: DictionarySuggestionEvidence] {
        let meetings = try recentMeetings(limit: nil).map { meeting -> DictionarySuggestionEvidenceSearch.Meeting in
            let kept = meeting.savedRecordingPath.flatMap { path -> String? in
                let trimmed = path.trimmingCharacters(in: .whitespacesAndNewlines)
                return !trimmed.isEmpty && FileManager.default.fileExists(atPath: trimmed) ? trimmed : nil
            }
            return DictionarySuggestionEvidenceSearch.Meeting(
                id: meeting.id, title: meeting.title, startTime: meeting.startTime,
                transcript: meeting.rawTranscript, recordingPath: kept)
        }
        var result: [String: DictionarySuggestionEvidence] = [:]
        for word in observedWords where result[word] == nil {
            result[word] = DictionarySuggestionEvidenceSearch.make(observed: word, meetings: meetings)
        }
        return result
    }
}
