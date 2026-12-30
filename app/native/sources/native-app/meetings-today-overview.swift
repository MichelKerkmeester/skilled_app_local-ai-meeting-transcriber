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
    /// True when the app holds a recording or a transcript for the meeting, so an ended block
    /// can read grey while a block that was never recorded keeps its colour.
    var holdsRecordingOrTranscript = false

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
        TodayHeaderLogic.textWidth(title, size: TranscriberStep.text13, weight: .medium) + 2 * TranscriberTheme.fixed.spacing12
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
    static func menuItemID(_ id: TodayCardID) -> String {
        switch id {
        case .meeting(let id): return "today-meeting-\(id)"
        case .event(let id): return "today-event-\(id)"
        }
    }

    static func sections(ids: [TodayCardID], cards: [TodayCard],
                         menuSections: (TodayCard) -> [TranscriberActionSection],
                         onSelect: @escaping (TodayCardID) -> Void) -> [TranscriberActionSection] {
        ids.flatMap { id -> [TranscriberActionSection] in
            guard let card = cards.first(where: { $0.id == id }) else { return [] }
            let prefix = menuItemID(id) + "-"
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
            shortcut: action.shortcut, role: action.role,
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
        var words = [textWidth(MeetingsCopy.Shared.today, size: TranscriberStep.text13, weight: .semibold)]
        if let date { words.append(textWidth(date, size: TranscriberStep.text13)) }
        if let next {
            var name = textWidth(nextLead(parts) + next.words, size: TranscriberStep.text13)
            // A cut name still keeps enough of itself to say which meeting it is.
            if shortensTitle {
                name = min(name, textWidth(MeetingsCopy.TodayOverview.nextPrefix, size: TranscriberStep.text13)
                    + TranscriberListMetrics.leastTitleWidth)
            }
            words.append(name + textWidth(next.time, size: TranscriberStep.text13))
        } else if !parts.isEmpty {
            words.append(textWidth(parts.joined(separator: " · "), size: TranscriberStep.text13))
        }

        var controls: [CGFloat] = []
        let control = TranscriberBrowserMetrics.control
        if let finished {
            // Its side insets, the chevron's box and the label.
            controls.append(2 * 4 + disclosureIconBox + spacing + textWidth(finished, size: TranscriberStep.text13, weight: .semibold))
        }
        if showsArrows { controls.append(2 * control) }
        if let shortcut {
            let cap = max(TranscriberKeyCap.Metrics.inlineMinWidth, textWidth(shortcut, size: TranscriberStep.text11, weight: .medium) + 2 * 5)
            let label = hintWords.map { 6 + textWidth($0, size: TranscriberStep.text13) } ?? 0
            controls.append(2 * 4 + cap + label)
        }
        if showsFold { controls.append(control) }
        if calendar != .none {
            let label = calendar == .words ? 6 + textWidth(MeetingsCopy.Shared.calendar, size: TranscriberStep.text13, weight: .semibold) : 0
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
