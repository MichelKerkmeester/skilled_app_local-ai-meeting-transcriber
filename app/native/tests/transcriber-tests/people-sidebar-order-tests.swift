// ───────────────────────────────────────────────────────────────
// MODULE: People Sidebar Order Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
@testable import TranscriberApp

@MainActor
@Suite("People sidebar order")
struct PeopleSidebarOrderTests {

    @Test("People starts after Meetings and before Dictionary")
    func defaultPosition() throws {
        let rows = SidebarLayout.start.menu
        #expect(rows.filter { $0 == .people }.count == 1)
        let people = try #require(rows.firstIndex(of: .people))
        #expect(rows[people - 1] == .meetings && rows[people + 1] == .dictionary)
    }

    @Test("A stored layout with People keeps its place and ignores duplicates")
    func savedOrderKeepsPeoplePosition() {
        let layout = SidebarLayout(stored: "{\"menu\":[\"people\",\"people\",\"retired\"]}")
        #expect(layout.menu.first == .people)
        #expect(layout.allRows.filter { $0 == .people }.count == 1)
        #expect(layout.allRows.count == SidebarLayout.rows.count)
    }

    @Test("People can be moved like any other destination")
    func movesAndInserts() {
        let moved = SidebarLayout.start.moving(.people, toStartOf: nil)
        #expect(moved.menu.first == .people)
        let inserted = SidebarLayout.start.moving(.people, relativeTo: .dictations, after: true)
        #expect(Array(inserted.menu.suffix(2)) == [.dictations, .people])
    }

    @Test("Every switch over the tabs names People")
    func switchesNamePeople() {
        #expect(DashboardTab(rawValue: "people") == .people)
        #expect(DashboardTab.allCases.contains(.people))
        #expect(DashboardTab.people.sidebarLabel == "People")
        #expect(DashboardTab.people.sidebarIcon == "person.text.rectangle")
        #expect(NewFeature.sidebar(.people) == nil)
        #expect(DashboardTab.people.sidebarFeatureTourTarget == nil)

        // Two destinations must never render the same row name.
        let labels = DashboardTab.allCases.map(\.sidebarLabel)
        #expect(labels.allSatisfy { !$0.isEmpty })
        #expect(Set(labels).count == labels.count)
        #expect(DashboardTab.allCases.allSatisfy { !$0.sidebarIcon.isEmpty })
    }
}
