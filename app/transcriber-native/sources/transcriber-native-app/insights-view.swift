// ───────────────────────────────────────────────────────────────
// MODULE: Insights View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// MARK: - 1. IMPORTS
import SwiftUI
import TranscriberCore

// MARK: - 2. INSIGHTS VIEW
struct InsightsView: View {
    let initialSection: InsightsSection
    let loadSnapshot: (InsightsRange) async throws -> InsightsSnapshot
    let loadCuriosity: (InsightsRange, Date) async throws -> Double?
    let onBack: () -> Void
    let backLabel: String

    @State private var range: InsightsRange = .ninetyDays
    @State private var metric: InsightsMetric
    @State private var snapshot: InsightsSnapshot?
    @State private var errorMessage: String?
    @State private var loadGeneration = 0
    @State private var isRefreshing = false
    @State private var snapshotRange: InsightsRange?
    @State private var isSharing = false
    @State private var showsCuriosities = false
    @State private var initialScrollGate = InsightsInitialScrollGate()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(
        initialSection: InsightsSection,
        loadSnapshot: @escaping (InsightsRange) async throws -> InsightsSnapshot,
        loadCuriosity: @escaping (InsightsRange, Date) async throws -> Double?,
        onBack: @escaping () -> Void,
        backLabel: String
    ) {
        self.initialSection = initialSection
        self.loadSnapshot = loadSnapshot
        self.loadCuriosity = loadCuriosity
        self.onBack = onBack
        self.backLabel = backLabel
        _metric = State(initialValue: initialSection == .meetings ? .meetings : .words)
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: TranscriberTheme.spacing24) {
                    header
                    Group {
                        if let snapshot {
                            if let errorMessage {
                                Label { Text("Couldn’t refresh: \(errorMessage) Showing the previous results.") } icon: { TranscriberIcon(.warning, size: TranscriberTheme.glyphMedium) }
                                    .font(TranscriberTheme.caption())
                                    .foregroundStyle(TranscriberTheme.warningText)
                            }
                            hero(snapshot)
                            activityPanel(snapshot).id(initialSection == .meetings ? InsightsSection.meetings : .words)
                            usagePanel(snapshot).id(InsightsSection.pace)
                            streakPanel(snapshot).id(InsightsSection.streak)
                            if let cotypist = snapshot.cotypist { cotypistPanel(cotypist) }
                            attributionPanel(snapshot)
                            wordClouds(snapshot)
                            curiosities(snapshot)
                        } else if let errorMessage {
                            errorState(errorMessage)
                        } else {
                            loadingState
                        }
                    }
                }
                .transcriberPage(wide: true)
                .padding(.bottom, TranscriberTheme.spacing32)
            }
            .background(insightsBackground)
            .sheet(isPresented: $isSharing) {
                if let snapshot {
                    InsightsShareSheet(snapshot: snapshot, rangeLabel: range.label)
                }
            }
            .task(id: loadGeneration) {
                await refresh()
                guard initialScrollGate.consume(hasSnapshot: snapshot != nil) else { return }
                if reduceMotion {
                    proxy.scrollTo(initialSection, anchor: .top)
                } else {
                    withAnimation(.easeInOut(duration: 0.28)) {
                        proxy.scrollTo(initialSection, anchor: .top)
                    }
                }
            }
        }
    }

    private var header: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: TranscriberTheme.spacing16) {
                headerIdentity
                Spacer()
                rangeControls
            }
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
                headerIdentity
                rangeControls
            }
        }
    }

    private var headerIdentity: some View {
        HStack(spacing: TranscriberTheme.spacing16) {
            Button(action: onBack) {
                Label { Text(backLabel) } icon: { TranscriberIcon(.caretLeft, size: TranscriberTheme.glyphMedium) }
                    .padding(.horizontal, TranscriberTheme.spacing8)
                    .frame(minHeight: rem(32))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.transcriber(.quiet))
            .font(TranscriberTheme.calloutSemibold())
            .foregroundStyle(InsightsPalette.secondaryText)
            .keyboardShortcut(.cancelAction)

            Rectangle()
                .fill(TranscriberTheme.surfaceBorder)
                .frame(width: 1, height: rem(18))

            VStack(alignment: .leading, spacing: InsightsMetrics.stackedTextSpacing) {
                Text("INSIGHTS")
                    .font(TranscriberTheme.sectionHeading())
                    .tracking(rem(1.8))
                    .foregroundStyle(TranscriberTheme.accentText)
                Text("Private and on-device")
                    .font(TranscriberTheme.calloutMedium())
                    .foregroundStyle(InsightsPalette.secondaryText)
            }
        }
    }

    private var rangeControls: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: TranscriberTheme.spacing12) {
                rangePicker
                refreshButton
                shareButton
            }
            VStack(alignment: .trailing, spacing: TranscriberTheme.spacing12) {
                rangePicker
                HStack(spacing: TranscriberTheme.spacing12) {
                    refreshButton
                    shareButton
                }
            }
        }
    }

    private var rangePicker: some View {
        // Tinted: a filter beside the page's primary Share button.
        TranscriberSegmentedControl(
            selection: Binding(
                get: { range },
                set: { newValue in range = newValue; loadGeneration += 1 }
            ),
            accessibilityLabel: "Time range",
            selectedKind: .tinted,
            title: \.label
        )
    }

    private var refreshButton: some View {
        Button {
            // Busy before the task starts, so a second click cannot queue another reload.
            guard !isRefreshing else { return }
            isRefreshing = true
            loadGeneration += 1
        } label: {
            Group {
                if isRefreshing {
                    ProgressView().controlSize(TranscriberTheme.controlSize(.small))
                } else {
                    TranscriberIcon(.arrowClockwise, size: TranscriberTheme.glyphMedium)
                }
            }
            .frame(width: rem(32), height: rem(32))
        }
        .buttonStyle(.transcriber(.quiet))
        .foregroundStyle(InsightsPalette.secondaryText)
        .disabled(isRefreshing)
        .help(isRefreshing ? "Refreshing local insights" : "Refresh local insights")
        .accessibilityLabel(isRefreshing ? "Refreshing local insights" : "Refresh local insights")
    }

    private var shareButton: some View {
        Button {
            isSharing = true
        } label: {
            Label { Text("Share") } icon: { TranscriberIcon(.export, size: TranscriberTheme.glyphMedium) }
                .labelStyle(.titleAndIcon)
                .font(TranscriberTheme.captionSemibold())
                .padding(.horizontal, TranscriberTheme.spacing12)
                .frame(minHeight: rem(28))
        }
        .buttonStyle(.transcriber(.primary))
        .fixedSize()
        .disabled(snapshot == nil)
        .help("Share an anonymous activity image")
        .accessibilityLabel("Share your activity")
    }

    private func hero(_ data: InsightsSnapshot) -> some View {
        TranscriberCard(style: .raised, inset: rem(26), accentSheen: LinearGradient(
            colors: [TranscriberTheme.accent.opacity(TranscriberTheme.opacitySubtle), TranscriberTheme.accent.opacity(TranscriberTheme.opacityFaint), .clear],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )) {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing24) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing6) {
                    Text("Your time with \(AppIdentity.displayName)")
                        .font(TranscriberTheme.title3Semibold())
                        .tracking(rem(-0.4))
                        .foregroundStyle(TranscriberTheme.textPrimary)
                    Text(data.lifetime.dictationWords.formatted())
                        .font(TranscriberTheme.font(size: InsightsMetrics.heroNumberSize, weight: .bold, design: .rounded))
                        .tracking(rem(-2.4))
                        .monospacedDigit()
                        .foregroundStyle(TranscriberTheme.textPrimary)
                    Text("Words dictated · all time")
                        .font(TranscriberTheme.font(size: InsightsMetrics.heroSubtitleSize, weight: .medium))
                        .foregroundStyle(InsightsPalette.secondaryText)
            }

            HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing8) {
                Text(data.lifetime.meetingWords.formatted())
                    .font(TranscriberTheme.font(size: InsightsMetrics.heroSecondaryNumberSize, weight: .bold, design: .rounded))
                    .monospacedDigit()
                Text("Words transcribed in meetings · all time")
                    .foregroundStyle(InsightsPalette.secondaryText)
            }

            HStack(spacing: 0) {
                heroDatum("Meetings", value: format(data.lifetime.meetings))
                divider
                heroDatum("Dictation pace", value: "\(Int(data.lifetime.averageWPM.rounded())) WPM")
                divider
                heroDatum("Current streak", value: dayCount(data.currentStreakDays))
                divider
                heroDatum("Longest streak", value: dayCount(data.longestStreakDays))
            }
        }
        }
    }

    private func activityPanel(_ data: InsightsSnapshot) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing20) {
            HStack(alignment: .firstTextBaseline) {
                panelTitle("DAILY ACTIVITY", subtitle: metric == .words ? "Words dictated each day" : "Meetings recorded each day")
                Spacer()
                // Tinted and compact: a view option in a panel header.
                TranscriberSegmentedControl(
                    selection: $metric,
                    accessibilityLabel: "Activity metric",
                    selectedKind: .tinted,
                    size: .compact,
                    title: \.label
                )
            }
            ActivityHeatmap(activity: data.dailyActivity, metric: metric, now: data.generatedAt)
                .id(data.range)
                .frame(minHeight: rem(156))
            HStack(spacing: TranscriberTheme.spacing8) {
                Text("QUIET")
                ForEach(0..<5, id: \.self) { level in
                    RoundedRectangle(cornerRadius: InsightsMetrics.heatmapSquareCorner)
                        .fill(InsightsPalette.intensity(level))
                        .frame(width: rem(15), height: rem(15))
                }
                Text("LOUD")
            }
            .font(TranscriberTheme.metadata())
            .tracking(rem(1.2))
            .foregroundStyle(InsightsPalette.tertiaryText)
        }
        .insightsPanel()
    }

    private func attributionPanel(_ data: InsightsSnapshot) -> some View {
        let models = data.modelUsage.filter { $0.id != "unknown" }
        let unrecordedSessions = data.modelUsage.first { $0.id == "unknown" }?.sessions ?? 0
        return VStack(alignment: .leading, spacing: TranscriberTheme.spacing20) {
            panelTitle("YOUR DICTATION HABITS", subtitle: "Sessions in the selected time period")
            if models.isEmpty {
                usageRanking("Apps", rows: data.appUsage, showsAppIcons: true)
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .top, spacing: InsightsMetrics.rankingColumnSpacing) {
                        usageRanking("Models", rows: models).frame(minWidth: rem(260))
                        usageRanking("Apps", rows: data.appUsage, showsAppIcons: true).frame(minWidth: rem(260))
                    }
                    VStack(alignment: .leading, spacing: TranscriberTheme.spacing24) {
                        usageRanking("Models", rows: models)
                        usageRanking("Apps", rows: data.appUsage, showsAppIcons: true)
                    }
                }
            }
            if unrecordedSessions > 0 {
                Text("Model not recorded for \(unrecordedSessions.formatted()) earlier or synced sessions. New dictations on this Mac will appear here by model.")
                    .font(TranscriberTheme.metadataRegular())
                    .foregroundStyle(InsightsPalette.tertiaryText)
            }
        }
        .insightsPanel()
    }

    private func usageRanking(_ title: String, rows: [InsightsUsage], showsAppIcons: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            Text(title).font(TranscriberTheme.font(.headline))
            if rows.isEmpty {
                Text("No dictations in this period")
                    .foregroundStyle(InsightsPalette.secondaryText)
            }
            ForEach(rows.prefix(5)) { row in
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing6) {
                    HStack {
                        usageIdentity(row, showsAppIcon: showsAppIcons)
                        Spacer()
                        Text("\(row.sessions.formatted()) sessions · \(row.words.formatted()) words")
                            .font(TranscriberTheme.font(.caption)).foregroundStyle(InsightsPalette.secondaryText)
                    }
                    ProgressView(value: Double(row.sessions), total: Double(max(rows.first?.sessions ?? 1, 1)))
                        .tint(TranscriberTheme.accent)
                }
            }
            if rows.count > 5 {
                DisclosureGroup("All \(rows.count) \(title.lowercased())") {
                    ForEach(rows.dropFirst(5)) { row in
                        HStack {
                            usageIdentity(row, showsAppIcon: showsAppIcons)
                            Spacer()
                            Text("\(row.sessions.formatted()) sessions · \(row.words.formatted()) words")
                                .foregroundStyle(InsightsPalette.secondaryText)
                        }.font(TranscriberTheme.font(.caption)).padding(.vertical, TranscriberTheme.spacing4)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func usageIdentity(_ row: InsightsUsage, showsAppIcon: Bool) -> some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            if showsAppIcon {
                TargetApplicationIconView(appName: row.name,
                    bundleIdentifier: row.id.hasPrefix("bundle:") ? String(row.id.dropFirst(7)) : nil,
                    size: rem(22))
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: InsightsMetrics.stackedTextSpacing) {
                Text(row.name).lineLimit(1).help(row.name)
                if !showsAppIcon, let route = modelRoute(row) {
                    Text(route)
                        .font(TranscriberTheme.font(.caption2))
                        .foregroundStyle(InsightsPalette.tertiaryText)
                        .lineLimit(1)
                        .help(row.endpoint ?? route)
                }
            }
        }
    }

    private func modelRoute(_ row: InsightsUsage) -> String? {
        switch row.backend {
        case "openai-realtime":
            return "OpenAI · " + (row.endpoint.flatMap { URL(string: $0)?.host } ?? "Endpoint not recorded")
        case .some(let backend):
            if let endpoint = row.endpoint { return URL(string: endpoint)?.host ?? endpoint }
            return "On-device · \(backend)"
        case .none: return nil
        }
    }

    private func curiosities(_ data: InsightsSnapshot) -> some View {
        InsightsCuriositiesView(isExpanded: $showsCuriosities) {
            try await loadCuriosity(data.range, data.generatedAt)
        }
        // Refreshes and range changes create a fresh cache; disclosure changes do not.
        .id(data.generatedAt)
    }

    private func usagePanel(_ data: InsightsSnapshot) -> some View {
        let total = max(data.selected.totalWords, 1)
        let dictationShare = Double(data.selected.dictationWords) / Double(total)
        return HStack(spacing: TranscriberTheme.spacing20) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing20) {
                panelTitle("DICTATIONS AND MEETINGS", subtitle: "Activity for the selected time period")
                HStack(alignment: .lastTextBaseline, spacing: TranscriberTheme.spacing8) {
                    Text(format(data.selected.dictationWords))
                        .font(TranscriberTheme.font(size: InsightsMetrics.panelFigureSize, weight: .bold, design: .rounded))
                        .tracking(rem(-1.5))
                        .monospacedDigit()
                    Text("words dictated")
                        .foregroundStyle(InsightsPalette.tertiaryText)
                }
                GeometryReader { geometry in
                    HStack(spacing: TranscriberTheme.spacing4) {
                        RoundedRectangle(cornerRadius: InsightsMetrics.usageBarCorner)
                            .fill(TranscriberTheme.accent)
                            .frame(width: max(rem(4), geometry.size.width * dictationShare))
                        RoundedRectangle(cornerRadius: InsightsMetrics.usageBarCorner)
                            .fill(TranscriberTheme.accent.opacity(TranscriberTheme.opacityMedium))
                    }
                }
                .frame(height: rem(12))
                HStack {
                    usageLegend("Dictated words", data.selected.dictationWords, TranscriberTheme.accent)
                    Spacer()
                    usageLegend("Meeting words", data.selected.meetingWords, TranscriberTheme.accent.opacity(TranscriberTheme.opacityMedium))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
                Text("OVERVIEW")
                    .font(TranscriberTheme.captionSemibold()).tracking(rem(0.6))
                    .foregroundStyle(TranscriberTheme.textSecondary)
                readout("Dictation sessions", format(data.selected.dictationSessions))
                readout("Completed meetings", format(data.selected.meetings))
                readout("Dictation pace", "\(Int(data.selected.averageWPM.rounded())) WPM")
                readout("Active days", format(data.activeDaysInRange))
            }
            .padding(TranscriberTheme.spacing20)
            .frame(width: rem(300), alignment: .leading)
            .background(TranscriberTheme.backgroundDeep.opacity(TranscriberTheme.opacityStrong))
            .clipShape(RoundedRectangle(cornerRadius: InsightsMetrics.overviewCardCorner))
            .overlay(RoundedRectangle(cornerRadius: InsightsMetrics.overviewCardCorner).stroke(TranscriberTheme.surfaceBorder))
        }
        .insightsPanel()
    }

    private func streakPanel(_ data: InsightsSnapshot) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing20) {
            panelTitle("STREAKS", subtitle: "Your consecutive dictation days")
            HStack(spacing: 0) {
                streakDatum(data.currentStreakDays, label: "Current streak")
                divider
                streakDatum(data.longestStreakDays, label: "Longest streak")
                divider
                streakDatum(data.activeDaysInRange, label: "Active in this period")
            }
            if data.currentStreakDays == 0 {
                Text("Dictate today to start a new streak.")
                    .font(TranscriberTheme.font(.caption))
                    .foregroundStyle(InsightsPalette.secondaryText)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .insightsPanel()
    }

    private func cotypistPanel(_ data: InsightsCotypistTotals) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing20) {
            panelTitle("COTYPIST", subtitle: "Suggestions you accepted as you typed")
            HStack(spacing: 0) {
                cotypistDatum(data.wordsAccepted.formatted(), label: "Words written for you")
                divider
                cotypistDatum(data.suggestionsAccepted.formatted(), label: "Suggestions accepted")
                if let rate = data.acceptanceRate {
                    divider
                    cotypistDatum(rate.formatted(.percent.precision(.fractionLength(0))),
                                  label: rangeDays(range) > data.rateDays ? "Taken, last \(data.rateDays) days" : "Of suggestions shown")
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .insightsPanel()
    }

    private func rangeDays(_ range: InsightsRange) -> Int {
        switch range {
        case .thirtyDays: 30
        case .ninetyDays: 90
        case .twelveMonths: 365
        case .allTime: .max
        }
    }

    private func cotypistDatum(_ value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing6) {
            Text(value)
                .font(TranscriberTheme.font(size: InsightsMetrics.datumFigureSize, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(TranscriberTheme.accentText)
            Text(label)
                .font(TranscriberTheme.font(.caption))
                .foregroundStyle(InsightsPalette.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, TranscriberTheme.spacing16)
    }

    private func streakDatum(_ count: Int, label: String) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing6) {
            HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing6) {
                Text(count.formatted())
                    .font(TranscriberTheme.font(size: InsightsMetrics.datumFigureSize, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(TranscriberTheme.accentText)
                Text(count == 1 ? "day" : "days")
                    .font(TranscriberTheme.font(.caption))
                    .foregroundStyle(InsightsPalette.secondaryText)
            }
            Text(label)
                .font(TranscriberTheme.font(.caption))
                .foregroundStyle(InsightsPalette.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, TranscriberTheme.spacing16)
    }

    private func wordClouds(_ data: InsightsSnapshot) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
            panelTitle("MOST-USED WORDS", subtitle: "Common words from your dictations and meetings")
            HStack(alignment: .top, spacing: TranscriberTheme.spacing16) {
                WordCloudPanel(title: "DICTATIONS", icon: "waveform", words: data.dictationWords)
                WordCloudPanel(title: "MEETINGS", icon: "person.2.wave.2", words: data.meetingWords)
            }
        }
    }

    private var loadingState: some View {
        VStack(spacing: TranscriberTheme.spacing20) {
            InsightsLoadingStatus()
            ForEach(0..<4, id: \.self) { index in
                RoundedRectangle(cornerRadius: TranscriberCardStyle.raised.radius)
                    .fill(TranscriberTheme.backgroundRaised)
                    .frame(height: index == 0 ? rem(235) : rem(190))
                    .overlay(alignment: .topLeading) {
                        VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
                            RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall).fill(TranscriberTheme.surfacePrimary).frame(width: rem(130), height: rem(12))
                            RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall).fill(TranscriberTheme.surfacePrimary).frame(width: rem(230), height: rem(30))
                        }.padding(TranscriberTheme.spacing24)
                    }
                    .opacity(TranscriberTheme.opacityHeavy)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Calculating local insights")
    }

    private func errorState(_ message: String) -> some View {
        VStack(spacing: TranscriberTheme.spacing16) {
            TranscriberIcon(.waveform, size: TranscriberTheme.glyphDisplay, weight: .display, badge: .warning)
                .foregroundStyle(TranscriberTheme.accentText)
            Text("Insights could not be calculated")
                .font(TranscriberTheme.title3())
            Text(message)
                .font(TranscriberTheme.callout())
                .foregroundStyle(InsightsPalette.secondaryText)
            Button("Try Again") { loadGeneration += 1 }
        }
        .frame(maxWidth: .infinity, minHeight: rem(320))
        .insightsPanel()
    }

    /// A refresh of the same range keeps the current snapshot visible behind a local busy
    /// indicator; a different range clears it so old figures are never shown under a new label.
    private func refresh() async {
        let generation = loadGeneration
        isRefreshing = true
        defer { if loadGeneration == generation { isRefreshing = false } }
        if snapshotRange != range { snapshot = nil }
        errorMessage = nil
        let requestedRange = range
        do {
            let result = try await loadSnapshot(requestedRange)
            try Task.checkCancellation()
            guard loadGeneration == generation else { return }
            snapshot = result
            snapshotRange = requestedRange
        } catch is CancellationError {
            return
        } catch {
            guard !Task.isCancelled, loadGeneration == generation else { return }
            errorMessage = error.localizedDescription
        }
    }

    private var insightsBackground: some View {
        ZStack {
            TranscriberTheme.backgroundBase
            LinearGradient(
                colors: [TranscriberTheme.accent.opacity(TranscriberTheme.opacityFaint), .clear, TranscriberTheme.accent.opacity(TranscriberTheme.opacityFaint)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }.ignoresSafeArea()
    }

    private var panelBorder: some View {
        RoundedRectangle(cornerRadius: InsightsMetrics.panelBorderCorner)
            .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1)
    }

    private var divider: some View {
        Rectangle().fill(TranscriberTheme.surfaceBorder).frame(width: 1, height: rem(42))
    }

    private func heroDatum(_ label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
            Text(value).font(TranscriberTheme.title3Semibold()).monospacedDigit()
            Text(label.uppercased()).font(TranscriberTheme.captionSemibold()).tracking(rem(0.6)).foregroundStyle(TranscriberTheme.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, TranscriberTheme.spacing16)
    }

    private func panelTitle(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
            Text(title).font(TranscriberTheme.sectionHeading()).tracking(rem(1.8)).foregroundStyle(TranscriberTheme.textPrimary)
            Text(subtitle).font(TranscriberTheme.caption()).foregroundStyle(InsightsPalette.secondaryText)
        }
    }

    private func usageLegend(_ label: String, _ value: Int, _ color: Color) -> some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            Circle().fill(color).frame(width: rem(7), height: rem(7))
            Text(label).foregroundStyle(InsightsPalette.secondaryText)
            Text(format(value)).fontWeight(.semibold).monospacedDigit()
        }.font(TranscriberTheme.caption())
    }

    private func readout(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).foregroundStyle(InsightsPalette.tertiaryText)
            Spacer()
            Text(value).foregroundStyle(TranscriberTheme.textPrimary).monospacedDigit()
        }.font(TranscriberTheme.captionMedium())
    }

    private func format(_ value: Int) -> String { value.formatted(.number.notation(.compactName)) }

    private func dayCount(_ value: Int) -> String { "\(value) \(value == 1 ? "day" : "days")" }
}

// MARK: - 3. INSIGHTS LOADING COPY
enum InsightsLoadingCopy {
    static let messages = [
        "Calculating your private activity history",
        "Insights are computed on this Mac and never uploaded",
        "Your transcripts and statistics stay under your control",
        "Hybrid AI works best when you choose what stays local",
    ]
}

// MARK: - 4. INSIGHTS LOADING STATUS
private struct InsightsLoadingStatus: View {
    @State private var messageIndex = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TranscriberCard(style: .raised, inset: rem(16)) {
        HStack(spacing: TranscriberTheme.spacing16) {
            ProgressView()
                .controlSize(TranscriberTheme.controlSize(.small))
                .tint(TranscriberTheme.accent)

            VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                Text("Building your Insights")
                    .font(TranscriberTheme.headline())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                ZStack(alignment: .leading) {
                    Text(InsightsLoadingCopy.messages[messageIndex])
                        .id(messageIndex)
                        .transition(.opacity)
                }
                .font(TranscriberTheme.captionMedium())
                .foregroundStyle(InsightsPalette.secondaryText)
            }
            Spacer()
            TranscriberIcon(.shieldCheck, size: TranscriberTheme.glyphLarge, weight: .state)
                .foregroundStyle(TranscriberTheme.accentText)
        }
        .padding(.horizontal, TranscriberTheme.spacing4)
        }
        .task {
            guard !reduceMotion else { return }
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 2_200_000_000)
                guard !Task.isCancelled else { return }
                withAnimation(.easeInOut(duration: 0.28)) {
                    messageIndex = (messageIndex + 1) % InsightsLoadingCopy.messages.count
                }
            }
        }
    }
}

// MARK: - 5. INSIGHTS INITIAL SCROLL GATE
struct InsightsInitialScrollGate {
    private(set) var hasScrolled = false

    mutating func consume(hasSnapshot: Bool) -> Bool {
        guard hasSnapshot, !hasScrolled else { return false }
        hasScrolled = true
        return true
    }
}

// MARK: - 6. INSIGHTS METRIC
private enum InsightsMetric: CaseIterable {
    case words, meetings
    var label: String {
        switch self {
        case .words: return "Dictated"
        case .meetings: return "Meetings"
        }
    }
}

// MARK: - 7. INSIGHTS PALETTE
private enum InsightsPalette {
    /// The labels under each figure follow the theme; only the heatmap and chart fills
    /// keep their accent opacities.
    static var secondaryText: Color { TranscriberTheme.textSecondary }
    static var tertiaryText: Color { TranscriberTheme.textTertiary }

    static func intensity(_ level: Int) -> Color {
        switch level {
        case 1: return TranscriberTheme.accent.opacity(0.24)
        case 2: return TranscriberTheme.accent.opacity(0.48)
        case 3: return TranscriberTheme.accent.opacity(0.72)
        case 4...: return TranscriberTheme.accent
        default: return TranscriberTheme.surfacePrimary.opacity(0.62)
        }
    }
}

// MARK: - 8. ACTIVITY HEATMAP CALENDAR LAYOUT
enum ActivityHeatmapCalendarLayout {
    static func currentMonthIndex(weeks: [[InsightsDailyActivity]], now: Date, calendar: Calendar) -> Int? {
        let current = weeks.indices.filter { index in
            weeks[index].contains { calendar.isDate($0.date, equalTo: now, toGranularity: .month) }
        }
        guard !current.isEmpty else { return weeks.indices.last }
        return current[current.count / 2]
    }

    static func weeks(
        from activity: [InsightsDailyActivity],
        calendar: Calendar
    ) -> [[InsightsDailyActivity]] {
        Dictionary(grouping: activity) { day -> Date in
            let startOfDay = calendar.startOfDay(for: day.date)
            let daysSinceSunday = calendar.component(.weekday, from: startOfDay) - 1
            return calendar.date(byAdding: .day, value: -daysSinceSunday, to: startOfDay) ?? startOfDay
        }
        .sorted { $0.key < $1.key }
        .map { _, days in days.sorted { $0.date < $1.date } }
    }

    static func monthMarker(
        for week: [InsightsDailyActivity],
        at index: Int,
        calendar: Calendar
    ) -> Date? {
        if let monthStart = week.first(where: { calendar.component(.day, from: $0.date) == 1 }) {
            return monthStart.date
        }
        return index == 0 ? week.first?.date : nil
    }
}

// MARK: - 9. ACTIVITY HEATMAP
private struct ActivityHeatmap: View {
    let activity: [InsightsDailyActivity]
    let metric: InsightsMetric
    let now: Date
    private let cell: CGFloat = rem(14)
    private let gap: CGFloat = rem(4)
    private let monthLabelHeight: CGFloat = rem(14)
    private let weekdayLabels = ["", "Mon", "", "Wed", "", "Fri", ""]

    var body: some View {
        GeometryReader { geometry in
            ScrollViewReader { proxy in
                HStack(alignment: .top, spacing: TranscriberTheme.spacing8) {
                    VStack(alignment: .trailing, spacing: gap) {
                        Color.clear.frame(width: rem(24), height: monthLabelHeight)
                        ForEach(Array(weekdayLabels.enumerated()), id: \.offset) { _, label in
                            Text(label)
                                .font(TranscriberTheme.metadata())
                                .foregroundStyle(InsightsPalette.tertiaryText)
                                .frame(width: rem(24), height: cell, alignment: .trailing)
                        }
                    }

                    ScrollView(.horizontal, showsIndicators: true) {
                        HStack(alignment: .top, spacing: gap) {
                            ForEach(Array(weeks.enumerated()), id: \.offset) { index, week in
                                VStack(alignment: .leading, spacing: gap) {
                                    Color.clear
                                        .frame(width: cell, height: monthLabelHeight)
                                        .overlay(alignment: .leading) {
                                            if let marker = ActivityHeatmapCalendarLayout.monthMarker(
                                                for: week,
                                                at: index,
                                                calendar: calendar
                                            ) {
                                                Text(marker.formatted(.dateTime.month(.abbreviated)))
                                                    .font(TranscriberTheme.metadata())
                                                    .foregroundStyle(InsightsPalette.tertiaryText)
                                                    .fixedSize()
                                            }
                                        }
                                    VStack(spacing: gap) {
                                        ForEach(0..<7, id: \.self) { weekday in
                                            if let day = week.first(where: {
                                                calendar.component(.weekday, from: $0.date) - 1 == weekday
                                            }) {
                                                cellView(day)
                                            } else {
                                                Color.clear.frame(width: cell, height: cell)
                                            }
                                        }
                                    }
                                }
                                .id(index)
                            }
                        }
                        .padding(.vertical, TranscriberTheme.spacing4)
                    }
                    .onAppear { scrollToCurrentMonth(proxy) }
                    .onChange(of: geometry.size.width) { _, _ in scrollToCurrentMonth(proxy) }
                    .onChange(of: activity) { _, _ in scrollToCurrentMonth(proxy) }
                }
                .frame(width: min(geometry.size.width, rem(32) + CGFloat(weeks.count) * (cell + gap) - gap))
                .frame(maxWidth: .infinity)
                .accessibilityLabel("Daily \(metric.label.lowercased()) activity")
            }
        }
    }

    private func scrollToCurrentMonth(_ proxy: ScrollViewProxy) {
        guard let index = ActivityHeatmapCalendarLayout.currentMonthIndex(
            weeks: weeks, now: now, calendar: calendar) else { return }
        DispatchQueue.main.async { proxy.scrollTo(index, anchor: .center) }
    }

    private var calendar: Calendar { Calendar.current }

    private var weeks: [[InsightsDailyActivity]] {
        ActivityHeatmapCalendarLayout.weeks(from: activity, calendar: calendar)
    }

    private var maximum: Int {
        max(1, activity.map(value).max() ?? 1)
    }

    private func value(_ day: InsightsDailyActivity) -> Int {
        switch metric {
        case .words: return day.dictationWords
        case .meetings: return day.meetings
        }
    }

    private func level(_ count: Int) -> Int {
        guard count > 0 else { return 0 }
        let ratio = log(Double(count) + 1) / log(Double(maximum) + 1)
        return min(4, max(1, Int(ceil(ratio * 4))))
    }

    private func cellView(_ day: InsightsDailyActivity) -> some View {
        let count = value(day)
        return ActivityHeatmapCell(
            day: day,
            count: count,
            metric: metric,
            level: level(count),
            size: cell
        )
    }
}

// MARK: - 10. ACTIVITY HEATMAP CELL
private struct ActivityHeatmapCell: View {
    let day: InsightsDailyActivity
    let count: Int
    let metric: InsightsMetric
    let level: Int
    let size: CGFloat
    @State private var isHovered = false

    private var dateText: String {
        day.date.formatted(.dateTime.weekday(.wide).month(.abbreviated).day().year())
    }

    private var countText: String {
        switch metric {
        case .words:
            return count == 1 ? "1 word dictated" : "\(count.formatted()) words dictated"
        case .meetings:
            return count == 1 ? "1 meeting" : "\(count.formatted()) meetings"
        }
    }

    var body: some View {
        RoundedRectangle(cornerRadius: InsightsMetrics.heatmapSquareCorner)
            .fill(InsightsPalette.intensity(level))
            .frame(width: size, height: size)
            .overlay {
                if count > 0 {
                    Circle().fill(TranscriberTheme.textPrimary.opacity(TranscriberTheme.opacityMedium)).frame(width: rem(2.5), height: rem(2.5))
                }
            }
            .overlay {
                if isHovered {
                    RoundedRectangle(cornerRadius: InsightsMetrics.heatmapSquareCorner)
                        .strokeBorder(InsightsPalette.secondaryText, lineWidth: rem(1.5))
                }
            }
            .onHover { isHovered = $0 }
            .popover(isPresented: $isHovered, attachmentAnchor: .rect(.bounds), arrowEdge: .bottom) {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                    Text(countText)
                        .font(TranscriberTheme.captionSemibold())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                    Text(dateText)
                        .font(TranscriberTheme.metadataRegular())
                        .foregroundStyle(InsightsPalette.secondaryText)
                }
                .padding(.horizontal, TranscriberTheme.spacing12)
                .padding(.vertical, TranscriberTheme.spacing8)
                .fixedSize()
                .allowsHitTesting(false)
            }
            .focusable(true)
            .accessibilityElement()
            .accessibilityLabel("\(dateText), \(countText)")
    }
}

// MARK: - 11. WORD CLOUD PANEL
private struct WordCloudPanel: View {
    let title: String
    let icon: String
    let words: [InsightsWordFrequency]

    var body: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
            Label { Text(title) } icon: { TranscriberStoredIcon(symbol: icon, size: TranscriberTheme.glyphMedium) }
                .font(TranscriberTheme.metadata())
                .tracking(rem(1.5))
                .foregroundStyle(InsightsPalette.tertiaryText)
            if words.isEmpty {
                Text("No words to show for this time period.")
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(InsightsPalette.tertiaryText)
                    .frame(maxWidth: .infinity, minHeight: rem(120), alignment: .center)
            } else {
                WordFlowLayout(spacing: InsightsMetrics.wordFlowSpacing) {
                    ForEach(displayedWords) { item in
                        Text(item.word)
                            .font(TranscriberTheme.font(
                                size: InsightsWordCloudSizing.fontSize(for: item, displayedWords: displayedWords),
                                weight: item.count == displayedWords.first?.count ? .bold : .medium,
                                design: .rounded
                            ))
                            .foregroundStyle(wordColor(item))
                            .help("Used \(item.count.formatted()) times")
                            .accessibilityLabel("\(item.word), used \(item.count.formatted()) times")
                    }
                }
                .frame(maxWidth: .infinity, minHeight: rem(150), alignment: .topLeading)
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .insightsPanel()
    }

    private var displayedWords: [InsightsWordFrequency] {
        Array(words.prefix(32))
    }

    private func wordColor(_ item: InsightsWordFrequency) -> Color {
        guard item.id != words.first?.id else { return TranscriberTheme.recording }
        return item.count >= (words.first?.count ?? 0) / 2 ? TranscriberTheme.accent : InsightsPalette.secondaryText
    }
}

// MARK: - 12. INSIGHTS WORD CLOUD SIZING
/// Returns unzoomed points: `TranscriberTheme.font(size:)` applies the zoom when it builds the font.
enum InsightsWordCloudSizing {
    static func fontSize(for item: InsightsWordFrequency, displayedWords: [InsightsWordFrequency]) -> CGFloat {
        let high = max(1, displayedWords.first?.count ?? 1)
        let low = max(1, displayedWords.last?.count ?? 1)
        guard high > low else { return 18 }
        let ratio = log(Double(item.count - low + 1)) / log(Double(high - low + 1))
        return 13 + CGFloat(ratio) * 20
    }
}

// MARK: - 13. WORD FLOW LAYOUT
struct WordFlowLayout: Layout {
    let spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        layout(proposal: proposal, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = layout(proposal: ProposedViewSize(width: bounds.width, height: proposal.height), subviews: subviews)
        for (index, point) in result.points.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + point.x, y: bounds.minY + point.y), anchor: .topLeading, proposal: .unspecified)
        }
    }

    func layout(sizes: [CGSize], width: CGFloat) -> (size: CGSize, points: [CGPoint]) {
        var points: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        for size in sizes {
            if x > 0, x + size.width > width {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            points.append(CGPoint(x: x, y: y))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return (CGSize(width: width, height: y + rowHeight), points)
    }

    private func layout(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, points: [CGPoint]) {
        layout(
            sizes: subviews.map { $0.sizeThatFits(.unspecified) },
            width: proposal.width ?? rem(420)
        )
    }
}

// MARK: - 14. INSIGHTS RANGE EXTENSION
private extension InsightsRange {
    var label: String {
        switch self {
        case .thirtyDays: return "30 days"
        case .ninetyDays: return "90 days"
        case .twelveMonths: return "12 months"
        case .allTime: return "All time"
        }
    }
}

// MARK: - 15. VIEW EXTENSION
private extension View {
    func insightsPanel() -> some View {
        TranscriberCard(style: .raised, inset: rem(24),
                   fill: TranscriberTheme.backgroundRaised.opacity(TranscriberTheme.opacityHeavy)) {
            self
        }
        .shadow(color: TranscriberTheme.shadow.opacity(TranscriberTheme.opacityFaint), radius: rem(14), y: rem(7))
    }
}

// MARK: - 16. INSIGHTS CURIOSITY MODEL
/// Caches even an empty result for this snapshot, and rejects cancelled completions.
@MainActor
final class InsightsCuriosityModel: ObservableObject {
    @Published private(set) var value: Double?
    @Published private(set) var isLoaded = false
    @Published private(set) var errorMessage: String?

    func load(isExpanded: Bool, using loader: () async throws -> Double?) async {
        guard isExpanded, !isLoaded else { return }
        do {
            try Task.checkCancellation()
            errorMessage = nil
            let result = try await loader()
            try Task.checkCancellation()
            value = result
            isLoaded = true
        } catch is CancellationError {
            // Closing or replacing the snapshot cancels the query without caching a result.
        } catch {
            guard !Task.isCancelled else { return }
            errorMessage = "Couldn't load this curiosity. Try again."
        }
    }
}

// MARK: - 17. INSIGHTS CURIOSITIES VIEW
private struct InsightsCuriositiesView: View {
    @Binding var isExpanded: Bool
    let load: () async throws -> Double?
    @StateObject private var model = InsightsCuriosityModel()
    @State private var retryGeneration = 0

    private struct Request: Equatable {
        let isExpanded: Bool
        let retryGeneration: Int
    }

    var body: some View {
        DisclosureGroup("Curiosities", isExpanded: $isExpanded) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing12) {
                    if let value = model.value {
                        Text(value.formatted(.number.precision(.fractionLength(0...1))))
                            .font(TranscriberTheme.font(size: InsightsMetrics.curiosityFigureSize, weight: .bold, design: .rounded))
                            .foregroundStyle(TranscriberTheme.accentText)
                    }
                    Text("English words before a language switch")
                        .font(TranscriberTheme.font(.headline))
                }
                if let error = model.errorMessage {
                    Text(error)
                        .font(TranscriberTheme.font(.callout))
                    Button("Try Again") { retryGeneration += 1 }
                } else if !model.isLoaded {
                    ProgressView("Loading curiosity…")
                        .controlSize(TranscriberTheme.controlSize(.small))
                } else if model.value == nil {
                    Text("No eligible language switches recorded yet.")
                        .font(TranscriberTheme.font(.callout))
                }
                Text("Just for fun: the median English stretch in Bodhan Flex Mixed dictations during this period. Estimated on this Mac from the original transcript; Romanized switches may be missed.")
                    .font(TranscriberTheme.font(.caption))
                    .foregroundStyle(InsightsPalette.secondaryText)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, TranscriberTheme.spacing12)
        }
        .font(TranscriberTheme.font(.caption))
        .foregroundStyle(InsightsPalette.secondaryText)
        .tint(TranscriberTheme.accent)
        .insightsPanel()
        .task(id: Request(isExpanded: isExpanded, retryGeneration: retryGeneration)) {
            await model.load(isExpanded: isExpanded, using: load)
        }
    }

}

// MARK: - 18. INSIGHTS METRICS
/// Unzoomed point sizes for the Insights display figures and local lengths for its chart shapes
/// and spacing. The theme applies the window zoom when it builds a font or reads a length.
private enum InsightsMetrics {
    static let heroNumberSize: CGFloat = 58
    static let heroSecondaryNumberSize: CGFloat = 30
    static let panelFigureSize: CGFloat = 40
    static let datumFigureSize: CGFloat = 32
    static let curiosityFigureSize: CGFloat = 28
    static let heroSubtitleSize: CGFloat = 15

    static var stackedTextSpacing: CGFloat { rem(2) }
    static var wordFlowSpacing: CGFloat { rem(9) }
    static var rankingColumnSpacing: CGFloat { rem(28) }
    static var heatmapSquareCorner: CGFloat { rem(3) }
    static var usageBarCorner: CGFloat { rem(4) }
    static var overviewCardCorner: CGFloat { rem(10) }
    static var panelBorderCorner: CGFloat { rem(14) }
}
