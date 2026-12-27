// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Layer
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
//
// Section Index:
// 1. VIEW LAYERS       2. WINDOW LEVELS
// ───────────────────────────────────────────────────────────────

import AppKit
import SwiftUI

// ═══════════════════════════════════════════════════════════════
// MARK: - 1. VIEW LAYERS - Which view stands over its neighbours
// ═══════════════════════════════════════════════════════════════
/// The stacking order of one view over its neighbours in the same parent. A surface that
/// stands over the page takes `panel`, and a message that stands over every panel takes
/// `toast`.
enum TranscriberLayer: Double, CaseIterable, Equatable, Sendable {
    /// A part raised over the row or card beside it.
    case raised = 1
    /// A sheet or overlay covering the page under it.
    case cover = 2
    /// A panel in front of the page and its scaffolding.
    case panel = 100
    /// A tour invitation or notice in front of every panel.
    case toast = 101

    /// The offset a SwiftUI stack reads.
    var zIndex: Double { rawValue }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - 2. WINDOW LEVELS - AppKit levels for panels over the main window
// ═══════════════════════════════════════════════════════════════
/// The level of a window that floats over the main window. Each case carries the level a
/// surface of that kind sets itself, so floating windows stack in one named order.
enum TranscriberWindowLevel: CaseIterable, Equatable, Sendable {
    /// A floating panel or popover over the main window.
    case floating
    /// A guide that stands one step above a floating panel.
    case guide
    /// A surface that stands with the menu bar surfaces.
    case status
    /// A menu panel over every other window.
    case menu
    /// The veil over the main window for a full screen notice.
    case veil
    /// A notice that stands over system windows.
    case notice

    /// The AppKit level of the surface.
    var level: NSWindow.Level {
        switch self {
        case .floating: return .floating
        case .guide: return NSWindow.Level(rawValue: NSWindow.Level.floating.rawValue + 1)
        case .status: return .statusBar
        case .menu: return .popUpMenu
        case .veil: return NSWindow.Level(rawValue: NSWindow.Level.mainMenu.rawValue + 1)
        case .notice: return .screenSaver
        }
    }
}
