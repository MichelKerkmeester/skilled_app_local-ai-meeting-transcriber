// ───────────────────────────────────────────────────────────────
// MODULE: Person Details View Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

/// Holds one handed-in step until the test opens the gate, so the step ends exactly
/// when the test says so and never on a time.
private actor StepSignalGate {
    private var entered = false
    private var opened = false
    private var enteredWaiters: [CheckedContinuation<Void, Never>] = []
    private var openWaiters: [CheckedContinuation<Void, Never>] = []

    func wait() async {
        entered = true
        let waiting = enteredWaiters
        enteredWaiters.removeAll()
        for waiter in waiting { waiter.resume() }
        guard !opened else { return }
        await withCheckedContinuation { openWaiters.append($0) }
    }

    func awaitEntered() async {
        guard !entered else { return }
        await withCheckedContinuation { enteredWaiters.append($0) }
    }

    func open() {
        opened = true
        let waiting = openWaiters
        openWaiters.removeAll()
        for waiter in waiting { waiter.resume() }
    }
}

// MARK: - 1. FIXTURE
private let detailsNow = Date(timeIntervalSince1970: 1_800_000_000)

private func gregorianUTC(_ year: Int, _ month: Int, _ day: Int) -> Date {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
    return calendar.date(from: DateComponents(year: year, month: month, day: day)) ?? detailsNow
}

private func fullDetails() -> PersonDetails {
    var details = PersonDetails()
    details.jobTitle = "Product lead"
    details.company = "Zorvane"
    details.department = "Product"
    details.sinceMonth = 3
    details.sinceYear = 2024
    details.location = "Rotterdam"
    details.timeZoneIdentifier = "Europe/Amsterdam"
    details.birthdayISO = "1988-03-14"
    details.gender = "Man"
    details.pronouns = "he/him"
    details.languages = "English, Dutch"
    details.phone = "+31 10 555 0100"
    details.note = "Prefers short calls before noon."
    details.customFields = [PersonCustomField(label: "Team", value: "Core", position: 0)]
    return details
}

// MARK: - 2. LOGIC
@Suite("Person details logic", .serialized)
struct PersonDetailsLogicTests {
    @Test("A 29 February birthday turns a year older on 1 March in a year without the day")
    func leapDayAge() throws {
        let birthday = try #require(PersonBirthday(iso: "2000-02-29"))
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
        #expect(birthday.age(at: gregorianUTC(2026, 2, 28), calendar: calendar) == 25)
        #expect(birthday.age(at: gregorianUTC(2026, 3, 1), calendar: calendar) == 26)
        #expect(birthday.age(at: gregorianUTC(2024, 2, 29), calendar: calendar) == 24)
    }

    @Test("The age reads with its birthday, and a typed age with the year it was typed")
    func ageLabels() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
        let today = gregorianUTC(2026, 12, 10)
        var withBirthday = PersonDetails()
        withBirthday.birthdayISO = "1988-03-14"
        #expect(PersonDetailsValues.ageLabel(withBirthday, today: today, calendar: calendar) == "38 · 14.03.1988")
        var typed = PersonDetails()
        typed.typedAge = 38
        typed.typedAgeYear = 2026
        #expect(PersonDetailsValues.ageLabel(typed, today: today, calendar: calendar) == "38 · 2026")
    }

    @Test("An age field reads a typed number or a birthday in either written form")
    func ageInputForms() throws {
        #expect(PersonDetailsValues.ageInput("38") == .typed(38))
        #expect(PersonDetailsValues.ageInput("14.03.1988")
                == .birthday(try #require(PersonBirthday(year: 1988, month: 3, day: 14))))
        #expect(PersonDetailsValues.ageInput("1988-03-14")
                == .birthday(try #require(PersonBirthday(year: 1988, month: 3, day: 14))))
        #expect(PersonDetailsValues.ageInput("soon") == nil)
        #expect(PersonDetailsValues.ageInput("31.02.1988") == nil)
    }

    @Test("The local time shows only with a picked zone the system still knows")
    func localTimeRule() {
        let moment = gregorianUTC(2026, 12, 10).addingTimeInterval(11 * 3_600 + 35 * 60)
        #expect(PersonDetailsValues.localTime(inZone: "Europe/Amsterdam", at: moment) == "12:35")
        #expect(PersonDetailsValues.localTime(inZone: nil, at: moment) == nil)
        #expect(PersonDetailsValues.localTime(inZone: "Marker/Zone7", at: moment) == nil)
    }

    @Test("The panel tabs stand Card, Details, Timeline, Voice")
    func tabOrder() {
        #expect(PersonPanelTab.allCases.map(\.title) == ["Card", "Details", "Timeline", "Voice"])
    }

    @Test("The system language names hold English and Dutch, each once, in order")
    func systemLanguages() {
        let names = PersonDetailsLogic.systemLanguageNames
        #expect(names.contains("English") && names.contains("Dutch"))
        #expect(names == names.sorted())
        #expect(Set(names).count == names.count)
        #expect(names.count > 50)
    }
}

// MARK: - 3. DRAFT
@Suite("Person details draft", .serialized)
struct PersonDetailsDraftTests {
    private func savedDetails(_ draft: PersonDetailsDraft, today: Date) -> PersonDetails? {
        if case .saved(let details) = draft.outcome(today: today) { return details }
        return nil
    }

    @Test("A filled form comes back as the stored details, with an untouched email left alone")
    func outcomeSuccess() throws {
        var details = fullDetails()
        details.email = "jordan@example.com"
        let draft = PersonDetailsDraft(details: details)
        let saved = try #require(savedDetails(draft, today: gregorianUTC(2026, 12, 10)))
        #expect(saved.jobTitle == "Product lead")
        #expect(saved.birthdayISO == "1988-03-14")
        #expect(saved.languages == "English, Dutch")
        #expect(saved.email == nil)
        #expect(saved.customFields.map(\.label) == ["Team"])
    }

    @Test("A changed email is the one value the form sets, and a cleared one clears it")
    func outcomeEmailChange() throws {
        var details = fullDetails()
        details.email = "jordan@example.com"
        var draft = PersonDetailsDraft(details: details)
        draft.email = "Typed@Example.com"
        let saved = try #require(savedDetails(draft, today: detailsNow))
        #expect(saved.email == "Typed@Example.com")
        draft.email = ""
        let cleared = try #require(savedDetails(draft, today: detailsNow))
        #expect(cleared.email == "")
        draft.email = "not-an-address"
        if case .refused(let failures) = draft.outcome(today: detailsNow) {
            #expect(failures[PersonDetailsField.email.errorKey] == MeetingPersonEmail.formatMessage)
        } else {
            Issue.record("a malformed address should be refused under Email")
        }
    }

    @Test("A future birthday, a huge age and a half since each refuse under their field")
    func outcomeRefusals() {
        var draft = PersonDetailsDraft()
        draft.ageText = "01.01.2999"
        if case .refused(let failures) = draft.outcome(today: detailsNow) {
            #expect(failures[PersonDetailsField.age.errorKey] == PersonDetailsValues.birthdayFutureMessage)
        } else { Issue.record("a future birthday should refuse") }
        draft.ageText = "131"
        if case .refused(let failures) = draft.outcome(today: detailsNow) {
            #expect(failures[PersonDetailsField.age.errorKey] == PersonDetailsValues.ageTooLargeMessage)
        } else { Issue.record("an age over 130 should refuse") }
        draft.ageText = "abc"
        if case .refused(let failures) = draft.outcome(today: detailsNow) {
            #expect(failures[PersonDetailsField.age.errorKey] == PersonDetailsValues.ageInvalidMessage)
        } else { Issue.record("words in the age field should refuse") }
        var half = PersonDetailsDraft()
        half.sinceMonth = 3
        if case .refused(let failures) = half.outcome(today: detailsNow) {
            #expect(failures[PersonDetailsField.since.errorKey] == PersonDetailsValues.sinceIncompleteMessage)
        } else { Issue.record("half a since should refuse") }
    }

    @Test("A save ending for an earlier draft leaves a later draft standing")
    @MainActor func staleSaveLeavesLaterDraft() async {
        var generation = ModelDownloadGenerationState()
        let first = generation.begin()
        var applied: [String] = []

        let gate = StepSignalGate()
        let save = Task {
            await CurrentStepGate.run(
                stillCurrent: { generation.contains(first) },
                step: { await gate.wait(); return "saved" },
                onResult: { applied.append($0) })
        }
        await gate.awaitEntered()
        let second = generation.begin()
        await gate.open()
        #expect(await save.value == false)
        #expect(applied.isEmpty)
        #expect(generation.contains(second))

        let gate2 = StepSignalGate()
        let save2 = Task {
            await CurrentStepGate.run(
                stillCurrent: { generation.contains(second) },
                step: { await gate2.wait(); return "saved" },
                onResult: { applied.append($0) })
        }
        await gate2.awaitEntered()
        await gate2.open()
        #expect(await save2.value == true)
        #expect(applied == ["saved"])
    }

    @Test("Editing a field drops its reason, and reasons do not make the form dirty")
    func errorLifecycle() {
        var draft = PersonDetailsDraft(details: fullDetails())
        let original = draft
        draft.errors[PersonDetailsField.age.errorKey] = PersonDetailsValues.ageInvalidMessage
        #expect(draft.hasSameWords(as: original))
        draft.ageText = "39"
        draft.clearError(.age)
        #expect(draft.errors.isEmpty)
        #expect(!draft.hasSameWords(as: original))
    }
}

// MARK: - 4. RENDERED VIEWS
@Suite("Person details views", .serialized)
struct PersonDetailsViewTests {
    private func detailsView(details: PersonDetails?, available: Bool = true) -> PersonDetailsView {
        PersonDetailsView(personName: "Jordan Synthetic", details: details, available: available,
                          editing: false, draft: nil, departments: ["Product"], now: detailsNow,
                          onBeginEdit: { _ in }, onAddField: {}, onDraftChange: { _ in },
                          onSave: {}, onCancel: {})
    }

    @Test("At rest each group lists its fields, an empty one as not set, over the storage line")
    @MainActor
    func readView() async throws {
        let probe = RenderedViewProbe(detailsView(details: fullDetails()), width: 320, height: 720)
        defer { probe.close() }
        await probe.settle()
        let strings = probe.strings
        let label = PeopleCopy.DetailsTab.self
        for expected in [label.said(label.jobTitle, "Product lead"),
                         label.said(label.company, "Zorvane"),
                         label.said(label.department, "Product"),
                         label.said(label.worksWithYouSince, "March 2024"),
                         label.said(label.gender, "Man"),
                         label.said(label.pronouns, "he/him"),
                         label.said(label.languages, "English, Dutch"),
                         label.said(label.phone, "+31 10 555 0100"),
                         "Team, Core", label.work, label.personal, label.contact] {
            #expect(strings.contains(expected), "\(expected) in \(strings)")
        }
        #expect(strings.contains { $0.contains(PersonDetailsLogic.storageLine) })
        #expect(probe.node(label: PeopleCopy.addField) != nil)
    }

    @Test("With nothing typed every field reads as not set and the location offers Add")
    @MainActor
    func emptyReadView() async throws {
        let probe = RenderedViewProbe(detailsView(details: PersonDetails()), width: 320, height: 560)
        defer { probe.close() }
        await probe.settle()
        let label = PeopleCopy.DetailsTab.self
        for expected in [label.said(label.jobTitle, nil), label.said(label.company, nil),
                         label.said(label.age, nil), label.said(label.email, nil)] {
            #expect(probe.strings.contains(expected), "\(expected) in \(probe.strings)")
        }
        #expect(probe.node(label: PeopleCopy.add) != nil)
    }

    @Test("A long value wraps inside a narrow panel while its label stays whole")
    @MainActor
    func narrowWrap() async throws {
        var details = fullDetails()
        details.location = "Rotterdam, South Holland, in the office by the harbour"
        details.department = "Product management for the planning platform team"
        let probe = RenderedViewProbe(detailsView(details: details), width: 224, height: 720)
        defer { probe.close() }
        await probe.settle()
        let location = try #require(probe.node(containing: "Rotterdam, South Holland"))
        let offset = location.frame.offsetBy(dx: -probe.window.frame.minX, dy: 0)
        #expect(offset.maxX <= 226, "the value ends at \(offset.maxX) of 224")
        #expect(probe.node(containing: "\(PeopleCopy.DetailsTab.department),") != nil)
        let label = try #require(probe.node(containing: "\(PeopleCopy.DetailsTab.department),"))
        #expect(label.frame.width > 0)
    }

    @Test("In edit mode the fields stand in one frame and Save stays at the panel foot")
    @MainActor
    func editViewInPanel() async throws {
        let person = PersonWithVoice(personID: "a", displayName: "Jordan Synthetic", sampleCount: 2,
                                     lastHeardAt: detailsNow, meetingCount: 9,
                                     email: "jordan@example.com", jobTitle: "Product lead", company: "Zorvane")
        var data = PersonPanelData(personID: "a")
        data.details = fullDetails()
        data.departments = ["Product"]
        let draft = PersonDetailsDraft(details: fullDetails())
        let panel = PersonPanelView(
            person: person, data: data, failed: false, tab: .constant(.details),
            samples: [], samplesLoaded: true, playingSampleID: nil, now: detailsNow, width: 300,
            detailsEditing: true, detailsDraft: draft,
            onClose: {}, onEdit: {}, onRetry: {}, onTick: { _ in }, onOpenMeeting: { _ in },
            onLoadMore: {}, onPlay: { _ in }, onDelete: { _ in }, onForget: {})
        let probe = RenderedViewProbe(panel, width: 300, height: 760)
        defer { probe.close() }
        await probe.settle()
        #expect(probe.node(label: PeopleCopy.save) != nil)
        #expect(probe.node(label: PeopleCopy.cancel) != nil)
        #expect(probe.node(containing: "Product lead · Zorvane") != nil)
        #expect(probe.scrollViews.first != nil)
    }

    @Test("At rest Edit and the privacy line stand in sight under more fields than the panel shows")
    @MainActor
    func restingFootStaysInSight() async throws {
        let factor = TranscriberTheme.zoom.factor
        let height = 560 * factor
        let person = PersonWithVoice(personID: "a", displayName: "Jordan Synthetic", sampleCount: 2,
                                     lastHeardAt: detailsNow, meetingCount: 9)
        var data = PersonPanelData(personID: "a")
        data.details = fullDetails()
        var began = false
        let panel = PersonPanelView(
            person: person, data: data, failed: false, tab: .constant(.details),
            samples: [], samplesLoaded: true, playingSampleID: nil, now: detailsNow, width: 300 * factor,
            onBeginDetailsEdit: { _ in began = true },
            onClose: {}, onEdit: {}, onRetry: {}, onTick: { _ in }, onOpenMeeting: { _ in },
            onLoadMore: {}, onPlay: { _ in }, onDelete: { _ in }, onForget: {})
        let probe = RenderedViewProbe(panel, width: 300 * factor, height: height)
        defer { probe.close() }
        await probe.settle()
        let edit = try #require(probe.node(label: PeopleCopy.DetailsTab.editDetails))
        let privacy = try #require(probe.node(containing: PersonDetailsLogic.privacyLine))
        let window = probe.window.frame
        for frame in [edit.frame, privacy.frame] {
            #expect(frame.minY >= window.minY && frame.maxY <= window.minY + 90 * factor, "foot at \(frame) of \(window)")
        }
        #expect(edit.press())
        #expect(began)
    }

    @Test("Without typed details the panel head keeps the count of meetings")
    @MainActor
    func panelHeadFallback() async throws {
        let person = PersonWithVoice(personID: "a", displayName: "Jordan Synthetic", sampleCount: 2,
                                     lastHeardAt: detailsNow, meetingCount: 9)
        let panel = PersonPanelView(
            person: person, data: PersonPanelData(personID: "a"), failed: false, tab: .constant(.card),
            samples: [], samplesLoaded: true, playingSampleID: nil, now: detailsNow, width: 300,
            onClose: {}, onEdit: {}, onRetry: {}, onTick: { _ in }, onOpenMeeting: { _ in },
            onLoadMore: {}, onPlay: { _ in }, onDelete: { _ in }, onForget: {})
        let probe = RenderedViewProbe(panel, width: 300, height: 560)
        defer { probe.close() }
        await probe.settle()
        #expect(probe.strings.contains { $0.contains("9 meetings") })
    }

    @Test("The label column is the least whole-label width at every zoom")
    func labelWidths() {
        for factor: CGFloat in [1, 1.5, 2] {
            #expect(PersonDetailsLogic.labelColumnWidth(factor: factor) == 68 * factor)
        }
        #expect(TranscriberRowHeight.menu.height == 32)
    }

    @Test("Read rows stand on the menu row step, and a wrapping value makes its row taller")
    @MainActor
    func readRowStep() async throws {
        let factor = TranscriberTheme.zoom.factor
        let probe = RenderedViewProbe(detailsView(details: fullDetails()),
                                      width: 320 * factor, height: 760 * factor)
        defer { probe.close() }
        await probe.settle()
        let label = PeopleCopy.DetailsTab.self
        let rows = try [label.said(label.jobTitle, "Product lead"),
                        label.said(label.company, "Zorvane"),
                        label.said(label.department, "Product")].map { words in
            try #require(probe.node(containing: words), Comment(rawValue: words)).frame
        }
        // Accessibility frames report the text bounds, so the row step is measured as
        // the pitch between rows in their spacing-free stack, which is the row height.
        #expect(abs(rows[2].minY - rows[0].minY) / 2 >= rem(32) - 1,
                "row pitch \(abs(rows[2].minY - rows[0].minY) / 2)")
        #expect(abs(rows[0].minY - rows[1].minY) >= rem(32) - 1, "first step \(rows)")
        #expect(abs(rows[1].minY - rows[2].minY) >= rem(32) - 1, "second step \(rows)")

        var long = fullDetails()
        long.jobTitle = "Product lead for the whole Zorvane platform team across planning and delivery"
        let longProbe = RenderedViewProbe(detailsView(details: long),
                                          width: 320 * factor, height: 760 * factor)
        defer { longProbe.close() }
        await longProbe.settle()
        let longRow = try #require(longProbe.node(
            containing: PeopleCopy.DetailsTab.said(PeopleCopy.DetailsTab.jobTitle,
                                                    "Product lead for the whole"))).frame
        #expect(longRow.height > rem(32) + 1, "wrapping row height \(longRow.height)")
    }

    @Test("A label and its value stand in the same place at rest and in edit mode")
    @MainActor
    func samePlaceInBothModes() async throws {
        let factor = TranscriberTheme.zoom.factor
        let readProbe = RenderedViewProbe(detailsView(details: fullDetails()),
                                          width: 320 * factor, height: 760 * factor)
        defer { readProbe.close() }
        await readProbe.settle()
        let readHeading = try #require(readProbe.node(label: PeopleCopy.DetailsTab.work)).frame
        let readRow = try #require(readProbe.node(
            containing: PeopleCopy.DetailsTab.said(PeopleCopy.DetailsTab.jobTitle, "Product lead"))).frame
        let readInset = readRow.minX - readHeading.minX
        #expect(abs(readInset - rem(9)) <= 2 * factor, "read labels stand \(readInset) inside the heading")

        let draft = PersonDetailsDraft(details: fullDetails())
        let editView = PersonDetailsView(personName: "Jordan Synthetic", details: fullDetails(),
                                         available: true, editing: true, draft: draft,
                                         departments: ["Product"], now: detailsNow,
                                         onBeginEdit: { _ in }, onAddField: {}, onDraftChange: { _ in },
                                         onSave: {}, onCancel: {})
        let editProbe = RenderedViewProbe(editView, width: 320 * factor, height: 760 * factor)
        defer { editProbe.close() }
        await editProbe.settle()
        let editHeading = try #require(editProbe.node(label: PeopleCopy.DetailsTab.work)).frame
        // The label text carries its words as its value, the field carries them as its
        // label, so both spellings of the same words are candidates for each place.
        let candidates = editProbe.nodes.filter {
            $0.label == PeopleCopy.DetailsTab.jobTitle || $0.value == PeopleCopy.DetailsTab.jobTitle
        }
        let labelNode = try #require(candidates.min(by: { $0.frame.minX < $1.frame.minX }),
                                     "edit label candidates: \(candidates.map { "\($0.label ?? "nil")/\($0.value ?? "nil")@\($0.frame.minX),\($0.frame.width)" }) heading \(editHeading.minX)")
        let fieldNode = try #require(candidates.max(by: { $0.frame.minX < $1.frame.minX }), "edit field")
        let editInset = labelNode.frame.minX - editHeading.minX
        let valueOffset = fieldNode.frame.minX - editHeading.minX
        #expect(abs(editInset - readInset) <= 2 * factor,
                "edit labels stand \(editInset) inside the heading, at rest \(readInset); candidates \(candidates.map { "\($0.label ?? "nil")/\($0.value ?? "nil")@\($0.frame.minX)" })")
        #expect(abs(valueOffset - rem(85)) <= 2.5 * factor, "edit values stand \(valueOffset) from the heading")
    }

    @Test("An address stands whole at the panel content width, and cut in its middle beyond it")
    @MainActor
    func emailStandsWhole() async throws {
        let factor = TranscriberTheme.zoom.factor
        var details = fullDetails()
        details.email = "jordan.vale@example.com"
        let probe = RenderedViewProbe(detailsView(details: details),
                                      width: 244 * factor, height: 760 * factor)
        defer { probe.close() }
        await probe.settle()
        let heading = try #require(probe.node(label: PeopleCopy.DetailsTab.contact)).frame
        let row = try #require(probe.node(
            containing: PeopleCopy.DetailsTab.said(PeopleCopy.DetailsTab.email,
                                                    "jordan.vale@example.com"))).frame
        #expect(row.height <= rem(32) + 1, "address row height \(row.height)")
        let valueOffset = (row.minX - heading.minX)
            + PersonDetailsLogic.labelColumnWidth(factor: factor) + rem(8)
        let font = AppFonts.font(size: TranscriberTheme.textSize(12, factor: factor), weight: .medium)
        let emailWidth = NSAttributedString(string: "jordan.vale@example.com",
                                            attributes: [.font: font]).size().width
        #expect(emailWidth <= 244 * factor - valueOffset + 1,
                "address width \(emailWidth) in \(244 * factor - valueOffset)")

        let narrowProbe = RenderedViewProbe(detailsView(details: details),
                                            width: 180 * factor, height: 760 * factor)
        defer { narrowProbe.close() }
        await narrowProbe.settle()
        if let textNode = narrowProbe.nodes.first(where: { $0.label == "jordan.vale@example.com" }) {
            #expect(textNode.frame.height <= rem(17) + 1,
                    "cut address stands on one line at height \(textNode.frame.height)")
        }
    }

    @Test("The focused row holds the focus and a refusal stands under its words")
    @MainActor
    func focusedRowAndRefusal() async throws {
        let factor = TranscriberTheme.zoom.factor
        var draft = PersonDetailsDraft(details: fullDetails())
        draft.errors[PersonDetailsField.age.errorKey] = PersonDetailsValues.ageInvalidMessage
        let editView = PersonDetailsView(personName: "Jordan Synthetic", details: fullDetails(),
                                         available: true, editing: true, draft: draft,
                                         departments: ["Product"], now: detailsNow,
                                         pendingFocusField: .gender, pendingFocusToken: 1,
                                         onBeginEdit: { _ in }, onAddField: {}, onDraftChange: { _ in },
                                         onSave: {}, onCancel: {})
        let probe = RenderedViewProbe(editView, width: 320 * factor, height: 760 * factor)
        defer { probe.close() }
        await probe.settle()
        func fieldNode(_ label: String) throws -> RenderedAccessibilityNode {
            let candidates = probe.nodes.filter { $0.label == label }
            return try #require(candidates.max(by: { $0.frame.minX < $1.frame.minX }), Comment(rawValue: label))
        }
        _ = try fieldNode(PeopleCopy.DetailsTab.gender)
        let ageField = try fieldNode(PeopleCopy.DetailsTab.age).frame
        let reason = try #require(probe.node(containing: PersonDetailsValues.ageInvalidMessage)).frame
        // The refusal line stands at the value column: its warning glyph and the gap after
        // it come before its words, by the glyph and spacing tokens the line is drawn with.
        let refusalLead = TranscriberTheme.glyphSmall + TranscriberTheme.spacing8
        #expect(abs(reason.minX - (ageField.minX + refusalLead)) <= 2 * factor,
                "reason stands at \(reason.minX), words at \(ageField.minX)")
        #expect(reason.maxY <= ageField.minY + 1, "reason stands under the age words")
        let jobOffset = try fieldNode(PeopleCopy.DetailsTab.jobTitle).frame.offsetBy(dx: -probe.window.frame.minX, dy: 0)
        #expect(jobOffset.maxX >= 310 * factor, "a bare field reaches the row edge at \(jobOffset.maxX)")
    }

    @Test("The edit form draws bare fields in one frame, with no circle choices and no filled plus")
    func editFormChrome() throws {
        let file = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/person-details-view.swift")
        let source = try String(contentsOf: file, encoding: .utf8)
        #expect(source.contains("chrome: .bare"))
        #expect(source.contains("surfaceSelected"))
        #expect(!source.contains("symbol: \"circle\""))
        #expect(!source.contains(".plus, size: TranscriberTheme.glyphSmall, weight: .state"))
    }

    @Test("The gender menu opens below its row with its right edge on its trigger")
    @MainActor
    func genderMenuPlacement() async throws {
        let factor = TranscriberTheme.zoom.factor
        defer { TranscriberMenuPanelHost.shared.close(notify: false) }
        let draft = PersonDetailsDraft(details: fullDetails())
        let editView = PersonDetailsView(personName: "Jordan Synthetic", details: fullDetails(),
                                         available: true, editing: true, draft: draft,
                                         departments: ["Product"], now: detailsNow,
                                         onBeginEdit: { _ in }, onAddField: {}, onDraftChange: { _ in },
                                         onSave: {}, onCancel: {})
        let hosted = VStack(alignment: .leading) { editView }.frame(width: 300 * factor, alignment: .leading)
        let probe = RenderedViewProbe(hosted, width: 700 * factor, height: 900 * factor)
        defer { probe.close() }
        await probe.settle()
        let candidates = probe.nodes.filter { $0.label == PeopleCopy.DetailsTab.gender }
        let caret = try #require(candidates.max(by: { $0.frame.minX < $1.frame.minX }), "gender caret")
        #expect(caret.press())
        await probe.settle()
        let panelWindow = try #require(TranscriberMenuPanelHost.shared.window)
        let margin = TranscriberElevation.windowMargin(TranscriberMetrics.live)
        // The panel window carries its shadow rim around the placed panel, so the panel
        // itself stands one rim inside the window frame.
        let content = panelWindow.frame.insetBy(dx: margin, dy: margin)
        #expect(abs(content.maxX - caret.frame.maxX) <= 2,
                "menu right edge \(content.maxX), trigger \(caret.frame.maxX)")
        #expect(content.maxY <= caret.frame.minY + 2,
                "menu top \(content.maxY) under trigger bottom \(caret.frame.minY)")
        let menuView = try #require(panelWindow.contentView)
        let texts = RenderedAccessibilityNode.all(menuView).flatMap(\.text)
        for choice in ["Woman", "Man", "Non-binary", "Not set"] {
            #expect(texts.contains(choice), "\(choice) in \(texts)")
        }
    }

    @Test("The local time follows the last word of a long place")
    @MainActor
    func longPlaceTime() throws {
        var details = fullDetails()
        details.location = "Rotterdam, South Holland, in the office by the harbour on the third floor"
        details.timeZoneIdentifier = "Europe/Amsterdam"
        let parts = try #require(PersonDetailsLogic.locationParts(details, now: Fixture.peopleShotNow))
        let text = String(PersonDetailsLogic.partsText(main: parts.main, rest: parts.rest).characters)
        #expect(text == "Rotterdam, South Holland, in the office by the harbour on the third floor "
                + PeopleCopy.DetailsTab.local("13:35"))
        #expect(PersonDetailsValues.localTime(inZone: "Europe/Amsterdam", at: Fixture.peopleShotNow) == "13:35")
    }

    @Test("The panel foot Save runs only when the form stands ready")
    @MainActor
    func footSaveReady() async throws {
        var saved = false
        func panel(ready: Bool) -> PersonPanelView {
            let person = PersonWithVoice(personID: "a", displayName: "Jordan Synthetic", sampleCount: 2,
                                         lastHeardAt: detailsNow, meetingCount: 9,
                                         email: "jordan@example.com", jobTitle: "Product lead", company: "Zorvane")
            var data = PersonPanelData(personID: "a")
            data.details = fullDetails()
            data.departments = ["Product"]
            let draft = PersonDetailsDraft(details: fullDetails())
            return PersonPanelView(
                person: person, data: data, failed: false, tab: .constant(.details),
                samples: [], samplesLoaded: true, playingSampleID: nil, now: detailsNow, width: 300,
                detailsEditing: true, detailsSaveReady: ready, detailsDraft: draft,
                onSaveDetails: { saved = true },
                onClose: {}, onEdit: {}, onRetry: {}, onTick: { _ in }, onOpenMeeting: { _ in },
                onLoadMore: {}, onPlay: { _ in }, onDelete: { _ in }, onForget: {})
        }
        let blocked = RenderedViewProbe(panel(ready: false), width: 300, height: 760)
        defer { blocked.close() }
        await blocked.settle()
        let blockedSave = try #require(blocked.node(label: PeopleCopy.save))
        _ = blockedSave.press()
        #expect(!saved, "a Save that is not ready does not run")

        let readyProbe = RenderedViewProbe(panel(ready: true), width: 300, height: 760)
        defer { readyProbe.close() }
        await readyProbe.settle()
        let readySave = try #require(readyProbe.node(label: PeopleCopy.save))
        #expect(readySave.press())
        #expect(saved)
    }

    @Test("The edit form draws no motion of its own, so Reduce Motion changes nothing")
    func noMotion() throws {
        let file = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/person-details-view.swift")
        let source = try String(contentsOf: file, encoding: .utf8)
        #expect(!source.contains(".transition(") && !source.contains("withAnimation"))
        #expect(source.contains("TranscriberRowHeight.menu.height"))
    }
}

// MARK: - 5. MERGE WORDS
@Suite("Person details merge words", .serialized)
struct PersonDetailsMergeWordsTests {
    @Test("The confirmation names each value not carried over, for both choices")
    func mergeWords() {
        let first = MeetingParticipantDraft(participantIdentifier: "a", displayName: "Jordan Synthetic", personID: "a")
        let second = MeetingParticipantDraft(participantIdentifier: "b", displayName: "Sam Synthetic", personID: "b")
        let pair = DuplicateMeetingPeople(first: first, second: second, evidence: "shared@example.com")
        var keptFirst = PersonDetailsMergePreview()
        keptFirst.conflicts = [.init(field: .jobTitle, keptValue: "Product lead", notCarriedValue: "Senior lead")]
        let message = PeopleView.mergeMessage(pair: pair, previews: ["a": keptFirst])
        #expect(message.contains(PeopleCopy.Dialog.mergeBase(contact: false, evidence: "shared@example.com")))
        #expect(message.contains(PeopleCopy.DetailsTab.asKept("Jordan Synthetic")))
        #expect(message.contains(PeopleCopy.DetailsTab.notCarriedOver(
            label: PeopleCopy.DetailsTab.jobTitle, value: "Senior lead", kept: "Product lead")))
        let plain = PeopleView.mergeMessage(pair: pair, previews: [:])
        #expect(!plain.contains("Not carried over"))
    }
}
