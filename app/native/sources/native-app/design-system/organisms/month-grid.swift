// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Month Grid
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The one month of the app: its arrows and title, the weekday row, the weeks and the day cells,
// on the plate a calendar floats on. Every calendar draws its month with these, so the columns,
// the gaps and the marks are the same wherever a day is picked. The measures follow the Calendar
// of Untitled UI, one step denser.

// MARK: - 1. IMPORTS
import SwiftUI

// MARK: - 2. METRICS
/// The lengths of a month. Every column is one square day cell wide, the week number column too,
/// so the grid is symmetric and an arrow can stand on the middle of each outer column.
enum TranscriberMonthGridMetrics {
    static var cell: CGFloat { rem(TranscriberStep.space32) }
    static var rowGap: CGFloat { TranscriberTheme.spacing4 }
    static var blockGap: CGFloat { TranscriberTheme.spacing8 }
    /// The one padding of a calendar plate, the same on all four sides and round its footer.
    static var inset: CGFloat { TranscriberTheme.spacing16 }

    static func gridWidth(showsWeekNumbers: Bool) -> CGFloat {
        cell * CGFloat(columns(showsWeekNumbers))
    }

    /// The width of the plate round a grid, in plain points, for a host that scales it itself.
    static func plateWidthPoints(showsWeekNumbers: Bool) -> CGFloat {
        TranscriberStep.space32 * CGFloat(columns(showsWeekNumbers)) + 2 * TranscriberStep.space16
    }

    static func plateWidth(showsWeekNumbers: Bool) -> CGFloat {
        rem(plateWidthPoints(showsWeekNumbers: showsWeekNumbers))
    }

    fileprivate static func columns(_ showsWeekNumbers: Bool) -> Int { showsWeekNumbers ? 8 : 7 }

    /// The narrowest side column that still has room for the week numbers, in plain points.
    static let weekNumberRoomPoints: CGFloat = 216
    /// The widest a day grows in a side column, in plain points.
    static let widestColumnCellPoints: CGFloat = 36
    static let dotSide: CGFloat = TranscriberStep.space3
    static let todayDotSide: CGFloat = TranscriberStep.space4
    /// The disc of today where it stands outside a month.
    static let todayMarkSide: CGFloat = TranscriberStep.space24
    /// The open ring stands a little larger than the dot, so its middle stays open at every zoom.
    static let ringSide: CGFloat = TranscriberStep.space5
    static let ringWidth: CGFloat = TranscriberStep.strokeHairline
}

/// How dense a month stands: `regular` on a floating plate, `column` in the side column of a page,
/// where the caller says how large a day cell the width between the edges of the column allows.
enum TranscriberMonthGridSize: Equatable {
    case regular
    case column(cell: CGFloat)

    var cell: CGFloat {
        if case .column(let cell) = self { return cell }
        return TranscriberMonthGridMetrics.cell
    }

    var rowGap: CGFloat { self == .regular ? TranscriberMonthGridMetrics.rowGap : TranscriberTheme.spacing2 }
}

// MARK: - 3. DAY
/// What one day of a month shows and says. The calendar that draws the grid decides it, since
/// chosen, banded and ringed mean something else in each.
struct TranscriberMonthDay {
    /// Stands on the dark disc.
    var isChosen = false
    /// Lies on the band of a chosen week or range.
    var isBanded = false
    /// Carries the coral dot under its number, on a quiet disc where no band or choice lies.
    var isToday = false
    /// Where the keyboard stands. The ring shows once the keyboard is in use.
    var isKeyboardDay = false
    /// A day of the month before or after the shown one.
    var isQuiet = false
    var isEnabled = true
    var hasRecorded = false
    var hasUpcoming = false
    /// A tooltip, for a month without a legend.
    var help: String? = nil
    var label = ""
    var value = ""
    var isSelectedForVoiceOver = false
}

// MARK: - 4. HEADER
/// The month's title between its two arrows. Each arrow stands on the middle of an outer column
/// of the grid under it.
struct TranscriberMonthHeader: View {
    let title: String
    var showsWeekNumbers = false
    var size: TranscriberMonthGridSize = .regular
    /// Told -1 for the month before and 1 for the month after.
    let onTurn: @MainActor (Int) -> Void

    var body: some View {
        HStack(spacing: 0) {
            arrow(.caretLeft, "Previous month", by: -1)
            Text(title)
                .font(TranscriberTheme.calloutSemibold())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .frame(maxWidth: .infinity)
                .accessibilityAddTraits(.isHeader)
            arrow(.caretRight, "Next month", by: 1)
        }
        .frame(width: size.cell * CGFloat(TranscriberMonthGridMetrics.columns(showsWeekNumbers)))
    }

    private func arrow(_ icon: TranscriberPhosphorName, _ label: String, by months: Int) -> some View {
        Button { onTurn(months) } label: {
            TranscriberIcon(icon, size: TranscriberTheme.glyphMedium)
                .foregroundStyle(TranscriberTheme.textRow)
        }
        .transcriberIconButton(help: label, size: .regular)
        .accessibilityLabel(label)
        .frame(width: size.cell, height: size.cell)
    }
}

// MARK: - 5. GRID
/// The weekday row and the weeks of one month. `cells` holds whole weeks. A banded run of days in
/// a week is one band with round ends, and the chosen disc stands on top of it.
struct TranscriberMonthGrid: View {
    let cells: [TranscriberCalendarCell]
    let calendar: Calendar
    var showsWeekNumbers = false
    var size: TranscriberMonthGridSize = .regular
    let day: @MainActor (TranscriberCalendarCell) -> TranscriberMonthDay
    let onPick: @MainActor (Date) -> Void

    private var weeks: [[TranscriberCalendarCell]] {
        stride(from: 0, to: cells.count, by: 7).map { Array(cells[$0..<min($0 + 7, cells.count)]) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: size.rowGap) {
            weekdayRow
            ForEach(Array(weeks.enumerated()), id: \.offset) { _, week in
                row(week)
            }
        }
    }

    private var weekdayRow: some View {
        HStack(spacing: 0) {
            if showsWeekNumbers { heading("Wk") }
            ForEach(Array(TranscriberCalendarLogic.weekdaySymbols(calendar: calendar).enumerated()),
                    id: \.offset) { _, symbol in
                heading(String(symbol.prefix(2)))
            }
        }
        .accessibilityHidden(true)
    }

    private func heading(_ text: String) -> some View {
        Text(text)
            .font(TranscriberTheme.captionMedium())
            .foregroundStyle(TranscriberTheme.textTertiary)
            .frame(width: size.cell, height: size.cell)
    }

    private func row(_ week: [TranscriberCalendarCell]) -> some View {
        let days = week.map { $0.date == nil ? nil : day($0) }
        return HStack(spacing: 0) {
            if showsWeekNumbers {
                Text(weekLabel(week))
                    .font(TranscriberTheme.metadata())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .frame(width: size.cell, height: size.cell)
                    .accessibilityHidden(true)
            }
            ForEach(Array(week.enumerated()), id: \.offset) { index, cell in
                if let date = cell.date, let number = cell.day, let shown = days[index] {
                    dayButton(shown, number: number, date: date)
                        .background {
                            if shown.isBanded {
                                band(opens: index == 0 || days[index - 1]?.isBanded != true,
                                     closes: index == days.count - 1 || days[index + 1]?.isBanded != true)
                            }
                        }
                } else {
                    Color.clear
                        .frame(width: size.cell, height: size.cell)
                        .accessibilityHidden(true)
                }
            }
        }
    }

    private func weekLabel(_ week: [TranscriberCalendarCell]) -> String {
        guard let date = week.compactMap(\.date).first else { return "" }
        return "\(TranscriberCalendarLogic.weekNumber(of: date, calendar: calendar))"
    }

    private func band(opens: Bool, closes: Bool) -> some View {
        let radius = size.cell / 2
        return UnevenRoundedRectangle(topLeadingRadius: opens ? radius : 0, bottomLeadingRadius: opens ? radius : 0,
                                      bottomTrailingRadius: closes ? radius : 0, topTrailingRadius: closes ? radius : 0)
            .fill(TranscriberTheme.surfaceSelected)
    }

    private func dayButton(_ shown: TranscriberMonthDay, number: Int, date: Date) -> some View {
        Button { onPick(date) } label: {
            Text("\(number)")
                .font(shown.isChosen ? TranscriberTheme.captionSemibold() : TranscriberTheme.caption())
                .foregroundStyle(ink(shown))
                .frame(width: size.cell, height: size.cell)
                // Over the foot of the cell, so a day with a mark keeps its number on the line of
                // the days without one.
                .overlay(alignment: .bottom) { marks(shown).padding(.bottom, TranscriberTheme.spacing3) }
                .background { disc(shown) }
                .transcriberFocusRing(Circle(), isFocused: shown.isKeyboardDay, placement: .inside)
                .contentShape(Rectangle())
        }
        .buttonStyle(.transcriber(.quiet, shape: .capsule, compresses: false, disabledPlate: false))
        .disabled(!shown.isEnabled)
        .accessibilityLabel(shown.label)
        .accessibilityValue(shown.value)
        .accessibilityAddTraits(shown.isSelectedForVoiceOver ? [.isButton, .isSelected] : .isButton)
        .modifier(TranscriberMonthDayHelp(help: shown.help))
    }

    private func ink(_ shown: TranscriberMonthDay) -> Color {
        if shown.isChosen || shown.isBanded { return TranscriberTheme.textPrimary }
        return shown.isQuiet || !shown.isEnabled ? TranscriberTheme.textTertiary : TranscriberTheme.textPrimary
    }

    @ViewBuilder
    private func disc(_ shown: TranscriberMonthDay) -> some View {
        if shown.isChosen {
            Circle().fill(TranscriberTheme.surfaceMark)
        } else if shown.isToday, !shown.isBanded {
            Circle().fill(TranscriberTheme.surfaceSelected)
        }
    }

    private func marks(_ shown: TranscriberMonthDay) -> some View {
        HStack(spacing: TranscriberTheme.spacing3) {
            // Today's dot keeps the coral of the present on every ground, so it never reads as a
            // meeting. It stands first, before the marks of the meetings of the day.
            if shown.isToday { Self.dot(TranscriberTheme.recording, side: TranscriberMonthGridMetrics.todayDotSide) }
            if shown.hasRecorded {
                Self.dot(Self.dotInk(TranscriberTheme.textTertiary, onChosenDay: shown.isChosen))
            }
            if shown.hasUpcoming {
                Self.ring(Self.dotInk(TranscriberTheme.upcoming, onChosenDay: shown.isChosen))
            }
        }
    }

    /// A mark turns white on the chosen disc, where its own ink can sink into the fill. Dot and
    /// ring still read apart by their shape.
    static func dotInk(_ ink: Color, onChosenDay: Bool) -> Color {
        onChosenDay ? TranscriberTheme.textPrimary : ink
    }

    /// Today where it stands outside a month, as over a day column: the quiet disc with the coral
    /// dot under the number, so today looks the same wherever it is shown.
    static func todayMark(_ number: Int) -> some View {
        Text("\(number)")
            .font(TranscriberTheme.captionSemibold())
            .monospacedDigit()
            .foregroundStyle(TranscriberTheme.textPrimary)
            .frame(width: rem(TranscriberMonthGridMetrics.todayMarkSide),
                   height: rem(TranscriberMonthGridMetrics.todayMarkSide))
            .overlay(alignment: .bottom) {
                dot(TranscriberTheme.recording, side: TranscriberMonthGridMetrics.todayDotSide)
                    .padding(.bottom, TranscriberTheme.spacing2)
            }
            .background { Circle().fill(TranscriberTheme.surfaceSelected) }
    }

    static func dot(_ color: Color, side: CGFloat = TranscriberMonthGridMetrics.dotSide) -> some View {
        Circle()
            .fill(color)
            .frame(width: rem(side), height: rem(side))
            .accessibilityHidden(true)
    }

    /// The width of the open middle of a ring, which has to stay wide enough to see.
    static var ringOpening: CGFloat {
        TranscriberMonthGridMetrics.ringSide - 2 * TranscriberMonthGridMetrics.ringWidth
    }

    /// A coming meeting is an open ring, so it reads apart from a recorded one without its colour.
    static func ring(_ color: Color) -> some View {
        Circle()
            .strokeBorder(color, lineWidth: rem(TranscriberMonthGridMetrics.ringWidth))
            .frame(width: rem(TranscriberMonthGridMetrics.ringSide), height: rem(TranscriberMonthGridMetrics.ringSide))
            .accessibilityHidden(true)
    }
}

/// The tooltip of a day that carries one.
private struct TranscriberMonthDayHelp: ViewModifier {
    let help: String?

    @ViewBuilder
    func body(content: Content) -> some View {
        if let help { content.transcriberHelp(help) } else { content }
    }
}

// MARK: - 6. PLATE
/// The fill, edge and shadow of a calendar that floats on its own.
struct TranscriberCalendarSurface: ViewModifier {
    var isDrawn = true

    @ViewBuilder
    func body(content: Content) -> some View {
        if isDrawn {
            content
                .background(TranscriberTheme.backgroundRaised,
                            in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerDatePanel))
                .overlay {
                    RoundedRectangle(cornerRadius: TranscriberTheme.cornerDatePanel)
                        .strokeBorder(TranscriberTheme.listBorder, lineWidth: TranscriberTheme.hairline)
                        .allowsHitTesting(false)
                }
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(TranscriberTheme.textPrimary.opacity(TranscriberListMetrics.topHighlightOpacity))
                        .frame(height: TranscriberStep.strokeHairline)
                        .padding(.top, TranscriberStep.strokeHairline)
                        .padding(.horizontal, TranscriberTheme.spacing12)
                        .allowsHitTesting(false)
                }
                .transcriberElevation(.overlay)
        } else {
            content
        }
    }
}
