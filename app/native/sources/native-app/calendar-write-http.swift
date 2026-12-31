// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Write HTTP
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation

/// One write request to a connected account. It tells a clear refusal from an answer that never
/// came, because only the first one leaves the calendar known to be as it was.
@MainActor
struct CalendarWriteHTTP {
    let provider: CalendarProvider
    let transport: CalendarHTTPTransport
    /// Passed true for a fresh token after the service turned the last one down.
    let token: (Bool) async throws -> String
    var headers: [String: String] = [:]

    static func limited(_ status: Int, _ data: Data) -> Bool {
        if status == 429 { return true }
        guard status == 403,
              let json = try? JSONSerialization.jsonObject(with: data) as? CalendarFields,
              let error = json["error"] as? CalendarFields,
              let reasons = error["errors"] as? [CalendarFields] else { return false }
        return reasons.contains { ["rateLimitExceeded", "userRateLimitExceeded"].contains($0["reason"] as? String ?? "") }
    }

    func send(
        _ method: String, _ url: String, body: CalendarFields? = nil, matching tag: String? = nil
    ) async throws -> CalendarHTTPResponse {
        guard let target = URL(string: url) else { throw CalendarWriteError.failed(CalendarCopy.Write.unreadable) }
        var request = URLRequest(url: target)
        request.httpMethod = method
        request.setValue(tag, forHTTPHeaderField: "If-Match")
        if method == "GET" { request.timeoutInterval = CalendarHTTP.readTimeout }
        for (name, value) in headers { request.setValue(value, forHTTPHeaderField: name) }
        if let body {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONSerialization.data(withJSONObject: body, options: [.sortedKeys])
        }
        var response = try await answer(to: request, fresh: false, isRead: method == "GET")
        if response.statusCode == 401 {
            response = try await answer(to: request, fresh: true, isRead: method == "GET")
        }
        if provider == .google {
            for delay in [1, 2] where Self.limited(response.statusCode, response.data) {
                try await Task.sleep(for: .milliseconds(delay * 1000 + Int.random(in: 0...500)))
                response = try await answer(to: request, fresh: false, isRead: method == "GET")
            }
            if response.statusCode == 412 { throw CalendarWriteError.refused(CalendarCopy.Write.changedSince) }
        }
        return response
    }

    private func answer(to request: URLRequest, fresh: Bool, isRead: Bool) async throws -> CalendarHTTPResponse {
        var request = request
        do {
            request.setValue("Bearer \(try await token(fresh))", forHTTPHeaderField: "Authorization")
        } catch {
            throw CalendarWriteError.failed(error.localizedDescription)
        }
        let response: CalendarHTTPResponse
        do {
            response = try await transport(request)
        } catch {
            // A read changes nothing, so a lost one is a plain failure.
            throw isRead
                ? CalendarWriteError.failed(error.localizedDescription)
                : CalendarWriteError.unclear(error.localizedDescription)
        }
        if response.statusCode >= 500 || response.statusCode == 408 || response.statusCode == 0 {
            let reason = message(response)
            throw isRead ? CalendarWriteError.failed(reason) : CalendarWriteError.unclear(reason)
        }
        return response
    }

    func check(_ response: CalendarHTTPResponse) throws {
        guard !(200..<300).contains(response.statusCode) else { return }
        throw CalendarWriteError.failed(CalendarCopy.Write.refused(provider.name, message(response)))
    }

    func object(_ response: CalendarHTTPResponse) throws -> CalendarFields {
        try check(response)
        guard let object = try? JSONSerialization.jsonObject(with: response.data) as? CalendarFields else {
            throw CalendarWriteError.unclear(CalendarCopy.Write.unreadable)
        }
        return object
    }

    /// An unreadable answer to a read is a failure, since a read changes nothing.
    func readObject(_ response: CalendarHTTPResponse) throws -> CalendarFields {
        do {
            return try object(response)
        } catch CalendarWriteError.unclear(let reason) {
            throw CalendarWriteError.failed(reason)
        }
    }

    private func message(_ response: CalendarHTTPResponse) -> String {
        let json = (try? JSONSerialization.jsonObject(with: response.data)) as? CalendarFields
        let error = json?["error"] as? CalendarFields
        // Outlook's own words for this name a rule the person cannot act on.
        if error?["code"] as? String == "ErrorOccurrenceCrossingBoundary" { return CalendarCopy.Write.occurrenceOrder }
        return error?["message"] as? String
            ?? (response.statusCode == 0 ? CalendarCopy.Write.noAnswerToRead : "\(response.statusCode)")
    }

    static func pathEncode(_ value: String) -> String {
        var allowed = CharacterSet.alphanumerics
        allowed.insert(charactersIn: "-._~@")
        return value.addingPercentEncoding(withAllowedCharacters: allowed) ?? value
    }
}
