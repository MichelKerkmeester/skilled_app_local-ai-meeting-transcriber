// ───────────────────────────────────────────────────────────────
// MODULE: Today State Shots
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI
@testable import TranscriberApp

@MainActor
enum TodayStateShots {
    typealias Shot = ScreenshotReferenceRenderTests.Shot

    static func screens() -> [Shot] { [] }

    static func components() -> [Shot] { [] }
}
