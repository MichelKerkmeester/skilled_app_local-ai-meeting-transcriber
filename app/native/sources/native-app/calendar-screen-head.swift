// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Head
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

/// The one head row of the new Calendar page: the month and week at the left, the page's
/// controls at the right. A row too short for all of it gives up words before it cuts one: Ask
/// and Actions fold into one button, then the New event button loses its key cap, then the
/// month takes its short name and the week goes, then the panel button goes. Today keeps its
/// word until the last resort, where its letter keeps the same name and help. The New event
/// word itself stays while it fits beside what remains and gives way to its mark only there.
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

    /// One way the row can stand, widest first. Each step gives something up before anything is
    /// cut: Ask and Actions fold into one button (`folded`), the New event button loses its key
    /// cap (`foldedNoCap`), the month takes its short name and the week goes (`short`), the panel
    /// button and Today's word go (`tight`), the New event word gives way to its mark where it
    /// does not fit (`tightMark`), and the view menu and the arrows go (`tightest`,
    /// `tightestMark`). At the last resort (`tightestLetter`) Today keeps its accessible name and
    /// help but takes its letter, and the side marks stop hanging over the head's edges.
    /// `tightJoin` stands in beside a join button: the Today button and the main action give way,
    /// which their keys and the Actions panel still do, so the view and the arrows stay.
    enum Form: CaseIterable {
        case full, folded, foldedNoCap, short, tight, tightMark, tightJoin, tightest, tightestMark
        case tightestLetter

        var folds: Bool { self != .full }
        var isShort: Bool { self != .full && self != .folded && self != .foldedNoCap }
        var isTightest: Bool { self == .tightest || self == .tightestMark || self == .tightestLetter }
        var showsPanelButton: Bool { self == .full || self == .folded || self == .foldedNoCap || self == .short }
        /// Today keeps its word wherever the row fits it. Only the last resort uses the letter;
        /// the button still reads Today and keeps its help.
        var todayKeepsWord: Bool { self != .tightestLetter }
        /// The main action's label in this form: the word with its key cap, the word alone, or
        /// the mark with its tooltip. The cap gives way before the word, and the word only where
        /// it does not fit.
        var newEventLabel: NewEventLabel {
            switch self {
            case .full, .folded: .wordAndKey
            case .foldedNoCap, .short, .tight, .tightest: .word
            case .tightMark, .tightJoin, .tightestMark, .tightestLetter: .mark
            }
        }
    }

    /// The label of the head's main action in one form of the row.
    enum NewEventLabel { case wordAndKey, word, mark }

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
                       edge: .leading, hangs: form != .tightestLetter, action: onColumn)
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
            if !form.isTightest {
                viewMenu
                if form != .tightJoin { todayButton(form) }
                iconButton(.caretLeft, label: stepLabel(-1)) { onStep(-1) }
                iconButton(.caretRight, label: stepLabel(1)) { onStep(1) }
            } else if join == nil {
                // At the narrowest widths the view and the arrows stand in Actions. Today keeps
                // its word until the last resort, and the main action its word or mark.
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
            TranscriberButtonLabel(form.todayKeepsWord ? CalendarCopy.Shared.today : CalendarScreenCopy.todayLetter)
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

    /// The page's main action: a new event. The word shows with its key cap while both fit,
    /// then alone once the cap has given way, and gives way to the mark with its tooltip only
    /// where the word itself does not fit.
    @ViewBuilder
    private func newEventButton(_ form: Form) -> some View {
        switch form.newEventLabel {
        case .wordAndKey:
            wordButton(CalendarScreenCopy.newEvent, shortcut: TranscriberShortcut("c"), action: onNewEvent)
                .transcriberHelp(CalendarScreenCopy.newEvent)
        case .word:
            wordButton(CalendarScreenCopy.newEvent, shortcut: nil, action: onNewEvent)
                .transcriberHelp(CalendarScreenCopy.newEvent)
        case .mark:
            iconButton(.notePencil, label: CalendarScreenCopy.newEvent, action: onNewEvent)
        }
    }

    /// The first and the last control of the row, one for each side area. They have no fill, so
    /// their marks end on the line the row's inset draws and their padding hangs over it.
    private func sideButton(
        label: String, edge: HorizontalEdge, hangs: Bool = true, action: @escaping () -> Void
    ) -> some View {
        let overhang: Edge.Set = hangs ? (edge == .trailing ? .trailing : .leading) : []
        return Button(action: action) {
            TranscriberIcon(.sidebarSimple, size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.textRow)
                // The panel stands on the right, so its mark is the side nav's mark turned over.
                .scaleEffect(x: edge == .trailing ? -1 : 1)
                .padding(.horizontal, rem(TranscriberControlSize.regular.sidePadding))
                .frame(height: rem(TranscriberControlSize.regular.height))
                .contentShape(Rectangle())
        }
        .buttonStyle(.transcriber(.quiet, size: .regular, hangs: overhang))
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
