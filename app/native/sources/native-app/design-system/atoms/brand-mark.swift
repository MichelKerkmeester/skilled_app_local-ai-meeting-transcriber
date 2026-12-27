// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Brand Mark
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

/// The wave of the logo beside the app name: four bars with the third in coral. The numbers are
/// those of the logo files, so the app and its icon show one mark.
struct TranscriberBrandMark: View {
    /// The logo wave in units of its own drawing.
    enum Wave {
        static let heights: [CGFloat] = [56, 88, 112, 64]
        static let coralBar = 2
        static let barWidth: CGFloat = 16
        static let step: CGFloat = 24
        static var tallest: CGFloat { heights.max() ?? 0 }
        static var width: CGFloat { step * CGFloat(heights.count - 1) + barWidth }
    }

    /// The height of the tallest bar, already scaled by its host.
    let height: CGFloat

    var body: some View {
        let unit = height / Wave.tallest
        HStack(alignment: .center, spacing: (Wave.step - Wave.barWidth) * unit) {
            ForEach(Array(Wave.heights.enumerated()), id: \.offset) { index, bar in
                Capsule()
                    .fill(index == Wave.coralBar ? TranscriberTheme.recordingFill : TranscriberTheme.textPrimary)
                    .frame(width: Wave.barWidth * unit, height: bar * unit)
            }
        }
        .frame(width: Wave.width * unit, height: height)
        .accessibilityHidden(true)
    }
}
