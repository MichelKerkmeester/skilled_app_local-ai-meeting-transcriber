// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Summary Policy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation

// MARK: - Request kind
/// Who asks for a summary. The switch decides the automatic kinds. A request a person pressed
/// for, and the command line summarize option, always run because each is its own choice.
enum MeetingSummaryRequestKind: Equatable, Sendable {
    /// A recording stopped. The meeting has no written summary yet.
    case stop
    /// A file was imported. The meeting has no written summary yet.
    case fileImport
    /// A resume, a full pass or a re-transcription writes over the notes as they are.
    case rewrite
    /// A button press, a template choice or the command line option asked for this summary.
    case explicit
}

// MARK: - Policy
/// The one answer every summary request place asks before it sends anything. With the switch
/// off, a stop and an import write no summary, and a rewrite runs only over a summary that
/// already exists, because a stale summary would describe an older transcript while a first
/// summary stays the person's own choice. The title request never asks here, so a new meeting
/// still gets its name either way.
enum MeetingSummaryPolicy {
    static func mayRequestSummary(switchOn: Bool, kind: MeetingSummaryRequestKind, hasWrittenSummary: Bool) -> Bool {
        switch kind {
        case .explicit:
            return true
        case .stop, .fileImport:
            return switchOn
        case .rewrite:
            return switchOn || hasWrittenSummary
        }
    }
}
