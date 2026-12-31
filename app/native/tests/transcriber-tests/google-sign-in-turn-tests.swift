// ───────────────────────────────────────────────────────────────
// MODULE: Google Sign-In Turn Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
@testable import TranscriberApp

@Suite("Google sign-in turns", .serialized)
@MainActor
struct GoogleSignInTurnTests {
    /// Fails when an unfinished browser page keeps the port, so that every later click is refused.
    @Test("a second click takes the place of an attempt whose browser page was never finished")
    func secondClick() async throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("google-turn-\(UUID().uuidString)")
        var opened = 0
        let auth = GoogleCalendarAuthManager(
            supportDirectory: folder, vault: TestCredentialVault(),
            credentials: GoogleCalendarCredentials(clientId: "fixture", clientSecret: "fixture", verified: false),
            port: 18_456, openBrowser: { _ in opened += 1 })
        func isOpened(_ count: Int) async throws {
            for _ in 0..<250 where opened < count { try await Task.sleep(for: .milliseconds(20)) }
            try #require(opened == count)
        }
        let first = Task { try await auth.signIn() }
        try await isOpened(1)
        let second = Task { try await auth.signIn() }
        try await isOpened(2)
        await #expect(throws: CancellationError.self) { try await first.value }

        // A browser asks for more than the answer. The attempt waits on.
        _ = try? await URLSession.shared.data(from: URL(string: "http://127.0.0.1:18456/favicon.ico")!)
        _ = try? await URLSession.shared.data(from: URL(string: "http://127.0.0.1:18456/auth/callback?state=wrong&code=x")!)
        do {
            _ = try await second.value
            Issue.record("a wrong state must not sign in")
        } catch GoogleCalendarAuthError.callbackStateMismatch {}
    }
}
