// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Summary Policy Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
@testable import TranscriberApp

@Suite("Meeting summary policy")
struct MeetingSummaryPolicyTests {
    private func may(_ switchOn: Bool, _ kind: MeetingSummaryRequestKind, _ hasWritten: Bool) -> Bool {
        MeetingSummaryPolicy.mayRequestSummary(switchOn: switchOn, kind: kind, hasWrittenSummary: hasWritten)
    }

    @Test("With the switch on every automatic request runs as before")
    func switchOnAsksForEveryAutomaticKind() {
        for kind in [MeetingSummaryRequestKind.stop, .fileImport, .rewrite] {
            #expect(may(true, kind, false))
            #expect(may(true, kind, true))
        }
    }

    @Test("With the switch off a stop asks for no summary")
    func switchOffStopAsksForNothing() {
        #expect(!may(false, .stop, false))
        #expect(!may(false, .stop, true))
    }

    @Test("With the switch off an import asks for no summary")
    func switchOffImportAsksForNothing() {
        #expect(!may(false, .fileImport, false))
        #expect(!may(false, .fileImport, true))
    }

    @Test("With the switch off a rewrite runs only over a written summary")
    func switchOffRewriteNeedsAWrittenSummary() {
        #expect(may(false, .rewrite, true))
        #expect(!may(false, .rewrite, false))
    }

    @Test("A pressed request runs with the switch off")
    func explicitAlwaysAsks() {
        #expect(may(false, .explicit, false))
        #expect(may(false, .explicit, true))
        #expect(may(true, .explicit, false))
    }

    @Test("The switch starts on and changes nothing until a person switches it off")
    func switchDefaultsOn() {
        #expect(AppConfig().writeMeetingSummaryAutomatically)
        #expect(AppConfig().meetingAudioCleanupRetention == .off)
        #expect(AppConfig().meetingAudioCleanupConfirmedRetention == nil)
    }
}
