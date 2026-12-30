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
    let onColumn: () -> Void
    let onTitle: () -> Void
    let onAsk: () -> Void
    let onActions: () -> Void
    let onMode: (CalendarScreenMode) -> Void
    let onToday: () -> Void
    let onStep: (Int) -> Void
    let onPanel: () -> Void

    enum Form: CaseIterable {
        /// `tight` leaves the panel button to the Actions panel, and `tightest` the view and the
        /// arrows too, so a head of any width keeps every control whole.
        case full, folded, short, tight, tightest

        var folds: Bool { self != .full }
        var isShort: Bool { self == .short || self == .tight || self == .tightest }
        var showsPanelButton: Bool { self != .tight && self != .tightest }
    }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            ForEach(Form.allCases, id: \.self) { row($0) }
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
                Button(action: onToday) {
                    // The key's letter stands for the word where the word has no room.
                    TranscriberButtonLabel(form == .tight ? CalendarScreenCopy.todayLetter : CalendarCopy.Shared.today)
                }
                .buttonStyle(.transcriber(.secondary, size: .regular))
                .fixedSize()
                .transcriberHelp(CalendarCopy.Page.backToTodayHelp)
                .accessibilityLabel(CalendarCopy.Shared.today)
                iconButton(.caretLeft, label: stepLabel(-1)) { onStep(-1) }
                iconButton(.caretRight, label: stepLabel(1)) { onStep(1) }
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

    private func wordButton(_ word: String, shortcut: TranscriberShortcut, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: TranscriberTheme.spacing6) {
                Text(word)
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                TranscriberShortcutHint(shortcut: shortcut)
            }
            .padding(.horizontal, rem(TranscriberControlSize.regular.sidePadding))
            .fixedSize()
        }
        .buttonStyle(.transcriber(.quiet, size: .regular))
        .accessibilityLabel(word)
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
