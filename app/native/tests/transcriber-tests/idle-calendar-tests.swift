// ───────────────────────────────────────────────────────────────
// MODULE: Idle Calendar Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
import TranscriberCore
@testable import TranscriberApp

/// While the app rests, the minute check and the calendar-change handler read the available
/// calendars again and again. These checks feed invented lists through a fake reader: the same
/// list ten times assigns once, two reads that arrive together read once, and a read overtaken
/// by a calendar or permission change publishes nothing.
@MainActor
@Suite("IdleCalendar", .serialized)
struct IdleCalendarTests {
    private final class ReaderBox: @unchecked Sendable {
        private let lock = NSLock()
        private var calls = 0
        private var lists: [[AvailableCalendar]] = []
        private var gate: DispatchSemaphore?

        var callCount: Int { lock.withLock { calls } }
        var gateTimedOut = false

        func setLists(_ lists: [[AvailableCalendar]], blockingFirstCallWith gate: DispatchSemaphore?) {
            lock.withLock {
                self.lists = lists
                self.gate = gate
            }
        }

        func next() -> [AvailableCalendar] {
            let (index, lists, gate): (Int, [[AvailableCalendar]], DispatchSemaphore?) = lock.withLock {
                let index = calls
                calls += 1
                return (index, self.lists, self.gate)
            }
            if index == 0, let gate, gate.wait(timeout: .now() + 10) == .timedOut {
                lock.withLock { gateTimedOut = true }
            }
            guard !lists.isEmpty else { return [] }
            return lists[min(index, lists.count - 1)]
        }
    }

    private func calendar(_ id: String, _ title: String) -> AvailableCalendar {
        AvailableCalendar(id: id, title: title, sourceTitle: "Fixture", colorHex: nil, typeLabel: "Calendar")
    }

    private func makeController(_ box: ReaderBox) throws -> (support: URL, controller: TranscriberController) {
        let support = FileManager.default.temporaryDirectory
            .appendingPathComponent("transcriber-idle-calendar-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: support, withIntermediateDirectories: true)
        let store = DictationStore(databaseURL: support.appendingPathComponent("transcriber.db"))
        try store.migrateIfNeeded()
        let configStore = makeTestConfigStore(supportDirectory: support)
        configStore.save(AppConfig())
        let controller = TranscriberController(
            runtime: RuntimePaths(repoRoot: support, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store,
            configStore: configStore
        )
        controller.calendarReader = CalendarReader(
            availableCalendars: { box.next() },
            upcomingEvents: { _, _, _, _ in [] },
            accessStatus: { .notDetermined },
            requestAccess: { false }
        )
        return (support, controller)
    }

    private func waitForCalls(_ box: ReaderBox, _ expected: Int) async {
        for _ in 0..<400 where box.callCount < expected {
            try? await Task.sleep(for: .milliseconds(10))
        }
    }

    @Test("ten equal lists assign once, and every tick still reads")
    func sameListAssignsOnce() async throws {
        let box = ReaderBox()
        let work = calendar("work", "Work")
        let team = calendar("team", "Team")
        box.setLists([[work, team]], blockingFirstCallWith: nil)
        let (support, controller) = try makeController(box)
        defer { try? FileManager.default.removeItem(at: support) }

        for _ in 0..<10 { await controller.refreshAvailableEventKitCalendars() }

        // A tick reads again because events can change under an unchanged list.
        #expect(box.callCount == 10)
        #expect(controller.availableCalendarsAssignmentCount == 1)
        #expect(controller.appState.availableEventKitCalendars == [work, team])
    }

    @Test("two simultaneous reads share one reader call")
    func simultaneousReadsShareOneCall() async throws {
        let box = ReaderBox()
        let gate = DispatchSemaphore(value: 0)
        let work = calendar("work", "Work")
        box.setLists([[work]], blockingFirstCallWith: gate)
        let (support, controller) = try makeController(box)
        defer { try? FileManager.default.removeItem(at: support) }

        let first = Task { await controller.refreshAvailableEventKitCalendars() }
        await waitForCalls(box, 1)
        let second = Task { await controller.refreshAvailableEventKitCalendars() }
        try await Task.sleep(for: .milliseconds(150))
        gate.signal()
        await first.value
        await second.value

        #expect(!box.gateTimedOut)
        #expect(box.callCount == 1)
        #expect(controller.availableCalendarsAssignmentCount == 1)
        #expect(controller.appState.availableEventKitCalendars == [work])
    }

    @Test("a changed generation reads again and the stale read publishes nothing")
    func generationChangeReadsAgain() async throws {
        let box = ReaderBox()
        let gate = DispatchSemaphore(value: 0)
        let before = calendar("work", "Work")
        let after = calendar("work", "Work renamed")
        box.setLists([[before], [after]], blockingFirstCallWith: gate)
        let (support, controller) = try makeController(box)
        defer { try? FileManager.default.removeItem(at: support) }

        let stale = Task { await controller.refreshAvailableEventKitCalendars() }
        await waitForCalls(box, 1)
        controller.invalidateAvailableCalendarsRead()
        await controller.refreshAvailableEventKitCalendars()
        #expect(controller.appState.availableEventKitCalendars == [after])

        gate.signal()
        await stale.value
        #expect(box.callCount == 2)
        #expect(controller.availableCalendarsAssignmentCount == 1)
        #expect(controller.appState.availableEventKitCalendars == [after])
    }

    @Test("one cancelled waiter publishes nothing, the other still does")
    func cancelledWaiterPublishesNothing() async throws {
        let box = ReaderBox()
        let gate = DispatchSemaphore(value: 0)
        let work = calendar("work", "Work")
        box.setLists([[work]], blockingFirstCallWith: gate)
        let (support, controller) = try makeController(box)
        defer { try? FileManager.default.removeItem(at: support) }

        let cancelled = Task { await controller.refreshAvailableEventKitCalendars() }
        await waitForCalls(box, 1)
        let kept = Task { await controller.refreshAvailableEventKitCalendars() }
        try await Task.sleep(for: .milliseconds(150))
        cancelled.cancel()
        gate.signal()
        await cancelled.value
        await kept.value

        #expect(box.callCount == 1)
        #expect(controller.availableCalendarsAssignmentCount == 1)
        #expect(controller.appState.availableEventKitCalendars == [work])
    }
}
