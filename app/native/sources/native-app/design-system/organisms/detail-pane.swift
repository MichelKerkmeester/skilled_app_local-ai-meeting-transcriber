// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Detail Pane
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

// MARK: - 1. ACTION
/// One button at the foot of a detail pane. The pane draws them all, so they share one width.
struct TranscriberDetailPaneAction: Identifiable {
    let title: String
    var symbol: TranscriberPhosphorName? = nil
    var kind: TranscriberButtonStyle.Kind = .secondary
    var isEnabled = true
    let run: () -> Void

    var id: String { title }
}

private enum TranscriberDetailPaneMetrics {
    /// A height change under half a point redraws the head for no visible gain.
    static let topHeightTolerance: CGFloat = 0.5
}

/// The height a pane's top row reports, so the pane can leave a gap only where a row stands.
private struct TranscriberDetailPaneTopHeightKey: PreferenceKey {
    static var defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

// MARK: - 2. DETAIL PANE
/// The pane at the trailing side of a page for the chosen item: its title with a line of facts,
/// titled sections that scroll, and actions of one width that stay at the foot. A host whose
/// main action belongs at the top sets `actionsAtTop`, and the actions stand under the facts
/// in the head instead. A nil title means that nothing is chosen, and the pane shows the empty
/// state of its host. The host decides when the pane folds away, and keeps Escape and the selection.
struct TranscriberDetailPane<Leading: View, Top: View, Content: View, Empty: View>: View {
    let title: String?
    var facts: String? = nil
    /// A short word beside the title that says what kind of item it is.
    var badge: String? = nil
    /// The title's type and size when this pane needs a step above the shared pane title.
    /// Nil and 15 keep the shared title every other pane reads.
    var titleFont: Font? = nil
    var titleSize: CGFloat = TranscriberStep.text16
    /// The room between the title line, with its controls, and the facts under it.
    var titleGap: CGFloat = TranscriberStep.space2
    /// The width on screen a host stored. Nil takes the fluid side panel width of the page.
    var storedWidth: CGFloat? = nil
    /// True for a pane under the page's own column instead of beside it: no rule at its side
    /// and no side padding, so its words stand on the column's edge.
    var standsBelow = false
    var actions: [TranscriberDetailPaneAction] = []
    /// True stands the actions under the facts at the top, each at its own width, in place
    /// of the shared foot, so a pane whose main action belongs at the top needs no foot.
    var actionsAtTop = false
    var onClose: (() -> Void)? = nil
    /// A control at the trailing end of the title line, such as the Play button of a proof pane.
    /// It stands before the close button.
    var headAccessory: AnyView? = nil
    /// A field in the title place while the pane edits, in place of the title words.
    var titleField: AnyView? = nil
    /// A foot of the host's own in place of the actions, for a tab that sets a line of words
    /// beside its button.
    var ownFoot: AnyView? = nil
    /// True where the host gives the pane its width, its ground and its edge, so the pane draws
    /// none of the three.
    var fillsHost = false
    /// Draws a hairline across the pane above the host's own foot, in closer insets.
    var footRule = false
    /// A face or a glyph before the title.
    @ViewBuilder let leading: () -> Leading
    /// A row that stays under the title, such as the tabs of the pane.
    @ViewBuilder let top: () -> Top
    @ViewBuilder let content: () -> Content
    @ViewBuilder let empty: () -> Empty
    @Environment(\.transcriberPageWidth) private var pageWidth
    /// The measured height of the top row, so a pane without one leaves no gap under its title.
    @State private var topHeight: CGFloat = 0

    static func width(page: CGFloat, stored: CGFloat?, factor: CGFloat = TranscriberTheme.zoom.factor) -> CGFloat {
        stored ?? TranscriberFluidLength.sidePanel.points(width: page, factor: factor)
    }

    var body: some View {
        Group {
            if let title {
                VStack(alignment: .leading, spacing: 0) {
                    head(title)
                    ScrollView {
                        VStack(alignment: .leading, spacing: TranscriberTheme.spacing24, content: content)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, TranscriberTheme.spacing20)
                            .padding(.horizontal, sidePadding)
                    }
                    .scrollBounceBehavior(.basedOnSize)
                    .focusSection()
                    if let ownFoot, footRule {
                        TranscriberDivider()
                        ownFoot
                            .padding(.horizontal, TranscriberTheme.spacing20)
                            .padding(.vertical, TranscriberTheme.spacing12)
                    } else if let ownFoot {
                        ownFoot.padding(TranscriberTheme.spacing20)
                    } else if !actions.isEmpty, !actionsAtTop {
                        foot
                    }
                }
            } else {
                empty()
                    .padding(TranscriberTheme.spacing20)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: title == nil ? .center : .topLeading)
        .frame(width: fillsHost ? nil : Self.width(page: pageWidth, stored: storedWidth))
        .background(fillsHost ? Color.clear : TranscriberTheme.backgroundBase)
        // The edge takes no clicks, so a host can lay a resize edge over it.
        .overlay(alignment: .leading) {
            if !standsBelow, !fillsHost {
                TranscriberDivider(orientation: .vertical)
                    .allowsHitTesting(false)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(title ?? "Details")
    }

    private var sidePadding: CGFloat { standsBelow ? 0 : TranscriberTheme.spacing20 }

    /// The trailing controls of the head, standing on the title line.
    private var headTrailing: AnyView? {
        guard headAccessory != nil || onClose != nil else { return nil }
        return AnyView(HStack(spacing: TranscriberTheme.spacing8) {
            if let headAccessory {
                headAccessory
            }
            if let onClose {
                TranscriberCloseButton(action: onClose)
            }
        })
    }

    private func head(_ title: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            // The close control stands on the title line, so the facts under it take the
            // full width of the pane head.
            // The facts stand nowhere else in the pane, so they wrap whole.
            TranscriberPaneHeader(title: title, subtitle: facts, titleBottomPadding: titleGap,
                                  trailing: headTrailing, trailingOnTitleLine: true,
                                  trailingWrapsUnderTitle: headAccessory != nil, subtitleLines: .max,
                                  titleFont: titleFont, titleSize: titleSize, titleField: titleField,
                                  leading: leading,
                                  accessory: { if let badge { TranscriberBadge(text: badge) } })
                .transcriberHelp(title)
            Group {
                if topHeight > 0 {
                    top().padding(.top, TranscriberTheme.spacing4)
                } else {
                    top()
                }
            }
            .background {
                GeometryReader { proxy in
                    Color.clear.preference(key: TranscriberDetailPaneTopHeightKey.self, value: proxy.size.height)
                }
            }
            if actionsAtTop, !actions.isEmpty {
                HStack(spacing: TranscriberTheme.spacing8) {
                    ForEach(actions) { action in
                        Button(action: action.run) {
                            TranscriberButtonLabel(action.title, leading: action.symbol)
                        }
                        .buttonStyle(.transcriber(action.kind, size: .regular))
                        .disabled(!action.isEnabled)
                        .transcriberHelp(action.title)
                    }
                    Spacer(minLength: 0)
                }
                .padding(.top, TranscriberTheme.spacing12)
            }
        }
        .padding(.horizontal, sidePadding)
        .padding(.top, TranscriberTheme.spacing20)
        .onPreferenceChange(TranscriberDetailPaneTopHeightKey.self) { height in
            if abs(height - topHeight) > TranscriberDetailPaneMetrics.topHeightTolerance { topHeight = height }
        }
    }

    private var foot: some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            ForEach(actions) { action in
                Button(action: action.run) {
                    TranscriberButtonLabel(action.title, leading: action.symbol)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.transcriber(action.kind, size: .regular))
                .disabled(!action.isEnabled)
                .transcriberHelp(action.title)
            }
        }
        .padding(TranscriberTheme.spacing20)
    }
}

extension TranscriberDetailPane where Leading == EmptyView, Top == EmptyView {
    init(title: String?, facts: String? = nil, badge: String? = nil, storedWidth: CGFloat? = nil,
         standsBelow: Bool = false, actions: [TranscriberDetailPaneAction] = [], actionsAtTop: Bool = false, onClose: (() -> Void)? = nil, headAccessory: AnyView? = nil,
         titleFont: Font? = nil, titleSize: CGFloat = TranscriberStep.text16, titleField: AnyView? = nil,
         @ViewBuilder content: @escaping () -> Content, @ViewBuilder empty: @escaping () -> Empty) {
        self.init(title: title, facts: facts, badge: badge, titleFont: titleFont, titleSize: titleSize,
                  storedWidth: storedWidth, standsBelow: standsBelow, actions: actions, actionsAtTop: actionsAtTop, onClose: onClose, headAccessory: headAccessory,
                  titleField: titleField,
                  leading: { EmptyView() }, top: { EmptyView() }, content: content, empty: empty)
    }
}

// MARK: - 3. SECTION
/// One titled part of a detail pane, with an optional count beside the title and a fact at the end.
struct TranscriberDetailSection<Content: View>: View {
    let title: String
    var count: Int? = nil
    var facts: String? = nil
    /// True reads the title in the quiet header step, for a pane whose groups are rows of
    /// one kind and whose headings stand under the rows beside them.
    var quietHeading = false
    @ViewBuilder let content: () -> Content

    private var spoken: String {
        [title, count.map(String.init), facts].compactMap { $0 }.joined(separator: ", ")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing6) {
                Text(title)
                    .font(quietHeading ? TranscriberTheme.sectionHeading() : TranscriberTheme.calloutMedium())
                    .textCase(quietHeading ? .uppercase : nil)
                    .foregroundStyle(quietHeading ? TranscriberTheme.textTertiary : TranscriberTheme.textPrimary)
                    .transcriberCut(title)
                    .transcriberHelp(title)
                if let count {
                    Text("\(count)").monospacedDigit().fixedSize()
                }
                if let facts, !facts.isEmpty {
                    Spacer(minLength: TranscriberTheme.spacing8)
                    Text(facts).transcriberCut(facts).fixedSize()
                }
            }
            .font(TranscriberTheme.caption())
            .foregroundStyle(TranscriberTheme.textTertiary)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(spoken)
            .accessibilityAddTraits(.isHeader)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
