// ───────────────────────────────────────────────────────────────
// MODULE: Dictionary Sentences
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The sentences of one word, read from the stored transcripts at the time they are shown, since
// the record keeps the place of a correction and never its text.
// MARK: - 1. IMPORTS
import Foundation

// MARK: - 2. SENTENCE
public struct DictionarySentence: Equatable, Identifiable, Sendable {
    /// One transcript line around the written word, so a view can mark the word and strike the
    /// spelling that stood there.
    public struct Line: Equatable, Sendable {
        public let before: String
        public let written: String
        public let after: String
        public let heard: String

        public var text: String { before + written + after }
        public var heardText: String { before + heard + after }

        public init(before: String, written: String, after: String, heard: String) {
            self.before = before
            self.written = written
            self.after = after
            self.heard = heard
        }
    }

    public let meetingID: Int64
    public let title: String
    public let startTime: String
    /// Nil when the meeting has no line times, so only its title can be shown.
    public let line: Line?
    public let index: Int

    public var id: String { "\(meetingID)-\(index)" }

    public init(meetingID: Int64, title: String, startTime: String, line: Line?, index: Int = 0) {
        self.meetingID = meetingID
        self.title = title
        self.startTime = startTime
        self.line = line
        self.index = index
    }
}

// MARK: - 3. SENTENCES
public enum DictionarySentences {
    public static let limit = 5
    /// How many rows are read to fill the sentences, since edited lines drop out.
    public static let recordLimit = 60

    public struct Meeting: Equatable, Sendable {
        public let title: String
        public let startTime: String
        public let transcript: String

        public init(title: String, startTime: String, transcript: String) {
            self.title = title
            self.startTime = startTime
            self.transcript = transcript
        }
    }

    /// Up to `limit` sentences, newest meeting first. A row whose line no longer holds the
    /// written word is left out, because the person has changed that sentence.
    public static func make(_ records: [DictionaryCorrectionRecord], meetings: [Int64: Meeting]) -> [DictionarySentence] {
        let ordered = records.enumerated().sorted { a, b in
            let x = meetings[a.element.sourceID]?.startTime ?? "", y = meetings[b.element.sourceID]?.startTime ?? ""
            return x == y ? a.offset < b.offset : x > y
        }.map(\.element)
        var result: [DictionarySentence] = []
        var usedLines = Set<String>()
        var untimed = Set<Int64>()
        var linesByMeeting: [Int64: [(time: String, body: String)]] = [:]
        for record in ordered {
            guard result.count < limit else { break }
            guard let meeting = meetings[record.sourceID] else { continue }
            guard let time = record.lineTime else {
                if untimed.insert(record.sourceID).inserted {
                    result.append(DictionarySentence(meetingID: record.sourceID, title: meeting.title,
                                                     startTime: meeting.startTime, line: nil, index: result.count))
                }
                continue
            }
            let lines = linesByMeeting[record.sourceID] ?? timedLines(meeting.transcript)
            linesByMeeting[record.sourceID] = lines
            for (position, line) in lines.enumerated() where line.time == time {
                let key = "\(record.sourceID)-\(position)"
                guard !usedLines.contains(key),
                      let range = line.body.range(of: record.written, options: .caseInsensitive) else { continue }
                usedLines.insert(key)
                result.append(DictionarySentence(
                    meetingID: record.sourceID, title: meeting.title, startTime: meeting.startTime,
                    line: DictionarySentence.Line(before: String(line.body[..<range.lowerBound]),
                                                  written: String(line.body[range]),
                                                  after: String(line.body[range.upperBound...]),
                                                  heard: record.heard),
                    index: result.count))
                break
            }
        }
        return result
    }

    private static func timedLines(_ transcript: String) -> [(time: String, body: String)] {
        transcript.split(separator: "\n").compactMap { line in
            let (prefix, body) = MeetingTranscriptDictionary.splitSpeakerPrefix(line)
            guard let open = prefix.firstIndex(of: "["), let close = prefix.firstIndex(of: "]"), open < close else { return nil }
            return (String(prefix[prefix.index(after: open)..<close]), String(body))
        }
    }
}

extension DictationStore {
    /// The sentences of some words, read off the main thread by the pane.
    public func dictionarySentences(wordIDs: [UUID]) throws -> [DictionarySentence] {
        let records = try dictionaryMeetingCorrections(wordIDs: wordIDs, limit: DictionarySentences.recordLimit)
        var meetings: [Int64: DictionarySentences.Meeting] = [:]
        for id in Set(records.map(\.sourceID)) {
            guard let meeting = try meeting(id: id) else { continue }
            meetings[id] = DictionarySentences.Meeting(title: meeting.title, startTime: meeting.startTime,
                                                       transcript: meeting.rawTranscript)
        }
        return DictionarySentences.make(records, meetings: meetings)
    }
}
