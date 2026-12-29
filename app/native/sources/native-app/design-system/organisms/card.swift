// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Card
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

/// The two card roles of the design system, `raised` for reading blocks and panels and `inset`
/// for settings and grouped rows. Both take the card corner, and a card inside another card takes
/// the smaller one so the two edges stay apart.
enum TranscriberCardStyle: Equatable {
    case raised, inset

    var radius: CGFloat {
        switch self {
        case .raised, .inset: return TranscriberTheme.cornerCard
        }
    }
}

/// The one card chrome: a rounded fill with a hairline edge around a block of content. A stateful
/// card can pass its own fill and border roles while keeping the same shape and hairline rule.
struct TranscriberCard<Content: View>: View {
    var style: TranscriberCardStyle = .raised
    var inset: CGFloat = TranscriberTheme.spacing16
    var fill: Color? = nil
    var border: Color? = nil
    var showsBorder = true
    var accentSheen: LinearGradient? = nil
    @ViewBuilder let content: Content
    @Environment(\.transcriberIsInsideCard) private var isInsideCard
    private var radius: CGFloat { isInsideCard ? TranscriberTheme.cornerCardNested : style.radius }

    init(style: TranscriberCardStyle = .raised,
         inset: CGFloat = TranscriberTheme.spacing16,
         fill: Color? = nil,
         border: Color? = nil,
         showsBorder: Bool = true,
         accentSheen: LinearGradient? = nil,
         @ViewBuilder content: () -> Content) {
        self.style = style
        self.inset = inset
        self.fill = fill
        self.border = border
        self.showsBorder = showsBorder
        self.accentSheen = accentSheen
        self.content = content()
    }

    var body: some View {
        content
            .environment(\.transcriberIsInsideCard, true)
            .padding(inset)
            .background {
                ZStack {
                    RoundedRectangle(cornerRadius: radius).fill(fill ?? TranscriberTheme.backgroundRaised)
                    if let accentSheen {
                        RoundedRectangle(cornerRadius: radius).fill(accentSheen)
                    }
                }
            }
            .overlay {
                if showsBorder {
                    RoundedRectangle(cornerRadius: radius)
                        .strokeBorder(border ?? TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline)
                        .allowsHitTesting(false)
                }
            }
    }
}

private struct TranscriberInsideCardKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    /// True for the content of a card, so a card within it draws the smaller corner.
    var transcriberIsInsideCard: Bool {
        get { self[TranscriberInsideCardKey.self] }
        set { self[TranscriberInsideCardKey.self] = newValue }
    }
}
