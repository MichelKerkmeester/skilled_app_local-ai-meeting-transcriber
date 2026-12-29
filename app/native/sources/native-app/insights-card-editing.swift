// ───────────────────────────────────────────────────────────────
// MODULE: Insights Card Editing
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import SwiftUI

// MARK: - 1. CARD MENU ACTIONS
/// The Cards menu and the Actions panel share these rows. A card without figures stays visible in
/// the list, because its mark and its subtitle explain why the page does not draw it in this period.
enum InsightsCardEditing {
    static func itemID(_ card: InsightsCard) -> String {
        "insights-card-\(card.rawValue)"
    }

    static func menuSections(layout: InsightsCardLayout, available: Set<InsightsCard>,
                             canUndo: Bool, canRedo: Bool,
                             toggle: @escaping (InsightsCard) -> Void,
                             undo: @escaping () -> Void, redo: @escaping () -> Void,
                             reset: @escaping () -> Void) -> [TranscriberActionSection] {
        let cards = InsightsCard.allCases.map { card in
            TranscriberAction(
                id: "insights-card-toggle-\(card.rawValue)",
                title: card.title,
                symbol: card.actionSymbol,
                subtitle: available.contains(card) ? nil : InsightsCopy.CardEditing.noFiguresInThisPeriod,
                mark: layout.hidden.contains(card) ? .off : .on
            ) {
                toggle(card)
            }
        }
        let history = [
            TranscriberAction(id: "insights-layout-undo", title: InsightsCopy.CardEditing.undo, symbol: "arrow.uturn.backward",
                              shortcut: TranscriberActionBarHistory.undoShortcut, isEnabled: canUndo,
                              shortcutIsMenuOwned: true, perform: undo),
            TranscriberAction(id: "insights-layout-redo", title: InsightsCopy.CardEditing.redo, symbol: "arrow.uturn.forward",
                              shortcut: TranscriberActionBarHistory.redoShortcut, isEnabled: canRedo,
                              shortcutIsMenuOwned: true, perform: redo),
        ]
        return [
            TranscriberActionSection(id: "insights-cards", title: InsightsCopy.CardEditing.cards, actions: cards,
                                     kind: .checkbox, staysOpen: true),
            TranscriberActionSection(id: "insights-history", title: InsightsCopy.CardEditing.history, actions: history),
            TranscriberActionSection(id: "insights-reset", actions: [
                TranscriberAction(id: "insights-layout-reset", title: InsightsCopy.CardEditing.resetLayout,
                                  symbol: "arrow.counterclockwise", isEnabled: !layout.isStandard, perform: reset),
            ]),
        ]
    }

    static func cardSections(layout: InsightsCardLayout, card: InsightsCard,
                             move: @escaping (InsightsCard, Int) -> Void,
                             hide: @escaping (InsightsCard) -> Void) -> [TranscriberActionSection] {
        let visible = layout.shown
        let index = visible.firstIndex(of: card)
        return [
            TranscriberActionSection(id: "insights-card-order", title: card.title, actions: [
                TranscriberAction(id: "insights-move-earlier", title: InsightsCopy.CardEditing.moveEarlier, symbol: "arrow.up",
                                  isEnabled: index.map { $0 > 0 } ?? false) {
                    move(card, -1)
                },
                TranscriberAction(id: "insights-move-later", title: InsightsCopy.CardEditing.moveLater, symbol: "arrow.down",
                                  isEnabled: index.map { $0 + 1 < visible.count } ?? false) {
                    move(card, 1)
                },
            ]),
            TranscriberActionSection(id: "insights-card-visibility", actions: [
                TranscriberAction(id: "insights-hide-card", title: InsightsCopy.CardEditing.hide, symbol: "eye.slash") {
                    hide(card)
                },
            ]),
        ]
    }
}

// MARK: - 1b. CARDS PANEL
/// One group of the Cards panel. The groups follow what the cards draw, so a card stands
/// beside the figures it belongs with.
struct InsightsCardPanelGroup: Equatable {
    let title: String
    let cards: [InsightsCard]
}

/// The panel state a reference picture fixes before the panel opens.
struct InsightsCardsPanelRestingState: Equatable {
    /// A header button a picture holds under the pointer.
    enum HeaderButton: Equatable {
        case undo, redo, reset
    }

    var open = false
    var query = ""
    var hovered: InsightsCard? = nil
    var headerHover: HeaderButton? = nil
}

extension InsightsCardEditing {
    /// Every card of the app in its group. The order of the cards on the page carries no
    /// group, so the panel groups them by what they draw.
    static let panelGroups: [InsightsCardPanelGroup] = [
        InsightsCardPanelGroup(title: InsightsCopy.CardEditing.groupActivity,
                               cards: [.periodTotals, .dailyActivity, .streak, .wordScale, .allTimeTotals]),
        InsightsCardPanelGroup(title: InsightsCopy.CardEditing.groupPeople, cards: [.ranking]),
        InsightsCardPanelGroup(title: InsightsCopy.CardEditing.groupBreakdowns,
                               cards: [.apps, .meetingTypes, .models, .words]),
        InsightsCardPanelGroup(title: InsightsCopy.CardEditing.groupMore,
                               cards: [.achievements, .curiosities]),
    ]

    /// The groups whose cards match the search text in their name or their line. A blank
    /// search keeps every group whole.
    static func filteredPanelGroups(query: String) -> [InsightsCardPanelGroup] {
        let text = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !text.isEmpty else { return panelGroups }
        return panelGroups.compactMap { group in
            let cards = group.cards.filter { card in
                card.title.lowercased().contains(text)
                    || InsightsCopy.CardEditing.panelSubtitle(card).lowercased().contains(text)
            }
            return cards.isEmpty ? nil : InsightsCardPanelGroup(title: group.title, cards: cards)
        }
    }

    /// The width the panel takes in a detail column. A column that would leave only a sliver
    /// beside the panel gives the panel the whole column, so no cut words stand beside it.
    static func panelWidth(detailWidth: CGFloat) -> CGFloat {
        let wanted = InsightsPageMetrics.panelWidth
        guard detailWidth > wanted + InsightsPageMetrics.panelSideMinimum else { return max(0, detailWidth) }
        return wanted
    }
}

/// The Cards panel at the trailing edge of the Insights page. It stands over the page, so a
/// switch shows its card behind it at once. The search keeps its own Escape order: the first
/// Escape clears the text and the next one closes the panel.
struct InsightsCardsPanel: View {
    let layout: InsightsCardLayout
    let available: Set<InsightsCard>
    let width: CGFloat
    let canUndo: Bool
    let canRedo: Bool
    let toggle: (InsightsCard) -> Void
    let undo: () -> Void
    let redo: () -> Void
    let reset: () -> Void
    let onClose: () -> Void
    let restingHovered: InsightsCard?
    let restingHeaderHover: InsightsCardsPanelRestingState.HeaderButton?

    @State private var query: String
    @State private var hoveredCard: InsightsCard?
    @FocusState private var searchFocused: Bool

    init(layout: InsightsCardLayout, available: Set<InsightsCard>, width: CGFloat,
         canUndo: Bool, canRedo: Bool,
         toggle: @escaping (InsightsCard) -> Void,
         undo: @escaping () -> Void, redo: @escaping () -> Void, reset: @escaping () -> Void,
         onClose: @escaping () -> Void,
         initialQuery: String = "", restingHovered: InsightsCard? = nil,
         restingHeaderHover: InsightsCardsPanelRestingState.HeaderButton? = nil) {
        self.layout = layout
        self.available = available
        self.width = width
        self.canUndo = canUndo
        self.canRedo = canRedo
        self.toggle = toggle
        self.undo = undo
        self.redo = redo
        self.reset = reset
        self.onClose = onClose
        self.restingHovered = restingHovered
        self.restingHeaderHover = restingHeaderHover
        _query = State(initialValue: initialQuery)
    }

    private var groups: [InsightsCardPanelGroup] {
        InsightsCardEditing.filteredPanelGroups(query: query)
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            TranscriberSearchField(InsightsCopy.Page.searchCardsLabel, text: $query,
                                   isFocused: $searchFocused,
                                   accessibilityLabel: InsightsCopy.Page.searchCardsLabel,
                                   accessibilityIdentifier: "insights.cards.search",
                                   onEmptyEscape: onClose,
                                   chrome: .boxed, showsPlainClearButton: true)
                .padding(.horizontal, TranscriberTheme.spacing20)
                .padding(.bottom, TranscriberTheme.spacing4)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if groups.isEmpty {
                        TranscriberEmptyState(symbol: "magnifyingglass",
                                              title: InsightsCopy.CardEditing.noCardsFound,
                                              layout: .inline)
                            .padding(.leading, TranscriberTheme.spacing8)
                            .padding(.top, TranscriberTheme.spacing12)
                    } else {
                        ForEach(groups, id: \.title) { group in
                            SettingsSectionHeading(title: group.title,
                                                     titleFont: TranscriberTheme.calloutSemibold())
                                .padding(.leading, TranscriberTheme.spacing6)
                                .padding(.top, TranscriberTheme.spacing12)
                                .padding(.bottom, TranscriberTheme.spacing4)
                            ForEach(group.cards, id: \.self) { card in
                                row(card)
                            }
                        }
                    }
                }
                .padding(.horizontal, TranscriberTheme.spacing12)
                .padding(.bottom, TranscriberTheme.spacing12)
            }
            .focusSection()
        }
        .frame(width: width)
        .frame(maxHeight: .infinity)
        .background(TranscriberTheme.backgroundRaised)
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(TranscriberTheme.surfaceBorder)
                .frame(width: TranscriberTheme.hairline)
                .accessibilityHidden(true)
        }
        .transcriberElevation(.floating)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(InsightsCopy.CardEditing.cards)
        .accessibilityAddTraits(.isModal)
        .accessibilityIdentifier("insights.cards.panel")
        .onAppear { searchFocused = true }
    }

    private var header: some View {
        HStack(spacing: TranscriberTheme.spacing2) {
            Text(InsightsCopy.CardEditing.cards)
                .font(TranscriberTheme.headline())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Text(InsightsCopy.CardEditing.countLabel(shown: layout.shown.count,
                                                     total: InsightsCard.allCases.count))
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textSecondary)
                .transcriberCut(InsightsCopy.CardEditing.countLabel(shown: layout.shown.count,
                                                     total: InsightsCard.allCases.count))
            Spacer(minLength: TranscriberTheme.spacing4)
            historyButton(InsightsCopy.CardEditing.undo, mirrored: false, isEnabled: canUndo,
                          shortcut: TranscriberActionBarHistory.undoShortcut, action: undo)
            historyButton(InsightsCopy.CardEditing.redo, mirrored: true, isEnabled: canRedo,
                          shortcut: TranscriberActionBarHistory.redoShortcut, action: redo)
            Button(action: reset) {
                Text(InsightsCopy.CardEditing.reset)
                    .transcriberCut(InsightsCopy.CardEditing.reset)
            }
            .buttonStyle(.transcriber(.quiet, size: .regular, compresses: false, disabledPlate: false))
            .transcriberPictureState(restingHeaderHover == .reset ? .hover : nil)
            .disabled(layout.isStandard)
            .accessibilityLabel(InsightsCopy.CardEditing.reset)
            .accessibilityIdentifier("insights.cards.reset")
            Rectangle()
                .fill(TranscriberTheme.surfaceBorder)
                .frame(width: TranscriberTheme.hairline, height: TranscriberTheme.controlHeight)
                .accessibilityHidden(true)
                .padding(.horizontal, TranscriberTheme.spacing2)
            Button(action: onClose) {
                TranscriberMenuIconLabel(size: TranscriberTheme.spacing32, icon: .x)
            }
            .buttonStyle(.transcriberPlain)
            .transcriberHelp(InsightsCopy.CardEditing.close + " (esc)")
            .accessibilityLabel(InsightsCopy.CardEditing.close)
            .accessibilityIdentifier("insights.cards.close")
        }
        .padding(.leading, TranscriberTheme.spacing20)
        .padding(.trailing, TranscriberTheme.spacing12)
        .frame(height: InsightsPageMetrics.panelHeaderHeight)
    }

    private func historyButton(_ title: String, mirrored: Bool, isEnabled: Bool,
                               shortcut: TranscriberShortcut, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: TranscriberTheme.spacing6) {
                TranscriberIcon(.arrowUUpLeft, size: TranscriberTheme.glyphSmall)
                    .scaleEffect(x: mirrored ? -1 : 1)
                    .accessibilityHidden(true)
                Text(title)
                    .transcriberCut(title)
            }
            .font(TranscriberControlSize.regular.font())
            .padding(.horizontal, TranscriberTheme.spacing6)
        }
        .buttonStyle(.transcriber(.quiet, size: .regular, compresses: false, disabledPlate: false))
        .transcriberPictureState(restingHeaderHover == (mirrored ? InsightsCardsPanelRestingState.HeaderButton.redo
                                                                  : InsightsCardsPanelRestingState.HeaderButton.undo)
            ? .hover : nil)
        .disabled(!isEnabled)
        .transcriberHelp("\(title) (\(shortcut.label))")
        .accessibilityLabel(title)
        .accessibilityIdentifier("insights.cards.\(title.lowercased())")
    }

    /// One row for one card. The whole row is the button, and the switch inside it only
    /// draws the state, so a press anywhere on the row toggles the same card.
    private func row(_ card: InsightsCard) -> some View {
        let isShown = !layout.hidden.contains(card)
        let subtitle = available.contains(card)
            ? InsightsCopy.CardEditing.panelSubtitle(card) : InsightsCopy.CardEditing.noFiguresInThisPeriod
        let isHovered = hoveredCard == card || restingHovered == card
        return Button(action: { toggle(card) }) {
            HStack(spacing: TranscriberTheme.spacing12) {
                InsightsCardThumbnail(card: card)
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                    Text(card.title)
                        .font(TranscriberTheme.calloutSemibold())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .transcriberCut(card.title)
                    Text(subtitle)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                        .transcriberCut(subtitle)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityHidden(true)
                Toggle("", isOn: .constant(isShown))
                    .labelsHidden()
                    .toggleStyle(.transcriberSwitch)
                    .focusable(false)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, TranscriberTheme.spacing8)
            .frame(height: InsightsPageMetrics.panelRowHeight)
            .background(isHovered ? TranscriberTheme.backgroundHover : Color.clear,
                        in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
            .contentShape(Rectangle())
        }
        .buttonStyle(.transcriberPlain)
        .onHover { hovering in
            hoveredCard = hovering ? card : (hoveredCard == card ? nil : hoveredCard)
        }
        .accessibilityLabel(card.title)
        .accessibilityValue(isShown ? InsightsCopy.CardEditing.switchOn : InsightsCopy.CardEditing.switchOff)
        .accessibilityHint(subtitle)
        .accessibilityIdentifier("insights-card-panel-\(card.rawValue)")
    }
}

// MARK: - 2. DRAG STATE
enum InsightsCardDragSource: Equatable, Sendable {
    case grip
    case heading
}

/// The insertion a drag offers. Horizontal rows take a vertical mark, and stacked rows take a
/// horizontal one. The target joins the card inputs when it changes, while the offset stays outside.
struct InsightsDropTarget: Equatable {
    let card: InsightsCard
    let after: Bool
    let horizontal: Bool
}

/// A fixed drag for a reference picture. It carries no preference and writes nothing.
struct InsightsDragRestingState: Equatable {
    let card: InsightsCard
    let offset: CGSize
    var target: InsightsDropTarget? = nil
}

/// How far the held card stands from its place. Only the card's offset reads it, so a pointer step
/// describes neither the page nor a card again.
@MainActor
final class InsightsDragMotion: ObservableObject {
    @Published fileprivate(set) var offset: CGSize = .zero
}

@MainActor
final class InsightsDragSession: ObservableObject {
    @Published private(set) var activeCard: InsightsCard?
    fileprivate(set) var cursorSource: InsightsCardDragSource?
    let motion = InsightsDragMotion()
    private(set) var offset: CGSize {
        get { motion.offset }
        set { if newValue != motion.offset { motion.offset = newValue } }
    }
    @Published private(set) var dropTarget: InsightsDropTarget?

    private var frames: [InsightsCard: CGRect] = [:]
    private var pointerOrigin: CGPoint?
    private var layoutFrame: CGRect?
    private var lastTranslation: CGSize = .zero
    private var commit: ((InsightsCard, InsightsCard, Bool) -> Bool)?
    private var end: ((Bool) -> Void)?

    init(resting: InsightsDragRestingState? = nil) {
        activeCard = resting?.card
        cursorSource = resting == nil ? nil : .grip
        offset = resting?.offset ?? .zero
        dropTarget = resting?.target
    }

    var isActive: Bool { activeCard != nil }

    func updateFrame(_ card: InsightsCard, _ frame: CGRect) {
        frames[card] = frame
        guard activeCard == card, pointerOrigin != nil else { return }
        layoutFrame = frame
        updateOffset()
    }

    func begin(card: InsightsCard, commit: @escaping (InsightsCard, InsightsCard, Bool) -> Bool,
               end: @escaping (Bool) -> Void) {
        guard let frame = frames[card] else { return }
        activeCard = card
        pointerOrigin = CGPoint(x: frame.midX, y: frame.midY)
        layoutFrame = frame
        lastTranslation = .zero
        offset = .zero
        dropTarget = nil
        self.commit = commit
        self.end = end
    }

    func update(card: InsightsCard, translation: CGSize) {
        guard activeCard == card, let origin = pointerOrigin, let current = layoutFrame else { return }
        lastTranslation = translation
        let desired = CGPoint(x: origin.x + translation.width, y: origin.y + translation.height)
        offset = CGSize(width: desired.x - current.midX, height: desired.y - current.midY)
        guard let candidate = target(at: desired, dragging: card, current: current) else { return }
        let next = InsightsDropTarget(card: candidate.card, after: candidate.after, horizontal: candidate.horizontal)
        if next != dropTarget, commit?(card, candidate.card, candidate.after) == true {
            // The dragged card takes the target's former frame when the other cards close the gap.
            layoutFrame = candidate.frame
            frames[card] = candidate.frame
            updateOffset()
        }
        if next != dropTarget { dropTarget = next }
    }

    func finish(keep: Bool) {
        guard activeCard != nil else { return }
        end?(keep)
        cursorSource = nil
        activeCard = nil
        offset = .zero
        dropTarget = nil
        pointerOrigin = nil
        layoutFrame = nil
        lastTranslation = .zero
        commit = nil
        end = nil
    }

    private func updateOffset() {
        guard let origin = pointerOrigin, let current = layoutFrame else { return }
        let desired = CGPoint(x: origin.x + lastTranslation.width, y: origin.y + lastTranslation.height)
        offset = CGSize(width: desired.x - current.midX, height: desired.y - current.midY)
    }

    private func target(at center: CGPoint, dragging card: InsightsCard,
                        current: CGRect) -> (card: InsightsCard, frame: CGRect, after: Bool, horizontal: Bool)? {
        let candidates = frames.filter { $0.key != card && $0.value.contains(center) }
        guard let match = candidates.min(by: { first, second in
            let firstDistance = hypot(first.value.midX - center.x, first.value.midY - center.y)
            let secondDistance = hypot(second.value.midX - center.x, second.value.midY - center.y)
            return firstDistance < secondDistance
        }) else { return nil }
        let frame = match.value
        let horizontal = abs(frame.midY - current.midY) < min(frame.height, current.height) / 2
        let after = horizontal ? center.x >= frame.midX : center.y >= frame.midY
        return (match.key, frame, after, horizontal)
    }
}

// MARK: - 3. EDITING METRICS
enum InsightsCardEditingMetrics {
    static var controlHeight: CGFloat { TranscriberTheme.controlHeight }
    static var gripWidth: CGFloat { rem(NotesEditorMetrics.handleGripWidth) }
    static var controlsGap: CGFloat { TranscriberTheme.spacing4 }
    static var dropMarkerHeight: CGFloat { rem(3) }
    static var dropMarkerReach: CGFloat { TranscriberTheme.spacing2 }
    static var dragMinimumDistance: CGFloat { rem(2) }
}

// MARK: - 4. CARD FLOW LAYOUT
/// Places every card as a direct child of one layout, so a reorder moves its identity rather than
/// rebuilding it inside a new row. The packing rule is the same pure rule the layout tests read.
struct InsightsCardFlowLayout: Layout {
    let cards: [InsightsCard]
    let columns: Int
    let gap: CGFloat

    struct Cache {
        var rows: [[Int]]
        var plan: Plan?
    }

    /// The measures of all cards at one width. A card that changes its size makes the cache new, so
    /// a plan stands for every question about the same width, whatever height comes with it.
    struct Plan {
        let width: CGFloat
        let size: CGSize
        let rowWidths: [[CGFloat]]
        let rowHeights: [CGFloat]
    }

    func makeCache(subviews: Subviews) -> Cache {
        let positions = Dictionary(uniqueKeysWithValues: cards.enumerated().map { ($0.element, $0.offset) })
        let rows = InsightsCardLayout.packing(cards, columns: columns).map { row in
            row.map { positions[$0]! }
        }
        return Cache(rows: rows)
    }

    func updateCache(_ cache: inout Cache, subviews: Subviews) {
        cache = makeCache(subviews: subviews)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) -> CGSize {
        if let plan = cache.plan, plan.width == proposal.width { return plan.size }
        let plan = measure(proposal: proposal, subviews: subviews, rows: cache.rows)
        cache.plan = plan
        return plan.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) {
        let plan: Plan
        if let cached = cache.plan, cached.width == bounds.width {
            plan = cached
        } else {
            plan = measure(proposal: ProposedViewSize(width: bounds.width, height: proposal.height),
                           subviews: subviews, rows: cache.rows)
            cache.plan = plan
        }
        var y = bounds.minY
        for rowIndex in cache.rows.indices {
            let row = cache.rows[rowIndex]
            let widths = plan.rowWidths[rowIndex]
            let height = plan.rowHeights[rowIndex]
            var x = bounds.minX
            for column in row.indices {
                let index = row[column]
                subviews[index].place(at: CGPoint(x: x, y: y), anchor: .topLeading,
                                      proposal: ProposedViewSize(width: widths[column], height: height))
                x += widths[column] + gap
            }
            y += height + gap
        }
    }

    private func measure(proposal: ProposedViewSize, subviews: Subviews, rows: [[Int]]) -> Plan {
        let hasFiniteWidth = proposal.width?.isFinite == true
        let ideal = hasFiniteWidth ? 0 : (rows.map { row in
            row.reduce(0) { $0 + subviews[$1].sizeThatFits(.unspecified).width }
                + gap * CGFloat(max(0, row.count - 1))
        }.max() ?? 0)
        let width = max(0, hasFiniteWidth ? proposal.width! : ideal)
        let widthsByRow = rows.map { rowWidths(row: $0, width: width) }
        let rowHeights = rows.indices.map { rowIndex in
            let row = rows[rowIndex]
            let widths = widthsByRow[rowIndex]
            return row.indices.map { column in
                subviews[row[column]].sizeThatFits(ProposedViewSize(width: widths[column], height: nil)).height
            }.max() ?? 0
        }
        let height = rowHeights.enumerated().reduce(0) { total, entry in
            total + entry.element + (entry.offset + 1 < rowHeights.count ? gap : 0)
        }
        return Plan(width: width, size: CGSize(width: width, height: height),
                    rowWidths: widthsByRow, rowHeights: rowHeights)
    }

    /// A full row divides its width by span. A row that cannot be filled shares its width
    /// among the cards it holds, so a lone card takes the whole row.
    private func rowWidths(row: [Int], width: CGFloat) -> [CGFloat] {
        let spans = row.map { cards[$0].span(columns: columns) }
        let total = CGFloat(spans.reduce(0, +))
        guard total > 0 else { return row.map { _ in max(0, width) } }
        let available = max(0, width - gap * CGFloat(max(0, row.count - 1)))
        return spans.map { available * CGFloat($0) / total }
    }
}

// MARK: - 5. CARD EDITING ACTIONS
/// One card's actions, captured afresh when the layout describes the page again.
struct InsightsCardEditingActions {
    let move: (Int) -> Void
    let hide: () -> Void
    let sections: () -> [TranscriberActionSection]
    let dragChanged: (CGSize) -> Void
    let dragEnded: () -> Void
    var menuOpened: () -> Void = {}
    var menuClosed: () -> Void = {}
}

// MARK: - 6. EDITABLE CARD
/// Adds controls around the existing card content. Pointer hover and the drag offset live here,
/// outside `InsightsCardsInputs`, so moving the pointer does not describe the cards again.
struct InsightsEditableCard<Content: View>: View {
    let card: InsightsCard
    let inputs: InsightsCardsInputs
    let restingHover: Bool
    let focusedCard: FocusState<InsightsCard?>.Binding
    let actions: InsightsCardEditingActions
    let dragSession: InsightsDragSession
    @ViewBuilder let content: () -> Content

    @State private var hovering = false
    @FocusState private var hideFocused: Bool

    private var focused: Bool { inputs.focusedCard == card }
    private var dragging: Bool { inputs.draggedCard == card }
    private var gripDragging: Bool { dragging && dragSession.cursorSource == .grip }
    private var headingDragging: Bool { dragging && dragSession.cursorSource == .heading }
    private var showsControls: Bool { hovering || restingHover || focused || hideFocused || dragging }
    var body: some View {
        content()
            .id(card)
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .contain)
            .accessibilityLabel(InsightsCopy.CardEditing.cardLabel(card.title))
            .accessibilityIdentifier(InsightsCardEditing.itemID(card))
            .accessibilityHint(InsightsCopy.CardEditing.dragHint)
            .accessibilityAction(named: InsightsCopy.CardEditing.moveEarlier) { actions.move(-1) }
            .accessibilityAction(named: InsightsCopy.CardEditing.moveLater) { actions.move(1) }
            .accessibilityAction(named: InsightsCopy.CardEditing.hide) { actions.hide() }
            .transcriberItemContextMenu(
                itemID: InsightsCardEditing.itemID(card),
                title: card.title,
                sections: actions.sections(),
                cornerRadius: TranscriberTheme.cornerLarge,
                onSelect: {
                    focusedCard.wrappedValue = card
                    actions.menuOpened()
                },
                onClose: { actions.menuClosed() }
            )
            .transcriberFocusRing(
                RoundedRectangle(cornerRadius: TranscriberTheme.cornerLarge),
                isFocused: focused,
                placement: .inside
            )
            .overlay(alignment: .topTrailing) { controls }
            .overlay(alignment: .topLeading) { headingDragRegion }
            .overlay(alignment: dropAlignment) { dropMark }
            // Outside the overlays, so the pointer on Hide or the grip still counts as on the card.
            .onHover { hovering = $0 }
            // One path for a resting and a held card: a second branch would give the held card a new
            // identity, and the drag would end with the view that carries it.
            .transcriberElevation(dragging ? .drag : nil)
            .modifier(InsightsDragOffset(isHeld: dragging, motion: dragSession.motion))
            // Outside the offset, so this reads the card's place in the page and never its own drag.
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame in
                dragSession.updateFrame(card, frame)
            }
    }

    private func openMenu() {
        _ = TranscriberSecondaryClickRegistry.shared.trigger(itemID: InsightsCardEditing.itemID(card))
    }

    private func moveWithKeyboard(_ offset: Int) -> KeyPress.Result {
        guard focused else { return .ignored }
        actions.move(offset)
        return .handled
    }

    private var controls: some View {
        HStack(spacing: InsightsCardEditingMetrics.controlsGap) {
            Button(action: openMenu) {
                TranscriberGripDots()
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .frame(width: InsightsCardEditingMetrics.gripWidth,
                           height: InsightsCardEditingMetrics.controlHeight)
                    .contentShape(Rectangle())
                    // A quiet grip at rest, clear under the pointer or the keyboard.
                    .opacity(showsControls ? 1 : TranscriberTheme.opacityLight)
            }
            .buttonStyle(TranscriberRevealedButtonStyle(base: .transcriber(.quiet, compresses: false),
                                                        isVisible: true))
            .insightsCardDrag(actions, dragSession: dragSession, source: .grip)
            .dragHandCursor(identifier: "insights-card-grip-\(card.rawValue)",
                            isDragging: gripDragging, isVisible: showsControls)
            .transcriberHelp(InsightsCopy.CardEditing.dragHelp(card.title))
            .accessibilityLabel(InsightsCopy.CardEditing.reorderLabel(card.title))
            .accessibilityIdentifier("insights-card-grip-\(card.rawValue)")
            // The grip alone holds the card's keyboard place. A focusable card would take the keyboard
            // from the rows, charts and tiles inside it.
            .focusable()
            .focused(focusedCard, equals: card)
            .onKeyPress(.upArrow) { moveWithKeyboard(-1) }
            .onKeyPress(.leftArrow) { moveWithKeyboard(-1) }
            .onKeyPress(.downArrow) { moveWithKeyboard(1) }
            .onKeyPress(.rightArrow) { moveWithKeyboard(1) }
            .onKeyPress(keys: [.return, .space]) { _ in
                openMenu()
                return .handled
            }

            Button(action: actions.hide) {
                TranscriberButtonLabel(InsightsCopy.CardEditing.hide, leading: .eyeSlash)
            }
            .buttonStyle(TranscriberRevealedButtonStyle(base: .transcriber(.secondary), isVisible: showsControls))
            .accessibilityLabel(InsightsCopy.CardEditing.hideLabel(card.title))
            .accessibilityIdentifier("insights-card-hide-\(card.rawValue)")
            .transcriberForcedFocus()
            .focused($hideFocused)
        }
        .padding(.trailing, InsightsPageMetrics.cardPadding)
        .offset(y: -InsightsCardEditingMetrics.controlHeight / 2)
        .allowsHitTesting(showsControls)
        .animation(TranscriberMotion.animation(TranscriberMotion.feedback, reduceMotion: inputs.reduceMotion),
                   value: showsControls)
    }

    /// The heading itself keeps its own drawing and actions. This clear region adds only the drag
    /// gesture. Curiosities attaches the same gesture to its disclosure instead.
    @ViewBuilder
    private var headingDragRegion: some View {
        if card != .curiosities {
            Text(card.title)
                .font(TranscriberTheme.paneTitle())
                .padding(.leading, InsightsPageMetrics.cardPadding)
                .padding(.top, InsightsPageMetrics.cardPadding)
                .contentShape(Rectangle())
                .opacity(0)
                .insightsCardDrag(actions, dragSession: dragSession, source: .heading)
                .dragHandCursor(identifier: "insights-card-heading-\(card.rawValue)",
                                isDragging: headingDragging)
                .accessibilityHidden(true)
        }
    }

    private var dropAlignment: Alignment {
        guard let target = inputs.dropTarget, target.card == card else { return .center }
        if target.horizontal { return target.after ? .trailing : .leading }
        return target.after ? .bottom : .top
    }

    @ViewBuilder
    private var dropMark: some View {
        if let target = inputs.dropTarget, target.card == card, inputs.draggedCard != card {
            if target.horizontal {
                Capsule()
                    .fill(TranscriberTheme.accentText)
                    .frame(width: InsightsCardEditingMetrics.dropMarkerHeight)
                    .frame(maxHeight: .infinity)
                    .padding(.vertical, InsightsPageMetrics.cardPadding)
                    .offset(x: target.after ? InsightsCardEditingMetrics.dropMarkerReach
                            : -InsightsCardEditingMetrics.dropMarkerReach)
                    .allowsHitTesting(false)
            } else {
                Capsule()
                    .fill(TranscriberTheme.accentText)
                    .frame(height: InsightsCardEditingMetrics.dropMarkerHeight)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, InsightsPageMetrics.cardPadding)
                    .offset(y: target.after ? InsightsCardEditingMetrics.dropMarkerReach
                            : -InsightsCardEditingMetrics.dropMarkerReach)
                    .allowsHitTesting(false)
            }
        }
    }
}

/// Moves the held card with the pointer.
private struct InsightsDragOffset: ViewModifier {
    let isHeld: Bool
    @ObservedObject var motion: InsightsDragMotion

    func body(content: Content) -> some View {
        content.offset(isHeld ? motion.offset : .zero)
    }
}

// MARK: - 7. DRAG GESTURE
extension View {
    /// A press still reaches the heading or grip button. Only a drag takes the gesture away from it.
    func insightsCardDrag(_ actions: InsightsCardEditingActions,
                          dragSession: InsightsDragSession? = nil,
                          source: InsightsCardDragSource = .heading) -> some View {
        highPriorityGesture(
            // The held card moves under the pointer, so its own coordinates would move along.
            DragGesture(minimumDistance: InsightsCardEditingMetrics.dragMinimumDistance, coordinateSpace: .global)
                .onChanged { value in
                    if let dragSession, dragSession.activeCard == nil {
                        dragSession.cursorSource = source
                    }
                    actions.dragChanged(value.translation)
                }
                .onEnded { _ in actions.dragEnded() }
        )
    }

    @ViewBuilder
    func insightsCardDrag(_ actions: InsightsCardEditingActions?) -> some View {
        if let actions {
            insightsCardDrag(actions, source: .heading)
        } else {
            self
        }
    }
}

// MARK: - 8. LAYOUT UNDO KEYS
/// Takes Command-Z only while the page itself holds the keyboard. Fields and an open panel receive
/// the event unchanged, and no other key is read.
struct InsightsLayoutUndoKeyMonitor: NSViewRepresentable {
    let isActive: Bool
    let canUndo: Bool
    let canRedo: Bool
    let undo: () -> Void
    let redo: () -> Void

    func makeNSView(context: Context) -> MonitorView {
        let view = MonitorView()
        view.configuration = (isActive, canUndo, canRedo, undo, redo)
        return view
    }

    func updateNSView(_ view: MonitorView, context: Context) {
        view.configuration = (isActive, canUndo, canRedo, undo, redo)
    }

    static func dismantleNSView(_ view: MonitorView, coordinator: ()) {
        view.removeMonitor()
    }

    @MainActor
    final class MonitorView: NSView {
        var configuration: (isActive: Bool, canUndo: Bool, canRedo: Bool,
                             undo: () -> Void, redo: () -> Void)?
        private var monitor: Any?

        override func hitTest(_ point: NSPoint) -> NSView? { nil }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            removeMonitor()
            guard let window else { return }
            monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self, weak window] event in
                guard let self, let window else { return event }
                return MainActor.assumeIsolated { self.handle(event, in: window) }
            }
        }

        func removeMonitor() {
            if let monitor { NSEvent.removeMonitor(monitor) }
            monitor = nil
        }

        private func handle(_ event: NSEvent, in window: NSWindow) -> NSEvent? {
            guard let configuration, configuration.isActive, event.window === window,
                  let shortcut = TranscriberShortcut(keyCode: event.keyCode,
                                                     characters: event.charactersIgnoringModifiers,
                                                     flags: event.modifierFlags) else { return event }
            let isUndo = shortcut == TranscriberActionBarHistory.undoShortcut
            let isRedo = shortcut == TranscriberActionBarHistory.redoShortcut
            guard isUndo || isRedo else { return event }
            guard TranscriberKeyRouting.focus(of: window.firstResponder) == .none else { return event }
            if isUndo, configuration.canUndo {
                configuration.undo()
                return nil
            }
            if isRedo, configuration.canRedo {
                configuration.redo()
                return nil
            }
            return event
        }
    }
}
