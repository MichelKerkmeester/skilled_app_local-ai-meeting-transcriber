// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Capture Status
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// MARK: - 1. IMPORTS
import AVFoundation
import CoreGraphics
import Foundation

// MARK: - 2. SYSTEM AUDIO STATE
/// Where the call side of a recording stands. The microphone never waits for it.
enum MeetingSystemAudioState: Equatable, Sendable {
    /// The meeting records the room only.
    case notUsed
    /// Asked for and not there yet.
    case starting
    case joined
    /// It runs, but gives no sound and macOS does not say whether it may hear any.
    case silent
    /// macOS refused it or the device failed.
    case unavailable

    /// The person can do something about it.
    var canRetry: Bool { self == .silent || self == .unavailable }
}

// MARK: - 3. CAPTURE STATUS
/// What a capture waits for, as the page and the floating pill read it.
struct MeetingCaptureStatus: Equatable, Sendable {
    var systemAudio: MeetingSystemAudioState = .notUsed
    /// macOS shows a question the person has to answer before a source can start.
    var isQuestionOpen = false
    /// What macOS last said about hearing other apps.
    var systemAudioAccess: SystemAudioAccess = .unknown

    /// The person can act on a call side that macOS did not allow. A device that fails while it is
    /// allowed is no matter of permission.
    var needsSystemAudioPermission: Bool { systemAudio.canRetry && systemAudioAccess != .allowed }
}

// MARK: - 4. PERMISSION QUESTIONS
enum MeetingPermissionQuestion {
    /// The process that draws the permission questions of macOS.
    private static let questionOwner = "UserNotificationCenter"

    /// Whether macOS shows a question now. The one for system audio comes up while its tap starts,
    /// and Core Audio gives up on that start after 30 seconds, answered or not. The window list
    /// names the owner of a window without any permission.
    static func isOpen() -> Bool {
        let windows = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID)
        return isOpen(windows: windows as? [[String: Any]] ?? [])
    }

    static func isOpen(windows: [[String: Any]]) -> Bool {
        windows.contains { $0[kCGWindowOwnerName as String] as? String == questionOwner }
    }

    /// Asks for the microphone when nobody answered yet and waits for the answer, however long it
    /// takes. Returns whether the microphone may be used.
    static func answerMicrophone(
        status: AVAuthorizationStatus = AVCaptureDevice.authorizationStatus(for: .audio),
        onAsk: () -> Void,
        ask: () async -> Bool = { await AVCaptureDevice.requestAccess(for: .audio) }
    ) async -> Bool {
        switch status {
        case .authorized: return true
        case .notDetermined:
            onAsk()
            return await ask()
        default: return false
        }
    }
}

// MARK: - 5. START ERRORS
enum MeetingStartError: LocalizedError {
    case microphoneRefused

    var errorDescription: String? {
        MeetingCopy.Start.microphoneRefusedMessage(AppIdentity.displayName)
    }
}

// MARK: - 6. FAILED START
/// A start that did not become a recording, kept until the next start or until it is dismissed.
struct MeetingStartFailure: Equatable {
    /// The meeting whose page shows it: a resumed meeting or a new one that holds notes.
    /// Nil when nothing was kept, and then the Meetings page shows it.
    var meetingID: Int64?
    let cause: String
    /// What else the error says, such as how to mend a model.
    var nextStep: String? = nil
    /// macOS refuses the microphone, so another try alone meets the same refusal.
    var needsMicrophonePermission = false
    /// False while the audio device still lets go of the failed capture.
    var canRetry = true
}
