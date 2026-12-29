// ───────────────────────────────────────────────────────────────
// MODULE: Pointer And Cut Text
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// What the pointer shows over a control, and the whole text of a line that is cut. Every shared
// style and part reads these, so a new control has both without asking for them.
import AppKit
import SwiftUI

// MARK: - 1. POINTER KIND

enum TranscriberPointerKind: Equatable, Sendable {
    case hand
    case text
    case arrow

    /// A control that takes no click shows the arrow, whatever it would show otherwise.
    static func resolved(_ kind: TranscriberPointerKind, isEnabled: Bool) -> TranscriberPointerKind {
        isEnabled ? kind : .arrow
    }

    var cursor: NSCursor {
        switch self {
        case .hand: NSCursor.pointingHand
        case .text: NSCursor.iBeam
        case .arrow: NSCursor.arrow
        }
    }

    @available(macOS 15.0, *)
    var style: PointerStyle {
        switch self {
        case .hand: .link
        case .text: .horizontalText
        case .arrow: .default
        }
    }
}

/// Lets a test read the pointer each control asks for, since a picture shows none.
@MainActor
enum TranscriberPointerLog {
    static var observer: ((TranscriberPointerKind) -> Void)?
}

// MARK: - 2. POINTER MODIFIER

/// Set inside a floating panel that may never take the keyboard, where the pointer has to be set
/// from the hover because the window manages no pointer styles of its own.
private struct TranscriberPointerByHoverKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    var transcriberPointerByHover: Bool {
        get { self[TranscriberPointerByHoverKey.self] }
        set { self[TranscriberPointerByHoverKey.self] = newValue }
    }
}

/// Sets the pointer from the hover, without any state, so no view runs again as it moves.
private struct TranscriberHoverPointer: ViewModifier {
    private final class Hover { var isInside = false }
    let kind: TranscriberPointerKind
    @State private var hover = Hover()

    func body(content: Content) -> some View {
        content
            .onHover { inside in
                hover.isInside = inside
                (inside ? kind.cursor : NSCursor.arrow).set()
            }
            .onDisappear {
                if hover.isInside { NSCursor.arrow.set() }
                hover.isInside = false
            }
    }
}

private struct TranscriberPointerModifier: ViewModifier {
    let kind: TranscriberPointerKind
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.transcriberPointerByHover) private var byHover

    func body(content: Content) -> some View {
        let resolved = TranscriberPointerKind.resolved(kind, isEnabled: isEnabled)
        let _ = TranscriberPointerLog.observer?(resolved)
        if #available(macOS 15.0, *), !byHover {
            content.pointerStyle(resolved.style)
        } else {
            content.modifier(TranscriberHoverPointer(kind: resolved))
        }
    }
}

extension View {
    /// The pointer over this view: a hand on what a click acts on, a text cursor on the whole of a
    /// field, and the arrow while it is disabled. Drag grips and panel edges keep their own owner.
    func transcriberPointer(_ kind: TranscriberPointerKind = .hand) -> some View {
        modifier(TranscriberPointerModifier(kind: kind))
    }
}

// MARK: - 3. CUT TEXT

enum TranscriberCutTextLogic {
    /// One line is cut when its whole width is more than it got, and a wrapped text when its whole
    /// height at that width is.
    static func isCut(shown: CGSize, whole: CGSize, lines: Int) -> Bool {
        guard shown.width > 0 else { return false }
        return lines == 1 ? whole.width > shown.width + 0.5 : whole.height > shown.height + 0.5
    }

    /// What a tooltip reads: the whole text first when it is cut, then what the control explains.
    static func help(full: String, isCut: Bool, explanation: String) -> String {
        guard isCut else { return explanation }
        return explanation.isEmpty || explanation == full ? full : full + "\n" + explanation
    }
}

private struct TranscriberExplanationKey: EnvironmentKey {
    static let defaultValue = ""
}

extension EnvironmentValues {
    /// The explanation of the control around a text, which follows the whole text in its tooltip.
    var transcriberExplanation: String {
        get { self[TranscriberExplanationKey.self] }
        set { self[TranscriberExplanationKey.self] = newValue }
    }
}

/// True once the pointer has been over the control around a text, which is when a tooltip can be
/// asked for. Nothing is measured before that, so a long list pays nothing for it.
private struct TranscriberMeasuresCutKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    var transcriberMeasuresCut: Bool {
        get { self[TranscriberMeasuresCutKey.self] }
        set { self[TranscriberMeasuresCutKey.self] = newValue }
    }
}

/// Set inside an element whose one tooltip already holds its texts, so a cut line inside it
/// never takes the tooltip over with that line alone.
private struct TranscriberCutIsSpokenAroundKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    var transcriberCutIsSpokenAround: Bool {
        get { self[TranscriberCutIsSpokenAroundKey.self] }
        set { self[TranscriberCutIsSpokenAroundKey.self] = newValue }
    }
}

/// The cut texts inside a control, so the control can give them over its whole area.
struct TranscriberCutTextKey: PreferenceKey {
    static let defaultValue: [String] = []
    static func reduce(value: inout [String], nextValue: () -> [String]) {
        value += nextValue()
    }
}

/// Lets a test read the help a cut text gives, which only a hosted window computes.
@MainActor
enum TranscriberCutTextLog {
    static var observer: ((_ full: String, _ help: String) -> Void)?
}

private struct TranscriberCutState {
    var isHovered = false
    var shown: CGSize = .zero
    var whole: CGSize = .zero
}

private struct TranscriberCutText: ViewModifier {
    let full: String
    let lines: Int
    let truncation: Text.TruncationMode
    @Environment(\.transcriberExplanation) private var explanation
    @Environment(\.transcriberMeasuresCut) private var isAskedAround
    @Environment(\.transcriberCutIsSpokenAround) private var isSpokenAround
    @State private var state = TranscriberCutState()

    func body(content: Content) -> some View {
        let measures = !isSpokenAround && (isAskedAround || state.isHovered)
        if measures {
            let isCut = TranscriberCutTextLogic.isCut(shown: state.shown, whole: state.whole, lines: lines)
            let help = TranscriberCutTextLogic.help(full: full, isCut: isCut, explanation: explanation)
            let _ = TranscriberCutTextLog.observer?(full, help)
            measured(content, isCut: isCut, help: help)
        } else if isSpokenAround {
            content
                .lineLimit(lines)
                .truncationMode(truncation)
        } else {
            content
                .lineLimit(lines)
                .truncationMode(truncation)
                .onHover { inside in
                    if inside, !state.isHovered { state.isHovered = true }
                }
        }
    }

    @ViewBuilder
    private func measured(_ content: Content, isCut: Bool, help: String) -> some View {
        content
            .lineLimit(lines)
            .truncationMode(truncation)
            // A hidden copy at its ideal size says what the whole text would take. It is laid out
            // only once the pointer has asked, and again only when the text or the width changes.
            .background(alignment: .topLeading) {
                content
                    .lineLimit(nil)
                    .fixedSize(horizontal: lines == 1, vertical: true)
                    .onGeometryChange(for: CGSize.self) { $0.size } action: { state.whole = $0 }
                    .hidden()
                    .accessibilityHidden(true)
                    .allowsHitTesting(false)
            }
            .background {
                Color.clear.onGeometryChange(for: CGSize.self) { $0.size } action: { state.shown = $0 }
            }
            .modifier(TranscriberOptionalHelp(text: isCut ? help : nil))
            .preference(key: TranscriberCutTextKey.self, value: isCut ? [full] : [])
    }
}

/// A tooltip only where there is something to say: an empty one would hide the one around it.
private struct TranscriberOptionalHelp: ViewModifier {
    let text: String?

    func body(content: Content) -> some View {
        if let text {
            content.help(text)
        } else {
            content
        }
    }
}

/// Gives the cut texts inside a control over the whole of it.
private struct TranscriberCutHelp: ViewModifier {
    @Environment(\.transcriberExplanation) private var explanation
    @Environment(\.transcriberMeasuresCut) private var isAskedAround
    @State private var cut: [String] = []
    @State private var isHovered = false

    func body(content: Content) -> some View {
        // One chain for both states. A branch here would give the control a new identity on the
        // first hover, and a field someone types in would lose its focus and its cursor.
        content
            .environment(\.transcriberMeasuresCut, isAskedAround || isHovered)
            .onHover { inside in
                if inside, !isHovered { isHovered = true }
            }
            .onPreferenceChange(TranscriberCutTextKey.self) { texts in
                if texts != cut { cut = texts }
            }
            .modifier(TranscriberOptionalHelp(text: cut.isEmpty ? nil : TranscriberCutTextLogic.help(
                full: cut.joined(separator: ", "), isCut: true, explanation: explanation)))
    }
}

extension View {
    /// Draws a text in `lines` lines and, only while it is really cut, gives `full` as its tooltip.
    /// It takes the place of `lineLimit` and `truncationMode`.
    func transcriberCut(_ full: String, lines: Int = 1, truncation: Text.TruncationMode = .tail) -> some View {
        modifier(TranscriberCutText(full: full, lines: lines, truncation: truncation))
    }

    /// The same for a styled text, whose tooltip reads the plain words.
    func transcriberCut(_ full: AttributedString, lines: Int = 1, truncation: Text.TruncationMode = .tail) -> some View {
        transcriberCut(String(full.characters), lines: lines, truncation: truncation)
    }

    /// The tooltip of a control that explains itself. A cut name inside it is read first.
    func transcriberHelp(_ explanation: String) -> some View {
        environment(\.transcriberExplanation, explanation).help(explanation)
    }

    /// One tooltip over a whole element whose texts it already holds. A control inside that has
    /// its own explanation keeps it.
    func transcriberWholeHelp(_ text: String) -> some View {
        environment(\.transcriberCutIsSpokenAround, true).help(text)
    }

    /// Gives the cut texts inside this element over all of it, for one that takes no click.
    func transcriberCutArea() -> some View {
        modifier(TranscriberCutHelp())
    }

    /// What every clickable control has: the hand, and the whole of a cut text over all of it.
    func transcriberClickable() -> some View {
        modifier(TranscriberCutHelp()).transcriberPointer(.hand)
    }
}

// MARK: - 4. PLAIN BUTTON

/// The plain style of the system with the hand and the cut text, for a control that draws itself.
struct TranscriberPlainButtonStyle: PrimitiveButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button(configuration)
            .buttonStyle(PlainButtonStyle())
            .transcriberClickable()
    }
}

extension PrimitiveButtonStyle where Self == TranscriberPlainButtonStyle {
    static var transcriberPlain: TranscriberPlainButtonStyle { TranscriberPlainButtonStyle() }
}
