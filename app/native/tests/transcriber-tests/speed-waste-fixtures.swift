// ───────────────────────────────────────────────────────────────
// MODULE: Speed Waste Fixtures
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Invented inputs shared by the cost tests and the budget steps that time them.
import FluidAudio
import Foundation
import ZIPFoundation
@testable import TranscriberApp
import TranscriberCore

enum SpeedFixtures {
    /// A Granola export of invented meetings, packed as one ZIP.
    static func granolaZip(meetings: Int, at url: URL) throws {
        var csv = "document_id,user_email,document_title,workspace_name,document_created,summary,notes,transcript\n"
        let line = String(repeating: "An invented sentence about the agenda. ", count: 24)
        for index in 0..<meetings {
            csv += String(format: "00000000-0000-0000-0000-%012d", index)
                + ",owner@example.test,Invented \(index),Team,2026-03-01T10:00:00Z,## Summary,,\"\(line)\"\n"
        }
        let data = Data(csv.utf8)
        let archive = try Archive(accessMode: .create)
        try archive.addEntry(with: "export.csv", type: .file, uncompressedSize: Int64(data.count),
                             compressionMethod: .deflate) { position, size in
            data.subdata(in: Int(position)..<Int(position) + size)
        }
        guard let zipped = archive.data else { throw CocoaError(.fileWriteUnknown) }
        try zipped.write(to: url)
    }

    /// An hour in one room: two-second turns that alternate between two voices.
    static func turns(_ count: Int) -> [SpeechSegment] {
        (0..<count).map {
            SpeechSegment(start: Double($0) * 2, end: Double($0) * 2 + 2, text: "Invented sentence number \($0).")
        }
    }

    static func voices(_ count: Int) -> [TimedSpeakerSegment] {
        (0..<count).map {
            TimedSpeakerSegment(speakerId: $0 % 2 == 0 ? "a" : "b", embedding: [], startTimeSeconds: Float($0) * 2,
                                endTimeSeconds: Float($0) * 2 + 2, qualityScore: 1)
        }
    }

    static func digest(_ text: String) -> String {
        var value: UInt64 = 0xcbf2_9ce4_8422_2325
        for byte in text.utf8 { value = (value ^ UInt64(byte)) &* 0x100_0000_01b3 }
        return String(value, radix: 16)
    }
}
