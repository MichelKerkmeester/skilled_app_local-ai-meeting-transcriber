// ───────────────────────────────────────────────────────────────
// MODULE: Meetings Today Overview
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The band at the top of the Meetings list: every meeting of the current local day on an hour
// axis as a card at its start time (recorded, live and coming up), a count line, and a lower
// edge that pulls the strip between two rows, one row and folded.
// MARK: - 1. IMPORTS
import AppKit
import EventKit
import SwiftUI
import TranscriberCore

// MARK: - 2. MODEL
enum TodayCardID: Hashable {
    case meeting(Int64)
    case event(String)
}

struct TodayCard: Identifiable, Equatable {
    enum Kind: Equatable {
        case recorded(MeetingStatus)
        case live
        case upcoming
    }

    let id: TodayCardID
    let kind: Kind
    let title: String
    let start: Date
    /// The start and the length of the recording, without its pauses. The day line reads `lineEnd`.
    let end: Date
    /// Where a recorded meeting ends on the clock, which its pauses move past `end`. The gap before a
    /// resumed session is no part of it, because other meetings can lie in there.
    var clockEnd: Date? = nil
    /// The calendar event behind an upcoming card, for its join and folder actions.
    var event: UnifiedCalendarEvent? = nil
    /// A recorded meeting brought in from an audio file, which the list marks with its own icon.
    var isAudioImport = false
    /// The length a recording without an end has saved, which its card reads while nothing runs
    /// it. Its `end` is the present moment, so it cannot tell that length.
    var storedLength: TimeInterval = 0

    /// Where the mark on the day line ends.
    var lineEnd: Date { max(end, clockEnd ?? end) }

    var statusLabel: String {
        switch kind {
        case .live: return MeetingsCopy.TodayOverview.recording
        case .upcoming: return MeetingsCopy.TodayOverview.comingUp
        case .recorded(let status): return TodayOverviewLogic.statusLabel(for: status)
        }
    }
}

/// Where one card sits on the day line, as fractions of the drawn window.
struct TodaySpan: Equatable {
    let id: TodayCardID
    let start: Double
    let end: Double
    let kind: TodayCard.Kind
}

/// The next meeting after today, in two parts, so a tight header can cut the name and keep the time.
struct TodayNextLine: Equatable {
    let title: String
    /// The day and time with the comma that joins them to the name, such as ", tomorrow 9:30".
    let time: String

    var words: String { MeetingsCopy.TodayOverview.nextPrefix + title }
    var line: String { words + time }
}

struct TodayOverview: Equatable {
    let day: Date
    let cards: [TodayCard]
    let recordedCount: Int
    let liveCount: Int
    let upcomingCount: Int
    let windowStart: Date
    let windowEnd: Date
    let nowFraction: Double
    let spans: [TodaySpan]
    /// The next calendar event after today, named when nothing more is coming up today.
    let next: TodayNextLine?

    var nextLine: String? { next?.line }

    var isEmpty: Bool { cards.isEmpty }

    var countLine: String {
        TodayOverviewLogic.countLine(recorded: recordedCount, live: liveCount, upcoming: upcomingCount)
    }

    var emptyLine: String { MeetingsCopy.TodayOverview.nothingTodayYet }

    /// What the header says beside the date, in parts, so a tight header can let them leave whole
    /// one by one from the trailing end. Without a readable calendar an empty day only means that
    /// nothing was recorded, so the line claims no more than that.
    func statusParts(calendar access: CalendarAccessSnapshot?, interrupted: Int = 0) -> [String] {
        guard isEmpty else {
            return TodayOverviewLogic.countParts(recorded: recordedCount, live: liveCount - interrupted,
                                                 upcoming: upcomingCount, interrupted: interrupted)
        }
        return [access?.readable == false ? MeetingsCopy.TodayOverview.nothingRecordedToday : emptyLine]
    }

    /// What the header says beside the date, as one line.
    func statusLine(calendar access: CalendarAccessSnapshot?, interrupted: Int = 0) -> String {
        statusParts(calendar: access, interrupted: interrupted).joined(separator: " · ")
    }

    /// What follows once no event is left today: the next one of the coming days, or that there
    /// is none, which only a readable calendar can tell.
    func closingLine(calendar access: CalendarAccessSnapshot?) -> String? {
        guard upcomingCount == 0 else { return nil }
        if let nextLine { return nextLine }
        return access?.readable == true && !isEmpty ? MeetingsCopy.TodayOverview.noMoreMeetingsToday : nil
    }
}

// MARK: - 3. LOGIC
/// What the last calendar read could reach.
struct CalendarAccessSnapshot: Equatable, Sendable {
    var status: EKAuthorizationStatus
    /// A connected account answered, so its events arrive without any access from macOS.
    var accountReadable: Bool

    var readable: Bool { accountReadable || status == .fullAccess || status == .authorized }

    /// The row of the Today band while no calendar can be read: what is missing and the one
    /// button that mends it.
    var notice: CalendarAccessNotice? {
        guard !readable else { return nil }
        switch status {
        case .notDetermined:
            return CalendarAccessNotice(message: MeetingsCopy.TodayOverview.calendarAccessNotGiven,
                                         action: MeetingsCopy.TodayOverview.allowAccess)
        case .writeOnly:
            return CalendarAccessNotice(message: MeetingsCopy.TodayOverview.calendarAccessAddOnly,
                                         action: MeetingsCopy.TodayOverview.openSystemSettings)
        default:
            return CalendarAccessNotice(message: MeetingsCopy.TodayOverview.calendarAccessOff,
                                         action: MeetingsCopy.TodayOverview.openSystemSettings)
        }
    }
}

struct CalendarAccessNotice: Equatable {
    let message: String
    let action: String
}

/// How much room the Today band takes. A window that shows few rows, as at 150 percent zoom,
/// gets one row of cards with the finished group in the header, so the list keeps most of it.
enum TodayBandLayout {
    static let compactHeightThreshold: CGFloat = 620

    static func isCompact(height: CGFloat, factor: CGFloat) -> Bool {
        height < TranscriberMetrics(factor: factor).rem(compactHeightThreshold)
    }

    /// The page height from which two rows of the strip still leave the list more than half of
    /// the page: twice the height of the two row band, since the list keeps at least that much.
    static let secondRowHeightThreshold: CGFloat = 356

    static func holdsSecondRow(height: CGFloat, factor: CGFloat) -> Bool {
        height >= TranscriberMetrics(factor: factor).rem(secondRowHeightThreshold)
    }

    /// What the list under the band keeps, in unzoomed points: its top room, a day head, one whole
    /// two-line row and the cue band.
    static let listLeastHeight: CGFloat = 8 + 30 + TranscriberListMetrics.avatarRowHeight + 24

    /// The height of the open finished rows with `room` for them: all of them where they fit, else
    /// as many whole rows as stand over the cue band, and never less than one.
    static func finishedRowsHeight(content: CGFloat, room: CGFloat, row: CGFloat, gap: CGFloat,
                                   cue: CGFloat) -> CGFloat {
        guard content > room + 0.5 else { return content }
        let rows = max(((room - cue + gap) / (row + gap)).rounded(.down), 1)
        return rows * (row + gap) - gap + cue
    }

    static func finishedRowLimit(isCompact: Bool) -> Int {
        isCompact ? 2 : TodayFinishedGroupLogic.expandedRowLimit
    }
}

/// The arithmetic the timeline strip still reads by name: how wide a card must be to hold its
/// words, and whether the day hides on either side of what shows.
enum TodayStripLogic {
    /// The card width that holds `title` whole, in plain points: the title in the card's medium
    /// caption and the card's two side insets. The zoom only multiplies it, so one row gets one
    /// answer at every step.
    static func cardWidth(holding title: String) -> CGFloat {
        TodayHeaderLogic.textWidth(title, size: 12, weight: .medium) + 2 * TranscriberTheme.fixed.spacing12
    }

    /// The width a card wants in plain points: its title whole, and beside it the action it
    /// carries. A glyph on the action takes its own width and the gap after it, so a card
    /// that needs the room in a lane never pays for a glyph it does not draw.
    static func cardIdealWidth(title: String, actionLabel: String?, showsGlyph: Bool) -> CGFloat {
        var width = cardWidth(holding: title)
        if let actionLabel {
            width += cardWidth(holding: actionLabel)
            if showsGlyph {
                width += TranscriberTheme.fixed.glyphSmall + TranscriberTheme.fixed.spacing6
            }
        }
        return width
    }

    /// The parts of a card's second line that stand whole in `availableWidth`, in drawn points.
    /// A part that does not fit leaves with the parts after it, so a clamped card never cuts a
    /// number in the middle. The first part always stands.
    static func fittingMeta(_ parts: [TranscriberEventCardMetaPart],
                            availableWidth: CGFloat) -> [TranscriberEventCardMetaPart] {
        var kept: [TranscriberEventCardMetaPart] = []
        var width: CGFloat = 0
        for part in parts {
            let partWidth = rem(TodayHeaderLogic.textWidth(part.text, size: TranscriberStep.text11, weight: .medium))
            let extra = kept.isEmpty ? partWidth : partWidth + rem(TranscriberTheme.fixed.spacing2)
            guard kept.isEmpty || width + extra <= availableWidth else { break }
            kept.append(part)
            width += extra
        }
        if kept.last?.text == "·" { kept.removeLast() }
        return kept
    }

    static func hidesBefore(offset: CGFloat) -> Bool { offset > 0.5 }

    /// Nothing counts as hidden before the strip has been measured.
    static func hidesAfter(offset: CGFloat, viewport: CGFloat, content: CGFloat) -> Bool {
        viewport > 0 && content - offset - viewport > 0.5
    }
}

/// The sections a "+N" control lists for its hidden meetings. Each hidden meeting reaches
/// the same sections its card carries, taken from the host's card menu sections and not from
/// a second list, with its ids prefixed by its card so several hidden meetings can stand in
/// one panel. A select row for the meeting itself stands first, as the control offered before.
enum TodayOverflowLogic {
    static func sections(ids: [TodayCardID], cards: [TodayCard],
                         menuSections: (TodayCard) -> [TranscriberActionSection],
                         onSelect: @escaping (TodayCardID) -> Void) -> [TranscriberActionSection] {
        ids.flatMap { id -> [TranscriberActionSection] in
            guard let card = cards.first(where: { $0.id == id }) else { return [] }
            let prefix = TodayOverviewBand.menuItemID(id) + "-"
            let select = TranscriberAction(id: prefix + "select", title: card.title,
                                           symbol: "arrow.up.right.square") { onSelect(id) }
            var sections = menuSections(card).map { prefixed($0, prefix) }
            if sections.isEmpty {
                return [TranscriberActionSection(id: prefix + "select-section", title: card.title,
                                                 actions: [select])]
            }
            sections[0].actions.insert(select, at: 0)
            return sections
        }
    }

    private static func prefixed(_ section: TranscriberActionSection, _ prefix: String) -> TranscriberActionSection {
        TranscriberActionSection(id: prefix + section.id, title: section.title,
                                 actions: section.actions.map { prefixed($0, prefix) },
                                 note: section.note, kind: section.kind, staysOpen: section.staysOpen,
                                 isSearchable: section.isSearchable, pageSearch: section.pageSearch)
    }

    private static func prefixed(_ action: TranscriberAction, _ prefix: String) -> TranscriberAction {
        TranscriberAction(
            id: prefix + action.id, title: action.title, symbol: action.symbol,
            symbolInMarkColumn: action.symbolInMarkColumn, shortcut: action.shortcut, role: action.role,
            isEnabled: action.isEnabled, shortcutIsMenuOwned: action.shortcutIsMenuOwned,
            children: action.children.map { $0.map { prefixed($0, prefix) } },
            filtersPage: action.filtersPage, isChosen: action.isChosen, badges: action.badges,
            searchTerms: action.searchTerms, alternate: action.alternate,
            detail: action.detail.map { TranscriberActionDetail(title: $0.title, sections: $0.sections.map { prefixed($0, prefix) }) },
            identifier: action.identifier, subtitle: action.subtitle, stateTone: action.stateTone,
            preview: action.preview, isSearchOnly: action.isSearchOnly, mark: action.mark,
            valueText: action.valueText, valueIsStep: action.valueIsStep,
            highlightTerms: action.highlightTerms, highlightsQuery: action.highlightsQuery,
            avatarName: action.avatarName, perform: action.perform)
    }
}

/// The scroll state of the strip a fixture render settles, counted in cards: the card at the
/// leading edge. The band scrolls that card to the leading edge, so the reading follows the day
/// at every zoom with one declaration.
struct TodayStripRenderState: Equatable {
    var leadingCard: Int
    var visibleCards: Int
}

/// The width each one-row form of the band header needs, in plain points. Text measured as drawn
/// rounds to whole points at each size, so a near fit went one way at 100 percent and the other
/// at 150. The forms ask for these widths instead, which the zoom only multiplies.
enum TodayHeaderLogic {
    /// The gap between two words or two controls of the header.
    static let spacing: CGFloat = TranscriberStep.space10
    /// The least gap between the words and the controls, which the hint's own inset widens to
    /// the gap between two words.
    static let wordsGap: CGFloat = TranscriberStep.space6
    static let disclosureIconBox: CGFloat = 15

    /// How the date reads: the weekday and month in full, both shortened, or not at all.
    enum DateForm: Hashable {
        case full, short, none
    }

    /// What the next-meeting key draws as: the cap with its words, the bare cap, or nothing.
    /// The key itself works in every form.
    enum Hint: Hashable {
        case words, cap, none
    }

    /// What the Calendar button draws as: the glyph with its word, the glyph alone, or nothing.
    enum CalendarButton {
        case words, glyph, none
    }

    /// One one-row form of the header: how the date reads, how many parts of the count line
    /// stay from the leading end, what the next-meeting hint draws and whether the name of the next
    /// meeting is cut.
    struct Form: Hashable {
        let date: DateForm
        let parts: Int
        let hint: Hint
        var shortensTitle = false
    }

    /// The one-row forms, widest first. The Command-T hint leaves before the date does: its
    /// words go, then its cap, then the hint itself, and only then does the date shorten. The
    /// count line then loses its parts from the trailing end, each part keeping the full date
    /// before the hint returns for it in the same order. The date leaves last, because it
    /// stands nowhere else.
    ///
    /// The line that names the next meeting is no part to drop, since that meeting stands nowhere
    /// else. The counts leave before it, then its name is cut while the time stays whole, and where
    /// even that does not fit beside the date the header takes a second line. It only stands while
    /// nothing more is coming today, so there is no hint to weigh against it.
    static func forms(parts: Int, namesNext: Bool = false) -> [Form] {
        let counts = stride(from: parts, through: 0, by: -1)
        if namesNext {
            return counts.map { Form(date: .full, parts: $0, hint: .none) }
                + [Form(date: .full, parts: 0, hint: .none, shortensTitle: true)]
        }
        return counts.flatMap { [Form(date: .full, parts: $0, hint: .words),
                                 Form(date: .full, parts: $0, hint: .cap),
                                 Form(date: .full, parts: $0, hint: .none),
                                 Form(date: .short, parts: $0, hint: .none)] }
            + [Form(date: .none, parts: 0, hint: .cap)]
    }

    /// What stands before the name of the next meeting: the counts that are left.
    static func nextLead(_ parts: [String]) -> String {
        parts.isEmpty ? "" : parts.joined(separator: " · ") + " · "
    }

    static func rowWidth(date: String?, parts: [String], finished: String?, showsArrows: Bool,
                         shortcut: String?, hintWords: String?, showsFold: Bool,
                         next: TodayNextLine? = nil, shortensTitle: Bool = false, calendar: CalendarButton = .none) -> CGFloat {
        var words = [textWidth(MeetingsCopy.Shared.today, size: 14, weight: .semibold)]
        if let date { words.append(textWidth(date, size: 12)) }
        if let next {
            var name = textWidth(nextLead(parts) + next.words, size: 12)
            // A cut name still keeps enough of itself to say which meeting it is.
            if shortensTitle {
                name = min(name, textWidth(MeetingsCopy.TodayOverview.nextPrefix, size: 12)
                    + TranscriberListMetrics.leastTitleWidth)
            }
            words.append(name + textWidth(next.time, size: 12))
        } else if !parts.isEmpty {
            words.append(textWidth(parts.joined(separator: " · "), size: 12))
        }

        var controls: [CGFloat] = []
        let control = TranscriberBrowserMetrics.control
        if let finished {
            // Its side insets, the chevron's box and the label.
            controls.append(2 * 4 + disclosureIconBox + spacing + textWidth(finished, size: 12, weight: .medium))
        }
        if showsArrows { controls.append(2 * control) }
        if let shortcut {
            let cap = max(TranscriberKeyCap.Metrics.inlineMinWidth, textWidth(shortcut, size: 11, weight: .medium) + 2 * 5)
            let label = hintWords.map { 6 + textWidth($0, size: 12) } ?? 0
            controls.append(2 * 4 + cap + label)
        }
        if showsFold { controls.append(control) }
        if calendar != .none {
            let label = calendar == .words ? 6 + textWidth(MeetingsCopy.Shared.calendar, size: 12, weight: .medium) : 0
            controls.append(2 * 4 + disclosureIconBox + label)
        }

        return row(words) + wordsGap + row(controls)
    }

    private static func row(_ widths: [CGFloat]) -> CGFloat {
        widths.reduce(0, +) + CGFloat(max(0, widths.count - 1)) * spacing
    }

    static func textWidth(_ text: String, size: CGFloat, weight: NSFont.Weight = .regular) -> CGFloat {
        (text as NSString).size(withAttributes: [.font: AppFonts.font(size: size, weight: weight)]).width.rounded(.up)
    }
}

/// The running length the recording card shows.
enum TodayLiveClockLogic {
    /// The recorded time the sidebar's clock reads, so a pause or a late start never leaves one
    /// recording with two lengths. The time since the start stands in only where no recorded time
    /// is published, and not for a paused recording, whose length has stopped.
    static func clock(recorded: MeetingRecordedTime?, start: Date, now: Date, isPaused: Bool) -> String? {
        if let recorded { return recorded.clock(at: now) }
        guard !isPaused else { return nil }
        return MeetingsListFormatting.liveClock(now.timeIntervalSince(start)) ?? "00:00"
    }
}

enum TodayOverviewLogic {
    /// A live recording older than this is a leftover, not a meeting of today.
    static let liveHorizon: TimeInterval = 24 * 3_600

    static func overview(
        meetings: [MeetingRecord],
        upcoming: [UnifiedCalendarEvent],
        knownAs names: [String: Set<String>] = [:],
        now: Date,
        calendar: Calendar,
        isStarting: Bool = false
    ) -> TodayOverview {
        let day = calendar.startOfDay(for: now)
        var cards: [TodayCard] = []
        var todaysMeetings: [MeetingRecord] = []

        for meeting in meetings {
            guard let start = MeetingBrowserLogic.parseDate(meeting.startTime) else { continue }
            if meeting.status == .recording {
                // Nothing is live before the first sound. The start notice above the band says so,
                // and the meeting still counts, so its calendar event does not ask to be joined again.
                if isStarting { todaysMeetings.append(meeting); continue }
                // A recording runs until it stops, so it counts as today while it is live.
                guard start <= now, now.timeIntervalSince(start) < liveHorizon else { continue }
                cards.append(TodayCard(id: .meeting(meeting.id), kind: .live, title: meeting.title,
                                       start: start, end: max(now, start),
                                       storedLength: max(0, meeting.durationSeconds)))
                todaysMeetings.append(meeting)
                continue
            }
            guard calendar.isDate(start, inSameDayAs: now) else { continue }
            cards.append(TodayCard(id: .meeting(meeting.id), kind: .recorded(meeting.status), title: meeting.title,
                                   start: start, end: start.addingTimeInterval(max(0, meeting.durationSeconds)),
                                   clockEnd: meeting.pauses.clockEnd(recorded: max(0, meeting.durationSeconds), from: start),
                                   isAudioImport: meeting.source == .audioImport))
            todaysMeetings.append(meeting)
        }

        let allNames = names.values.reduce(into: Set(upcoming.map(CalendarAnswers.key))) { $0.formUnion($1) }
        for event in upcoming where !event.isAllDay
            && calendar.isDate(event.startDate, inSameDayAs: now)
            && event.endDate > now
            && !todaysMeetings.contains(where: {
                // A calendar event someone already recorded or noted shows once, as its meeting.
                CalendarMeetings.isStored($0, for: event, knownAs: names[CalendarAnswers.key(event)] ?? [],
                                          among: allNames, at: now, calendar: calendar)
            }) {
            cards.append(TodayCard(id: .event(event.id), kind: .upcoming, title: event.title,
                                   start: event.startDate, end: event.endDate, event: event))
        }

        cards.sort { lhs, rhs in
            if lhs.start != rhs.start { return lhs.start < rhs.start }
            return order(lhs.id) < order(rhs.id)
        }

        let recorded = cards.filter { if case .recorded = $0.kind { return true }; return false }.count
        let live = cards.filter { $0.kind == .live }.count
        let coming = cards.filter { $0.kind == .upcoming }.count
        let window = dayWindow(cards: cards, now: now, day: day, calendar: calendar)
        let length = max(1, window.end.timeIntervalSince(window.start))
        func fraction(_ date: Date) -> Double {
            min(1, max(0, date.timeIntervalSince(window.start) / length))
        }
        let spans = cards.map { card in
            TodaySpan(id: card.id, start: fraction(card.start), end: fraction(card.lineEnd), kind: card.kind)
        }
        let next = coming == 0 ? nextEventLine(upcoming: upcoming, now: now, calendar: calendar) : nil

        return TodayOverview(
            day: day, cards: cards, recordedCount: recorded, liveCount: live, upcomingCount: coming,
            windowStart: window.start, windowEnd: window.end, nowFraction: fraction(now),
            spans: spans, next: next
        )
    }

    /// The parts of the count line, leaving out the parts that are zero.
    static func countParts(recorded: Int, live: Int, upcoming: Int, interrupted: Int = 0) -> [String] {
        var parts: [String] = []
        if recorded > 0 { parts.append(MeetingsCopy.TodayOverview.recordedCount(recorded)) }
        if live > 0 { parts.append(MeetingsCopy.TodayOverview.liveCount(live)) }
        if interrupted > 0 { parts.append(MeetingsCopy.TodayOverview.interruptedCount(interrupted)) }
        if upcoming > 0 { parts.append(MeetingsCopy.TodayOverview.upcomingCount(upcoming)) }
        return parts.isEmpty ? [MeetingsCopy.TodayOverview.noMeetings] : parts
    }

    /// "3 recorded · 1 live · 1 to come", leaving out the parts that are zero.
    static func countLine(recorded: Int, live: Int, upcoming: Int, interrupted: Int = 0) -> String {
        countParts(recorded: recorded, live: live, upcoming: upcoming, interrupted: interrupted)
            .joined(separator: " · ")
    }

    /// A recording without an end: its stored state says recording, and no capture runs for it.
    static func isInterrupted(_ card: TodayCard, recordingID: Int64?) -> Bool {
        card.kind == .live && card.id != recordingID.map(TodayCardID.meeting)
    }

    static func statusLabel(for status: MeetingStatus) -> String {
        switch status {
        case .completed: return MeetingsCopy.TodayOverview.notesReady
        case .processing: return MeetingsCopy.TodayOverview.processing
        case .recording: return MeetingsCopy.TodayOverview.recording
        case .noteOnly: return MeetingsCopy.TodayOverview.noteStatus
        case .failed: return MeetingsCopy.TodayOverview.failed
        }
    }

    /// The hours the day line draws: the working day from 8:00 to 18:00, widened to whole hours
    /// so every card and the current time fit.
    static func dayWindow(cards: [TodayCard], now: Date, day: Date, calendar: Calendar) -> (start: Date, end: Date) {
        let defaultStart = calendar.date(bySettingHour: 8, minute: 0, second: 0, of: day) ?? day
        let defaultEnd = calendar.date(bySettingHour: 18, minute: 0, second: 0, of: day) ?? day.addingTimeInterval(18 * 3_600)
        let earliest = ([defaultStart, now] + cards.map(\.start)).min() ?? defaultStart
        let latest = ([defaultEnd, now] + cards.map(\.lineEnd)).max() ?? defaultEnd
        let startHour = calendar.dateInterval(of: .hour, for: earliest)?.start ?? earliest
        var endHour = calendar.dateInterval(of: .hour, for: latest)?.start ?? latest
        if endHour < latest { endHour = endHour.addingTimeInterval(3_600) }
        let dayStart = calendar.startOfDay(for: now)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) ?? dayStart.addingTimeInterval(86_400)
        return (max(startHour, dayStart), min(max(endHour, startHour.addingTimeInterval(3_600)), dayEnd))
    }

    /// "Next: Title, tomorrow 09:00" for the first event after today, or nil when there is none.
    static func nextEventLine(upcoming: [UnifiedCalendarEvent], now: Date, calendar: Calendar) -> TodayNextLine? {
        guard let tomorrow = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)) else { return nil }
        guard let next = upcoming
            .filter({ !$0.isAllDay && $0.startDate >= tomorrow })
            .min(by: { $0.startDate < $1.startDate }) else { return nil }
        let time = next.startDate.formatted(date: .omitted, time: .shortened)
        if calendar.isDate(next.startDate, inSameDayAs: tomorrow) {
            return TodayNextLine(title: next.title, time: MeetingsCopy.TodayOverview.tomorrowTime(time))
        }
        let date = next.startDate.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated))
        return TodayNextLine(title: next.title, time: MeetingsCopy.TodayOverview.laterTime(date, time))
    }

    private static func order(_ id: TodayCardID) -> String {
        switch id {
        case .meeting(let value): return "0-\(value)"
        case .event(let value): return "1-\(value)"
        }
    }
}

/// What an upcoming card offers on Return. With no recording running it is the join default
/// action from Settings. While a recording runs or starts no second one can begin, so the card
/// keeps the part of that default that does not record: a join default still opens the call
/// (Join only), and a transcribe-only default adds the event to the meetings instead.
enum TodayEventPrimary: Equatable {
    case join(MeetingJoinDefaultAction)
    case addToMeetings

    var label: String {
        switch self {
        case .join(let action): return action.buttonLabel
        case .addToMeetings: return MeetingsCopy.TodayOverview.addToMeetings
        }
    }

    static func resolve(
        hasMeetingURL: Bool,
        joinDefault: MeetingJoinDefaultAction,
        isRecordingBusy: Bool
    ) -> TodayEventPrimary {
        guard hasMeetingURL else { return .addToMeetings }
        let armed = joinDefault.resolved(hasJoinAndRecord: true, hasJoinOnly: true)
        guard isRecordingBusy else { return .join(armed) }
        switch armed {
        case .joinAndRecord, .joinOnly: return .join(.joinOnly)
        case .recordOnly: return .addToMeetings
        }
    }

    /// The other join actions the action panel lists beside the primary one. While a recording
    /// runs only Join only can start, so nothing that records is offered.
    static func alternatives(
        hasMeetingURL: Bool,
        joinDefault: MeetingJoinDefaultAction,
        isRecordingBusy: Bool
    ) -> [MeetingJoinDefaultAction] {
        guard hasMeetingURL else { return [] }
        let primary = resolve(hasMeetingURL: true, joinDefault: joinDefault, isRecordingBusy: isRecordingBusy)
        let candidates: [MeetingJoinDefaultAction] = isRecordingBusy
            ? [.joinOnly]
            : joinDefault.availableAlternatives(hasJoinAndRecord: true, hasJoinOnly: true)
        return candidates.filter { primary != .join($0) }
    }
}

// MARK: - 4. ENVIRONMENT
private struct MeetingsTodayNowKey: EnvironmentKey {
    static let defaultValue: Date? = nil
}

private struct MeetingsTodayFinishedExpandedKey: EnvironmentKey {
    static let defaultValue: Bool? = nil
}

private struct MeetingsTodayStripRenderKey: EnvironmentKey {
    static let defaultValue: TodayStripRenderState? = nil
}

private struct MeetingsTodayTimelinePreviewKey: EnvironmentKey {
    static let defaultValue: TodayTimelineStop? = nil
}

extension EnvironmentValues {
    /// A fixed moment for the Today band and the day headers. Nil follows the clock; the
    /// screenshot reference sets it so its invented meetings fall on the drawn day.
    var meetingsTodayNow: Date? {
        get { self[MeetingsTodayNowKey.self] }
        set { self[MeetingsTodayNowKey.self] = newValue }
    }

    /// Whether the finished group draws open for a fixture render. Nil leaves the local
    /// expansion state in charge, as the app runs; the app never sets it.
    var meetingsTodayFinishedExpanded: Bool? {
        get { self[MeetingsTodayFinishedExpandedKey.self] }
        set { self[MeetingsTodayFinishedExpandedKey.self] = newValue }
    }

    /// The settled scroll state of the strip for a fixture render, in cards. Nil leaves the
    /// live scroll geometry in charge, as the app runs; the app never sets it.
    var meetingsTodayStripRender: TodayStripRenderState? {
        get { self[MeetingsTodayStripRenderKey.self] }
        set { self[MeetingsTodayStripRenderKey.self] = newValue }
    }

    /// The stop a fixture render holds the strip and its edge at, so a held pull can be drawn.
    /// Nil leaves the stored stop in charge, as the app runs; the app never sets it.
    var meetingsTodayTimelinePreview: TodayTimelineStop? {
        get { self[MeetingsTodayTimelinePreviewKey.self] }
        set { self[MeetingsTodayTimelinePreviewKey.self] = newValue }
    }
}

// MARK: - 5. BAND
/// The Today band, the full-width header of the Meetings list. Cards are clickable and keyboard
/// reachable: the band is the first section of the list selection, so the owner passes the
/// selected card and handles activation.
struct TodayOverviewBand: View {
    let overview: TodayOverview
    let now: Date
    let selection: TodayCardID?
    /// The meeting that really records. A live card with another id shows a Stop that is off.
    let recordingID: Int64?
    /// Whether that recording is paused, and the recorded time its clock reads.
    var isPaused = false
    var recordedTime: MeetingRecordedTime? = nil
    /// How many cards share one row at most. Kept for the hosts that pass it; the timeline
    /// lays its cards out by the clock instead.
    var columns: Int = TodayOverviewBand.maximumColumns
    let rowAction: (TodayCard) -> TodayCardRowAction?
    /// Whether Command-T joins the next meeting now, or only selects a card.
    var joinsNext = false
    /// What Command-T runs, for a click on its hint. Nil leaves the hint as words.
    var onNextMeeting: (() -> Void)? = nil
    /// Whether the finished meetings are open below the strip.
    var isFinishedExpanded = false
    /// Whether the disclosure itself is the selected keyboard stop.
    var isFinishedDisclosureSelected = false
    /// How an upcoming or live card records, with a switch in flight disabling its control.
    /// Nil leaves the card without the control, as a recorded meeting has.
    var captureMode: (TodayCard) -> TodayCardCaptureMode? = { _ in nil }
    var onSetCaptureMode: (TodayCard, MeetingCaptureMode) -> Void = { _, _ in }
    var menuSections: (TodayCard) -> [TranscriberActionSection] = { _ in [] }
    var onMenuSelect: (TodayCard) -> Void = { _ in }
    var onMenuClose: () -> Void = {}
    /// One row of cards and the finished group in the header, for a window with little height.
    var isCompact = false
    /// Whether the page is high enough for two rows of cards.
    var holdsSecondRow = true
    /// Folded, the band is its header alone, as in one row but without the strip.
    var isFolded = false
    /// The stored row count of the open strip, one or two. A low page draws one row and keeps it.
    var storedRows: Int = 2
    var onToggleFold: (() -> Void)? = nil
    /// Runs when the edge is pulled to a stop, with the new stop. Nil leaves the edge inert.
    var onSetStop: ((TodayTimelineStop) -> Void)? = nil
    /// Reports while the resize edge holds the keyboard, so the page leaves the arrows to it.
    var onResizeFocus: (Bool) -> Void = { _ in }
    /// The folded header's controls for the next event, drawn as glyph menus before its Join:
    /// how it is captured, its transcription models and why joining opens the call without
    /// transcription while another meeting records. Nil where the next event offers none.
    var foldedCaptureMode: MeetingCaptureMode? = nil
    var onSelectFoldedCaptureMode: ((MeetingCaptureMode) -> Void)? = nil
    var foldedModels: MeetingModelMenu? = nil
    var foldedExplanation: String? = nil
    var calendarAccess: CalendarAccessSnapshot? = nil
    var accessNotice: CalendarAccessNotice? = nil
    var onGrantAccess: () -> Void = {}
    var onDismissAccess: () -> Void = {}
    /// Opens the Calendar page from the header. Nil leaves the header without the button, as
    /// the fixture renders draw it.
    var onOpenCalendar: (() -> Void)? = nil
    let onSelect: (TodayCardID) -> Void
    let onActivate: (TodayCardID) -> Void
    let onRunRowAction: (TodayCard, TodayCardRowAction) -> Void
    let onToggleFinished: () -> Void
    /// The most the band may take in points as drawn, so the list under it keeps its least height.
    /// Nil leaves the band at its own height.
    var maximumHeight: CGFloat? = nil
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.meetingsTodayStripRender) private var stripRenderPreset
    @Environment(\.meetingsTodayTimelinePreview) private var timelinePreviewPreset
    /// The measured height of the whole band, and of the finished rows at their own length.
    /// What the band takes beside the rows is the difference of the two heights.
    @State private var bandSize: CGSize = .zero

    private var bandHeight: CGFloat { bandSize.height }
    @State private var finishedShownHeight: CGFloat = 0
    @State private var finishedContentHeight: CGFloat = 0
    /// The stop a pull is heading for, while the edge is held. The strip already draws it.
    @State private var previewStop: TodayTimelineStop?
    /// How wide the strip shows, and how far it has been scrolled sideways.
    @State private var stripViewport: CGFloat = 0
    @State private var stripOffset: CGFloat = 0
    /// The selection the strip opened with, nil until the first settle. While the selection
    /// equals it, a settle keeps the opening place instead of scrolling back to that card.
    /// A later selection never replaces it, so a card a person picked stays in the strip.
    @State private var stripOpenSelection: TodayCardID??
    /// The offset an arrow asked the strip to settle at.
    @State private var scrollTargetX: CGFloat?
    private static let bandSpace = "today-band"
    private static let stripSpace = "today-strip"

    private var finishedGroup: TodayFinishedGroup {
        TodayFinishedGroupLogic.group(overview, rowLimit: TodayBandLayout.finishedRowLimit(isCompact: isCompact))
    }

    /// An empty day has nothing to fold away.
    private var foldsAway: Bool { isFolded && !overview.isEmpty }

    /// The stop the strip stands at: the stored stop, one row on a low page, or the stop a
    /// picture or a held edge previews.
    private var effectiveStop: TodayTimelineStop {
        if let timelinePreviewPreset { return timelinePreviewPreset }
        if let previewStop { return previewStop }
        let stored = TodayTimelineStop.resolved(storedRows: storedRows, isFolded: isFolded)
        if stored == .twoRows && (isCompact || !holdsSecondRow) { return .oneRow }
        return stored
    }

    /// Folded, the header alone takes the place of the strip: no disclosure, arrows or hint.
    private var foldedShown: Bool { effectiveStop == .folded && !overview.isEmpty }

    /// Whether the band draws its axis and cards.
    private var showsStrip: Bool { !overview.isEmpty && effectiveStop != .folded }

    /// The disclosure stands in the header in the timeline form.
    private var disclosureInHeader: Bool { true }

    private var interruptedCount: Int {
        overview.cards.filter { TodayOverviewLogic.isInterrupted($0, recordingID: recordingID) }.count
    }

    var body: some View {
        VStack(alignment: .leading, spacing: isCompact ? TranscriberTheme.spacing2
            : rem(TodayTimelineMetrics.headerStripSpacing)) {
            header
            if let accessNotice {
                TranscriberNotice(presentation: .bar, message: accessNotice.message, symbol: "calendar",
                                  actionTitle: accessNotice.action, action: onGrantAccess,
                                  dismissHelp: MeetingsCopy.TodayOverview.hideAccessNotice,
                                  onDismiss: onDismissAccess)
            }
            if showsStrip {
                timeline(TodayTimelineLayout.layout(
                    overview: overview, now: now, recordingID: recordingID,
                    viewportWidth: stripViewportWidth, rows: effectiveStop.storedRows ?? 1,
                    idealWidth: { idealWidth(for: $0) }, hasAction: { showsCardAction($0) }))
                if finishedGroup.showsDisclosure && isFinishedExpanded {
                    finishedSection
                }
            }
        }
        .padding(.horizontal, TranscriberTheme.spacing16)
        .padding(.top, showsStrip || foldedShown ? TranscriberTheme.spacing8
            : isCompact ? TranscriberTheme.spacing4 : TranscriberTheme.spacing8)
        .padding(.bottom, showsStrip || foldedShown ? TranscriberTheme.spacing8
            : isCompact ? TranscriberTheme.spacing4 : TranscriberTheme.spacing8)
        .coordinateSpace(.named(Self.bandSpace))
        .overlay(alignment: .bottom) {
            if showsStrip { resizeEdge }
        }
        .onGeometryChange(for: CGSize.self) { $0.size } action: { bandSize = $0 }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(MeetingsCopy.Shared.today)
    }

    /// The lower edge of the strip, at the foot of the band. A pull previews the stop it will
    /// snap to, and only the release writes the stored stop.
    @ViewBuilder
    private var resizeEdge: some View {
        if onSetStop != nil {
            let day = TodayTimelineLayout.layout(
                overview: overview, now: now, recordingID: recordingID,
                viewportWidth: stripViewportWidth, rows: effectiveStop.storedRows ?? 1,
                idealWidth: { idealWidth(for: $0) }, hasAction: { showsCardAction($0) })
            TranscriberPaneDivider(
                stops: TodayTimelineStop.dividerStops(),
                selection: effectiveStop.dividerIndex(),
                previewIndex: previewStop?.dividerIndex() ?? timelinePreviewPreset?.dividerIndex(),
                coordinateSpaceName: Self.bandSpace,
                // The held line runs across the whole page the strip stands on, from the
                // leading edge of the band to the right edge of the drawn day.
                heldLineWidth: TranscriberTheme.spacing16 + day.strip.contentWidth,
                accessibilityLabel: MeetingsCopy.TodayOverview.todayStripHeight,
                onCommit: { index in
                    let stop = TodayTimelineStop.stop(forDividerIndex: index)
                    previewStop = nil
                    if reduceMotion {
                        onSetStop?(stop)
                    } else {
                        withAnimation(TranscriberMotion.animation(TranscriberMotion.feedback, reduceMotion: reduceMotion)) {
                            onSetStop?(stop)
                        }
                    }
                },
                onPreview: { index in
                    previewStop = index.map { TodayTimelineStop.stop(forDividerIndex: $0) }
                },
                onFocusChange: onResizeFocus
            )
            // The edge stands on the lower edge of the strip, over the padding under it,
            // so the line a pull draws lies where the strip ends.
            .offset(y: -TranscriberTheme.spacing8 - TranscriberTheme.hairline)
        }
    }

    // MARK: HEADER

    /// The header gives up its parts in one order, each part whole: the sentence that invites a
    /// selection leaves first, then the Command-T hint loses its words, its cap and itself,
    /// then the date shortens, the counts leave from the trailing end, and only then the date
    /// goes. In one row and folded the next meeting and its button stand at the right in place
    /// of the sentence, folded with its capture mode and model glyph menus before Join and
    /// the Command-T words in the Join tooltip. The Finished disclosure, the arrows and the
    /// fold caret stay whole, and no word
    /// is cut mid-word, except the name of a next meeting on a later day, which ends in an
    /// ellipsis so that its time stays. Each form asks for the width `TodayHeaderLogic` gives it,
    /// so one pane width picks one form at every zoom.
    private var header: some View {
        let parts = headerParts
        let next = overview.next
        let showsSentence = effectiveStop == .twoRows && !overview.isEmpty
        return ViewThatFits(in: .horizontal) {
            headerRow(parts: parts, form: TodayHeaderLogic.forms(parts: parts.count, namesNext: next != nil).first
                      ?? TodayHeaderLogic.Form(date: .full, parts: parts.count, hint: .words),
                      sentence: showsSentence)
            ForEach(TodayHeaderLogic.forms(parts: parts.count, namesNext: next != nil), id: \.self) { form in
                headerRow(parts: Array(parts.prefix(form.parts)), date: form.date, hint: form.hint,
                          next: next, shortensTitle: form.shortensTitle, sentence: false)
            }
            twoLineHeader(parts: parts, next: next)
        }
        .frame(minHeight: rem(TranscriberBrowserMetrics.control))
    }

    /// The header of a page too narrow for one row. The controls of the strip stand on the
    /// second line, and move up beside the name where that line would run past the page.
    private func twoLineHeader(parts: [String], next: TodayNextLine?) -> some View {
        ViewThatFits(in: .horizontal) {
            twoLineHeader(parts: parts, next: next, stripControlsAbove: false)
            twoLineHeader(parts: parts, next: next, stripControlsAbove: true)
        }
    }

    /// The name with the date and what still fits of the count, then the Finished disclosure,
    /// the next meeting of a later day, the next meeting of today in one row, the arrows, the
    /// Command-T cap and the fold caret last. The name of the next meeting gives way before
    /// any control does.
    private func twoLineHeader(parts: [String], next: TodayNextLine?, stripControlsAbove: Bool) -> some View {
        let showsFinished = finishedGroup.showsDisclosure && !foldedShown
        return VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
            HStack(spacing: MeetingsTodayOverviewMetrics.headerSpacing) {
                ViewThatFits(in: .horizontal) {
                    headerText(parts, date: .full)
                    headerText(Array(parts.prefix(1)), date: .full)
                    headerText([], date: .full)
                    headerText(Array(parts.prefix(1)), date: .none)
                    headerText([], date: .none)
                }
                // The name line always finds a form that fits, so its widest form has no
                // say in where the controls stand.
                .frame(idealWidth: 0, maxWidth: .infinity, alignment: .leading)
                if stripControlsAbove {
                    if showsFinished { finishedDisclosure }
                    if !foldedShown { stripArrows }
                }
            }
            if !overview.isEmpty || next != nil {
                HStack(spacing: MeetingsTodayOverviewMetrics.headerSpacing) {
                    if showsFinished && !stripControlsAbove { finishedDisclosure }
                    if let next {
                        nextMeetingLine([], next, shortensTitle: true)
                            .layoutPriority(1)
                    }
                    Spacer(minLength: MeetingsTodayOverviewMetrics.headerSpacing)
                    calendarButton
                    if showsNextGroup { headerNextGroup.layoutPriority(1) }
                    if !foldedShown && !stripControlsAbove { stripArrows }
                    // The hint keeps its words while the row under the name has room for them.
                    // Folded, its words stand in the Join tooltip instead.
                    if !foldedShown {
                        ViewThatFits(in: .horizontal) {
                            nextMeetingHint(showsWords: true)
                            nextMeetingHint(showsWords: false)
                        }
                    }
                    // The caret stands last at the right in every form of the header, after
                    // the controls of the row it closes.
                    if !overview.isEmpty { foldButton }
                }
            }
        }
    }

    /// The parts that may leave: the counts, then the word that nothing more is coming, so the
    /// trailing end leaves first. A named next meeting is not among them.
    private var headerParts: [String] {
        var parts = overview.statusParts(calendar: calendarAccess, interrupted: interruptedCount)
        if overview.next == nil, let closing = overview.closingLine(calendar: calendarAccess) { parts.append(closing) }
        return parts
    }

    private func dayText(_ form: TodayHeaderLogic.DateForm) -> String? {
        switch form {
        case .full: overview.day.formatted(.dateTime.weekday(.wide).day().month(.wide))
        case .short: overview.day.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated))
        case .none: nil
        }
    }

    private func headerRow(parts: [String], form: TodayHeaderLogic.Form, sentence: Bool) -> some View {
        headerRow(parts: parts, date: form.date, hint: form.hint, next: overview.next,
                  shortensTitle: form.shortensTitle, sentence: sentence)
    }

    private func headerRow(parts: [String], date: TodayHeaderLogic.DateForm, hint: TodayHeaderLogic.Hint,
                           next: TodayNextLine?, shortensTitle: Bool, sentence: Bool) -> some View {
        let showsControls = !overview.isEmpty
        let showsFinished = showsControls && !foldedShown && finishedGroup.showsDisclosure
        // Folded, the Command-T words stand in the Join tooltip instead of the header.
        let showsHint = showsControls && !foldedShown && hint != .none
            && TodayFinishedGroupLogic.showsNextMeetingHint(upcomingCount: overview.upcomingCount)
        let day = TodayTimelineLayout.layout(
            overview: overview, now: now, recordingID: recordingID,
            viewportWidth: stripViewportWidth, rows: effectiveStop.storedRows ?? 1,
            idealWidth: { idealWidth(for: $0) }, hasAction: { showsCardAction($0) })
        let width = TodayHeaderLogic.rowWidth(
            date: dayText(date), parts: parts,
            finished: showsFinished ? finishedGroup.disclosureLabel : nil,
            showsArrows: showsControls && !foldedShown && timelineScrolls(day),
            shortcut: showsHint ? MeetingsBottomEdge.todayShortcut.label : nil,
            hintWords: showsHint && hint == .words
                ? TodayFinishedGroupLogic.commandTitle(joins: joinsNext).lowercased() : nil,
            showsFold: showsControls && onToggleFold != nil,
            next: next, shortensTitle: shortensTitle,
            calendar: onOpenCalendar == nil ? .none : showsNextGroup ? .glyph : .words)
            + (sentence ? TodayHeaderLogic.textWidth(MeetingsCopy.TodayOverview.selectSentence, size: 12)
                + TodayHeaderLogic.spacing : 0)
            + (showsNextGroup ? nextGroupWidth : 0)
        return HStack(spacing: 0) {
            headerText(parts, date: date, next: next, shortensTitle: shortensTitle)
                .layoutPriority(1)
            Spacer(minLength: rem(TodayHeaderLogic.wordsGap))
            HStack(spacing: MeetingsTodayOverviewMetrics.headerSpacing) {
                calendarButton
                if showsControls {
                    if sentence {
                        Text(MeetingsCopy.TodayOverview.selectSentence)
                            .font(TranscriberTheme.caption())
                            .foregroundStyle(TranscriberTheme.textTertiary)
                            .lineLimit(1)
                            .fixedSize()
                    }
                    if showsFinished { finishedDisclosure }
                    if !foldedShown { stripArrows }
                    if showsNextGroup { headerNextGroup.layoutPriority(1) }
                    if showsHint { nextMeetingHint(showsWords: hint == .words) }
                    foldButton
                }
            }
        }
        .frame(idealWidth: rem(width), maxWidth: .infinity, alignment: .leading)
    }

    private func headerText(_ parts: [String], date: TodayHeaderLogic.DateForm, next: TodayNextLine? = nil,
                            shortensTitle: Bool = false) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: MeetingsTodayOverviewMetrics.headerSpacing) {
            Text(MeetingsCopy.Shared.today)
                .font(TranscriberTheme.headline())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .accessibilityAddTraits(.isHeader)
                .fixedSize()
            if let day = dayText(date) {
                Text(day)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .fixedSize(horizontal: true, vertical: false)
                    .accessibilityLabel(dayText(.full) ?? day)
            }
            if let next {
                nextMeetingLine(parts, next, shortensTitle: shortensTitle)
            } else if !parts.isEmpty {
                Text(parts.joined(separator: " · "))
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .fixedSize(horizontal: true, vertical: false)
            }
        }
    }

    /// The next meeting after the counts, as one line to read and to hear. Only the name gives way,
    /// with its tail, so the day and the time always read whole.
    private func nextMeetingLine(_ parts: [String], _ next: TodayNextLine, shortensTitle: Bool) -> some View {
        let lead = TodayHeaderLogic.nextLead(parts)
        return HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text(lead + next.words)
                .lineLimit(1)
                .truncationMode(.tail)
                .fixedSize(horizontal: !shortensTitle, vertical: false)
            Text(next.time)
                .fixedSize(horizontal: true, vertical: false)
        }
        .font(TranscriberTheme.caption())
        .foregroundStyle(TranscriberTheme.textSecondary)
        .help(next.line)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(lead + next.line)
    }

    @ViewBuilder
    private func nextMeetingHint(showsWords: Bool) -> some View {
        if TodayFinishedGroupLogic.showsNextMeetingHint(upcomingCount: overview.upcomingCount) {
            nextMeetingControl(showsWords: showsWords)
        }
    }

    @ViewBuilder
    private func nextMeetingControl(showsWords: Bool) -> some View {
        let title = TodayFinishedGroupLogic.commandTitle(joins: joinsNext)
        let content = HStack(spacing: TranscriberTheme.spacing6) {
            TranscriberShortcutHint(shortcut: MeetingsBottomEdge.todayShortcut)
            if showsWords {
                Text(title.lowercased())
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .lineLimit(1)
            }
        }
        if let onNextMeeting {
            Button(action: onNextMeeting) {
                content
                    .padding(.horizontal, TranscriberTheme.spacing4)
                    .frame(height: rem(TranscriberBrowserMetrics.control))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.transcriber(.quiet, shape: .rounded(TranscriberTheme.cornerSmall)))
            .fixedSize()
            .help(title)
            .accessibilityLabel(title.lowercased())
        } else {
            content
                .fixedSize()
                .help(title)
        }
    }

    /// The Calendar button of the header, first among the header controls. It stays while the
    /// header shortens its words, and the width forms above count it. Beside the next meeting
    /// and its button it is the glyph alone, so the date and the counts keep their room.
    @ViewBuilder
    private var calendarButton: some View {
        if let onOpenCalendar {
            Button(action: onOpenCalendar) {
                HStack(spacing: TranscriberTheme.spacing6) {
                    TranscriberIcon(.calendarBlank, size: TranscriberTheme.glyphSmall)
                        .foregroundStyle(TranscriberTheme.textTertiary)
                    if !showsNextGroup {
                        Text(MeetingsCopy.Shared.calendar)
                            .font(TranscriberTheme.captionMedium())
                            .foregroundStyle(TranscriberTheme.textSecondary)
                            .lineLimit(1)
                    }
                }
                .padding(.horizontal, TranscriberTheme.spacing4)
                .frame(height: rem(TranscriberBrowserMetrics.control))
                .contentShape(Rectangle())
            }
            .fixedSize()
            .buttonStyle(.transcriber(.quiet, shape: .rounded(TranscriberTheme.cornerSmall)))
            .help(MeetingsCopy.TodayOverview.calendarHelp(SidebarShortcuts.calendar.label))
            .accessibilityLabel(MeetingsCopy.Shared.calendar)
            .accessibilityIdentifier("meetings.today.calendar")
        }
    }

    // MARK: ONE ROW GROUP

    /// The first meeting still to come, which takes the brighter edge.
    private var nextCardID: TodayCardID? {
        overview.cards.first { $0.kind == .upcoming }?.id
    }

    private var nextCard: TodayCard? {
        overview.cards.first { $0.kind == .upcoming }
    }

    /// The card of the meeting that records, whose Stop the one row header carries.
    private var liveCard: TodayCard? {
        TodayFinishedGroupLogic.recordingCard(in: overview.cards, recordingID: recordingID)
    }

    /// Whether the one row or folded header carries the next meeting or the live Stop at its right.
    private var showsNextGroup: Bool {
        (effectiveStop == .oneRow || effectiveStop == .folded) && !overview.isEmpty
            && (liveCard != nil || nextCard != nil)
    }

    /// The width the next group asks for in plain points, so the header forms measure it whole.
    private var nextGroupWidth: CGFloat {
        if effectiveStop == .folded, let nextCard, let row = rowAction(nextCard), row.action != .none {
            let title = min(TodayHeaderLogic.textWidth(nextCard.title, size: 12, weight: .medium),
                            MeetingsTodayOverviewMetrics.nextGroupTitleMaximum)
            let time = foldedNextTime(nextCard)
            // Every part stands at its measured width with one gap before each part after the
            // first, the button insets over its word and one gap after it to the fold caret,
            // so the measure asks for the room the row takes.
            var width = TodayHeaderLogic.textWidth(MeetingsCopy.TodayOverview.next, size: 12)
                + TodayHeaderLogic.spacing
                + title
                + TodayHeaderLogic.spacing
                + TodayHeaderLogic.textWidth(time, size: 12)
            if foldedCaptureMode != nil {
                width += TodayHeaderLogic.spacing + MeetingsTodayOverviewMetrics.foldedGlyphMenuWidth
            }
            if foldedModels != nil {
                width += TodayHeaderLogic.spacing + MeetingsTodayOverviewMetrics.foldedGlyphMenuWidth
            }
            return width + TodayHeaderLogic.spacing
                + TodayHeaderLogic.textWidth(row.stripLabel, size: 12, weight: .medium)
                + 2 * TranscriberControlSize.regular.sidePadding
                + TodayHeaderLogic.spacing
        }
        if let liveCard {
            return TodayHeaderLogic.textWidth(MeetingsCopy.TodayOverview.stop, size: 12, weight: .medium)
                + MeetingsTodayOverviewMetrics.nextGroupSlack
        }
        guard let nextCard, let row = rowAction(nextCard), row.action != .none else { return 0 }
        let title = min(TodayHeaderLogic.textWidth(nextCard.title, size: 12, weight: .medium),
                        MeetingsTodayOverviewMetrics.nextGroupTitleMaximum)
        let until = MeetingBrowserLogic.timeUntilLabel(start: nextCard.start, end: nextCard.end, now: now) ?? ""
        return TodayHeaderLogic.textWidth(MeetingsCopy.TodayOverview.next, size: 12)
            + TodayHeaderLogic.spacing
            + title
            + TodayHeaderLogic.textWidth(until, size: 12)
            + TodayHeaderLogic.textWidth(row.stripLabel, size: 12, weight: .medium)
            + MeetingsTodayOverviewMetrics.nextGroupSlack
    }

    /// The folded header's time for the next meeting: its start and the wait together, such
    /// as "14:00, in 25 min", where the one row header reads the wait alone.
    private func foldedNextTime(_ card: TodayCard) -> String {
        let start = card.start.formatted(date: .omitted, time: .shortened)
        guard let until = MeetingBrowserLogic.timeUntilLabel(start: card.start, end: card.end, now: now)
        else { return start }
        return "\(start), \(until)"
    }

    /// In one row and folded, the next meeting with its Join or the live Stop stands in the
    /// header, since the cards give their trailing edge up to the next start. Folded keeps
    /// the next meeting even while one records, with the reason in its title tooltip, and
    /// carries the capture mode and model glyph menus directly before Join.
    @ViewBuilder
    private var headerNextGroup: some View {
        if effectiveStop == .folded, let nextCard, let row = rowAction(nextCard), row.action != .none {
            foldedNextGroup(nextCard, row)
        } else if let liveCard {
            let row = rowAction(liveCard)
            Button {
                if let row { onRunRowAction(liveCard, row) }
            } label: {
                TranscriberButtonLabel(MeetingsCopy.TodayOverview.stop, leading: .stop)
            }
            .buttonStyle(.transcriber(.primary, size: .regular))
            .help(row?.helpText ?? MeetingsCopy.TodayOverview.stopRecording)
            .accessibilityLabel(MeetingsCopy.TodayOverview.stopRecording)
            .disabled(row?.action != .stop)
            .fixedSize(horizontal: true, vertical: false)
        } else if let nextCard, let row = rowAction(nextCard), row.action != .none {
            HStack(spacing: MeetingsTodayOverviewMetrics.headerSpacing) {
                Text(MeetingsCopy.TodayOverview.next)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .lineLimit(1)
                    .fixedSize()
                nextTitle(nextCard.title, help: nextCard.title)
                if let until = MeetingBrowserLogic.timeUntilLabel(start: nextCard.start, end: nextCard.end, now: now) {
                    Text(until)
                        .font(TranscriberTheme.caption())
                        .monospacedDigit()
                        .foregroundStyle(TranscriberTheme.upcoming)
                        .lineLimit(1)
                        .fixedSize()
                }
                headerJoinButton(nextCard, row)
            }
        }
    }

    /// The folded header group: Next, its title, its start and wait together, the capture
    /// mode and model glyph menus, then Join. The title tooltip holds the full range and
    /// the reason joining opens the call without transcription while a meeting records.
    private func foldedNextGroup(_ card: TodayCard, _ row: TodayCardRowAction) -> some View {
        let range = MeetingsCopy.TodayOverview.timeRange(
            card.start.formatted(date: .omitted, time: .shortened),
            card.end.formatted(date: .omitted, time: .shortened))
        let titleHelp = foldedExplanation.map { "\(range). \($0)" } ?? range
        return HStack(spacing: MeetingsTodayOverviewMetrics.headerSpacing) {
            Text(MeetingsCopy.TodayOverview.next)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .lineLimit(1)
                .fixedSize()
            nextTitle(card.title, help: titleHelp)
            Text(foldedNextTime(card))
                .font(TranscriberTheme.caption())
                .monospacedDigit()
                .foregroundStyle(TranscriberTheme.textSecondary)
                .lineLimit(1)
                .fixedSize()
                .help(titleHelp)
            foldedCaptureMenu(card)
            foldedModelMenu
            headerJoinButton(card, row)
        }
        .transcriberItemContextMenu(
            itemID: Self.menuItemID(card.id),
            title: card.title,
            sections: menuSections(card),
            isEnabled: !menuSections(card).isEmpty,
            cornerRadius: TranscriberTheme.cornerMedium,
            onSelect: { onMenuSelect(card) },
            onClose: onMenuClose
        )
    }

    /// The next title at its measured width, so Next, title and time stand together with
    /// one gap each instead of the title spreading into the room a wider title could take.
    private func nextTitle(_ title: String, help: String) -> some View {
        let width = min(TodayHeaderLogic.textWidth(title, size: 12, weight: .medium),
                        MeetingsTodayOverviewMetrics.nextGroupTitleMaximum)
        return Text(title)
            .font(TranscriberTheme.captionMedium())
            .foregroundStyle(TranscriberTheme.textPrimary)
            .lineLimit(1)
            .truncationMode(.tail)
            .frame(minWidth: 0, idealWidth: rem(width), maxWidth: rem(width), alignment: .leading)
            .help(help)
    }

    /// The header Join: the short strip word on its face, the full action in words to
    /// VoiceOver and Command-T in its tooltip, since the key joins the next meeting from
    /// anywhere on the page.
    private func headerJoinButton(_ card: TodayCard, _ row: TodayCardRowAction) -> some View {
        Button {
            onRunRowAction(card, row)
        } label: {
            TranscriberButtonLabel(row.stripLabel, leading: .microphone)
        }
        .buttonStyle(.transcriber(.primary, size: .regular))
        .help(MeetingsCopy.TodayOverview.joinCommandHelp(row.label))
        .accessibilityLabel(row.label)
        .fixedSize(horizontal: true, vertical: false)
    }

    /// The folded capture mode as a glyph menu before Join, with its present sections and
    /// its mode in words in the tooltip and to VoiceOver. An event without a call to join
    /// is recorded in the room, so its glyph carries no menu, as the folded line drew it.
    @ViewBuilder
    private func foldedCaptureMenu(_ card: TodayCard) -> some View {
        if let foldedCaptureMode {
            let title = FolderBrowserTodayLine.captureTitle(foldedCaptureMode)
            let glyph = HStack(spacing: TranscriberTheme.spacing6) {
                TranscriberStoredIcon(symbol: MeetingCaptureModeControl.symbol(for: foldedCaptureMode),
                                      size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .accessibilityHidden(true)
                TranscriberIcon(.caretDown, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, TranscriberTheme.spacing10)
            .frame(minHeight: rem(TranscriberControlSize.regular.height))
            .contentShape(Rectangle())
            if FolderBrowserTodayLine.offersCaptureChoice(card), let onSelectFoldedCaptureMode {
                TranscriberMenuTrigger(
                    itemID: "today-folded-capture-mode", title: title,
                    sections: FolderBrowserTodayLine.captureSections(current: foldedCaptureMode,
                                                                     select: onSelectFoldedCaptureMode),
                    keepsSectionTitles: true,
                    help: MeetingsCopy.TodayLine.captureHelp(title)
                ) { glyph.transcriberTriggerChrome(.chip) }
            } else {
                glyph
                    .help(title)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(title)
            }
        }
    }

    /// The folded transcription models as a glyph menu before Join, with its present
    /// sections and both model names in words in the tooltip and to VoiceOver.
    @ViewBuilder
    private var foldedModelMenu: some View {
        if let foldedModels {
            TranscriberMenuTrigger(
                itemID: "today-folded-models",
                title: MeetingModelControl.accessibilityLabel(final: foldedModels.final, live: foldedModels.live),
                sections: foldedModels.sections,
                keepsSectionTitles: true,
                placeholder: MeetingsCopy.TodayOverview.searchModelsPlaceholder,
                width: MeetingModelControlMetrics.panelWidth,
                queryLabel: MeetingsCopy.TodayOverview.searchModels,
                emptyMessage: MeetingsCopy.TodayOverview.noMatchingModels,
                help: MeetingModelControl.help(final: foldedModels.final, live: foldedModels.live),
                variant: .listWithField
            ) {
                HStack(spacing: TranscriberTheme.spacing6) {
                    TranscriberStoredIcon(symbol: foldedModels.final.isHosted || foldedModels.live.isHosted ? "cloud" : "waveform",
                                          size: TranscriberTheme.glyphSmall)
                        .foregroundStyle(TranscriberTheme.textSecondary)
                        .accessibilityHidden(true)
                    TranscriberIcon(.caretDown, size: TranscriberTheme.glyphSmall)
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .accessibilityHidden(true)
                }
                .padding(.horizontal, TranscriberTheme.spacing10)
                .frame(minHeight: rem(TranscriberControlSize.regular.height))
                .contentShape(Rectangle())
                .transcriberTriggerChrome(.chip)
            }
        }
    }

    @ViewBuilder
    private var foldButton: some View {
        if let onToggleFold {
            Button(action: onToggleFold) {
                TranscriberIcon(effectiveStop == .folded ? .caretDown : .caretUp, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .frame(width: rem(TranscriberBrowserMetrics.control), height: rem(TranscriberBrowserMetrics.control))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.transcriber(.quiet, shape: .rounded(TranscriberTheme.cornerSmall)))
            .help(TodayFinishedGroupLogic.foldTitle(isFolded: effectiveStop == .folded))
            .accessibilityLabel(TodayFinishedGroupLogic.foldTitle(isFolded: effectiveStop == .folded))
            .accessibilityIdentifier("meetings.today.fold")
        }
    }

    // MARK: TIMELINE

    /// The width the strip shows itself, before it is measured. A day wider than this scrolls.
    private var stripViewportWidth: CGFloat {
        stripViewport > 0 ? stripViewport : rem(TodayOverviewBand.cardMinimumWidth) * 4
    }

    private func timelineScrolls(_ day: TodayTimelineLayout.Day) -> Bool {
        stripViewport > 0 && day.strip.contentWidth > stripViewport + 1
    }

    /// Whether the strip hides its day on either side at the measured offset.
    private func timelineHides(_ day: TodayTimelineLayout.Day) -> (before: Bool, after: Bool) {
        (TodayStripLogic.hidesBefore(offset: stripOffset),
         TodayStripLogic.hidesAfter(offset: stripOffset, viewport: stripViewport,
                                    content: day.strip.contentWidth))
    }

    /// The width a card wants before the layout clamps it: its title whole, and beside it the
    /// action it carries in two rows.
    private func idealWidth(for card: TodayCard) -> CGFloat {
        let row = showsCardAction(card) ? rowAction(card) : nil
        return rem(TodayStripLogic.cardIdealWidth(
            title: card.title, actionLabel: row?.stripLabel,
            showsGlyph: row?.action == .stop))
    }

    /// Whether a card draws its trailing action on its face. In one row Join and Stop stand in
    /// the header instead, and every card keeps both in its menu and on Return.
    private func showsCardAction(_ card: TodayCard) -> Bool {
        guard effectiveStop == .twoRows, let row = rowAction(card), row.action != .none else { return false }
        switch row.action {
        case .stop: return liveCard?.id == card.id
        case .join, .addToMeetings: return card.id == nextCardID
        case .none: return false
        }
    }

    /// The axis and the strip on one sideways scroll, so the hours and their cards move together.
    private func timeline(_ day: TodayTimelineLayout.Day) -> some View {
        let rows = effectiveStop.storedRows ?? 1
        let stripHeight = rem(rows == 2 ? TodayTimelineMetrics.twoRowStripHeight : TodayTimelineMetrics.cardHeight)
        let axisHeight = rem(TodayTimelineMetrics.axisHeight)
        let stripTop = axisHeight + rem(TodayTimelineMetrics.stopAxisGap)
        return ScrollViewReader { reader in
            ScrollView(.horizontal, showsIndicators: false) {
                ZStack(alignment: .topLeading) {
                    ForEach(Array(day.hours.enumerated()), id: \.offset) { index, hour in
                        let x = day.axisLeading + CGFloat(index) * day.strip.hourWidth
                        Rectangle()
                            .fill(TranscriberTheme.listHairline)
                            .frame(width: TranscriberTheme.hairline, height: stripHeight)
                            .offset(x: x, y: stripTop)
                            .allowsHitTesting(false)
                        // An hour the time of now presses against leaves its label, so the
                        // time of now keeps clear room beside its line.
                        if !day.hiddenHourIndices.contains(index) {
                            hourLabel(hour, at: x, contentWidth: day.strip.contentWidth)
                        }
                    }
                    Rectangle()
                        .fill(TranscriberTheme.recording)
                        .frame(width: TranscriberTheme.hairline, height: stripHeight)
                        .offset(x: day.nowX - TranscriberTheme.hairline / 2, y: stripTop)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                    nowLabel(day)
                    // Cards and controls are drawn with offsets, which a scroll does not follow,
                    // so each place the strip scrolls to has an anchor of its own.
                    ScrollPlaceAnchor(id: Self.nowAnchor, axis: .horizontal, place: day.nowX)
                    // The opening offset itself, so the opening settle scrolls to a place
                    // in the content instead of aiming the next card at an edge.
                    ScrollPlaceAnchor(id: Self.openingAnchor, axis: .horizontal, place: openingX(in: day))
                    ForEach(day.strip.frames, id: \.id) { frame in
                        ScrollPlaceAnchor(id: Self.cardAnchor(frame.id), axis: .horizontal, place: frame.x)
                    }
                    ForEach(Array(day.strip.overflows.enumerated()), id: \.offset) { _, overflow in
                        ScrollPlaceAnchor(id: Self.overflowAnchor(overflow.x), axis: .horizontal, place: overflow.x)
                    }
                    ForEach(day.strip.frames, id: \.id) { frame in
                        if let card = overview.cards.first(where: { $0.id == frame.id }) {
                            timelineCard(card, frame: frame, stripTop: stripTop)
                        }
                    }
                    ForEach(Array(day.strip.overflows.enumerated()), id: \.offset) { _, overflow in
                        overflowControl(overflow)
                            .offset(x: overflow.x, y: stripTop)
                    }
                }
                .frame(width: day.strip.contentWidth, height: stripTop + stripHeight, alignment: .topLeading)
                .onGeometryChange(for: CGFloat.self) { -$0.frame(in: .named(Self.stripSpace)).minX } action: { stripOffset = $0 }
            }
            .coordinateSpace(.named(Self.stripSpace))
            .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { stripViewport = $0 }
            .overlay { stripFade(day) }
            .onChange(of: selection, initial: true) { _, _ in settleStrip(day, with: reader) }
            .onChange(of: stripViewport) { _, _ in settleStrip(day, with: reader) }
            // The proxy answers once the scroll view stands laid out, so the opening
            // settle runs again after the appearance, on the standing scroll view.
            .onAppear {
                DispatchQueue.main.async { settleStrip(day, with: reader) }
            }
            .onChange(of: scrollTargetX) { _, x in
                guard let x, let anchor = anchorNear(x: x, in: day) else { return }
                withAnimation(TranscriberMotion.animation(TranscriberMotion.feedback, reduceMotion: reduceMotion)) {
                    reader.scrollTo(anchor, anchor: .leading)
                }
                scrollTargetX = nil
            }
        }
        .frame(height: stripTop + stripHeight)
    }

    private static let nowAnchor = "today-timeline-now"
    private static let openingAnchor = "today-timeline-opening"

    /// The scroll offset that ends the showing strip at the next meeting, so the present
    /// time and that meeting stand in it together. Zero while they already stand together
    /// at the start, or never stand together in one showing.
    private func openingX(in day: TodayTimelineLayout.Day) -> CGFloat {
        guard stripViewport > 0, let next = nextFrame(in: day) else { return 0 }
        let end = next.x + next.width
        guard end - day.nowX <= stripViewport else { return 0 }
        return max(0, end - stripViewport)
    }

    private static func overflowAnchor(_ x: CGFloat) -> String { "today-timeline-overflow-\(Int(x.rounded()))" }

    /// The hour label centred on its gridline. The axis keeps half a label before its first
    /// line and after its last, so no label is pushed off its line at either end.
    private func hourLabel(_ hour: Date, at x: CGFloat, contentWidth: CGFloat) -> some View {
        let labelWidth = rem(MeetingsTodayOverviewMetrics.hourLabelWidth)
        let calendar = Calendar.current
        return Text(MeetingsCopy.TodayOverview.hourLabel(calendar.component(.hour, from: hour)))
            .font(TranscriberTheme.metadata())
            .monospacedDigit()
            .foregroundStyle(TranscriberTheme.textTertiary)
            .lineLimit(1)
            .frame(width: labelWidth, alignment: .center)
            .offset(x: x - labelWidth / 2, y: TranscriberTheme.spacing4)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    /// The time of now in coral over its line, centred on the line as the hour labels are.
    private func nowLabel(_ day: TodayTimelineLayout.Day) -> some View {
        let labelWidth = rem(MeetingsTodayOverviewMetrics.hourLabelWidth)
        let calendar = Calendar.current
        let text = String(format: "%d:%02d", calendar.component(.hour, from: now), calendar.component(.minute, from: now))
        return Text(text)
            .font(TranscriberTheme.metadata())
            .monospacedDigit()
            .foregroundStyle(TranscriberTheme.destructiveText)
            .lineLimit(1)
            .frame(width: labelWidth, alignment: .center)
            .offset(x: day.nowX - labelWidth / 2, y: TranscriberTheme.spacing4)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    /// Brings the selected card, else now, into the strip while it stands outside what shows.
    /// While the selection stands as it stood when the strip opened, a settle keeps the
    /// opening place: where the present time and the next meeting both show. The settles
    /// of one appearance run twice, on the selection and on the measured width, and the
    /// width of the first pass can flatter the day, so the opening place is judged again
    /// on each settle until the selection moves.
    private func settleStrip(_ day: TodayTimelineLayout.Day, with reader: ScrollViewProxy) {
        guard stripViewport > 0 else { return }
        if let preset = stripRenderPreset,
           day.strip.frames.indices.contains(preset.leadingCard) {
            reader.scrollTo(Self.cardAnchor(day.strip.frames[preset.leadingCard].id), anchor: .leading)
            return
        }
        let visible = stripOffset...stripOffset + stripViewport
        let openSelection = stripOpenSelection ?? selection
        if stripOpenSelection == nil { stripOpenSelection = .some(selection) }
        if selection == openSelection, let next = nextFrame(in: day) {
            let nowShows = day.nowX >= visible.lowerBound && day.nowX <= visible.upperBound
            let nextShows = next.x >= visible.lowerBound && next.x + next.width <= visible.upperBound
            if nowShows && nextShows { return }
            if next.x + next.width - day.nowX <= stripViewport {
                reader.scrollTo(Self.openingAnchor, anchor: .leading)
            } else if !nowShows {
                reader.scrollTo(Self.nowAnchor, anchor: .center)
            }
            return
        }
        if let selection, let frame = day.strip.frames.first(where: { $0.id == selection }) {
            if frame.x < visible.lowerBound || frame.x + frame.width > visible.upperBound {
                reader.scrollTo(Self.cardAnchor(selection), anchor: .leading)
            }
            return
        }
        if day.nowX < visible.lowerBound || day.nowX > visible.upperBound {
            reader.scrollTo(Self.nowAnchor, anchor: .center)
        }
    }

    /// The frame of the first meeting that starts after now, among the cards the strip stands.
    private func nextFrame(in day: TodayTimelineLayout.Day) -> TimelineStripFrame<TodayCardID>? {
        day.strip.frames
            .filter { frame in overview.cards.first(where: { $0.id == frame.id })?.start ?? .distantPast > now }
            .min(by: { $0.x < $1.x })
    }

    /// The anchor nearest a scroll offset, among the standing cards, the overflow controls and now.
    private func anchorNear(x: CGFloat, in day: TodayTimelineLayout.Day) -> String? {
        var best: (distance: CGFloat, id: String)?
        func consider(_ at: CGFloat, _ id: String) {
            let distance = abs(at - x)
            if best == nil || distance < best!.distance { best = (distance, id) }
        }
        for frame in day.strip.frames { consider(frame.x, Self.cardAnchor(frame.id)) }
        for overflow in day.strip.overflows { consider(overflow.x, Self.overflowAnchor(overflow.x)) }
        consider(day.nowX, Self.nowAnchor)
        return best?.id
    }

    private static func cardAnchor(_ id: TodayCardID) -> String { "today-timeline-card-\(menuItemID(id))" }

    /// One card on the strip at its frame, with its menu.
    private func timelineCard(_ card: TodayCard, frame: TimelineStripFrame<TodayCardID>, stripTop: CGFloat) -> some View {
        let showAction = showsCardAction(card)
        let row = showAction ? rowAction(card) : nil
        let laneStep = rem(TodayTimelineMetrics.cardHeight + TodayTimelineMetrics.laneGap)
        // The face insets, and the trailing action with the gap before it, leave the second
        // line the room its parts stand whole in.
        var metaWidth = frame.width
            - rem(TranscriberTheme.fixed.spacing8 + TranscriberTheme.fixed.spacing4)
        if let row {
            var actionWidth = TodayStripLogic.cardWidth(holding: row.stripLabel)
            if row.action == .stop {
                actionWidth += TranscriberTheme.fixed.glyphSmall + TranscriberTheme.fixed.spacing6
            }
            metaWidth -= rem(actionWidth + TranscriberTheme.fixed.spacing8)
        }
        return TranscriberEventCard(
            title: card.title,
            meta: metaParts(card, availableWidth: metaWidth),
            barWidth: frame.barWidth,
            barTone: barTone(card),
            tone: eventTone(card),
            isSelected: selection == card.id,
            action: row.map { resolved in
                // The card face carries the word alone, so the title keeps the room beside
                // it. Only the header button carries the glyph of the action it runs.
                TranscriberEventCardAction(label: resolved.stripLabel,
                                           symbol: resolved.action == .stop ? .stop : nil,
                                           help: resolved.helpText) {
                    onRunRowAction(card, resolved)
                }
            },
            accessibilityLabel: spokenCard(card),
            accessibilityActions: spokenActions(card),
            onSelect: { onSelect(card.id) },
            onActivate: { onActivate(card.id) }
        )
        .frame(width: frame.width, height: rem(TodayTimelineMetrics.cardHeight))
        .offset(x: frame.x, y: stripTop + CGFloat(frame.lane) * laneStep)
        .transcriberItemContextMenu(
            itemID: Self.menuItemID(card.id),
            title: card.title,
            sections: menuSections(card),
            isEnabled: !menuSections(card).isEmpty,
            cornerRadius: TranscriberTheme.cornerMedium,
            onSelect: { onMenuSelect(card) },
            onClose: onMenuClose
        )
    }

    /// The "+N" control at a hidden time. Its panel lists each hidden meeting with the
    /// sections of its card, so nothing is hidden that cannot be reached or acted on.
    private func overflowControl(_ overflow: TimelineStripOverflow<TodayCardID>) -> some View {
        let sections = TodayOverflowLogic.sections(ids: overflow.ids, cards: overview.cards,
                                                   menuSections: menuSections, onSelect: onSelect)
        return TranscriberMenuTrigger(
            itemID: Self.overflowAnchor(overflow.x),
            title: MeetingsCopy.TodayOverview.moreAtTime(overflow.ids.count),
            sections: sections,
            help: MeetingsCopy.TodayOverview.moreAtTime(overflow.ids.count)
        ) {
            Text(MeetingsCopy.Shared.plusCount(overflow.ids.count))
                .font(TranscriberTheme.captionMedium())
                .foregroundStyle(TranscriberTheme.textSecondary)
                .frame(width: rem(MeetingsTodayOverviewMetrics.overflowWidth),
                       height: rem(TodayTimelineMetrics.cardHeight))
                .background(TranscriberTheme.surfacePrimary)
                .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
                .overlay {
                    RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                        .strokeBorder(TranscriberTheme.listBorder, lineWidth: TranscriberTheme.hairline)
                }
        }
        .accessibilityLabel(MeetingsCopy.TodayOverview.moreAtTime(overflow.ids.count))
    }

    /// The second line of a card: its start and length, or its state in the colour of that state.
    /// A clamped card keeps only the parts that stand whole in its width.
    private func metaParts(_ card: TodayCard,
                           availableWidth: CGFloat) -> [TranscriberEventCardMetaPart] {
        let start = card.start.formatted(date: .omitted, time: .shortened)
        var parts = [TranscriberEventCardMetaPart(text: start, tone: .tertiary)]
        func add(_ text: String, _ tone: TranscriberEventCardMetaTone) {
            parts.append(TranscriberEventCardMetaPart(text: "·", tone: .tertiary))
            parts.append(TranscriberEventCardMetaPart(text: text, tone: tone))
        }
        switch card.kind {
        case .live:
            if isInterrupted(card) {
                if let duration = MeetingsListFormatting.shortDuration(card.storedLength) { add(duration, .secondary) }
                add(MeetingsCopy.TodayOverview.interrupted, .warning)
            } else if isPaused, liveCard?.id == card.id {
                add(TranscriberRecordingBarLogic.pausedLabel, .warning)
                if let clock = liveClock(card) { add(clock, .secondary) }
            } else if let clock = liveClock(card) {
                add(MeetingsCopy.TodayOverview.liveTime(clock), .live)
            }
        case .upcoming:
            if card.id == nextCardID,
               let until = MeetingBrowserLogic.timeUntilLabel(start: card.start, end: card.end, now: now) {
                add(until, .upcoming)
            } else if let duration = MeetingsListFormatting.shortDuration(card.end.timeIntervalSince(card.start)) {
                add(duration, .secondary)
            }
        case .recorded(let status):
            switch status {
            case .processing: add(MeetingsCopy.TodayOverview.processing, .warning)
            case .failed: add(MeetingsCopy.TodayOverview.failed, .live)
            case .completed, .noteOnly, .recording:
                if let duration = MeetingsListFormatting.shortDuration(card.end.timeIntervalSince(card.start)) {
                    add(duration, .secondary)
                }
            }
        }
        return TodayStripLogic.fittingMeta(parts, availableWidth: availableWidth)
    }

    private func isInterrupted(_ card: TodayCard) -> Bool {
        card.kind == .live && liveCard?.id != card.id
    }

    private func eventTone(_ card: TodayCard) -> TranscriberEventCardTone {
        switch card.kind {
        case .recorded: return .recorded
        case .upcoming: return .upcoming
        case .live: return isInterrupted(card) ? .recorded : .live
        }
    }

    private func barTone(_ card: TodayCard) -> TranscriberEventCardBarTone {
        switch card.kind {
        case .upcoming: return .upcoming
        case .live: return isInterrupted(card) ? .warning : .live
        case .recorded: return .neutral
        }
    }

    /// The row action a card may run now, for its spoken action and its overflow row. A recorded
    /// card has none, and a Stop needs the meeting that records.
    private func spokenRowAction(_ card: TodayCard) -> TodayCardRowAction? {
        guard let row = rowAction(card), row.action != .none else { return nil }
        if row.action == .stop, liveCard?.id != card.id { return nil }
        return row
    }

    private func spokenCard(_ card: TodayCard) -> String {
        var parts = [card.title, spokenTime(card),
                     isInterrupted(card) ? MeetingsCopy.TodayOverview.interrupted
                         : (isPaused && liveCard?.id == card.id)
                         ? TranscriberRecordingBarLogic.pausedLabel : card.statusLabel]
        if let capture = shownCaptureMode(card) { parts.append(capture.mode.label) }
        return parts.joined(separator: ", ")
    }

    private func shownCaptureMode(_ card: TodayCard) -> TodayCardCaptureMode? {
        isInterrupted(card) ? nil : captureMode(card)
    }

    private func spokenActions(_ card: TodayCard) -> [TranscriberEventCardAccessibilityAction] {
        var actions: [TranscriberEventCardAccessibilityAction] = []
        if let row = spokenRowAction(card) {
            actions.append(TranscriberEventCardAccessibilityAction(title: row.accessibilityName) {
                onRunRowAction(card, row)
            })
        }
        if let capture = shownCaptureMode(card), !capture.isSwitching {
            actions.append(TranscriberEventCardAccessibilityAction(
                title: MeetingCaptureModeControl.switchTitle(from: capture.mode)) {
                onSetCaptureMode(card, capture.mode.toggled)
            })
        }
        return actions
    }

    private func liveClock(_ card: TodayCard) -> String? {
        let paused = isPaused && liveCard?.id == card.id
        return TodayLiveClockLogic.clock(recorded: recordedTime, start: card.start, now: now, isPaused: paused)
    }

    /// What VoiceOver reads for a card's time, with the countdown for an upcoming one.
    private func spokenTime(_ card: TodayCard) -> String {
        let time = timeText(card)
        guard card.kind == .upcoming,
              let until = MeetingBrowserLogic.timeUntilLabel(start: card.start, end: card.end, now: now) else { return time }
        return "\(time), \(until)"
    }

    private func timeText(_ card: TodayCard) -> String {
        let start = card.start.formatted(date: .omitted, time: .shortened)
        switch card.kind {
        case .upcoming:
            return MeetingsCopy.TodayOverview.timeRange(
                start, card.end.formatted(date: .omitted, time: .shortened))
        case .live:
            if isInterrupted(card) { return Self.timeText(start, length: card.storedLength) }
            guard let clock = liveClock(card) else { return start }
            let paused = isPaused && liveCard?.id == card.id
            return paused ? MeetingsCopy.TodayOverview.pausedTime(start, clock)
                : MeetingsCopy.TodayOverview.liveClockTime(start, clock)
        case .recorded:
            return Self.timeText(start, length: card.end.timeIntervalSince(card.start))
        }
    }

    /// The start and the length, or the start alone for a meeting with no recorded second.
    private static func timeText(_ start: String, length: TimeInterval) -> String {
        guard let duration = MeetingsListFormatting.shortDuration(length) else { return start }
        return MeetingsCopy.TodayOverview.recordedTime(start, duration)
    }

    // MARK: STRIP ARROWS

    /// The two ways along the strip while part of the day is out of sight.
    @ViewBuilder
    private var stripArrows: some View {
        let day = TodayTimelineLayout.layout(
            overview: overview, now: now, recordingID: recordingID,
            viewportWidth: stripViewportWidth, rows: effectiveStop.storedRows ?? 1,
            idealWidth: { idealWidth(for: $0) }, hasAction: { showsCardAction($0) })
        if timelineScrolls(day) {
            let hidden = timelineHides(day)
            HStack(spacing: 0) {
                stripArrow(.caretLeft, title: MeetingsCopy.TodayOverview.earlierHours,
                           isEnabled: hidden.before, forward: false, day: day)
                stripArrow(.caretRight, title: MeetingsCopy.TodayOverview.laterHours,
                           isEnabled: hidden.after, forward: true, day: day)
            }
        }
    }

    private func stripArrow(_ icon: TranscriberPhosphorName, title: String, isEnabled: Bool,
                            forward: Bool, day: TodayTimelineLayout.Day) -> some View {
        Button {
            scrollTargetX = TimelineStripLogic.scrollTarget(
                offset: stripOffset, viewport: stripViewport, content: day.strip.contentWidth, forward: forward)
        } label: {
            TranscriberIcon(icon, size: TranscriberTheme.glyphSmall)
                .foregroundStyle(isEnabled ? TranscriberTheme.textSecondary : TranscriberTheme.textTertiary)
                .frame(width: rem(TranscriberBrowserMetrics.control), height: rem(TranscriberBrowserMetrics.control))
                .contentShape(Rectangle())
        }
        .buttonStyle(.transcriber(.quiet, shape: .rounded(TranscriberTheme.cornerSmall), disabledPlate: false))
        .disabled(!isEnabled)
        .help(title)
        .accessibilityLabel(title)
    }

    /// The soft edge of the strip on each side that hides the day, laid over the viewport and
    /// taking no clicks.
    private func stripFade(_ day: TodayTimelineLayout.Day) -> some View {
        let hidden = timelineHides(day)
        let ground = TranscriberTheme.backgroundBase
        return HStack(spacing: 0) {
            LinearGradient(colors: [hidden.before ? ground : .clear, .clear], startPoint: .leading, endPoint: .trailing)
                .frame(width: TranscriberTheme.spacing12)
            Spacer(minLength: 0)
            LinearGradient(colors: [.clear, hidden.after ? ground : .clear], startPoint: .leading, endPoint: .trailing)
                .frame(width: TranscriberTheme.spacing24)
        }
        .allowsHitTesting(false)
    }

    // MARK: FINISHED

    /// The open finished rows below the strip, with the quiet line that points at the list below.
    private var finishedSection: some View {
        VStack(alignment: .leading, spacing: MeetingsTodayOverviewMetrics.finishedSectionSpacing) {
            if isFinishedExpanded {
                fittedFinishedRows
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { finishedShownHeight = $0 }
                // These are list rows, so their plates stand where the plates of the list below
                // stand: no wider than the list and centred with it.
                .frame(maxWidth: MeetingsTodayOverviewMetrics.finishedColumnWidth, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // The plates reach past the band's own inset, to where the list draws its plates.
        .padding(.horizontal, -MeetingsTodayOverviewMetrics.finishedRowOutset)
        .animation(TranscriberMotion.animation(TranscriberMotion.feedback, reduceMotion: reduceMotion), value: isFinishedExpanded)
    }

    /// The open finished rows. Where the band has no room for all of them they scroll, resting on
    /// whole rows over "More below", and the row the keys stand on stays in sight.
    @ViewBuilder
    private var fittedFinishedRows: some View {
        if let height = finishedRowsCap {
            ScrollViewReader { reader in
                SidebarFadingScroll(surface: TranscriberTheme.backgroundBase,
                                    cue: .words(leadingInset: Self.finishedTitleInset),
                                    keepsSystemScroller: true) {
                    finishedRows
                }
                .frame(height: height)
                .onChange(of: selection, initial: true) { _, id in
                    if let id, finishedGroup.expandedRows.contains(where: { $0.id == id }) { reader.scrollTo(id) }
                }
            }
        } else {
            finishedRows
        }
    }

    /// The height the finished rows are held to, nil where they all fit.
    private var finishedRowsCap: CGFloat? {
        guard let maximumHeight, finishedContentHeight > 0, finishedShownHeight > 0 else { return nil }
        let room = maximumHeight - (bandHeight - finishedShownHeight)
        guard finishedContentHeight > room + 0.5 else { return nil }
        return TodayBandLayout.finishedRowsHeight(
            content: finishedContentHeight, room: room, row: rem(TranscriberListMetrics.rowHeight),
            gap: MeetingsTodayOverviewMetrics.finishedSectionSpacing, cue: TranscriberTheme.spacing24)
    }

    /// A row draws only where it stands whole, which outside a scroll view is always.
    private var finishedRows: some View {
        VStack(alignment: .leading, spacing: MeetingsTodayOverviewMetrics.finishedSectionSpacing) {
            ForEach(finishedGroup.expandedRows) { card in
                TranscriberListRow(
                    icon: TodayFinishedGroupLogic.rowIcon(for: card),
                    title: card.title,
                    accessories: TodayFinishedGroupLogic.rowAccessories(for: card),
                    isSelected: selection == card.id,
                    accessibilityHint: MeetingsCopy.TodayOverview.openMeeting,
                    onSelect: { onSelect(card.id) },
                    onActivate: { onActivate(card.id) }
                )
                .accessibilityLabel(TodayFinishedGroupLogic.rowAccessibilityLabel(for: card))
                .modifier(SidebarWholeRow())
                .id(card.id)
            }
            if let overflow = finishedGroup.overflowLine {
                Text(overflow)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .padding(.leading, Self.finishedTitleInset)
                    .padding(.trailing, MeetingsTodayOverviewMetrics.overflowTrailingInset)
                    .padding(.top, MeetingsTodayOverviewMetrics.overflowTopInset)
                    .accessibilityLabel(overflow)
                    .modifier(SidebarWholeRow())
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { finishedContentHeight = $0 }
    }

    private var finishedDisclosure: some View {
        Button(action: onToggleFinished) {
            HStack(spacing: MeetingsTodayOverviewMetrics.finishedDisclosureSpacing) {
                TranscriberIcon(.caretRight, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .rotationEffect(.degrees(isFinishedExpanded ? 90 : 0))
                    .frame(width: MeetingsTodayOverviewMetrics.disclosureIconBox,
                           height: MeetingsTodayOverviewMetrics.disclosureIconBox)
                Text(finishedGroup.disclosureLabel)
                    .font(TranscriberTheme.captionMedium())
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
            .padding(.horizontal, TranscriberTheme.spacing4)
            .fixedSize(horizontal: true, vertical: false)
            .frame(minHeight: rem(TranscriberBrowserMetrics.control), alignment: .leading)
            .background(TranscriberSelectionPlate(isSelected: isFinishedDisclosureSelected, radius: MeetingsTodayOverviewMetrics.disclosureCorner))
            .contentShape(Rectangle())
        }
        .buttonStyle(.transcriber(.quiet, shape: .rounded(MeetingsTodayOverviewMetrics.disclosureCorner),
                                  compresses: false))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(TodayFinishedGroupLogic.disclosureAccessibilityLabel(finishedCount: finishedGroup.finishedCount))
        .accessibilityValue(TodayFinishedGroupLogic.disclosureAccessibilityValue(isExpanded: isFinishedExpanded))
        .accessibilityHint(TodayFinishedGroupLogic.disclosureAccessibilityHint(isExpanded: isFinishedExpanded))
        .accessibilityAddTraits(isFinishedDisclosureSelected ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction(.default, onToggleFinished)
    }

    /// Where a finished row's title starts: the shared list row's 10 point inset, 15 point icon
    /// and 10 point gap. The disclosure chevron takes the icon's slot, so the "Finished" label,
    /// the row titles and the overflow line start at one left edge.
    private static var finishedTitleInset: CGFloat { rem(TranscriberStep.space10 + 15 + TranscriberStep.space10) }

    /// The registry id of a card, matching the Meetings list's keyboard open path.
    static func menuItemID(_ id: TodayCardID) -> String {
        switch id {
        case .meeting(let id): return "today-meeting-\(id)"
        case .event(let id): return "today-event-\(id)"
        }
    }

    static let maximumColumns = 8
    static let cardMinimumWidth: CGFloat = 136
    /// The narrowest card of the row that scrolls sideways, wide enough for its Stop or Join and
    /// for the time beside the capture mode signs.
    static let stripCardMinimumWidth: CGFloat = 176
    /// The widest a card grows, so a very wide window keeps a meeting a card and not a banner.
    static let cardMaximumWidth: CGFloat = 360
    /// The widest a card holding Join or Stop grows: its title keeps the start of its words
    /// beside the button, and the next start keeps its lane.
    static let actionCardMaximumWidth: CGFloat = 236
    /// A quiet day keeps cards at a fifth of the band while their titles fit it, so one meeting
    /// does not stretch edge to edge.
    static let minimumColumns = 5

    /// The cards a row holds at a band width: as many as keep each card readable. The owner
    /// passes no more than the day has, so a day of five fills one row edge to edge.
    static func columns(forWidth width: CGFloat) -> Int {
        let inner = width - 2 * 16
        let fit = Int(((inner + 8) / (cardMinimumWidth + 8)).rounded(.down))
        return max(1, min(maximumColumns, fit))
    }
}

/// The capture mode a Today card shows, and whether a live switch is still being applied.
struct TodayCardCaptureMode: Equatable {
    var mode: MeetingCaptureMode
    var isSwitching = false
    var notice: String? = nil
}

// MARK: - 6. FORMATTING
enum MeetingsListFormatting {
    /// The length of a recording, "25m" or "1h 05m"; nil for a meeting with no recorded second,
    /// such as a note.
    static func duration(_ seconds: Double) -> String? { recordingLength(seconds) }

    /// The same length in the compact places, so one form reads on every surface.
    static func shortDuration(_ seconds: Double) -> String? { recordingLength(seconds) }
}

// MARK: - 7. MEETINGS TODAY OVERVIEW METRICS
/// Local lengths for the Today band, its cards and the finished section. The theme applies the
/// window zoom when it reads a length.
private enum MeetingsTodayOverviewMetrics {
    static var headerSpacing: CGFloat { rem(TodayHeaderLogic.spacing) }
    static var finishedSectionSpacing: CGFloat { rem(TranscriberStep.space2) }
    static var finishedColumnWidth: CGFloat {
        rem(TranscriberPageGrid.wideColumn - 2 * TranscriberPageGrid.listPlateInset)
    }
    /// How far the finished rows reach past the band's side inset, to the plate edge of the list.
    static var finishedRowOutset: CGFloat { TranscriberTheme.spacing16 - rem(TranscriberPageGrid.listPlateInset) }
    static var overflowTrailingInset: CGFloat { rem(TranscriberStep.space10) }
    static var overflowTopInset: CGFloat { rem(TranscriberStep.space2) }
    static var finishedDisclosureSpacing: CGFloat { rem(TodayHeaderLogic.spacing) }
    static var disclosureIconBox: CGFloat { rem(TodayHeaderLogic.disclosureIconBox) }
    static var disclosureCorner: CGFloat { rem(7) }
    /// The width an hour label takes, centred on its gridline.
    static let hourLabelWidth: CGFloat = TodayTimelineMetrics.hourLabelWidth
    /// The width of the "+N" control at a hidden time.
    static let overflowWidth: CGFloat = TodayTimelineMetrics.overflowControlWidth
    /// The folded glyph menu in plain points: the glyph and its caret, the gap between
    /// them and the side insets of the shared chip label.
    static let foldedGlyphMenuWidth: CGFloat = 2 * 10 + 2 * 14 + 6
    /// The slack the next group measure keeps, so a form that fits on paper also fits drawn.
    static let nextGroupSlack: CGFloat = 64
    /// The widest a next meeting's title grows in the one row header, in plain points.
    static let nextGroupTitleMaximum: CGFloat = 200
}
