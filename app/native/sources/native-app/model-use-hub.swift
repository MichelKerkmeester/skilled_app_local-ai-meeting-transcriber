// ───────────────────────────────────────────────────────────────
// MODULE: Model Use Hub
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation

/// Connects model work outside the transcription coordinator, such as a summary or chat reply
/// on a shared Gemma engine, to the idle keeper that owns the release countdown.
final class ModelUseHub: @unchecked Sendable {
    static let shared = ModelUseHub()

    private let lock = NSLock()
    private var keeper: ModelIdleKeeper?

    func attach(_ keeper: ModelIdleKeeper) {
        lock.lock()
        self.keeper = keeper
        lock.unlock()
    }

    private var currentKeeper: ModelIdleKeeper? {
        lock.lock()
        defer { lock.unlock() }
        return keeper
    }

    func beginUse() async -> ModelIdleKeeper? {
        guard let keeper = currentKeeper else { return nil }
        await keeper.beginUse()
        return keeper
    }

    func endUse(_ keeper: ModelIdleKeeper?) async {
        await keeper?.endUse()
    }

    func use<T>(_ operation: () async throws -> T) async throws -> T {
        let keeper = await beginUse()
        do {
            let value = try await operation()
            await endUse(keeper)
            return value
        } catch {
            await endUse(keeper)
            throw error
        }
    }
}
