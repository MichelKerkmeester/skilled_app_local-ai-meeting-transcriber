// ───────────────────────────────────────────────────────────────
// MODULE: System Diarization Failure Log
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import TranscriberCore

// The append follows MeetingHookRunner.writeLog from upstream Transcriber (MIT).
extension MeetingSessionDiagnostics {
    static let systemDiarizationFailureLogName = "meeting-diarization-failures.log"
    private static let maximumFailureLogBytes: UInt64 = 1_048_576
    private static let failureLogQueue = DispatchQueue(label: "com.skilled.transcriber.native.diarization-failure-log")

    /// Appends the reason a system-audio diarization failed to its own log in the support folder.
    /// The diagnostics bundle is written only when its flag file exists, so it would hide the reason by default.
    /// Every remote line is then labelled Others, and this line is the only trace of why.
    static func recordSystemDiarizationFailure(
        _ error: Error,
        directory: URL = AppIdentity.supportDirectoryURL,
        now: Date = Date()
    ) {
        // One log entry is one line, so a multi-line description is flattened before it is written.
        let description = ContentPrivacy.shared
            .logDescription(error)
            .replacingOccurrences(of: "\r\n", with: " ")
            .replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: "\r", with: " ")
        let line = "[\(failureLogTimestamp.string(from: now))] system diarization failed: \(description)\n"
        let fileManager = FileManager.default
        let logURL = directory.appendingPathComponent(systemDiarizationFailureLogName)

        failureLogQueue.sync {
            do {
                try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
                if let size = (try? fileManager.attributesOfItem(atPath: logURL.path)[.size]) as? NSNumber,
                   size.uint64Value > maximumFailureLogBytes {
                    let rotatedURL = directory.appendingPathComponent(systemDiarizationFailureLogName + ".1")
                    if fileManager.fileExists(atPath: rotatedURL.path) {
                        try fileManager.removeItem(at: rotatedURL)
                    }
                    try fileManager.moveItem(at: logURL, to: rotatedURL)
                }
                if !fileManager.fileExists(atPath: logURL.path) {
                    fileManager.createFile(atPath: logURL.path, contents: nil)
                }
                let handle = try FileHandle(forWritingTo: logURL)
                defer { try? handle.close() }
                try handle.seekToEnd()
                try handle.write(contentsOf: Data(line.utf8))
            } catch {
                let reason = ContentPrivacy.shared.logDescription(error)
                fputs("[meeting] diarization failure log write failed: \(reason)\n", stderr)
            }
        }
    }

    private static let failureLogTimestamp: ISO8601DateFormatter = {
        ISO8601DateFormatter()
    }()
}
