// ───────────────────────────────────────────────────────────────
// MODULE: Settings Row Layout
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// MARK: - 1. IMPORTS
import SwiftUI

// MARK: - 2. SETTINGS LAYOUT
/// Shared Settings layout. Roles and sizes follow the shared typography roles.
enum SettingsLayout {
    /// Bounded column for menus, text fields and compound controls. Switches use their intrinsic width.
    static var controlWidth: CGFloat { rem(275) }
    /// The narrowest and widest menu of a settings card. Text fields keep the wider column above.
    static let menuMinimumWidth: CGFloat = 160
    static let menuMaximumWidth: CGFloat = 240

    /// The one width the menus of a card take: wide enough for the longest name among them,
    /// between the card's smallest and largest menu widths.
    static func menuWidth(names: [String]) -> CGFloat {
        let choices = names.map { TranscriberAction(id: $0, title: $0, symbol: "") }
        let fitted = TranscriberMenuTriggerLayout.popUpWidth(choices: choices, width: nil)
        return min(max(fitted, menuMinimumWidth), menuMaximumWidth)
    }

    /// The one width the menus of the given settings take, from the longest choice name of
    /// every definition in the card.
    static func menuWidth(definitions: [TranscriberSetting], ids: [String]) -> CGFloat {
        var names: [String] = []
        for id in ids {
            guard let setting = definitions.first(where: { $0.id == id }) else { continue }
            names += setting.choices.map(\.label)
        }
        return menuWidth(names: names)
    }
    /// Height of a row's first line. Labels and controls are centred in it, so controls
    /// line up with the label rather than with the label and its description.
    static var firstLineHeight: CGFloat { TranscriberTheme.controlHeight }
    static var columnSpacing: CGFloat { TranscriberTheme.spacing20 }
    /// Content narrower than this stacks bounded controls beneath their labels.
    /// Scales with zoom, so the breakpoint compares in unzoomed points like a CSS media query.
    static var stackedContentWidth: CGFloat { rem(540) }

    /// Whether a page whose form is `contentWidth` wide stacks its bounded controls. On the
    /// Settings page the form sits beside the section list, so this is the form
    /// column's width, not the window's.
    static func stacksControls(contentWidth: CGFloat) -> Bool {
        contentWidth < stackedContentWidth
    }
}

// MARK: - 3. SETTINGS ENVIRONMENT
private struct SettingsStacksControlsKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    /// Set once by the Settings page from its content width; rows do not measure themselves.
    var settingsStacksControls: Bool {
        get { self[SettingsStacksControlsKey.self] }
        set { self[SettingsStacksControlsKey.self] = newValue }
    }

    /// How the settings pieces below draw a group. The flat form is the settings look. Cards stay
    /// the default for every other page.
    var settingsGroupStyle: SettingsGroupStyle {
        get { self[SettingsGroupStyleKey.self] }
        set { self[SettingsGroupStyleKey.self] = newValue }
    }

    /// The one width the menus of the card around a setting take, in unzoomed points. Nil lets
    /// each menu fit its own longest name.
    var settingsCardMenuWidth: CGFloat? {
        get { self[SettingsCardMenuWidthKey.self] }
        set { self[SettingsCardMenuWidthKey.self] = newValue }
    }
}

private struct SettingsCardMenuWidthKey: EnvironmentKey {
    static let defaultValue: CGFloat? = nil
}

// MARK: - 4. SETTINGS GROUP STYLE
/// Two looks for a group of settings. Cards suit pages that hold a few settings. The flat form
/// draws a gray heading over rows with a hairline between them and a hairline under the last one.
enum SettingsGroupStyle {
    case card
    case form

    /// The form shares the heading, row height, note size and switch size.
    var isForm: Bool { self != .card }
}

private struct SettingsGroupStyleKey: EnvironmentKey {
    static let defaultValue = SettingsGroupStyle.card
}

// MARK: - 5. SETTINGS FORM METRICS
/// The numbers of the settings form: the centred form column, hairlines standing 10 points in
/// from its edges and its text and controls 20 points in, 46 point rows (60 with a description,
/// hairline included) in the form, and the two line ladder step as the least height elsewhere.
/// Labels and form headings are both the 14 point semibold style, and descriptions are 12 points.
enum SettingsFormMetrics {
    static let formHorizontalInset: CGFloat = TranscriberPageGrid.gutter
    static let formTopInset: CGFloat = TranscriberStep.space6
    static let rowHeight: CGFloat = 46
    /// A row whose label has one line of description, hairline included.
    static let describedRowHeight: CGFloat = 60
    /// The gap between a label and its description.
    static let descriptionSpacing: CGFloat = TranscriberStep.space3
    /// A label column taller than this has three text lines or more, so its control stands on the
    /// first line. One or two lines centre it.
    static let tallLabelHeight: CGFloat = 46
    /// The icon beside a card group's heading.
    static let headingIconSide: CGFloat = 12
    /// A label's line. The control of a tall row is centred on it.
    static let labelLineHeight: CGFloat = 17
    static let headingTopSpacing: CGFloat = TranscriberStep.space32
    /// The gap between a heading and its first row.
    static let headingBottomSpacing: CGFloat = TranscriberStep.space8
    /// How far a form hairline stands in from the column edge, so it passes the text by this inset.
    static let formLineInset: CGFloat = TranscriberStep.space10
    /// How far a form row's text stands in from its hairline, on the line the heading stands on.
    static let formRowInset: CGFloat = TranscriberStep.space10
    /// How far a form's text and controls stand in from the column edge: the line inset and the
    /// row inset together, the inset a page bar title and its trailing controls keep.
    static let formTextInset: CGFloat = TranscriberStep.space20
    /// A search result row pads its text this far in from its own edge, so the results list sits
    /// this much further out than the form and a found row's text lines up with the form's.
    static let resultRowInset: CGFloat = TranscriberStep.space10
    static let resultRowVerticalInset: CGFloat = TranscriberStep.space8
    static let resultColumnSpacing: CGFloat = TranscriberStep.space12
    /// The form in cards: the heading's gap above and below, its place on the card edge and the
    /// rows' inset inside the card. In the flat form the heading stands this far inside the
    /// hairline, on the row text line.
    static let cardHeadingTopSpacing: CGFloat = TranscriberStep.space24
    static let cardHeadingBottomSpacing: CGFloat = TranscriberStep.space8
    static let cardHeadingInset: CGFloat = TranscriberStep.space10
    static let cardRowInset: CGFloat = TranscriberStep.space16
    /// The one padding a card keeps above its first row and under its last one, the 8 point
    /// spacing step, so a control there never stands against the card's edge. The rows keep
    /// their own height.
    static let cardRowsVerticalInset: CGFloat = TranscriberStep.space8
    /// The loading placeholder's bars: a heading bar and row bars, in unzoomed points.
    static let skeletonHeadingHeight: CGFloat = 10
    static let skeletonBarHeight: CGFloat = 10
    static let skeletonHeadingLineHeight: CGFloat = 18
    /// A search source group's card on the Settings page: its inset around the row plates and
    /// its gap to the next group heading.
    static let resultCardInset: CGFloat = TranscriberStep.space6
    static let resultCardBottomSpacing: CGFloat = TranscriberStep.space8
    /// The space above and below content in a card that is not a row, and the tighter one for a
    /// notice or a disclosure that carries its own box or indent.
    static let cardBlockInset: CGFloat = TranscriberStep.space16
    static let cardBlockCompactInset: CGFloat = TranscriberStep.space12
    /// The gap above a card whose group shows no heading.
    static let headinglessTopSpacing: CGFloat = TranscriberStep.space16
    /// The results list's own inset: the form's, less the row's.
    static var resultListInset: CGFloat { formHorizontalInset - resultRowInset }

    /// Vertical padding that centres a first line of `SettingsLayout.firstLineHeight` in a row
    /// whose hairline is the last of its 40 points, as a CSS border-box row draws it.
    static var rowVerticalPadding: CGFloat { (rem(rowHeight) - 1 - SettingsLayout.firstLineHeight) / 2 }
}

// MARK: - 6. SETTINGS DIVIDER
/// The hairline between two settings rows.
struct SettingsDivider: View {
    @Environment(\.settingsGroupStyle) private var style

    var body: some View {
        if style.isForm {
            TranscriberDivider(tone: .list)
        } else {
            TranscriberDivider()
        }
    }
}

// MARK: - 7. SETTINGS GROUP
/// A heading over a group of settings rows: a card in the default style, a heading over
/// hairline-separated rows ending in a hairline in the form style. `anchor` names the heading
/// so a search result can scroll to it.
struct SettingsGroup<Content: View>: View {
    let title: String
    var icon: NSImage? = nil
    var newFeature: NewFeature? = nil
    var anchor: String? = nil
    /// False where the content names itself. The group keeps its anchor.
    var showsHeading = true
    /// The one width every menu of this group takes, in unzoomed points. Nil lets each menu fit
    /// its own longest name.
    var menuWidth: CGFloat? = nil
    @ViewBuilder let content: Content
    @Environment(\.settingsGroupStyle) private var style

    var body: some View {
        grouped.environment(\.settingsCardMenuWidth, menuWidth)
    }

    @ViewBuilder
    private var grouped: some View {
        if style == .form {
            VStack(alignment: .leading, spacing: 0) {
                if showsHeading {
                    heading
                        .padding(.leading, rem(SettingsFormMetrics.cardHeadingInset))
                        .padding(.top, rem(SettingsFormMetrics.headingTopSpacing))
                        .padding(.bottom, rem(SettingsFormMetrics.headingBottomSpacing))
                }
                anchored(
                    VStack(alignment: .leading, spacing: 0) { content }
                        .frame(maxWidth: .infinity, alignment: .leading))
                SettingsDivider()
            }
            // The hairlines stand the line inset in from the column, so they pass the row text.
            .padding(.horizontal, rem(SettingsFormMetrics.formLineInset))
        } else {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                heading
                TranscriberCard(style: .inset, inset: TranscriberTheme.spacing16) {
                    VStack(alignment: .leading, spacing: 0) { content }
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }

    @ViewBuilder
    private func anchored(_ group: some View) -> some View {
        if let anchor {
            group.id(anchor)
        } else {
            group
        }
    }

    @ViewBuilder
    private var heading: some View {
        if let anchor {
            SettingsSectionHeading(title: title, icon: icon, newFeature: newFeature).id(anchor)
        } else {
            SettingsSectionHeading(title: title, icon: icon, newFeature: newFeature)
        }
    }
}

// MARK: - 8. SETTINGS SECTION HEADING
/// Section heading above a group of settings. The words stay in sentence case in copy, search
/// and VoiceOver. The view draws them in capitals, gray, in the style of a row name, so a heading
/// and the item under it share one size, weight and line height.
struct SettingsSectionHeading: View {
    let title: String
    var icon: NSImage? = nil
    var newFeature: NewFeature? = nil
    /// The style of the row names under the heading. Nil takes the settings row name style.
    var titleFont: Font? = nil
    @Environment(\.settingsGroupStyle) private var style

    var body: some View {
        if style.isForm {
            formHeading
        } else {
            cardHeading
        }
    }

    private var formHeading: some View {
        HStack(spacing: TranscriberTheme.spacing6) {
            Text(title.uppercased())
                .font(titleFont ?? TranscriberTheme.headline())
                .accessibilityLabel(title)
            if let newFeature { NewFeatureBadge(feature: newFeature) }
        }
        .foregroundStyle(TranscriberTheme.textTertiary)
        .accessibilityAddTraits(.isHeader)
    }

    private var cardHeading: some View {
        HStack(spacing: TranscriberTheme.spacing6) {
            if let icon {
                Image(nsImage: icon)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: rem(SettingsFormMetrics.headingIconSide),
                           height: rem(SettingsFormMetrics.headingIconSide))
            }
            Text(title.uppercased())
                .font(titleFont ?? TranscriberTheme.headline())
                .accessibilityLabel(title)
            if let newFeature { NewFeatureBadge(feature: newFeature) }
        }
        .foregroundStyle(TranscriberTheme.textTertiary)
        .padding(.leading, TranscriberTheme.spacing2)
        .accessibilityAddTraits(.isHeader)
    }
}

// MARK: - 9. SETTINGS NOTE
/// Helper or status text. Wraps instead of truncating.
struct SettingsNote: View {
    enum Tone {
        case helper
        case warning
        case error
    }

    let text: String
    var tone: Tone = .helper

    init(_ text: String, tone: Tone = .helper) {
        self.text = text
        self.tone = tone
    }

    var body: some View {
        TranscriberTextWrap(text, mode: .pretty)
            .font(font)
            .foregroundStyle(color)
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Helper text is 12 points in every style. Warnings and errors add the medium weight.
    private var font: Font {
        tone == .helper ? TranscriberTheme.caption() : TranscriberTheme.captionMedium()
    }

    private var color: Color {
        switch tone {
        case .helper: TranscriberTheme.textRow
        case .warning: TranscriberTheme.warningText
        case .error: TranscriberTheme.destructiveText
        }
    }
}

// MARK: - 10. SETTINGS ROW
/// The width a menu control reports to the row around it, in unzoomed points. A menu in a
/// settings card reports its card width, so the row reserves that width and no more. A control
/// that reports nothing is not a menu and keeps the bounded column.
struct SettingsMenuWidthPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat? = nil

    static func reduce(value: inout CGFloat?, nextValue: () -> CGFloat?) {
        value = nextValue() ?? value
    }
}

/// Label on the leading edge, control on the trailing edge, centred on label and description
/// together. From three text lines on, the first control stands on the first line and anything
/// under it follows down.
/// Pass `controlWidth: nil` for switches and other compact controls; they keep their intrinsic
/// width and never stack. Bounded controls move beneath the label in narrow windows.
/// `controlFillsRow` is for an input that holds a path: it takes the whole room right of the
/// words instead of the bounded column, keeping the column spacing to them, and moves beneath
/// the words in narrow windows like a bounded control.
struct SettingsRow<Control: View>: View {
    let label: String
    var description: String? = nil
    /// A description that waits for the person reads as a warning.
    var descriptionTone: SettingsNote.Tone = .helper
    /// The availability slots from a setting definition, drawn in the label column so a
    /// blocked setting keeps its reason and recovery action beside the label.
    var availability: TranscriberSettingAvailability? = nil
    var controlWidth: CGFloat? = SettingsLayout.controlWidth
    /// True lets the control fill the room right of the label instead of keeping `controlWidth`.
    var controlFillsRow = false
    var newFeature: NewFeature? = nil
    /// A row that counts only while another switch or choice is on stands further in, under
    /// the row it depends on. It stays in place while that row is off.
    var isIndented = false
    /// The switch or choice this row depends on, said in the row's name.
    var dependsOn: String? = nil
    @ViewBuilder let control: Control

    @Environment(\.settingsStacksControls) private var stacksControls
    @Environment(\.settingsGroupStyle) private var style
    /// The card width a menu control in this row reported, in unzoomed points.
    @State private var reportedMenuWidth: CGFloat? = nil

    var body: some View {
        let stacked = stacksControls && (controlWidth != nil || controlFillsRow)
        let reservedWidth = reservedControlWidth
        let layout = stacked
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: TranscriberTheme.spacing8))
            : AnyLayout(SettingsRowColumns(spacing: SettingsLayout.columnSpacing,
                                           tallHeight: tallHeight,
                                           firstLineCentre: rem(SettingsFormMetrics.labelLineHeight) / 2,
                                           firstControlHeight: SettingsLayout.firstLineHeight,
                                           rowPadding: verticalPadding,
                                           labelFirst: controlFillsRow))
        // Keep the same children and modifiers across the breakpoint so native
        // editors preserve their first responder, selection and undo history.
        layout {
            labelColumn
                .frame(maxWidth: .infinity, alignment: .leading)
                .layoutPriority(1)
            control
                .fixedSize(horizontal: controlWidth == nil && !controlFillsRow, vertical: false)
                // Stacked, the fixed cap can be wider than the column, so the control caps at
                // the width the column proposes instead. A filling control takes the room the
                // column proposes, beside the words or under them.
                .frame(minWidth: controlFillsRow ? nil : (stacked ? nil : reservedWidth),
                       maxWidth: controlFillsRow ? .infinity : (stacked ? nil : reservedWidth),
                       alignment: stacked || controlFillsRow ? .leading : .trailing)
                .frame(minHeight: SettingsLayout.firstLineHeight)
        }
        .padding(.vertical, verticalPadding)
        // In the form the text stands the row inset inside the hairline, on the heading's line.
        .padding(.horizontal, style.isForm ? rem(SettingsFormMetrics.formRowInset) : 0)
        .padding(.leading, isIndented ? TranscriberTheme.spacing24 : 0)
        .frame(minHeight: describedMinHeight)
        .onPreferenceChange(SettingsMenuWidthPreferenceKey.self) { reportedMenuWidth = $0 }
    }

    /// The width this row reserves for its control. A menu in a card reports its one card width,
    /// so the label uses the room up to that menu. Every other bounded control, text fields
    /// included, keeps the column its caller asked for.
    private var reservedControlWidth: CGFloat? {
        guard let controlWidth else { return nil }
        guard let reportedMenuWidth,
              abs(controlWidth - SettingsLayout.controlWidth) < 0.5 else { return controlWidth }
        return rem(reportedMenuWidth)
    }

    /// The least height of a described row in a form, hairline included.
    private var describedMinHeight: CGFloat? {
        guard style.isForm, isDescribed else { return nil }
        return rem(SettingsFormMetrics.describedRowHeight) - 1
    }

    /// A recovery button in the label column is a control high, not a line of text high, so it
    /// raises the height at which the column counts as three lines.
    private var tallHeight: CGFloat {
        let button = availability?.recovery == nil
            ? 0 : TranscriberTheme.controlHeight - TranscriberTheme.compactControlHeight
        return rem(SettingsFormMetrics.tallLabelHeight) + button
    }

    private var isDescribed: Bool { !(description ?? "").isEmpty || availability != nil }

    private var verticalPadding: CGFloat {
        guard style.isForm else { return TranscriberTheme.spacing4 }
        return isDescribed ? TranscriberTheme.spacing12 : SettingsFormMetrics.rowVerticalPadding
    }

    private var labelColumn: some View {
        VStack(alignment: .leading, spacing: style.isForm ? rem(SettingsFormMetrics.descriptionSpacing) : 0) {
            if !label.isEmpty {
                HStack(spacing: TranscriberTheme.spacing6) {
                    Text(label)
                        .font(TranscriberTheme.headline())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityLabel(dependsOn.map { "\(label), depends on \($0)" } ?? label)
                    if let newFeature { NewFeatureBadge(feature: newFeature) }
                }
                .frame(minHeight: style.isForm && isDescribed ? nil : SettingsLayout.firstLineHeight, alignment: .leading)
            }
            if let description, !description.isEmpty {
                SettingsNote(description, tone: descriptionTone)
            }
            if let availability {
                TranscriberSettingControl.AvailabilitySlots(availability: availability)
            }
        }
    }
}

/// Where the control of a wide row stands against its label column.
enum SettingsRowPlacement {
    /// The control's top, measured from the label column's top. A short column centres the whole
    /// control on itself. A tall one puts the middle of the first control on the first line, so a
    /// status and its button under a menu hang below it instead of pulling the menu above the label.
    static func controlTop(labelHeight: CGFloat, controlHeight: CGFloat, tallHeight: CGFloat,
                           firstLineCentre: CGFloat, firstControlHeight: CGFloat) -> CGFloat {
        guard labelHeight > tallHeight else { return (labelHeight - controlHeight) / 2 }
        return firstLineCentre - min(controlHeight, firstControlHeight) / 2
    }

    /// The height a row adds above its label column for a control that rises above it. Under a
    /// tall column the control first uses the row's own padding, so the words keep the same room
    /// above and below. Beside a short column the row grows by the whole rise, or a control taller
    /// than the words would end nearer to one edge of the row than to the other.
    static func rise(controlTop: CGFloat, labelHeight: CGFloat, tallHeight: CGFloat,
                     rowPadding: CGFloat) -> CGFloat {
        let overhang = max(0, -controlTop)
        return labelHeight > tallHeight ? max(0, overhang - rowPadding) : overhang
    }
}

/// The label and control of a wide row. The control takes its own width first and the label the
/// rest, as before. `labelFirst` reverses that for a control that fills the row: the label keeps
/// the width its words need, the control takes the rest with the spacing between, and never
/// less than the least menu width, so the two never touch.
private struct SettingsRowColumns: Layout {
    let spacing: CGFloat
    let tallHeight: CGFloat
    let firstLineCentre: CGFloat
    let firstControlHeight: CGFloat
    /// The padding the row puts above and below this layout.
    let rowPadding: CGFloat
    var labelFirst = false

    /// The least room a filling control keeps beside the words: the least menu width.
    private var leastControlRoom: CGFloat { rem(SettingsLayout.menuMinimumWidth) }

    private func measure(_ proposal: ProposedViewSize, _ subviews: Subviews) -> (label: CGSize, control: CGSize) {
        guard labelFirst, let width = proposal.width else {
            let control = subviews[1].sizeThatFits(ProposedViewSize(width: proposal.width, height: nil))
            let room = proposal.width.map { max(0, $0 - control.width - spacing) }
            return (subviews[0].sizeThatFits(ProposedViewSize(width: room, height: nil)), control)
        }
        let ideal = subviews[0].sizeThatFits(ProposedViewSize(width: nil, height: nil)).width
        let labelRoom = min(ideal, max(0, width - spacing - leastControlRoom))
        let controlRoom = max(0, width - labelRoom - spacing)
        return (subviews[0].sizeThatFits(ProposedViewSize(width: labelRoom, height: nil)),
                subviews[1].sizeThatFits(ProposedViewSize(width: controlRoom, height: nil)))
    }

    private func controlTop(label: CGSize, control: CGSize) -> CGFloat {
        SettingsRowPlacement.controlTop(labelHeight: label.height, controlHeight: control.height,
                                        tallHeight: tallHeight, firstLineCentre: firstLineCentre,
                                        firstControlHeight: firstControlHeight)
    }

    private func rise(label: CGSize, controlTop: CGFloat) -> CGFloat {
        SettingsRowPlacement.rise(controlTop: controlTop, labelHeight: label.height,
                                  tallHeight: tallHeight, rowPadding: rowPadding)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard subviews.count == 2 else { return .zero }
        let size = measure(proposal, subviews)
        let top = controlTop(label: size.label, control: size.control)
        let height = max(size.label.height, top + size.control.height) + rise(label: size.label, controlTop: top)
        return CGSize(width: proposal.width ?? size.label.width + spacing + size.control.width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 2 else { return }
        let size = measure(ProposedViewSize(width: bounds.width, height: nil), subviews)
        let top = controlTop(label: size.label, control: size.control)
        let origin = bounds.minY + rise(label: size.label, controlTop: top)
        subviews[0].place(at: CGPoint(x: bounds.minX, y: origin), anchor: .topLeading,
                          proposal: ProposedViewSize(width: max(0, bounds.width - size.control.width - spacing),
                                                     height: size.label.height))
        subviews[1].place(at: CGPoint(x: bounds.maxX, y: origin + top), anchor: .topTrailing,
                          proposal: ProposedViewSize(width: size.control.width, height: size.control.height))
    }
}

// MARK: - 11. SETTINGS BLOCK
/// Content among settings rows that is not a row: a notice, a picker, a grid or a list. A row
/// pads itself, so without this such content would sit against its neighbours.
struct SettingsCardBlock<Content: View>: View {
    /// The space above and below in unzoomed points.
    var inset: CGFloat = SettingsFormMetrics.cardBlockInset
    /// Content that counts only while a row over it is on stands further in, as a dependent row does.
    var isIndented = false
    @ViewBuilder let content: Content
    @Environment(\.settingsGroupStyle) private var style

    var body: some View {
        VStack(alignment: .leading, spacing: 0) { content }
            .frame(maxWidth: .infinity, alignment: .leading)
            // In the form the block's text stands on the row text line, inside the hairline.
            .padding(.horizontal, style.isForm ? rem(SettingsFormMetrics.formRowInset) : 0)
            .padding(.leading, isIndented ? TranscriberTheme.spacing24 : 0)
            .padding(.vertical, rem(inset))
    }
}

// MARK: - 12. SETTINGS FORM SKELETON
/// The form's loading placeholder: a heading bar over rows for each of the first two groups, on
/// the same insets and row height as the form, so the rows land without a jump when loading ends.
/// Each row ends in a short bar where its control will stand, at a switch's or a menu's width.
/// In a narrow form a menu row stacks its two bars as the loaded row stacks its menu under its
/// words. VoiceOver hears one Loading settings label, never the bars, and with Reduce Motion the
/// bars hold still.
struct SettingsFormSkeleton: View {
    /// The control a row's trailing bar stands for, in unzoomed points.
    enum Trailing {
        case toggle, menu

        /// The size of the control that lands there: the form switch, or a form menu.
        var width: CGFloat { self == .toggle ? 36 : 275 }
        var height: CGFloat { self == .toggle ? 20 : 28 }
    }

    /// The heading bar width and each row's label bar width and control, in unzoomed points,
    /// mixed the way the first real cards are.
    static let groups: [(heading: CGFloat, rows: [(label: CGFloat, control: Trailing)])] = [
        (156, [(326, .toggle), (400, .toggle)]),
        (188, [(312, .menu), (416, .menu), (252, .toggle), (386, .menu), (356, .toggle), (236, .toggle)]),
    ]

    @Environment(\.settingsStacksControls) private var stacksControls

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(Self.groups.enumerated()), id: \.offset) { _, group in
                bar(width: group.heading, height: SettingsFormMetrics.skeletonHeadingHeight)
                    // The bar stands in the height of the heading's line, so the form does not move.
                    .frame(height: rem(SettingsFormMetrics.skeletonHeadingLineHeight))
                    .padding(.leading, rem(SettingsFormMetrics.cardHeadingInset))
                    .padding(.top, rem(SettingsFormMetrics.headingTopSpacing))
                    .padding(.bottom, rem(SettingsFormMetrics.headingBottomSpacing))
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(group.rows.enumerated()), id: \.offset) { index, row in
                        if index > 0 { SettingsDivider() }
                        skeletonRow(label: row.label, control: row.control)
                    }
                }
                SettingsDivider()
            }
        }
        // The bars land where the form's text and hairlines stand, so loading ends without a jump.
        .padding(.horizontal, rem(SettingsFormMetrics.formLineInset))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Loading settings")
    }

    private func skeletonRow(label: CGFloat, control: Trailing) -> some View {
        // A switch keeps its width and never stacks, in the form and here.
        let stacked = stacksControls && control == .menu
        let layout = stacked
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: TranscriberTheme.spacing8))
            : AnyLayout(HStackLayout(spacing: rem(SettingsFormMetrics.cardRowInset)))
        return layout {
            bar(width: label, height: SettingsFormMetrics.skeletonBarHeight)
                // Stacked, the bar stands in the height of the label's line, as the words will.
                .frame(height: stacked ? SettingsLayout.firstLineHeight : nil)
                .layoutPriority(1)
            if !stacked { Spacer(minLength: 0) }
            TranscriberShimmerBlock(cornerRadius: TranscriberTheme.cornerSmall)
                .frame(width: stacked ? nil : rem(control.width), height: rem(control.height))
        }
        .padding(.vertical, stacked ? SettingsFormMetrics.rowVerticalPadding : 0)
        .padding(.horizontal, rem(SettingsFormMetrics.formRowInset))
        .frame(maxWidth: .infinity, minHeight: rem(TranscriberRowHeight.twoLine.height), alignment: .leading)
    }

    private func bar(width: CGFloat, height: CGFloat) -> some View {
        TranscriberShimmerBlock(cornerRadius: TranscriberTheme.cornerSmall)
            .frame(maxWidth: rem(width), minHeight: rem(height), maxHeight: rem(height))
    }
}
