// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Segmented Control
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// One button group: equal buttons joined into one bar with one outer edge and a line between
// them. The chosen button takes the selected surface and white, the others stay gray, so the
// choice reads without an outline. A key cap stands after the name of a choice that has one.
// The keyboard is the WAI-ARIA radio group: arrows move and choose, Home and End jump to the
// ends, and the chosen button carries the selected trait to VoiceOver.
// MARK: - 1. IMPORTS
import SwiftUI

// MARK: - 2. LOGIC
/// The pure rules of a segmented control, kept apart so the radio group keys are testable
/// without a window. The arrows wrap at the ends of the list, as a radio group may.
enum TranscriberSegmentedControlLogic {
    /// The option an arrow key moves to from `selection`, or nil when the list is empty or the
    /// selection is not one of its options.
    static func target<Option: Hashable>(from selection: Option, in options: [Option], by offset: Int) -> Option? {
        guard !options.isEmpty, let index = options.firstIndex(of: selection) else { return nil }
        let count = options.count
        return options[((index + offset) % count + count) % count]
    }

    /// The option Home or End jump to.
    static func edge<Option>(in options: [Option], last: Bool) -> Option? {
        last ? options.last : options.first
    }
}

// MARK: - 3. CONTROL
struct TranscriberSegmentedControl<Option: Hashable>: View {
    /// `.regular` is 28 pt and `.compact` is 22 pt for a dense panel. `.control` is as high as a
    /// button, field or pop-up of that size, for a group that shares a row with them.
    enum Size: Equatable {
        case regular, compact
        case control(TranscriberControlSize)

        var controlSize: TranscriberControlSize {
            switch self {
            case .regular: return .regular
            case .compact: return .compact
            case .control(let size): return size
            }
        }
    }

    let options: [Option]
    @Binding var selection: Option
    let accessibilityLabel: String
    let size: Size
    /// Stretches the group to its column with equal shares, for a stack of groups that share one
    /// width in a narrow panel.
    let fillsWidth: Bool
    let title: (Option) -> String
    let symbol: (Option) -> String?
    let shortcut: (Option) -> TranscriberShortcut?
    /// The VoiceOver name of a button whose visible title is empty, such as an icon-only view
    /// switch, so its name never comes from a glyph.
    let accessibilityTitle: (Option) -> String?
    /// Options that stand for an unset default, such as Provider default, which VoiceOver says.
    let unset: (Option) -> Bool
    /// A tooltip of its own for a button. Nil keeps the name of an icon-only one.
    let help: (Option) -> String?
    /// The width of the glyph of an icon-only button, in plain points, where a narrow card needs
    /// it narrower than the padding would make it.
    let glyphWidth: CGFloat?
    /// False where arrows must not act, such as a switch that changes a running recording.
    let arrowsChoose: Bool
    @Environment(\.transcriberLooksEnabled) private var isEnabled
    @Environment(\.transcriberForcedInteractionState) private var forcedInteraction
    @Environment(\.transcriberZoomExempt) private var exempt
    @FocusState private var focusedOption: Option?
    /// Actual size under the notch preview and other exempt surfaces, and the main window zoom elsewhere.
    private var m: TranscriberMetrics { exempt ? .fixed : .live }

    init(
        options: [Option],
        selection: Binding<Option>,
        accessibilityLabel: String,
        size: Size = .regular,
        fillsWidth: Bool = false,
        title: @escaping (Option) -> String,
        symbol: @escaping (Option) -> String? = { _ in nil },
        shortcut: @escaping (Option) -> TranscriberShortcut? = { _ in nil },
        accessibilityTitle: @escaping (Option) -> String? = { _ in nil },
        unset: @escaping (Option) -> Bool = { _ in false },
        help: @escaping (Option) -> String? = { _ in nil },
        glyphWidth: CGFloat? = nil,
        arrowsChoose: Bool = true
    ) {
        self.options = options
        self._selection = selection
        self.accessibilityLabel = accessibilityLabel
        self.size = size
        self.fillsWidth = fillsWidth
        self.title = title
        self.symbol = symbol
        self.shortcut = shortcut
        self.accessibilityTitle = accessibilityTitle
        self.unset = unset
        self.help = help
        self.glyphWidth = glyphWidth
        self.arrowsChoose = arrowsChoose
    }

    private var isControlEnabled: Bool { isEnabled && forcedInteraction != .disabled }
    private var segmentHeight: CGFloat { m.rem(size.controlSize.height) }
    private var plainSegmentHeight: CGFloat { size.controlSize.height }
    private var segmentPadding: CGFloat { size.controlSize == .compact ? m.spacing10 : m.spacing12 }

    private func shape(of option: Option) -> TranscriberControlShape {
        .joined(m.cornerGroup,
                leading: option == options.first, trailing: option == options.last)
    }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.self) { option in
                segment(option)
                    // The lines and the edge lie over the buttons and take no room, so the bar is
                    // as wide as its buttons at every zoom.
                    .overlay(alignment: .leading) {
                        if option != options.first {
                            Rectangle()
                                .fill(TranscriberTheme.surfaceBorder)
                                .frame(width: TranscriberTheme.hairline)
                                .allowsHitTesting(false)
                                .accessibilityHidden(true)
                        }
                    }
                    // The focused button draws its ring over its neighbours.
                    .zIndex(focusedOption == option ? 1 : 0)
            }
        }
        // The names set the width, so a tight row shortens something else and never a name here.
        .fixedSize(horizontal: !fillsWidth, vertical: true)
        .frame(maxWidth: fillsWidth ? .infinity : nil, alignment: .leading)
        .background(TranscriberTheme.backgroundRaised, in: RoundedRectangle(cornerRadius: m.cornerGroup))
        .overlay {
            RoundedRectangle(cornerRadius: m.cornerGroup)
                .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline)
                .allowsHitTesting(false)
        }
        .opacity(isControlEnabled ? 1 : TranscriberTheme.disabledGraphic)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(accessibilityLabel)
    }

    private func segment(_ option: Option) -> some View {
        let isSelected = selection == option
        let name = accessibilityTitle(option) ?? title(option)
        let key = shortcut(option)
        let tip = help(option) ?? key.map { "\(name) (\($0.label))" }
            ?? (title(option).isEmpty ? name : "")
        return Button {
            choose(option)
        } label: {
            HStack(spacing: m.spacing6) {
                if let symbol = symbol(option) {
                    TranscriberStoredIcon(symbol: symbol, size: m.glyphSmall)
                        .frame(width: title(option).isEmpty ? glyphWidth.map { m.rem($0) } : nil)
                        .accessibilityHidden(true)
                }
                // One weight in both states, so choosing never shifts a width.
                if !title(option).isEmpty {
                    Text(title(option))
                        .font(m.calloutSemibold())
                        .transcriberCut(title(option))
                        .interfaceFact("segmentLabel", element: title(option), text: title(option),
                                       font: TranscriberTheme.nativeFont(size: TranscriberStep.text13, weight: .semibold,
                                                                         scale: m.factor),
                                       textSize: Double(TranscriberTheme.textSize(TranscriberStep.text13, factor: m.factor)),
                                       inkColor: isSelected ? TranscriberTheme.textPrimary : TranscriberTheme.textLabel,
                                       semantic: isSelected ? "chosenTab" : "tabUnchosen",
                                       pointer: "arrow", enabled: isControlEnabled)
                }
                if let key {
                    TranscriberShortcutHint(shortcut: key)
                }
            }
            // Quiet buttons keep the label's own colour, so it is set here for both states.
            .foregroundStyle(isSelected ? TranscriberTheme.textPrimary : TranscriberTheme.textLabel)
            .padding(.horizontal, title(option).isEmpty && glyphWidth != nil ? m.spacing4 : segmentPadding)
            .frame(maxWidth: fillsWidth ? .infinity : nil)
            .frame(height: segmentHeight)
            .background(isSelected ? TranscriberTheme.surfaceSelected : .clear, in: shape(of: option))
            .contentShape(Rectangle())
        }
        // The group is the face, so a disabled button draws none of its own and fades with it.
        .buttonStyle(.transcriber(.quiet, shape: shape(of: option), compresses: false, disabledPlate: false,
                                  usesDefaultHeight: false,
                                  verticalHitOutset: TranscriberHitFloor.verticalOutset(height: plainSegmentHeight)))
        .focused($focusedOption, equals: option)
        .segmentedControlKeys(option, selection: $selection, focused: $focusedOption,
                              options: arrowsChoose ? options : [])
        .transcriberHelp(tip)
        .accessibilityLabel(name)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        .accessibilityValue(isSelected && unset(option) ? Text("Default") : Text(""))
    }

    // MARK: - 3a. SELECTION AND KEYS
    private func choose(_ option: Option) {
        // A button takes the keyboard only while macOS Keyboard navigation is on. Without it SwiftUI
        // hands the request to the first text field of the page and selects all its text.
        if NSApp.isFullKeyboardAccessEnabled { focusedOption = option }
        guard selection != option else { return }
        // A short cross-fade of the fills, which Reduce Motion applies at once.
        TranscriberMotion.perform { selection = option }
    }
}

// MARK: - 4. RADIO GROUP KEYS
private extension View {
    /// The radio group keys on one segment: the arrows move focus to the adjacent segment and
    /// choose it, and Home and End jump to the ends. The selection follows focus.
    func segmentedControlKeys<Option: Hashable>(
        _ option: Option,
        selection: Binding<Option>,
        focused: FocusState<Option?>.Binding,
        options: [Option]
    ) -> some View {
        let move: (Option?) -> KeyPress.Result = { target in
            guard let target else { return .ignored }
            focused.wrappedValue = target
            if selection.wrappedValue != target {
                TranscriberMotion.perform { selection.wrappedValue = target }
            }
            return .handled
        }
        return self
            .onKeyPress(.leftArrow) { move(TranscriberSegmentedControlLogic.target(from: option, in: options, by: -1)) }
            .onKeyPress(.rightArrow) { move(TranscriberSegmentedControlLogic.target(from: option, in: options, by: 1)) }
            .onKeyPress(.upArrow) { move(TranscriberSegmentedControlLogic.target(from: option, in: options, by: -1)) }
            .onKeyPress(.downArrow) { move(TranscriberSegmentedControlLogic.target(from: option, in: options, by: 1)) }
            .onKeyPress(.home) { move(TranscriberSegmentedControlLogic.edge(in: options, last: false)) }
            .onKeyPress(.end) { move(TranscriberSegmentedControlLogic.edge(in: options, last: true)) }
    }
}

extension TranscriberSegmentedControl where Option: CaseIterable, Option.AllCases == [Option] {
    init(
        selection: Binding<Option>,
        accessibilityLabel: String,
        size: Size = .regular,
        title: @escaping (Option) -> String,
        symbol: @escaping (Option) -> String? = { _ in nil },
        shortcut: @escaping (Option) -> TranscriberShortcut? = { _ in nil },
        accessibilityTitle: @escaping (Option) -> String? = { _ in nil }
    ) {
        self.init(
            options: Option.allCases,
            selection: selection,
            accessibilityLabel: accessibilityLabel,
            size: size,
            title: title,
            symbol: symbol,
            shortcut: shortcut,
            accessibilityTitle: accessibilityTitle
        )
    }
}
