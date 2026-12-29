// ───────────────────────────────────────────────────────────────
// MODULE: Live Transcript Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import TranscriberCore

/// The words the live transcript says, grouped by the surface that speaks them.
enum LiveTranscriptCopy {
    /// Words that more than one live transcript surface says with one meaning.
    enum Shared {
        static let copy = "Copy"
        static let copied = "Copied"
        static let copyTranscript = "Copy transcript"
        static let live = "Live"
        static let paused = "Paused"
        static let liveTranscriptTitle = "Live transcript"
        static let pauseMeeting = "Pause meeting"
        static let resumeMeeting = "Resume meeting"
        static let stopMeetingRecording = "Stop meeting recording"
        static let openMeetingNotes = "Open meeting notes"
    }

    /// The text that a copy of the live transcript carries.
    enum Content {
        /// Whether the text holds anything a copy keeps. It stops at the first visible scalar instead
        /// of trimming and copying a long transcript just to learn that it is not empty.
        static func hasVisibleText(_ text: String) -> Bool {
            text.unicodeScalars.contains { !CharacterSet.whitespacesAndNewlines.contains($0) }
        }

        /// Whether a copy would be empty, checked without building the copied text.
        static func isEmpty(transcript: String, partialYou: String, partialOthers: String) -> Bool {
            !hasVisibleText(transcript) && !hasVisibleText(partialYou) && !hasVisibleText(partialOthers)
        }

        static func text(transcript: String, partialYou: String, partialOthers: String, scope: String = "") -> String {
            PerformanceCounters.count(.liveCopyTextBuilds, scope: scope)
            var sections: [String] = []
            let committed = transcript.trimmingCharacters(in: .whitespacesAndNewlines)
            if !committed.isEmpty {
                sections.append(committed)
            }
            let others = partialOthers.trimmingCharacters(in: .whitespacesAndNewlines)
            if !others.isEmpty {
                sections.append("Others: \(others)")
            }
            let you = partialYou.trimmingCharacters(in: .whitespacesAndNewlines)
            if !you.isEmpty {
                sections.append("You: \(you)")
            }
            return sections.joined(separator: "\n")
        }
    }

    /// The words of the live transcript pane in the meeting page.
    enum Pane {
        static let followingLive = "Following live"
    }

    /// The words of the live transcript view and its bubbles.
    enum View {
        static let partialDots = "\u{2022}\u{2022}\u{2022}"
        static let liveGuessHelp = "Live guess. The saved transcript is named after the meeting ends."
        static let waitingForSpeech = "Waiting for speech…"
        static let newMessages = "New messages"

        static func provisionalTitle(_ name: String) -> String { "\(name) (provisional)" }
    }

    /// The words of the floating meeting transcript panel.
    enum Panel {
        static let hideLiveTranscript = "Hide live transcript"
    }

    /// The words the floating meeting recorder says.
    enum Recorder {
        static let pause = "Pause"
        static let resume = "Resume"
        static let stop = "Stop"
        static let open = "Open"
        static let mark = "Mark"
        static let note = "Note"
        static let recording = "Recording"
        static let paused = LiveTranscriptCopy.Shared.paused
        static let starting = "Starting meeting"
        static let notePlaceholder = "Add a note, then press Return"
        static let noteFailed = "Could not save the note"
        static let lineLabel = "Meeting recording"
        static let pauseLabel = LiveTranscriptCopy.Shared.pauseMeeting
        static let resumeLabel = LiveTranscriptCopy.Shared.resumeMeeting
        static let stopLabel = LiveTranscriptCopy.Shared.stopMeetingRecording
        static let markLabel = "Mark this moment"
        static let noteLabel = "Add note"
        static let openLabel = LiveTranscriptCopy.Shared.openMeetingNotes
        static let discardTitle = "Stop and discard recording…"
        static let defaultTitle = "Meeting"
        static let hideWindow = "Hide recording window"
        static let showWindow = "Show recording window"
        static let keepShown = "Keep shown"
        static let showTranscript = "Show transcript"
        static let hiddenLabel = "Recording window, hidden"

        static func spokenLine(time: String) -> String {
            time.isEmpty ? lineLabel : "\(lineLabel), \(time)"
        }
    }
}
