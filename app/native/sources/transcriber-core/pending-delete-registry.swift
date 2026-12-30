// ───────────────────────────────────────────────────────────────
// MODULE: Pending Delete Registry
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The meetings that wait to be deleted, per library, so a read that lists meetings for a page
// can leave them out. It is held in memory only. A read leaves them out only when its caller asks: one
// that decides something, such as what to create or which files are unused, must see them.
import Foundation

public enum PendingDeleteRegistry {
    private static let lock = NSLock()
    nonisolated(unsafe) private static var meetings: [String: Set<Int64>] = [:]

    public static func hide(meetings ids: Set<Int64>, databaseURL: URL) {
        lock.lock()
        defer { lock.unlock() }
        meetings[databaseURL.path] = ids.isEmpty ? nil : ids
    }

    /// The part of a WHERE clause that leaves the waiting meetings out, empty when none wait.
    static func excluding(_ column: String, databaseURL: URL, if asked: Bool) -> String {
        lock.lock()
        defer { lock.unlock() }
        guard asked, let ids = meetings[databaseURL.path] else { return "" }
        return " AND \(column) NOT IN (\(ids.sorted().map(String.init).joined(separator: ",")))"
    }
}
