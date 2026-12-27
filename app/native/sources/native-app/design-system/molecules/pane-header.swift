// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Pane Header
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

// MARK: - PANE HEADER METRICS
/// The geometry of the breadcrumb header form at actual size.
enum TranscriberPaneHeaderMetrics {
    static var barHeight: CGFloat { rem(55) }
    static var horizontalPadding: CGFloat { TranscriberTheme.spacing20 }
    static var gap: CGFloat { TranscriberTheme.spacing12 }
    static var crumbGap: CGFloat { TranscriberTheme.spacing6 }
    // Type sizes in plain points, because `TranscriberTheme.font(size:)` scales them itself.
    static let crumbSize: CGFloat = TranscriberStep.text12
    static let currentCrumbSize: CGFloat = TranscriberStep.text13
    static var separatorSize: CGFloat { TranscriberTheme.glyphMicro }
    static var historyButtonSize: CGFloat { TranscriberTheme.controlHeight }
    static var historyIconSize: CGFloat { TranscriberTheme.glyphSmall }
    static let pageHeight: CGFloat = 55
}

/// One step of a pane header's breadcrumb trail, such as the origin list or the open page.
/// The crumb carries no Equatable conformance on purpose: its open closure cannot be compared,
/// so a crumb never serves as a change-detection key and a rebound closure always redraws.
struct TranscriberPaneCrumb {
    let title: String
    let symbol: TranscriberPhosphorName
    let isCurrentPage: Bool
    /// Opens the crumb's page. Every crumb before the current page carries one, so a trail is
    /// a row of links and never dead text.
    let open: (() -> Void)?

    init(title: String, symbol: TranscriberPhosphorName, isCurrentPage: Bool = false, open: (() -> Void)? = nil) {
        self.title = title
        self.symbol = symbol
        self.isCurrentPage = isCurrentPage
        self.open = open
    }
}

/// The line box of a pane header: every line sets at 1.55 times its font size, so a pane title
/// and its subtitle sit on the approved People and Models rhythm.
extension View {
    func paneLineBox(_ fontSize: CGFloat) -> some View {
        frame(minHeight: rem(fontSize * 1.55))
    }
}

/// The top of a detail pane: an optional leading view, the title over an optional subtitle and an
/// optional accessory beside the title. The title reads the shared `paneTitle` role, so two panes
/// cannot drift apart. The spacing details stay parameters so an existing pane keeps its rhythm.
enum TranscriberPaneHeaderSetupMetrics {
    static let titleSize: CGFloat = TranscriberStep.text24
    static let titleLineHeight: CGFloat = 30
    static let titleTracking: CGFloat = -0.6
    static let subtitleSize: CGFloat = TranscriberStep.text14
    static let subtitleLineHeight: CGFloat = 20
    static let subtitleSpacing: CGFloat = TranscriberStep.space8
}

struct TranscriberPaneHeader<Leading: View, Accessory: View>: View {
    enum Style: Equatable {
        case pane, setup
    }

    let title: String
    var subtitle: String? = nil
    var titleInk: Color = TranscriberTheme.textPrimary
    var subtitleInk: Color = TranscriberTheme.textTertiary
    /// The lines a pane's subtitle may take, more than one for facts that must stay whole.
    var subtitleLines = 1
    /// The horizontal gap between the leading view and the title block, in unzoomed points.
    var spacing: CGFloat = TranscriberStep.space10
    /// The gap between the title line and the subtitle, in unzoomed points.
    var titleBottomPadding: CGFloat = TranscriberStep.space2
    var style: Style = .pane
    /// The fixed height of a full-width page header, or nil for a pane's natural height.
    var fixedHeight: CGFloat? = nil
    /// The horizontal inset of a full-width page header from the page edges, in unzoomed points.
    var horizontalInset: CGFloat = 0
    /// Whether a full-width page header draws the list hairline along its bottom edge.
    var showsBottomHairline: Bool = false
    /// Whether a full-width page header reads as one element or keeps its trailing control
    /// separately focusable.
    var combinesAccessibility: Bool = true
    /// The trailing control or status chip of a full-width page header, at the far end of the row.
    var trailing: AnyView? = nil
    /// True stands the trailing control on the title line alone, so the subtitle under it
    /// takes the full width beside the title.
    var trailingOnTitleLine = false
    /// The title's type when a pane needs a step above the shared `paneTitle`, or nil for it.
    /// A host that sets this also sets `titleSize`, the line box the larger title stands in.
    var titleFont: Font? = nil
    var titleSize: CGFloat = TranscriberStep.text15
    let leading: Leading
    let accessory: Accessory
    /// When set, the header draws the shared breadcrumb form: history buttons, the crumb trail
    /// and the trailing accessory on one bar above a hairline.
    var crumbs: [TranscriberPaneCrumb]? = nil
    var canGoBack = false
    var canGoForward = false
    var onBack: () -> Void = {}
    var onForward: () -> Void = {}

    init(title: String,
         subtitle: String? = nil,
         titleInk: Color = TranscriberTheme.textPrimary,
         subtitleInk: Color = TranscriberTheme.textTertiary,
         spacing: CGFloat = 10,
         titleBottomPadding: CGFloat = 2,
         style: Style = .pane,
         fixedHeight: CGFloat? = nil,
         horizontalInset: CGFloat = 0,
         showsBottomHairline: Bool = false,
         combinesAccessibility: Bool = true,
         trailing: AnyView? = nil,
         trailingOnTitleLine: Bool = false,
         subtitleLines: Int = 1,
         titleFont: Font? = nil,
         titleSize: CGFloat = 15,
         @ViewBuilder leading: () -> Leading,
         @ViewBuilder accessory: () -> Accessory) {
        self.title = title
        self.subtitle = subtitle
        self.titleInk = titleInk
        self.subtitleInk = subtitleInk
        self.spacing = spacing
        self.titleBottomPadding = titleBottomPadding
        self.style = style
        self.fixedHeight = fixedHeight
        self.horizontalInset = horizontalInset
        self.showsBottomHairline = showsBottomHairline
        self.combinesAccessibility = combinesAccessibility
        self.trailing = trailing
        self.trailingOnTitleLine = trailingOnTitleLine
        self.subtitleLines = subtitleLines
        self.titleFont = titleFont
        self.titleSize = titleSize
        self.leading = leading()
        self.accessory = accessory()
    }

    @ViewBuilder
    var body: some View {
        if let crumbs {
            breadcrumbBar(crumbs)
        } else if style == .setup {
            setupBody
        } else {
            paneBody
        }
    }

    private func breadcrumbBar(_ crumbs: [TranscriberPaneCrumb]) -> some View {
        HStack(spacing: TranscriberPaneHeaderMetrics.gap) {
            historyButton(symbol: .caretLeft, label: "Back", enabled: canGoBack, action: onBack)
            historyButton(symbol: .caretRight, label: "Forward", enabled: canGoForward, action: onForward)
            HStack(spacing: TranscriberPaneHeaderMetrics.crumbGap) {
                ForEach(Array(crumbs.enumerated()), id: \.offset) { index, crumb in
                    HStack(spacing: TranscriberPaneHeaderMetrics.crumbGap) {
                        if !crumb.isCurrentPage, let open = crumb.open {
                            Button(action: open) { crumbLabel(crumb) }
                                .buttonStyle(.transcriber(.quiet))
                                .help("Open \(crumb.title)")
                                .accessibilityAddTraits(.isLink)
                        } else {
                            crumbLabel(crumb)
                        }
                        if index < crumbs.count - 1 {
                            TranscriberIcon(.caretRight, size: TranscriberPaneHeaderMetrics.separatorSize)
                                .foregroundStyle(TranscriberTheme.textTertiary)
                        }
                    }
                }
            }
            Spacer(minLength: TranscriberTheme.spacing8)
            accessory
        }
        .padding(.horizontal, TranscriberPaneHeaderMetrics.horizontalPadding)
        .frame(height: TranscriberPaneHeaderMetrics.barHeight)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(TranscriberTheme.listHairline)
                .frame(height: TranscriberTheme.hairline)
                .allowsHitTesting(false)
        }
        .accessibilityElement(children: .contain)
    }

    private func crumbLabel(_ crumb: TranscriberPaneCrumb) -> some View {
        HStack(spacing: TranscriberPaneHeaderMetrics.crumbGap) {
            TranscriberIcon(crumb.symbol, size: TranscriberPaneHeaderMetrics.historyIconSize)
                .foregroundStyle(TranscriberTheme.textSecondary)
            Text(crumb.title)
                .font(TranscriberTheme.font(size: crumb.isCurrentPage ? TranscriberPaneHeaderMetrics.currentCrumbSize : TranscriberPaneHeaderMetrics.crumbSize,
                                      weight: crumb.isCurrentPage ? .semibold : .medium))
                .foregroundStyle(crumb.isCurrentPage ? TranscriberTheme.textPrimary : TranscriberTheme.textSecondary)
                .lineLimit(1)
        }
    }

    private func historyButton(symbol: TranscriberPhosphorName, label: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            TranscriberIcon(symbol, size: TranscriberPaneHeaderMetrics.historyIconSize)
                .foregroundStyle(enabled ? TranscriberTheme.textSecondary : TranscriberTheme.textTertiary)
                .frame(width: TranscriberPaneHeaderMetrics.historyButtonSize, height: TranscriberPaneHeaderMetrics.historyButtonSize)
                .contentShape(Rectangle())
        }
        .buttonStyle(.transcriber(.quiet, disabledPlate: false))
        .disabled(!enabled)
        .accessibilityLabel(label)
    }

    private var setupBody: some View {
        HStack(alignment: .top, spacing: rem(spacing)) {
            leading
            VStack(alignment: .leading, spacing: rem(TranscriberPaneHeaderSetupMetrics.subtitleSpacing)) {
                Text(title)
                    .font(TranscriberTheme.font(size: TranscriberPaneHeaderSetupMetrics.titleSize, weight: .semibold))
                    .tracking(rem(TranscriberPaneHeaderSetupMetrics.titleTracking))
                    .foregroundStyle(titleInk)
                    .frame(minHeight: rem(TranscriberPaneHeaderSetupMetrics.titleLineHeight), alignment: .leading)
                    .accessibilityAddTraits(.isHeader)
                if let subtitle {
                    Text(subtitle)
                        .font(TranscriberTheme.font(size: TranscriberPaneHeaderSetupMetrics.subtitleSize))
                        .foregroundStyle(subtitleInk)
                        .frame(minHeight: rem(TranscriberPaneHeaderSetupMetrics.subtitleLineHeight), alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    @ViewBuilder
    private var paneBody: some View {
        if let fixedHeight {
            row
                .padding(.horizontal, rem(horizontalInset))
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(height: rem(fixedHeight))
                .overlay(alignment: .bottom) {
                    if showsBottomHairline {
                        Rectangle().fill(TranscriberTheme.listHairline).frame(height: TranscriberTheme.hairline)
                            .allowsHitTesting(false)
                    }
                }
                .accessibilityElement(children: combinesAccessibility ? .combine : .contain)
                .accessibilityAddTraits(.isHeader)
        } else {
            row
        }
    }

    @ViewBuilder
    private var row: some View {
        Group {
            if trailingOnTitleLine, let trailing {
                // The trailing control stands on the first title line. The subtitle under it
                // takes the full width, so a line of facts never wraps for a control's room.
                HStack(alignment: .top, spacing: rem(spacing)) {
                    leading
                    VStack(alignment: .leading, spacing: 0) {
                        HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
                            Text(title)
                                .font(titleFont ?? TranscriberTheme.paneTitle())
                                .foregroundStyle(titleInk)
                                .lineLimit(2)
                                .paneLineBox(titleSize)
                                .accessibilityAddTraits(.isHeader)
                            accessory
                            Spacer(minLength: 0)
                            trailing
                        }
                        .padding(.bottom, rem(titleBottomPadding))
                        if let subtitle {
                            Text(subtitle)
                                .font(TranscriberTheme.caption())
                                .foregroundStyle(subtitleInk)
                                .lineLimit(subtitleLines)
                                .fixedSize(horizontal: false, vertical: subtitleLines > 1)
                                .paneLineBox(12)
                        }
                    }
                }
            } else {
                HStack(alignment: .center, spacing: rem(spacing)) {
                    leading
                    VStack(alignment: .leading, spacing: 0) {
                        HStack(spacing: TranscriberTheme.spacing8) {
                            Text(title)
                                .font(titleFont ?? TranscriberTheme.paneTitle())
                                .foregroundStyle(titleInk)
                                .lineLimit(2)
                                .paneLineBox(titleSize)
                                .accessibilityAddTraits(.isHeader)
                            accessory
                        }
                        .padding(.bottom, rem(titleBottomPadding))
                        if let subtitle {
                            Text(subtitle)
                                .font(TranscriberTheme.caption())
                                .foregroundStyle(subtitleInk)
                                .lineLimit(subtitleLines)
                                .fixedSize(horizontal: false, vertical: subtitleLines > 1)
                                .paneLineBox(12)
                        }
                    }
                    if let trailing {
                        Spacer(minLength: TranscriberTheme.spacing8)
                        trailing
                    }
                }
            }
        }
    }
}

extension TranscriberPaneHeader where Leading == EmptyView {
    /// The shared breadcrumb header form: back and forward history, the crumb trail from the
    /// originating list to the open page, and trailing accessories such as period and save controls.
    init(crumbs: [TranscriberPaneCrumb],
         canGoBack: Bool = true,
         canGoForward: Bool = false,
         onBack: @escaping () -> Void = {},
         onForward: @escaping () -> Void = {},
         @ViewBuilder accessory: () -> Accessory) {
        self.init(title: crumbs.last?.title ?? "", subtitle: nil, leading: { EmptyView() }, accessory: accessory)
        self.crumbs = crumbs
        self.canGoBack = canGoBack
        self.canGoForward = canGoForward
        self.onBack = onBack
        self.onForward = onForward
    }

    init(title: String,
         subtitle: String? = nil,
         titleInk: Color = TranscriberTheme.textPrimary,
         subtitleInk: Color = TranscriberTheme.textTertiary,
         titleBottomPadding: CGFloat = 2,
         style: Style = .pane,
         fixedHeight: CGFloat? = nil,
         horizontalInset: CGFloat = 0,
         showsBottomHairline: Bool = false,
         combinesAccessibility: Bool = true,
         trailing: AnyView? = nil,
         @ViewBuilder accessory: () -> Accessory) {
        self.init(title: title, subtitle: subtitle, titleInk: titleInk, subtitleInk: subtitleInk,
                  titleBottomPadding: titleBottomPadding, style: style, fixedHeight: fixedHeight,
                  horizontalInset: horizontalInset, showsBottomHairline: showsBottomHairline,
                  combinesAccessibility: combinesAccessibility, trailing: trailing,
                  leading: { EmptyView() }, accessory: accessory)
    }
}

extension TranscriberPaneHeader where Leading == EmptyView, Accessory == EmptyView {
    init(title: String,
         subtitle: String? = nil,
         titleInk: Color = TranscriberTheme.textPrimary,
         subtitleInk: Color = TranscriberTheme.textTertiary,
         titleBottomPadding: CGFloat = 2,
         style: Style = .pane,
         fixedHeight: CGFloat? = nil,
         horizontalInset: CGFloat = 0,
         showsBottomHairline: Bool = false,
         combinesAccessibility: Bool = true,
         trailing: AnyView? = nil) {
        self.init(title: title, subtitle: subtitle, titleInk: titleInk, subtitleInk: subtitleInk,
                  titleBottomPadding: titleBottomPadding, style: style, fixedHeight: fixedHeight,
                  horizontalInset: horizontalInset, showsBottomHairline: showsBottomHairline,
                  combinesAccessibility: combinesAccessibility, trailing: trailing,
                  leading: { EmptyView() }, accessory: { EmptyView() })
    }
}
