// ───────────────────────────────────────────────────────────────
// MODULE: Dictionary Word Fix
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The checked writing of one word fix over saved meeting transcripts.
// MARK: - 1. IMPORTS
import Foundation
import TranscriberCore

// MARK: - 2. FIX
/// Replaces one heard word in saved meetings. A meeting is written only while its text is
/// still the text the fix read, and its earlier text stands in a copy first, so a fix can
/// always be taken back meeting by meeting.
enum DictionaryWordFixer {
    /// Fixes every meeting that holds the heard word. Meetings whose text changed in
    /// between, or that record or process, stay as they are and stand in the skipped list.
    static func apply(observed: String, replacement: String, databaseURL: URL, supportDirectory: URL) throws -> DictionaryWordFixReport {
        let store = DictationStore(databaseURL: databaseURL)
        let meetings = try store.recentMeetings(limit: nil)
        let evidence = DictionarySuggestionEvidenceSearch.make(observed: observed, meetings: meetings.map { meeting in
            DictionarySuggestionEvidenceSearch.Meeting(id: meeting.id, title: meeting.title,
                                                      startTime: meeting.startTime, transcript: meeting.rawTranscript,
                                                      recordingPath: nil)
        })
        var entries: [DictionaryWordFixReport.Entry] = []
        var skipped: [Int64] = []
        var byID: [Int64: MeetingRecord] = [:]
        for meeting in meetings where byID[meeting.id] == nil {
            byID[meeting.id] = meeting
        }
        for match in evidence.matches {
            guard let meeting = byID[match.meetingID] else { continue }
            let fixed = DictionarySuggestionEvidenceSearch.replacing(
                observed: observed, with: replacement, in: meeting.rawTranscript)
            guard fixed.count > 0, fixed.text != meeting.rawTranscript else { continue }
            // A meeting that records or processes keeps its text and takes no copy.
            guard meeting.status != .recording, meeting.status != .processing else {
                skipped.append(meeting.id)
                continue
            }
            // The copy stands with the earlier text, read back whole, before the meeting changes.
            // A copy that cannot be kept stops this meeting's change and leaves its text as it is.
            do {
                let copy = try MeetingTranscriptRepair.writeBackup(
                    transcript: meeting.rawTranscript, meetingID: meeting.id,
                    supportDirectory: supportDirectory, label: "before-word-fix")
                let kept = try String(contentsOf: copy, encoding: .utf8)
                guard kept == meeting.rawTranscript else {
                    skipped.append(meeting.id)
                    continue
                }
            } catch {
                skipped.append(meeting.id)
                continue
            }
            do {
                try store.updateMeetingTranscript(id: meeting.id, rawTranscript: fixed.text, expected: meeting.rawTranscript)
                entries.append(DictionaryWordFixReport.Entry(
                    meetingID: meeting.id, matchCount: fixed.count,
                    original: meeting.rawTranscript, fixed: fixed.text))
            } catch {
                skipped.append(meeting.id)
            }
        }
        return DictionaryWordFixReport(entries: entries, skippedMeetingIDs: skipped)
    }

    /// Puts the earlier text back in every meeting that still holds the text the fix wrote.
    /// A meeting changed since the fix keeps its newer text.
    static func undo(_ report: DictionaryWordFixReport, databaseURL: URL) throws -> DictionaryWordFixUndoReport {
        let store = DictationStore(databaseURL: databaseURL)
        var restored: [Int64] = []
        var skipped: [Int64] = []
        for entry in report.entries {
            do {
                try store.updateMeetingTranscript(id: entry.meetingID, rawTranscript: entry.original, expected: entry.fixed)
                restored.append(entry.meetingID)
            } catch {
                skipped.append(entry.meetingID)
            }
        }
        return DictionaryWordFixUndoReport(restoredMeetingIDs: restored, skippedMeetingIDs: skipped)
    }
}
