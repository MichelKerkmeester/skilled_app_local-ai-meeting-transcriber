// ───────────────────────────────────────────────────────────────
// MODULE: Meetings Week View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The week strip over the Meetings page: seven day columns with their blocks, the week
// controls and the month picker under the week label. Today is its number in a filled
// circle. The first busy day of a later week wears a neutral ring instead, so the two
// marks never read as one.
import SwiftUI
import TranscriberCore

extension PerformanceCounters.Name {
    /// The week strip body was described again.
    static let meetingsWeekTimelineBodyRuns = PerformanceCounters.Name(rawValue: "meetingsWeekTimelineBodyRuns")
    /// One day column of the week strip described its unchanged content again.
    static let meetingsWeekDayColumnBodyRuns = PerformanceCounters.Name(rawValue: "meetingsWeekDayColumnBodyRuns")
    /// One block of the week strip described its body again.
    static let meetingsWeekBlockBodyRuns = PerformanceCounters.Name(rawValue: "meetingsWeekBlockBodyRuns")
    /// The week strip header was described again.
    static let meetingsWeekHeaderRuns = PerformanceCounters.Name(rawValue: "meetingsWeekHeaderRuns")
}

// MARK: - 1. METRICS
enum MeetingsWeekMetrics {
    /// The height of the week header row, in unzoomed points.
    static let headerHeight: CGFloat = 44
    /// The height of one event block, in unzoomed points.
    static let blockHeight: CGFloat = TranscriberControlSize.regular.height - 4
    /// The height of one event card while a single day stands, in unzoomed points.
    static let cardBlockHeight: CGFloat = 44
    /// The width one day only lets its blocks take, in unzoomed points.
    static let singleDayCardWidth: CGFloat = 360
    /// The height of the day name row, in unzoomed points.
    static let dayNameHeight: CGFloat = 24
    /// The least height of the day columns, so an empty week keeps the strip's shape.
    static let daysMinHeight: CGFloat = 116
    /// The disc of a day number in the strip header, in unzoomed points.
    static let dayDisc: CGFloat = 20
}

// MARK: - 2. RENDER PRESET
/// The settled week strip and picker state of a fixture render. Nil leaves the page's
/// own choice in charge, as the app runs.
struct MeetingsWeekRenderState: Equatable {
    var weekStart: Date?
    var pickerOpen = false
    /// The block under the pointer in a picture, drawn with its hover plate.
    var hoveredCard: TodayCardID? = nil
    /// The empty-days choice of a picture. Nil keeps the page choice.
    var hideEmptyDays: Bool? = nil
    /// The past-days choice of a picture. Nil keeps the page choice.
    var hidePastDays: Bool? = nil
}

private struct MeetingsWeekRenderKey: EnvironmentKey {
    static let defaultValue: MeetingsWeekRenderState? = nil
}

extension EnvironmentValues {
    var meetingsWeekRender: MeetingsWeekRenderState? {
        get { self[MeetingsWeekRenderKey.self] }
        set { self[MeetingsWeekRenderKey.self] = newValue }
    }
}

/// The values the week strip draws from. The strip holds closures, so this key lets a page
/// that describes it again skip its body while all the values stay the same.
struct MeetingsWeekTimelineKey: Equatable {
    let week: MeetingsWeekPrepared
    let now: Date
    let today: Date
    let firstBusyDay: Date?
    let pageWidth: CGFloat
    let folderColours: [TodayCardID: CalendarFolderColour]
    let folderNames: [TodayCardID: String]
    let chosenCardID: TodayCardID?
    let hasComing: Bool
    let isFolded: Bool
    let hidesEmptyDays: Bool
    let hidesPastDays: Bool
    let liveWeekCard: TodayCard?
    let calendarAccessNotice: CalendarAccessNotice?
}

/// The week strip compared on the values it draws, so a search letter that leaves the week
/// alone does not describe the strip again.
struct EquatableMeetingsWeekTimeline<NextLine: View>: View, Equatable {
    let content: MeetingsWeekTimeline<NextLine>
    let key: MeetingsWeekTimelineKey

    static func == (left: Self, right: Self) -> Bool {
        left.key == right.key
    }

    var body: some View { content }
}

// MARK: - 3. STRIP
/// The week timeline. The host owns the events, the week choice and every action; the
/// strip draws the days and reports picks, joins and calendar opens.
struct MeetingsWeekTimeline<NextLine: View>: View {
    let week: MeetingsWeekPrepared
    let now: Date
    let today: Date
    /// The first busy day of this week when it is not this week, ringed in a neutral circle.
    let firstBusyDay: Date?
    /// The page width in unzoomed points, so the range form, the day names and the block
    /// fitting all decide by the same room.
    let pageWidth: CGFloat
    /// The folder colour of each block, by card.
    let folderColours: [TodayCardID: CalendarFolderColour]
    /// The folder name of each block in words, for its tooltip and spoken label.
    let folderNames: [TodayCardID: String]
    /// The block that wears the chosen plate, if any.
    let chosenCardID: TodayCardID?
    /// False while no meeting or event still comes.
    let hasComing: Bool
    let isFolded: Bool
    /// Whether days without meetings are hidden. A picture may override it.
    let hidesEmptyDays: Bool
    /// Whether the days before today are hidden. A picture may override it.
    let hidesPastDays: Bool
    let onPreviousWeek: () -> Void
    let onNextWeek: () -> Void
    let onToday: () -> Void
    let onPickWeek: (Date) -> Void
    let onOpenCalendarDay: (Date) -> Void
    let onOpenCalendar: () -> Void
    let onToggleFold: () -> Void
    let onToggleHideEmptyDays: () -> Void
    let onToggleHidePastDays: () -> Void
    let onSelectCard: (TodayCard) -> Void
    let onActivateCard: (TodayCard) -> Void
    let onJoinCard: (TodayCard) -> Void
    let joinsCard: (TodayCard) -> Bool
    let menuItemID: (TodayCard) -> String
    let menuSections: (TodayCard) -> [TranscriberActionSection]
    @ViewBuilder let nextLine: () -> NextLine
    @Environment(\.meetingsWeekRender) private var renderState
    @State private var pickerOpen = false
    @State private var pickerAreas = MeetingsWeekPickerAreas()
    @State private var pickerMonth: Date = Date()

    private var weekStart: Date { week.weekStart }

    private var effectiveHidesEmptyDays: Bool {
        renderState?.hideEmptyDays ?? hidesEmptyDays
    }

    private var effectiveHidesPastDays: Bool {
        renderState?.hidePastDays ?? hidesPastDays
    }

    /// The days under the past choice alone, for the count its button speaks.
    private var daysAfterPastChoice: [MeetingsWeekPreparedDay] {
        MeetingsWeekLogic.shownDays(week.days, today: today,
                                    hidesEmpty: false, hidesPast: effectiveHidesPastDays)
    }

    private var shownDays: [MeetingsWeekPreparedDay] {
        MeetingsWeekLogic.shownDays(week.days, today: today,
                                    hidesEmpty: effectiveHidesEmptyDays, hidesPast: effectiveHidesPastDays)
    }

    /// The days the past choice hides, for the value its button speaks.
    private var pastHiddenDayCount: Int {
        max(0, week.days.count - daysAfterPastChoice.count)
    }

    /// The days the empty choice hides beside the past choice, for the value its button speaks.
    private var emptyHiddenDayCount: Int {
        max(0, daysAfterPastChoice.count - shownDays.count)
    }

    private var singleDay: Bool { shownDays.count == 1 }

    private var blockHeight: CGFloat {
        singleDay ? MeetingsWeekMetrics.cardBlockHeight : MeetingsWeekMetrics.blockHeight
    }

    var body: some View {
        let _ = PerformanceCounters.count(.meetingsWeekTimelineBodyRuns)
        return VStack(alignment: .leading, spacing: 0) {
            header
            nextLine()
            if !isFolded {
                dayColumns
            }
        }
        .background(TranscriberTheme.backgroundBase)
        .overlay(alignment: .bottom) {
            TranscriberDivider(tone: .list)
        }
        .overlay(alignment: .topLeading) {
            if pickerOpen {
                monthPicker
                    .modifier(TranscriberCalendarSurface())
                    .padding(.leading, TranscriberTheme.spacing20)
                    .padding(.top, rem(MeetingsWeekMetrics.headerHeight) + TranscriberTheme.spacing8)
            }
        }
        // Escape closes the picker before any key of the page under it is read.
        .transcriberKeyMonitor(isActive: pickerOpen, editorShortcuts: [.escape],
                               ownsKeys: pickerOpen) { command, _ in
            guard command == .escape else { return false }
            pickerOpen = false
            return true
        }
        .onAppear {
            if let renderState {
                pickerOpen = renderState.pickerOpen
                pickerMonth = renderState.weekStart ?? weekStart
            } else {
                pickerMonth = weekStart
            }
        }
    }

    /// The head of the week. In a narrow page Calendar and Timeline lose their word
    /// first, and only then the dates take their short form.
    private var header: some View {
        let _ = PerformanceCounters.count(.meetingsWeekHeaderRuns)
        return ViewThatFits(in: .horizontal) {
            headerLine(shortRange: false, words: true)
            headerLine(shortRange: false, words: false)
            headerLine(shortRange: true, words: false)
        }
    }

    private func headerLine(shortRange: Bool, words: Bool) -> some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            Button {
                pickerMonth = weekStart
                pickerOpen.toggle()
            } label: {
                HStack(spacing: TranscriberTheme.spacing4) {
                    Text(week.weekTitle)
                        .font(TranscriberTheme.paneTitle())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .transcriberCut(week.weekTitle)
                        .fixedSize()
                    Text(shortRange ? week.shortRangeTitle : week.rangeTitle)
                        .font(TranscriberTheme.callout())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .transcriberCut(shortRange ? week.shortRangeTitle : week.rangeTitle)
                        .fixedSize()
                    TranscriberTriggerCaret(size: TranscriberTheme.glyphSmall, isOpen: pickerOpen)
                        .foregroundStyle(TranscriberTheme.textRow)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.transcriber(.quiet))
            .background(MeetingsWeekPickerArea(areas: pickerAreas))
            .transcriberHelp("Choose a week")
            .accessibilityLabel("\(week.weekTitle), \(week.rangeTitle). Choose a week")
            Spacer(minLength: TranscriberTheme.spacing8)
            if !isFolded {
                Button(action: onPreviousWeek) {
                    TranscriberIcon(.caretLeft, size: TranscriberTheme.glyphMedium)
                }
                .transcriberIconButton(help: MeetingsCopy.Week.previousWeek, size: .compact, tone: .quiet)
                .accessibilityLabel(MeetingsCopy.Week.previousWeek)
                Button(action: onToday) {
                    Text(MeetingsCopy.Shared.today)
                        .font(TranscriberTheme.captionMedium())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .fixedSize(horizontal: true, vertical: false)
                        .padding(.horizontal, TranscriberTheme.spacing8)
                }
                .buttonStyle(.transcriber(.secondary, size: .compact))
                .accessibilityLabel(MeetingsCopy.Shared.today)
                Button(action: onNextWeek) {
                    TranscriberIcon(.caretRight, size: TranscriberTheme.glyphMedium)
                }
                .transcriberIconButton(help: MeetingsCopy.Week.nextWeek, size: .compact, tone: .quiet)
                .accessibilityLabel(MeetingsCopy.Week.nextWeek)
                Button(action: onToggleHideEmptyDays) {
                    TranscriberIcon(.calendarMinus, size: TranscriberTheme.glyphMedium)
                }
                .transcriberIconButton(help: effectiveHidesEmptyDays ? MeetingsCopy.Week.showAllDays : MeetingsCopy.Week.hideEmptyDays, size: .compact, tone: effectiveHidesEmptyDays ? .secondary : .quiet)
                .accessibilityLabel(effectiveHidesEmptyDays ? MeetingsCopy.Week.showAllDays : MeetingsCopy.Week.hideEmptyDays)
                .accessibilityValue(emptyHiddenDayCount > 0
                    ? MeetingsCopy.Week.hiddenDays(emptyHiddenDayCount) : "")
                .accessibilityAddTraits(effectiveHidesEmptyDays ? [.isSelected] : [])
                .accessibilityIdentifier("meetings.week.hideEmptyDays")
                Button(action: onToggleHidePastDays) {
                    TranscriberIcon(.clockCounterClockwise, size: TranscriberTheme.glyphMedium)
                }
                .transcriberIconButton(help: effectiveHidesPastDays ? MeetingsCopy.Week.showPastDays : MeetingsCopy.Week.hidePastDays, size: .compact, tone: effectiveHidesPastDays ? .secondary : .quiet)
                .accessibilityLabel(effectiveHidesPastDays ? MeetingsCopy.Week.showPastDays : MeetingsCopy.Week.hidePastDays)
                .accessibilityValue(pastHiddenDayCount > 0
                    ? MeetingsCopy.Week.hiddenPastDays(pastHiddenDayCount) : "")
                .accessibilityAddTraits(effectiveHidesPastDays ? [.isSelected] : [])
                .accessibilityIdentifier("meetings.week.hidePastDays")
            }
            Button(action: onOpenCalendar) {
                // In the narrow page the icon stands alone, never a cut word.
                if words {
                    TranscriberButtonLabel(MeetingsCopy.Shared.calendar, leading: .calendarBlank).fixedSize()
                } else {
                    TranscriberIcon(.calendarBlank, size: TranscriberTheme.glyphMedium)
                        .padding(.horizontal, rem(TranscriberControlSize.compact.sidePadding))
                }
            }
            .buttonStyle(.transcriber(.quiet, size: .compact))
            .transcriberHelp(words ? "" : MeetingsCopy.Shared.calendar)
            .accessibilityLabel(MeetingsCopy.Shared.calendar)
            Button(action: onToggleFold) {
                // The eye stays in both forms, so the hidden state stands beside the mark.
                if words {
                    TranscriberButtonLabel("Timeline", leading: .clock,
                                           trailing: isFolded ? .eyeSlash : .eye).fixedSize()
                } else {
                    HStack(spacing: TranscriberTheme.spacing4) {
                        TranscriberIcon(.clock, size: TranscriberTheme.glyphMedium)
                        TranscriberIcon(isFolded ? .eyeSlash : .eye,
                                        size: TranscriberTheme.glyphMedium)
                    }
                    .padding(.horizontal, rem(TranscriberControlSize.compact.sidePadding))
                    .fixedSize()
                }
            }
            .transcriberHelp(isFolded ? "Show timeline" : "Hide timeline")
            .buttonStyle(.transcriber(.quiet, size: .compact, hangs: .trailing))
            .accessibilityLabel(isFolded
                ? "Timeline, hidden. Show timeline" : "Timeline, visible. Hide timeline")
            .accessibilityIdentifier("meetings.week.fold")
        }
        .padding(.horizontal, TranscriberTheme.spacing20)
        .frame(height: rem(MeetingsWeekMetrics.headerHeight))
    }

    /// The height of the day strip in points as drawn: the tallest day column, at least
    /// the least height an empty week keeps. Every column takes this height, so every
    /// day divider runs to the foot of the strip.
    private var stripHeight: CGFloat {
        let tallest = shownDays.map { day -> CGFloat in
            var height = rem(MeetingsWeekMetrics.dayNameHeight) + TranscriberTheme.spacing4
            for index in day.shown.indices {
                if index > 0 { height += TranscriberTheme.spacing4 }
                height += rem(blockHeight)
            }
            if day.overflow > 0 {
                if !day.shown.isEmpty { height += TranscriberTheme.spacing4 }
                height += rem(MeetingsWeekMetrics.blockHeight) * 0.75
            }
            return height
        }.max() ?? 0
        return max(rem(MeetingsWeekMetrics.daysMinHeight), tallest)
    }

    private var dayColumns: some View {
        let columnWidth = MeetingsWeekLogic.columnWidth(
            pageWidth: pageWidth, shownCount: shownDays.count)
        let actions = MeetingsWeekDayActions(
            onSelectCard: onSelectCard, onActivateCard: onActivateCard, onJoinCard: onJoinCard,
            onOpenCalendarDay: onOpenCalendarDay, menuItemID: menuItemID, menuSections: menuSections)
        return HStack(alignment: .top, spacing: 0) {
            ForEach(Array(shownDays.enumerated()), id: \.element.id) { index, day in
                MeetingsWeekDayContent(
                    presentation: presentation(of: day, index: index, columnWidth: columnWidth))
                    .equatable()
            }
        }
        .environment(\.meetingsWeekDayColumnWidth, columnWidth)
        .environment(\.meetingsWeekDayActions, actions)
        .padding(.horizontal, TranscriberTheme.spacing12)
        .frame(height: stripHeight, alignment: .top)
    }

    /// The actual display choices one day column draws at this width.
    private func presentation(of day: MeetingsWeekPreparedDay, index: Int,
                             columnWidth: CGFloat) -> WeekPresentation {
        let blocks = day.shown.map { card in
            WeekBlockPresentation(
                card: card, folderColour: folderColours[card.id] ?? .rest,
                folderName: folderNames[card.id], isSelected: chosenCardID == card.id,
                isHovered: renderState?.hoveredCard == card.id, showsJoin: joinsCard(card))
        }
        // The name stands whole beside the number or not at all, so a narrow column shows
        // the number alone instead of a name broken across lines.
        let showsName = day.weekdayWidth + 20 + TranscriberTheme.spacing4 <= columnWidth
        return WeekPresentation(
            day: day, now: now,
            isToday: Calendar.current.isDate(day.date, inSameDayAs: today),
            ringed: firstBusyDay.map { Calendar.current.isDate($0, inSameDayAs: day.date) } ?? false,
            showsLeadingLine: index > 0, showsWeekdayName: showsName,
            singleDayCard: singleDay, zoom: TranscriberTheme.zoom.factor, blocks: blocks)
    }

    /// The month under the week label. Weeks start on Monday as the week under it does, and a
    /// press on any day chooses its week.
    private var monthPicker: some View {
        var calendar = Calendar.current
        calendar.firstWeekday = 2
        let chosen = Set(MeetingsWeekLogic.days(of: weekStart, calendar: calendar))
        let cells = MeetingsWeekLogic.monthDays(containing: pickerMonth, calendar: calendar).map { day in
            TranscriberCalendarCell(
                day: calendar.component(.day, from: day), date: day, isEnabled: true, isSelected: false,
                isToday: calendar.isDate(day, inSameDayAs: today),
                isOutsideMonth: !calendar.isDate(day, equalTo: pickerMonth, toGranularity: .month))
        }
        return VStack(spacing: TranscriberMonthGridMetrics.blockGap) {
            TranscriberMonthHeader(title: TranscriberCalendarLogic.monthTitle(pickerMonth, calendar: calendar,
                                                                             locale: calendar.locale ?? .current)) {
                pickerMonth = TranscriberCalendarLogic.addingMonths($0, to: pickerMonth, calendar: calendar)
            }
            TranscriberMonthGrid(cells: cells, calendar: calendar, day: { pickerDay($0, chosen: chosen) }) { day in
                pickerOpen = false
                onPickWeek(day)
            }
        }
        .padding(TranscriberMonthGridMetrics.inset)
        .frame(width: TranscriberMonthGridMetrics.plateWidth(showsWeekNumbers: false))
        .background(MeetingsWeekPickerArea(areas: pickerAreas,
                                           onOutsideClick: { pickerOpen = false }))
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Choose a week")
    }

    private func pickerDay(_ cell: TranscriberCalendarCell, chosen: Set<Date>) -> TranscriberMonthDay {
        guard let day = cell.date else { return TranscriberMonthDay() }
        // The first coming day of the week shown takes the mark of a coming meeting.
        let isComing = firstBusyDay.map { Calendar.current.isDate($0, inSameDayAs: day) } ?? false
        return TranscriberMonthDay(
            isBanded: chosen.contains(day), isToday: cell.isToday, isQuiet: cell.isOutsideMonth,
            hasUpcoming: isComing,
            label: day.formatted(.dateTime.weekday(.wide).day().month().year()),
            value: isComing ? "Upcoming meeting" : "", isSelectedForVoiceOver: cell.isToday)
    }
}

// MARK: - 4. PICKER CLICKS
/// The places a click does not close the week picker from: its plate and the title that opens it.
@MainActor
final class MeetingsWeekPickerAreas {
    private let views = NSHashTable<NSView>.weakObjects()

    func add(_ view: NSView) { views.add(view) }

    func contains(_ event: NSEvent) -> Bool {
        views.allObjects.contains { view in
            view.window === event.window
                && view.bounds.contains(view.convert(event.locationInWindow, from: nil))
        }
    }
}

/// Marks one of those places. The plate's mark also watches for a press anywhere else in the
/// window, and lets that press go on to what it landed on, as a press beside a menu does.
private struct MeetingsWeekPickerArea: NSViewRepresentable {
    let areas: MeetingsWeekPickerAreas
    var onOutsideClick: (() -> Void)? = nil

    final class AreaView: NSView {
        var areas: MeetingsWeekPickerAreas?
        var onOutsideClick: (() -> Void)?
        private var monitor: Any?

        override func hitTest(_ point: NSPoint) -> NSView? { nil }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            removeMonitor()
            guard window != nil, onOutsideClick != nil else { return }
            let presses: NSEvent.EventTypeMask = [.leftMouseDown, .rightMouseDown]
            monitor = NSEvent.addLocalMonitorForEvents(matching: presses) { [weak self] event in
                MainActor.assumeIsolated {
                    if let self, event.window === self.window, self.areas?.contains(event) == false {
                        self.onOutsideClick?()
                    }
                }
                return event
            }
        }

        func removeMonitor() {
            if let monitor { NSEvent.removeMonitor(monitor) }
            monitor = nil
        }
    }

    func makeNSView(context: Context) -> AreaView {
        let view = AreaView()
        view.areas = areas
        view.onOutsideClick = onOutsideClick
        areas.add(view)
        return view
    }

    func updateNSView(_ view: AreaView, context: Context) { view.onOutsideClick = onOutsideClick }

    static func dismantleNSView(_ view: AreaView, coordinator: ()) { view.removeMonitor() }
}

// MARK: - 5. DAY PRESENTATION
/// The display choices of one day column. Its equality carries the label, the card form, the
/// content, the current day, the colour, hover, selection and join state, and no width.
struct WeekBlockPresentation: Identifiable, Equatable {
    let card: TodayCard
    let folderColour: CalendarFolderColour
    let folderName: String?
    let isSelected: Bool
    let isHovered: Bool
    let showsJoin: Bool

    var id: TodayCardID { card.id }
}

struct WeekPresentation: Equatable {
    let day: MeetingsWeekPreparedDay
    let now: Date
    let isToday: Bool
    let ringed: Bool
    let showsLeadingLine: Bool
    let showsWeekdayName: Bool
    let singleDayCard: Bool
    let zoom: CGFloat
    let blocks: [WeekBlockPresentation]
}

/// The actions a day column's cards and overflow row call. They live in the environment, so an
/// action closure reaches the live card without entering the day content's equality.
struct MeetingsWeekDayActions {
    let onSelectCard: (TodayCard) -> Void
    let onActivateCard: (TodayCard) -> Void
    let onJoinCard: (TodayCard) -> Void
    let onOpenCalendarDay: (Date) -> Void
    let menuItemID: (TodayCard) -> String
    let menuSections: (TodayCard) -> [TranscriberActionSection]
}

private struct MeetingsWeekDayColumnWidthKey: EnvironmentKey {
    static let defaultValue: CGFloat? = nil
}

private struct MeetingsWeekDayActionsKey: EnvironmentKey {
    static let defaultValue: MeetingsWeekDayActions? = nil
}

extension EnvironmentValues {
    /// The unzoomed width one day column holds for its blocks.
    var meetingsWeekDayColumnWidth: CGFloat? {
        get { self[MeetingsWeekDayColumnWidthKey.self] }
        set { self[MeetingsWeekDayColumnWidthKey.self] = newValue }
    }

    fileprivate var meetingsWeekDayActions: MeetingsWeekDayActions? {
        get { self[MeetingsWeekDayActionsKey.self] }
        set { self[MeetingsWeekDayActionsKey.self] = newValue }
    }
}

// MARK: - 6. DAY CONTENT
/// One day column's content, compared on its presentation alone. A width step that keeps the
/// presentation leaves this body standing while the cards and overflow row refit at the leaf.
private struct MeetingsWeekDayContent: View, Equatable {
    let presentation: WeekPresentation
    @State private var hovering = false

    static func == (left: Self, right: Self) -> Bool {
        left.presentation == right.presentation
    }

    var body: some View {
        let _ = PerformanceCounters.count(.meetingsWeekDayColumnBodyRuns)
        let day = presentation.day
        return VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
            dayHeader(day)
            ForEach(presentation.blocks) { block in
                MeetingsWeekBlock(
                    presentation: block, now: presentation.now,
                    singleDayCard: presentation.singleDayCard)
            }
            if day.overflow > 0 {
                MeetingsWeekDayOverflow(
                    day: day.date, overflow: day.overflow,
                    accessibilityLabel: day.accessibilityLabel)
            }
        }
        .padding(.horizontal, TranscriberTheme.spacing4)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(hovering ? TranscriberTheme.backgroundHover.opacity(TranscriberTheme.opacityMedium) : Color.clear)
        .overlay(alignment: .leading) {
            if presentation.showsLeadingLine {
                TranscriberDivider(orientation: .vertical, tone: .list)
            }
        }
        .onHover { hovering = $0 }
    }

    private func dayHeader(_ day: MeetingsWeekPreparedDay) -> some View {
        let showsName = presentation.showsWeekdayName
        return HStack(spacing: TranscriberTheme.spacing4) {
            if showsName {
                Text(day.weekdayShort)
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textRow)
                    .transcriberCut(day.weekdayShort)
                    .fixedSize()
            }
            Text("\(day.number)")
                .font(TranscriberTheme.calloutMedium())
                .foregroundStyle(presentation.isToday ? TranscriberTheme.backgroundBase : TranscriberTheme.textPrimary)
                .frame(width: rem(MeetingsWeekMetrics.dayDisc), height: rem(MeetingsWeekMetrics.dayDisc))
                .background {
                    if presentation.isToday {
                        Circle().fill(TranscriberTheme.textPrimary)
                    } else if presentation.ringed {
                        Circle().stroke(TranscriberTheme.textLabel, lineWidth: TranscriberTheme.hairline)
                    }
                }
        }
        .frame(maxWidth: .infinity, minHeight: rem(MeetingsWeekMetrics.dayNameHeight),
               alignment: presentation.singleDayCard ? .leading : .center)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(day.accessibilityLabel)
    }
}

private struct MeetingsWeekDayOverflow: View {
    let day: Date
    let overflow: Int
    let accessibilityLabel: String
    @Environment(\.meetingsWeekDayActions) private var actions

    var body: some View {
        Button { actions?.onOpenCalendarDay(day) } label: {
            Text(MeetingsCopy.Shared.plusCount(overflow))
                .font(TranscriberTheme.metadata())
                .fontWeight(.semibold)
                .foregroundStyle(TranscriberTheme.textPrimary)
                .padding(.horizontal, TranscriberTheme.spacing6)
                .frame(height: rem(MeetingsWeekMetrics.blockHeight) * 0.75)
        }
        .buttonStyle(.transcriber(.quiet))
        .transcriberHelp("Open this day in Calendar")
        .accessibilityLabel("\(overflow) more on \(accessibilityLabel) in Calendar")
        .accessibilityIdentifier("meetings.week.more")
    }
}

// MARK: - 7. BLOCK
/// One week block: the shared meeting line in its row form, coloured by the folder of the
/// meeting. The colour never stands alone, so the folder name rides in the tooltip and in
/// the spoken label beside the title and the time.
struct MeetingsWeekBlock: View {
    let presentation: WeekBlockPresentation
    let now: Date
    let singleDayCard: Bool
    @Environment(\.meetingsWeekDayColumnWidth) private var columnWidth: CGFloat?
    @Environment(\.meetingsWeekDayActions) private var actions

    private var card: TodayCard { presentation.card }
    private var width: CGFloat { max(columnWidth ?? 0, 0) }

    private var kind: CalendarBlockData.Kind {
        switch card.kind {
        case .live: return .live
        case .upcoming: return .upcoming
        case .recorded: return .recorded
        }
    }

    /// The stored meeting's status, nil for a coming event, which was never recorded.
    private var status: MeetingStatus? {
        if case .recorded(let value) = card.kind { return value }
        return nil
    }

    /// True when the block reads grey: over, and the app holds a recording or a transcript
    /// for it. A block that runs now, records or processes now, is still to come, or is over
    /// but was never recorded keeps its colour.
    private var isQuiet: Bool {
        CalendarBlockQuietLogic.isQuiet(
            isLive: card.kind == .live, status: status,
            holdsRecordingOrTranscript: card.holdsRecordingOrTranscript, end: card.end, now: now)
    }

    private var palette: CalendarBlockPalette {
        // A block that has ended reads as past in the past colours, also a coming event
        // with no stored recording, so a past meeting never looks like a coming one.
        let past = MeetingsWeekLogic.isPast(card, now: now)
        let started = !past && kind == .upcoming && card.start <= now && card.end > now
        var palette = CalendarBlockPalette.resolve(kind: past ? .recorded : kind, started: started,
                                                   folderColour: presentation.folderColour,
                                                   chosen: presentation.isSelected, hovered: false)
        if isQuiet {
            // The quieter look of an ended, recorded meeting: gray words, while the bar
            // keeps the folder colour at the past strength, because the colour says which
            // folder it is. A block never recorded keeps its white words.
            palette.titleInk = TranscriberTheme.textTertiary
            palette.timeInk = TranscriberTheme.textTertiary
        }
        return palette
    }

    private var spoken: String {
        var parts = [card.title, CalendarPageModel.clockLabel(card.start)]
        if let folderName = presentation.folderName, !folderName.isEmpty { parts.append(folderName) }
        return parts.joined(separator: ", ")
    }

    private var displayKind: CalendarBlockData.Kind {
        MeetingsWeekLogic.isPast(card, now: now) ? .recorded : kind
    }

    private var cardTone: TranscriberEventCardTone {
        switch displayKind {
        case .live: return .live
        case .upcoming: return .upcoming
        case .recorded: return .recorded
        }
    }

    private var cardMeta: [TranscriberEventCardMetaPart] {
        var meta = [TranscriberEventCardMetaPart(
            text: CalendarPageModel.clockLabel(card.start),
            tone: displayKind == .recorded ? .tertiary : .upcoming)]
        if let folderName = presentation.folderName, !folderName.isEmpty {
            meta.append(TranscriberEventCardMetaPart(text: folderName, tone: .tertiary))
        }
        return meta
    }

    var body: some View {
        let _ = PerformanceCounters.count(.meetingsWeekBlockBodyRuns)
        let cardWidth = singleDayCard ? min(width, MeetingsWeekMetrics.singleDayCardWidth) : width
        let joinAction: TranscriberEventCardAction? = presentation.showsJoin
            ? TranscriberEventCardAction(label: "Join", run: { actions?.onJoinCard(card) }) : nil
        let help = presentation.folderName.map { "\(card.title), \($0)" } ?? card.title
        return Group {
            if singleDayCard {
                // One day only: the card form at a capped width, with its folder
                // line, so a block never stretches into a long bar.
                TranscriberEventCard(
                    title: card.title, meta: cardMeta, tone: cardTone,
                    isSelected: presentation.isSelected,
                    action: joinAction,
                    form: .card, lineColor: palette.line, titleInk: palette.titleInk,
                    helpText: help,
                    forceHover: presentation.isHovered,
                    accessibilityLabel: spoken,
                    onSelect: { actions?.onSelectCard(card) },
                    onActivate: { actions?.onActivateCard(card) })
                    .frame(width: rem(cardWidth), height: rem(MeetingsWeekMetrics.cardBlockHeight))
            } else {
                TranscriberEventCard(
                    title: card.title,
                    isSelected: presentation.isSelected,
                    action: joinAction,
                    form: .row,
                    lineColor: palette.line,
                    startText: CalendarPageModel.clockLabel(card.start),
                    availableWidth: width,
                    titleInk: palette.titleInk,
                    timeInk: palette.timeInk,
                    helpText: help,
                    forceHover: presentation.isHovered,
                    accessibilityLabel: spoken,
                    onSelect: { actions?.onSelectCard(card) },
                    onActivate: { actions?.onActivateCard(card) })
                    .frame(height: rem(MeetingsWeekMetrics.blockHeight))
            }
        }
        .transcriberItemContextMenu(
            itemID: actions?.menuItemID(card) ?? "", title: card.title,
            lazySections: { actions?.menuSections(card) ?? [] },
            cornerRadius: TranscriberTheme.cornerMedium,
            onSelect: { actions?.onSelectCard(card) }, onClose: {})
    }
}
