// ───────────────────────────────────────────────────────────────
// MODULE: Insights Ranking View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The Who you meet with card and the page it opens.
import SwiftUI
import TranscriberCore

// MARK: - 1. METRICS
/// Lengths in unzoomed points, read through `rem`.
enum InsightsRankingMetrics {
    static var placeWidth: CGFloat { rem(12) }
    /// The name column of a card row, so every meter starts on one line.
    static var cardNameWidth: CGFloat { rem(84) }
    static var listNameWidth: CGFloat { rem(84) }
    static var timeWidth: CGFloat { rem(52) }
    static var meterMinimum: CGFloat { TranscriberListMetrics.meterMinWidth }
    static var cardRowHeight: CGFloat { rem(TranscriberControlSize.regular.height) }
    static var listRowHeight: CGFloat { rem(TranscriberRowHeight.twoLine.height) }
    static var meetingRowHeight: CGFloat { rem(TranscriberRowHeight.twoLine.height) }
    static var figureMinimum: CGFloat { rem(140) }
}

// MARK: - 2. ROW
/// Place, face or glyph, name, a meter against the first row and the time.
struct InsightsRankingRowLabel: View {
    let place: Int
    let row: InsightsRankingRow
    let segment: InsightsRankingSegment
    let face: TranscriberAvatarSize
    let nameWidth: CGFloat

    var body: some View {
        // The name holds its column so every meter starts on one line. Where the row cannot hold
        // the column whole, the name gives up its end instead and the meter keeps its least width.
        ViewThatFits(in: .horizontal) {
            row(fixedName: true)
            row(fixedName: false)
        }
        .contentShape(Rectangle())
    }

    private func row(fixedName: Bool) -> some View {
        HStack(spacing: TranscriberTheme.spacing6) {
            Text("\(place)")
                .font(TranscriberTheme.caption())
                .monospacedDigit()
                .foregroundStyle(TranscriberTheme.textTertiary)
                .frame(minWidth: InsightsRankingMetrics.placeWidth)
            if segment == .people {
                TranscriberAvatar(name: row.name, size: face.side, fontSize: face.initialsSize)
            } else {
                TranscriberIcon(segment == .folders ? .folderSimple : .fileText, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .frame(width: rem(face.side), height: rem(face.side))
            }
            Group {
                if fixedName {
                    name.frame(width: nameWidth, alignment: .leading)
                } else {
                    name.frame(minWidth: 0, maxWidth: nameWidth, alignment: .leading)
                }
            }
            TranscriberProgressBar(fraction: row.fraction, tint: TranscriberTheme.chartCategory1, label: InsightsCopy.Ranking.meterLabel(row.name))
                .frame(minWidth: InsightsRankingMetrics.meterMinimum)
            Text(row.time)
                .font(TranscriberTheme.captionSemibold())
                .monospacedDigit()
                .foregroundStyle(TranscriberTheme.textPrimary)
                .transcriberCut(row.time)
                .frame(minWidth: InsightsRankingMetrics.timeWidth, alignment: .trailing)
                .fixedSize()
        }
    }

    private var name: some View {
        Text(row.name)
            .font(TranscriberTheme.captionSemibold())
            .foregroundStyle(TranscriberTheme.textPrimary)
            .transcriberCut(row.name)
    }

    /// Rank, name and time, as a row is read out.
    var spoken: String { "\(place), \(row.name), \(row.time)" }
}

// MARK: - 3. CARD
struct InsightsRankingCard: View {
    /// Nil until the meetings are read.
    let rows: [InsightsRankingRow]?
    let failed: Bool
    let open: (String?) -> Void
    let openPeople: () -> Void
    let retry: () -> Void

    var body: some View {
        TranscriberCard(style: .raised, inset: InsightsPageMetrics.cardPadding) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                HStack(alignment: .center) {
                    Text(InsightsCard.ranking.title)
                        .font(TranscriberTheme.paneTitle())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .transcriberCut(InsightsCard.ranking.title)
                    Spacer(minLength: TranscriberTheme.spacing8)
                    Button { open(nil) } label: {
                        TranscriberButtonLabel(InsightsCopy.Ranking.open, trailing: .caretRight)
                    }
                    .buttonStyle(.transcriber(.quiet))
                    .fixedSize()
                    .transcriberHelp(InsightsCopy.Ranking.openWholeRankingHelp)
                    .accessibilityLabel(InsightsCopy.Ranking.openWhoYouMeetWithLabel)
                    .transcriberForcedFocus()
                }
                .frame(height: TranscriberTheme.controlHeight)
                content
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .transcriberHelp(InsightsCopy.Ranking.timeCountsHelp)
        }
    }

    @ViewBuilder
    private var content: some View {
        if let rows, !rows.isEmpty {
            // The rows spread over the height the card beside this one gives it, so both cards end level.
            ForEach(Array(rows.prefix(InsightsRanking.cardRows).enumerated()), id: \.element.id) { index, row in
                let label = InsightsRankingRowLabel(place: index + 1, row: row, segment: .people, face: .row,
                                                    nameWidth: InsightsRankingMetrics.cardNameWidth)
                Button { open(row.id) } label: {
                    label.frame(minHeight: InsightsRankingMetrics.cardRowHeight)
                }
                .buttonStyle(.transcriber(.quiet, compresses: false))
                .transcriberHelp(row.name)
                .accessibilityLabel(label.spoken)
                .transcriberForcedFocus()
                if index + 1 < min(rows.count, InsightsRanking.cardRows) {
                    Spacer(minLength: 0)
                }
            }
        } else if rows != nil {
            message(InsightsCopy.Ranking.noPeople, action: InsightsCopy.Ranking.openPeople, run: openPeople)
        } else if failed {
            message(InsightsCopy.Ranking.couldNotRead, action: InsightsCopy.Ranking.tryAgain, run: retry)
        } else {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                ForEach(0..<InsightsRanking.cardRows, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                        .fill(TranscriberTheme.surfacePrimary)
                        .frame(height: InsightsRankingMetrics.cardRowHeight)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(InsightsCopy.Ranking.readingWhoYouMetWith)
        }
    }

    private func message(_ text: String, action: String, run: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            Text(text)
                .font(TranscriberTheme.captionMedium())
                .foregroundStyle(TranscriberTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Button(action: run) { TranscriberButtonLabel(action) }
                .buttonStyle(.transcriber(.secondary))
                .fixedSize()
                .transcriberForcedFocus()
        }
        .padding(.top, TranscriberTheme.spacing8)
    }
}

// MARK: - 4. PAGE
/// The whole list at the left and the chosen row's figures at the right. A narrow window shows one
/// of the two at a time.
struct InsightsRankingView<RangePicker: View>: View {
    let source: InsightsRankingSource?
    let failed: Bool
    let range: InsightsRange
    let now: Date
    let dates: String
    let narrow: Bool
    @Binding var route: InsightsRankingRoute
    @ViewBuilder let rangePicker: () -> RangePicker
    let loadNotes: (([Int64]) async throws -> [String])?
    let onBack: () -> Void
    let onRetry: () -> Void
    let onOpen: (InsightsRankingTarget) -> Void
    let onOpenMeeting: (Int64) -> Void

    /// The notes of one row's meetings, held with the meetings they belong to.
    @State private var notes: (ids: [Int64], texts: [String])?
    /// The rows, meeting numbers and figures of the source now standing, kept so a
    /// redraw reads them instead of rebuilding them over the whole source.
    @State private var memo = InsightsRankingMemo()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var rows: [InsightsRankingRow] {
        source.map { memo.rows(source: $0, segment: route.segment) } ?? []
    }

    /// The chosen row, or the first when the chosen one has no meeting in this range.
    private var chosen: InsightsRankingRow? {
        rows.first { $0.id == route.selected } ?? rows.first
    }

    private var chosenIDs: [Int64] {
        guard let source, let chosen else { return [] }
        return memo.meetingIDs(source: source, segment: route.segment, rowID: chosen.id)
    }

    /// The figures of the chosen row, kept with the notes they were read from.
    private var figures: InsightsRankingDetail? {
        guard let source, let chosen else { return nil }
        let loaded = notes?.ids == chosenIDs
        return memo.detail(source: source, segment: route.segment, row: chosen,
                           notes: loaded ? notes?.texts ?? [] : [], range: range, now: now)
    }

    private var showsDetail: Bool { narrow && route.showsDetail && chosen != nil }

    var body: some View {
        GeometryReader { proxy in
            VStack(spacing: 0) {
                bar
                content(width: proxy.size.width)
            }
            .environment(\.transcriberPageWidth, proxy.size.width)
        }
        .task(id: chosenIDs) { await readNotes() }
    }

    private var bar: some View {
        TranscriberPageBar(back: showsDetail ? InsightsCopy.Ranking.whoYouMeetWith : InsightsCopy.Ranking.insights,
                           title: showsDetail ? chosen?.name ?? "" : InsightsCopy.Ranking.whoYouMeetWith,
                           onBack: {
                               if showsDetail { route.showsDetail = false } else { onBack() }
                           }) {
            if !narrow {
                Text(dates)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .transcriberCut(dates)
                    .fixedSize()
            }
            TranscriberSegmentedControl(
                options: InsightsRankingSegment.allCases,
                selection: Binding(get: { route.segment }, set: {
                    route = InsightsRankingRoute(segment: $0)
                }),
                accessibilityLabel: InsightsCopy.Ranking.rankedBy,
                selectedKind: .tinted,
                size: .control(.regular),
                title: { $0.label },
                symbol: { $0.symbol }
            )
            .fixedSize()
            rangePicker()
        }
    }

    @ViewBuilder
    private func content(width: CGFloat) -> some View {
        if source == nil {
            Group {
                if failed {
                    TranscriberNotice(style: .info, presentation: .outcome,
                                      title: InsightsCopy.Ranking.couldNotLoad,
                                      message: InsightsCopy.Ranking.meetingsStayOnThisMac,
                                      glyph: .warning, actionTitle: InsightsCopy.Ranking.tryAgain, action: onRetry)
                } else {
                    ProgressView()
                        .transcriberSpinner()
                        .accessibilityLabel(InsightsCopy.Ranking.readingWhoYouMetWith)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if rows.isEmpty {
            TranscriberEmptyState(symbol: "person.2",
                                  title: route.segment == .people ? InsightsCopy.Ranking.noPeople : InsightsCopy.Ranking.noMeetingsInPeriod,
                                  detail: InsightsCopy.Ranking.chooseLongerPeriod) {
                EmptyView()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if narrow {
            if showsDetail { detail } else { list.frame(maxWidth: .infinity) }
        } else {
            HStack(spacing: 0) {
                // The side panel length holds the longest names whole beside the least meter.
                list.frame(width: TranscriberFluidLength.sidePanel.points(width: width))
                TranscriberDivider(orientation: .vertical)
                detail
            }
        }
    }

    private var list: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                        listRow(index: index, row: row).id(row.id)
                    }
                }
                .padding(TranscriberTheme.spacing12)
            }
            .onChange(of: route.selected) { _, selected in
                guard let selected else { return }
                proxy.scrollTo(selected)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(InsightsCopy.Ranking.ranking)
    }

    private func listRow(index: Int, row: InsightsRankingRow) -> some View {
        let isChosen = !narrow && row.id == chosen?.id
        let label = InsightsRankingRowLabel(place: index + 1, row: row, segment: route.segment, face: .face,
                                            nameWidth: InsightsRankingMetrics.listNameWidth)
        return Button {
            route.selected = row.id
            route.showsDetail = true
        } label: {
            label
                .padding(.horizontal, TranscriberTheme.spacing8)
                .frame(minHeight: InsightsRankingMetrics.listRowHeight)
                .background(isChosen ? TranscriberTheme.surfaceSelected : .clear,
                            in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
        }
        .buttonStyle(.transcriber(.quiet, compresses: false))
        .transcriberHelp(row.name)
        .accessibilityLabel(label.spoken)
        .accessibilityAddTraits(isChosen ? .isSelected : [])
        .transcriberForcedFocus()
    }

    @ViewBuilder
    private var detail: some View {
        if let chosen, let figures {
            let loaded = notes?.ids == chosenIDs
            ScrollView {
                VStack(alignment: .leading, spacing: TranscriberFluidLength.fluidCardGap.points(width: 0)) {
                    head(figures)
                    trio(figures, tasksRead: loaded)
                    chartCard(figures)
                    lastMeetings(figures)
                }
                .padding(TranscriberTheme.spacing20)
                .frame(maxWidth: rem(TranscriberPageGrid.readingColumn), alignment: .leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .id(chosen.id)
        }
    }

    private func head(_ figures: InsightsRankingDetail) -> some View {
        HStack(alignment: .center, spacing: TranscriberTheme.spacing12) {
            if route.segment == .people {
                TranscriberAvatar(name: figures.row.name, size: TranscriberAvatarSize.card.side,
                                  fontSize: TranscriberAvatarSize.card.initialsSize)
            }
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                Text(figures.row.name)
                    .font(TranscriberTheme.title3())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberCut(figures.row.name)
                    .transcriberHelp(figures.row.name)
                    .accessibilityAddTraits(.isHeader)
                Text(InsightsRankingDetail.meetingsLine(figures.row.meetings, range: range))
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .transcriberCut(InsightsRankingDetail.meetingsLine(figures.row.meetings, range: range))
            }
            Spacer(minLength: TranscriberTheme.spacing8)
            if let target = figures.row.target {
                let button = Self.button(for: target)
                Button { onOpen(target) } label: {
                    TranscriberButtonLabel(button.title, leading: button.symbol)
                }
                .buttonStyle(.transcriber(.secondary))
                .fixedSize()
                .transcriberForcedFocus()
            }
        }
    }

    static func button(for target: InsightsRankingTarget) -> (title: String, symbol: TranscriberPhosphorName) {
        switch target {
        case .person: return (InsightsCopy.Ranking.openInPeople, .users)
        case .folder: return (InsightsCopy.Ranking.openFolder, .folderSimple)
        case .template: return (InsightsCopy.Ranking.openTemplate, .fileText)
        }
    }

    private func trio(_ figures: InsightsRankingDetail, tasksRead: Bool) -> some View {
        var cells = [(InsightsCopy.Ranking.together, figures.row.time)]
        if route.segment == .people { cells.append((InsightsCopy.Ranking.talkTime, figures.talkText)) }
        cells.append((InsightsCopy.Ranking.tasksClosed, tasksRead ? figures.tasksText : "…"))
        return ViewThatFits(in: .horizontal) {
            HStack(spacing: TranscriberTheme.spacing12) {
                ForEach(cells, id: \.0) { figureCard($0.0, $0.1) }
            }
            VStack(spacing: TranscriberTheme.spacing12) {
                ForEach(cells, id: \.0) { figureCard($0.0, $0.1) }
            }
        }
    }

    private func figureCard(_ name: String, _ value: String) -> some View {
        TranscriberCard(style: .raised, inset: TranscriberTheme.spacing12) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                Text(name)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textSecondary)
                Text(value)
                    .font(TranscriberTheme.title2())
                    .monospacedDigit()
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberCut(value)
                    .minimumScaleFactor(0.6)
            }
            .frame(minWidth: InsightsRankingMetrics.figureMinimum, maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }

    private func chartCard(_ figures: InsightsRankingDetail) -> some View {
        let monthly = range == .twelveMonths || range == .allTime
        let title = monthly ? InsightsCopy.Ranking.hoursPerMonth : InsightsCopy.Ranking.hoursPerWeek
        return TranscriberCard(style: .raised, inset: InsightsPageMetrics.cardPadding) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                HStack(alignment: .firstTextBaseline) {
                    Text(title)
                        .font(TranscriberTheme.paneTitle())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                    Spacer()
                    if !monthly {
                        Text(InsightsCopy.Ranking.weekStartingMonday)
                            .font(TranscriberTheme.caption())
                            .foregroundStyle(TranscriberTheme.textTertiary)
                    }
                }
                TranscriberLineChart(points: figures.weeks, plotHeight: TranscriberChartMetrics.plotHeightStory,
                                     intervals: 3, accessibilityLabel: title)
            }
        }
    }

    private func lastMeetings(_ figures: InsightsRankingDetail) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
            Text(InsightsCopy.Ranking.lastMeetings)
                .font(TranscriberTheme.paneTitle())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .accessibilityAddTraits(.isHeader)
            ForEach(figures.last) { meeting in
                let folder = meeting.folderName ?? InsightsCopy.Ranking.unfiled
                let date = InsightsRanking.dateText(meeting.date, now: now)
                Button { onOpenMeeting(meeting.id) } label: {
                    HStack(spacing: TranscriberTheme.spacing8) {
                        TranscriberIcon(.waveform, size: TranscriberTheme.glyphSmall)
                            .foregroundStyle(TranscriberTheme.textSecondary)
                        VStack(alignment: .leading, spacing: 0) {
                            Text(meeting.title)
                                .font(TranscriberTheme.captionSemibold())
                                .foregroundStyle(TranscriberTheme.textPrimary)
                                .transcriberCut(meeting.title)
                            Text(folder)
                                .font(TranscriberTheme.caption())
                                .foregroundStyle(TranscriberTheme.textTertiary)
                                .transcriberCut(folder)
                        }
                        Spacer(minLength: TranscriberTheme.spacing8)
                        Text(date)
                            .font(TranscriberTheme.captionMedium())
                            .monospacedDigit()
                            .foregroundStyle(TranscriberTheme.textSecondary)
                            .fixedSize()
                    }
                    .frame(minHeight: InsightsRankingMetrics.meetingRowHeight)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.transcriber(.quiet, compresses: false))
                .transcriberHelp(meeting.title)
                .accessibilityLabel("\(meeting.title), \(folder), \(date)")
                .transcriberForcedFocus()
            }
        }
    }

    private func readNotes() async {
        let ids = chosenIDs
        guard let loadNotes, !ids.isEmpty else { return }
        guard let texts = try? await loadNotes(ids), !Task.isCancelled else { return }
        notes = (ids, texts)
    }
}
