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
    /// The size of a month picker day cell, in unzoomed points.
    static let pickerCell: CGFloat = 36
    static let pickerCellHeight: CGFloat = 32
    /// The width of the month picker plate, in unzoomed points.
    static let pickerWidth: CGFloat = 280
    /// The disc of a picker day number, in unzoomed points.
    static let pickerDisc: CGFloat = 24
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

// MARK: - 3. STRIP
/// The week timeline. The host owns the events, the week choice and every action; the
/// strip draws the days and reports picks, joins and calendar opens.
struct MeetingsWeekTimeline<NextLine: View>: View {
    let days: [MeetingsWeekDay]
    let weekStart: Date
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
    let onPreviousWeek: () -> Void
    let onNextWeek: () -> Void
    let onToday: () -> Void
    let onPickWeek: (Date) -> Void
    let onOpenCalendarDay: (Date) -> Void
    let onOpenCalendar: () -> Void
    let onToggleFold: () -> Void
    let onToggleHideEmptyDays: () -> Void
    let onSelectCard: (TodayCard) -> Void
    let onActivateCard: (TodayCard) -> Void
    let onJoinCard: (TodayCard) -> Void
    let joinsCard: (TodayCard) -> Bool
    let menuItemID: (TodayCard) -> String
    let menuSections: (TodayCard) -> [TranscriberActionSection]
    @ViewBuilder let nextLine: () -> NextLine
    @Environment(\.meetingsWeekRender) private var renderState
    @State private var pickerOpen = false
    @State private var pickerMonth: Date = Date()

    private var effectiveHidesEmptyDays: Bool {
        renderState?.hideEmptyDays ?? hidesEmptyDays
    }

    private var shownDays: [MeetingsWeekDay] {
        MeetingsWeekLogic.visibleDays(days, hidesEmpty: effectiveHidesEmptyDays)
    }

    private var hiddenDayCount: Int {
        MeetingsWeekLogic.hiddenDayCount(days, hidesEmpty: effectiveHidesEmptyDays)
    }

    private var singleDay: Bool { shownDays.count == 1 }

    private var blockHeight: CGFloat {
        singleDay ? MeetingsWeekMetrics.cardBlockHeight : MeetingsWeekMetrics.blockHeight
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            nextLine()
            if !isFolded {
                dayColumns
            }
        }
        .background(TranscriberTheme.backgroundBase)
        .overlay(alignment: .bottom) {
            Rectangle().fill(TranscriberTheme.listHairline).frame(height: 1)
        }
        .overlay(alignment: .topLeading) {
            if pickerOpen {
                monthPicker
                    .background(TranscriberTheme.backgroundRaised,
                                in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
                    .overlay {
                        RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                            .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline)
                    }
                    .transcriberElevation(.floating)
                    .padding(.leading, TranscriberTheme.spacing20)
                    .padding(.top, rem(MeetingsWeekMetrics.headerHeight) + TranscriberTheme.spacing8)
                    .zIndex(TranscriberLayer.cover.zIndex)
            }
        }
        // The whole strip stands over the rows under it, so the picker plate covers the
        // search row and the list instead of ending at the strip edge.
        .zIndex(TranscriberLayer.cover.zIndex)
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
        ViewThatFits(in: .horizontal) {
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
                    Text(MeetingsWeekLogic.weekTitle(of: weekStart))
                        .font(TranscriberTheme.headline())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .lineLimit(1)
                        .fixedSize()
                    Text(MeetingsWeekLogic.rangeTitle(of: weekStart, short: shortRange))
                        .font(TranscriberTheme.callout())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                        .lineLimit(1)
                        .fixedSize()
                    TranscriberIcon(.caretDown, size: TranscriberTheme.glyphSmall)
                        .foregroundStyle(TranscriberTheme.textTertiary)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.transcriber(.quiet, shape: .rounded(TranscriberTheme.cornerSmall)))
            .help("Choose a week")
            .accessibilityLabel("\(MeetingsWeekLogic.weekTitle(of: weekStart)), \(MeetingsWeekLogic.rangeTitle(of: weekStart)). Choose a week")
            Spacer(minLength: TranscriberTheme.spacing8)
            if !isFolded {
                Button(action: onPreviousWeek) {
                    TranscriberIcon(.caretLeft, size: TranscriberTheme.glyphMedium)
                }
                .buttonStyle(.transcriberIcon(size: .compact, tone: .quiet))
                .help(MeetingsCopy.Week.previousWeek)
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
                .buttonStyle(.transcriberIcon(size: .compact, tone: .quiet))
                .help(MeetingsCopy.Week.nextWeek)
                .accessibilityLabel(MeetingsCopy.Week.nextWeek)
                Button(action: onToggleHideEmptyDays) {
                    TranscriberIcon(.calendarMinus, size: TranscriberTheme.glyphMedium)
                }
                .buttonStyle(.transcriberIcon(
                    size: .compact, tone: effectiveHidesEmptyDays ? .secondary : .quiet))
                .help(effectiveHidesEmptyDays ? MeetingsCopy.Week.showAllDays : MeetingsCopy.Week.hideEmptyDays)
                .accessibilityLabel(effectiveHidesEmptyDays ? MeetingsCopy.Week.showAllDays : MeetingsCopy.Week.hideEmptyDays)
                .accessibilityValue(hiddenDayCount > 0
                    ? MeetingsCopy.Week.hiddenDays(hiddenDayCount) : "")
                .accessibilityAddTraits(effectiveHidesEmptyDays ? [.isSelected] : [])
                .accessibilityIdentifier("meetings.week.hideEmptyDays")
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
            .help(MeetingsCopy.Shared.calendar)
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
            .help(isFolded ? "Show timeline" : "Hide timeline")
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
        return HStack(alignment: .top, spacing: 0) {
            ForEach(Array(shownDays.enumerated()), id: \.element.id) { index, day in
                MeetingsWeekDayColumn(
                    day: day, now: now, today: today, showsLeadingLine: index > 0,
                    ringed: firstBusyDay.map { Calendar.current.isDate($0, inSameDayAs: day.day) } ?? false,
                    columnWidth: columnWidth,
                    singleDayCard: singleDay,
                    folderColours: folderColours, folderNames: folderNames,
                    chosenCardID: chosenCardID, hoveredCardID: renderState?.hoveredCard,
                    joinsCard: joinsCard,
                    onSelectCard: onSelectCard, onActivateCard: onActivateCard,
                    onJoinCard: onJoinCard,
                    onOpenCalendarDay: onOpenCalendarDay,
                    menuItemID: menuItemID, menuSections: menuSections)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
        }
        .padding(.horizontal, TranscriberTheme.spacing12)
        .frame(height: stripHeight, alignment: .top)
    }

    private var monthPicker: some View {
        let calendar = Calendar.current
        let grid = MeetingsWeekLogic.monthDays(containing: pickerMonth, calendar: calendar)
        let chosen = MeetingsWeekLogic.days(of: weekStart, calendar: calendar)
        return VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            HStack {
                Text(pickerMonth.formatted(.dateTime.year().month(.wide)))
                    .font(TranscriberTheme.headline())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                Spacer(minLength: 0)
                Button {
                    pickerMonth = calendar.date(byAdding: .month, value: -1, to: pickerMonth) ?? pickerMonth
                } label: { TranscriberIcon(.caretLeft, size: TranscriberTheme.glyphMedium) }
                .buttonStyle(.transcriberIcon(size: .compact, tone: .quiet))
                .accessibilityLabel("Previous month")
                Button {
                    pickerMonth = calendar.date(byAdding: .month, value: 1, to: pickerMonth) ?? pickerMonth
                } label: { TranscriberIcon(.caretRight, size: TranscriberTheme.glyphMedium) }
                .buttonStyle(.transcriberIcon(size: .compact, tone: .quiet))
                .accessibilityLabel("Next month")
            }
            LazyVGrid(columns: Array(repeating: GridItem(.fixed(rem(MeetingsWeekMetrics.pickerCell)), spacing: 0), count: 7),
                      spacing: 0) {
                ForEach(["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"], id: \.self) { name in
                    Text(name)
                        .font(TranscriberTheme.metadata())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .frame(height: rem(MeetingsWeekMetrics.pickerCellHeight))
                }
                ForEach(grid, id: \.self) { day in
                    pickerDay(day, inChosenWeek: chosen.contains { calendar.isDate($0, inSameDayAs: day) },
                              inMonth: calendar.isDate(day, equalTo: pickerMonth, toGranularity: .month))
                }
            }
        }
        .padding(TranscriberTheme.spacing12)
        .frame(width: rem(MeetingsWeekMetrics.pickerWidth))
        .background(TranscriberTheme.backgroundRaised)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Choose a week")
    }

    private func pickerDay(_ day: Date, inChosenWeek: Bool, inMonth: Bool) -> some View {
        let calendar = Calendar.current
        let isToday = calendar.isDate(day, inSameDayAs: today)
        let isRinged = firstBusyDay.map { calendar.isDate($0, inSameDayAs: day) } ?? false
        let number = calendar.component(.day, from: day)
        return Button {
            pickerOpen = false
            onPickWeek(day)
        } label: {
            Text("\(number)")
                .font(TranscriberTheme.calloutMedium())
                .foregroundStyle(isToday ? TranscriberTheme.backgroundBase
                                 : inMonth ? TranscriberTheme.textPrimary : TranscriberTheme.textTertiary)
                .frame(width: rem(MeetingsWeekMetrics.pickerDisc), height: rem(MeetingsWeekMetrics.pickerDisc))
                .background {
                    if isToday {
                        Circle().fill(TranscriberTheme.textPrimary)
                    } else if isRinged {
                        Circle().stroke(TranscriberTheme.textSecondary, lineWidth: TranscriberTheme.hairline)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: rem(MeetingsWeekMetrics.pickerCellHeight))
                // The chosen week takes the strongest neutral plate token, so its band
                // reads on the raised picker plate.
                .background(inChosenWeek && !isToday ? TranscriberTheme.listBorder : Color.clear)
                .contentShape(Rectangle())
        }
        .buttonStyle(MeetingsWeekPickerDayStyle())
        .accessibilityLabel(day.formatted(.dateTime.weekday(.wide).day().month().year()))
        .accessibilityAddTraits(isToday ? [.isSelected] : [])
    }
}

// MARK: - 4. DAY COLUMN
private struct MeetingsWeekDayColumn: View {
    let day: MeetingsWeekDay
    let now: Date
    let today: Date
    let showsLeadingLine: Bool
    let ringed: Bool
    let columnWidth: CGFloat
    let singleDayCard: Bool
    let folderColours: [TodayCardID: CalendarFolderColour]
    let folderNames: [TodayCardID: String]
    let chosenCardID: TodayCardID?
    let hoveredCardID: TodayCardID?
    let joinsCard: (TodayCard) -> Bool
    let onSelectCard: (TodayCard) -> Void
    let onActivateCard: (TodayCard) -> Void
    let onJoinCard: (TodayCard) -> Void
    let onOpenCalendarDay: (Date) -> Void
    let menuItemID: (TodayCard) -> String
    let menuSections: (TodayCard) -> [TranscriberActionSection]
    @State private var hovering = false
    private var calendar: Calendar { .current }
    private var isToday: Bool { calendar.isDate(day.day, inSameDayAs: today) }

    var body: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
            dayHeader
            ForEach(day.shown) { card in
                MeetingsWeekBlock(
                    card: card, now: now,
                    columnWidth: singleDayCard
                        ? min(columnWidth, MeetingsWeekMetrics.singleDayCardWidth)
                        : columnWidth,
                    singleDayCard: singleDayCard,
                    folderColour: folderColours[card.id] ?? .rest,
                    folderName: folderNames[card.id],
                    isSelected: chosenCardID == card.id,
                    isHovered: hoveredCardID == card.id,
                    showsJoin: joinsCard(card),
                    onSelect: { onSelectCard(card) }, onActivate: { onActivateCard(card) },
                    onJoin: { onJoinCard(card) })
                .transcriberItemContextMenu(
                    itemID: menuItemID(card), title: card.title,
                    lazySections: { menuSections(card) },
                    cornerRadius: TranscriberTheme.cornerMedium,
                    onSelect: { onSelectCard(card) }, onClose: {})
            }
            if day.overflow > 0 {
                Button { onOpenCalendarDay(day.day) } label: {
                    Text(MeetingsCopy.Shared.plusCount(day.overflow))
                        .font(TranscriberTheme.metadata())
                        .fontWeight(.semibold)
                        .foregroundStyle(TranscriberTheme.textSecondary)
                        .padding(.horizontal, TranscriberTheme.spacing6)
                        .frame(height: rem(MeetingsWeekMetrics.blockHeight) * 0.75)
                }
                .buttonStyle(.transcriber(.quiet))
                .help("Open this day in Calendar")
                .accessibilityLabel("\(day.overflow) more on \(day.day.formatted(.dateTime.weekday(.wide).day().month())) in Calendar")
                .accessibilityIdentifier("meetings.week.more")
            }
        }
        .padding(.horizontal, TranscriberTheme.spacing4)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(hovering ? TranscriberTheme.backgroundHover.opacity(TranscriberTheme.opacityMedium) : Color.clear)
        .overlay(alignment: .leading) {
            if showsLeadingLine {
                Rectangle().fill(TranscriberTheme.listHairline).frame(width: 1)
            }
        }
        .onHover { hovering = $0 }
    }

    private var dayHeader: some View {
        let weekday = day.day.formatted(.dateTime.weekday(.abbreviated))
        let number = calendar.component(.day, from: day.day)
        // The name stands whole beside the number or not at all, so a narrow column shows
        // the number alone instead of a name broken across lines.
        let nameWidth = TranscriberEventCardLineLayout.textWidth(
            weekday, size: TranscriberStep.text13, weight: .regular)
        let showsName = nameWidth + 20 + TranscriberTheme.spacing4 <= columnWidth
        return HStack(spacing: TranscriberTheme.spacing4) {
            if showsName {
                Text(weekday)
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .lineLimit(1)
                    .fixedSize()
            }
            Text("\(number)")
                .font(TranscriberTheme.calloutMedium())
                .foregroundStyle(isToday ? TranscriberTheme.backgroundBase : TranscriberTheme.textPrimary)
                .frame(width: rem(MeetingsWeekMetrics.dayDisc), height: rem(MeetingsWeekMetrics.dayDisc))
                .background {
                    if isToday {
                        Circle().fill(TranscriberTheme.textPrimary)
                    } else if ringed {
                        Circle().stroke(TranscriberTheme.textSecondary, lineWidth: TranscriberTheme.hairline)
                    }
                }
        }
        .frame(maxWidth: .infinity, minHeight: rem(MeetingsWeekMetrics.dayNameHeight),
               alignment: singleDayCard ? .leading : .center)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(day.day.formatted(.dateTime.weekday(.wide).day().month()))
    }
}

// MARK: - 5. BLOCK
/// One week block: the shared meeting line in its row form, coloured by the folder of the
/// meeting. The colour never stands alone, so the folder name rides in the tooltip and in
/// the spoken label beside the title and the time.
private struct MeetingsWeekBlock: View {
    let card: TodayCard
    let now: Date
    let columnWidth: CGFloat
    let singleDayCard: Bool
    let folderColour: CalendarFolderColour
    let folderName: String?
    let isSelected: Bool
    let isHovered: Bool
    let showsJoin: Bool
    let onSelect: () -> Void
    let onActivate: () -> Void
    let onJoin: () -> Void

    private var kind: CalendarBlockData.Kind {
        switch card.kind {
        case .live: return .live
        case .upcoming: return .upcoming
        case .recorded: return .recorded
        }
    }

    private var palette: CalendarBlockPalette {
        // A block that has ended reads as past in the past colours, also a coming event
        // with no stored recording, so a past meeting never looks like a coming one.
        let past = MeetingsWeekLogic.isPast(card, now: now)
        let started = !past && kind == .upcoming && card.start <= now && card.end > now
        return CalendarBlockPalette.resolve(kind: past ? .recorded : kind, started: started,
                                            folderColour: folderColour,
                                            chosen: isSelected, hovered: false)
    }

    private var spoken: String {
        var parts = [card.title, CalendarPageModel.clockLabel(card.start)]
        if let folderName, !folderName.isEmpty { parts.append(folderName) }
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
        if let folderName, !folderName.isEmpty {
            meta.append(TranscriberEventCardMetaPart(text: folderName, tone: .tertiary))
        }
        return meta
    }

    var body: some View {
        if singleDayCard {
            // One day only: the card form at a capped width, with its folder
            // line, so a block never stretches into a long bar.
            TranscriberEventCard(
                title: card.title, meta: cardMeta, tone: cardTone,
                isSelected: isSelected,
                action: showsJoin ? TranscriberEventCardAction(label: "Join", run: onJoin) : nil,
                form: .card, lineColor: palette.line,
                helpText: folderName.map { "\(card.title), \($0)" } ?? card.title,
                forceHover: isHovered,
                accessibilityLabel: spoken,
                onSelect: onSelect, onActivate: onActivate)
                .frame(width: rem(columnWidth), height: rem(MeetingsWeekMetrics.cardBlockHeight))
        } else {
            TranscriberEventCard(
                title: card.title,
                isSelected: isSelected,
                action: showsJoin ? TranscriberEventCardAction(label: "Join", run: onJoin) : nil,
                form: .row,
                lineColor: palette.line,
                startText: CalendarPageModel.clockLabel(card.start),
                availableWidth: columnWidth,
                titleInk: palette.titleInk,
                timeInk: palette.timeInk,
                helpText: folderName.map { "\(card.title), \($0)" } ?? card.title,
                forceHover: isHovered,
                accessibilityLabel: spoken,
                onSelect: onSelect,
                onActivate: onActivate)
                .frame(height: rem(MeetingsWeekMetrics.blockHeight))
        }
    }
}
