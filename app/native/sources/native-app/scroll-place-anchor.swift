// ───────────────────────────────────────────────────────────────
// MODULE: Scroll Place Anchor
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

/// A place in scrolled content that `ScrollViewProxy.scrollTo` can find. The proxy reads where
/// layout puts a view and ignores `.offset` and `.position`, so a view drawn at its place that
/// way answers with the start of the content. Clear room before the anchor puts it there by layout.
struct ScrollPlaceAnchor: View {
    let id: String
    let axis: Axis
    let place: CGFloat

    var body: some View {
        let stack = axis == .horizontal
            ? AnyLayout(HStackLayout(alignment: .top, spacing: 0))
            : AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
        stack {
            Color.clear
                .frame(width: axis == .horizontal ? max(0, place) : TranscriberTheme.hairline,
                       height: axis == .vertical ? max(0, place) : TranscriberTheme.hairline)
            Color.clear
                .frame(width: TranscriberTheme.hairline, height: TranscriberTheme.hairline)
                .id(id)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
