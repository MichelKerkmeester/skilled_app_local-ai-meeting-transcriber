// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Shortcuts Error
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppIntents

@available(macOS 13.0, *)
enum TranscriberShortcutsError: Swift.Error, CustomLocalizedStringResourceConvertible {
    case noDictations
    case noMeetings
    case notRunning

    var localizedStringResource: LocalizedStringResource {
        switch self {
        case .noDictations: return "transcriber has no dictations yet."
        case .noMeetings: return "transcriber has no meetings yet."
        case .notRunning: return "transcriber isn't running. Open transcriber and try again."
        }
    }
}
