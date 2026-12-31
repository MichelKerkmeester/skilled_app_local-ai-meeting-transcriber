// ───────────────────────────────────────────────────────────────
// MODULE: Settings Repair Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Settings, Shortcuts, onboarding, the Stop card and the Models pane: one look for one kind of
// thing, whole words, and no sentence that asks for what is already done.
import AppKit
import Foundation
import SwiftUI
import Testing
@testable import TranscriberApp
@testable import TranscriberCore

private func pageSource(_ name: String) throws -> String {
    let folder = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        .deletingLastPathComponent().deletingLastPathComponent()
        .appendingPathComponent("sources/native-app")
    return try String(contentsOf: folder.appendingPathComponent(name), encoding: .utf8)
}

/// The lines from the first line that holds `start` up to `length` characters on.
private func part(_ source: String, from start: String, length: Int = 1200) -> String {
    guard let found = source.range(of: start) else { return "" }
    return String(source[found.lowerBound...].prefix(length))
}

@Suite("Recording confirmation looks")
@MainActor
struct RecordingConfirmationLooksTests {
    @Test("Only the choice that deletes looks like a delete on the Stop card")
    func stopCardMarksTheDelete() throws {
        let warning = StopRecordingWarning(meetingTitle: "Fixture standup")
        let alert = TranscriberController.stopRecordingAlert(for: warning)
        let card = try #require((alert as? TranscriberConfirmationAlert)?.content)
        #expect(card.choices.map(\.role) == [.positive, .cancel, .destructive])
        #expect(card.choices.map(\.title) == ["Save & Process", "Cancel", "Discard recording"])
    }
}

@Suite("Settings pages say one thing one way")
struct SettingsRepairTests {
    @Test("Both folds of the Meetings pane draw as rows")
    func foldsDrawAsRows() throws {
        let source = try pageSource("settings-view.swift")
        #expect(source.contains("settingsDetails(SettingsCopy.Meetings.hookDetails, showsAsRow: true)"))
    }

    @Test("The app context sentence names no control the row does not have")
    func appContextSentence() {
        #expect(SettingsCopy.Common.screenContextAccessibilityRequired
            == "Grant Accessibility to use this.")
    }

    @Test("The artwork quality label reads like every other row label")
    func artworkQualityLabel() throws {
        let label = part(try pageSource("appearance-view.swift"),
                         from: "Text(SettingsCopy.AppearanceView.artworkQuality)", length: 220)
        #expect(label.contains("TranscriberTheme.headline()"))
        #expect(label.contains("TranscriberTheme.textPrimary"))
    }

    @Test("The new contact labels take the ink and the edge of the event form")
    func contactLabels() throws {
        let field = part(try pageSource("new-meeting-contact-view.swift"),
                         from: "func contactField", length: 400)
        #expect(field.contains("TranscriberTheme.textPrimary"))
        #expect(field.contains("alignment: .leading"))
    }

    @Test("The event form card ends on the lines of the rows around it")
    func eventCardEdges() throws {
        let card = part(try pageSource("calendar-integration-views.swift"),
                        from: "struct CalendarEventFormCard", length: 900)
        #expect(card.contains(".padding(.horizontal, rem(SettingsFormMetrics.formRowInset))"))
    }

    @Test("No meeting link is a plain fact, not a box beside the buttons")
    func noLinkIsNoButton() throws {
        let badge = part(try pageSource("design-system/organisms/meeting-now-overlay.swift"),
                         from: "private var noLinkBadge", length: 600)
        #expect(badge.contains("TranscriberTheme.textTertiary"))
        #expect(!badge.contains("strokeBorder"))
    }

    @Test("A calendar switch saves at once and hands the refresh to a task after it")
    func calendarSwitchSavesAtOnce() throws {
        let setter = part(try pageSource("settings-definitions.swift"),
                          from: "add(\"calendar_\" + calendar.id", length: 1200)
        // Fails when the setter awaits the refresh inside the apply closure again: a slow account
        // would hold the control and turn a newer click into a false failure of this one.
        #expect(setter.contains("Task { await self.refreshCalendarEventsAndPrompts() }"))
        let save = try #require(setter.range(of: "$0.disabledCalendarIDs = disabled.sorted()"))
        let task = try #require(setter.range(of: "Task { await self.refreshCalendarEventsAndPrompts() }"))
        #expect(save.upperBound < task.lowerBound)
        // The bare awaited refresh of the old setter must not stand in the closure.
        #expect(!setter.contains("\n                await self.refreshCalendarEventsAndPrompts()"))
    }

    @Test("The Nemotron language saves at once and hands the prompt to a task after it")
    func nemotronLanguageSavesAtOnce() throws {
        let setter = part(try pageSource("settings-definitions.swift"),
                          from: "add(\"nemotron_language\"", length: 400)
        #expect(setter.contains("self.setNemotron35Language(language)"))
        #expect(!setter.contains("await self.setNemotron35Language"))
        let save = part(try pageSource("controller.swift"), from: "func setNemotron35Language", length: 500)
        #expect(save.contains("Task { await transcriptionCoordinator.setNemotron35PromptId"))
        let update = try #require(save.range(of: "updateConfig { $0.nemotron35Language"))
        let task = try #require(save.range(of: "Task { await transcriptionCoordinator.setNemotron35PromptId"))
        #expect(update.upperBound < task.lowerBound)
    }
}

@Suite("Shortcut rows name the missing grant")
@MainActor
struct ShortcutGrantWordTests {
    @Test("A switched off row with Review access still says which access")
    func offRowNamesTheGrant() throws {
        var config = AppConfig()
        config.enableMeetingRecordingHotkey = false
        let entry = try #require(ShortcutsTableLogic.entries(config: config, menu: nil)
            .first { $0.assignment == .meetingRecording })
        let setting = TranscriberSetting(
            id: try #require(entry.assignment).enableSettingID, label: "Meeting recording",
            choices: [.init(id: "on", label: "On"), .init(id: "off", label: "Off")],
            read: { $0.enableMeetingRecordingHotkey ? "on" : "off" },
            unavailable: { _ in nil }, apply: { _ in }, requestPermission: {},
            permissionGate: { _ in .standard(feature: "meeting recording") })
        let snapshot = OnboardingPermissionSnapshot(
            microphone: false, accessibility: true, inputMonitoring: true,
            systemAudio: true, screenRecording: true)
        let state = ShortcutRowStateLogic.state(for: entry, config: config, definitions: [setting],
                                                permissions: snapshot)
        #expect(state.kind == .off)
        #expect(state.offersRecovery)
        let word = Mirror(reflecting: state).children.first { $0.label == "missingWord" }?.value
        #expect(word as? String == "Mic access needed")
        let view = try pageSource("shortcuts-view.swift")
        #expect(view.contains("rowState.offersRecovery ? rowState.missingWord : nil"))
    }
}

@Suite("Onboarding asks only for what is left")
struct OnboardingRepairTests {
    @Test("The microphone card asks to allow only while access is missing")
    func allowedCardAsksNothing() throws {
        let card = part(try pageSource("onboarding-view.swift"),
                        from: ".accessibilityHint(OnboardingCopy.Permissions.skipsMicrophoneHint)",
                        length: 800)
        #expect(card.contains("if !micGranted"))
    }

    @Test("Every skip of the checklist reads Skip for now and is quiet")
    func oneSkip() throws {
        let view = try pageSource("onboarding-view.swift")
        let card = try pageSource("voice-test-card.swift")
        for gone in ["OnboardingCopy.skipStep", "Permissions.skipMicrophone)",
                     "CalendarStep.skipCalendar"] {
            #expect(!view.contains(gone), "\(gone)")
        }
        let skip = part(card, from: "onSkip()", length: 220)
        #expect(skip.contains("OnboardingCopy.skipForNow"))
        #expect(skip.contains(".transcriber(.quiet"))
    }

    @Test("The voice test buttons never give up their words to the hint")
    func voiceTestButtonsStayWhole() throws {
        let buttons = part(try pageSource("voice-test-card.swift"),
                           from: "private var actionButtons", length: 1600)
        #expect(buttons.contains(".fixedSize()"))
    }

    @Test("The voice test microphone menu is as wide as the name it shows")
    func microphoneNameSizesItsMenu() throws {
        let card = try pageSource("voice-test-card.swift")
        #expect(!card.contains(".frame(width: rem(Metrics.microphoneMenuWidth)"))
        #expect(card.contains("MeetingsCappedLabel(maximum: rem(Metrics.microphoneMenuMaximum))"))
    }
}

@Suite("Models pane shows whole words")
struct ModelsRepairTests {
    @Test("A row without scores runs its name over the score columns")
    func rowWithoutScores() throws {
        let row = part(try pageSource("models-view.swift"), from: "private func jobRow(_ row", length: 1600)
        #expect(row.contains("if !compactScores && (speedBar != nil || accuracyBar != nil)"))
    }

    @Test("The variant has a field row of its own, like the language")
    func variantFieldRow() throws {
        let source = try pageSource("models-view.swift")
        #expect(!source.contains("hasVariantControl"))
        #expect(source.components(separatedBy: "inspectorField(\"variant\"").count == 2)
    }

    @Test("One hidden model is a model")
    func oneMoreModel() throws {
        let source = try pageSource("models-view.swift")
        #expect(source.contains("more == 1 ? \"1 more model\""))
    }

    @Test("Compare keeps its heading and date line whole")
    func compareTitles() throws {
        let source = try pageSource("models-compare-view.swift")
        let header = part(source, from: "private var header: some View", length: 500)
        #expect(header.contains("ViewThatFits(in: .horizontal)"))
        let subtitle = part(source, from: "Text(subtitle)", length: 300)
        #expect(subtitle.contains(".fixedSize(horizontal: false, vertical: true)"))
    }
}
