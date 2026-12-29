// ───────────────────────────────────────────────────────────────
// MODULE: Word Flow Layout
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

/// A wrapping flow layout for word and filter chips: items sit in reading order and wrap to the
/// next row when the next item does not fit, with every row as tall as its tallest item. Shared
/// by the Models page and the Insights word chip rows.
struct TranscriberWordFlowLayout: Layout {
    /// The width the chips wrap at when the parent proposes none.
    private static let unboundedWidth: CGFloat = 420

    let spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        layout(proposal: proposal, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = layout(proposal: ProposedViewSize(width: bounds.width, height: proposal.height), subviews: subviews)
        for (index, point) in result.points.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + point.x, y: bounds.minY + point.y),
                                  anchor: .topLeading,
                                  proposal: ProposedViewSize(width: result.sizes[index].width, height: result.sizes[index].height))
        }
    }

    func layout(sizes: [CGSize], width: CGFloat) -> (size: CGSize, points: [CGPoint], sizes: [CGSize]) {
        // An item wider than the row keeps the row width and ends in an ellipsis inside its
        // own view instead of drawing past the edge of the container.
        let clamped = sizes.map { CGSize(width: min($0.width, width), height: $0.height) }
        var points: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        for size in clamped {
            if x > 0, x + size.width > width {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            points.append(CGPoint(x: x, y: y))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return (CGSize(width: width, height: y + rowHeight), points, clamped)
    }

    private func layout(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, points: [CGPoint], sizes: [CGSize]) {
        layout(sizes: subviews.map { $0.sizeThatFits(.unspecified) }, width: proposal.width ?? rem(Self.unboundedWidth))
    }
}

// MARK: - ONE ROW WITH A SECOND FORM
/// Where the parts of a row stand: on one line while it holds them all, else in the form the
/// row names.
enum TranscriberLineElseLogic {
    enum Fallback: Equatable {
        /// Parts wrap as words do.
        case wrap
        /// Each part takes a line of its own.
        case stack
        /// The first part takes a line, the others wrap under it.
        case firstAlone
        /// The part before the last drops to a second line, and the last stays at the trailing
        /// edge of the first.
        case secondToLastBelow
    }

    struct Line: Equatable {
        var parts: [Int]
        /// Whether the last part of this line stands at the trailing edge.
        var pushesLast: Bool
    }

    static func lines(widths: [CGFloat], room: CGFloat, spacing: CGFloat,
                      fallback: Fallback, pushesLast: Bool) -> [Line] {
        guard !widths.isEmpty else { return [] }
        let all = Array(widths.indices)
        let needed = widths.reduce(0, +) + spacing * CGFloat(widths.count - 1)
        if needed <= room { return [Line(parts: all, pushesLast: pushesLast)] }
        switch fallback {
        case .wrap:
            return wrapped(all, widths: widths, room: room, spacing: spacing)
        case .stack:
            return all.map { Line(parts: [$0], pushesLast: false) }
        case .firstAlone:
            return [Line(parts: [0], pushesLast: false)]
                + wrapped(Array(all.dropFirst()), widths: widths, room: room, spacing: spacing)
        case .secondToLastBelow:
            guard widths.count > 1 else { return [Line(parts: all, pushesLast: false)] }
            let below = widths.count - 2
            return [Line(parts: all.filter { $0 != below }, pushesLast: true),
                    Line(parts: [below], pushesLast: false)]
        }
    }

    private static func wrapped(_ parts: [Int], widths: [CGFloat], room: CGFloat, spacing: CGFloat) -> [Line] {
        var lines: [Line] = []
        var line: [Int] = []
        var used: CGFloat = 0
        for part in parts {
            if !line.isEmpty, used + spacing + widths[part] > room {
                lines.append(Line(parts: line, pushesLast: false))
                line = []
                used = 0
            }
            used += (line.isEmpty ? 0 : spacing) + widths[part]
            line.append(part)
        }
        if !line.isEmpty { lines.append(Line(parts: line, pushesLast: false)) }
        return lines
    }
}

// MARK: - LINE ELSE LAYOUT
/// One row that has a second form for a narrow place. It holds one copy of its content, where
/// a choice between two whole rows builds every part twice on each pass.
struct TranscriberLineElseLayout: Layout {
    var fallback: TranscriberLineElseLogic.Fallback
    var spacing: CGFloat
    var lineSpacing: CGFloat = 0
    /// True holds the last part of the one line at the trailing edge.
    var pushesLast = false

    private struct Placed {
        var origin: CGPoint
        var proposal: ProposedViewSize
        var size: CGSize
    }

    private func arrange(width: CGFloat?, subviews: Subviews) -> (size: CGSize, parts: [Int: Placed]) {
        let ideal = subviews.map { $0.sizeThatFits(.unspecified) }
        let room = width ?? .infinity
        let lines = TranscriberLineElseLogic.lines(widths: ideal.map(\.width), room: room, spacing: spacing,
                                                   fallback: fallback, pushesLast: pushesLast)
        var parts: [Int: Placed] = [:]
        var y: CGFloat = 0
        var widest: CGFloat = 0
        var pushes = false
        for (number, line) in lines.enumerated() {
            if number > 0 { y += lineSpacing }
            // A part wider than the place is offered the place, so its words wrap or end in dots.
            let sizes = line.parts.map { index in
                ideal[index].width <= room ? (ProposedViewSize.unspecified, ideal[index]) : {
                    let offered = ProposedViewSize(width: room, height: nil)
                    return (offered, subviews[index].sizeThatFits(offered))
                }()
            }
            let height = sizes.map(\.1.height).max() ?? 0
            var x: CGFloat = 0
            for (position, index) in line.parts.enumerated() {
                let (proposal, size) = sizes[position]
                if position > 0 { x += spacing }
                if line.pushesLast, position == line.parts.count - 1, room.isFinite {
                    x = max(x, room - size.width)
                    pushes = true
                }
                parts[index] = Placed(origin: CGPoint(x: x, y: y + (height - size.height) / 2),
                                      proposal: proposal, size: size)
                x += size.width
            }
            widest = max(widest, x)
            y += height
        }
        return (CGSize(width: pushes ? room : min(widest, room), height: y), parts)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        arrange(width: proposal.width, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let arranged = arrange(width: bounds.width, subviews: subviews)
        for (index, part) in arranged.parts {
            subviews[index].place(at: CGPoint(x: bounds.minX + part.origin.x, y: bounds.minY + part.origin.y),
                                  proposal: part.proposal)
        }
    }
}
