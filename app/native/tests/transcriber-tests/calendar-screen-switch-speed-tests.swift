// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Switch Speed Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Opening the Calendar page and moving it by a week over the same invented fortnight.
// Instructions of the process and wall time. The figures are printed and belong to the build
// they were taken on.
import AppKit
import Darwin
import Foundation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

@MainActor
@Suite("CalendarSwitchSpeed.Quiet", .serialized)
struct CalendarScreenSwitchSpeedTests {
    private static func date(_ day: Int, _ hour: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour))!
    }

    private static var input: CalendarPageRenderInput {
        var input = CalendarPageRenderInput(now: date(10, 13))
        input.events = (7...18).flatMap { day in
            [9, 11, 14].map { hour in
                UnifiedCalendarEvent(
                    id: "busy-\(day)-\(hour)", title: "Invented review \(day) \(hour)", startDate: date(day, hour),
                    endDate: date(day, hour + 1), isAllDay: false, source: .eventKit, calendarID: "home")
            }
        }
        return input
    }

    private static func instructions() -> Double {
        var info = rusage_info_v4()
        _ = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: rusage_info_t?.self, capacity: 1) {
                proc_pid_rusage(getpid(), RUSAGE_INFO_V4, $0)
            }
        }
        return Double(info.ri_instructions)
    }

    /// The load of the machine stands beside every time, which means little without it.
    private static func load() -> String {
        var loads = [0.0, 0.0, 0.0]
        getloadavg(&loads, 3)
        return String(format: "%.0f", loads[0])
    }

    private struct Cost {
        var instructions: Double
        var milliseconds: Double
        /// What the main thread itself ran of that time. The rest it waited, for the window
        /// server or for a processor.
        var busy: Double
        /// The time in the change itself, in layout, in drawing and in the commit to the screen.
        var phases: [Double]
    }

    /// Lays out and draws until the page has taken its change in. The time counts the drawing
    /// work, not the pauses between the turns.
    private func measure(_ window: () -> NSWindow?, _ work: () -> Void) async -> Cost {
        let before = Self.instructions()
        var spent: UInt64 = 0
        var busy: UInt64 = 0
        var phases: [Double] = [0, 0, 0, 0]
        func timed(_ phase: Int, _ block: () -> Void) {
            let start = DispatchTime.now().uptimeNanoseconds
            let ran = clock_gettime_nsec_np(CLOCK_THREAD_CPUTIME_ID)
            block()
            busy += clock_gettime_nsec_np(CLOCK_THREAD_CPUTIME_ID) - ran
            let took = DispatchTime.now().uptimeNanoseconds - start
            spent += took
            phases[phase] += Double(took) / 1e6
        }
        timed(0, work)
        for _ in 0..<20 {
            timed(1) { window()?.contentView?.layoutSubtreeIfNeeded() }
            timed(2) { window()?.contentView?.displayIfNeeded() }
            timed(3) { CATransaction.flush() }
            try? await Task.sleep(for: .milliseconds(5))
        }
        return Cost(instructions: Self.instructions() - before, milliseconds: Double(spent) / 1e6,
                    busy: Double(busy) / 1e6, phases: phases)
    }

    private func page(_ fixture: Fixture) -> AnyView {
        let input = Self.input
        let view = CalendarScreen(appState: fixture.appState, controller: fixture.controller,
                                  model: CalendarScreenModel(store: nil))
        return AnyView(view.environment(\.calendarPageNow, input.now).environment(\.calendarPageRenderInput, input))
    }

    @Test("opening the page and moving a week")
    func openAndMove() async throws {
        let fixture = try Fixture.make()
        var opens: [Cost] = []
        var moves: [Cost] = []
        // The first round warms the fonts and the caches and is left out.
        for round in 0...7 {
            fixture.appState.calendarPageDay = Self.date(10)
            var probe: RenderedViewProbe<AnyView>?
            let open = await measure({ probe?.window }) {
                probe = RenderedViewProbe(page(fixture), width: 1372, height: 900)
            }
            // The first reading of a window's accessibility tree may come back before it is built.
            _ = probe?.strings
            await probe?.settle()
            #expect(probe?.strings.contains { $0.contains("Invented review 10 ") } == true)
            // The strings were read through accessibility, which would be billed to the move.
            await probe?.settle()
            let move = await measure({ probe?.window }) { fixture.appState.calendarPageDay = Self.date(17) }
            await probe?.settle()
            #expect(probe?.strings.contains { $0.contains("Invented review 17 ") } == true)
            probe?.close()
            if round > 0 {
                opens.append(open)
                moves.append(move)
            }
        }
        for (name, costs) in [("open", opens), ("move", moves)] {
            let count = costs.map(\.instructions).sorted()[costs.count / 2]
            let time = costs.map(\.milliseconds).sorted()[costs.count / 2]
            func median(_ value: (Cost) -> Double) -> Int { Int(costs.map(value).sorted()[costs.count / 2]) }
            print("CALSPEED \(name): median "
                  + "\(Int(count / 1e6)) million instructions, \(Int(time)) ms of which the main thread ran "
                  + "\(median(\.busy)) ms (change \(median { $0.phases[0] }), layout \(median { $0.phases[1] }), "
                  + "drawing \(median { $0.phases[2] }), commit \(median { $0.phases[3] })), load \(Self.load())")
        }
    }
}
