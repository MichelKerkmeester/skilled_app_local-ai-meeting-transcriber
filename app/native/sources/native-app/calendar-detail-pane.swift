// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Detail Pane
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import TranscriberCore

// MARK: - 1. PANE
/// The pane beside the week and the month. It reads in one order in both views: the title with
/// its facts, the people, what was said, what is open, and its actions at the foot. The week
/// pane shows the chosen meeting. The month pane shows the chosen day.
struct CalendarDetailPaneView: View {
    var meeting: CalendarMeetingPaneData? = nil
    var day: CalendarDayPaneData? = nil
    var calendar: Calendar = .current
    var playingMeetingID: Int64? = nil
    var onClose: (() -> Void)? = nil
    let onOpenMeeting: (Int64) -> Void
    let onJoin: (UnifiedCalendarEvent, MeetingJoinDefaultAction) -> Void
    let onAdd: (UnifiedCalendarEvent) -> Void
    let onPlay: (CalendarMeetingPaneData) -> Void
    let onToggleTask: (CalendarTaskLine) -> Void

    var body: some View {
        Group {
            if let meeting {
                meetingPane(meeting)
            } else if let day {
                dayPane(day)
            } else {
                // An empty week has no chosen meeting, so the pane says so in place of a title.
                TranscriberDetailPane(
                    title: nil,
                    onClose: onClose,
                    content: { EmptyView() },
                    empty: {
                        Text(CalendarCopy.DetailPane.nothingThisWeek)
                            .font(TranscriberTheme.body())
                            .foregroundStyle(TranscriberTheme.textSecondary)
                            .accessibilityAddTraits(.isHeader)
                    })
            }
        }
    }

    // MARK: - 2. MEETING FORM
    private func meetingPane(_ meeting: CalendarMeetingPaneData) -> some View {
        TranscriberDetailPane(
            title: meeting.title,
            facts: "\(meeting.dateLine)\n\(meeting.stateLine)",
            actions: meetingActions(meeting),
            onClose: onClose,
            titleFont: TranscriberTheme.title2Semibold(),
            titleSize: 20,
            content: {
                if !meeting.attendees.isEmpty {
                    TranscriberDecorativeAvatarStack(names: meeting.attendees)
                }
                if meeting.isUpcoming {
                    upcomingSections(meeting)
                } else {
                    recordedSections(meeting)
                }
            },
            empty: { EmptyView() })
    }

    @ViewBuilder
    private func recordedSections(_ meeting: CalendarMeetingPaneData) -> some View {
        if let summary = meeting.summary {
            TranscriberDetailSection(title: CalendarCopy.DetailPane.summary) {
                Text(summary)
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                    .help(summary)
            }
        }
        if !meeting.tasks.isEmpty {
            TranscriberDetailSection(title: CalendarCopy.DetailPane.openTasks(meeting.tasks.count)) {
                taskRows(meeting.tasks)
            }
        }
        if meeting.summary == nil, meeting.tasks.isEmpty {
            Text(CalendarCopy.Shared.nothingLeftOpen)
                .font(TranscriberTheme.body())
                .foregroundStyle(TranscriberTheme.textSecondary)
        }
    }

    @ViewBuilder
    private func upcomingSections(_ meeting: CalendarMeetingPaneData) -> some View {
        if let summary = meeting.summary {
            TranscriberDetailSection(title: CalendarCopy.DetailPane.lastTime) {
                Text(summary)
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                    .help(summary)
            }
        }
        if !meeting.tasks.isEmpty {
            TranscriberDetailSection(title: CalendarCopy.DetailPane.stillOpenTasks(meeting.tasks.count)) {
                taskRows(meeting.tasks)
            }
        }
        if meeting.summary == nil, meeting.tasks.isEmpty {
            Text(CalendarCopy.DetailPane.nothingFromBefore)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textTertiary)
        }
    }

    private func taskRows(_ tasks: [CalendarTaskLine]) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            ForEach(tasks) { task in
                HStack(alignment: .center, spacing: TranscriberTheme.spacing10) {
                    Button { onToggleTask(task) } label: {
                        NotesTickFace(isOn: task.isDone)
                            .frame(width: rem(CalendarPageMetrics.taskTickSide), height: rem(CalendarPageMetrics.taskTickSide))
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.transcriber(.quiet, shape: .rounded(TranscriberTheme.cornerSmall), compresses: false))
                    .help(task.isDone ? CalendarCopy.Shared.markNotDone : CalendarCopy.Shared.markDone)
                    .accessibilityLabel(CalendarCopy.Shared.taskToggleLabel(isDone: task.isDone, title: task.title))
                    Text(task.title)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(task.isDone ? TranscriberTheme.textTertiary : TranscriberTheme.textPrimary)
                        .lineLimit(2)
                        .truncationMode(.tail)
                        .help(task.title)
                    Spacer(minLength: 0)
                }
            }
        }
    }

    private func meetingActions(_ meeting: CalendarMeetingPaneData) -> [TranscriberDetailPaneAction] {
        if meeting.isUpcoming {
            guard let event = meeting.event else { return [] }
            switch meeting.primary {
            case .join(let action):
                return [TranscriberDetailPaneAction(title: action.buttonLabel, symbol: .microphone, kind: .primary) {
                    onJoin(event, action)
                }]
            case .addToMeetings:
                return [TranscriberDetailPaneAction(title: CalendarCopy.DetailPane.addToMeetings, symbol: .plus, kind: .primary) {
                    onAdd(event)
                }]
            case .openMeeting, .none:
                return []
            }
        }
        guard let meetingID = meeting.meetingID else { return [] }
        // The short title stands beside Play at the side panel width, where the full words do
        // not fit whole. The day cards read Open as well.
        var actions = [TranscriberDetailPaneAction(title: CalendarCopy.DetailPane.open, symbol: .arrowSquareOut, kind: .primary) {
            onOpenMeeting(meetingID)
        }]
        // A recording that is gone earns no Play button, so the foot never promises sound
        // the file cannot give.
        if meeting.recordingPath != nil {
            let playing = playingMeetingID == meetingID
            actions.append(TranscriberDetailPaneAction(
                title: playing ? CalendarCopy.DetailPane.stop : CalendarCopy.DetailPane.play,
                symbol: playing ? .stop : .play,
                kind: .secondary) { onPlay(meeting) })
        }
        return actions
    }

    // MARK: - 3. DAY FORM
    private func dayPane(_ pane: CalendarDayPaneData) -> some View {
        TranscriberDetailPane(
            title: pane.day.formatted(.dateTime.weekday(.wide).day().month(.wide)),
            facts: pane.factsLine.isEmpty ? nil : pane.factsLine,
            actions: dayActions(pane),
            onClose: onClose,
            titleFont: TranscriberTheme.title2Semibold(),
            titleSize: 20,
            content: {
                if pane.isEmpty {
                    Text(CalendarCopy.Shared.nothingOnThisDay)
                        .font(TranscriberTheme.body())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                } else {
                    if !pane.recorded.isEmpty {
                        TranscriberDetailSection(title: CalendarCopy.DetailPane.recorded) {
                            dayRows(pane.recorded)
                        }
                    }
                    if !pane.upcoming.isEmpty {
                        TranscriberDetailSection(title: CalendarCopy.DetailPane.toCome) {
                            dayRows(pane.upcoming)
                        }
                    }
                }
            },
            empty: { EmptyView() })
    }

    private func dayRows(_ rows: [CalendarPaneRow]) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            ForEach(rows) { row in
                dayRow(row)
            }
        }
    }

    private func dayRow(_ row: CalendarPaneRow) -> some View {
        // One meeting of the day as a card, with the fill and edge the day cards draw. A
        // meeting still to come takes the upcoming wash and leading edge over the fill.
        TranscriberCard(
            style: .inset, inset: TranscriberTheme.spacing8,
            fill: TranscriberTheme.surfacePrimary, border: TranscriberTheme.listBorder,
            accentSheen: row.isUpcoming
                ? LinearGradient(colors: [TranscriberTheme.upcoming.opacity(TranscriberTheme.upcomingWash),
                                          TranscriberTheme.upcoming.opacity(TranscriberTheme.upcomingWash)],
                                 startPoint: .top, endPoint: .bottom)
                : nil) {
            HStack(alignment: .top, spacing: TranscriberTheme.spacing8) {
                Text(CalendarPageModel.clockLabel(row.start, calendar: calendar))
                    .font(TranscriberTheme.metadata())
                    .monospacedDigit()
                    .foregroundStyle(row.isUpcoming ? TranscriberTheme.upcoming : TranscriberTheme.textPrimary)
                    .frame(minWidth: rem(CalendarPageMetrics.blockTimeWidth), alignment: .trailing)
                    .fixedSize(horizontal: true, vertical: false)
                    .lineLimit(1)
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                    Text(row.title)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .help(row.title)
                    HStack(spacing: TranscriberTheme.spacing4) {
                        Text(CalendarPageModel.durationLabel(seconds: row.duration))
                            .font(TranscriberTheme.caption())
                            .foregroundStyle(TranscriberTheme.textTertiary)
                            .lineLimit(1)
                        if let startsIn = row.startsIn {
                            // The soon words shrink to fit beside the faces instead of cutting.
                            Text(CalendarCopy.DetailPane.startsIn(startsIn))
                                .font(TranscriberTheme.caption())
                                .foregroundStyle(TranscriberTheme.upcoming)
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                        }
                        Spacer(minLength: 0)
                        if !row.attendees.isEmpty {
                            TranscriberDecorativeAvatarStack(names: row.attendees)
                                .fixedSize()
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .overlay(alignment: .leading) {
            if row.isUpcoming {
                Rectangle()
                    .fill(TranscriberTheme.upcoming)
                    .frame(width: rem(CalendarPageMetrics.upcomingEdgeWidth))
                    .accessibilityHidden(true)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: TranscriberCardStyle.inset.radius))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(CalendarCopy.DetailPane.rowLabel(
            title: row.title,
            time: CalendarPageModel.clockLabel(row.start, calendar: calendar),
            duration: CalendarPageModel.durationLabel(seconds: row.duration),
            startsIn: row.startsIn))
    }

    private func dayActions(_ pane: CalendarDayPaneData) -> [TranscriberDetailPaneAction] {
        guard let event = pane.nextEvent else { return [] }
        switch pane.nextPrimary {
        case .join(let action):
            return [TranscriberDetailPaneAction(title: action.buttonLabel, symbol: .microphone, kind: .primary) {
                onJoin(event, action)
            }]
        case .addToMeetings:
            return [TranscriberDetailPaneAction(title: CalendarCopy.DetailPane.addToMeetings, symbol: .plus, kind: .primary) {
                onAdd(event)
            }]
        case .openMeeting, .none:
            return []
        }
    }
}
