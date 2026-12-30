// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Head
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

/// The one head row of the new Calendar page: the month and week at the left, the page's
/// controls at the right. A row too short for all of it gives up words before it cuts one: Ask
/// and Actions fold into one button, then the month takes its short name and the week goes.
struct CalendarScreenHead: View {
    let title: String
    let shortTitle: String
    /// Nil for a month, which holds many weeks.
    let week: Int?
    let mode: CalendarScreenMode
    /// The day columns the grid has room for, which may be fewer than the view asks.
    let shownDays: Int
    /// The column stands beside the grid or over it.
    let columnShown: Bool
    let panelShown: Bool
    /// The meeting to join from the head, when nothing else on the page offers it.
    var join: Join? = nil
    let onNewEvent: () -> Void
    let onColumn: () -> Void
    let onTitle: () -> Void
    let onAsk: () -> Void
    let onActions: () -> Void
    let onMode: (CalendarScreenMode) -> Void
    let onToday: () -> Void
    let onStep: (Int) -> Void
    let onPanel: () -> Void

    struct Join {
        /// The action and the meeting it joins.
        let help: String
        let run: () -> Void
    }

    enum Form: CaseIterable {
        /// `tight` leaves the panel button to the Actions panel, and `tightest` the view and the
        /// arrows too, so a head of any width keeps every control whole; Today keeps its letter
        /// there and the main action its mark. `tightJoin` stands in for `tight` beside a join
        /// button: the Today button and the main action give way, which their keys and the
        /// Actions panel still do, so the view and the arrows stay.
        case full, folded, short, tight, tightJoin, tightest

        var folds: Bool { self != .full }
        var isShort: Bool { self != .full && self != .folded }
        var showsPanelButton: Bool { self == .full || self == .folded || self == .short }
    }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            ForEach(Form.allCases.filter { join != nil || $0 != .tightJoin }, id: \.self) { row($0) }
        }
        .padding(.horizontal, rem(CalendarScreenLayout.headInset))
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: rem(CalendarScreenLayout.headHeight))
        .background(TranscriberTheme.backgroundBase)
        .transcriberWindowDragArea()
    }

    private func row(_ form: Form) -> some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            sideButton(label: columnShown ? CalendarScreenCopy.hideColumn : CalendarScreenCopy.showColumn,
                       edge: .leading, action: onColumn)
            titleButton(form.isShort ? shortTitle : title)
            if let week, !form.isShort {
                Text(CalendarScreenCopy.week(week))
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .fixedSize()
            }
            Spacer(minLength: TranscriberTheme.spacing12)
            // Beside a join button the main action gives way with Today, so the view and the
            // arrows stay; it stands in Actions and on its key C there.
            if form != .tightJoin { newEventButton(form) }
            if let join {
                wordButton(CalendarCopy.EventEditor.join,
                           shortcut: form.folds ? nil : TranscriberShortcut("t", .command), action: join.run)
                    .transcriberHelp(join.help)
                    .accessibilityLabel(join.help)
            }
            if !form.folds {
                wordButton(CalendarScreenCopy.ask, shortcut: TranscriberShortcut("j", .command), action: onAsk)
                wordButton(CalendarScreenCopy.actions, shortcut: TranscriberShortcut("k", .command), action: onActions)
                Rectangle()
                    .fill(TranscriberTheme.listHairline)
                    .frame(width: TranscriberTheme.hairline, height: rem(CalendarScreenLayout.ruleHeight))
                    .accessibilityHidden(true)
            }
            if form != .tightest {
                viewMenu
                if form != .tightJoin { todayButton(form) }
                iconButton(.caretLeft, label: stepLabel(-1)) { onStep(-1) }
                iconButton(.caretRight, label: stepLabel(1)) { onStep(1) }
            } else if join == nil {
                // At the narrowest width the view and the arrows stand in Actions; Today keeps
                // its letter and the main action its mark, so nothing is only a key.
                todayButton(form)
            }
            if form.folds {
                iconButton(.dotsThree, label: CalendarScreenCopy.actions, tone: .secondary, action: onActions)
            }
            if form.showsPanelButton {
                sideButton(label: panelShown ? CalendarScreenCopy.hidePanel : CalendarScreenCopy.showPanel,
                           edge: .trailing, action: onPanel)
            }
        }
    }

    private func todayButton(_ form: Form) -> some View {
        Button(action: onToday) {
            // The key's letter stands for the word where the word has no room.
            TranscriberButtonLabel(form == .tight || form == .tightest ? CalendarScreenCopy.todayLetter : CalendarCopy.Shared.today)
        }
        .buttonStyle(.transcriber(.secondary, size: .regular))
        .fixedSize()
        .transcriberHelp(CalendarCopy.Page.backToTodayHelp)
        .accessibilityLabel(CalendarCopy.Shared.today)
    }

    private func titleButton(_ text: String) -> some View {
        Button(action: onTitle) {
            Text(text)
                .font(TranscriberTheme.title2Semibold())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .fixedSize()
                .contentShape(Rectangle())
        }
        .buttonStyle(.transcriber(.quiet, compresses: false))
        .transcriberHelp(CalendarCopy.Page.chooseADay)
        .accessibilityLabel(CalendarCopy.Page.chooseADay + ", " + text)
    }

    private func wordButton(_ word: String, shortcut: TranscriberShortcut?, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: TranscriberTheme.spacing6) {
                Text(word)
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                if let shortcut { TranscriberShortcutHint(shortcut: shortcut) }
            }
            .padding(.horizontal, rem(TranscriberControlSize.regular.sidePadding))
            .fixedSize()
        }
        .buttonStyle(.transcriber(.quiet, size: .regular))
        .accessibilityLabel(word)
    }

    /// The page's main action: a new event. A wide head shows the word with its key; a narrower
    /// one gives the word up before anything else is cut and keeps the mark with its tooltip.
    @ViewBuilder
    private func newEventButton(_ form: Form) -> some View {
        if form == .full {
            wordButton(CalendarScreenCopy.newEvent, shortcut: TranscriberShortcut("c"), action: onNewEvent)
                .transcriberHelp(CalendarScreenCopy.newEvent)
        } else {
            iconButton(.notePencil, label: CalendarScreenCopy.newEvent, action: onNewEvent)
        }
    }

    /// The first and the last control of the row, one for each side area. They have no fill, so
    /// their marks end on the line the row's inset draws and their padding hangs over it.
    private func sideButton(label: String, edge: HorizontalEdge, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            TranscriberIcon(.sidebarSimple, size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.textRow)
                // The panel stands on the right, so its mark is the side nav's mark turned over.
                .scaleEffect(x: edge == .trailing ? -1 : 1)
                .padding(.horizontal, rem(TranscriberControlSize.regular.sidePadding))
                .frame(height: rem(TranscriberControlSize.regular.height))
                .contentShape(Rectangle())
        }
        .buttonStyle(.transcriber(.quiet, size: .regular, hangs: edge == .trailing ? .trailing : .leading))
        .transcriberHelp(label)
        .accessibilityLabel(label)
    }

    private func iconButton(
        _ icon: TranscriberPhosphorName, label: String, tone: TranscriberIconButtonStyle.Tone = .quiet,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            TranscriberIcon(icon, size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.textRow)
                .frame(width: rem(TranscriberControlSize.regular.height), height: rem(TranscriberControlSize.regular.height))
                .contentShape(Rectangle())
        }
        .transcriberIconButton(help: label, size: .regular, tone: tone)
        .accessibilityLabel(label)
    }

    private var viewMenu: some View {
        let choices: [(CalendarScreenMode, String, String)] = [
            (.day, CalendarScreenCopy.day, "d"), (.week, CalendarScreenCopy.week, "w"),
            (.month, CalendarScreenCopy.month, "m"),
        ]
        return TranscriberPopUpButton(
            itemID: "calendar-screen-view",
            label: CalendarCopy.Page.view,
            choices: choices.map { choice in
                TranscriberAction(id: choice.1, title: choice.1, symbol: "",
                                  shortcut: TranscriberShortcut(choice.2), shortcutIsMenuOwned: true,
                                  perform: { onMode(choice.0) })
            },
            selectedIndex: choices.firstIndex(where: { $0.0 == mode }),
            closedTitle: Self.viewTitle(mode: mode, shownDays: shownDays),
            onSelect: { onMode(choices[$0].0) })
        .fixedSize()
    }

    /// The closed view menu says what the grid shows. Nil leaves the chosen row's own word.
    static func viewTitle(mode: CalendarScreenMode, shownDays: Int) -> String? {
        if mode != .month, shownDays < mode.wantedDays {
            return shownDays == 1 ? CalendarScreenCopy.day : CalendarScreenCopy.days(shownDays)
        }
        if case .days(let count) = mode { return CalendarScreenCopy.days(count) }
        return nil
    }

    private func stepLabel(_ direction: Int) -> String {
        switch mode {
        case .day, .days: direction < 0 ? CalendarCopy.Page.previousDay : CalendarCopy.Page.nextDay
        case .week: direction < 0 ? CalendarCopy.Page.previousWeek : CalendarCopy.Page.nextWeek
        case .month: direction < 0 ? CalendarCopy.Page.previousMonth : CalendarCopy.Page.nextMonth
        }
    }
}
