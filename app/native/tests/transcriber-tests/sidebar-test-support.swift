// ───────────────────────────────────────────────────────────────
// MODULE: Sidebar Test Support
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
@testable import TranscriberApp

/// Preferences of its own for one sidebar model, so no test reads or writes the operator's.
func makeSidebarStore() -> UserDefaults {
    let suite = "sidebar-test-\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defaults.removePersistentDomain(forName: suite)
    return defaults
}

func makeSidebarPresentation(
    mode: DashboardSidebarMode = .regular,
    isWideCollapsed: Bool = false,
    isOverlayOpen: Bool = false
) -> DashboardSidebarPresentation {
    DashboardSidebarPresentation(
        mode: mode,
        isWideCollapsed: isWideCollapsed,
        isOverlayOpen: isOverlayOpen,
        store: makeSidebarStore()
    )
}
