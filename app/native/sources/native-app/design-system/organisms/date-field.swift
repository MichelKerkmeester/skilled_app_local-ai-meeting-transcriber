// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Date Field
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The custom date field and calendars of the Menu panel family: a pure calendar model over the
// person's locale calendar and first weekday, keyboard entry, the three calendars that pick a
// day, a range or a week, and the floating panel every date field opens.
// MARK: - 1. IMPORTS
import AppKit
import Observation
import SwiftUI

// MARK: - 2. CALENDAR LOGIC
/// One cell of the month grid: a day of the month, a day of a neighbouring month in a grid that
/// fills its leading and trailing days, or a leading or trailing blank.
struct TranscriberCalendarCell: Equatable {
    let day: Int?
    let date: Date?
    let isEnabled: Bool
    let isSelected: Bool
    let isToday: Bool
    var isOutsideMonth = false
}

/// The pure calendar rules: the person's locale calendar, its first weekday, the month grid,
/// month navigation, day movement within a range and the typed date formats.
enum TranscriberCalendarLogic {
    /// The person's locale calendar, which carries the locale's first weekday.
    static func localeCalendar(_ locale: Locale) -> Calendar {
        locale.calendar
    }

    /// The short weekday symbols in the calendar's week order, starting at its first weekday.
    static func weekdaySymbols(calendar: Calendar) -> [String] {
        let symbols = calendar.shortWeekdaySymbols
        guard symbols.count == 7 else { return symbols }
        let shift = max(0, min(6, calendar.firstWeekday - 1))
        return Array(symbols[shift...] + symbols[..<shift])
    }

    static func startOfMonth(_ date: Date, calendar: Calendar) -> Date {
        let components = calendar.dateComponents([.year, .month], from: date)
        return calendar.date(from: components) ?? calendar.startOfDay(for: date)
    }

    /// The month grid: leading blanks up to the first weekday, each day with its selected,
    /// today and range state, padded to whole weeks. With `fillsAdjacentDays` the leading and
    /// trailing blanks become the real days of the neighbouring months, marked as outside this
    /// month, so a picker grid has no empty holes at its corners.
    static func cells(for month: Date, selected: Date, today: Date, calendar: Calendar,
                      range: ClosedRange<Date>? = nil, fillsAdjacentDays: Bool = false, leastWeeks: Int = 0) -> [TranscriberCalendarCell] {
        let start = startOfMonth(month, calendar: calendar)
        let dayRange = calendar.range(of: .day, in: .month, for: start) ?? 1..<1
        let firstWeekday = calendar.component(.weekday, from: start)
        let leading = (firstWeekday - calendar.firstWeekday + 7) % 7
        let todayStart = calendar.startOfDay(for: today)
        let selectedStart = calendar.startOfDay(for: selected)
        let lowerBound = range.map { calendar.startOfDay(for: $0.lowerBound) }
        let upperBound = range.map { calendar.startOfDay(for: $0.upperBound) }
        func cell(day: Int, date: Date, outside: Bool) -> TranscriberCalendarCell {
            let dayStart = calendar.startOfDay(for: date)
            let enabled: Bool
            if let lowerBound, let upperBound {
                enabled = dayStart >= lowerBound && dayStart <= upperBound
            } else {
                enabled = true
            }
            return TranscriberCalendarCell(day: day, date: date, isEnabled: enabled,
                                           isSelected: calendar.isDate(dayStart, inSameDayAs: selectedStart),
                                           isToday: calendar.isDate(dayStart, inSameDayAs: todayStart),
                                           isOutsideMonth: outside)
        }
        if fillsAdjacentDays {
            guard let gridStart = calendar.date(byAdding: .day, value: -leading, to: start) else { return [] }
            let total = leading + dayRange.count
            let gridCount = max((total + 6) / 7, leastWeeks) * 7
            return (0..<gridCount).compactMap { index in
                guard let date = calendar.date(byAdding: .day, value: index, to: gridStart) else { return nil }
                let outside = index < leading || index >= leading + dayRange.count
                return cell(day: calendar.component(.day, from: date), date: date, outside: outside)
            }
        }
        let blank = TranscriberCalendarCell(day: nil, date: nil, isEnabled: false, isSelected: false, isToday: false)
        var cells = Array(repeating: blank, count: leading)
        for day in dayRange {
            guard let date = calendar.date(byAdding: .day, value: day - 1, to: start) else { continue }
            cells.append(cell(day: day, date: date, outside: false))
        }
        while cells.count % 7 != 0 { cells.append(blank) }
        return cells
    }

    /// A new formatter costs far more than a date it writes, and a month names every one of its
    /// days, so each form is made once. The cache and a configured formatter are safe to share.
    private nonisolated(unsafe) static let formatters = NSCache<NSString, DateFormatter>()

    private static func formatter(_ form: String, calendar: Calendar, locale: Locale,
                                  configure: (DateFormatter) -> Void) -> DateFormatter {
        let key = [form, "\(calendar.identifier)", calendar.timeZone.identifier, "\(calendar.firstWeekday)",
                   calendar.locale?.identifier ?? "", locale.identifier].joined(separator: "|") as NSString
        if let kept = formatters.object(forKey: key) { return kept }
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.locale = locale
        configure(formatter)
        formatters.setObject(formatter, forKey: key)
        return formatter
    }

    static func monthTitle(_ month: Date, calendar: Calendar, locale: Locale) -> String {
        formatter("month", calendar: calendar, locale: locale) { $0.dateFormat = "LLLL yyyy" }.string(from: month)
    }

    static func fullDateLabel(_ date: Date, calendar: Calendar, locale: Locale) -> String {
        formatter("day", calendar: calendar, locale: locale) {
            $0.dateStyle = .full
            $0.timeStyle = .none
        }.string(from: date)
    }

    static func addingMonths(_ delta: Int, to month: Date, calendar: Calendar) -> Date {
        calendar.date(byAdding: .month, value: delta, to: startOfMonth(month, calendar: calendar)) ?? month
    }

    /// Clamps a date to the allowed day range, comparing whole days.
    static func clamped(_ date: Date, to range: ClosedRange<Date>?, calendar: Calendar) -> Date {
        guard let range else { return date }
        let lower = calendar.startOfDay(for: range.lowerBound)
        let upper = calendar.startOfDay(for: range.upperBound)
        let day = calendar.startOfDay(for: date)
        if day < lower { return lower }
        if day > upper { return upper }
        return day
    }

    /// Moves the date by whole days inside the range, clamping at either end.
    static func moved(_ date: Date, byDays days: Int, calendar: Calendar, range: ClosedRange<Date>?) -> Date {
        let moved = calendar.date(byAdding: .day, value: days, to: calendar.startOfDay(for: date)) ?? date
        return clamped(moved, to: range, calendar: calendar)
    }

    /// Moves the date by months keeping the day of the month where it exists, clamped to range.
    /// Whether a day lies inside the range a field allows.
    static func allows(_ date: Date, in range: ClosedRange<Date>?, calendar: Calendar) -> Bool {
        calendar.isDate(clamped(date, to: range, calendar: calendar), inSameDayAs: date)
    }

    static func movedByMonths(_ date: Date, byMonths months: Int, calendar: Calendar,
                              range: ClosedRange<Date>?) -> Date {
        let moved = calendar.date(byAdding: .month, value: months, to: date) ?? date
        return clamped(moved, to: range, calendar: calendar)
    }

    /// The field's readable date in the person's locale.
    static func formatField(_ date: Date, calendar: Calendar, locale: Locale,
                            display: TranscriberDateDisplay = .medium) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.locale = locale
        if let template = display.template {
            formatter.setLocalizedDateFormatFromTemplate(template)
        } else {
            formatter.dateStyle = .medium
            formatter.timeStyle = .none
        }
        return formatter.string(from: date)
    }

    /// The text without a weekday at its start or end, since the day number alone decides. A
    /// person who only changes the number need not correct the weekday beside it.
    static func withoutWeekday(_ text: String, calendar: Calendar, locale: Locale) -> String {
        let names = DateFormatter()
        names.calendar = calendar
        names.locale = locale
        let edges = CharacterSet.whitespaces.union(CharacterSet(charactersIn: ",.()"))
        let text = text.trimmingCharacters(in: edges)
        // Longest first, so "Thursday" never leaves "rsday" behind.
        let weekdays = ((names.weekdaySymbols ?? []) + (names.shortWeekdaySymbols ?? [])).sorted { $0.count > $1.count }
        for weekday in weekdays {
            for options in [String.CompareOptions([.anchored, .caseInsensitive]), [.anchored, .backwards, .caseInsensitive]] {
                guard let found = text.range(of: weekday, options: options, locale: locale) else { continue }
                // "Sunrise" starts with a short weekday and is not one.
                let next = options.contains(.backwards) ? text[..<found.lowerBound].last : text[found.upperBound...].first
                guard next?.isLetter != true else { continue }
                return text.replacingCharacters(in: found, with: "").trimmingCharacters(in: edges)
            }
        }
        return text
    }

    /// Reads a typed date: the unambiguous yyyy-MM-dd form first, then the locale's medium,
    /// short and long forms, with or without a weekday. Returns nil for anything else.
    static func parse(_ text: String, calendar: Calendar, locale: Locale) -> Date? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        // As it stands first, since a month may be written like a weekday.
        return parseDate(trimmed, calendar: calendar, locale: locale)
            ?? parseDate(withoutWeekday(trimmed, calendar: calendar, locale: locale), calendar: calendar, locale: locale)
    }

    /// "28.12.2026" as the lists write a date, and "28 Dec 2026".
    private static let typedFormats = ["dd.MM.yyyy", "d.M.yyyy", "d MMM yyyy", "d MMMM yyyy"]

    private static func parseDate(_ text: String, calendar: Calendar, locale: Locale) -> Date? {
        let iso = DateFormatter()
        iso.calendar = calendar
        iso.locale = Locale(identifier: "en_US_POSIX")
        iso.dateFormat = "yyyy-MM-dd"
        iso.isLenient = false
        if let date = iso.date(from: text) { return calendar.startOfDay(for: date) }
        for format in typedFormats {
            let formatter = DateFormatter()
            formatter.calendar = calendar
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.dateFormat = format
            formatter.isLenient = false
            if let date = formatter.date(from: text) { return calendar.startOfDay(for: date) }
        }
        for style in [DateFormatter.Style.medium, .short, .long] {
            let formatter = DateFormatter()
            formatter.calendar = calendar
            formatter.locale = locale
            formatter.dateStyle = style
            formatter.timeStyle = .none
            formatter.isLenient = false
            if let date = formatter.date(from: text) { return calendar.startOfDay(for: date) }
        }
        return nil
    }

    /// The week number a row of the month grid is marked with and the page facts read. One rule
    /// everywhere: the ISO 8601 week of the date, whatever week counting the locale calendar
    /// uses, so the turn of the year keeps its last week instead of restarting at one.
    static func weekNumber(of date: Date, calendar: Calendar) -> Int {
        var isoCalendar = Calendar(identifier: .iso8601)
        isoCalendar.timeZone = calendar.timeZone
        return isoCalendar.dateComponents([.weekOfYear], from: date).weekOfYear ?? 0
    }

    /// The ISO form the panel's example shows and the keyboard accepts everywhere.
    static func isoString(_ date: Date, calendar: Calendar) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
}

/// How a closed date field writes its date. A weekday display also draws the field in the boxed
/// chrome of the form fields beside it.
enum TranscriberDateDisplay: Equatable, Sendable {
    case medium
    /// "Thu, 9 October 2025", for a date with a row of its own.
    case weekday
    /// "Thu, 9 Oct 2025", where two dates share a row.
    case shortWeekday

    var template: String? {
        switch self {
        case .medium: return nil
        case .weekday: return "EEEdMMMMyyyy"
        case .shortWeekday: return "EEEdMMMyyyy"
        }
    }

    var isBoxed: Bool { self != .medium }

    /// This way of writing the date and the shorter ones a narrow field falls back to, longest first.
    var forms: [TranscriberDateDisplay] {
        switch self {
        case .weekday: return [.weekday, .shortWeekday, .medium]
        case .shortWeekday: return [.shortWeekday, .medium]
        case .medium: return [.medium]
        }
    }

    /// The first form whose text fits in `room`, so a field never cuts a date mid-word. Before
    /// anything is measured the field keeps its own form, and the shortest one is the last resort.
    func fitting(widths: [TranscriberDateDisplay: CGFloat], room: CGFloat) -> TranscriberDateDisplay {
        guard room > 0 else { return self }
        return forms.first { (widths[$0] ?? 0) <= room } ?? forms.last ?? self
    }
}

// MARK: - 3. MODEL
/// The open date picker's state: the highlighted day, the displayed month, the allowed range
/// and the typed field text.
@MainActor
@Observable
final class TranscriberDatePickerModel {
    var selected: Date
    var displayedMonth: Date
    var range: ClosedRange<Date>?
    var calendar: Calendar
    var locale: Locale
    var text: String
    var isInvalid = false
    var now: () -> Date
    var onSelect: (Date) -> Void = { _ in }
    var onClose: () -> Void = {}
    var monthTitle: String = ""

    init(selection: Date, range: ClosedRange<Date>? = nil, locale: Locale = .autoupdatingCurrent,
         now: @escaping () -> Date = Date.init) {
        self.locale = locale
        let calendar = TranscriberCalendarLogic.localeCalendar(locale)
        self.calendar = calendar
        self.range = range
        self.now = now
        let clamped = TranscriberCalendarLogic.clamped(selection, to: range, calendar: calendar)
        self.selected = clamped
        self.displayedMonth = TranscriberCalendarLogic.startOfMonth(clamped, calendar: calendar)
        self.text = TranscriberCalendarLogic.isoString(clamped, calendar: calendar)
    }

    var cells: [TranscriberCalendarCell] {
        TranscriberCalendarLogic.cells(for: displayedMonth, selected: selected, today: now(),
                                  calendar: calendar, range: range)
    }

    /// Six whole weeks with the days of the months beside. The panel's window takes its size once,
    /// as it opens, so every month has the height of the longest and nothing moves between months.
    var gridCells: [TranscriberCalendarCell] {
        TranscriberCalendarLogic.cells(for: displayedMonth, selected: selected, today: now(), calendar: calendar,
                                       range: range, fillsAdjacentDays: true, leastWeeks: 6)
    }

    var weekdaySymbols: [String] {
        TranscriberCalendarLogic.weekdaySymbols(calendar: calendar)
    }

    func title() -> String {
        TranscriberCalendarLogic.monthTitle(displayedMonth, calendar: calendar, locale: locale)
    }

    func changeMonth(by delta: Int) {
        displayedMonth = TranscriberCalendarLogic.addingMonths(delta, to: displayedMonth, calendar: calendar)
        let first = displayedMonth
        if !cells.contains(where: { $0.isSelected && $0.isEnabled }) {
            let clamped = TranscriberCalendarLogic.clamped(first, to: range, calendar: calendar)
            selected = clamped
            displayedMonth = TranscriberCalendarLogic.startOfMonth(clamped, calendar: calendar)
            text = TranscriberCalendarLogic.isoString(selected, calendar: calendar)
        }
    }

    /// Keyboard day navigation: moves the highlight by days, wraps months and clamps to range.
    func moveSelection(byDays days: Int) {
        setSelected(TranscriberCalendarLogic.moved(selected, byDays: days, calendar: calendar, range: range))
    }

    func moveSelection(byMonths months: Int) {
        setSelected(TranscriberCalendarLogic.movedByMonths(selected, byMonths: months, calendar: calendar, range: range))
    }

    /// Highlights one day without committing it, as arrow keys do.
    func highlight(_ date: Date) {
        setSelected(TranscriberCalendarLogic.clamped(date, to: range, calendar: calendar))
    }

    private func setSelected(_ date: Date) {
        selected = date
        displayedMonth = TranscriberCalendarLogic.startOfMonth(date, calendar: calendar)
        text = TranscriberCalendarLogic.isoString(date, calendar: calendar)
        isInvalid = false
    }

    /// A click or Return on a day commits it and closes the panel.
    func commit(_ date: Date) {
        let clamped = TranscriberCalendarLogic.clamped(date, to: range, calendar: calendar)
        selected = clamped
        isInvalid = false
        onSelect(clamped)
        onClose()
    }

    func commitSelection() {
        commit(selected)
    }

    /// A typed day that no key has committed yet, or nil when the text says the highlighted day or
    /// cannot be read.
    var pendingTyped: Date? {
        TranscriberCalendarLogic.parse(text, calendar: calendar, locale: locale)
            .map { TranscriberCalendarLogic.clamped($0, to: range, calendar: calendar) }
            .flatMap { calendar.isDate($0, inSameDayAs: selected) ? nil : $0 }
    }

    /// Parses the typed date and commits it. Invalid text marks the field and keeps the panel open.
    func commitTyped() -> Bool {
        guard let date = TranscriberCalendarLogic.parse(text, calendar: calendar, locale: locale) else {
            isInvalid = true
            return false
        }
        commit(date)
        return true
    }
}

// MARK: - RANGE
/// A range picked on one calendar. The first day alone is already a range of one day, and the
/// next pick stretches it, swapping the ends when it lies before the first.
struct TranscriberRangeSelection: Equatable {
    var first: Date?
    var last: Date?
    /// True after a first pick, until the second one.
    private(set) var awaitsEnd = false

    init(first: Date? = nil, last: Date? = nil) {
        self.first = first
        self.last = last
    }

    mutating func pick(_ day: Date) {
        if awaitsEnd, let start = first {
            first = min(start, day)
            last = max(start, day)
            awaitsEnd = false
        } else {
            first = day
            last = day
            awaitsEnd = true
        }
    }

    /// Sets one end from a typed day, keeping the two in order.
    mutating func type(_ day: Date, isFirst: Bool) {
        let other = (isFirst ? last : first) ?? day
        first = min(day, other)
        last = max(day, other)
        awaitsEnd = false
    }

    func contains(_ day: Date) -> Bool {
        guard let first, let last else { return false }
        return day >= first && day <= last
    }
}

/// What one day of the range calendar draws over its number.
struct TranscriberRangeDayMarks: Equatable {
    /// An end of the range, a solid circle.
    let disc: Bool
    /// A day between the ends, on the band that joins them.
    let band: Bool
    /// Where the keyboard stands. An end carries it too, or the arrows would lose their place there.
    let ring: Bool
    /// Today, with its dot under the number whatever else marks the day.
    let today: Bool

    init(isEnd: Bool, isInside: Bool, isKeyboardDay: Bool, isToday: Bool) {
        disc = isEnd
        band = isInside && !isEnd
        ring = isKeyboardDay
        today = isToday
    }
}

/// The calendar page of a panel that picks a range: the month, the band between the two ends and
/// the two days as fields. Each pick applies at once. The arrows move a day, Page Up and Page
/// Down a month, and Return picks.
struct TranscriberRangeCalendarPage: View {
    static var width: CGFloat { TranscriberMonthGridMetrics.plateWidthPoints(showsWeekNumbers: false) }

    var locale: Locale = .autoupdatingCurrent
    var now: () -> Date = Date.init
    let onPick: (Date, Date) -> Void
    @State private var selection: TranscriberRangeSelection
    @State private var month: Date
    @State private var focusDay: Date
    @State private var fromText = ""
    @State private var toText = ""
    @State private var refused = false
    @FocusState private var gridFocused: Bool
    @FocusState private var typing: Bool?

    init(first: Date?, last: Date?, locale: Locale = .autoupdatingCurrent, now: @escaping () -> Date = Date.init,
         onPick: @escaping (Date, Date) -> Void) {
        self.locale = locale
        self.now = now
        self.onPick = onPick
        let start = first ?? now()
        let calendar = TranscriberCalendarLogic.localeCalendar(locale)
        _selection = State(initialValue: TranscriberRangeSelection(first: first, last: last))
        _month = State(initialValue: TranscriberCalendarLogic.startOfMonth(start, calendar: calendar))
        _focusDay = State(initialValue: calendar.startOfDay(for: start))
    }

    private var calendar: Calendar { TranscriberCalendarLogic.localeCalendar(locale) }

    private func written(_ day: Date?) -> String {
        guard let day else { return "" }
        return TranscriberCalendarLogic.formatField(day, calendar: calendar, locale: locale, display: .medium)
    }

    var body: some View {
        let cells = TranscriberCalendarLogic.cells(for: month, selected: focusDay, today: now(), calendar: calendar,
                                                   range: nil, fillsAdjacentDays: true)
        VStack(alignment: .leading, spacing: 0) {
            VStack(spacing: TranscriberMonthGridMetrics.blockGap) {
                TranscriberMonthHeader(title: TranscriberCalendarLogic.monthTitle(month, calendar: calendar,
                                                                                  locale: locale),
                                       onTurn: turnMonth)
                TranscriberMonthGrid(cells: cells, calendar: calendar, day: shown) { date in
                    focusDay = date
                    pick(date)
                }
                .focusable()
                .focused($gridFocused)
                .focusEffectDisabled()
                .onKeyPress(.leftArrow) { move(days: -1) }
                .onKeyPress(.rightArrow) { move(days: 1) }
                .onKeyPress(.upArrow) { move(days: -7) }
                .onKeyPress(.downArrow) { move(days: 7) }
                .onKeyPress(.pageUp) { move(months: -1) }
                .onKeyPress(.pageDown) { move(months: 1) }
                .onKeyPress(.home) { move(days: -daysIntoWeek) }
                .onKeyPress(.end) { move(days: 6 - daysIntoWeek) }
                .onKeyPress(.return) { pick(focusDay); return .handled }
            }
            .padding(TranscriberMonthGridMetrics.inset)
            TranscriberDivider(tone: .list)
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                HStack(spacing: TranscriberTheme.spacing8) {
                    field("From", text: $fromText, isFirst: true)
                    Text("–")
                        .font(TranscriberTheme.callout())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .accessibilityHidden(true)
                    field("To", text: $toText, isFirst: false)
                }
                if refused {
                    TranscriberFieldError("Type it like \(written(selection.first ?? now())).")
                }
            }
            .padding(TranscriberMonthGridMetrics.inset)
        }
        .frame(width: rem(Self.width))
        .onAppear {
            fromText = written(selection.first)
            toText = written(selection.last)
            gridFocused = true
            // A grid that is not in its window yet drops the first request.
            Task { @MainActor in gridFocused = true }
        }
    }

    /// The keyboard's day goes along into the month shown, or the next arrow key would jump back to the
    /// month left and Return would pick a day nobody sees.
    private func turnMonth(by months: Int) {
        month = TranscriberCalendarLogic.addingMonths(months, to: month, calendar: calendar)
        // Counted from the day's own month: a day clicked in the month beside is not in the shown one.
        let own = TranscriberCalendarLogic.startOfMonth(focusDay, calendar: calendar)
        let apart = calendar.dateComponents([.month], from: own, to: month).month ?? 0
        focusDay = TranscriberCalendarLogic.movedByMonths(focusDay, byMonths: apart, calendar: calendar, range: nil)
    }

    /// The two ends are chosen days, and a band joins them across the days between.
    private func shown(_ cell: TranscriberCalendarCell) -> TranscriberMonthDay {
        guard let date = cell.date else { return TranscriberMonthDay() }
        let inside = selection.contains(date)
        let marks = TranscriberRangeDayMarks(
            isEnd: date == selection.first || date == selection.last, isInside: inside,
            isKeyboardDay: gridFocused && date == focusDay, isToday: cell.isToday)
        return TranscriberMonthDay(
            isChosen: marks.disc, isBanded: marks.band || (marks.disc && selection.first != selection.last),
            isToday: marks.today, isKeyboardDay: marks.ring, isQuiet: cell.isOutsideMonth,
            label: TranscriberCalendarLogic.fullDateLabel(date, calendar: calendar, locale: locale),
            value: cell.isToday ? "Today" : "", isSelectedForVoiceOver: inside)
    }

    private func field(_ name: String, text: Binding<String>, isFirst: Bool) -> some View {
        TextField("", text: text)
            .textFieldStyle(.plain)
            .focused($typing, equals: isFirst)
            .transcriberField(name, value: text.wrappedValue, isFocused: typing == isFirst, isInvalid: refused,
                              font: TranscriberTheme.callout(), accessibilityLabel: name)
            .onSubmit {
                guard let day = TranscriberCalendarLogic.parse(text.wrappedValue, calendar: calendar, locale: locale) else {
                    refused = true
                    return
                }
                selection.type(day, isFirst: isFirst)
                month = TranscriberCalendarLogic.startOfMonth(day, calendar: calendar)
                focusDay = day
                apply()
            }
    }

    private func pick(_ date: Date) {
        selection.pick(date)
        apply()
    }

    private func apply() {
        refused = false
        fromText = written(selection.first)
        toText = written(selection.last)
        if let first = selection.first, let last = selection.last { onPick(first, last) }
    }

    /// How many days the keyboard's day stands after the first day of its week.
    private var daysIntoWeek: Int {
        (calendar.component(.weekday, from: focusDay) - calendar.firstWeekday + 7) % 7
    }

    private func move(days: Int = 0, months: Int = 0) -> KeyPress.Result {
        focusDay = months != 0
            ? TranscriberCalendarLogic.movedByMonths(focusDay, byMonths: months, calendar: calendar, range: nil)
            : TranscriberCalendarLogic.moved(focusDay, byDays: days, calendar: calendar, range: nil)
        month = TranscriberCalendarLogic.startOfMonth(focusDay, calendar: calendar)
        return .handled
    }
}

// MARK: - 4. CALENDAR PANEL VIEW
/// The custom calendar and typed date field drawn inside the floating host: a month header,
/// the locale's weekday row, the day grid and a date field that accepts the ISO form.
struct TranscriberCalendarPanelView: View {
    let model: TranscriberDatePickerModel
    /// False inside a menu, which brings its own panel.
    var drawsSurface = true
    @FocusState private var fieldFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(spacing: TranscriberMonthGridMetrics.blockGap) {
                TranscriberMonthHeader(title: model.title()) { model.changeMonth(by: $0) }
                TranscriberMonthGrid(cells: model.gridCells, calendar: model.calendar, day: shown) { date in
                    model.commit(date)
                }
            }
            .padding(TranscriberMonthGridMetrics.inset)
            TranscriberDivider(tone: .list)
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                entry
                if model.isInvalid {
                    TranscriberFieldError("Type it like \(TranscriberCalendarLogic.isoString(model.selected, calendar: model.calendar)).")
                }
            }
            .padding(TranscriberMonthGridMetrics.inset)
        }
        .frame(width: TranscriberDateFieldMetrics.panelWidth)
        .modifier(TranscriberCalendarSurface(isDrawn: drawsSurface))
    }

    private var entry: some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            TextField("", text: Binding(get: { model.text }, set: { model.text = $0; model.isInvalid = false }))
                .textFieldStyle(.plain)
                .font(TranscriberTheme.callout().monospacedDigit())
                .focused($fieldFocused)
                .transcriberField("yyyy-MM-dd", value: model.text, isFocused: fieldFocused, isInvalid: model.isInvalid,
                             font: TranscriberTheme.callout(), accessibilityLabel: "Date", chrome: .boxed)
                .onSubmit {
                    if model.commitTyped() { model.onClose() }
                }
                .accessibilityLabel("Date")
            Button { model.commit(model.now()) } label: { TranscriberButtonLabel("Today") }
                .buttonStyle(.transcriber(.secondary))
                .fixedSize()
                .disabled(!TranscriberCalendarLogic.allows(model.now(), in: model.range, calendar: model.calendar))
        }
    }

    private func shown(_ cell: TranscriberCalendarCell) -> TranscriberMonthDay {
        guard let date = cell.date else { return TranscriberMonthDay() }
        return TranscriberMonthDay(
            isChosen: cell.isSelected, isToday: cell.isToday, isQuiet: cell.isOutsideMonth, isEnabled: cell.isEnabled,
            label: TranscriberCalendarLogic.fullDateLabel(date, calendar: model.calendar, locale: model.locale),
            value: cell.isSelected ? "Selected" : (cell.isToday ? "Today" : ""),
            isSelectedForVoiceOver: cell.isSelected)
    }
}

/// Where a month picker stands. `floating` is the panel a date title opens, with its surface,
/// legend and Today. `column` sits in a page's own side column: the same month in the denser size,
/// without a legend or Today, because the page names the marks on hover and has a Today of its own.
enum TranscriberMonthPickerForm { case floating, column }

/// The month picker a page opens under its date title: the month with its arrows, one row per
/// week with the week number at the leading edge, a dot under a day that holds a recorded or a
/// coming meeting, the chosen day filled, its whole week marked, a legend and Today. A press on
/// a day commits it at once. The arrows of the keyboard move the ringed day and Return commits
/// it, which the host page routes while the picker stands open.
struct TranscriberMonthPickerView: View {
    @Binding var month: Date
    let selected: Date
    let focusDay: Date
    let today: Date
    var recordedDays: Set<Date> = []
    var upcomingDays: Set<Date> = []
    var calendar: Calendar = .current
    var locale: Locale = .autoupdatingCurrent
    let onPick: (Date) -> Void
    var onToday: (() -> Void)? = nil
    var form: TranscriberMonthPickerForm = .floating

    /// The room a column gives the month, in points as drawn. Too narrow for eight columns, the
    /// month drops its week numbers. Wide, its cells grow up to a largest size.
    var columnRoom: CGFloat = rem(TranscriberMonthGridMetrics.weekNumberRoomPoints)

    private var inColumn: Bool { form == .column }
    private var showsWeekNumbers: Bool { !inColumn || columnRoom >= rem(TranscriberMonthGridMetrics.weekNumberRoomPoints) - 0.5 }
    private var size: TranscriberMonthGridSize {
        guard inColumn else { return .regular }
        return .column(cell: min(rem(TranscriberMonthGridMetrics.widestColumnCellPoints), columnRoom / (showsWeekNumbers ? 8 : 7)))
    }

    private var cells: [TranscriberCalendarCell] {
        TranscriberCalendarLogic.cells(for: month, selected: focusDay, today: today,
                                       calendar: calendar, fillsAdjacentDays: true)
    }

    /// The days of the week row that holds the chosen day, which the band marks whole.
    private func chosenWeek(of cells: [TranscriberCalendarCell]) -> Set<Date> {
        let index = cells.firstIndex { $0.date.map { calendar.isDate($0, inSameDayAs: selected) } ?? false }
        guard let index else { return [] }
        let start = index - index % 7
        return Set(cells[start..<min(start + 7, cells.count)].compactMap(\.date))
    }

    var body: some View {
        Group {
            if inColumn {
                VStack(spacing: 0) { monthOnly }
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    VStack(spacing: TranscriberMonthGridMetrics.blockGap) {
                        monthOnly
                        legend
                    }
                    .padding(TranscriberMonthGridMetrics.inset)
                    TranscriberDivider(tone: .list)
                    footer
                        .padding(TranscriberMonthGridMetrics.inset)
                }
                .frame(width: TranscriberMonthGridMetrics.plateWidth(showsWeekNumbers: true))
                .modifier(TranscriberCalendarSurface())
            }
        }
        .font(TranscriberTheme.caption())
        .foregroundStyle(TranscriberTheme.textPrimary)
        .accessibilityElement(children: .contain)
        // A month that only stands in a column is not the chooser a title opens, and says so.
        .accessibilityLabel(inColumn ? "Month" : "Choose a day")
    }

    /// The arrows, the title and the weeks, which both forms draw with the shared month.
    @ViewBuilder
    private var monthOnly: some View {
        let cells = self.cells
        let week = chosenWeek(of: cells)
        TranscriberMonthHeader(title: TranscriberCalendarLogic.monthTitle(month, calendar: calendar, locale: locale),
                               showsWeekNumbers: showsWeekNumbers, size: size) { delta in
            month = TranscriberCalendarLogic.addingMonths(delta, to: month, calendar: calendar)
        }
        TranscriberMonthGrid(cells: cells, calendar: calendar, showsWeekNumbers: showsWeekNumbers, size: size,
                             day: { shown($0, inChosenWeek: week) }) { date in
            onPick(calendar.startOfDay(for: date))
        }
    }

    private func shown(_ cell: TranscriberCalendarCell, inChosenWeek week: Set<Date>) -> TranscriberMonthDay {
        guard let date = cell.date else { return TranscriberMonthDay() }
        let dayStart = calendar.startOfDay(for: date)
        let isSelected = calendar.isDate(dayStart, inSameDayAs: selected)
        let hasRecorded = !cell.isOutsideMonth && recordedDays.contains(dayStart)
        let hasUpcoming = !cell.isOutsideMonth && upcomingDays.contains(dayStart)
        return TranscriberMonthDay(
            isChosen: isSelected, isBanded: week.contains(date), isToday: cell.isToday,
            isKeyboardDay: calendar.isDate(dayStart, inSameDayAs: focusDay), isQuiet: cell.isOutsideMonth,
            hasRecorded: hasRecorded, hasUpcoming: hasUpcoming,
            // A column has no legend, so a marked day says what its marks mean.
            help: inColumn && (hasRecorded || hasUpcoming)
                ? accessibilityDots(recorded: hasRecorded, upcoming: hasUpcoming, isToday: false) : nil,
            label: TranscriberCalendarLogic.fullDateLabel(date, calendar: calendar, locale: locale),
            value: accessibilityDots(recorded: hasRecorded, upcoming: hasUpcoming, isToday: cell.isToday),
            isSelectedForVoiceOver: isSelected)
    }

    private func accessibilityDots(recorded: Bool, upcoming: Bool, isToday: Bool) -> String {
        var words: [String] = []
        if recorded { words.append("Recorded meeting") }
        if upcoming { words.append("Upcoming meeting") }
        if isToday { words.append("Today") }
        return words.joined(separator: ", ")
    }

    private var legend: some View {
        HStack(spacing: TranscriberTheme.spacing16) {
            HStack(spacing: TranscriberTheme.spacing3) {
                TranscriberMonthGrid.dot(TranscriberTheme.textTertiary)
                Text("Recorded")
            }
            HStack(spacing: TranscriberTheme.spacing3) {
                TranscriberMonthGrid.ring(TranscriberTheme.upcoming)
                Text("Upcoming")
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }

    private var footer: some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            Text("Pick a day or week")
            Spacer(minLength: 0)
            if let onToday {
                Button(action: onToday) {
                    HStack(spacing: TranscriberTheme.spacing6) {
                        Text("Today")
                        TranscriberShortcutHint(shortcut: TranscriberShortcut("t", []))
                    }
                    .padding(.horizontal, rem(TranscriberControlSize.regular.sidePadding))
                }
                .buttonStyle(.transcriber(.secondary, size: .regular))
                .transcriberHelp("Back to today (T)")
                .accessibilityLabel("Back to today")
            }
        }
    }
}

// MARK: - 5. DATE PANEL HOST
/// The floating host for the date field's calendar and the graphical calendar. It takes the
/// keyboard without activating the app, routes the calendar keys and closes on the same triggers
/// as the Menu panel host.
@MainActor
final class TranscriberDatePanelHost {
    static let shared = TranscriberDatePanelHost()
    private(set) var window: TranscriberMenuPanelWindow?
    private var model: TranscriberDatePickerModel?
    private var hostingView: NSView?
    private var parentWindow: NSWindow?
    private var parentWasKey = false
    private var onClose: (() -> Void)?
    private var observers: [NSObjectProtocol] = []
    private var keyMonitor: Any?
    private var localMonitor: Any?
    private var globalMonitor: Any?
    private var isClosing = false

    var isOpen: Bool { window != nil }

    /// The frame the calendar is placed in: its window where the calendar fits beside its field,
    /// else the screen, so a calendar of fixed height never covers the field it came from.
    static func placementBounds(for anchor: TranscriberMenuPanelAnchor, panelHeight: CGFloat, visibleFrame: CGRect,
                                parentFrame: CGRect?, zoom: CGFloat = 1) -> CGRect {
        guard case .list = anchor,
              let window = TranscriberMenuPanelLayout.windowBounds(for: anchor, visibleFrame: visibleFrame,
                                                                   parentFrame: parentFrame, zoom: zoom)
        else { return visibleFrame }
        let beside = TranscriberMenuPanelLayout.room(for: anchor, visibleFrame: window, parentFrame: nil, zoom: zoom)
        return beside * zoom >= panelHeight ? window : visibleFrame
    }

    func present(selection: Date, range: ClosedRange<Date>? = nil, locale: Locale = .autoupdatingCurrent,
                 anchor: TranscriberMenuPanelAnchor, parent: NSWindow?, onClose: (() -> Void)? = nil,
                 onSelect: @escaping (Date) -> Void) {
        close()
        self.onClose = onClose
        let model = TranscriberDatePickerModel(selection: selection, range: range, locale: locale)
        let host = self
        model.onSelect = onSelect
        model.onClose = { host.close() }
        self.model = model
        self.parentWindow = parent
        self.parentWasKey = parent?.isKeyWindow ?? false
        let panelWidth = TranscriberDateFieldMetrics.panelWidth
        let margin = TranscriberElevation.windowMargin(.live)
        let root = TranscriberCalendarPanelView(model: model).padding(margin)
        let hosting = NSHostingView(rootView: root)
        hosting.layoutSubtreeIfNeeded()
        let fitted = hosting.fittingSize
        let panelHeight = max((fitted.height.isFinite ? fitted.height : 0) - 2 * margin,
                              TranscriberDateFieldMetrics.minimumPanelHeight)
        let panelSize = CGSize(width: panelWidth, height: panelHeight)
        let visible = TranscriberMenuPanelLayout.visibleFrame(
            for: anchor,
            screens: NSScreen.screens.map { ($0.frame, $0.visibleFrame) },
            parentVisibleFrame: parent?.screen?.visibleFrame
        )
        let zoom = TranscriberTheme.zoom.factor
        let bounds = Self.placementBounds(for: anchor, panelHeight: panelHeight, visibleFrame: visible,
                                          parentFrame: parent?.frame, zoom: zoom)
        let frame = TranscriberMenuPanelLayout.place(anchor: anchor, panelSize: panelSize,
                                                visibleFrame: bounds, zoom: zoom)
        let panelWindow = TranscriberMenuPanelWindow()
        let windowFrame = NSRect(x: frame.origin.x - margin, y: frame.origin.y - margin,
                                 width: panelSize.width + 2 * margin, height: panelSize.height + 2 * margin)
        panelWindow.setFrame(windowFrame, display: false)
        hosting.frame = NSRect(origin: .zero, size: windowFrame.size)
        hosting.autoresizingMask = [.width, .height]
        panelWindow.contentView = hosting
        self.window = panelWindow
        self.hostingView = hosting
        if let parent { parent.addChildWindow(panelWindow, ordered: .above) }
        panelWindow.makeKeyAndOrderFront(nil)
        installMonitors(for: panelWindow, parent: parent)
    }

    private func installMonitors(for panelWindow: NSWindow, parent: NSWindow?) {
        let host = self
        localMonitor = NSEvent.addLocalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { event in
            MainActor.assumeIsolated {
                if event.window !== panelWindow { host.close(keepingTyped: true) }
            }
            return event
        }
        globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { _ in
            Task { @MainActor in host.close(keepingTyped: true) }
        }
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            MainActor.assumeIsolated {
                guard event.window === panelWindow else { return event }
                return host.handleKey(event) ? nil : event
            }
        }
        for name in [NSWorkspace.activeSpaceDidChangeNotification, NSWorkspace.willSleepNotification,
                     NSApplication.didChangeScreenParametersNotification, NSApplication.didHideNotification] {
            observers.append(NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { _ in
                Task { @MainActor in host.close() }
            })
        }
        if let parent {
            for name in [NSWindow.didMoveNotification, NSWindow.didResizeNotification, NSWindow.willBeginSheetNotification] {
                observers.append(NotificationCenter.default.addObserver(forName: name, object: parent, queue: .main) { _ in
                    Task { @MainActor in host.close() }
                })
            }
        }
        observers.append(NotificationCenter.default.addObserver(forName: NSWindow.didResignKeyNotification,
                                                                object: panelWindow, queue: .main) { [weak host] _ in
            Task { @MainActor in
                guard let host, host.window === panelWindow, panelWindow.isVisible else { return }
                host.close(keepingTyped: true)
            }
        })
    }

    private func handleKey(_ event: NSEvent) -> Bool {
        guard let model else { return false }
        if (event.window?.firstResponder as? NSTextView)?.isFieldEditor == true {
            // The typed field keeps printable keys, arrows and Return; Escape closes.
            if event.keyCode == 53 { close(); return true }
            return false
        }
        switch event.keyCode {
        case 48: return true
        case 53: close(); return true
        case 123: model.moveSelection(byDays: -1); return true
        case 124: model.moveSelection(byDays: 1); return true
        case 125: model.moveSelection(byDays: 7); return true
        case 126: model.moveSelection(byDays: -7); return true
        case 116: model.moveSelection(byMonths: -1); return true
        case 121: model.moveSelection(byMonths: 1); return true
        case 36, 76, 49: model.commitSelection(); return true
        default:
            break
        }
        if event.modifierFlags.contains(.command), event.charactersIgnoringModifiers == "." {
            close()
            return true
        }
        return false
    }

    /// A click elsewhere keeps a day typed in the panel, as leaving the field does. Escape drops it.
    func close(keepingTyped: Bool = false) {
        guard let panelWindow = window, !isClosing else { return }
        isClosing = true
        if keepingTyped, let model, let typed = model.pendingTyped { model.onSelect(typed) }
        defer { isClosing = false }
        if let keyMonitor { NSEvent.removeMonitor(keyMonitor) }
        if let localMonitor { NSEvent.removeMonitor(localMonitor) }
        if let globalMonitor { NSEvent.removeMonitor(globalMonitor) }
        keyMonitor = nil
        localMonitor = nil
        globalMonitor = nil
        for observer in observers { NotificationCenter.default.removeObserver(observer) }
        observers.removeAll()
        if let parent = parentWindow, panelWindow.parent != nil {
            parent.removeChildWindow(panelWindow)
        }
        panelWindow.orderOut(nil)
        panelWindow.contentView = nil
        let restoreParent = parentWindow
        let shouldRestore = parentWasKey && restoreParent?.isVisible == true && !(restoreParent?.isKeyWindow ?? true)
        window = nil
        model = nil
        hostingView = nil
        parentWindow = nil
        parentWasKey = false
        if shouldRestore { restoreParent?.makeKey() }
        // The field only commits typed text while its calendar is shut, so it has to hear about a
        // calendar that was dismissed without a choice too.
        let closed = onClose
        onClose = nil
        closed?()
    }
}

// MARK: - 6. DATE FIELD
/// What a field that is still being typed in says so far. Clicking a button leaves the caret in the
/// field, so a form that acts on a click asks for this instead of trusting the last committed date.
enum TranscriberTypedDate: Equatable {
    case readable(Date)
    case unreadable

    /// The typed date, or `committed` when nothing is being typed. Nil when it cannot be read.
    static func resolved(_ typed: TranscriberTypedDate?, committed: Date) -> Date? {
        switch typed {
        case nil: return committed
        case .readable(let date): return date
        case .unreadable: return nil
        }
    }
}

/// The closed date field: the date in the person's locale, editable by typing yyyy-MM-dd or the
/// locale form, with a calendar button that opens the custom calendar panel below it.
struct TranscriberDateField: View {
    let itemID: String
    var label: String? = nil
    @Binding var selection: Date
    var range: ClosedRange<Date>? = nil
    var width: CGFloat? = nil
    /// Takes the width of its form column instead of a fixed one.
    var fillsWidth = false
    var display: TranscriberDateDisplay = .medium
    /// The dates of other fields as wide as this one, so all of them write in one form: the longest
    /// that holds every one of these dates.
    var alongside: [Date] = []
    /// Draws the invalid edge for a form that already knows the date is wrong, such as an end
    /// before its start.
    var marksInvalid = false
    var locale: Locale = .autoupdatingCurrent
    /// The zone the field shows and reads in; nil keeps the locale calendar's own zone. A form
    /// whose draft stands in another zone passes it, so the day named matches the clock times.
    var timeZone: TimeZone? = nil
    var now: () -> Date = Date.init
    /// Told what the text says on every keystroke, and nil once the field shows its own date again.
    var onTyping: ((TranscriberTypedDate?) -> Void)? = nil
    /// Called after Return has committed the typed date, so the form can make its one decision.
    var onSubmit: () -> Void = {}
    /// A form can hold this binding to put the caret back after a refused save.
    var externalFocus: FocusState<Bool>.Binding? = nil
    @State private var text: String = ""
    @State private var isInvalid = false
    @State private var isOpen = false
    @State private var isHovering = false
    @State private var anchorModel = TranscriberMenuAnchorModel()
    @State private var formWidths: [TranscriberDateDisplay: CGFloat] = [:]
    @State private var textRoom: CGFloat = 0
    @FocusState private var isFocused: Bool
    @Environment(\.transcriberLooksEnabled) private var looksEnabled
    @Environment(\.transcriberForcedInteractionState) private var forcedInteraction

    private var calendar: Calendar {
        var calendar = TranscriberCalendarLogic.localeCalendar(locale)
        if let timeZone { calendar.timeZone = timeZone }
        return calendar
    }

    /// The form of the date the field's width has room for.
    private var shownDisplay: TranscriberDateDisplay {
        // The text field keeps a little air beside its words.
        display.fitting(widths: formWidths, room: textRoom - TranscriberTheme.spacing4)
    }

    private func written(_ date: Date, as form: TranscriberDateDisplay) -> String {
        TranscriberCalendarLogic.formatField(date, calendar: calendar, locale: locale, display: form)
    }

    private func displayed(_ date: Date) -> String {
        written(date, as: shownDisplay)
    }

    private var corner: CGFloat {
        display.isBoxed ? TranscriberTheme.cornerField : TranscriberTheme.cornerTrigger
    }

    /// The edges of the shared field in a form, and the plain one of a pop-up button elsewhere.
    /// The closed field's plain edge is the button edge, and a disabled one wears the faint edge
    /// of every disabled field.
    private var edges: [(color: Color, width: CGFloat)] {
        guard looksEnabled else { return [(TranscriberTheme.listBorder, TranscriberTheme.hairline)] }
        let invalid = isInvalid || marksInvalid
        guard display.isBoxed else { return [(invalid ? TranscriberTheme.destructiveText : TranscriberTheme.surfaceBorder, 1)] }
        return TranscriberFieldStyle.edges(chrome: .boxed, isFocused: false, isInvalid: invalid)
    }

    private var resolvedWidth: CGFloat {
        width ?? 150
    }

    private var focused: Bool { externalFocus?.wrappedValue ?? isFocused }

    @ViewBuilder
    private func applyingFocus<Content: View>(_ content: Content) -> some View {
        if let externalFocus {
            content.focused(externalFocus)
        } else {
            content.focused($isFocused)
        }
    }

    var body: some View {
        HStack(spacing: TranscriberTheme.spacing4) {
            calendarMark(.calendarBlank)
                .accessibilityHidden(true)
            applyingFocus(TextField("", text: $text))
                .textFieldStyle(.plain)
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberFieldStyle.ink(isPlaceholder: false, looksEnabled: looksEnabled))
                .onSubmit {
                    commitTyped()
                    onSubmit()
                }
                .accessibilityLabel(label ?? "Date")
                // AppKit dims a disabled field's own text a second time, so the field draws the
                // words itself then and they take the one disabled ink.
                .opacity(looksEnabled ? 1 : 0)
                .overlay(alignment: .leading) {
                    if !looksEnabled {
                        Text(text)
                            .font(TranscriberTheme.callout())
                            .foregroundStyle(TranscriberFieldStyle.ink(isPlaceholder: false, looksEnabled: false))
                            .transcriberCut(text)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                }
                .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { textRoom = $0 }
                // Each form is measured unseen, so the choice between them needs no font arithmetic.
                .background(alignment: .leading) {
                    ZStack(alignment: .leading) {
                        ForEach(display.forms, id: \.self) { form in
                            // As wide as the widest date this form has to hold.
                            ZStack(alignment: .leading) {
                                ForEach(Array(([selection] + alongside).enumerated()), id: \.offset) { _, date in
                                    Text(written(date, as: form))
                                        .font(TranscriberTheme.callout())
                                        .transcriberCut(written(date, as: form))
                                        .fixedSize()
                                }
                            }
                            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { formWidths[form] = $0 }
                        }
                    }
                    .hidden()
                    .accessibilityHidden(true)
                }
            calendarMark(.caretDown)
                .accessibilityLabel(calendarWords)
        }
        .padding(.horizontal, TranscriberTheme.spacing2)
        .frame(width: fillsWidth ? nil : rem(TranscriberStep.roomFor(resolvedWidth, gaps: 2)), height: rem(TranscriberMenuTriggerLayout.popUpHeight))
        .frame(maxWidth: fillsWidth ? .infinity : nil)
        .background {
            RoundedRectangle(cornerRadius: corner)
                .fill(looksEnabled && isHovering && !focused && !isOpen
                    ? TranscriberTheme.backgroundHover
                    : (display.isBoxed ? TranscriberFieldStyle.fill(looksEnabled: looksEnabled)
                       : TranscriberTheme.surfacePrimary))
        }
        .overlay {
            ForEach(Array(edges.enumerated()), id: \.offset) { _, edge in
                RoundedRectangle(cornerRadius: corner)
                    .strokeBorder(edge.color, lineWidth: edge.width)
                    .allowsHitTesting(false)
            }
        }
        .overlay(alignment: .top) {
            if !display.isBoxed {
                RoundedRectangle(cornerRadius: corner)
                    .fill(TranscriberTheme.textPrimary.opacity(TranscriberListMetrics.topHighlightOpacity))
                    .frame(height: 1)
                    .padding(.horizontal, TranscriberDateFieldMetrics.highlightInset)
                    .allowsHitTesting(false)
            }
        }
        // Outside the field, so the edge of a wrong date stays in sight under the ring.
        .transcriberFocusRing(RoundedRectangle(cornerRadius: corner), isFocused: focused, showsForPointer: true)
        .transcriberMenuAnchor(anchorModel)
        .onHover { isHovering = $0 }
        .onAppear { text = displayed(selection) }
        .onChange(of: selection) { _, date in
            if !focused { text = displayed(date) }
        }
        // A second date beside this one, or a narrower column, asks for a shorter form while the
        // field is on screen.
        .onChange(of: shownDisplay) { _, _ in
            if !focused { text = displayed(selection) }
        }
        .onChange(of: focused) { _, isFocused in
            if !isFocused && !isOpen { commitTypedIfFocused() }
        }
        .onChange(of: text) { _, _ in
            isInvalid = false
            guard let onTyping else { return }
            onTyping(text == displayed(selection) ? nil
                : TranscriberCalendarLogic.parse(text, calendar: calendar, locale: locale)
                    .map { .readable(TranscriberCalendarLogic.clamped($0, to: range, calendar: calendar)) } ?? .unreadable)
        }
        .onDisappear { onTyping?(nil) }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(label ?? "Date")
        .accessibilityValue(written(selection, as: display))
    }

    private var calendarWords: String { "Choose \(label ?? "date") from a calendar" }

    /// The calendar mark before the date and the caret after it both open the month, and the
    /// caret turns up while the month stands open.
    private func calendarMark(_ icon: TranscriberPhosphorName) -> some View {
        Button(action: openCalendar) {
            Group {
                if icon == .caretDown {
                    TranscriberTriggerCaret(size: TranscriberTheme.glyphSmall)
                        .environment(\.transcriberTriggerIsOpen, isOpen)
                } else {
                    TranscriberIcon(icon, size: TranscriberTheme.glyphSmall)
                }
            }
            .foregroundStyle(looksEnabled && (isOpen || focused)
                ? TranscriberTheme.textRow : TranscriberTheme.textTertiary)
            .frame(width: TranscriberDateFieldMetrics.calendarButton,
                   height: TranscriberDateFieldMetrics.calendarButton)
            .contentShape(Rectangle())
        }
        // The field is the plate, so a disabled glyph draws no second box inside it.
        .buttonStyle(.transcriber(.quiet, disabledPlate: false))
        // The field owns the one ring, so a gallery's forced focus stops at the glyph.
        .environment(\.transcriberForcedInteractionState, forcedInteraction == .focused ? nil : forcedInteraction)
        .transcriberHelp(calendarWords)
    }

    private func commitTyped() {
        guard let date = TranscriberCalendarLogic.parse(text, calendar: calendar, locale: locale) else {
            isInvalid = true
            return
        }
        let clamped = TranscriberCalendarLogic.clamped(date, to: range, calendar: calendar)
        selection = clamped
        text = displayed(clamped)
        isInvalid = false
        onTyping?(nil)
    }

    private func commitTypedIfFocused() {
        if let date = TranscriberCalendarLogic.parse(text, calendar: calendar, locale: locale) {
            let clamped = TranscriberCalendarLogic.clamped(date, to: range, calendar: calendar)
            if clamped != selection { selection = clamped }
            text = displayed(selection)
            isInvalid = false
            onTyping?(nil)
        } else {
            // An unreadable date stays and says so, as the time field beside it does: the text
            // keeps standing, the ring marks it, and the typing stays unread, so no trigger
            // writes or drops it silently.
            isInvalid = true
        }
    }

    private func openCalendar() {
        // The calendar opens on the day typed beside it, not on the one before it.
        commitTypedIfFocused()
        isOpen = true
        TranscriberDatePanelHost.shared.present(selection: selection, range: range, locale: locale,
                                           anchor: anchorModel.listAnchor(),
                                           parent: anchorModel.window, onClose: { isOpen = false }) { [self] date in
            selection = date
            text = displayed(date)
            isOpen = false
        }
    }
}

// MARK: - 7. GALLERY STATES
/// The boxed field focused and with a wrong date, for the date field's gallery.
struct TranscriberDateFieldStateGallery: View {
    let date: Date
    var locale: Locale = .autoupdatingCurrent

    var body: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            field("focused").environment(\.transcriberForcedInteractionState, .focused)
            field("invalid", marksInvalid: true)
        }
    }

    private func field(_ state: String, marksInvalid: Bool = false) -> some View {
        TranscriberDateField(itemID: "gallery-date-\(state)", label: "Start date", selection: .constant(date),
                             width: 220, display: .weekday, marksInvalid: marksInvalid, locale: locale, now: { date })
    }
}

// MARK: - 8. TRANSCRIBER DATE FIELD METRICS
/// Local lengths for the calendar panel, day grid and date field. The theme applies the window
/// zoom when it builds a font or reads a length, while the highlight inset stays one point so it
/// matches the hairline it offsets.
private enum TranscriberDateFieldMetrics {
    static let highlightInset: CGFloat = 1

    /// The least square a pointer target may have, inside the closed field's height.
    static var calendarButton: CGFloat { rem(24) }
    static var panelWidth: CGFloat { TranscriberMonthGridMetrics.plateWidth(showsWeekNumbers: false) }
    /// The least height the floating calendar is placed with.
    static var minimumPanelHeight: CGFloat { rem(340) }
}
