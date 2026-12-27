// ───────────────────────────────────────────────────────────────
// MODULE: Recording Indicator Palette
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
//
// Section Index:
// 1. LIVE COLOR
// ───────────────────────────────────────────────────────────────

import AppKit
import SwiftUI

// ═══════════════════════════════════════════════════════════════
// MARK: - 1. LIVE COLOR - The one live color of the recording indicator
// ═══════════════════════════════════════════════════════════════
/// The notch is always black (it surrounds camera hardware). Its live activity takes the one
/// live color, coral, so recording and listening read the same on every indicator.
enum RecordingIndicatorPalette {
    static let accentHex = TranscriberTheme.recordingHex

    static var accent: NSColor { NSColor.transcriberHex(accentHex) }
}
