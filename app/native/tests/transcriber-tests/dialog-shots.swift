// ───────────────────────────────────────────────────────────────
// MODULE: Dialog Shots
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The pictures of the shared dialog: every kind side by side, the system alert it replaces and six
// dialogs over the main window, wide and narrow. Every name in them is invented.
import AppKit
import SwiftUI
@testable import TranscriberCore
@testable import TranscriberApp

@MainActor
enum DialogShots {
    typealias Shot = ScreenshotReferenceRenderTests.Shot

    private static let meeting = "Harbour planning walk through"

    static func screens() -> [Shot] {
        let kinds = [
            Shot(name: "dlg-kinds", state: "Every kind of dialog", fitWidth: 1200, view: { _ in kindsSheet() },
                 canvas: .sheet),
            Shot(name: "dlg-kinds-old", state: "The system alerts the dialog replaces, with their former words",
                 fitWidth: 900, view: { _ in oldSheet() }, canvas: .sheet),
        ]
        let places: [(String, String, () -> AnyView)] = [
            ("stop", "Stop warning", { card(stop) }),
            ("delete", "Delete a meeting", { card(deleteMeeting) }),
            ("rename", "Rename a meeting", { card(rename) }),
            ("error", "An error", { card(failure) }),
            ("consent", "A consent before text is sent", { card(consent) }),
            ("calendar", "A Calendar question", { AnyView(calendar) }),
        ]
        return kinds + places.flatMap { name, state, dialog in
            [("1440", NSSize(width: 1440, height: 900)), ("narrow", NSSize(width: 760, height: 900))].map { suffix, size in
                SetupSheetStateShots.fixtureSheet("dlg-\(name)-\(suffix)", "\(state) over the main window", size: size,
                                                  prepare: { $0.showToday() }) { fixture in
                    SetupSheetStateShots.overMainWindow(fixture, size, sheet: AnyView(TranscriberDialogCentered { dialog() }))
                }
            }
        }
    }

    // MARK: - Contents

    private static var stop: TranscriberConfirmationContent {
        let warning = StopRecordingWarning(meetingTitle: meeting)
        return .make(header: .init(title: StopRecordingWarning.title, message: warning.message), actions: .stop(warning))
    }

    private static func discard(_ kind: MeetingDiscardSheet.Kind) -> TranscriberConfirmationContent {
        let sheet = MeetingDiscardSheet(kind: kind, meetingTitle: meeting, hasWrittenNotes: kind == .live)
        return .make(header: .init(title: sheet.title, message: sheet.message), actions: .discard(sheet))
    }

    private static var deleteMeeting: TranscriberConfirmationContent {
        .make(header: .init(title: MeetingCopy.Delete.title, message: MeetingCopy.Delete.message(meetingTitle: meeting)),
              actions: .delete(cancel: "Cancel", confirm: MeetingCopy.Delete.button, canConfirm: true))
    }

    private static func content(_ title: String, _ message: String, glyph: TranscriberConfirmationContent.Glyph = .delete,
                                field: TranscriberConfirmationContent.Field? = nil,
                                _ actions: [TranscriberDialogAction]) -> TranscriberConfirmationContent {
        let alert = TranscriberDialogModifier.alert(title: title, message: message, actions: actions)
        alert.glyph = glyph
        alert.field = field
        return alert.resolvedContent
    }

    private static var rename: TranscriberConfirmationContent {
        content(MeetingsCopy.Alerts.renameMeetingQuestion, "",
                field: .init(placeholder: MeetingsCopy.Alerts.meetingTitlePlaceholder, text: meeting),
                [.init(title: MeetingsCopy.Alerts.rename), .cancel(MeetingsCopy.Shared.cancel)])
    }

    private static var newFolder: TranscriberConfirmationContent {
        content(MeetingCopy.Shared.newFolder, MeetingCopy.Shared.newFolderMessage,
                field: .init(placeholder: MeetingCopy.Shared.newFolderName),
                [.init(title: MeetingCopy.Shared.create), .cancel(MeetingCopy.Shared.cancel)])
    }

    private static var failure: TranscriberConfirmationContent {
        let alert = TranscriberConfirmationAlert()
        alert.glyph = .failure
        alert.messageText = "The meeting was not deleted"
        alert.informativeText = "The app could not delete the saved recording, so it kept the meeting."
        alert.addButton(withTitle: "Try again").keyEquivalent = ""
        alert.addButton(withTitle: "Close").keyEquivalent = "\r"
        alert.cancelIndex = 1
        alert.mainIndex = 0
        return alert.resolvedContent
    }

    private static var consent: TranscriberConfirmationContent {
        content(DictationsCopy.Consent.hostedTitle, DictationsCopy.Consent.improveMessage("Mistral"),
                [.init(title: DictationsCopy.Consent.useLabel("Mistral")),
                 .init(title: DictationsCopy.Consent.useLocal, role: .secondary), .cancel(DictationsCopy.cancel)])
    }

    private static var terms: TranscriberConfirmationContent {
        let alert = TranscriberDialogModifier.alert(
            title: "MedASR terms", message: "Review Google's terms before using MedASR.",
            actions: [.init(title: "Agree and continue"), .cancel("Cancel")])
        alert.document = String(repeating: "These invented terms say what the model may be used for and what it may not. ", count: 40)
        return alert.resolvedContent
    }

    private static var calendar: some View {
        CalendarScreenQuestionCard(
            question: CalendarQuestion(
                title: "Change which events?", message: "This meeting repeats every week.",
                scopes: [.init(span: .occurrence, title: "Only this event"),
                         .init(span: .following, title: "This and following events"),
                         .init(span: .series, title: "All events", reason: "Its organiser is someone else")],
                span: .occurrence, warnings: ["3 guests get an email about the change."],
                choices: [.init(answer: .cancel, title: "Cancel", role: .cancel),
                          .init(answer: .proceed, title: "Save", role: .primary, isDefault: true)]),
            width: rem(CalendarScreenQuestionCard.widthPoints), onSpan: { _ in }, onAnswer: { _ in })
    }

    // MARK: - Sheets

    private static func card(_ content: TranscriberConfirmationContent) -> AnyView {
        AnyView(TranscriberConfirmationCard(content: content, width: rem(content.width), onChoose: { _ in }))
    }

    static func kindsSheet() -> AnyView {
        AnyView(HStack(alignment: .top, spacing: rem(24)) {
            VStack(alignment: .leading, spacing: rem(24)) {
                card(deleteMeeting); card(rename); card(newFolder); card(failure); card(consent); calendar
            }
            VStack(alignment: .leading, spacing: rem(24)) {
                card(stop); card(discard(.live)); card(discard(.processing)); card(terms)
            }
        }
        .padding(rem(24))
        .background(TranscriberTheme.backgroundBase))
    }

    private static func oldAlert(_ title: String, _ message: String, _ buttons: [String], field: String? = nil) -> AnyView {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        buttons.forEach { alert.addButton(withTitle: $0) }
        if let field {
            let input = NSTextField(string: field)
            input.frame = NSRect(x: 0, y: 0, width: 230, height: 24)
            alert.accessoryView = input
        }
        alert.window.appearance = NSAppearance(named: .darkAqua)
        alert.layout()
        guard let view = alert.window.contentView,
              let bitmap = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return AnyView(EmptyView()) }
        view.cacheDisplay(in: view.bounds, to: bitmap)
        let image = NSImage(size: view.bounds.size)
        image.addRepresentation(bitmap)
        return AnyView(Image(nsImage: image)
            .background(TranscriberTheme.backgroundRaised,
                        in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerDialog)))
    }

    private static func oldSheet() -> AnyView {
        AnyView(HStack(alignment: .top, spacing: rem(24)) {
            oldAlert("Rename meeting", "", ["Rename", "Cancel"], field: meeting)
            oldAlert("Couldn't Delete Meeting", "The saved meeting recording could not be deleted, so the meeting was left in place.", ["OK"])
            oldAlert("Use a hosted model for Improve?",
                     "Improve sends this dictation's text to Mistral. Nothing is sent until you choose.",
                     ["Use Mistral", "Use a model on this Mac", "Cancel"])
        }
        .padding(rem(24))
        .background(TranscriberTheme.backgroundBase))
    }
}
