// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Column View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

/// The calendar column left of the grid, 240 points wide and as high as the page. A narrow
/// window shows it over the grid instead. Empty until the column is built.
struct CalendarScreenColumnView: View {
    let context: CalendarScreenContext

    var body: some View {
        Color.clear
    }
}

/// The month picker the title opens while the column is folded. Empty until the column is built.
struct CalendarScreenTitlePickerView: View {
    let context: CalendarScreenContext

    var body: some View {
        EmptyView()
    }
}
