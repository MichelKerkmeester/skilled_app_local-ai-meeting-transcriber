// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Drag Layer
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The one layer that follows the pointer, over a grid that stays still, with the gesture that feeds
// it and the reader that finds the scroll view under the hours.
import AppKit
import SwiftUI
import TranscriberCore

// MARK: - 1. LAYER
struct CalendarScreenDragLayer: View {
    let session: CalendarScreenDragSession
    let surface: CalendarDragPreview.Surface

    var body: some View {
        if let preview = session.preview, preview.surface == surface {
            let _ = PerformanceCounters.count(.calendarDragLayerDrawing, scope: session.scope)
            ZStack(alignment: .topLeading) {
                if let band = preview.band {
                    place(band, TranscriberTheme.backgroundBase.overlay(alignment: .bottom) {
                        TranscriberDivider(tone: .list)
                    })
                }
                ForEach(Array(preview.targets.enumerated()), id: \.offset) { _, frame in
                    place(frame, Rectangle().strokeBorder(TranscriberTheme.borderStrong, lineWidth: TranscriberTheme.hairline))
                }
                ForEach(Array(preview.held.enumerated()), id: \.offset) { _, frame in
                    place(frame, TranscriberTheme.backgroundBase.opacity(TranscriberTheme.opacityMedium))
                }
                ForEach(Array(preview.blocks.enumerated()), id: \.offset) { index, frame in
                    place(frame, block(preview, height: frame.height, isFirst: index == 0))
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    private func place(_ frame: CGRect, _ content: some View) -> some View {
        content
            .frame(width: frame.width, height: frame.height)
            .offset(x: frame.minX, y: frame.minY)
    }

    /// The dragged block in the hand. A block too low for two lines says both on one.
    private func block(_ preview: CalendarDragPreview, height: CGFloat, isFirst: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
        let hasTwoLines = height >= rem(34)
        let layout = hasTwoLines
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
            : AnyLayout(HStackLayout(spacing: TranscriberTheme.spacing4))
        let title = Text(preview.title)
            .font(TranscriberTheme.captionSemibold())
            .foregroundStyle(TranscriberTheme.textPrimary)
            .lineLimit(1)
        let time = Text(isFirst ? preview.time : "")
            .font(TranscriberTheme.caption())
            .monospacedDigit()
            .foregroundStyle(TranscriberTheme.textPrimary)
            .lineLimit(1)
            // The time is what a drag is watched for, so the title gives way first.
            .layoutPriority(1)
        let hasTime = isFirst && !preview.time.isEmpty
        return layout {
            // A line of the month says its time first, as the lines around it do.
            if preview.surface == .month {
                if hasTime { time }
                title
            } else {
                title
                if hasTime { time }
            }
        }
        .padding(.leading, TranscriberTheme.spacing8)
        .padding(.trailing, TranscriberTheme.spacing4)
        .padding(.top, hasTwoLines ? TranscriberTheme.spacing2 : 0)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: hasTwoLines ? .topLeading : .leading)
        .background(preview.hue.color.opacity(TranscriberTheme.eventTintActive))
        // Solid under the tint, so the blocks it passes over do not show through.
        .background(TranscriberTheme.backgroundBase)
        .overlay(alignment: .leading) {
            Rectangle().fill(preview.hue.color).frame(width: rem(TranscriberEventCardMetrics.lineWidth))
        }
        .clipShape(shape)
        .overlay(shape.strokeBorder(preview.hue.color, lineWidth: TranscriberTheme.hairline))
    }
}

// MARK: - 2. SURFACE
private struct CalendarDragSurface: ViewModifier {
    let surface: CalendarDragPreview.Surface
    let space: String
    let session: CalendarScreenDragSession
    let receiver: any CalendarDragReceiver
    let track: @MainActor (CGPoint) -> (any CalendarDragTrack)?

    func body(content: Content) -> some View {
        content
            .contentShape(Rectangle())
            .coordinateSpace(.named(space))
            // Before the press of a block or a bar, which still takes a click that does not move.
            .highPriorityGesture(
                DragGesture(minimumDistance: 4, coordinateSpace: .named(space))
                    .onChanged { value in
                        session.changed(
                            press: value.startLocation, to: value.location,
                            copy: NSEvent.modifierFlags.contains(.option)) { track(value.startLocation) }
                    }
                    .onEnded { _ in session.ended(receiver) })
            .overlay(alignment: .topLeading) { CalendarScreenDragLayer(session: session, surface: surface) }
            .onDisappear { session.reset() }
    }
}

extension View {
    /// Lets this area be dragged in. `track` says what a press at a point takes hold of.
    func calendarDragSurface(
        _ surface: CalendarDragPreview.Surface, space: String, context: CalendarScreenContext,
        track: @escaping @MainActor (CGPoint) -> (any CalendarDragTrack)?
    ) -> some View {
        modifier(CalendarDragSurface(
            surface: surface, space: space, session: context.model.drag, receiver: context.dragReceiver,
            track: track))
    }
}

// MARK: - 3. DAY HEADS
/// The day heads take the drag that makes an all day event. A click still opens the day.
private struct CalendarHeadDragSurface: ViewModifier {
    let context: CalendarScreenContext

    @State private var size = CGSize.zero

    private static let space = "calendar-screen-head-drag"

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: CGSize.self, of: \.size) { size = $0 }
            .calendarDragSurface(.heads, space: Self.space, context: context) { point in
                CalendarHeadTrack(context: context, width: size.width, height: size.height, at: point)
            }
            // The row it draws reaches below the heads, over what comes after them.
            .zIndex(TranscriberLayer.raised.zIndex)
    }
}

extension View {
    func calendarHeadDrag(context: CalendarScreenContext) -> some View {
        modifier(CalendarHeadDragSurface(context: context))
    }
}

// MARK: - 4. SCROLL VIEW
/// Hands the session the scroll view around it, which SwiftUI cannot scroll by points on this system.
struct CalendarDragScrollReader: NSViewRepresentable {
    let session: CalendarScreenDragSession

    func makeNSView(context: Context) -> Reader { Reader(session: session) }

    func updateNSView(_ nsView: Reader, context: Context) {}

    final class Reader: NSView {
        private let session: CalendarScreenDragSession

        init(session: CalendarScreenDragSession) {
            self.session = session
            super.init(frame: .zero)
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }

        override func hitTest(_ point: NSPoint) -> NSView? { nil }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            if window != nil { session.scrollView = enclosingScrollView }
        }
    }
}
