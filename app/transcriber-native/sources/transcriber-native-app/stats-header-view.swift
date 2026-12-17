// ───────────────────────────────────────────────────────────────
// MODULE: Stats Header View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import TranscriberCore

struct StatsHeaderView: View {
    let dictationStats: DictationStats
    let meetingStats: MeetingStats
    var showsMeetingStat = true
    var tracksInsightsFeatureTour = false
    let onSelect: (InsightsSection) -> Void

    @ViewBuilder
    var body: some View {
        if tracksInsightsFeatureTour {
            cards
                .featureTourTarget(.insightsEntry)
        } else {
            cards
        }
    }

    private var cards: some View {
        HStack(spacing: TranscriberTheme.spacing16) {
            StatCard(
                icon: "flame.fill",
                iconColor: TranscriberTheme.textSecondary,
                value: "\(dictationStats.currentStreakDays)",
                label: "day streak",
                accessibilityHint: "Open streak insights",
                action: { onSelect(.streak) }
            )
            StatCard(
                icon: "character.cursor.ibeam",
                iconColor: TranscriberTheme.textSecondary,
                value: formatWordCount(dictationStats.totalWords),
                label: "words dictated",
                accessibilityHint: "Open word activity insights",
                action: { onSelect(.words) }
            )
            StatCard(
                icon: "gauge.with.dots.needle.33percent",
                iconColor: TranscriberTheme.textSecondary,
                value: String(format: "%.0f", dictationStats.averageWPM),
                label: "avg WPM",
                accessibilityHint: "Open speaking pace insights",
                action: { onSelect(.pace) }
            )
            if showsMeetingStat {
                StatCard(
                    icon: "person.2.fill",
                    iconColor: TranscriberTheme.textSecondary,
                    value: "\(meetingStats.totalMeetings)",
                    label: "meetings",
                    accessibilityHint: "Open meeting insights",
                    action: { onSelect(.meetings) }
                )
            }
        }
        .padding(.horizontal, TranscriberTheme.pageInset)
        .padding(.vertical, TranscriberTheme.spacing16)
    }

    private func formatWordCount(_ count: Int) -> String {
        if count >= 1000 {
            return String(format: "%.1fk", Double(count) / 1000.0)
        }
        return "\(count)"
    }
}

private struct StatCard: View {
    let icon: String
    let iconColor: Color
    let value: String
    let label: String
    let accessibilityHint: String
    let action: () -> Void
    @State private var isHovered = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: action) {
            VStack(spacing: TranscriberTheme.spacing8) {
                Image(systemName: icon)
                    .font(.system(size: rem(20)))
                    .foregroundStyle(iconColor)
                Text(value)
                    .font(TranscriberTheme.title2())
                    .monospacedDigit()
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .contentTransition(.numericText())
                Text(label)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textSecondary)
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(TranscriberTheme.spacing16)
            .background(isHovered ? TranscriberTheme.backgroundHover : TranscriberTheme.backgroundRaised)
            .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
            .overlay(
                RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                    .strokeBorder(isHovered ? TranscriberTheme.textSecondary : TranscriberTheme.surfaceBorder, lineWidth: 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(InsightsStatButtonStyle(reduceMotion: reduceMotion))
        .onHover { hovering in
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.12)) { isHovered = hovering }
        }
        .help(accessibilityHint)
        .accessibilityLabel("\(value) \(label)")
        .accessibilityHint(accessibilityHint)
    }
}

private struct InsightsStatButtonStyle: ButtonStyle {
    let reduceMotion: Bool

    func makeBody(configuration: Configuration) -> some View {
        InsightsStatTile(configuration: configuration, reduceMotion: reduceMotion)
    }
}

private struct InsightsStatTile: View {
    let configuration: ButtonStyleConfiguration
    let reduceMotion: Bool
    @Environment(\.isFocused) private var isFocused

    var body: some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.98 : 1)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.1), value: configuration.isPressed)
            .overlay {
                if isFocused {
                    RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                        .strokeBorder(TranscriberTheme.accentText, lineWidth: rem(2))
                        .allowsHitTesting(false)
                }
            }
    }
}
