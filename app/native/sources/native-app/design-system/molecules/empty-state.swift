// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Empty State
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

/// The one empty state of the main window: a glyph, a primary title, one secondary line and an optional action.
struct TranscriberEmptyState<Action: View>: View {
    /// The widest the detail line runs before it wraps.
    private static var detailMaximumWidth: CGFloat { 340 }

    /// Stacked fills an empty screen. Inline is one quiet row for an empty part of a page that
    /// still has content around it, such as a meeting with no notes, so it never claims the page.
    /// Leading stands a short block at the top and the start edge of a panel as high as its content.
    /// Note is the same place for one plain sentence and its button, in the size of the rows.
    enum Layout: Equatable {
        case stacked, leading, inline, note
    }

    let symbol: String
    let title: String
    let detail: String?
    let showsGlyph: Bool
    let layout: Layout
    let action: Action

    init(symbol: String, title: String, detail: String? = nil, showsGlyph: Bool = true, layout: Layout = .stacked,
         @ViewBuilder action: () -> Action) {
        self.symbol = symbol
        self.title = title
        self.detail = detail
        self.showsGlyph = showsGlyph
        self.layout = layout
        self.action = action()
    }

    @ViewBuilder
    var body: some View {
        switch layout {
        case .stacked, .leading: stacked
        case .inline: inline
        case .note: note
        }
    }

    private var note: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            Text(title)
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textRow)
                .transcriberCut(title)
            if let detail {
                // A caller may hold the title to one line. The explanation still wraps.
                Text(detail)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textRow)
                    .lineLimit(nil)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack(spacing: TranscriberTheme.spacing8) { action }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
    }

    private var inline: some View {
        HStack(spacing: TranscriberTheme.spacing12) {
            if showsGlyph {
                TranscriberStoredIcon(symbol: symbol, size: TranscriberTheme.glyphMedium)
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .accessibilityHidden(true)
            }
            Text(title)
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textRow)
                .transcriberCut(title)
            action
                .fixedSize()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
    }

    private var stacked: some View {
        let isLeading = layout == .leading
        let alignment: HorizontalAlignment = isLeading ? .leading : .center
        return VStack(alignment: alignment, spacing: TranscriberTheme.spacing12) {
            if showsGlyph, !isLeading {
                TranscriberStoredIcon(symbol: symbol, size: TranscriberTheme.glyphDisplay, weight: .display)
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .accessibilityHidden(true)
            }

            TranscriberTextWrap(title, mode: .balance)
                .font(TranscriberTheme.title3Semibold())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .multilineTextAlignment(isLeading ? .leading : .center)
                .fixedSize(horizontal: false, vertical: true)
                // VoiceOver can jump to it, as to the title of any other block.
                .accessibilityAddTraits(.isHeader)

            if let detail {
                TranscriberTextWrap(detail, mode: .balance)
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textRow)
                    .multilineTextAlignment(isLeading ? .leading : .center)
                    .frame(maxWidth: rem(Self.detailMaximumWidth), alignment: isLeading ? .leading : .center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            // Two actions stand side by side when they fit, else one over the other.
            if Action.self != EmptyView.self {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: TranscriberTheme.spacing8) { action }
                    VStack(alignment: alignment, spacing: TranscriberTheme.spacing8) { action }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: isLeading ? .leading : .center)
        .accessibilityElement(children: .contain)
    }
}

extension TranscriberEmptyState where Action == EmptyView {
    init(symbol: String, title: String, detail: String? = nil, showsGlyph: Bool = true, layout: Layout = .stacked) {
        self.init(symbol: symbol, title: title, detail: detail, showsGlyph: showsGlyph, layout: layout) { EmptyView() }
    }
}

// MARK: - PLACEMENT
/// Where an empty, no results or error block stands in its page or pane.
enum TranscriberEmptyPlacementLogic {
    /// The share of the free height at which the middle of the block stands.
    static let centre: CGFloat = 0.45
    /// The least room above the block, in points at 100 percent.
    static let minimumTop: CGFloat = 48
    /// The room kept under a block's last button in a pane too low for `minimumTop`.
    static let tightMargin: CGFloat = TranscriberStep.space16

    /// The top of a block of `content` height in a pane of `height`. In a low pane, as under a
    /// banner at a large zoom, the room above gives way before the block's last button leaves
    /// the window: `floor` stays under the block, or half of a smaller spare. A block taller
    /// than the pane starts at its top and scrolls.
    static func top(content: CGFloat, height: CGFloat, centre: CGFloat, minimum: CGFloat,
                    floor: CGFloat = 0) -> CGFloat {
        let placed = max(minimum, height * centre - content / 2)
        let spare = max(0, height - content)
        return min(placed, spare - min(floor, spare / 2))
    }
}

private struct TranscriberEmptyPlacementLayout: Layout {
    let height: CGFloat
    let centre: CGFloat
    let minimum: CGFloat
    let floor: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let block = subviews.first else { return .zero }
        let size = block.sizeThatFits(ProposedViewSize(width: proposal.width, height: nil))
        let top = TranscriberEmptyPlacementLogic.top(content: size.height, height: height, centre: centre,
                                                     minimum: minimum, floor: floor)
        return CGSize(width: proposal.width ?? size.width, height: max(height, top + size.height))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let block = subviews.first else { return }
        let offered = ProposedViewSize(width: bounds.width, height: nil)
        let size = block.sizeThatFits(offered)
        let top = TranscriberEmptyPlacementLogic.top(content: size.height, height: height, centre: centre,
                                                     minimum: minimum, floor: floor)
        block.place(at: CGPoint(x: bounds.midX, y: bounds.minY + top), anchor: .top, proposal: offered)
    }
}

extension View {
    /// Fills the free height of a page or pane and stands this block with its middle at 45 percent
    /// of it, at least 48 points from the top where the pane has that much to give. A window too
    /// low even without it scrolls. A page whose board draws another place passes it as `centre`.
    func transcriberEmptyPlacement(centre: CGFloat = TranscriberEmptyPlacementLogic.centre) -> some View {
        GeometryReader { proxy in
            ScrollView {
                TranscriberEmptyPlacementLayout(height: proxy.size.height, centre: centre,
                                                minimum: rem(TranscriberEmptyPlacementLogic.minimumTop),
                                                floor: rem(TranscriberEmptyPlacementLogic.tightMargin)) {
                    self
                }
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }
}
