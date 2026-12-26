// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Pane Divider
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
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
    static let gripBottomInset: CGFloat = 2
    /// The line a held edge draws across the pane.
    static let heldLineHeight: CGFloat = 2
    /// How far the plate that names the stop stands above the foot of the zone.
    static let heldPlateBottomInset: CGFloat = 8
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
            .focusable()
            .focused($isFocused)
            .focusEffectDisabled()
            .onKeyPress(.upArrow) { step(by: -1) }
            .onKeyPress(.downArrow) { step(by: 1) }
            .onChange(of: isFocused) { _, focused in onFocusChange?(focused) }
            // A focused edge that leaves the page reports its focus loss here, so
            // its host stops keeping the arrow keys for it.
            .onDisappear { if isFocused { onFocusChange?(false) } }
            .onHover { hovering in
                isHovering = hovering
                if dragIndex == nil { (hovering ? NSCursor.resizeUpDown : NSCursor.arrow).set() }
            }
            .help(helpText)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(accessibilityLabel ?? "Resize pane")
            .accessibilityValue(shownLabel)
            .accessibilityHint("Pull, or use the up and down arrows, to change the pane height")
            .accessibilityAddTraits(isFocused ? [.isButton, .isSelected] : .isButton)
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
                .lineLimit(1)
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
