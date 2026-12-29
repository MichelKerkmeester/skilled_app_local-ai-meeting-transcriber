// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Time Drag Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
@testable import TranscriberApp

@Suite("Calendar time drag")
struct CalendarTimeDragTests {
    private let calendar = CalendarTestClock.calendar

    private func slot(_ day: Int, _ start: Int, _ end: Int) -> CalendarSlot {
        CalendarSlot(day: day, start: start, end: end)
    }

    @Test("the pointer reads as a minute of the day and snaps to 15")
    func pointer() {
        #expect(CalendarPointer.minute(atY: 102, hourHeight: 51) == 120)
        #expect(CalendarPointer.minute(atY: 51, hourHeight: 51, firstMinute: 480) == 540)
        #expect(CalendarPointer.minute(atY: -20, hourHeight: 51) == 0)
        #expect(CalendarPointer.minute(atY: 9999, hourHeight: 51) == 1440)
        #expect(CalendarPointer.nearestStep(607) == 600)
        #expect(CalendarPointer.nearestStep(608) == 615)
        #expect(CalendarPointer.stepBelow(614) == 600)
        #expect(CalendarPointer.stepAbove(601) == 615)
    }

    @Test("a press makes half an hour, a drag makes what it covers, both ways")
    func make() {
        var drag = CalendarDrag.make(day: 2, minute: 607, dayCount: 7)
        #expect(drag.result == slot(2, 600, 630))
        drag.drag(toDay: 2, minute: 676)
        #expect(drag.result == slot(2, 600, 690))
        // Over later days it becomes one long block, and over earlier ones it starts there.
        drag.drag(toDay: 4, minute: 676)
        #expect(drag.result == slot(2, 600, 2 * 1440 + 690))
        drag.drag(toDay: 0, minute: 676)
        #expect(drag.result == slot(0, 675, 2 * 1440 + 615))
        drag.drag(toDay: 2, minute: 530)
        #expect(drag.result == slot(2, 525, 615))
        #expect(CalendarDrag.make(day: 0, minute: 1440, dayCount: 7).result == slot(0, 1425, 1440))
    }

    @Test("a move keeps the length, snaps the start and stays in the day")
    func move() {
        var drag = CalendarDrag.move(slot(1, 593, 638), grabbedAt: 600, dayCount: 7)
        drag.drag(toDay: 1, minute: 605)
        #expect(drag.result == slot(1, 593, 638))
        drag.drag(toDay: 3, minute: 660)
        #expect(drag.result == slot(3, 660, 705))
        drag.drag(toDay: -1, minute: 0)
        #expect(drag.result == slot(0, 0, 45))
        drag.drag(toDay: 9, minute: 1440)
        #expect(drag.result == slot(6, 1395, 1440))

        var overnight = CalendarDrag.move(slot(0, 1380, 1500), grabbedAt: 1400, dayCount: 7)
        overnight.drag(toDay: 0, minute: 1440)
        #expect(overnight.result == slot(0, 1425, 1545))
    }

    @Test("a resize snaps the end, keeps a quarter and stops at the day's end")
    func resize() {
        var drag = CalendarDrag.resize(slot(2, 600, 638), dayCount: 7)
        drag.drag(toDay: 2, minute: 640)
        #expect(drag.result == slot(2, 600, 638))
        drag.drag(toDay: 2, minute: 700)
        #expect(drag.result == slot(2, 600, 705))
        drag.drag(toDay: 2, minute: 100)
        #expect(drag.result == slot(2, 600, 615))
        drag.drag(toDay: 5, minute: 700)
        #expect(drag.result == slot(2, 600, 1440))

        var overnight = CalendarDrag.resize(slot(2, 1380, 1500), dayCount: 7)
        overnight.drag(toDay: 3, minute: 120)
        #expect(overnight.result == slot(2, 1380, 1560))
    }

    @Test("Escape gives the first state back and holds it")
    func escape() {
        var move = CalendarDrag.move(slot(1, 600, 660), grabbedAt: 610, dayCount: 7)
        move.drag(toDay: 3, minute: 800)
        move.cancel()
        move.drag(toDay: 4, minute: 900)
        #expect(move.result == slot(1, 600, 660))
        #expect(move.current == slot(1, 600, 660))
        var make = CalendarDrag.make(day: 1, minute: 600, dayCount: 7)
        make.drag(toDay: 1, minute: 800)
        make.cancel()
        #expect(make.result == nil)
        #expect(make.dates(days: [Date()], calendar: calendar) == nil)
    }

    @Test("dates come from the wall clock, and summer time changes no length")
    func dates() throws {
        // The week of 22 March 2027 ends on the Sunday summer time begins.
        let days = (22...28).map { CalendarTestClock.date(2027, 3, $0) }
        let held = DateInterval(start: CalendarTestClock.date(2027, 3, 27, 1, 30), duration: 3600)
        var move = CalendarDrag.move(slot(5, 90, 150), grabbedAt: 90, dayCount: 7)
        #expect(move.dates(days: days, held: held, calendar: calendar) == held)
        move.drag(toDay: 6, minute: 90)
        let moved = try #require(move.dates(days: days, held: held, calendar: calendar))
        #expect(moved.start == CalendarTestClock.date(2027, 3, 28, 1, 30))
        #expect(moved.duration == 3600)

        // 02:15 does not exist on that night, so the block must still run forward.
        var make = CalendarDrag.make(day: 6, minute: 135, dayCount: 7)
        make.drag(toDay: 6, minute: 180)
        let made = try #require(make.dates(days: days, calendar: calendar))
        #expect(made.duration >= 900)

        let overnight = try #require(
            CalendarDrag.resize(slot(0, 1380, 1500), dayCount: 7).dates(days: days, calendar: calendar))
        #expect(overnight.end == CalendarTestClock.date(2027, 3, 23, 1))
    }
}
