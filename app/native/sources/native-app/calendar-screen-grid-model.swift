// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Grid Model
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The rules of the hour grid: which blocks stand on each shown day, in what state and hue, and
// where. The view draws what this decides and holds no rule of its own.
import Foundation
import TranscriberCore

// MARK: - 1. BLOCK
/// One meeting or event of the grid with everything its block can say.
struct CalendarScreenGridBlock: Identifiable, Equatable {
    let id: TodayCardID
    var title: String
    var start: Date
    var end: Date
    var hue: CalendarFolderColour = .rest
    var isPast = false
    var isLive = false
    /// A finished recording stands behind the block.
    var isRecorded = false
    /// Over and recorded: the block reads quiet, by the shared rule the week strip reads.
    /// An event no meeting stands for was never recorded, so it never reads quiet.
    var isQuiet = false
    var isDeclined = false
    var isUnanswered = false
    /// A block that is asked for and not written yet.
    var isActive = false
    /// An event no meeting stands behind: it draws a step quieter and never counts as one.
    var isPlainEvent = false
    /// The block of the standing new draft, whose press keeps the form.
    var isDraft = false
    var event: UnifiedCalendarEvent? = nil
    var meetingID: Int64? = nil
    var attendees: [String] = []
    var folderName: String? = nil
    var summary: String? = nil
    /// The summary is that of the last meeting of the series, not of this one.
    var isLastTime = false
    var openTasks = 0
}

struct CalendarScreenGridPlaced: Identifiable, Equatable {
    let block: CalendarScreenGridBlock
    let place: CalendarBlockPlacement<TodayCardID>

    var id: TodayCardID { block.id }
}

struct CalendarScreenGridDay: Identifiable, Equatable {
    let date: Date
    var blocks: [CalendarScreenGridPlaced]
    var meetingCount: Int
    var seconds: Double

    var id: Date { date }

    /// The count and total time the day head says. A day without meetings says nothing.
    var summary: String? {
        guard meetingCount > 0 else { return nil }
        return CalendarScreenGridCopy.daySummary(
            count: meetingCount, total: CalendarPageModel.durationLabel(seconds: seconds))
    }
}

// MARK: - 2. HUE
/// The hue of the palette nearest to a calendar's own colour. Coral stands for the present
/// moment only, so no calendar takes it.
enum CalendarScreenHue {
    /// Under this share of colour a calendar reads as gray.
    static let leastSaturation = 0.2

    private static let hues: [(CalendarFolderColour, Int)] = [
        (.one, TranscriberPalette.infoBlueHex), (.two, TranscriberPalette.successGreenHex),
        (.three, TranscriberPalette.amberHex), (.five, TranscriberPalette.violetHex),
        (.six, TranscriberPalette.tealHex), (.seven, TranscriberPalette.roseHex),
    ]

    static func nearest(hexString: String?) -> CalendarFolderColour {
        var text = (hexString ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if text.hasPrefix("#") { text.removeFirst() }
        guard text.count == 6, let value = Int(text, radix: 16), let mine = angle(of: value) else { return .rest }
        func distance(_ other: Int) -> Double {
            guard let there = Self.angle(of: other) else { return 360 }
            let gap = abs(there - mine)
            return min(gap, 360 - gap)
        }
        return hues.min { distance($0.1) < distance($1.1) }?.0 ?? .rest
    }

    /// The colour wheel angle of a colour, or nil for a gray one.
    private static func angle(of hex: Int) -> Double? {
        let red = Double((hex >> 16) & 0xFF), green = Double((hex >> 8) & 0xFF), blue = Double(hex & 0xFF)
        let most = max(red, green, blue), spread = most - min(red, green, blue)
        guard most > 0, spread / most >= leastSaturation else { return nil }
        let sixth: Double
        if most == red {
            sixth = (green - blue) / spread
        } else if most == green {
            sixth = (blue - red) / spread + 2
        } else {
            sixth = (red - green) / spread + 4
        }
        return (sixth * 60 + 360).truncatingRemainder(dividingBy: 360)
    }
}

// MARK: - 3. MODEL
enum CalendarScreenGridModel {
    /// The height of one hour in unzoomed points. It never follows the window.
    static let hourHeight: Double = 51
    /// The least height of a block in unzoomed points, which holds one small line of its title.
    static let leastBlockHeight: Double = 17
    static var leastMinutes: Int { Int((leastBlockHeight / hourHeight * 60).rounded(.up)) }
    /// Where a grid opens when the present time needs no other place.
    static let morningMinute = 8 * 60

    /// The minute at the top edge of a grid that opens. It is the morning, unless the shown days
    /// hold today and its present time would then stand outside the view or near its foot.
    static func openingMinute(nowMinute: Int?, visibleMinutes: Int) -> Int {
        var top = morningMinute
        if let nowMinute, nowMinute < top || nowMinute > top + visibleMinutes * 3 / 4 {
            top = nowMinute - visibleMinutes * 2 / 5
        }
        return min(max(top, 0), max(CalendarDayLayout.minutesPerDay - visibleMinutes, 0))
    }

    static func days(
        _ days: [Date], inputs: CalendarPageInputs, now: Date, proposals: [CalendarEditProposal] = [],
        draft: CalendarScreenDraft? = nil, draftHue: CalendarFolderColour? = nil, calendar: Calendar
    ) -> [CalendarScreenGridDay] {
        var blocks = stored(inputs: inputs, now: now, calendar: calendar)
        apply(proposals, to: &blocks)
        // An event under edit keeps the block it has.
        if let draft, draft.original == nil, !draft.event.isAllDay {
            // The draft stands in the hue of the calendar it lands in: the one chosen in the form,
            // else the hue the caller resolved from the same default rule the form's target uses.
            let hue = draftHue ?? draft.target.map { CalendarScreenHue.nearest(hexString: $0.calendar.colorHex) } ?? .rest
            var block = CalendarScreenGridBlock(
                id: .event("draft"), title: name(draft.event.title), start: draft.event.start, end: draft.event.end,
                hue: hue)
            block.isActive = true
            block.isDraft = true
            blocks.append(block)
        }
        let byID = Dictionary(blocks.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let intervals = blocks.map { CalendarInterval(id: $0.id, start: $0.start, end: $0.end) }
        return days.map { day in
            let places = CalendarDayLayout.place(intervals, on: day, leastMinutes: leastMinutes, calendar: calendar)
            // A meeting over several days counts on the day it starts, so a week counts it once.
            // An event no meeting stands behind is not counted as a meeting.
            let counted = blocks.filter {
                !$0.isActive && !$0.isDeclined && !$0.isPlainEvent && calendar.isDate($0.start, inSameDayAs: day)
            }
            return CalendarScreenGridDay(
                date: day,
                blocks: places.compactMap { place in byID[place.id].map { CalendarScreenGridPlaced(block: $0, place: place) } },
                meetingCount: counted.count,
                seconds: counted.reduce(0) { $0 + max($1.end.timeIntervalSince($1.start), 0) })
        }
    }

    // MARK: Sources

    /// The recorded meetings and the events no meeting stands for yet, past ones included.
    private static func stored(inputs: CalendarPageInputs, now: Date, calendar: Calendar) -> [CalendarScreenGridBlock] {
        let events = inputs.events.filter { !$0.isAllDay }
        let allNames = inputs.knownAs.values.reduce(into: Set(events.map(CalendarAnswers.key))) { $0.formUnion($1) }
        var taken = Set<String>()
        var blocks: [CalendarScreenGridBlock] = []
        for meeting in inputs.recorded {
            guard let start = MeetingBrowserLogic.parseDate(meeting.startTime) else { continue }
            let isLive = meeting.status == .recording && start <= now && now.timeIntervalSince(start) < 24 * 3_600
            let length = max(meeting.durationSeconds, 0)
            let copies = events.filter {
                CalendarMeetings.isStored(meeting, for: $0, knownAs: inputs.knownAs[CalendarAnswers.key($0)] ?? [],
                                          among: allNames, at: now, calendar: calendar)
            }
            taken.formUnion(copies.map(CalendarAnswers.key))
            // A meeting being recorded stands to the end its event plans, or to now past it.
            let end = isLive ? max(now, copies.first?.endDate ?? now) : start.addingTimeInterval(length)
            var block = CalendarScreenGridBlock(id: .meeting(meeting.id), title: meeting.title, start: start, end: end)
            block.hue = CalendarScreenHue.nearest(hexString: copies.first?.calendarColorHex)
            block.isLive = isLive
            block.isPast = !isLive && end <= now
            let recorded = !isLive && meeting.status != .noteOnly && length > 0
            block.isRecorded = recorded
            block.isQuiet = CalendarBlockQuietLogic.isQuiet(
                isLive: isLive, status: meeting.status, holdsRecordingOrTranscript: recorded,
                end: end, now: now)
            block.event = copies.first
            block.meetingID = meeting.id
            block.attendees = inputs.attendeesByMeeting[meeting.id] ?? []
            block.folderName = meeting.folderID.flatMap { inputs.folderNamesByID[$0] }
            block.summary = inputs.summariesByMeeting[meeting.id] ?? CalendarPageModel.summary(of: meeting.formattedNotes)
            block.openTasks = openTasks(of: meeting, inputs: inputs)
            blocks.append(block)
        }
        let earlier = inputs.seriesMeetings + inputs.recorded
        for event in events where !taken.contains(CalendarAnswers.key(event)) {
            var block = CalendarScreenGridBlock(
                id: .event(CalendarAnswers.key(event)), title: event.title, start: event.startDate, end: event.endDate)
            block.hue = CalendarScreenHue.nearest(hexString: event.calendarColorHex)
            block.isPast = event.endDate <= now
            block.isDeclined = event.myResponse == .declined
            block.isUnanswered = event.myResponse == .needsAction && !event.isOrganizer
            block.isPlainEvent = CalendarScreenEventRules.isPlain(event, plainKeys: inputs.plainEventKeys)
            block.event = event
            block.attendees = event.attendees.map(\.displayName)
            if let last = CalendarPageModel.lastSeriesMeeting(of: event, in: earlier, knownAs: inputs.knownAs) {
                block.folderName = last.folderID.flatMap { inputs.folderNamesByID[$0] }
                block.summary = inputs.summariesByMeeting[last.id] ?? CalendarPageModel.summary(of: last.formattedNotes)
                block.isLastTime = true
                block.openTasks = openTasks(of: last, inputs: inputs)
            }
            blocks.append(block)
        }
        return blocks
    }

    private static func openTasks(of meeting: MeetingRecord, inputs: CalendarPageInputs) -> Int {
        inputs.openTaskCountsByMeeting[meeting.id] ?? CalendarPageModel.openTasks(of: meeting).count
    }

    private static func name(_ title: String) -> String {
        title.trimmingCharacters(in: .whitespaces).isEmpty ? CalendarScreenGridCopy.newEvent : title
    }

    /// Draws what the gate holds open where it was asked to go. A copy leaves the first block.
    private static func apply(_ proposals: [CalendarEditProposal], to blocks: inout [CalendarScreenGridBlock]) {
        for proposal in proposals {
            guard [.create, .move, .resize, .edit].contains(proposal.kind), let slot = proposal.new else { continue }
            let key = proposal.event.map(CalendarAnswers.key)
            let held = key.flatMap { key in blocks.firstIndex { $0.event.map(CalendarAnswers.key) == key } }
            var block = held.map { blocks[$0] } ?? CalendarScreenGridBlock(
                id: .event("pending"), title: name(proposal.draft?.title ?? proposal.event?.title ?? ""),
                start: slot.start, end: slot.end)
            if let held, !proposal.isCopy { blocks.remove(at: held) }
            // A change to all day leaves the hours, and the strip draws it.
            guard !slot.isAllDay else { continue }
            block = CalendarScreenGridBlock(
                id: .event("pending-\(proposal.id.uuidString)"), title: name(proposal.draft?.title ?? block.title),
                start: slot.start, end: slot.end, hue: block.hue, isActive: true,
                event: proposal.event, meetingID: block.meetingID, attendees: block.attendees,
                folderName: block.folderName)
            blocks.append(block)
        }
    }
}

// MARK: - 4. THE DRAFT'S HUE
@MainActor
extension CalendarScreenContext {
    /// The hue of the calendar the standing new draft lands in: the one chosen in the form, else
    /// the default the column marks, by the same rule the form's target uses, so the block and
    /// the form never disagree about where the event goes.
    var newDraftHue: CalendarFolderColour? {
        guard case .draft(let draft) = model.panelContent, draft.original == nil else { return nil }
        if let chosen = draft.target {
            return CalendarScreenHue.nearest(hexString: chosen.calendar.colorHex)
        }
        let all = CalendarScreenTargets.all(appState: appState, controller: controller)
        let sources = CalendarScreenTargets.sources(appState: appState, controller: controller, store: .standard)
        return CalendarScreenColumnModel.defaultTarget(among: all, sources: sources)
            .map { CalendarScreenHue.nearest(hexString: $0.calendar.colorHex) }
    }
}
