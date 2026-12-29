// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Segmented Control
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// One segmented control for the app's two treatments: the switch style, a track of quiet buttons
// on a form or toolbar whose chosen segment takes a button kind, and the keyed style, a
// page-header well with a raised edge, a 7 point radius, 12 point labels and an optional key cap.
// The `style` axis joins the two, following Mantine's SegmentedControl for the data-driven
// segments and Ark UI's Segment Group for the radio group part model (Root, Item, Label).
// The keyboard is the WAI-ARIA radio group: arrows move and choose, Home and End jump to the
// ends, and the chosen segment carries the selected trait to VoiceOver. Every length is a theme token or a
// `rem` step, under the Dark Raycast roles.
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

    /// The face of a segment. An unset selection, such as Provider default, wears the secondary
    /// face, so it reads apart from a chosen value on the selected kind.
    static func segmentKind(isSelected: Bool, isUnset: Bool,
                            selectedKind: TranscriberButtonStyle.Kind) -> TranscriberButtonStyle.Kind {
        guard isSelected else { return .quiet }
        return isUnset ? .secondary : selectedKind
    }

    /// The face of a keyed segment. The chosen segment always takes the tinted plate, so the
    /// page header well and a tinted switch in a form read as one chosen state.
    static func keyedKind(isSelected: Bool) -> TranscriberButtonStyle.Kind {
        segmentKind(isSelected: isSelected, isUnset: false, selectedKind: .tinted)
    }

    /// Whether the whole track draws the focus ring while a segment shows focus, after the
    /// shared focus rule. The segments then suppress their own rings.
    static func showsGroupFocusRing(isFocused: Bool, keyboardNavigation: Bool,
                                    forcedInteraction: TranscriberForcedInteractionState?,
                                    isEnabled: Bool) -> Bool {
        TranscriberFocusRingLogic.shows(
            isFocused: isFocused, keyboardNavigation: keyboardNavigation,
            forced: forcedInteraction == .focused,
            isEnabled: isEnabled && forcedInteraction != .disabled)
    }

    /// Whether a segment draws the selection outline. A tinted or unset selection always carries
    /// it, and a disabled control draws it for every kind because the disabled fill drops the
    /// selected shape, which would leave the chosen segment indistinguishable from the rest.
    static func showsSelectionOutline(isSelected: Bool, selectedKind: TranscriberButtonStyle.Kind,
                                      isEnabled: Bool,
                                      forcedInteraction: TranscriberForcedInteractionState? = nil,
                                      isUnset: Bool = false) -> Bool {
        let isControlEnabled = isEnabled && forcedInteraction != .disabled
        return isSelected && (selectedKind == .tinted || isUnset || !isControlEnabled)
    }
}

// MARK: - 3. CONTROL
struct TranscriberSegmentedControl<Option: Hashable>: View {
    /// How the control is drawn. `switch` is the form and toolbar track, and `keyed` is the page
    /// header well with a key cap per segment.
    enum Style: Equatable {
        case `switch`, keyed
    }

    /// `.regular` is 30 pt for a control alone in its row and `.compact` is 22 pt for a dense panel. `.control` is exactly as high as a button, field or pop-up
    /// of that size, for a switch that shares a row with them.
    enum Size: Equatable {
        case regular, compact
        case control(TranscriberControlSize)
    }

    let options: [Option]
    @Binding var selection: Option
    let accessibilityLabel: String
    /// `.primary` for a switch that is the page's own choice, and `.tinted` for a filter that sits
    /// below a page's primary action. The keyed style ignores it and always takes the tinted plate.
    let selectedKind: TranscriberButtonStyle.Kind
    let size: Size
    let style: Style
    /// Stretches the switch track to its column and keeps the segments at the leading edge, for a
    /// stack of switches that share one width in a narrow panel.
    let fillsWidth: Bool
    let title: (Option) -> String
    let symbol: (Option) -> String?
    let shortcut: (Option) -> TranscriberShortcut?
    /// The VoiceOver name of a segment whose visible title is empty, such as an icon-only view
    /// switch, so its name never comes from a glyph.
    let accessibilityTitle: (Option) -> String?
    /// Options that represent an unset default rather than a chosen value, such as Provider default
    /// on the chat creativity control. The chosen unset segment keeps a quieter secondary face.
    let unset: (Option) -> Bool
    @Environment(\.transcriberLooksEnabled) private var isEnabled
    @Environment(\.transcriberForcedInteractionState) private var forcedInteraction
    @Environment(\.transcriberZoomExempt) private var exempt
    @FocusState private var focusedOption: Option?
    @State private var focusModality = TranscriberFocusModality.shared
    /// Actual size under the notch preview and other exempt surfaces, and the main window zoom elsewhere.
    private var m: TranscriberMetrics { exempt ? .fixed : .live }

    init(
        options: [Option],
        selection: Binding<Option>,
        accessibilityLabel: String,
        selectedKind: TranscriberButtonStyle.Kind = .primary,
        size: Size = .regular,
        style: Style = .`switch`,
        fillsWidth: Bool = false,
        title: @escaping (Option) -> String,
        symbol: @escaping (Option) -> String? = { _ in nil },
        shortcut: @escaping (Option) -> TranscriberShortcut? = { _ in nil },
        accessibilityTitle: @escaping (Option) -> String? = { _ in nil },
        unset: @escaping (Option) -> Bool = { _ in false }
    ) {
        self.options = options
        self._selection = selection
        self.accessibilityLabel = accessibilityLabel
        self.selectedKind = selectedKind
        self.size = size
        self.style = style
        self.fillsWidth = fillsWidth
        self.title = title
        self.symbol = symbol
        self.shortcut = shortcut
        self.accessibilityTitle = accessibilityTitle
        self.unset = unset
    }

    private var trackInset: CGFloat { m.rem(2) }
    /// Concentric with the segment so the gap between segment and track edge stays even.
    private var trackRadius: CGFloat { m.cornerSmall + trackInset }
    private var segmentRadius: CGFloat { m.cornerSmall }

    /// A switch alone in its row is a step taller than one beside a control.
    private static var aloneHeight: CGFloat { 30 }

    /// Segment height inside the track, so with the inset the switch is 30 or 22 pt tall, or as tall as the control beside it.
    private var segmentHeight: CGFloat {
        switch size {
        case .compact: return m.compactControlHeight - trackInset * 2
        case .regular: return m.rem(Self.aloneHeight) - trackInset * 2
        case .control(let size): return m.rem(size.height) - trackInset * 2
        }
    }

    /// The track inset in plain points, so hit maths stays unzoomed until the button style scales it once.
    private var plainTrackInset: CGFloat { TranscriberMetrics.fixed.spacing2 }

    /// The drawn segment height in plain points, before the zoom.
    private var plainSegmentHeight: CGFloat {
        switch size {
        case .compact: return TranscriberControlSize.compact.height - plainTrackInset * 2
        case .regular: return Self.aloneHeight - plainTrackInset * 2
        case .control(let size): return size.height - plainTrackInset * 2
        }
    }
    private var segmentPadding: CGFloat { size == .compact || size == .control(.compact) ? m.spacing8 : m.spacing12 }

    /// One ring for the whole track while any segment shows focus, because a segment ring
    /// cannot fit the 2 point track inset.
    private var showsGroupFocusRing: Bool {
        TranscriberSegmentedControlLogic.showsGroupFocusRing(
            isFocused: focusedOption != nil,
            keyboardNavigation: focusModality.lastInput == .keyboard,
            forcedInteraction: forcedInteraction, isEnabled: isEnabled)
    }

    var body: some View {
        switch style {
        case .`switch`: switchBody
        case .keyed: keyedBody
        }
    }

    // MARK: - 3a. SWITCH STYLE
    private var switchBody: some View {
        HStack(spacing: trackInset) {
            ForEach(options, id: \.self) { option in
                switchSegment(option)
            }
        }
        // Filling the track gives every segment an equal share of it, so no bordered empty room
        // is left at the trailing edge.
        .fixedSize(horizontal: !fillsWidth, vertical: true)
        .frame(maxWidth: fillsWidth ? .infinity : nil, alignment: .leading)
        .padding(trackInset)
        .background {
            RoundedRectangle(cornerRadius: trackRadius)
                .fill(TranscriberTheme.surfacePrimary)
        }
        .overlay {
            RoundedRectangle(cornerRadius: trackRadius)
                .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline)
                .allowsHitTesting(false)
        }
        .transcriberFocusRing(RoundedRectangle(cornerRadius: trackRadius), isFocused: showsGroupFocusRing)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(accessibilityLabel)
    }

    private func switchSegment(_ option: Option) -> some View {
        let isSelected = selection == option
        let isUnset = isSelected && unset(option)
        let kind = TranscriberSegmentedControlLogic.segmentKind(
            isSelected: isSelected, isUnset: isUnset, selectedKind: selectedKind)
        let isControlEnabled = isEnabled && forcedInteraction != .disabled
        return Button {
            choose(option)
        } label: {
            HStack(spacing: m.spacing6) {
                if let symbol = symbol(option) {
                    TranscriberStoredIcon(symbol: symbol, size: m.glyphSmall)
                        .accessibilityHidden(true)
                }
                // One weight in both states, so selecting a segment never shifts its width.
                if !title(option).isEmpty {
                    Text(title(option))
                        .font(m.captionMedium())
                        .interfaceFact("segmentLabel", element: title(option), text: title(option),
                                       font: TranscriberTheme.nativeFont(size: TranscriberStep.text12, weight: .medium,
                                                                         scale: m.factor),
                                       textSize: Double(TranscriberTheme.textSize(TranscriberStep.text12, factor: m.factor)),
                                       inkColor: isSelected ? selectedForeground(unset: isUnset, isControlEnabled: isControlEnabled)
                                           : isControlEnabled ? TranscriberTheme.textSecondary : TranscriberTheme.textTertiary,
                                       semantic: isSelected ? "chosenTab" : "tabUnchosen",
                                       pointer: "arrow", enabled: isControlEnabled)
                }
            }
            // Quiet buttons keep the label's own color, so it is set here for both states.
            .foregroundStyle(isSelected ? selectedForeground(unset: isUnset, isControlEnabled: isControlEnabled)
                : isControlEnabled ? TranscriberTheme.textSecondary : TranscriberTheme.textTertiary)
            .padding(.horizontal, segmentPadding)
            .frame(height: segmentHeight)
            .frame(maxWidth: fillsWidth ? .infinity : nil)
            // A tint alone is a quiet selection cue, so the outline carries the state too.
            .transcriberSelectionOutline(TranscriberSegmentedControlLogic.showsSelectionOutline(
                isSelected: isSelected, selectedKind: selectedKind, isEnabled: isEnabled,
                forcedInteraction: forcedInteraction, isUnset: isUnset), radius: segmentRadius)
        }
        // The track is the plate, so a disabled segment draws no second box inside it.
        .buttonStyle(.transcriber(kind, shape: .rounded(segmentRadius), disabledPlate: false,
                                  usesDefaultHeight: false,
                                  verticalHitOutset: TranscriberHitFloor.verticalOutset(height: plainSegmentHeight),
                                  suppressesFocusRing: showsGroupFocusRing))
        .focused($focusedOption, equals: option)
        .segmentedControlKeys(option, selection: $selection, focused: $focusedOption, options: options)
        // An icon-only segment names itself on hover, as a macOS toolbar glyph button does.
        .transcriberHelp(title(option).isEmpty ? (accessibilityTitle(option) ?? "") : "")
        .accessibilityLabel(accessibilityTitle(option) ?? title(option))
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        .accessibilityValue(isUnset ? Text("Default") : Text(""))
    }

    private func selectedForeground(unset isUnset: Bool, isControlEnabled: Bool) -> Color {
        // The label color is set here, which would otherwise hide the style's disabled color.
        // Both selected and unselected labels share one disabled ink so the chosen one never dims.
        guard isControlEnabled else { return TranscriberTheme.textTertiary }
        if isUnset { return TranscriberTheme.textPrimary }
        if selectedKind == .tinted { return TranscriberTheme.accentText }
        if selectedKind == .primary { return TranscriberTheme.textPrimary }
        return TranscriberTheme.onAccent
    }

    // MARK: - 3b. KEYED STYLE
    private var keyedBody: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.self) { option in
                keyedSegment(option)
            }
        }
        // The names and key caps set the width, so a tight bar shortens its title and never a name here.
        .fixedSize()
        .padding(trackInset)
        .background(TranscriberTheme.backgroundRaised, in: RoundedRectangle(cornerRadius: m.cornerMedium))
        .overlay {
            RoundedRectangle(cornerRadius: m.cornerMedium)
                .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline)
                .allowsHitTesting(false)
        }
        .transcriberFocusRing(RoundedRectangle(cornerRadius: m.cornerMedium), isFocused: showsGroupFocusRing)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(accessibilityLabel)
    }

    private func keyedSegment(_ option: Option) -> some View {
        let isSelected = selection == option
        let isControlEnabled = isEnabled && forcedInteraction != .disabled
        let kind = TranscriberSegmentedControlLogic.keyedKind(isSelected: isSelected)
        let name = accessibilityTitle(option) ?? title(option)
        let key = shortcut(option)
        return Button {
            choose(option)
        } label: {
            HStack(spacing: m.spacing6) {
                Text(title(option))
                    .font(m.captionMedium())
                    // The tinted plate takes its ink from the tint, not from the switch kind above.
                    .foregroundStyle(isSelected ? (isControlEnabled ? TranscriberTheme.accentText : TranscriberTheme.textTertiary)
                                     : isControlEnabled ? TranscriberTheme.textSecondary : TranscriberTheme.textTertiary)
                    .interfaceFact("segmentLabel", element: title(option), text: title(option),
                                   font: TranscriberTheme.nativeFont(size: TranscriberStep.text12, weight: .medium,
                                                                     scale: m.factor),
                                   textSize: Double(TranscriberTheme.textSize(TranscriberStep.text12, factor: m.factor)),
                                   inkColor: isSelected ? (isControlEnabled ? TranscriberTheme.accentText : TranscriberTheme.textTertiary)
                                       : isControlEnabled ? TranscriberTheme.textSecondary : TranscriberTheme.textTertiary,
                                   semantic: isSelected ? "chosenTab" : "tabUnchosen",
                                   pointer: "arrow", enabled: isControlEnabled)
                if let key {
                    TranscriberShortcutHint(shortcut: key)
                }
            }
            .padding(.horizontal, m.spacing10)
            .frame(minHeight: m.controlHeight - trackInset * 2)
            // The tint alone is a quiet selection cue, so the outline carries the state too.
            .transcriberSelectionOutline(TranscriberSegmentedControlLogic.showsSelectionOutline(
                isSelected: isSelected, selectedKind: .tinted, isEnabled: isEnabled,
                forcedInteraction: forcedInteraction), radius: segmentRadius)
            .contentShape(Rectangle())
        }
        .buttonStyle(.transcriber(kind, shape: .rounded(segmentRadius), disabledPlate: false,
                                  usesDefaultHeight: false,
                                  verticalHitOutset: TranscriberHitFloor.verticalOutset(height: plainSegmentHeight),
                                  suppressesFocusRing: showsGroupFocusRing))
        .focused($focusedOption, equals: option)
        .segmentedControlKeys(option, selection: $selection, focused: $focusedOption, options: options)
        .transcriberHelp(key.map { "\(name) (\($0.label))" } ?? name)
        .accessibilityLabel(name)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }

    // MARK: - 3c. SELECTION AND KEYS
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
        selectedKind: TranscriberButtonStyle.Kind = .primary,
        size: Size = .regular,
        style: Style = .`switch`,
        title: @escaping (Option) -> String,
        symbol: @escaping (Option) -> String? = { _ in nil },
        shortcut: @escaping (Option) -> TranscriberShortcut? = { _ in nil },
        accessibilityTitle: @escaping (Option) -> String? = { _ in nil }
    ) {
        self.init(
            options: Option.allCases,
            selection: selection,
            accessibilityLabel: accessibilityLabel,
            selectedKind: selectedKind,
            size: size,
            style: style,
            title: title,
            symbol: symbol,
            shortcut: shortcut,
            accessibilityTitle: accessibilityTitle
        )
    }
}
