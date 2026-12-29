// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Underline Tabs
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

/// The tabs keyboard, written once as pure rules so a test reaches it without a window: Left and
/// Right move and open the previous or next tab and wrap at the ends, as React Aria's tabs do,
/// and Home and End jump to the first and last tab.
enum TranscriberUnderlineTabsLogic {
    enum Key: Equatable { case previous, next, first, last }

    static func moved(from index: Int, count: Int, key: Key) -> Int {
        guard count > 0 else { return 0 }
        let current = min(max(index, 0), count - 1)
        switch key {
        case .previous: return (current - 1 + count) % count
        case .next: return (current + 1) % count
        case .first: return 0
        case .last: return count - 1
        }
    }

    /// The tab a key opens, or nil when the key is not a tab key.
    static func target<Option: Hashable>(_ key: Key, from selection: Option, in options: [Option]) -> Option? {
        guard !options.isEmpty else { return nil }
        let index = options.firstIndex(of: selection) ?? 0
        return options[moved(from: index, count: options.count, key: key)]
    }

    /// The one tab that draws the ring. A focused tab button takes it. The row reports focus for
    /// its buttons too, so the selected tab takes the ring only when no button holds focus itself.
    static func showsFocus<Option: Hashable>(_ tab: Option, focusedTab: Option?, rowFocused: Bool, selection: Option) -> Bool {
        guard let focusedTab else { return rowFocused && tab == selection }
        return tab == focusedTab
    }
}

/// Where the scrolling tab strip shows a fade, settled point 21's 24 point form, and how far in
/// from each edge its tabs stand.
enum TranscriberTabStripLogic {
    /// The fade width in unzoomed points, applied through `rem` once.
    static let fadeLength: CGFloat = 24

    /// The room a caret takes at an edge, its glyph and a gap, already scaled by the zoom.
    static var caretRoom: CGFloat { TranscriberTheme.glyphSmall + TranscriberTheme.spacing8 }

    /// The inset at each edge of a strip in a place this wide: the caret's room once the row is
    /// wider than the place, none while it fits. Both edges take it, so the gaps stay equal and a
    /// caret never comes or goes under the tabs while they scroll.
    static func edgeInset(rowWidth: CGFloat, place: CGFloat) -> CGFloat {
        place > 0 && rowWidth > place + 0.5 ? caretRoom : 0
    }

    /// What is left of a place between the two carets, the width whole tabs have to fill.
    static func restingPlace(_ place: CGFloat) -> CGFloat {
        max(place - 2 * caretRoom, 0)
    }

    /// Whether the row is wider than what shows of it. A caret says that more follows, so a row
    /// that fits draws none, whatever offset it reports while it settles. The place counts too,
    /// since the viewport can still read the width it had between two insets.
    static func rowScrolls(rowWidth: CGFloat, viewportWidth: CGFloat, place: CGFloat) -> Bool {
        viewportWidth > 0 && rowWidth > viewportWidth + 0.5 && edgeInset(rowWidth: rowWidth, place: place) > 0
    }

    static func showsLeading(contentMinX: CGFloat) -> Bool {
        contentMinX < -0.5
    }

    static func showsTrailing(contentMaxX: CGFloat, viewportWidth: CGFloat) -> Bool {
        viewportWidth > 0 && contentMaxX > viewportWidth + 0.5
    }
}

/// The named space of the scrolling strip, in which the row reads where it stands in the viewport.
private enum TranscriberTabStripSpace {
    static let name = "transcriber.tabStrip"
}

/// The fade over an edge of the tab strip where more tabs follow. A caret at the outer edge says so
/// too, since a strip that rests on whole tabs can leave only empty padding under the fade.
private struct TranscriberTabStripFade: View {
    let isLeading: Bool

    var body: some View {
        LinearGradient(colors: [TranscriberTheme.backgroundBase,
                                TranscriberTheme.backgroundBase.opacity(0)],
                       startPoint: isLeading ? .leading : .trailing,
                       endPoint: isLeading ? .trailing : .leading)
            .frame(width: rem(TranscriberTabStripLogic.fadeLength))
            // An overlay, so the caret takes no layout width.
            .overlay(alignment: isLeading ? .leading : .trailing) {
                TranscriberIcon(isLeading ? .caretLeft : .caretRight, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textRow)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// A row of tabs that scrolls sideways when it is wider than its place, and keeps the open tab in
/// sight: when the row appears, when another tab opens, and when the window or the zoom changes.
/// A row of equal tabs rests with whole tabs at both edges.
/// The scroller snaps to whole tabs, clips the cut edge and fades twenty-four points where more
/// tabs follow, so a scrolled-off tab leaves no sharp fragment. The carets stand in an inset at
/// each edge, outside the scrolling place, so no tab rests under one. The tabs inside carry their
/// value as `id`.
struct TranscriberTabScroller<ID: Hashable, Row: View>: View {
    let selection: ID
    /// The least width of the row in points when its tabs share the whole place. Nil keeps the
    /// tabs at their own width.
    var sharedMinimum: CGFloat? = nil
    /// The tab to stand at the leading edge, for a row whose tabs fill the place a whole number at
    /// a time. Nil centres the open tab.
    var leadingTab: ID? = nil
    /// A caller that names a `leadingTab` sizes its tabs itself. It sets this once those widths
    /// fill `TranscriberTabStripLogic.restingPlace`, since an inset they do not allow for would
    /// cut the tab at the far edge, which can be the open one.
    var tabsFillRestingPlace = false
    @ViewBuilder let row: () -> Row
    @State private var stripFrame: CGRect = .zero
    @State private var viewportWidth: CGFloat = 0
    @State private var placeWidth: CGFloat = 0

    private var edgeInset: CGFloat {
        guard leadingTab == nil || tabsFillRestingPlace else { return 0 }
        return TranscriberTabStripLogic.edgeInset(rowWidth: stripFrame.width, place: placeWidth)
    }

    /// The width of a row that shares its place: the place itself, or the least width once the
    /// place is narrower, which is what makes the row scroll.
    static func rowWidth(place: CGFloat, minimum: CGFloat) -> CGFloat {
        max(place, minimum)
    }

    private var rowScrolls: Bool {
        TranscriberTabStripLogic.rowScrolls(rowWidth: stripFrame.width, viewportWidth: viewportWidth, place: placeWidth)
    }

    var body: some View {
        ScrollViewReader { reader in
            ScrollView(.horizontal) {
                scrollingRow
            }
            .coordinateSpace(name: TranscriberTabStripSpace.name)
            .scrollIndicators(.hidden)
            .scrollTargetBehavior(.viewAligned)
            .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
            .clipped()
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width in
                viewportWidth = width
                settle(reader)
            }
            .padding(.horizontal, edgeInset)
            .overlay(alignment: .leading) {
                if rowScrolls, TranscriberTabStripLogic.showsLeading(contentMinX: stripFrame.minX) {
                    TranscriberTabStripFade(isLeading: true)
                }
            }
            .overlay(alignment: .trailing) {
                if rowScrolls, TranscriberTabStripLogic.showsTrailing(contentMaxX: stripFrame.maxX, viewportWidth: viewportWidth) {
                    TranscriberTabStripFade(isLeading: false)
                }
            }
            .onChange(of: selection, initial: true) { _, _ in
                settle(reader)
            }
            .onChange(of: leadingTab) { _, _ in
                settle(reader)
            }
            .onChange(of: TranscriberTheme.zoom.factor) { _, _ in
                settle(reader)
            }
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { placeWidth = $0 }
        }
    }

    private func settle(_ reader: ScrollViewProxy) {
        if let leadingTab {
            reader.scrollTo(leadingTab, anchor: .leading)
        } else {
            reader.scrollTo(selection, anchor: .center)
        }
    }

    /// The row at its shared width when it distributes, marked as the snap targets of the strip.
    @ViewBuilder
    private var scrollingRow: some View {
        if let sharedMinimum {
            measured(row()
                .scrollTargetLayout()
                .containerRelativeFrame(.horizontal) { place, _ in
                    Self.rowWidth(place: place, minimum: sharedMinimum)
                })
        } else {
            measured(row().scrollTargetLayout())
        }
    }

    /// Reports the row's frame, which the fades are read from. A geometry preference sent out of
    /// the scroll view does not arrive here, which left both edges without a fade.
    private func measured(_ content: some View) -> some View {
        content.onGeometryChange(for: CGRect.self) { proxy in
            proxy.frame(in: .named(TranscriberTabStripSpace.name))
        } action: { frame in
            stripFrame = frame
        }
    }
}

/// How a tab count after the title draws: a plate, or a plain dimmer number beside it.
enum TranscriberUnderlineTabBadgeStyle {
    case plate, plain
}

/// Tabs over a document: gray labels that turn white under the pointer on a rounded fill, the
/// selected tab white with a 2 point rule under its word, all over one list hairline. Each tab may
/// carry its key cap, and its tooltip names the key too. The room between two words is padding
/// inside the tabs, so their click areas touch.
struct TranscriberUnderlineTabs<Option: Hashable>: View {
    let options: [Option]
    @Binding var selection: Option
    let accessibilityLabel: String
    let title: (Option) -> String
    /// A small plate after the title, such as the count of the Sources tab. Nil draws none.
    var badge: (Option) -> String? = { _ in nil }
    /// The plain style counts a chooser's things without a plate competing with the row titles.
    var badgeStyle: TranscriberUnderlineTabBadgeStyle = .plate
    /// What VoiceOver reads for a tab when it differs from the drawn title, such as whether a
    /// terminal tab's shell is running. Nil reads the title.
    var accessibilityTitle: ((Option) -> String)? = nil
    var shortcut: (Option) -> TranscriberShortcut? = { _ in nil }
    /// A narrow row leaves the key caps out. The tooltip still names each key.
    var showsKeyCaps = true
    /// Lets a row that is wider than its place scroll and keep the open tab in sight. Off where
    /// the caller asks the row for its own width.
    var scrolls = false
    /// Off where a block around the tabs draws the rule itself, across its whole width.
    var drawsRule = true
    /// The height in unzoomed points of a bar the tabs stand in. The labels then sit on its middle
    /// line, the underline lies at its foot and the bar draws the rule.
    var barHeight: CGFloat? = nil
    @FocusState private var isRowFocused: Bool
    @AccessibilityFocusState private var axFocused: Bool
    @FocusState private var focusedTab: Option?

    var body: some View {
        Group {
            if scrolls {
                // The row clips what hangs past it, so it carries the side room inside and the
                // scroller stands that much further out.
                TranscriberTabScroller(selection: selection) {
                    tabs.padding(.horizontal, rem(TranscriberUnderlineTabMetrics.sidePadding))
                }
                .padding(.horizontal, -rem(TranscriberUnderlineTabMetrics.sidePadding))
            } else {
                HStack(spacing: 0) {
                    tabs
                    Spacer(minLength: 0)
                }
            }
        }
        .frame(minHeight: rem(TranscriberUnderlineTabMetrics.height), alignment: .bottom)
        // The rule stays across the whole place while the tabs scroll over it.
        .background(alignment: .bottom) {
            if drawsRule && barHeight == nil {
                Rectangle().fill(TranscriberTheme.listHairline).frame(height: TranscriberTheme.hairline).allowsHitTesting(false)
            }
        }
        .accessibilityFocused($axFocused)
        .transcriberPersonGivenFocus(isFocused: isRowFocused, clearFocus: { isRowFocused = false },
                                     axFocused: { axFocused })
        .focused($isRowFocused)
        .focusEffectDisabled()
        .onKeyPress(.leftArrow) { move(.previous) }
        .onKeyPress(.rightArrow) { move(.next) }
        .onKeyPress(.home) { move(.first) }
        .onKeyPress(.end) { move(.last) }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(accessibilityLabel)
    }

    private var tabs: some View {
        HStack(alignment: .bottom, spacing: 0) {
            ForEach(options, id: \.self) { option in
                TranscriberUnderlineTab(
                    name: title(option),
                    badge: badge(option),
                    badgeStyle: badgeStyle,
                    accessibilityName: accessibilityTitle?(option),
                    shortcut: shortcut(option),
                    showsKeyCap: showsKeyCaps,
                    isSelected: selection == option,
                    showsFocus: TranscriberUnderlineTabsLogic.showsFocus(
                        option, focusedTab: focusedTab, rowFocused: isRowFocused, selection: selection),
                    barHeight: barHeight,
                    gapSides: TranscriberUnderlineTabMetrics.gapSides(
                        at: options.firstIndex(of: option) ?? 0, of: options.count)
                ) {
                    open(option)
                }
                .transcriberTabButtonFocus($focusedTab, equals: option)
                .id(option)
            }
        }
        .frame(minHeight: rem(TranscriberUnderlineTabMetrics.height), alignment: .bottom)
    }

    private func move(_ key: TranscriberUnderlineTabsLogic.Key) -> KeyPress.Result {
        // An arrow leaves from the tab the reader sees ringed, which need not be the open one.
        guard let target = TranscriberUnderlineTabsLogic.target(key, from: focusedTab ?? selection, in: options) else { return .ignored }
        open(target)
        return .handled
    }

    /// Opens a tab and, while a tab button holds focus, moves that focus along with it.
    private func open(_ tab: Option) {
        selection = tab
        if focusedTab != nil { focusedTab = tab }
    }
}

/// The numbers of the tabs, kept apart so the tests read them.
enum TranscriberUnderlineTabMetrics {
    static let labelSize: CGFloat = TranscriberStep.text13
    static let height: CGFloat = 36
    static let underline: CGFloat = 2
    /// The room beside a word inside its tab. Two neighbours make the gap between their words.
    static let sidePadding: CGFloat = TranscriberStep.space10
    /// The part of that room outside the fill, so two fills never touch.
    static let gapPadding: CGFloat = TranscriberStep.space2
    static let fillHeight: CGFloat = TranscriberControlSize.regular.height

    /// The sides on which a tab of a row carries its side room. The first and last words stand on
    /// the content edge, so their fill and click area hang over it instead.
    static func gapSides(at index: Int, of count: Int) -> Edge.Set {
        var sides: Edge.Set = .horizontal
        if index == 0 { sides.remove(.leading) }
        if index == count - 1 { sides.remove(.trailing) }
        return sides
    }
}

struct TranscriberUnderlineTab: View {
    let name: String
    /// A small bordered plate after the name, such as a source count. Nil draws none.
    var badge: String? = nil
    var badgeStyle: TranscriberUnderlineTabBadgeStyle = .plate
    /// What VoiceOver reads when it differs from the drawn name. Nil reads the name.
    var accessibilityName: String? = nil
    let shortcut: TranscriberShortcut?
    var showsKeyCap = true
    let isSelected: Bool
    let showsFocus: Bool
    var barHeight: CGFloat? = nil
    /// The sides where the tab takes room in the row for its side padding.
    var gapSides: Edge.Set = .horizontal
    let action: () -> Void
    @State private var isHovering = false
    @Environment(\.transcriberLooksEnabled) private var isEnabled

    private var ink: Color {
        guard isEnabled else { return TranscriberTheme.textTertiary }
        return isSelected || isHovering ? TranscriberTheme.textPrimary : TranscriberTheme.textLabel
    }

    private var spokenName: String {
        guard let badge, !badge.isEmpty else { return name }
        return "\(name), \(badge)"
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: TranscriberTheme.spacing8) {
                word
                    .frame(maxHeight: .infinity)
                    // The rule is as wide as the word with its count. A key cap is a hint.
                    .overlay(alignment: .bottom) {
                        Rectangle()
                            .fill(isSelected ? TranscriberTheme.accent : Color.clear)
                            .opacity(isEnabled ? 1 : TranscriberTheme.disabledGraphic)
                            .frame(height: rem(TranscriberUnderlineTabMetrics.underline))
                            .allowsHitTesting(false)
                    }
                if showsKeyCap, let shortcut {
                    TranscriberShortcutHint(shortcut: shortcut)
                        .opacity(isEnabled ? (isSelected ? 1 : 0.7) : TranscriberTheme.disabledGraphic)
                }
            }
            .frame(height: rem(barHeight ?? TranscriberUnderlineTabMetrics.height))
            .padding(.horizontal, rem(TranscriberUnderlineTabMetrics.sidePadding))
            .contentShape(Rectangle())
        }
        .buttonStyle(TranscriberUnderlineTabButtonStyle(showsFocus: showsFocus, isHovering: isHovering && isEnabled))
        .onHover { isHovering = $0 }
        .padding(.leading, gapSides.contains(.leading) ? 0 : -rem(TranscriberUnderlineTabMetrics.sidePadding))
        .padding(.trailing, gapSides.contains(.trailing) ? 0 : -rem(TranscriberUnderlineTabMetrics.sidePadding))
        .transcriberHelp(shortcut.map { "\(name) (\($0.label))" } ?? spokenName)
        .accessibilityLabel(accessibilityName ?? spokenName)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }

    private var word: some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            Text(name)
                .transcriberCut(name)
                .fixedSize()
                // One weight in both states, so selecting a tab never shifts its neighbours.
                .font(TranscriberTheme.font(size: TranscriberUnderlineTabMetrics.labelSize, weight: .semibold))
                .foregroundStyle(ink)
            if let badge, !badge.isEmpty {
                if badgeStyle == .plain {
                    Text(badge)
                        .font(TranscriberTheme.font(.caption))
                        .monospacedDigit()
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .transcriberCut(badge)
                        .accessibilityHidden(true)
                } else {
                    Text(badge)
                        .font(TranscriberTheme.metadata())
                        .monospacedDigit()
                        .foregroundStyle(ink)
                        .transcriberCut(badge)
                        .padding(.horizontal, TranscriberTheme.spacing5)
                        .padding(.vertical, TranscriberTheme.spacing2)
                        .background(TranscriberTheme.surfacePrimary, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerBadge))
                        .overlay(RoundedRectangle(cornerRadius: TranscriberTheme.cornerBadge)
                            .stroke(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline).allowsHitTesting(false))
                        .accessibilityHidden(true)
                }
            }
        }
    }
}

// MARK: - TABS WITH ACTIONS
/// Tabs with the actions of the open tab, as one block. The block takes one line, then one line
/// without the tab key caps, and only then the actions under the tabs. The rule always lies at the
/// foot of the tab line, on the same line as the underline of the open tab, so the two never part
/// and neither is drawn through the words of an action.
struct TranscriberUnderlineTabsBlock<Option: Hashable, Actions: View>: View {
    let options: [Option]
    @Binding var selection: Option
    let accessibilityLabel: String
    let title: (Option) -> String
    var shortcut: (Option) -> TranscriberShortcut? = { _ in nil }
    var isTabsDisabled = false
    /// The actions of the open tab. True asks for them from the leading edge, under the tabs.
    @ViewBuilder let actions: (_ isUnderTabs: Bool) -> Actions

    var body: some View {
        ViewThatFits(in: .horizontal) {
            oneLine(showsKeyCaps: true)
            oneLine(showsKeyCaps: false)
            twoLines
        }
    }

    private func oneLine(showsKeyCaps: Bool) -> some View {
        HStack(spacing: TranscriberTheme.spacing12) {
            tabs(showsKeyCaps: showsKeyCaps)
            Spacer(minLength: TranscriberTheme.spacing8)
            actions(false)
        }
        .frame(height: rem(TranscriberUnderlineTabMetrics.height))
        .background(alignment: .bottom) { rule }
    }

    private var twoLines: some View {
        VStack(alignment: .leading, spacing: 0) {
            tabs(showsKeyCaps: false)
                .frame(height: rem(TranscriberUnderlineTabMetrics.height))
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(alignment: .bottom) { rule }
            actions(true)
                .frame(minHeight: rem(TranscriberUnderlineTabMetrics.height))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Behind the tabs, so the underline of the open tab stays on top of it.
    private var rule: some View {
        Rectangle().fill(TranscriberTheme.listHairline).frame(height: TranscriberTheme.hairline)
            .allowsHitTesting(false)
    }

    private func tabs(showsKeyCaps: Bool) -> some View {
        TranscriberUnderlineTabs(options: options, selection: $selection, accessibilityLabel: accessibilityLabel,
                                 title: title, shortcut: shortcut, showsKeyCaps: showsKeyCaps,
                                 drawsRule: false)
            .disabled(isTabsDisabled)
            .fixedSize(horizontal: true, vertical: false)
            .layoutPriority(1)
    }
}

/// A plain tab with the app's 2 point Mist focus ring when keyboard navigation reaches it.
struct TranscriberUnderlineTabButtonStyle: ButtonStyle {
    let showsFocus: Bool
    var isHovering = false

    func makeBody(configuration: Configuration) -> some View {
        TranscriberUnderlineTabChrome(configuration: configuration, showsFocus: showsFocus, isHovering: isHovering)
            .transcriberClickable()
    }
}

/// The fill of a tab under the pointer and while pressed, and its ring. Both stand inside the
/// tab's side room, so two fills never touch and the ring never meets the rule under the word.
private struct TranscriberUnderlineTabChrome: View {
    let configuration: ButtonStyleConfiguration
    let showsFocus: Bool
    let isHovering: Bool
    @Environment(\.transcriberForcedInteractionState) private var forced

    private var face: RoundedRectangle { RoundedRectangle(cornerRadius: TranscriberTheme.cornerTab) }

    private var fill: Color {
        if configuration.isPressed || forced == .pressed { return TranscriberTheme.surfacePrimary }
        return isHovering || forced == .hover ? TranscriberTheme.backgroundHover : .clear
    }

    var body: some View {
        configuration.label
            .background {
                face.fill(fill)
                    .frame(height: rem(TranscriberUnderlineTabMetrics.fillHeight))
                    .padding(.horizontal, rem(TranscriberUnderlineTabMetrics.gapPadding))
            }
            .overlay {
                Color.clear
                    .transcriberFocusRing(face, isFocused: showsFocus, placement: .inside)
                    .frame(height: rem(TranscriberUnderlineTabMetrics.fillHeight))
                    .padding(.horizontal, rem(TranscriberUnderlineTabMetrics.gapPadding))
                    .allowsHitTesting(false)
            }
    }
}

/// The edge of a closed pop-up. It lives with the trigger style that draws it, so a picture built
/// from the style shows the same edge as the control.
enum TranscriberPopUpEdgeLogic {
    /// A form field wears the strong field edge only while it can be opened, so a locked field never
    /// reads as one that waits for a choice. A disabled one takes the faint edge of every disabled
    /// control beside it.
    static func edge(isFormField: Bool, looksEnabled: Bool) -> Color {
        guard looksEnabled else { return TranscriberTheme.listBorder }
        return isFormField ? TranscriberTheme.borderStrong : TranscriberTheme.surfaceBorder
    }
}

/// The face of a pop-up or menu trigger. The height comes first, then one fill behind the label:
/// every fill is opaque, so one drawn over the label would blank the title of an open control.
/// `height` and `corner` are plain points for a trigger with a size of its own. Without them the
/// trigger is as high and as round as every other control.
struct TranscriberTriggerButtonStyle: ButtonStyle {
    var isOpen: Bool
    var isFocused: Bool
    var isHovering: Bool
    var height: CGFloat? = nil
    var corner: CGFloat? = nil
    var isEnabled: Bool
    var size: TranscriberControlSize = .regular
    /// Wears the edge of a form field, for a pop-up in one column with fields.
    var isFormField = false

    func makeBody(configuration: Configuration) -> some View {
        TranscriberTriggerButtonFace(
            configuration: configuration, isOpen: isOpen, isFocused: isFocused, isHovering: isHovering,
            isEnabled: isEnabled, isFormField: isFormField, minHeight: height.map { rem($0) } ?? rem(size.height),
            cornerRadius: corner.map { rem($0) } ?? TranscriberTheme.cornerMedium)
            .preference(key: TranscriberTriggerSurfaceKey.self, value: true)
            .transcriberClickable()
    }

    /// The one fill of the face. An open trigger looks pressed, and a focused one keeps that fill
    /// under its ring. A disabled one rests, whatever else is true.
    static func fill(_ interaction: TranscriberInteraction, isOpen: Bool) -> Color {
        guard interaction.looksEnabled else { return TranscriberTheme.surfacePrimary }
        if isOpen || interaction.showsFocus { return TranscriberTheme.surfaceSelected }
        switch interaction.state {
        case .pressed: return TranscriberTheme.surfaceSelected
        case .highlighted: return TranscriberTheme.backgroundHover
        case .rest, .disabled: return TranscriberTheme.surfacePrimary
        }
    }
}

/// Draws the trigger as a view, because a button style itself cannot read the forced state.
private struct TranscriberTriggerButtonFace: View {
    let configuration: ButtonStyleConfiguration
    let isOpen: Bool
    let isFocused: Bool
    let isHovering: Bool
    let isEnabled: Bool
    let isFormField: Bool
    let minHeight: CGFloat
    let cornerRadius: CGFloat
    @Environment(\.transcriberForcedInteractionState) private var forced

    private var interaction: TranscriberInteraction {
        TranscriberInteraction(isHovered: isHovering, isPressed: configuration.isPressed,
                               isFocused: isFocused, isEnabled: isEnabled, forced: forced)
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius)
        configuration.label
            .frame(minHeight: minHeight)
            .background {
                shape.fill(TranscriberTriggerButtonStyle.fill(interaction, isOpen: isOpen))
            }
            .overlay {
                // The open fill is the pressed one, so the stronger edge is what tells the two apart.
                shape.strokeBorder(isOpen && interaction.looksEnabled
                                   ? TranscriberTriggerChromeLogic.edge(isOpen: true, looksEnabled: true)
                                   : TranscriberPopUpEdgeLogic.edge(isFormField: isFormField,
                                                                    looksEnabled: interaction.looksEnabled),
                                   lineWidth: TranscriberTheme.hairline)
                    .allowsHitTesting(false)
            }
            .transcriberFocusRing(shape, isFocused: isFocused)
    }
}
