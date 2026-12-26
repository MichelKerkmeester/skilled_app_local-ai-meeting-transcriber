// ───────────────────────────────────────────────────────────────
// MODULE: Shortcuts Commit Store
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Observation

/// One shortcut save a person asked for, still landing. It stands in the
/// controller, past the settings page that started it.
struct ShortcutPendingCommit: Equatable {
    let id = UUID()
    let target: ShortcutAssignment
    let config: HotkeyConfig

    static func == (lhs: Self, rhs: Self) -> Bool { lhs.id == rhs.id }
}

/// Holds the one shortcut save in flight. A save asked for lands even when
/// the settings page leaves, and no second save starts before it lands, so
/// two saves never race with the later finisher winning.
@MainActor @Observable
final class ShortcutCommitStore {
    private(set) var pending: ShortcutPendingCommit?

    /// Takes the one save slot, or nil while a save is still landing.
    func begin(target: ShortcutAssignment, config: HotkeyConfig) -> ShortcutPendingCommit? {
        guard pending == nil else { return nil }
        let commit = ShortcutPendingCommit(target: target, config: config)
        pending = commit
        return commit
    }

    /// Frees the save slot of one landing save. A save outside the pending
    /// slot frees nothing.
    func finish(_ commit: ShortcutPendingCommit) {
        if pending == commit { pending = nil }
    }

    /// Runs one handed-in save step. The pending commit stands until the step
    /// answers, and only then frees its slot.
    func run(_ commit: ShortcutPendingCommit, step: @escaping @MainActor () async -> Void) async {
        defer { finish(commit) }
        await step()
    }
}
