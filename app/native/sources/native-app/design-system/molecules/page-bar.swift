// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Page Bar
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import TranscriberCore

// MARK: - 1. METRICS
/// The lengths of the page bar in unzoomed points. Its height is `TranscriberPageGrid.pageBarHeight`
/// unless the caller takes a lower step.
enum TranscriberPageBarMetrics {
    /// A long title gives up its end down to this width before the controls leave the line.
    static let titleMinimum: CGFloat = 240
    /// The narrowest search field that still shows a query beside the controls.
    static let searchMinimum: CGFloat = 220
}

// MARK: - 2. PLAN
/// How one bar shares its width, as a pure rule so a test reaches it without a window: the
/// leading part takes what the controls leave, and the controls take a second line once that is
/// less than the leading part needs.
struct TranscriberPageBarPlan: Equatable {
    let leading: CGFloat
    let controls: CGFloat
    let wraps: Bool

    static func plan(available: CGFloat, least: CGFloat, controls: CGFloat, gap: CGFloat) -> TranscriberPageBarPlan {
        guard controls > 0 else { return TranscriberPageBarPlan(leading: available, controls: 0, wraps: false) }
        let room = available - gap - controls
        guard room < least else { return TranscriberPageBarPlan(leading: room, controls: controls, wraps: false) }
        return TranscriberPageBarPlan(leading: available, controls: min(controls, available), wraps: true)
    }
}

/// Lays out the leading part, the controls and an undrawn measure of the width the leading part
/// needs. Every part exists once, so a search field keeps its caret when the bar takes a second line.
private struct TranscriberPageBarLayout: Layout {
    let gap: CGFloat
    let lineHeight: CGFloat
    /// The room under the controls on a line of their own.
    let secondLineInset: CGFloat
    /// The room over that line. Tabs fill their own line to its foot, so without it the underline
    /// of the open tab lies against the controls.
    let secondLineGap: CGFloat
    /// True when the leading part never gets narrower than its own ideal width, as tabs do.
    let keepsLeadingWhole: Bool

    /// The widths asked of the parts whole, and the wrapped controls height at one controls
    /// width. The plan itself is worked out again for every width from these, so a placing
    /// pass at a new width never reuses a plan made for another.
    struct Cache {
        var controlsWidth: CGFloat?
        var leadingWidth: CGFloat?
        var measureWidth: CGFloat?
        var wrappedControls: (width: CGFloat, size: CGSize)?
    }

    func makeCache(subviews: Subviews) -> Cache { Cache() }

    func updateCache(_ cache: inout Cache, subviews: Subviews) {
        cache = Cache()
    }

    private func intrinsic(_ index: Int, _ cached: inout CGFloat?, _ subviews: Subviews) -> CGFloat {
        if let cached { return cached }
        PerformanceCounters.count(.barMeasureRequests)
        let width = subviews[index].sizeThatFits(.unspecified).width
        cached = width
        return width
    }

    private func plan(width: CGFloat?, subviews: Subviews, cache: inout Cache) -> TranscriberPageBarPlan {
        let controls = intrinsic(1, &cache.controlsWidth, subviews)
        guard let width, width.isFinite else {
            return TranscriberPageBarPlan(leading: intrinsic(0, &cache.leadingWidth, subviews), controls: controls, wraps: false)
        }
        let least: CGFloat
        if keepsLeadingWhole {
            least = intrinsic(0, &cache.leadingWidth, subviews)
        } else {
            least = intrinsic(2, &cache.measureWidth, subviews)
        }
        return .plan(available: width, least: least, controls: controls, gap: gap)
    }

    private func controlsSize(_ plan: TranscriberPageBarPlan, subviews: Subviews, cache: inout Cache) -> CGSize {
        if let wrapped = cache.wrappedControls, wrapped.width == plan.controls {
            return wrapped.size
        }
        PerformanceCounters.count(.barMeasureRequests)
        let size = subviews[1].sizeThatFits(ProposedViewSize(width: plan.controls, height: nil))
        cache.wrappedControls = (width: plan.controls, size: size)
        return size
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) -> CGSize {
        guard subviews.count == 3 else { return .zero }
        let plan = plan(width: proposal.width, subviews: subviews, cache: &cache)
        let ideal = plan.leading + (plan.controls > 0 ? gap + plan.controls : 0)
        let width = proposal.width.flatMap { $0.isFinite ? $0 : nil } ?? ideal
        let secondLine = plan.wraps ? controlsSize(plan, subviews: subviews, cache: &cache).height + secondLineGap + secondLineInset : 0
        return CGSize(width: width, height: lineHeight + secondLine)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) {
        guard subviews.count == 3 else { return }
        let plan = plan(width: bounds.width, subviews: subviews, cache: &cache)
        let middle = bounds.minY + lineHeight / 2
        subviews[0].place(at: CGPoint(x: bounds.minX, y: middle), anchor: .leading,
                          proposal: ProposedViewSize(width: plan.leading, height: lineHeight))
        let controls = ProposedViewSize(width: plan.controls, height: nil)
        if plan.wraps {
            subviews[1].place(at: CGPoint(x: bounds.minX, y: bounds.minY + lineHeight + secondLineGap), anchor: .topLeading, proposal: controls)
        } else {
            subviews[1].place(at: CGPoint(x: bounds.maxX, y: middle), anchor: .trailing, proposal: controls)
        }
        subviews[2].place(at: bounds.origin, anchor: .topLeading, proposal: .unspecified)
    }
}

// MARK: - 3. PAGE BAR
/// The one bar under the window title of a page: what the page shows at the left, its controls at
/// the right, all on one middle line over a hairline. The left holds a title with a line of facts,
/// a search field or the tabs of the page. In a narrow window the facts leave first and then the
/// controls take a second line. The title, its button form and the search field always stay, and tabs that are still
/// wider than the bar scroll inside it. A page whose bar holds only regular controls may take the
/// height of that step instead of the full page bar.
struct TranscriberPageBar<Leading: View, Measure: View, Controls: View>: View {
    private let leading: Leading
    private let measure: Measure
    private let controls: Controls
    private let keepsLeadingWhole: Bool
    /// The height in unzoomed points of the bar's line.
    private let barHeight: CGFloat
    private let inset: CGFloat?

    private init(leading: Leading, measure: Measure, controls: Controls, keepsLeadingWhole: Bool = false,
                 barHeight: CGFloat = TranscriberPageGrid.pageBarHeight, inset: CGFloat? = nil) {
        self.keepsLeadingWhole = keepsLeadingWhole
        self.barHeight = barHeight
        self.inset = inset
        self.leading = leading
        self.measure = measure
        self.controls = controls
    }

    var body: some View {
        TranscriberPageBarLayout(gap: TranscriberTheme.spacing12,
                                 lineHeight: rem(barHeight),
                                 secondLineInset: rem(TranscriberPageGrid.pageBarInset),
                                 secondLineGap: keepsLeadingWhole ? rem(TranscriberPageGrid.pageBarInset) : 0,
                                 keepsLeadingWhole: keepsLeadingWhole) {
            leading
            HStack(spacing: TranscriberTheme.spacing8) { controls }
            measure
                .hidden()
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, inset ?? TranscriberTheme.spacing20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottom) {
            TranscriberDivider(tone: .list)
                .allowsHitTesting(false)
        }
        .accessibilityElement(children: .contain)
        .interfaceFact("region", element: "pageBar", semantic: "pageBar",
                       container: "pageContent")
    }
}

/// The title of a page bar over its facts. The facts leave when they do not fit whole, and
/// VoiceOver and the tooltip still hold them.
struct TranscriberPageBarTitle: View {
    let title: String
    let facts: String?

    private var spoken: String {
        guard let facts, !facts.isEmpty else { return title }
        return "\(title), \(facts)"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(TranscriberTheme.paneTitle())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .transcriberCut(title)
            if let facts, !facts.isEmpty {
                ViewThatFits(in: .horizontal) {
                    Text(facts)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .transcriberCut(facts)
                        .padding(.top, TranscriberTheme.spacing2)
                    Color.clear.frame(width: 0, height: 0)
                }
            }
        }
        .transcriberHelp(spoken)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .accessibilityAddTraits(.isHeader)
    }
}

/// The place a page was opened from as a button back to it, and the name of the page after it.
struct TranscriberPageBarCrumb: View {
    let back: String
    let title: String
    let onBack: () -> Void

    var body: some View {
        HStack(spacing: TranscriberTheme.spacing6) {
            Button(action: onBack) {
                TranscriberButtonLabel(back, leading: .caretLeft)
            }
            .buttonStyle(.transcriber(.quiet))
            .fixedSize()
            .transcriberHelp("Back to \(back)")
            .accessibilityLabel("Back to \(back)")
            TranscriberIcon(.caretRight, size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.textTertiary)
                .accessibilityHidden(true)
            Text(title)
                .font(TranscriberTheme.paneTitle())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .transcriberCut(title)
                .transcriberHelp(title)
                .accessibilityAddTraits(.isHeader)
        }
    }
}

extension TranscriberPageBar where Leading == TranscriberPageBarCrumb, Measure == AnyView {
    /// The form of a page inside a page: a step back, the name and the controls.
    init(back: String, title: String, onBack: @escaping () -> Void, @ViewBuilder controls: () -> Controls) {
        self.init(leading: TranscriberPageBarCrumb(back: back, title: title, onBack: onBack),
                  measure: AnyView(Color.clear.frame(width: rem(TranscriberPageBarMetrics.titleMinimum), height: 0)),
                  controls: controls())
    }
}

/// The tabs of a page bar. They stand at their own width while they fit, and a row that is wider
/// than the whole bar scrolls and keeps the open tab in sight.
struct TranscriberPageBarTabs<Option: Hashable>: View {
    let options: [Option]
    @Binding var selection: Option
    let accessibilityLabel: String
    let title: (Option) -> String
    let shortcut: (Option) -> TranscriberShortcut?
    /// The height in unzoomed points of the bar the tabs fill.
    var barHeight: CGFloat = TranscriberPageGrid.pageBarHeight

    var body: some View {
        ViewThatFits(in: .horizontal) {
            tabs(scrolls: false)
            tabs(scrolls: true)
        }
    }

    private func tabs(scrolls: Bool) -> some View {
        TranscriberUnderlineTabs(options: options, selection: $selection, accessibilityLabel: accessibilityLabel,
                                 title: title, shortcut: shortcut, showsKeyCaps: false, scrolls: scrolls,
                                 barHeight: barHeight)
    }
}

extension TranscriberPageBar where Leading == TranscriberPageBarTitle, Measure == AnyView {
    /// The title form, with the facts of the page such as "37 meetings". A page whose content
    /// column stands inside a wider margin passes that margin as `inset`, so the title and the
    /// controls share the column edges.
    init(title: String, facts: String? = nil, inset: CGFloat? = nil,
         height: CGFloat = TranscriberPageGrid.pageBarHeight, @ViewBuilder controls: () -> Controls) {
        self.init(leading: TranscriberPageBarTitle(title: title, facts: facts),
                  measure: AnyView(Text(title).font(TranscriberTheme.paneTitle()).transcriberCut(title)
                  .frame(maxWidth: rem(TranscriberPageBarMetrics.titleMinimum))
                  .fixedSize()),
                  controls: controls(), barHeight: height, inset: inset)
    }
}

extension TranscriberPageBar where Measure == AnyView {
    /// The button title form, for a title that opens a picker under the bar. The leading view
    /// owns the title, its facts and the mark that it opens, and `measureTitle` is the width the
    /// controls count against before they take a second line.
    init(measureTitle: String, inset: CGFloat? = nil,
         @ViewBuilder leading: () -> Leading, @ViewBuilder controls: () -> Controls) {
        self.init(leading: leading(),
                  measure: AnyView(Text(measureTitle).font(TranscriberTheme.title2Semibold()).transcriberCut(measureTitle)
                  .frame(maxWidth: rem(TranscriberPageBarMetrics.titleMinimum))
                  .fixedSize()),
                  controls: controls(), inset: inset)
    }

    /// The search form. The field fills what the controls leave. A page that draws more than the
    /// field at the left names the least width of that whole part, and a page whose list has
    /// another side margin than the bar's own passes it as `inset`.
    init(least: CGFloat? = nil, inset: CGFloat? = nil, height: CGFloat = TranscriberPageGrid.pageBarHeight,
         @ViewBuilder search: () -> Leading, @ViewBuilder controls: () -> Controls) {
        self.init(leading: search(),
                  measure: AnyView(Color.clear.frame(width: least ?? rem(TranscriberPageBarMetrics.searchMinimum),
                                                     height: 0)),
                  controls: controls(), barHeight: height, inset: inset)
    }

    /// The tabs form. The tabs fill the height of the bar, so the underline of the open one lies
    /// on the hairline and there is no second rule.
    init<Option: Hashable>(tabs options: [Option], selection: Binding<Option>, accessibilityLabel: String,
                           title: @escaping (Option) -> String,
                           shortcut: @escaping (Option) -> TranscriberShortcut? = { _ in nil },
                           height: CGFloat = TranscriberPageGrid.pageBarHeight,
                           @ViewBuilder controls: () -> Controls) where Leading == TranscriberPageBarTabs<Option> {
        let tabs = TranscriberPageBarTabs(options: options, selection: selection, accessibilityLabel: accessibilityLabel,
                                          title: title, shortcut: shortcut, barHeight: height)
        self.init(leading: tabs, measure: AnyView(Color.clear.frame(width: 0, height: 0)), controls: controls(),
                  keepsLeadingWhole: true, barHeight: height)
    }
}
