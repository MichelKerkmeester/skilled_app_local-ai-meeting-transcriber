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

/// How a pane title line shares its width. The title stands whole on the first line, and the
/// trailing controls stand beside it while the title, the accessory and the controls fit
/// together. Past that width the controls take their own line under the title, so a field in
/// the title place shows its whole text instead of trading characters for room below it.
struct TranscriberPaneTitlePlan: Equatable {
    let wraps: Bool
    /// The width the title and its accessory share on the first line.
    let titleWidth: CGFloat
    /// The width the trailing controls take.
    let trailingWidth: CGFloat

    static func plan(available: CGFloat, title: CGFloat, accessory: CGFloat,
                     trailing: CGFloat, gap: CGFloat) -> TranscriberPaneTitlePlan {
        let accessoryRoom = accessory > 0 ? gap + accessory : 0
        guard trailing > 0 else {
            return TranscriberPaneTitlePlan(wraps: false, titleWidth: max(available - accessoryRoom, 0),
                                            trailingWidth: 0)
        }
        let room = available - accessoryRoom - gap - trailing
        guard room >= title else {
            return TranscriberPaneTitlePlan(wraps: true, titleWidth: max(available - accessoryRoom, 0),
                                            trailingWidth: min(trailing, available))
        }
        return TranscriberPaneTitlePlan(wraps: false, titleWidth: room, trailingWidth: trailing)
    }
}

/// Places the title, its accessory and the trailing controls: on one line while they fit, and
/// with the controls under the title past that width. Every part exists once, so a title field
/// keeps its caret and its text when a pane pull crosses the width where the line wraps. The
/// measure subview only reads the title on one line, in the title type, because a field's own
/// measured size counts its editing room and not its text. The accessory and the trailing
/// controls each stand in a container of their own, so a pane with no badge or no trailing
/// control still gives the layout the same four places, with an empty place measuring nothing.
private struct TranscriberPaneTitleRowLayout: Layout {
    let gap: CGFloat
    let lineGap: CGFloat
    /// True lets the trailing controls take their own line under a title that does not fit
    /// beside them. False keeps the one line, where a long title wraps in the room the
    /// controls leave beside it.
    let allowsWrap: Bool
    /// The width a field in the title place needs past its text, for the sides of its face.
    let fieldSides: CGFloat

    /// The width the title takes on one line, with the sides of its face where it is a field.
    private func titleWidth(_ subviews: Subviews) -> CGFloat {
        subviews[2].sizeThatFits(.unspecified).width + fieldSides
    }

    private func accessoryWidth(_ subviews: Subviews) -> CGFloat {
        subviews.count > 3 ? subviews[3].sizeThatFits(.unspecified).width : 0
    }

    private func plan(width: CGFloat?, subviews: Subviews) -> TranscriberPaneTitlePlan {
        let accessory = accessoryWidth(subviews)
        let trailing = subviews[1].sizeThatFits(.unspecified).width
        guard let width, width.isFinite else {
            let whole = titleWidth(subviews) + (accessory > 0 ? gap + accessory : 0)
                + (trailing > 0 ? gap + trailing : 0)
            return TranscriberPaneTitlePlan(wraps: false, titleWidth: whole, trailingWidth: trailing)
        }
        guard allowsWrap else {
            let room = width - (accessory > 0 ? gap + accessory : 0) - (trailing > 0 ? gap + trailing : 0)
            return TranscriberPaneTitlePlan(wraps: false, titleWidth: max(room, 0), trailingWidth: trailing)
        }
        return .plan(available: width, title: titleWidth(subviews), accessory: accessory,
                     trailing: trailing, gap: gap)
    }

    /// The height of the title line and of the whole row. A wrapped row keeps the line gap
    /// under its second line as well, so the subtitle below stands clear of the controls.
    private func heights(_ plan: TranscriberPaneTitlePlan, subviews: Subviews) -> (first: CGFloat, total: CGFloat) {
        let titleHeight = subviews[0].sizeThatFits(ProposedViewSize(width: plan.titleWidth, height: nil)).height
        let accessoryHeight = subviews.count > 3 ? subviews[3].sizeThatFits(.unspecified).height : 0
        let first = max(titleHeight, accessoryHeight)
        let trailingHeight = subviews[1].sizeThatFits(ProposedViewSize(width: plan.trailingWidth, height: nil)).height
        guard plan.wraps else { return (max(first, trailingHeight), max(first, trailingHeight)) }
        return (first, first + lineGap + trailingHeight + lineGap)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard subviews.count >= 3 else { return .zero }
        if let offered = proposal.width, offered.isFinite {
            let plan = plan(width: offered, subviews: subviews)
            return CGSize(width: offered, height: heights(plan, subviews: subviews).total)
        }
        // Measured without a width, the row reports the least width it lays out at: the
        // controls on their own line under a title that gives up its end at the shared
        // title minimum. A caller measuring the whole row then asks for no more than a
        // pane side can give.
        let accessory = accessoryWidth(subviews)
        let trailing = subviews[1].sizeThatFits(.unspecified).width
        let accessoryRoom = accessory > 0 ? gap + accessory : 0
        let firstLine = min(titleWidth(subviews), TranscriberPageBarMetrics.titleMinimum) + accessoryRoom
        let width = max(firstLine, trailing)
        return CGSize(width: width, height: heights(plan(width: width, subviews: subviews), subviews: subviews).total)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count >= 3 else { return }
        let plan = plan(width: bounds.width, subviews: subviews)
        let first = heights(plan, subviews: subviews).first
        let titleSize = subviews[0].sizeThatFits(ProposedViewSize(width: plan.titleWidth, height: nil))
        subviews[0].place(at: CGPoint(x: bounds.minX, y: bounds.minY + (first - titleSize.height) / 2),
                           anchor: .topLeading,
                           proposal: ProposedViewSize(width: plan.titleWidth, height: titleSize.height))
        let trailingSize = subviews[1].sizeThatFits(ProposedViewSize(width: plan.trailingWidth, height: nil))
        let trailingY = plan.wraps ? bounds.minY + first + lineGap
            : bounds.minY + (first - trailingSize.height) / 2
        subviews[1].place(at: CGPoint(x: bounds.maxX - trailingSize.width, y: trailingY),
                          anchor: .topLeading,
                          proposal: ProposedViewSize(width: trailingSize.width, height: trailingSize.height))
        subviews[2].place(at: bounds.origin, anchor: .topLeading, proposal: .unspecified)
        if subviews.count > 3 {
            let accessorySize = subviews[3].sizeThatFits(.unspecified)
            if accessorySize.width > 0 {
                subviews[3].place(at: CGPoint(x: bounds.minX + titleSize.width + gap,
                                              y: bounds.minY + (first - accessorySize.height) / 2),
                                  anchor: .topLeading, proposal: ProposedViewSize(accessorySize))
            }
        }
    }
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
    /// True lets the trailing controls take their own line under a title that does not fit
    /// beside them, the way a pane head with actions beside its close reads at a narrow
    /// width or a large zoom step.
    var trailingWrapsUnderTitle = false
    /// The title's type when a pane needs a step above the shared `paneTitle`, or nil for it.
    /// A host that sets this also sets `titleSize`, the line box the larger title stands in.
    var titleFont: Font? = nil
    var titleSize: CGFloat = TranscriberStep.text15
    /// A field in the title place while a pane edits, in place of the title words.
    var titleField: AnyView? = nil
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
         trailingWrapsUnderTitle: Bool = false,
         subtitleLines: Int = 1,
         titleFont: Font? = nil,
         titleSize: CGFloat = 15,
         titleField: AnyView? = nil,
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
        self.trailingWrapsUnderTitle = trailingWrapsUnderTitle
        self.subtitleLines = subtitleLines
        self.titleFont = titleFont
        self.titleSize = titleSize
        self.titleField = titleField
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
                                .transcriberHelp("Open \(crumb.title)")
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
                .transcriberCut(crumb.title)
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
        .transcriberHelp(label)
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

    /// The title measured on one line in its type, for the wrap decision of the title row.
    private var titleMeasure: some View {
        Text(title)
            .font(titleFont ?? TranscriberTheme.paneTitle())
            .transcriberCut(title)
            .fixedSize(horizontal: true, vertical: false)
    }

    /// The title as one erased view, so the title row layout places it as one part on
    /// every branch instead of counting the branches as parts of their own. A host on the
    /// larger title step gives the title no line cap, so a long name stands whole instead
    /// of trading its last words for room. The shared step keeps its two lines.
    private var titleText: AnyView {
        if let titleField {
            return AnyView(titleField
                .frame(maxWidth: .infinity, alignment: .leading)
                .layoutPriority(1)
                .accessibilityAddTraits(.isHeader))
        }
        return AnyView(Text(title)
            .font(titleFont ?? TranscriberTheme.paneTitle())
            .foregroundStyle(titleInk)
            .lineLimit(titleFont == nil ? 2 : nil)
            .paneLineBox(titleSize)
            .accessibilityAddTraits(.isHeader))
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
                        TranscriberPaneTitleRowLayout(gap: TranscriberTheme.spacing8,
                                                       lineGap: TranscriberTheme.spacing8,
                                                       allowsWrap: trailingWrapsUnderTitle,
                                                       fieldSides: titleField == nil ? 0
                                                           : 2 * rem(TranscriberFieldStyle.sidePadding(.regular))) {
                            titleText
                            HStack(spacing: 0) { trailing }
                            titleMeasure
                                .hidden()
                                .allowsHitTesting(false)
                                .accessibilityHidden(true)
                            HStack(spacing: 0) { accessory }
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
                            titleText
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
