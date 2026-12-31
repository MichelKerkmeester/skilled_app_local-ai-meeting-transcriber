// ───────────────────────────────────────────────────────────────
// MODULE: Google Calendar Auth Manager
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import TranscriberCore
import AppKit
import Foundation
import Network

enum GoogleCalendarAuthError: Error, LocalizedError {
    case notAuthenticated
    case notAvailable
    case callbackTimeout
    case callbackMissingCode
    case callbackStateMismatch
    case tokenExchangeFailed(String)
    case refreshFailed(String)
    case portInUse

    var errorDescription: String? {
        switch self {
        case .notAuthenticated: return "Not signed in to Google Calendar"
        case .notAvailable: return "Google Calendar credentials not configured"
        case .callbackTimeout: return "Sign-in timed out — no response from browser"
        case .callbackMissingCode: return "OAuth callback missing authorization code"
        case .callbackStateMismatch: return "OAuth state mismatch — possible CSRF attack"
        case .tokenExchangeFailed(let msg): return "Token exchange failed: \(msg)"
        case .refreshFailed(let msg): return "Token refresh failed: \(msg)"
        case .portInUse: return "Another app uses port 1456, which the sign-in needs. Quit that app and try again."
        }
    }
}

@MainActor
final class GoogleCalendarAuthManager {
    static let shared = GoogleCalendarAuthManager()

    private static let authURL = "https://accounts.google.com/o/oauth2/v2/auth"
    private static let tokenURL = "https://oauth2.googleapis.com/token"
    private static let redirectURI = "http://127.0.0.1:1456/auth/callback"
    static let readScope = "https://www.googleapis.com/auth/calendar.events.readonly"
    static let writeScope = "https://www.googleapis.com/auth/calendar.events"
    /// Google opens the list of calendars to neither event scope, and every read starts at that list.
    static let listScope = "https://www.googleapis.com/auth/calendar.calendarlist.readonly"
    private static let callbackTimeoutSeconds: TimeInterval = 300

    /// The scopes a sign-in asks for. The write scope joins only when the account consented to
    /// editing; an ordinary read-only sign-in never requests it.
    static func scope(editing: Bool) -> String {
        editing ? "\(listScope) \(readScope) \(writeScope)" : "\(listScope) \(readScope)"
    }

    private let credentials: GoogleCalendarCredentials?

    private let tokenStorage: CredentialFileMigration

    private let port: NWEndpoint.Port
    private let openBrowser: @MainActor (URL) -> Void

    init(supportDirectory: URL = AppIdentity.supportDirectoryURL, vault: (any CredentialVault)? = nil,
         credentials: GoogleCalendarCredentials? = GoogleCalendarCredentials.load(), port: NWEndpoint.Port = 1456,
         openBrowser: @escaping @MainActor (URL) -> Void = { NSWorkspace.shared.open($0) }) {
        self.credentials = credentials
        self.port = port
        self.openBrowser = openBrowser
        tokenStorage = .init(legacyURL: supportDirectory.appendingPathComponent("google-calendar-auth.json"),
                             account: "google-calendar-auth", vault: vault ?? KeychainCredentialVault(supportDirectory: supportDirectory))
    }

    // MARK: - 1. PUBLIC API

    /// Whether Google Calendar credentials are configured (feature available)
    var isAvailable: Bool { credentials != nil }

    /// Whether the Google OAuth app has passed verification review
    var isVerified: Bool { credentials?.verified ?? false }

    /// Whether the user has completed OAuth and has tokens
    var isAuthenticated: Bool {
        tokenRead(key: "access_token") != nil
    }

    static func accepts(_ scope: String?, editing: Bool) -> Bool {
        let grants = Set((scope ?? "").split(separator: " ").map(String.init))
        return grants.contains(writeScope) || (!editing && grants.contains(readScope))
    }

    static func matches(_ primary: String?, expected: String?) -> Bool {
        guard let primary, !primary.isEmpty else { return false }
        return expected == nil || primary.lowercased() == expected?.lowercased()
    }

    private var signingIn = false
    /// Ends the attempt that still waits for its browser page. Nil once Google has answered.
    private var endWaitingAttempt: (() -> Void)?

    /// Validate the tentative token before replacing the one working Google session. A new click
    /// takes the place of an attempt whose browser page was never finished, and that attempt ends
    /// with a `CancellationError`, which is no failure to show.
    func signIn(editing: Bool = false, expected: String? = nil) async throws -> String {
        guard let credentials else { throw GoogleCalendarAuthError.notAvailable }
        while signingIn {
            guard let endWaitingAttempt else { throw CancellationError() }
            endWaitingAttempt()
            try await Task.sleep(for: .milliseconds(20))
        }
        signingIn = true
        defer { signingIn = false }
        let proof = try MicrosoftPKCE.generate()
        let code = try await startCallbackServerAndOpenBrowser(
            codeChallenge: proof.challenge, expectedState: proof.state,
            clientId: credentials.clientId, editing: editing)
        var tokens = try await exchangeCodeForTokens(
            code: code, codeVerifier: proof.verifier, credentials: credentials)
        guard Self.accepts(tokens.scope, editing: editing) else {
            throw GoogleCalendarAuthError.notAuthenticated
        }
        let calendars = try await GoogleCalendarClient().fetchCalendarList(candidate: tokens.accessToken)
        guard let primary = calendars.first(where: \.isPrimary)?.id, Self.matches(primary, expected: expected) else {
            throw GoogleCalendarAuthError.notAuthenticated
        }
        tokens.primary = primary
        try saveTokens(tokens)
        return primary
    }

    func signOut() throws {
        try tokenStorage.delete()
    }

    func validAccessToken(forceRefresh: Bool = false, editing: Bool = false, expected: String? = nil) async throws -> String {
        guard let credentials else { throw GoogleCalendarAuthError.notAvailable }
        guard let accessToken = tokenRead(key: "access_token"),
              let expires = tokenRead(key: "expires_at").flatMap(Double.init) else {
            throw GoogleCalendarAuthError.notAuthenticated
        }
        let primary = tokenRead(key: "primary")
        let scope = tokenRead(key: "scope")
        if expected != nil && !Self.matches(primary, expected: expected) ||
            editing && !Self.accepts(scope, editing: true) {
            throw GoogleCalendarAuthError.notAuthenticated
        }
        if !forceRefresh, expires > Date().addingTimeInterval(30).timeIntervalSince1970 * 1000 {
            return accessToken
        }
        guard let refresh = tokenRead(key: "refresh_token") else { throw GoogleCalendarAuthError.notAuthenticated }
        var tokens = try await refreshAccessToken(refreshToken: refresh, credentials: credentials)
        // Do not overwrite a newer sign-in or a sign-out while refresh was in flight.
        guard tokenRead(key: "access_token") == accessToken, tokenRead(key: "refresh_token") == refresh else {
            throw GoogleCalendarAuthError.notAuthenticated
        }
        tokens.primary = primary
        tokens.scope = tokens.scope ?? scope
        try saveTokens(tokens)
        if editing && !Self.accepts(tokens.scope, editing: true) { throw GoogleCalendarAuthError.notAuthenticated }
        return tokens.accessToken
    }

    // MARK: - 3. OAUTH FLOW

    private func buildAuthorizationURL(codeChallenge: String, state: String, clientId: String, editing: Bool) -> URL? {
        var components = URLComponents(string: Self.authURL)!
        components.queryItems = [
            URLQueryItem(name: "client_id", value: clientId),
            URLQueryItem(name: "redirect_uri", value: Self.redirectURI),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "scope", value: Self.scope(editing: editing)),
            URLQueryItem(name: "state", value: state),
            URLQueryItem(name: "code_challenge", value: codeChallenge),
            URLQueryItem(name: "code_challenge_method", value: "S256"),
            URLQueryItem(name: "access_type", value: "offline"),
            URLQueryItem(name: "prompt", value: "consent"),
        ]
        return components.url
    }

    private func startCallbackServerAndOpenBrowser(codeChallenge: String, expectedState: String, clientId: String, editing: Bool) async throws -> String {
        defer { endWaitingAttempt = nil }
        return try await withCheckedThrowingContinuation { continuation in
            let params = NWParameters.tcp
            params.requiredLocalEndpoint = NWEndpoint.hostPort(host: .ipv4(.loopback), port: port)

            guard let listener = try? NWListener(using: params) else {
                continuation.resume(throwing: GoogleCalendarAuthError.portInUse)
                return
            }
            var resumed = false
            var isReplaced = false

            let timeoutWork = DispatchWorkItem { [weak listener] in
                guard !resumed else { return }
                resumed = true
                listener?.cancel()
                continuation.resume(throwing: GoogleCalendarAuthError.callbackTimeout)
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + Self.callbackTimeoutSeconds,
                execute: timeoutWork
            )
            self.endWaitingAttempt = {
                guard !resumed else { return }
                resumed = true
                isReplaced = true
                timeoutWork.cancel()
                listener.cancel()
            }

            // Pre-build the auth URL on the main actor before entering the closure
            let authURL = self.buildAuthorizationURL(
                codeChallenge: codeChallenge,
                state: expectedState,
                clientId: clientId,
                editing: editing
            )

            listener.stateUpdateHandler = { state in
                switch state {
                case .ready:
                    // Listener is accepting connections — now safe to open browser
                    if let authURL {
                        DispatchQueue.main.async { self.openBrowser(authURL) }
                    }
                case .failed:
                    guard !resumed else { return }
                    resumed = true
                    timeoutWork.cancel()
                    continuation.resume(throwing: GoogleCalendarAuthError.portInUse)
                case .cancelled where isReplaced:
                    // The port is free only now, so the next attempt starts after this.
                    isReplaced = false
                    continuation.resume(throwing: CancellationError())
                default:
                    break
                }
            }

            listener.newConnectionHandler = { connection in
                connection.start(queue: .main)
                connection.receive(minimumIncompleteLength: 1, maximumLength: 8192) { data, _, _, _ in
                    // A browser also opens empty connections and asks for an icon. Only Google's
                    // answer, which carries the state, ends the attempt.
                    guard !resumed, let data, let request = String(data: data, encoding: .utf8),
                          self.extractParam(named: "state", from: request) != nil else {
                        connection.cancel()
                        return
                    }
                    resumed = true
                    defer {
                        listener.cancel()
                        timeoutWork.cancel()
                    }

                    let code = self.extractParam(named: "code", from: request)
                    let callbackState = self.extractParam(named: "state", from: request)

                    guard callbackState == expectedState else {
                        fputs("[google-cal] OAuth state mismatch — possible CSRF\n", stderr)
                        let errorHtml = """
                        HTTP/1.1 400 Bad Request\r
                        Content-Type: text/html\r
                        Connection: close\r
                        \r
                        <!DOCTYPE html><html><body style="font-family:-apple-system,system-ui;display:flex;justify-content:center;align-items:center;height:100vh;margin:0;background:#1a1a1a;color:#fff"><div style="text-align:center"><h2>Sign-in failed</h2><p>Security validation failed. Please try again.</p></div></body></html>
                        """
                        connection.send(
                            content: errorHtml.data(using: .utf8),
                            completion: .contentProcessed { _ in connection.cancel() }
                        )
                        continuation.resume(throwing: GoogleCalendarAuthError.callbackStateMismatch)
                        return
                    }

                    if let code {
                        let successHtml = """
                        HTTP/1.1 200 OK\r
                        Content-Type: text/html\r
                        Connection: close\r
                        \r
                        <!DOCTYPE html><html><body style="font-family:-apple-system,system-ui;display:flex;justify-content:center;align-items:center;height:100vh;margin:0;background:#1a1a1a;color:#fff"><div style="text-align:center"><h2>Google Calendar connected</h2><p>You can close this window and return to \(AppIdentity.displayName).</p></div></body></html>
                        """
                        connection.send(
                            content: successHtml.data(using: .utf8),
                            completion: .contentProcessed { _ in connection.cancel() }
                        )
                        continuation.resume(returning: code)
                    } else {
                        let deniedHtml = """
                        HTTP/1.1 400 Bad Request\r
                        Content-Type: text/html\r
                        Connection: close\r
                        \r
                        <!DOCTYPE html><html><body style="font-family:-apple-system,system-ui;display:flex;justify-content:center;align-items:center;height:100vh;margin:0;background:#1a1a1a;color:#fff"><div style="text-align:center"><h2>Sign-in failed</h2><p>Access was denied or no authorization code received.</p></div></body></html>
                        """
                        connection.send(
                            content: deniedHtml.data(using: .utf8),
                            completion: .contentProcessed { _ in connection.cancel() }
                        )
                        continuation.resume(throwing: GoogleCalendarAuthError.callbackMissingCode)
                    }
                }
            }

            listener.start(queue: .main)
        }
    }

    private func extractParam(named name: String, from httpRequest: String) -> String? {
        guard let pathLine = httpRequest.split(separator: "\r\n").first ?? httpRequest.split(separator: "\n").first,
              let pathPart = pathLine.split(separator: " ").dropFirst().first else {
            return nil
        }
        guard let components = URLComponents(string: String(pathPart)) else { return nil }
        return components.queryItems?.first(where: { $0.name == name })?.value
    }

    // MARK: - 4. TOKEN EXCHANGE

    private struct TokenResponse {
        let accessToken: String
        let refreshToken: String
        let expiresAtMs: Double
        var scope: String?
        var primary: String?
    }

    private func exchangeCodeForTokens(
        code: String,
        codeVerifier: String,
        credentials: GoogleCalendarCredentials
    ) async throws -> TokenResponse {
        let body: [String: String] = [
            "grant_type": "authorization_code",
            "client_id": credentials.clientId,
            "client_secret": credentials.clientSecret,
            "code": code,
            "redirect_uri": Self.redirectURI,
            "code_verifier": codeVerifier,
        ]

        var request = URLRequest(url: URL(string: Self.tokenURL)!)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = MicrosoftCalendarAuth.formBody(body)

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            let errorBody = String(data: data, encoding: .utf8) ?? "unknown error"
            throw GoogleCalendarAuthError.tokenExchangeFailed(errorBody)
        }

        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let accessToken = json["access_token"] as? String else {
            throw GoogleCalendarAuthError.tokenExchangeFailed("missing access_token in response")
        }

        guard let refreshToken = json["refresh_token"] as? String, !refreshToken.isEmpty else {
            throw GoogleCalendarAuthError.tokenExchangeFailed(
                "No refresh token received. Ensure access_type=offline and prompt=consent are set, " +
                "or revoke access at https://myaccount.google.com/permissions and try again."
            )
        }
        let expiresIn = json["expires_in"] as? Double ?? 3600
        let expiresAtMs = (Date().timeIntervalSince1970 + expiresIn) * 1000.0

        return TokenResponse(accessToken: accessToken, refreshToken: refreshToken, expiresAtMs: expiresAtMs, scope: json["scope"] as? String)
    }

    private func refreshAccessToken(
        refreshToken: String,
        credentials: GoogleCalendarCredentials
    ) async throws -> TokenResponse {
        let body: [String: String] = [
            "grant_type": "refresh_token",
            "client_id": credentials.clientId,
            "client_secret": credentials.clientSecret,
            "refresh_token": refreshToken,
        ]

        var request = URLRequest(url: URL(string: Self.tokenURL)!)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = MicrosoftCalendarAuth.formBody(body)

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            let errorBody = String(data: data, encoding: .utf8) ?? "unknown error"
            if let httpResponse = response as? HTTPURLResponse,
               (httpResponse.statusCode == 400 || httpResponse.statusCode == 401),
               errorBody.contains("invalid_grant") {
                throw GoogleCalendarAuthError.notAuthenticated
            }
            throw GoogleCalendarAuthError.refreshFailed(errorBody)
        }

        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let accessToken = json["access_token"] as? String else {
            throw GoogleCalendarAuthError.refreshFailed("missing access_token in refresh response")
        }

        // Google may or may not return a new refresh token
        let newRefreshToken = json["refresh_token"] as? String ?? refreshToken
        let expiresIn = json["expires_in"] as? Double ?? 3600
        let expiresAtMs = (Date().timeIntervalSince1970 + expiresIn) * 1000.0

        return TokenResponse(accessToken: accessToken, refreshToken: newRefreshToken, expiresAtMs: expiresAtMs, scope: json["scope"] as? String)
    }

    // MARK: - 5. KEYCHAIN TOKEN STORAGE WITH VERIFIED LEGACY-FILE MIGRATION

    private func saveTokens(_ tokens: TokenResponse) throws {
        var dict: [String: String] = [
            "access_token": tokens.accessToken,
            "refresh_token": tokens.refreshToken,
            "expires_at": String(format: "%.0f", tokens.expiresAtMs),
        ]
        dict["scope"] = tokens.scope
        dict["primary"] = tokens.primary
        try tokenStorage.save(JSONSerialization.data(withJSONObject: dict))
    }

    private func tokenRead(key: String) -> String? {
        guard let data = try? tokenStorage.load(validating: { data in
            guard let dict = try JSONSerialization.jsonObject(with: data) as? [String: String],
                  dict["access_token"]?.isEmpty == false else { throw CredentialVaultError.verificationFailed }
        }),
              let dict = try? JSONSerialization.jsonObject(with: data) as? [String: String] else { return nil }
        return dict[key]
    }


}
