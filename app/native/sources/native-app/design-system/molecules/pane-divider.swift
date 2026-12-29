// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Pane Divider
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Observation
import SwiftUI

// MARK: - 1. STOP
/// One stop of a pane edge. Stops stand in drawing order from the largest pane to the smallest,
/// and `offset` is how far the edge stands above the first stop in unzoomed points, so a stop
/// nearer the fold carries a smaller value. The host owns what each stop draws.
struct TranscriberPaneDividerStop: Identifiable, Equatable {
    let id: String
    let label: String
    let offset: CGFloat

    init(id: String, label: String, offset: CGFloat) {
        self.id = id
        self.label = label
        self.offset = offset
    }
}

/// The numbers of the pane edge, kept apart so the tests read them.
enum TranscriberPaneDividerMetrics {
    /// The height of the grip zone under a pane in unzoomed points.
    static let edgeHeight: CGFloat = 9
    /// The grip bar a resting edge draws.
    static let gripWidth: CGFloat = 28
    static let gripHeight: CGFloat = 3
    static let gripBottomInset: CGFloat = TranscriberStep.space2
    /// The line a held edge draws across the pane.
    static let heldLineHeight: CGFloat = 2
    /// How far the plate that names the stop stands above the foot of the zone.
    static let heldPlateBottomInset: CGFloat = TranscriberStep.space8
    /// The width of the grab zone of a vertical edge, in unzoomed points.
    static let verticalEdgeWidth: CGFloat = 9
    /// The grip bar a resting vertical edge draws, in unzoomed points.
    static let verticalGripWidth: CGFloat = 3
    static let verticalGripHeight: CGFloat = 28
    /// How far the plate that names a pulled width stands from the held line, in unzoomed points.
    static let verticalPlateInset: CGFloat = TranscriberStep.space12
    /// Half the height of the mark a held edge carries, in unzoomed points, so the mark stays
    /// inside the edge at either end.
    static let heldMarkHalfHeight: CGFloat = 12
    /// One arrow step of a vertical edge, in unzoomed points.
    static let keyboardStep: CGFloat = 8
}

// MARK: - 2. LOGIC
/// The stop rules of the pane edge as pure values: the nearest stop to a pulled offset, and the
/// stop an arrow or a VoiceOver step moves to. Up grows the pane, Down shrinks it, and both stop
/// at the ends instead of wrapping.
enum TranscriberPaneDividerLogic {
    /// The stop whose offset stands nearest to `offset`, with the first stop winning a tie.
    static func nearestIndex(offset: CGFloat, stops: [TranscriberPaneDividerStop]) -> Int {
        guard !stops.isEmpty else { return 0 }
        var best = 0
        var bestDistance = abs(stops[0].offset - offset)
        for index in stops.indices.dropFirst() {
            let distance = abs(stops[index].offset - offset)
            if distance < bestDistance {
                best = index
                bestDistance = distance
            }
        }
        return best
    }

    /// The frame of the held line inside its zone: from the leading edge across the zone, or
    /// across the wider width a host names, and at the foot of the zone.
    static func heldLineFrame(zoneSize: CGSize, heldLineWidth: CGFloat?, lineHeight: CGFloat) -> CGRect {
        CGRect(x: 0, y: zoneSize.height - lineHeight,
               width: max(zoneSize.width, heldLineWidth ?? 0), height: lineHeight)
    }

    /// The stop `step` places from `index`, held inside the stops. A negative step grows the pane.
    static func moved(index: Int, by step: Int, count: Int) -> Int {
        guard count > 0 else { return 0 }
        return min(count - 1, max(0, index + step))
    }
}

// MARK: - 3. PANE DIVIDER
/// The lower edge of a pane that the person pulls between named stops. At rest it draws a short
/// grip bar at the foot of the pane. While held it draws a line across the pane, the up and down
/// pointer on the line and a plate above the line inside the pane naming the stop it will snap
/// to, and it already reports that stop through
/// `onPreview` so the pane can draw it before the release. Release, the arrow keys while focused,
/// a VoiceOver step and a double click back to the first stop all report through `onCommit`.
///
/// The drag reads the pointer in the named coordinate space the host lays over the pane, so the
/// edge keeps tracking the pointer while the pane itself changes height under it.
struct TranscriberPaneDivider: View {
    let stops: [TranscriberPaneDividerStop]
    /// The stop the pane stands at now, as an index into `stops`.
    var selection: Int = 0
    /// The stop a picture or a host preview holds the edge at, or nil while it stands free.
    var previewIndex: Int? = nil
    /// The named space the drag reads its pointer in. Nil reads the gesture translation instead.
    var coordinateSpaceName: String? = nil
    /// How wide the held line runs from the leading edge, in points as drawn, where a host
    /// pane stands inside a wider page. Nil runs the line across the divider itself.
    var heldLineWidth: CGFloat? = nil
    /// What VoiceOver and the tooltip name the edge. Nil takes the stop it stands at.
    var accessibilityLabel: String? = nil
    /// Runs on release and on every keyboard, VoiceOver and double click choice.
    var onCommit: (Int) -> Void = { _ in }
    /// Runs while the edge is pulled with the stop it would snap to, and with nil on release.
    var onPreview: ((Int?) -> Void)? = nil
    /// Runs while the edge holds the keyboard, so a host page can leave the arrow keys to it.
    var onFocusChange: ((Bool) -> Void)? = nil
    @State private var dragIndex: Int? = nil
    @State private var dragStartOffset: CGFloat = 0
    @State private var dragStartY: CGFloat? = nil
    @State private var isHovering = false
    @FocusState private var isFocused: Bool
    @State private var codeGaveFocus = false
    @AccessibilityFocusState private var axFocused: Bool

    private var heldIndex: Int? { previewIndex ?? dragIndex }
    private var shownIndex: Int {
        guard stops.indices.contains(heldIndex ?? -1) else { return min(max(0, selection), max(0, stops.count - 1)) }
        return heldIndex ?? selection
    }

    var body: some View {
        gripZone
            .frame(maxWidth: .infinity)
            .frame(height: rem(TranscriberPaneDividerMetrics.edgeHeight))
            .contentShape(Rectangle())
            .gesture(dragGesture)
            .simultaneousGesture(doubleTap)
            .simultaneousGesture(DragGesture(minimumDistance: 0).onChanged { _ in codeGaveFocus = true })
            .simultaneousGesture(TapGesture().onEnded {
                codeGaveFocus = true
                isFocused = true
            })
            .transcriberPersonGivenFocus(isFocused: isFocused, clearFocus: { isFocused = false }, axFocused: { axFocused },
                                         codeGaveFocus: $codeGaveFocus, onFocusChange: onFocusChange)
            .focused($isFocused)
            .focusEffectDisabled()
            .onKeyPress(.upArrow) { step(by: -1) }
            .onKeyPress(.downArrow) { step(by: 1) }
            .onHover { hovering in
                isHovering = hovering
                if dragIndex == nil { (hovering ? NSCursor.resizeUpDown : NSCursor.arrow).set() }
            }
            .transcriberHelp(helpText)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(accessibilityLabel ?? "Resize pane")
            .accessibilityValue(shownLabel)
            .accessibilityHint("Pull, or use the up and down arrows, to change the pane height")
            .accessibilityAddTraits(isFocused ? [.isButton, .isSelected] : .isButton)
            .accessibilityFocused($axFocused)
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: commit(moved(by: -1))
                case .decrement: commit(moved(by: 1))
                @unknown default: break
                }
            }
            .accessibilityAction(.default) { commit(moved(by: 0)) }
    }

    private var shownLabel: String {
        stops.indices.contains(shownIndex) ? stops[shownIndex].label : ""
    }

    private var helpText: String {
        let label = accessibilityLabel ?? "Resize pane"
        guard let first = stops.first else { return label }
        return "\(label). Double-click returns to \(first.label.lowercased())"
    }

    @ViewBuilder
    private var gripZone: some View {
        ZStack(alignment: .bottom) {
            if heldIndex != nil {
                GeometryReader { zone in
                    let line = TranscriberPaneDividerLogic.heldLineFrame(
                        zoneSize: zone.size, heldLineWidth: heldLineWidth,
                        lineHeight: rem(TranscriberPaneDividerMetrics.heldLineHeight))
                    Rectangle()
                        .fill(TranscriberTheme.textPrimary)
                        .frame(width: line.width, height: line.height)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                        .allowsHitTesting(false)
                }
                .frame(height: rem(TranscriberPaneDividerMetrics.edgeHeight))
                heldPlate
            } else {
                Capsule()
                    .fill(isHovering || isFocused ? TranscriberTheme.textPrimary : TranscriberTheme.borderStrong)
                    .frame(width: rem(TranscriberPaneDividerMetrics.gripWidth),
                           height: rem(TranscriberPaneDividerMetrics.gripHeight))
                    .padding(.bottom, rem(TranscriberPaneDividerMetrics.gripBottomInset))
                    .allowsHitTesting(false)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
    }

    /// The name of the stop the edge will snap to, standing above the held line inside the
    /// pane, with the up and down pointer centred on the line before it.
    private var heldPlate: some View {
        let iconSize = TranscriberTheme.glyphLarge
        let lineHeight = rem(TranscriberPaneDividerMetrics.heldLineHeight)
        return ZStack(alignment: .bottomLeading) {
            TranscriberIcon(.caretUpDown, size: iconSize)
                .foregroundStyle(TranscriberTheme.textPrimary)
                .accessibilityHidden(true)
                // The pointer takes the line through its middle, so it stands half the
                // difference between its own height and the line below its resting place.
                .offset(y: (iconSize - lineHeight) / 2)
            Text(shownLabel)
                .font(TranscriberTheme.metadata())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .transcriberCut(shownLabel)
                .padding(.horizontal, TranscriberTheme.spacing8)
                .padding(.vertical, TranscriberTheme.spacing2)
                .background(TranscriberTheme.backgroundRaised)
                .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
                .overlay {
                    RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                        .strokeBorder(TranscriberTheme.borderStrong, lineWidth: TranscriberTheme.hairline)
                }
                .padding(.leading, iconSize + TranscriberTheme.spacing6)
                .padding(.bottom, rem(TranscriberPaneDividerMetrics.heldPlateBottomInset))
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var dragGesture: some Gesture {
        if let coordinateSpaceName {
            return makeDrag(DragGesture(minimumDistance: 1, coordinateSpace: .named(coordinateSpaceName)))
        }
        return makeDrag(DragGesture(minimumDistance: 1))
    }

    private func makeDrag<G: Gesture>(_ gesture: G) -> some Gesture where G.Value == DragGesture.Value {
        gesture
            .onChanged { value in
                guard !stops.isEmpty else { return }
                if dragStartY == nil {
                    codeGaveFocus = true
                    isFocused = true
                    dragStartY = dragLocationY(value)
                    dragStartOffset = stops[shownIndex].offset
                    NSCursor.resizeUpDown.set()
                }
                guard let startY = dragStartY else { return }
                let offset = dragStartOffset + (dragLocationY(value) - startY)
                let index = TranscriberPaneDividerLogic.nearestIndex(offset: offset, stops: stops)
                if index != dragIndex {
                    dragIndex = index
                    onPreview?(index)
                }
            }
            .onEnded { _ in
                let index = dragIndex ?? shownIndex
                dragIndex = nil
                dragStartY = nil
                onPreview?(nil)
                NSCursor.arrow.set()
                commit(index)
            }
    }

    private func dragLocationY(_ value: DragGesture.Value) -> CGFloat {
        if coordinateSpaceName != nil { return value.location.y }
        return value.translation.height + dragStartOffset
    }

    private var doubleTap: some Gesture {
        TapGesture(count: 2)
            .onEnded {
                dragIndex = nil
                dragStartY = nil
                onPreview?(nil)
                commit(0)
            }
    }

    private func moved(by step: Int) -> Int {
        TranscriberPaneDividerLogic.moved(index: shownIndex, by: step, count: stops.count)
    }

    /// Runs a choice. The pane changes height at once while held, and a keyboard or VoiceOver
    /// choice takes the shared feedback motion unless motion is reduced.
    private func commit(_ index: Int) {
        guard stops.indices.contains(index) else { return }
        if index == shownIndex && heldIndex == nil && index == selection { return }
        onCommit(index)
    }

    private func step(by amount: Int) -> KeyPress.Result {
        let index = moved(by: amount)
        guard index != shownIndex else { return .ignored }
        commit(index)
        return .handled
    }
}

// MARK: - 4. PANEL WIDTH LOGIC
/// Which side of a vertical edge the panel stands on. A leading panel grows when the edge moves
/// right, and a trailing panel shrinks then.
enum TranscriberPanelWidthDividerSide {
    case leading, trailing
}

/// The width rules of a vertical pane edge as pure values: a stored width stands only inside its
/// limits, a pull stops at them, and one arrow step moves by a fixed step. A width a host fitted
/// under its least width starts there and only grows back, so a pull never jumps it to the least.
enum TranscriberPanelWidthLogic {
    /// The stored width inside its limits, else the standard width. A missing, broken or outside
    /// value counts as the standard, so a stale or edited preference never strands a panel.
    static func resolved(stored: CGFloat?, standard: CGFloat, minimum: CGFloat, maximum: CGFloat) -> CGFloat {
        // A width pulled to its limit comes back from the zoom factor with a rounding remainder.
        let remainder: CGFloat = 0.01
        guard let stored, stored.isFinite, stored >= minimum - remainder, stored <= maximum + remainder else { return standard }
        return clamped(stored, minimum: minimum, maximum: maximum)
    }

    /// The value inside its limits. The minimum wins when the limits cross.
    static func clamped(_ value: CGFloat, minimum: CGFloat, maximum: CGFloat) -> CGFloat {
        guard value.isFinite else { return minimum }
        return max(minimum, min(value, maximum))
    }

    /// The width a pull to `translation` from `start` gives, held between the least and the most.
    /// One shared width behind several growing columns takes only its share of the translation,
    /// so the pulled edge stays under the pointer while every column left of it grows too.
    static func dragValue(start: CGFloat, translation: CGFloat, growsRightward: Bool,
                          minimum: CGFloat, maximum: CGFloat, growingCount: Int = 1) -> CGFloat {
        let share = translation / CGFloat(max(1, growingCount))
        let candidate = start + (growsRightward ? share : -share)
        return clamped(candidate, minimum: min(minimum, start), maximum: maximum)
    }

    /// The width a release stores: the pulled width inside its limits, or nil where the pull
    /// changed nothing. A width a host fitted under its least width stores the least while growing
    /// toward it, so a release never stores a width its own limits refuse on the next layout.
    static func releasedValue(start: CGFloat, candidate: CGFloat,
                              minimum: CGFloat, maximum: CGFloat) -> CGFloat? {
        guard candidate.isFinite, candidate != start else { return nil }
        if candidate < minimum, candidate < start { return nil }
        let stored = clamped(candidate, minimum: minimum, maximum: maximum)
        return stored != start ? stored : nil
    }

    /// The width `steps` arrow steps from `value`, held between the least and the most.
    static func stepped(_ value: CGFloat, widenBy steps: Int, step: CGFloat,
                        minimum: CGFloat, maximum: CGFloat) -> CGFloat {
        clamped(value + CGFloat(steps) * step, minimum: min(minimum, value), maximum: maximum)
    }

    /// How many widening steps an arrow gives on a side: right widens a leading panel and
    /// narrows a trailing one, and left does the reverse.
    static func widenSteps(rightArrow: Bool, side: TranscriberPanelWidthDividerSide) -> Int {
        let arrow = rightArrow ? 1 : -1
        return side == .leading ? arrow : -arrow
    }

    /// The width VoiceOver reads for the edge, in points as drawn.
    static func accessibilityValue(width: CGFloat) -> String {
        "\(Int(width.rounded())) points"
    }

    /// How far below the middle of the edge the held mark stands for a pointer held `centerY`
    /// points from the top of the edge. A missing or broken height stands at the middle, so
    /// a keyboard choice never moves the mark. The mark stays inside the edge at either end.
    static func heldVerticalOffset(centerY: CGFloat?, edgeHeight: CGFloat) -> CGFloat {
        let half = TranscriberPaneDividerMetrics.heldMarkHalfHeight
        guard let centerY, centerY.isFinite, edgeHeight.isFinite, edgeHeight > half * 2 else { return 0 }
        return clamped(centerY, minimum: half, maximum: edgeHeight - half) - edgeHeight / 2
    }
}

// MARK: - 5. PANEL WIDTH STORE
/// The panel each stored width belongs to. One number per panel, in unzoomed points, so a width
/// keeps its share when the zoom changes.
enum TranscriberPanelWidthID {
    static let sidebar = "sidebar"
    static let meetingsDeskList = "meetingsDeskList"
    static let meetingsPreview = "meetingsPreview"
    static let meetingRail = "meetingRail"
    static let modelsDetails = "modelsDetails"
    static let settingsList = "settingsList"
    static let chatHistory = "chatHistory"
    static let chatInspector = "chatInspector"
    static let chatPagePane = "chatPagePane"
    static let chatPanel = "chatPanel"
    static let templatesBlocks = "templatesBlocks"
    static let templatesExample = "templatesExample"
    static let peoplePanel = "peoplePanel"
    static let dictionaryPanel = "dictionaryPanel"
    static let templatesLibrary = "templatesLibrary"
    static let calendarDetail = "calendarDetail"

    /// Every panel a store reads once when it opens.
    static let all: [String] = [sidebar, meetingsDeskList, meetingsPreview,
                                meetingRail, modelsDetails, settingsList, chatHistory,
                                chatInspector, chatPagePane, chatPanel, templatesBlocks,
                                templatesExample, peoplePanel, dictionaryPanel, templatesLibrary, calendarDetail]
}

/// The chosen width per panel, held in memory by one observable owner. Every reader follows a
/// write at once, so a keyboard step, a VoiceOver step and a reset move their panels without
/// waiting for another redraw. A host writes it only when a pull ends, when an arrow steps or
/// when the edge resets, so a drag step reads no store and a release writes one number. A test
/// or a measurement step takes its own instance over its own defaults suite.
@MainActor
@Observable
final class TranscriberPanelWidthStore {
    let defaults: UserDefaults
    private var widths: [String: Double]

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        widths = Self.readStored(from: defaults)
    }

    private static func readStored(from defaults: UserDefaults) -> [String: Double] {
        var read: [String: Double] = [:]
        for panel in TranscriberPanelWidthID.all {
            let key = "panelWidth.\(panel)"
            if defaults.object(forKey: key) != nil {
                read[panel] = defaults.double(forKey: key)
            }
        }
        return read
    }

    static let live = TranscriberPanelWidthStore()

    private func key(for panel: String) -> String { "panelWidth.\(panel)" }

    /// The stored width in unzoomed points, or nil where none stands or the number is broken.
    func storedWidth(panel: String) -> CGFloat? {
        guard let value = widths[panel], value.isFinite else { return nil }
        return CGFloat(value)
    }

    /// The width the panel draws at: the stored one inside its limits, else the standard width.
    func width(panel: String, standard: CGFloat, minimum: CGFloat, maximum: CGFloat) -> CGFloat {
        TranscriberPanelWidthLogic.resolved(stored: storedWidth(panel: panel), standard: standard,
                                            minimum: minimum, maximum: maximum)
    }

    /// Reads the stored numbers from defaults again, for a host that changed them outside the
    /// store. Its own writes need no reload.
    func reload() {
        widths = Self.readStored(from: defaults)
    }

    /// Stores a chosen width in unzoomed points. A width that is not a number stores nothing.
    func setWidth(_ width: CGFloat, panel: String) {
        guard width.isFinite else { return }
        widths[panel] = Double(width)
        defaults.set(Double(width), forKey: key(for: panel))
    }

    /// Forgets the chosen width, so the panel follows its standard rule again.
    func clear(panel: String) {
        widths[panel] = nil
        defaults.removeObject(forKey: key(for: panel))
    }
}

// MARK: - 6. PANEL WIDTH DIVIDER
/// The vertical edge between two panels that the person pulls freely between a least and a most
/// width. At rest it draws a short grip bar at the middle of the edge. While held it draws a line
/// along the edge and a plate inside the panel naming the width, and it already reports that
/// width through `onPreview` so the two panels beside it can draw it before the release. Release,
/// the arrow keys while focused, a VoiceOver step and a double click back to the standard width
/// all report through `onCommit`, or through `onReset` where the host forgets instead of storing
/// the standard. The resize pointer comes from the one cursor owner the hand pointers use, so the
/// two never show at once. Widths are points as drawn: a host that stores in unzoomed points
/// converts on commit, and `heldLabel` reads the same drawn width. The pull reads its pointer in
/// global space and compares its release with the width it found, so a moving edge and a previewed
/// value cannot lose the release. While held, the pointer mark and its plate stand at the height
/// the pointer holds the edge, inside the edge, and at its middle for a keyboard choice.
struct TranscriberPanelWidthDivider: View {
    /// The width the panel stands at now, in points as drawn.
    let value: CGFloat
    /// The least and most width the panel takes, in points as drawn.
    let minimum: CGFloat
    let maximum: CGFloat
    /// The standard width, in points as drawn, that a double click returns to.
    let standard: CGFloat
    /// The side the panel stands on: a leading panel grows as the edge moves right.
    var side: TranscriberPanelWidthDividerSide = .leading
    /// What VoiceOver and the tooltip name the edge and its panel.
    let label: String
    /// How many panels grow together left of the edge, for one shared width behind several
    /// columns. A pull divides its translation by this count, so the edge stays under the pointer.
    var growingCount: Int = 1
    /// The width a picture or a host preview holds the edge at, or nil while it stands free.
    var previewValue: CGFloat? = nil
    /// The plate a held edge shows for a drawn width, such as the two panels beside it. Nil
    /// names this panel and its width.
    var heldLabel: ((CGFloat) -> String?)? = nil
    /// The height from the top of the edge, in points as drawn, where a picture holds the
    /// pointer, or nil while the edge stands free. A pull follows its own pointer height, and
    /// a keyboard choice stands at the middle of the edge.
    var previewHeldY: CGFloat? = nil
    /// Runs while the edge is pulled with the width it stands at, and with nil on release.
    var onPreview: ((CGFloat?) -> Void)? = nil
    /// Runs on release and on every keyboard and VoiceOver choice with the drawn width.
    var onCommit: ((CGFloat) -> Void)? = nil
    /// Runs on a double click and the VoiceOver reset action where the host forgets instead.
    var onReset: (() -> Void)? = nil
    /// Runs while the edge holds the keyboard, so a host page can leave the arrow keys to it.
    var onFocusChange: ((Bool) -> Void)? = nil
    @State private var dragCandidate: CGFloat? = nil
    @State private var dragStartValue: CGFloat? = nil
    @State private var dragPointerY: CGFloat? = nil
    @State private var edgeMinY: CGFloat = 0
    @State private var edgeHeight: CGFloat = 0
    @State private var isHovering = false
    @State private var cursorIdentifier = "panel-width-divider-\(UUID().uuidString)"
    @FocusState private var isFocused: Bool
    @State private var codeGaveFocus = false
    @AccessibilityFocusState private var axFocused: Bool

    private var isHeld: Bool { previewValue != nil || dragCandidate != nil }
    private var shownValue: CGFloat { previewValue ?? dragCandidate ?? value }

    /// How far below the middle of the edge the held mark stands: at the picture height where
    /// one stands, else at the height the pull holds the pointer, else at the middle.
    private var heldVerticalOffset: CGFloat {
        TranscriberPanelWidthLogic.heldVerticalOffset(
            centerY: previewHeldY ?? dragPointerY.map { $0 - edgeMinY }, edgeHeight: edgeHeight)
    }

    var body: some View {
        gripZone
            .frame(width: rem(TranscriberPaneDividerMetrics.verticalEdgeWidth))
            .frame(maxHeight: .infinity)
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame in
                edgeMinY = frame.minY
                edgeHeight = frame.height
            }
            .contentShape(Rectangle())
            .gesture(dragGesture)
            .simultaneousGesture(doubleTap)
            .simultaneousGesture(DragGesture(minimumDistance: 0).onChanged { _ in codeGaveFocus = true })
            .simultaneousGesture(TapGesture().onEnded {
                codeGaveFocus = true
                isFocused = true
            })
            .transcriberPersonGivenFocus(isFocused: isFocused, clearFocus: { isFocused = false }, axFocused: { axFocused },
                                         codeGaveFocus: $codeGaveFocus, onFocusChange: onFocusChange)
            .focused($isFocused)
            .focusEffectDisabled()
            .onKeyPress(.rightArrow) { step(rightArrow: true) }
            .onKeyPress(.leftArrow) { step(rightArrow: false) }
            .onHover { hovering in
                isHovering = hovering
                DragHandCursorOwner.shared.setDividerHovered(hovering, for: cursorIdentifier)
            }
            .onDisappear { DragHandCursorOwner.shared.remove(identifier: cursorIdentifier) }
            .transcriberHelp(helpText)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(label)
            .accessibilityValue(TranscriberPanelWidthLogic.accessibilityValue(width: shownValue))
            .accessibilityHint("Pull, or use the left and right arrows, to change the width")
            .accessibilityAddTraits(isFocused ? [.isButton, .isSelected] : .isButton)
            .accessibilityFocused($axFocused)
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: _ = stepWiden(by: 1)
                case .decrement: _ = stepWiden(by: -1)
                @unknown default: break
                }
            }
            .accessibilityAction(named: "Reset width") { reset() }
    }

    private var helpText: String {
        "\(label). Double-click returns to the standard width"
    }

    @ViewBuilder
    private var gripZone: some View {
        ZStack {
            if isHeld {
                Rectangle()
                    .fill(TranscriberTheme.textPrimary)
                    .frame(width: rem(TranscriberPaneDividerMetrics.heldLineHeight))
                    .frame(maxHeight: .infinity)
                    .overlay(alignment: side == .leading ? .trailing : .leading) {
                        heldPlate
                    }
                    .allowsHitTesting(false)
                TranscriberIcon(.caretUpDown, size: TranscriberTheme.glyphLarge)
                    .rotationEffect(.degrees(90))
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .offset(y: heldVerticalOffset)
                    .accessibilityHidden(true)
                    .allowsHitTesting(false)
            } else {
                Capsule()
                    .fill(isHovering || isFocused ? TranscriberTheme.textPrimary : TranscriberTheme.borderStrong)
                    .frame(width: rem(TranscriberPaneDividerMetrics.verticalGripWidth),
                           height: rem(TranscriberPaneDividerMetrics.verticalGripHeight))
                    .allowsHitTesting(false)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    /// The name of the width the edge stands at, inside the panel beside the held line.
    private var heldPlate: some View {
        let text = heldLabel?(shownValue) ?? TranscriberPanelWidthLogic.accessibilityValue(width: shownValue)
        return Text(text)
            .font(TranscriberTheme.metadata())
            .foregroundStyle(TranscriberTheme.textPrimary)
            .transcriberCut(text)
            .fixedSize()
            .padding(.horizontal, TranscriberTheme.spacing8)
            .padding(.vertical, TranscriberTheme.spacing2)
            .background(TranscriberTheme.backgroundRaised)
            .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
            .overlay {
                RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                    .strokeBorder(TranscriberTheme.borderStrong, lineWidth: TranscriberTheme.hairline)
            }
            .offset(x: (side == .leading ? -1 : 1) * rem(TranscriberPaneDividerMetrics.verticalPlateInset))
            .offset(y: heldVerticalOffset)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    // The pointer reads in global space, so the edge moving with its panel cannot shrink the
    // translation a pull measures.
    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 1, coordinateSpace: .global)
            .onChanged { drag in
                dragPointerY = drag.location.y
                if dragStartValue == nil {
                    codeGaveFocus = true
                    isFocused = true
                    dragStartValue = shownValue
                    DragHandCursorOwner.shared.setDividerDragging(true, for: cursorIdentifier)
                }
                guard let start = dragStartValue else { return }
                let candidate = TranscriberPanelWidthLogic.dragValue(
                    start: start, translation: drag.translation.width,
                    growsRightward: side == .leading, minimum: minimum, maximum: maximum,
                    growingCount: growingCount)
                if candidate != dragCandidate {
                    dragCandidate = candidate
                    onPreview?(candidate)
                }
            }
            .onEnded { _ in
                let candidate = dragCandidate ?? shownValue
                let start = dragStartValue ?? value
                dragCandidate = nil
                dragStartValue = nil
                dragPointerY = nil
                DragHandCursorOwner.shared.setDividerDragging(false, for: cursorIdentifier)
                // The release writes before the preview clears, so no frame stands at the width
                // the pull found.
                commitRelease(start: start, candidate: candidate)
                onPreview?(nil)
            }
    }

    private var doubleTap: some Gesture {
        TapGesture(count: 2)
            .onEnded {
                dragCandidate = nil
                dragStartValue = nil
                dragPointerY = nil
                DragHandCursorOwner.shared.setDividerDragging(false, for: cursorIdentifier)
                reset()
                onPreview?(nil)
            }
    }

    private func reset() {
        if let onReset {
            onReset()
        } else {
            _ = commitChoice(standard)
        }
    }

    /// Runs a release against the width the pull found. A pull that ends where it started, or
    /// under its least width in a fitted page, stores nothing new.
    private func commitRelease(start: CGFloat, candidate: CGFloat) {
        guard let stored = TranscriberPanelWidthLogic.releasedValue(
            start: start, candidate: candidate, minimum: minimum, maximum: maximum) else { return }
        onCommit?(stored)
    }

    /// Runs a keyboard, VoiceOver or reset choice. A choice that changes nothing reports nothing.
    @discardableResult
    private func commitChoice(_ width: CGFloat) -> Bool {
        guard let stored = TranscriberPanelWidthLogic.releasedValue(
            start: shownValue, candidate: width, minimum: minimum, maximum: maximum) else { return false }
        onCommit?(stored)
        return true
    }

    private func step(rightArrow: Bool) -> KeyPress.Result {
        stepWiden(by: TranscriberPanelWidthLogic.widenSteps(rightArrow: rightArrow, side: side))
    }

    private func stepWiden(by widenSteps: Int) -> KeyPress.Result {
        let candidate = TranscriberPanelWidthLogic.stepped(
            shownValue, widenBy: widenSteps,
            step: rem(TranscriberPaneDividerMetrics.keyboardStep),
            minimum: minimum, maximum: maximum)
        return commitChoice(candidate) ? .handled : .ignored
    }
}
