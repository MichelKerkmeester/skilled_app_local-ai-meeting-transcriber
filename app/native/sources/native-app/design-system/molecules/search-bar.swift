// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Search Bar
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The one search bar of every list screen and of the global search panel: a bare field behind a
// magnifying glass, a clear button while it holds text, an optional gray count and the screen's
// scope chip, with the same focus, clear and Escape rules everywhere.
// MARK: - 1. IMPORTS
import AppKit
import SwiftUI

// MARK: - 2. ESCAPE
enum TranscriberSearchFieldLogic {
    enum EscapeOutcome: Equatable {
        /// Empty the field and keep the caret in it.
        case clear
        /// Give the keyboard back to the list, so the arrows and shortcuts reach it.
        case release
    }

    /// Escape first empties a field that holds text, and only an empty field lets go of the caret.
    static func escape(text: String) -> EscapeOutcome {
        text.isEmpty ? .release : .clear
    }

    /// The clear button shows only while the field holds text, spaces included, since they
    /// still narrow some lists.
    static func showsClearButton(text: String) -> Bool {
        !text.isEmpty
    }

    /// What the clear button leaves: an empty query, so the list shows everything again, with the
    /// caret still in the field, the same as the first Escape.
    static func cleared() -> (text: String, keepsFocus: Bool) {
        ("", true)
    }

    /// The short form of a placeholder for a field too narrow for the full words: the first word
    /// and an ellipsis, so the narrow layout shortens at a word boundary and never cuts a word
    /// mid-letter. A placeholder of one word keeps its own text.
    static func shortPlaceholder(_ placeholder: String) -> String {
        let words = placeholder.split(whereSeparator: { $0.isWhitespace })
        guard let first = words.first, words.count > 1 else { return placeholder }
        return String(first) + "…"
    }

    /// Whether the field editor is composing text through an input method, when a key belongs to
    /// the composition and never to the list.
    @MainActor static func isComposing(in window: NSWindow?) -> Bool {
        (window?.firstResponder as? NSTextView)?.hasMarkedText() == true
    }
}

// MARK: - 3. MATCH COUNT
/// How often a search matches in one item, as the gray accessory of its row: "1 match", "50 matches".
enum TranscriberMatchCount {
    static func label(_ count: Int) -> String {
        count == 1 ? "1 match" : "\(count) matches"
    }

    /// The bar's gray total while a search lists counted items: every match of the listed items,
    /// or nil when nothing was counted.
    static func total(_ counts: some Sequence<Int>) -> String? {
        let sum = counts.reduce(0, +)
        return sum > 0 ? label(sum) : nil
    }

    /// The accessory for `count`, or nil when the item was not counted or matched nowhere countable.
    /// The count draws in its own fixed trailing column, so every row's excerpt truncates at one x.
    static func accessory(_ count: Int?) -> TranscriberListAccessory? {
        guard let count, count > 0 else { return nil }
        return .column(label(count), .matchCount)
    }

    /// The position counter of a stepped search, such as a transcript find bar: `2 of 4` for the
    /// second of four matches and `No matches` when the query matches nothing.
    static func findPosition(_ index: Int?, count: Int) -> String {
        guard count > 0 else { return "No matches" }
        let position = min(max((index ?? 0) + 1, 1), count)
        return "\(position) of \(count)"
    }
}

// MARK: - 3b. PRESET SEARCH
/// A search a list starts with. The app never sets one; the screenshot reference sets one to
/// draw a searched list.
private struct TranscriberPresetSearchKey: EnvironmentKey {
    static let defaultValue: String? = nil
}

extension EnvironmentValues {
    var transcriberPresetSearch: String? {
        get { self[TranscriberPresetSearchKey.self] }
        set { self[TranscriberPresetSearchKey.self] = newValue }
    }
}

// MARK: - 4. SEARCH FIELD
/// Keys a picker-style search field hands to the list it filters instead of the field editor.
/// The field leaves keys to an input method that is still composing marked text.
struct TranscriberSearchFieldKeys {
    /// Up and Down move through a list, or nil where they move the caret in the field.
    var onMove: ((Int) -> Void)?
    var onSubmit: () -> Void = {}
    var onEscape: () -> Void = {}
    /// Tab while the field keeps the keyboard, or nil where Tab moves focus on.
    var onTab: (() -> Void)?
}

/// A search field drawn behind a magnifying glass, with a clear button at its trailing edge while
/// it holds text. A faced field holds the button inside its face, so the box keeps its width. A
/// bare field sits at the list's 14 point size and shows focus with its caret
/// alone. A boxed field fills a sheet or popover and strokes the shared focus ring. Escape empties
/// the field, then gives the keyboard back. A picker field takes the `keys` form, whose Up, Down,
/// Return and Escape drive its list while an input method keeps its own keys. A screen that must
/// keep the keyboard, such as a floating panel, takes Tab with `onTab`.
struct TranscriberSearchField: View {
    let placeholder: String
    /// The short form of the placeholder, drawn when the field is too narrow for the full words.
    let shortPlaceholder: String
    @Binding var text: String
    var isFocused: FocusState<Bool>.Binding
    var accessibilityLabel: String?
    var accessibilityIdentifier: String?
    var onSubmit: (() -> Void)?
    var onTab: (() -> Void)?
    /// Runs in place of letting go of the caret when Escape reaches an empty field, for a field
    /// whose second Escape closes the panel or window it sits in.
    var onEmptyEscape: (() -> Void)?
    /// Picker keys the list answers, or nil for a plain field whose keys stay in the editor.
    var keys: TranscriberSearchFieldKeys?
    var chrome: TranscriberFieldStyle.Chrome
    /// The shared field's type role, carrying both its SwiftUI font and its AppKit face so the
    /// resting text and the editing field stay one point size at every zoom.
    var font: TranscriberTextFont
    /// The height the field shares with the controls beside it.
    var size: TranscriberControlSize
    /// A short word before the clear button, such as "2 of 4" of a stepped search.
    var trailingText: String?
    /// The leading symbol's size in unzoomed points, for a field whose glyphs sit a step
    /// smaller than the list bar's. Nil keeps the field chrome's size for its chrome.
    var leadingSymbolSize: CGFloat? = nil
    /// True while a search of the field's words is running, which shows as a spinner.
    var isSearching = false

    /// A plain field whose keys stay in the editor, with optional submit, tab and empty-Escape
    /// callbacks. The picker callbacks belong to the `keys` initializer instead.
    init(
        _ placeholder: String,
        text: Binding<String>,
        isFocused: FocusState<Bool>.Binding,
        accessibilityLabel: String? = nil,
        accessibilityIdentifier: String? = nil,
        onSubmit: (() -> Void)? = nil,
        onTab: (() -> Void)? = nil,
        onEmptyEscape: (() -> Void)? = nil,
        chrome: TranscriberFieldStyle.Chrome = .bare,
        font: TranscriberTextFont = .body,
        size: TranscriberControlSize = .regular,
        trailingText: String? = nil,
        shortPlaceholder: String? = nil,
        leadingSymbolSize: CGFloat? = nil,
        isSearching: Bool = false
    ) {
        self.placeholder = placeholder
        self.shortPlaceholder = shortPlaceholder ?? TranscriberSearchFieldLogic.shortPlaceholder(placeholder)
        self.isSearching = isSearching
        self.trailingText = trailingText
        self.leadingSymbolSize = leadingSymbolSize
        _text = text
        self.isFocused = isFocused
        self.accessibilityLabel = accessibilityLabel
        self.accessibilityIdentifier = accessibilityIdentifier
        self.onSubmit = onSubmit
        self.onTab = onTab
        self.onEmptyEscape = onEmptyEscape
        self.keys = nil
        self.chrome = chrome
        self.font = font
        self.size = size
    }

    /// A picker field whose Up, Down, Return and Escape drive `keys` instead of the editor. The
    /// picker callbacks live only in `keys`, so this form takes none of the plain field callbacks
    /// and cannot pass one the picker branch would silently drop.
    init(
        _ placeholder: String,
        text: Binding<String>,
        isFocused: FocusState<Bool>.Binding,
        accessibilityLabel: String? = nil,
        accessibilityIdentifier: String? = nil,
        keys: TranscriberSearchFieldKeys,
        chrome: TranscriberFieldStyle.Chrome = .bare,
        font: TranscriberTextFont = .body,
        size: TranscriberControlSize = .regular,
        shortPlaceholder: String? = nil,
        leadingSymbolSize: CGFloat? = nil
    ) {
        self.placeholder = placeholder
        self.shortPlaceholder = shortPlaceholder ?? TranscriberSearchFieldLogic.shortPlaceholder(placeholder)
        self.leadingSymbolSize = leadingSymbolSize
        _text = text
        self.isFocused = isFocused
        self.accessibilityLabel = accessibilityLabel
        self.accessibilityIdentifier = accessibilityIdentifier
        self.onSubmit = nil
        self.trailingText = nil
        self.onTab = nil
        self.onEmptyEscape = nil
        self.keys = keys
        self.chrome = chrome
        self.font = font
        self.size = size
    }

    private var showsClear: Bool { TranscriberSearchFieldLogic.showsClearButton(text: text) }

    /// A faced field holds its clear button inside the face. A bare field has no face to hold
    /// it, so its button stands beside the field.
    private var clearInsideFace: Bool { showsClear && chrome != .bare }

    private var insideClearButton: AnyView? {
        clearInsideFace
            ? AnyView(TranscriberSearchClearButton(action: clear))
            : nil
    }

    @ViewBuilder
    var body: some View {
        HStack(spacing: TranscriberTheme.spacing6) {
            if let keys {
                PickerFieldBridge(text: $text, isFocused: isFocused, keys: keys,
                                  font: font, zoom: TranscriberTheme.zoom.factor)
                    // SwiftUI drops a focus request that no view is bound to.
                    .focused(isFocused)
                    .focusEffectDisabled()
                    .transcriberPickerField(placeholder, value: text, isFocused: isFocused.wrappedValue,
                                       leadingSymbol: "magnifyingglass", trailingAccessory: insideClearButton,
                                       font: font.font,
                                       accessibilityLabel: accessibilityLabel, chrome: chrome,
                                       leadingSymbolSize: leadingSymbolSize,
                                       shortPlaceholder: shortPlaceholder, size: size)
                    .background(TranscriberCaretAtEndOnFocus(isFocused: isFocused.wrappedValue).accessibilityHidden(true))
                    .accessibilityIdentifier(accessibilityIdentifier ?? "")
            } else {
                PickerFieldBridge(text: $text, isFocused: isFocused,
                                  keys: TranscriberSearchFieldKeys(
                                      onSubmit: { onSubmit?() },
                                      onEscape: { escapeField() },
                                      onTab: onTab),
                                  font: font, zoom: TranscriberTheme.zoom.factor)
                    // SwiftUI drops a focus request that no view is bound to.
                    .focused(isFocused)
                    .focusEffectDisabled()
                    .transcriberPickerField(placeholder, value: text, isFocused: isFocused.wrappedValue,
                                       leadingSymbol: "magnifyingglass", trailingAccessory: insideClearButton,
                                       font: font.font,
                                       accessibilityLabel: accessibilityLabel, chrome: chrome,
                                       leadingSymbolSize: leadingSymbolSize,
                                       shortPlaceholder: shortPlaceholder, size: size)
                    .background(TranscriberCaretAtEndOnFocus(isFocused: isFocused.wrappedValue).accessibilityHidden(true))
                    .accessibilityIdentifier(accessibilityIdentifier ?? "")
            }
            if let trailingText {
                Text(trailingText)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .monospacedDigit()
                    .transcriberCut(trailingText)
                    .fixedSize()
            }
            if isSearching {
                ProgressView().transcriberSpinner()
                    .accessibilityHidden(true)
            }
            if showsClear && chrome == .bare {
                TranscriberSearchClearButton(action: clear)
            }
        }
        .interfaceFact("searchField", element: accessibilityLabel ?? placeholder,
                       text: text.isEmpty ? placeholder : text,
                       font: font.nativeFont(scale: TranscriberTheme.zoom.factor),
                       textStep: TranscriberTextStep.named(points: font.size) ?? .text13,
                       semantic: text.isEmpty ? "hint" : "value",
                       container: accessibilityIdentifier, focused: isFocused.wrappedValue)
    }

    private func escapeField() {
        switch TranscriberSearchFieldLogic.escape(text: text) {
        case .clear: text = ""
        case .release:
            if let onEmptyEscape { onEmptyEscape() } else { isFocused.wrappedValue = false }
        }
    }

    private func clear() {
        let cleared = TranscriberSearchFieldLogic.cleared()
        text = cleared.text
        if cleared.keepsFocus { isFocused.wrappedValue = true }
    }
}

/// The native field behind a shared search field. The AppKit field keeps editing,
/// undo and input methods, and hands the list keys to `keys` only once no input method is
/// composing marked text.
struct PickerFieldBridge: NSViewRepresentable {
    @Binding var text: String
    var isFocused: FocusState<Bool>.Binding
    let keys: TranscriberSearchFieldKeys
    /// The shared field's type role, which supplies the AppKit face at the field's zoom.
    var font: TranscriberTextFont = .body
    /// A stored zoom value read when the parent builds this field, so a zoom change reaches update.
    var zoom: CGFloat = TranscriberTheme.zoom.factor

    private var nativeFont: NSFont {
        font.nativeFont(scale: zoom)
    }

    func makeCoordinator() -> TranscriberSearchFieldPickerCoordinator {
        TranscriberSearchFieldPickerCoordinator(keys: keys)
    }

    func makeNSView(context: Context) -> NSTextField {
        let field = NSTextField()
        field.isBordered = false
        field.drawsBackground = false
        field.isBezeled = false
        field.focusRingType = .none
        field.lineBreakMode = .byTruncatingTail
        field.cell?.usesSingleLineMode = true
        field.setContentHuggingPriority(.defaultLow, for: .horizontal)
        field.delegate = context.coordinator
        field.font = nativeFont
        context.coordinator.appliedFont = nativeFont
        DispatchQueue.main.async { [weak field] in
            guard let field, let window = field.window, isFocused.wrappedValue else { return }
            window.makeFirstResponder(field)
        }
        return field
    }

    func updateNSView(_ field: NSTextField, context: Context) {
        let coordinator = context.coordinator
        coordinator.keys = keys
        let binding = _text
        coordinator.onTextChange = { newValue in
            if binding.wrappedValue != newValue { binding.wrappedValue = newValue }
        }
        let focus = isFocused
        coordinator.onFocusChange = { [weak field] focused in
            // Another field that took the keyboard clears this state by itself. Writing false then
            // would take the keyboard away from that field.
            if !focused, field?.window?.firstResponder is NSText { return }
            guard !focused, let field, field.window != nil else {
                if focus.wrappedValue != focused { focus.wrappedValue = focused }
                return
            }
            // Editing ends before the next control has the keyboard, and writing false at once
            // takes it from that control too. The next turn knows who holds it, and gives it
            // back to a control the write would have emptied.
            DispatchQueue.main.async { [weak field] in
                guard let field, let window = field.window, focus.wrappedValue else { return }
                let holder = window.firstResponder
                if holder === field || holder === field.currentEditor() { return }
                focus.wrappedValue = false
                guard let next = holder as? NSView else { return }
                DispatchQueue.main.async { if window.firstResponder !== next { window.makeFirstResponder(next) } }
            }
        }
        if coordinator.appliedFont != nativeFont {
            field.font = nativeFont
            coordinator.appliedFont = nativeFont
        }
        if field.stringValue != text, (field.currentEditor() as? NSTextView)?.hasMarkedText() != true {
            field.stringValue = text
        }
        // The shared field style draws the resting text and placeholder itself, so the native
        // field shows its own text only while it edits.
        let showingNative = isFocused.wrappedValue && !text.isEmpty
        field.textColor = showingNative ? NSColor(TranscriberFieldStyle.valueColor) : .clear
        if isFocused.wrappedValue, field.window?.firstResponder !== field.currentEditor(),
           field.window?.firstResponder !== field {
            DispatchQueue.main.async { [weak field] in
                guard let field, let window = field.window, isFocused.wrappedValue else { return }
                window.makeFirstResponder(field)
            }
        }
    }

    /// The field is as high as one line of its own face, which follows the zoom. AppKit draws a
    /// line at the top of its frame, so a taller field would lift the typed words above the glyph.
    func sizeThatFits(_ proposal: ProposedViewSize, nsView: NSTextField, context: Context) -> CGSize? {
        let width = proposal.width.flatMap { $0.isFinite ? $0 : nil } ?? nsView.fittingSize.width
        let height = TranscriberFieldStyle.singleLineHeight(for: nativeFont)
        return CGSize(width: width, height: height)
    }
}

/// The delegate of the picker-style shared field. Tests drive the same delegate the window uses,
/// so keys route to the list exactly once.
final class TranscriberSearchFieldPickerCoordinator: NSObject, NSTextFieldDelegate {
    var keys: TranscriberSearchFieldKeys
    var onTextChange: ((String) -> Void)?
    var onFocusChange: ((Bool) -> Void)?
    var appliedFont: NSFont?

    init(keys: TranscriberSearchFieldKeys = TranscriberSearchFieldKeys()) {
        self.keys = keys
    }

    func controlTextDidBeginEditing(_ notification: Notification) {
        onFocusChange?(true)
    }

    func controlTextDidEndEditing(_ notification: Notification) {
        onFocusChange?(false)
    }

    func controlTextDidChange(_ notification: Notification) {
        guard let field = notification.object as? NSTextField else { return }
        onTextChange?(field.stringValue)
    }

    func control(_ control: NSControl, textView: NSTextView, doCommandBy selector: Selector) -> Bool {
        guard !textView.hasMarkedText() else { return false }
        switch selector {
        case #selector(NSResponder.moveDown(_:)):
            guard let onMove = keys.onMove else { return false }
            onMove(1)
        case #selector(NSResponder.moveUp(_:)):
            guard let onMove = keys.onMove else { return false }
            onMove(-1)
        case #selector(NSResponder.insertNewline(_:)): keys.onSubmit()
        case #selector(NSResponder.cancelOperation(_:)): keys.onEscape()
        case #selector(NSResponder.insertTab(_:)), #selector(NSResponder.insertBacktab(_:)):
            guard let onTab = keys.onTab else { return false }
            onTab()
        default: return false
        }
        return true
    }
}

/// The x at the trailing edge of a search field: a gray circled cross that brightens under the
/// pointer, or a plain cross on a floating panel that asks for it. It never takes the keyboard,
/// so Tab and the caret stay in the field.
private struct TranscriberSearchClearButton: View {
    let action: () -> Void
    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            TranscriberIcon(.x, size: TranscriberTheme.glyphSmall)
                .foregroundStyle(isHovering ? TranscriberTheme.textPrimary : TranscriberTheme.textLabel)
                .frame(width: TranscriberTheme.glyphLarge, height: TranscriberTheme.glyphLarge)
                .background(isHovering ? TranscriberTheme.backgroundHover : .clear,
                            in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
                .contentShape(Rectangle())
        }
        .buttonStyle(.transcriberPlain)
        .focusable(false)
        .onHover { isHovering = $0 }
        .transcriberHelp("Clear search")
        .accessibilityLabel("Clear search")
        .accessibilityIdentifier("search.clear")
    }
}

/// AppKit selects all of a field's text when the field takes the keyboard with text in it. A
/// search field shows only its caret instead, so for a moment after it takes focus a selection
/// of the whole text collapses to a caret at the end. A selection made later, such as Command-A,
/// is left alone. The native field and its field editor also lose the system focus ring, so an
/// active search field never draws a ring or border of any color, in a key window or not.
private struct TranscriberCaretAtEndOnFocus: NSViewRepresentable {
    let isFocused: Bool
    /// How long after focus arrives an automatic select-all still counts as AppKit's.
    static let window: TimeInterval = 0.5

    final class Coordinator {
        var focusedAt: Date?
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeNSView(context: Context) -> NSView { NSView() }

    func updateNSView(_ view: NSView, context: Context) {
        let coordinator = context.coordinator
        guard isFocused else { coordinator.focusedAt = nil; return }
        DispatchQueue.main.async { [weak view] in
            guard let editor = view?.window?.firstResponder as? NSTextView, editor.isFieldEditor else { return }
            editor.focusRingType = .none
            (editor.delegate as? NSView)?.focusRingType = .none
        }
        if coordinator.focusedAt == nil { coordinator.focusedAt = Date() }
        guard let focusedAt = coordinator.focusedAt else { return }
        for delay in [0.0, 0.1, 0.25] {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak view] in
                guard Date().timeIntervalSince(focusedAt) < Self.window,
                      let editor = view?.window?.firstResponder as? NSTextView, editor.isFieldEditor else { return }
                let length = (editor.string as NSString).length
                if length > 0, editor.selectedRange() == NSRange(location: 0, length: length) {
                    editor.setSelectedRange(NSRange(location: length, length: 0))
                }
            }
        }
    }
}

// MARK: - 5. SEARCH BAR
/// The top line of a list screen: the search field, a gray count when one is given, and the
/// screen's accessory, usually its scope chip, on one 48 point line with a hairline under it.
struct TranscriberSearchBar<Accessory: View>: View {
    let placeholder: String
    @Binding var text: String
    var isFocused: FocusState<Bool>.Binding
    var count: String?
    var accessibilityLabel: String?
    var accessibilityIdentifier: String?
    var dragsWindow: Bool
    /// The line's height in unzoomed points, for a floating panel whose search line is taller.
    var height: CGFloat
    /// The field's leading symbol size in unzoomed points, passed to the field.
    var leadingSymbolSize: CGFloat?
    /// True while a search is running, passed to the field.
    var isSearching = false
    var onSubmit: (() -> Void)?
    var onTab: (() -> Void)?
    /// The chrome of the field. A list bar is bare and the bar's hairline is its boundary;
    /// a page whose field stands in the page, as the Dictations feed draws it, takes the
    /// shared search form with its well and resting edge.
    var chrome: TranscriberFieldStyle.Chrome
    let accessory: Accessory

    init(
        _ placeholder: String,
        text: Binding<String>,
        isFocused: FocusState<Bool>.Binding,
        count: String? = nil,
        accessibilityLabel: String? = nil,
        accessibilityIdentifier: String? = nil,
        dragsWindow: Bool = true,
        height: CGFloat = TranscriberListComponentsMetrics.searchBarHeight,
        onSubmit: (() -> Void)? = nil,
        onTab: (() -> Void)? = nil,
        chrome: TranscriberFieldStyle.Chrome = .bare,
        leadingSymbolSize: CGFloat? = nil,
        isSearching: Bool = false,
        @ViewBuilder accessory: () -> Accessory
    ) {
        self.height = height
        self.leadingSymbolSize = leadingSymbolSize
        self.placeholder = placeholder
        _text = text
        self.isFocused = isFocused
        self.count = count
        self.accessibilityLabel = accessibilityLabel
        self.accessibilityIdentifier = accessibilityIdentifier
        self.dragsWindow = dragsWindow
        self.onSubmit = onSubmit
        self.onTab = onTab
        self.chrome = chrome
        self.isSearching = isSearching
        self.accessory = accessory()
    }

    var body: some View {
        HStack(spacing: TranscriberTheme.spacing10) {
            TranscriberSearchField(placeholder, text: $text, isFocused: isFocused,
                              accessibilityLabel: accessibilityLabel,
                              accessibilityIdentifier: accessibilityIdentifier, onSubmit: onSubmit, onTab: onTab,
                              chrome: chrome, leadingSymbolSize: leadingSymbolSize, isSearching: isSearching)
            if let count {
                Text(count)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textLabel)
                    .monospacedDigit()
                    .transcriberCut(count)
                    .fixedSize()
            }
            accessory
        }
        .transcriberListSearchBar(dragsWindow: dragsWindow, height: height)
    }
}

extension TranscriberSearchBar where Accessory == EmptyView {
    init(
        _ placeholder: String,
        text: Binding<String>,
        isFocused: FocusState<Bool>.Binding,
        count: String? = nil,
        accessibilityLabel: String? = nil,
        accessibilityIdentifier: String? = nil,
        dragsWindow: Bool = true,
        onSubmit: (() -> Void)? = nil,
        chrome: TranscriberFieldStyle.Chrome = .bare
    ) {
        self.init(placeholder, text: text, isFocused: isFocused, count: count,
                  accessibilityLabel: accessibilityLabel, accessibilityIdentifier: accessibilityIdentifier,
                  dragsWindow: dragsWindow, onSubmit: onSubmit, chrome: chrome) { EmptyView() }
    }
}
