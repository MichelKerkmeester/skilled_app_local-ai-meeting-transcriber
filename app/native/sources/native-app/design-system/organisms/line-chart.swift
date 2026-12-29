// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Line Chart
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

// MARK: - 1. CHART DATA
/// One point of the line: its label under the axis, its recorded seconds and the text over its dot.
struct TranscriberLineChartPoint: Identifiable, Equatable {
    let id: Int
    let axisLabel: String
    let value: Double
    let valueText: String

    /// What VoiceOver and the tooltip say for the point.
    var spoken: String { "\(axisLabel), \(valueText)" }
}

/// The values of a line as shares of its domain, in a form SwiftUI can tween between two sets.
struct TranscriberLineValues: VectorArithmetic {
    var values: [Double]

    static var zero: TranscriberLineValues { TranscriberLineValues(values: []) }

    private static func combine(_ left: Self, _ right: Self, _ operation: (Double, Double) -> Double) -> Self {
        let count = max(left.values.count, right.values.count)
        return TranscriberLineValues(values: (0..<count).map { index in
            operation(index < left.values.count ? left.values[index] : 0,
                      index < right.values.count ? right.values[index] : 0)
        })
    }

    static func + (left: Self, right: Self) -> Self { combine(left, right, +) }
    static func - (left: Self, right: Self) -> Self { combine(left, right, -) }
    mutating func scale(by factor: Double) { values = values.map { $0 * factor } }
    var magnitudeSquared: Double { values.reduce(0) { $0 + $1 * $1 } }
}

// MARK: - 2. LINE CHART LOGIC
enum TranscriberLineChartLogic {
    struct Axis: Equatable {
        /// The top of the plot in seconds.
        let maximum: Double
        let ticks: [(value: Double, text: String)]

        static func == (left: Self, right: Self) -> Bool {
            left.maximum == right.maximum && left.ticks.map(\.text) == right.ticks.map(\.text)
        }
    }

    /// Ticks in whole hours, or in minutes while every value stays under an hour.
    static func axis(for values: [Double], intervals: Int) -> Axis {
        let peak = values.max() ?? 0
        let unit: Double = peak > 0 && peak < 3600 ? 60 : 3600
        let suffix = unit == 60 ? "m" : "h"
        let domain = TranscriberBarChartLogic.domain(for: [peak / unit], intervals: intervals)
        // A step under one would print the same hour twice.
        let ticks = domain.maximum < Double(intervals) && peak > 0
            ? (0...intervals).map(Double.init) : domain.ticks
        let top = max(domain.maximum, ticks.last ?? 1)
        return Axis(maximum: top * unit, ticks: ticks.map { ($0 * unit, "\(Int($0.rounded()))\(suffix)") })
    }

    /// The centres of the points, evenly spaced between the two insets. One point stands in the middle.
    static func centres(count: Int, from start: CGFloat, to end: CGFloat) -> [CGFloat] {
        guard count > 1 else { return count == 1 ? [(start + end) / 2] : [] }
        let step = (end - start) / CGFloat(count - 1)
        return (0..<count).map { start + CGFloat($0) * step }
    }

    /// The labels that touch neither neighbour, which stand over their dots. The others show on hover.
    static func standingLabels(_ frames: [CGRect]) -> Set<Int> {
        Set(frames.indices.filter { index in
            let before = index > 0 && frames[index - 1].intersects(frames[index])
            let after = index + 1 < frames.count && frames[index + 1].intersects(frames[index])
            return !before && !after
        })
    }

    /// The point nearest the pointer.
    static func hoverIndex(x: CGFloat, centres: [CGFloat]) -> Int? {
        centres.indices.min { abs(centres[$0] - x) < abs(centres[$1] - x) }
    }

    /// The old values spread over the new number of points, so a range change tweens from the line on
    /// screen instead of from zero.
    static func resampled(_ values: [Double], count: Int) -> [Double] {
        guard count > 0 else { return [] }
        guard values.count > 1, count > 1 else { return Array(repeating: values.first ?? 0, count: count) }
        return (0..<count).map { index in
            let position = Double(index) / Double(count - 1) * Double(values.count - 1)
            let low = Int(position), high = min(low + 1, values.count - 1)
            return values[low] + (values[high] - values[low]) * (position - Double(low))
        }
    }
}

// MARK: - 3. LINE CHART METRICS
enum TranscriberLineChartMetrics {
    /// The room for the tick labels at the left of the plot.
    static var axisWidth: CGFloat { TranscriberChartMetrics.plotLeadingMargin }
    /// How far the first and last points stand inside the plot, so their labels stay whole.
    static var pointInset: CGFloat { rem(40) }
    static var dotSize: CGFloat { rem(8) }
    static var activeDotSize: CGFloat { rem(10) }
    static var dotRing: CGFloat { rem(2) }
    static var lineWidth: CGFloat { rem(1.8) }
    static var valueLift: CGFloat { rem(12) }
    static var valueSize: CGSize { CGSize(width: 0, height: rem(14)) }
}

private struct TranscriberLineShape: Shape {
    var values: TranscriberLineValues
    let start: CGFloat
    let end: CGFloat

    var animatableData: TranscriberLineValues {
        get { values }
        set { values = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let centres = TranscriberLineChartLogic.centres(count: values.values.count, from: start, to: end)
        return Path { path in
            for (index, x) in centres.enumerated() {
                let point = CGPoint(x: x, y: rect.maxY - CGFloat(values.values[index]) * rect.height)
                if index == 0 { path.move(to: point) } else { path.addLine(to: point) }
            }
        }
    }
}

// MARK: - 4. LINE CHART
/// A line of recorded time with a dot per point, after bklit: a dashed grid, a value over each dot
/// that has room, a crosshair and tooltip under the pointer or the arrow keys, a reveal from the
/// left and a morph when the figures change. Reduce Motion draws the end state at once.
struct TranscriberLineChart: View {
    let points: [TranscriberLineChartPoint]
    var plotHeight: CGFloat = TranscriberChartMetrics.plotHeightNarrow
    var color: Color = TranscriberTheme.chartCategory1
    var intervals: Int = 2
    var accessibilityLabel: String = "Line chart"
    /// A point a reference render shows hovered, since a screenshot cannot move the pointer.
    var restingIndex: Int? = nil

    @State private var cursor = TranscriberChartCursor<Int>()
    @State private var shown: [Double]?
    @State private var revealed = false
    @FocusState private var focused: Bool
    @AccessibilityFocusState private var axFocused: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var axis: TranscriberLineChartLogic.Axis {
        TranscriberLineChartLogic.axis(for: points.map(\.value), intervals: intervals)
    }

    private var fractions: [Double] {
        let top = axis.maximum
        return points.map { top > 0 ? min(1, max(0, $0.value / top)) : 0 }
    }

    private var activeIndex: Int? {
        (cursor.active ?? restingIndex).flatMap { points.indices.contains($0) ? $0 : nil }
    }

    private var height: CGFloat {
        TranscriberTheme.spacing20 + plotHeight + TranscriberBarChartMetrics.xLabelArea
    }

    var body: some View {
        GeometryReader { proxy in
            let width = max(1, proxy.size.width)
            let start = TranscriberLineChartMetrics.axisWidth + TranscriberLineChartMetrics.pointInset
            let end = max(start, width - TranscriberLineChartMetrics.pointInset)
            let centres = TranscriberLineChartLogic.centres(count: points.count, from: start, to: end)
            ZStack(alignment: .topLeading) {
                grid(width: width)
                marks(width: width, start: start, end: end, centres: centres)
                    .mask(alignment: .leading) {
                        Rectangle().frame(width: revealed || reduceMotion ? width : 0)
                    }
                axisLabels(width: width, centres: centres)
                if let activeIndex, centres.indices.contains(activeIndex) {
                    callout(activeIndex, x: centres[activeIndex], width: width)
                }
            }
            .contentShape(Rectangle())
            .onContinuousHover { phase in
                switch phase {
                case .active(let location):
                    if let index = TranscriberLineChartLogic.hoverIndex(x: location.x, centres: centres) {
                        withAnimation(TranscriberChartMotion.crosshairAnimation(reduceMotion: reduceMotion)) {
                            cursor.hover(index)
                        }
                    }
                case .ended:
                    withAnimation(TranscriberChartMotion.tooltipAnimation(reduceMotion: reduceMotion)) { cursor.endHover() }
                }
            }
        }
        .frame(height: height)
        .accessibilityFocused($axFocused)
        .transcriberPersonGivenFocus(isFocused: focused, clearFocus: { focused = false },
                                     axFocused: { axFocused })
        .focused($focused)
        .onKeyPress(.leftArrow) { moveFocus(by: -1); return .handled }
        .onKeyPress(.rightArrow) { moveFocus(by: 1); return .handled }
        .onChange(of: focused) { _, focused in
            if !focused { cursor.endFocus() }
        }
        .onChange(of: fractions) { _, next in
            cursor = TranscriberChartCursor()
            shown = TranscriberLineChartLogic.resampled(shown ?? next, count: next.count)
            withAnimation(TranscriberChartMotion.morphAnimation(reduceMotion: reduceMotion)) { shown = next }
        }
        .onAppear {
            shown = fractions
            withAnimation(TranscriberChartMotion.revealAnimation(reduceMotion: reduceMotion)) { revealed = true }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityValue(activeIndex.map { points[$0].spoken } ?? points.map(\.spoken).joined(separator: "; "))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: moveFocus(by: 1)
            case .decrement: moveFocus(by: -1)
            @unknown default: break
            }
        }
    }

    private func y(_ fraction: Double) -> CGFloat {
        TranscriberTheme.spacing20 + plotHeight * CGFloat(1 - fraction)
    }

    private func grid(width: CGFloat) -> some View {
        let axis = axis
        return ZStack(alignment: .topLeading) {
            ForEach(Array(axis.ticks.enumerated()), id: \.offset) { index, tick in
                let line = y(axis.maximum > 0 ? tick.value / axis.maximum : 0)
                Path { path in
                    path.move(to: CGPoint(x: TranscriberLineChartMetrics.axisWidth, y: line))
                    path.addLine(to: CGPoint(x: width, y: line))
                }
                .stroke(index == 0 ? TranscriberTheme.chartAxisLabel : TranscriberTheme.chartAxisLabel.opacity(TranscriberTheme.opacityMedium),
                        style: StrokeStyle(lineWidth: TranscriberTheme.hairline,
                                           dash: index == 0 ? [] : [TranscriberBarChartMetrics.dashOn, TranscriberBarChartMetrics.dashOff]))
                Text(tick.text)
                    .font(TranscriberTheme.metadata())
                    .monospacedDigit()
                    .foregroundStyle(TranscriberTheme.chartAxisLabel)
                    .contentTransition(.numericText())
                    .fixedSize()
                    .frame(width: TranscriberLineChartMetrics.axisWidth, alignment: .leading)
                    .position(x: TranscriberLineChartMetrics.axisWidth / 2, y: line)
            }
        }
        .frame(width: width, height: height, alignment: .topLeading)
    }

    private func marks(width: CGFloat, start: CGFloat, end: CGFloat, centres: [CGFloat]) -> some View {
        let drawn = shown.flatMap { $0.count == points.count ? $0 : nil } ?? fractions
        let frames = points.indices.map { index -> CGRect in
            let size = Self.textWidth(points[index].valueText, weight: .semibold)
            let box = TranscriberLineChartMetrics.valueSize.height
            return CGRect(x: centres[index] - size / 2, y: y(fractions[index]) - TranscriberLineChartMetrics.valueLift - box / 2,
                          width: size + TranscriberTheme.spacing4, height: box)
        }
        let standing = TranscriberLineChartLogic.standingLabels(frames)
        return ZStack(alignment: .topLeading) {
            TranscriberLineShape(values: TranscriberLineValues(values: drawn), start: start, end: end)
                .stroke(color, style: StrokeStyle(lineWidth: TranscriberLineChartMetrics.lineWidth, lineCap: .round, lineJoin: .round))
                .frame(width: width, height: plotHeight)
                .offset(y: TranscriberTheme.spacing20)
            ForEach(points.indices, id: \.self) { index in
                let side = index == activeIndex ? TranscriberLineChartMetrics.activeDotSize : TranscriberLineChartMetrics.dotSize
                Circle()
                    .fill(color)
                    .overlay(Circle().strokeBorder(TranscriberTheme.backgroundRaised, lineWidth: TranscriberLineChartMetrics.dotRing / 2))
                    .frame(width: side + TranscriberLineChartMetrics.dotRing, height: side + TranscriberLineChartMetrics.dotRing)
                    .position(x: centres[index], y: y(drawn[index]))
                if standing.contains(index), index != activeIndex {
                    Text(points[index].valueText)
                        .font(TranscriberTheme.sectionHeading())
                        .monospacedDigit()
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .contentTransition(.numericText())
                        .fixedSize()
                        .position(x: centres[index], y: y(drawn[index]) - TranscriberLineChartMetrics.valueLift)
                }
            }
        }
        .frame(width: width, height: height, alignment: .topLeading)
    }

    private func axisLabels(width: CGFloat, centres: [CGFloat]) -> some View {
        let clear = TranscriberBarChartLogic.clearTicks(points.indices.map {
            ($0, centres[$0], Self.textWidth(points[$0].axisLabel, weight: .medium))
        }, gap: TranscriberTheme.spacing8, widensBesideLast: false)
        return ZStack(alignment: .topLeading) {
            ForEach(points.indices.filter(clear.contains), id: \.self) { index in
                Text(points[index].axisLabel)
                    .font(TranscriberTheme.metadata())
                    .foregroundStyle(TranscriberTheme.chartAxisLabel)
                    .fixedSize()
                    .position(x: centres[index], y: y(0) + TranscriberChartMetrics.axisLabelGap + TranscriberBarChartMetrics.axisLabelOffset)
            }
        }
        .frame(width: width, height: height, alignment: .topLeading)
    }

    private func callout(_ index: Int, x: CGFloat, width: CGFloat) -> some View {
        let point = points[index]
        return ZStack(alignment: .topLeading) {
            Rectangle()
                .fill(TranscriberTheme.chartCrosshair.opacity(TranscriberTheme.opacityMedium))
                .frame(width: TranscriberBarChartMetrics.crosshairWidth, height: plotHeight)
                .position(x: x, y: TranscriberTheme.spacing20 + plotHeight / 2)
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                Text(point.axisLabel)
                    .font(TranscriberTheme.captionMedium())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                Text(point.valueText)
                    .font(TranscriberTheme.captionSemibold())
                    .monospacedDigit()
                    .foregroundStyle(TranscriberTheme.textPrimary)
            }
            .padding(.horizontal, TranscriberBarChartMetrics.tooltipPaddingHorizontal)
            .padding(.vertical, TranscriberBarChartMetrics.tooltipPaddingVertical)
            .background(TranscriberTheme.backgroundBase, in: RoundedRectangle(cornerRadius: TranscriberBarChartMetrics.tooltipCornerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: TranscriberBarChartMetrics.tooltipCornerRadius)
                    .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline)
            }
            .fixedSize()
            .transcriberChartTooltip(x: x, y: max(TranscriberBarChartMetrics.tooltipVerticalInset,
                                                  y(fractions[index]) - TranscriberBarChartMetrics.tooltipOffset - TranscriberBarChartMetrics.tooltipVerticalInset),
                                     within: 0...width)
        }
        .frame(width: width, height: height, alignment: .topLeading)
        .allowsHitTesting(false)
    }

    private static func textWidth(_ text: String, weight: Font.Weight) -> CGFloat {
        let font = TranscriberTheme.nativeFont(size: TranscriberChartMetrics.axisLabelSize, weight: weight)
        return ceil((text as NSString).size(withAttributes: [.font: font]).width)
    }

    private func moveFocus(by offset: Int) {
        guard let next = TranscriberBarChartLogic.focusedIndex(from: cursor.origin, by: offset, count: points.count) else { return }
        cursor.focus(next)
    }
}
