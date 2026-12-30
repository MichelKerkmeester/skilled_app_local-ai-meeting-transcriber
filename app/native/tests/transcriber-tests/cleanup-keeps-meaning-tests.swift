// ───────────────────────────────────────────────────────────────
// MODULE: Cleanup Keeps Meaning Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Testing
@testable import TranscriberApp

/// Spacing repair after the speech model may join a mark to its word, never two words.
@Suite("Cleanup keeps dotted names")
struct CleanupKeepsMeaningTests {
    @Test("a name that starts with a full stop stays its own word")
    func keepsDottedNames() {
        #expect(TranscriptionEngineArtifactsFilter.apply("Put it in the .env file of the .NET app .")
                == "Put it in the .env file of the .NET app.")
    }
}
