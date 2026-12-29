// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Detail Pane
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import TranscriberCore

// MARK: - 1. PANE
/// The pane beside the day and the week for one chosen meeting. It reads in one order in
/// both views: the title with its line of facts, the main action under the facts, the
/// people and the folder written out, what was said and what is open. A line with no data
/// stands absent. The host opens the pane for a chosen meeting and closes it with the
/// cross or Escape.
struct CalendarDetailPaneView: View {
    var meeting: CalendarMeetingPaneData? = nil
    var storedWidth: CGFloat? = nil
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
            }
        }
    }

    // MARK: - 2. MEETING FORM
    private func meetingPane(_ meeting: CalendarMeetingPaneData) -> some View {
        TranscriberDetailPane(
            title: meeting.title,
            facts: meeting.dateLine,
            storedWidth: storedWidth,
            actions: meetingActions(meeting),
            actionsAtTop: true,
            onClose: onClose,
            titleFont: TranscriberTheme.title2Semibold(),
            titleSize: 20,
            content: {
                // The people and the folder stand as one group at the tight row spacing,
                // apart from the sections that follow.
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                    peopleLines(meeting)
                }
                if meeting.isUpcoming {
                    upcomingSections(meeting)
                } else {
                    recordedSections(meeting)
                }
            },
            empty: { EmptyView() })
    }

    /// The people and the folder of the meeting, written out one line each under the
    /// actions. A line with nobody or no folder in it stands absent.
    @ViewBuilder
    private func peopleLines(_ meeting: CalendarMeetingPaneData) -> some View {
        if let names = CalendarPageModel.firstNamesLine(meeting.attendees) {
            labelledLine(.users, names)
        }
        if let folderName = meeting.folderName {
            labelledLine(.folderSimple, folderName)
        }
    }

    private func labelledLine(_ symbol: TranscriberPhosphorName, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing8) {
            TranscriberIcon(symbol, size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.textTertiary)
                .accessibilityHidden(true)
            Text(text)
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textSecondary)
                .transcriberCut(text)
                .transcriberHelp(text)
            Spacer(minLength: 0)
        }
    }

    @ViewBuilder
    private func recordedSections(_ meeting: CalendarMeetingPaneData) -> some View {
        if let summary = meeting.summary {
            TranscriberDetailSection(title: CalendarCopy.DetailPane.summary) {
                Text(summary)
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                    .transcriberHelp(summary)
            }
        }
        if !meeting.tasks.isEmpty {
            TranscriberDetailSection(title: CalendarCopy.DetailPane.openTasks(meeting.tasks.count)) {
                taskRows(meeting.tasks)
            }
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
                    .transcriberHelp(summary)
            }
        }
        if !meeting.tasks.isEmpty {
            TranscriberDetailSection(title: CalendarCopy.DetailPane.openTasks(meeting.tasks.count)) {
                taskRows(meeting.tasks)
            }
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
                    .transcriberHelp(task.isDone ? CalendarCopy.Shared.markNotDone : CalendarCopy.Shared.markDone)
                    .accessibilityLabel(CalendarCopy.Shared.taskToggleLabel(isDone: task.isDone, title: task.title))
                    Text(task.title)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(task.isDone ? TranscriberTheme.textTertiary : TranscriberTheme.textPrimary)
                        .transcriberCut(task.title, lines: 2)
                        .transcriberHelp(task.title)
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
                return [TranscriberDetailPaneAction(title: action.buttonLabel, symbol: .microphone, kind: .secondary) {
                    onJoin(event, action)
                }]
            case .addToMeetings:
                return [TranscriberDetailPaneAction(title: CalendarCopy.DetailPane.addToMeetings, symbol: .plus, kind: .secondary) {
                    onAdd(event)
                }]
            case .openMeeting, .none:
                return []
            }
        }
        guard let meetingID = meeting.meetingID else { return [] }
        // The full words stand beside Play at the pane width, where the short word alone
        // would name a different action than the meeting page offers.
        var actions = [TranscriberDetailPaneAction(title: CalendarCopy.Page.openMeeting, symbol: .arrowSquareOut, kind: .secondary) {
            onOpenMeeting(meetingID)
        }]
        // A recording that is gone earns no Play button, so the head never promises sound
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
}
