// ───────────────────────────────────────────────────────────────
// MODULE: Components Screen
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
#if DEBUG
import SwiftUI

/// The debug-only Components screen: the live design-system gallery at real hover, zoom and
/// keyboard focus, driven by the same forced-state environment the render sheet uses. It is built
/// only in DEBUG builds and is never part of the normal navigation.
struct ComponentsScreen: View {
    private static let litMark: TranscriberDragMark = {
        let mark = TranscriberDragMark()
        mark.light = .takes("Drop here to move")
        return mark
    }()

    @State private var state: TranscriberForcedInteractionState = .rest

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollView {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing24) {
                    statePicker
                    atoms
                    molecules
                    organisms
                }
                .padding(TranscriberTheme.spacing24)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .background(TranscriberTheme.backgroundBase)
        .environment(\.transcriberForcedInteractionState, state)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                Text("Design system components")
                    .font(TranscriberTheme.title2())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                Text("Debug build only. The state control forces hover, pressed, focus, disabled and selected proof.")
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textRow)
            }
            Spacer()
            TranscriberBadge(text: "DEBUG", tone: .warning)
        }
        .padding(.horizontal, TranscriberTheme.spacing24)
        .padding(.vertical, TranscriberTheme.spacing16)
        .background(TranscriberTheme.backgroundRaised)
        .overlay(alignment: .bottom) { TranscriberDivider(tone: .list) }
    }

    private var statePicker: some View {
        TranscriberSegmentedControl(
            options: [TranscriberForcedInteractionState.rest, .hover, .pressed, .focused, .disabled, .selected],
            selection: $state,
            accessibilityLabel: "Forced interaction state",
            size: .compact,
            title: { name(for: $0) }
        )
    }

    private func name(for state: TranscriberForcedInteractionState) -> String {
        switch state {
        case .rest: return "Rest"
        case .hover: return "Hover"
        case .pressed: return "Pressed"
        case .focused: return "Focused"
        case .disabled: return "Disabled"
        case .selected: return "Selected"
        }
    }

    private var atoms: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            sectionTitle("Atoms")
            sampleRow("Buttons") {
                Button {} label: { TranscriberButtonLabel("Primary") }
                    .buttonStyle(.transcriber(.primary, size: .regular))
                Button {} label: { TranscriberButtonLabel("Secondary") }
                    .buttonStyle(.transcriber(.secondary, size: .regular))
                Button {} label: { TranscriberButtonLabel("Quiet") }
                    .buttonStyle(.transcriber(.quiet, size: .regular))
                Button {} label: { TranscriberButtonLabel("Destructive") }
                    .buttonStyle(.transcriber(.destructive, size: .regular))
            }
            sampleRow("Icon buttons") {
                Button {} label: { TranscriberIcon(.plus, size: TranscriberTheme.glyphMedium) }.transcriberIconButton(help: "Add", size: .regular)
                Button {} label: { TranscriberIcon(.pencilSimple, size: TranscriberTheme.glyphSmall) }.transcriberIconButton(help: "Edit", size: .compact, tone: .raised)
                Button {} label: { TranscriberIcon(.gearSix, size: TranscriberTheme.glyphLarge) }.transcriberIconButton(help: "Settings", size: .large, tone: .secondary)
            }
            sampleRow("Avatar") {
                TranscriberAvatar(name: "Avery Quinn", size: TranscriberAvatarSize.face.side,
                                  fontSize: TranscriberAvatarSize.face.initialsSize)
                TranscriberAvatar(name: "?", size: TranscriberAvatarSize.face.side,
                                  fontSize: TranscriberAvatarSize.face.initialsSize, isUnknown: true)
            }
            sampleRow("Switch and badge") {
                Toggle("", isOn: .constant(true)).labelsHidden().toggleStyle(.transcriberSwitch)
                Toggle("", isOn: .constant(false)).labelsHidden().toggleStyle(.transcriberSwitch)
                TranscriberBadge(text: "Ready", tone: .success)
                TranscriberBadge(text: "Needs review", tone: .warning)
            }
            sampleRow("Check box") {
                Toggle("Sounds good", isOn: .constant(true)).toggleStyle(ZoomedCheckboxStyle(showsLabel: true))
                Toggle("Sounds good", isOn: .constant(false)).toggleStyle(ZoomedCheckboxStyle(showsLabel: true))
            }
            sampleRow("Trigger chrome") {
                Text("All meetings").font(TranscriberTheme.captionMedium()).foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberTriggerChrome(.chip)
                Text("Word").font(TranscriberTheme.captionMedium()).foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberTriggerChrome(.field)
                Text("Sort by").font(TranscriberTheme.captionMedium()).foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberTriggerChrome(.bare)
            }
            sampleRow("Fields") {
                TextField("", text: .constant("Quillet"))
                    .textFieldStyle(.plain)
                    .transcriberField("Word", value: "Quillet", isFocused: state == .focused)
                    .frame(width: rem(220))
                    .disabled(state == .disabled)
                // The same states over a wrong value, where the edge and the ring have to stay apart.
                TextField("", text: .constant("1.25x"))
                    .textFieldStyle(.plain)
                    .transcriberField("Playback speed", value: "1.25x", isFocused: state == .focused, isInvalid: true)
                    .frame(width: rem(220))
                    .disabled(state == .disabled)
            }
        }
    }

    private var molecules: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            sectionTitle("Molecules")
            sampleRow("Pane header") {
                TranscriberPaneHeader(title: "Parakeet", subtitle: "Downloaded · 660 MB",
                                 leading: { TranscriberIcon(.microphone, size: TranscriberTheme.glyphLarge).foregroundStyle(TranscriberTheme.textRow) },
                                 accessory: { TranscriberBadge(text: "Recommended", tone: .neutral, neutralInk: TranscriberTheme.textRow) })
            }
            sampleRow("Page bar") {
                TranscriberPageBar(title: "Fixture standup", facts: "3 meetings · 1 h 20 min") {
                    Button {} label: { TranscriberButtonLabel("Export") }.buttonStyle(.transcriber(.secondary, size: .regular))
                }
                .frame(maxWidth: rem(520))
            }
            sampleRow("Page bar crumb") {
                TranscriberPageBar(back: "Insights", title: "Who you meet with", onBack: {}) {
                    Button {} label: { TranscriberButtonLabel("Export") }.buttonStyle(.transcriber(.secondary, size: .regular))
                }
                .frame(maxWidth: rem(520))
            }
            sampleRow("Table group and meter") {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                    TranscriberTableGroupHeader(title: "People", count: 6, style: .plain)
                        .frame(width: rem(320))
                    TranscriberInlineMeter(progress: 0.4, width: rem(100), tint: TranscriberTheme.textPrimary)
                }
            }
            sampleRow("Notice") {
                TranscriberNotice(style: .info, message: "Update available: an improved version of this model.")
                    .frame(maxWidth: rem(360))
            }
            sampleRow("List row") {
                TranscriberListRow(icon: .symbol("waveform"), title: "Fixture standup",
                              accessories: [.tag("Recorded", .neutral)], isSelected: true, onSelect: {}, onActivate: {})
                    .frame(maxWidth: rem(360))
            }
            sampleRow("Drag plate") {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                    TranscriberDragPlate(title: "Fixture standup", glyph: .waveform)
                    TranscriberDragPlate(title: "Fixture folder", glyph: .folderSimple, detail: "Place before Personal")
                }
            }
            sampleRow("Drop outline") {
                TranscriberDropOutline(mark: Self.litMark)
                    .frame(width: rem(320), height: rem(TranscriberRowHeight.list.height))
            }
            sampleRow("Event card") {
                TranscriberEventCard(title: "Fixture standup",
                                     meta: [.init(text: "9:53"), .init(text: "·"), .init(text: "in 25 min", tone: .upcoming)],
                                     barWidth: rem(36), barTone: .upcoming, tone: .upcoming,
                                     action: TranscriberEventCardAction(label: "Join & transcribe", symbol: .microphone) {})
                    .frame(width: rem(240), height: rem(44))
            }
            sampleRow("Meeting line, grid") {
                VStack(spacing: TranscriberTheme.spacing8) {
                    TranscriberEventCard(
                        title: "Fixture standup", isSelected: true, form: .grid, arrangement: .stacked,
                        lineColor: TranscriberTheme.chartCategory1,
                        timeRangeText: "9:53 to 10:23", startText: "9:53", availableWidth: 160,
                        textLevel: .tall, titleLines: 2, peopleNames: ["Sam", "Jordan"],
                        folderText: "Fixture folder", titleInk: TranscriberTheme.textPrimary,
                        timeInk: TranscriberTheme.textRow)
                        .frame(width: rem(160), height: rem(96))
                    TranscriberEventCard(
                        title: "Fixture review", form: .row, lineColor: TranscriberTheme.chartCategory3,
                        startText: "14:00", availableWidth: 220, titleFont: TranscriberTheme.caption(),
                        titleTextWeight: .regular, titleInk: TranscriberTheme.textPrimary,
                        timeInk: TranscriberTheme.textRow)
                        .frame(width: rem(220))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            sampleRow("Event block") {
                TranscriberEventCard(
                    title: "Fixture standup", form: .block, timeRangeText: "14:00–14:45", startText: "14:00",
                    availableWidth: 160,
                    fill: TranscriberEventCardFill(hue: TranscriberTheme.chartCategory5,
                                                   strength: CalendarScreenTint.fill(isPast: false)),
                    availableHeight: 49)
                    .frame(width: rem(160), height: rem(49))
            }
            sampleRow("Meeting line, day") {
                TranscriberEventCard(
                    title: "Fixture standup", isSelected: true,
                    action: TranscriberEventCardAction(label: "Join", symbol: .microphone) {},
                    form: .grid, arrangement: .split, lineColor: TranscriberTheme.chartCategory5,
                    timeRangeText: "14:00 to 14:45", startText: "14:00", availableWidth: 700,
                    textLevel: .tall, titleLines: 1, peopleNames: ["Sam", "Jordan"],
                    folderText: "Fixture folder", secondaryLabel: "Last time",
                    secondaryText: "We chose the second layout.", taskText: "3 open tasks",
                    timeColumnWidth: 84, actionReserveWidth: 84,
                    titleInk: TranscriberTheme.textPrimary, timeInk: TranscriberTheme.textRow)
                    .frame(width: rem(700), height: rem(72))
            }
            sampleRow("Pane divider") {
                TranscriberPaneDivider(stops: [.init(id: "two", label: "2 rows", offset: 0),
                                               .init(id: "one", label: "1 row", offset: -48),
                                               .init(id: "folded", label: "Folded", offset: -82)],
                                       selection: 0, accessibilityLabel: "Fixture pane height")
                    .frame(width: rem(240))
            }
            sampleRow("Panel width divider") {
                HStack(spacing: 0) {
                    Text("Fixture panel")
                        .font(TranscriberTheme.callout())
                        .foregroundStyle(TranscriberTheme.textRow)
                        .frame(width: rem(160), alignment: .leading)
                    TranscriberPanelWidthDivider(value: rem(160), minimum: rem(120), maximum: rem(320),
                                                 standard: rem(160), label: "Fixture panel width")
                    .frame(height: rem(120))
                    Text("Fixture page")
                        .font(TranscriberTheme.callout())
                        .foregroundStyle(TranscriberTheme.textRow)
                }
                .frame(height: rem(120))
            }
            sampleRow("Close button") {
                HStack(spacing: rem(12)) {
                    TranscriberCloseButton {}
                    TranscriberCloseButton {}
                }
            }
            sampleRow("Progress bar") {
                TranscriberProgressBar(fraction: 0.4, label: "Download")
                    .frame(width: rem(240))
            }
            sampleRow("Skeleton rows") {
                TranscriberSkeletonRows(count: 2, height: .single)
                    .frame(width: rem(360))
            }
            sampleRow("Starting bar") {
                TranscriberStartingBar(message: "Waiting for the microphone to start.", onCancel: {})
                    .frame(width: rem(520))
            }
            sampleRow("Selectable card") {
                Button {} label: {
                    Text("Parakeet Unified").font(TranscriberTheme.callout()).foregroundStyle(TranscriberTheme.textPrimary)
                        .padding(.horizontal, rem(12)).padding(.vertical, rem(10))
                }
                .buttonStyle(TranscriberSelectableCardStyle(isSelected: true))
                Button {} label: {
                    Text("WhisperKit").font(TranscriberTheme.callout()).foregroundStyle(TranscriberTheme.textPrimary)
                        .padding(.horizontal, rem(12)).padding(.vertical, rem(10))
                }
                .buttonStyle(TranscriberSelectableCardStyle(isSelected: false))
            }
            sampleRow("Setup checklist row") {
                VStack(alignment: .leading, spacing: 0) {
                    TranscriberSetupChecklistRow(number: 1, title: "Speech model",
                        detail: "Parakeet Unified is ready. Other models are optional.", isDone: true) {}
                    TranscriberSetupChecklistRow(number: 2, title: "Microphone", isOpen: true) {}
                    TranscriberSetupChecklistRow(number: 3, title: "Try your voice",
                        detail: "See your words as you speak") {}
                    TranscriberSetupChecklistRow(number: 4, title: "Sound of the call",
                        detail: "Skipped", isSkipped: true) {}
                }
                .frame(maxWidth: rem(520), alignment: .leading)
            }
        }
    }

    private var organisms: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            sectionTitle("Organisms")
            sampleRow("Card") {
                TranscriberCard(style: .raised) {
                    Text("Weekly recap").font(TranscriberTheme.headline()).foregroundStyle(TranscriberTheme.textPrimary)
                }
                TranscriberCard(style: .inset) {
                    Text("Inset card").font(TranscriberTheme.callout()).foregroundStyle(TranscriberTheme.textRow)
                }
            }
            sampleRow("Month grid") {
                VStack(spacing: TranscriberMonthGridMetrics.blockGap) {
                    TranscriberMonthHeader(title: "December 2026") { _ in }
                    TranscriberMonthGrid(cells: TranscriberCalendarLogic.cells(
                        for: componentDay(month: 12, day: 1), selected: componentDay(month: 12, day: 10),
                        today: componentDay(month: 12, day: 8), calendar: Calendar(identifier: .gregorian),
                        fillsAdjacentDays: true), calendar: Calendar(identifier: .gregorian),
                        day: { cell in
                            TranscriberMonthDay(isChosen: cell.isSelected, isToday: cell.isToday,
                                                isQuiet: cell.isOutsideMonth, label: "\(cell.day ?? 0)")
                        }, onPick: { _ in })
                }
                .padding(TranscriberMonthGridMetrics.inset)
                .modifier(TranscriberCalendarSurface())
            }
            sampleRow("Month picker") {
                TranscriberMonthPickerView(
                    month: .constant(componentDay(month: 12, day: 1)),
                    selected: componentDay(month: 12, day: 10),
                    focusDay: componentDay(month: 12, day: 10),
                    today: componentDay(month: 12, day: 10),
                    recordedDays: Set([9, 10].map { componentDay(month: 12, day: $0) }),
                    upcomingDays: [componentDay(month: 12, day: 11)],
                    calendar: Calendar(identifier: .gregorian),
                    locale: Locale(identifier: "en_150"),
                    onPick: { _ in },
                    onToday: {})
            }
            sampleRow("Month in a column") {
                TranscriberMonthPickerView(
                    month: .constant(componentDay(month: 12, day: 1)),
                    selected: componentDay(month: 12, day: 15),
                    focusDay: componentDay(month: 12, day: 15),
                    today: componentDay(month: 12, day: 10),
                    recordedDays: Set([9].map { componentDay(month: 12, day: $0) }),
                    upcomingDays: [componentDay(month: 12, day: 11)],
                    calendar: Calendar(identifier: .gregorian),
                    locale: Locale(identifier: "en_150"),
                    onPick: { _ in },
                    form: .column)
                    .frame(width: rem(216))
            }
            sampleRow("Choice chip") {
                HStack(spacing: TranscriberTheme.spacing8) {
                    TranscriberChoiceChip(title: "All", isChosen: true, count: 7) {}
                    TranscriberChoiceChip(title: "Company", count: 4) {}
                }
            }
            sampleRow("Drop area") {
                TranscriberDropArea(model: TranscriberDropAreaModel(
                    prompt: "Drop the fixture here", heldPrompt: "Let go to add it",
                    hint: "From a fixture export", chooseTitle: "Choose files…"),
                    onChoose: {}, onDrop: { _ in })
            }
            sampleRow("Detail pane") {
                TranscriberDetailPane(title: "Fixture standup", facts: "Today 9:53 · 25 min",
                                      actions: [.init(title: "Join only", symbol: .arrowSquareOut, kind: .secondary) {}, .init(title: "Open meeting", kind: .secondary) {}],
                                      actionsAtTop: true, onClose: {}) {
                    TranscriberDetailSection(title: "Decisions", count: 1) {
                        Text("Ship the beta on Friday").font(TranscriberTheme.callout()).foregroundStyle(TranscriberTheme.textPrimary)
                    }
                } empty: { EmptyView() }
                .frame(height: rem(280))
            }
            sampleRow("Close button") {
                TranscriberCloseButton {}
            }
            sampleRow("Line chart") {
                TranscriberLineChart(points: [
                    TranscriberLineChartPoint(id: 0, axisLabel: "11.11 – 15.11", value: 115 * 60, valueText: "1h 55m"),
                    TranscriberLineChartPoint(id: 1, axisLabel: "16.11 – 22.11", value: 155 * 60, valueText: "2h 35m"),
                    TranscriberLineChartPoint(id: 2, axisLabel: "23.11 – 29.11", value: 170 * 60, valueText: "2h 50m"),
                    TranscriberLineChartPoint(id: 3, axisLabel: "30.11 – 06.12", value: 125 * 60, valueText: "2h 5m"),
                    TranscriberLineChartPoint(id: 4, axisLabel: "07.12 – 10.12", value: 195 * 60, valueText: "3h 15m"),
                ], accessibilityLabel: "Meeting hours per week")
                .frame(width: rem(520))
            }
            sampleRow("Player controls") {
                TranscriberPlayerControls(isPlaying: true, isEnabled: true, onTogglePlayback: {}, onSkipBack: {}, onSkipForward: {})
            }
            sampleRow("Action bar") {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                    TranscriberActionBar(title: "Meetings", detail: "8 meetings", titleSymbol: DashboardTab.meetings.barSymbol,
                                         primaryLabel: "Open meeting", onAsk: {}, onActions: {})
                        .frame(maxWidth: rem(520))
                    TranscriberActionBar(title: "People", detail: "6 people · 1 unnamed", titleSymbol: DashboardTab.people.barSymbol,
                                         onAsk: {}, askLabel: "Ask about Jordan", onActions: {})
                        .frame(maxWidth: rem(520))
                    TranscriberActionBar(title: "Client projects", titleSymbol: .folderSimple,
                                         backLabel: "Meetings", onBack: {},
                                         primaryLabel: "Open meeting", onAsk: {}, onActions: {})
                        .frame(maxWidth: rem(520))
                }
            }
        }
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(TranscriberTheme.sectionHeading())
            .foregroundStyle(TranscriberTheme.textRow)
            .accessibilityAddTraits(.isHeader)
    }

    private func componentDay(month: Int, day: Int) -> Date {
        let calendar = Calendar(identifier: .gregorian)
        let date = calendar.date(from: DateComponents(year: 2026, month: month, day: day)) ?? Date()
        return calendar.startOfDay(for: date)
    }

    private func sampleRow<Content: View>(_ label: String, @ViewBuilder content: () -> Content) -> some View {
        HStack(alignment: .center, spacing: TranscriberTheme.spacing16) {
            Text(label)
                .font(TranscriberTheme.metadata())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .frame(width: rem(140), alignment: .leading)
            content()
        }
    }
}
#endif
