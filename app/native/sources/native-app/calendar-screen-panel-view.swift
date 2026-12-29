// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Panel View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

/// The right panel. The shell gives it its width, its ground and its resize edge, and this view
/// draws what `context.model.panelContent` names. Empty until the panel is built.
struct CalendarScreenPanelView: View {
    let context: CalendarScreenContext

    var body: some View {
        Color.clear
    }
}
