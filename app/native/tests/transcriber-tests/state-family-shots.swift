// ───────────────────────────────────────────────────────────────
// MODULE: State Family Shots
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// One sheet for each family of controls a person presses or types in, every state side by side,
// so hover, focus, press, selection and disabling can be read across the parts. The same list
// feeds the check that no control changes its size with its state.
import AppKit
import SwiftUI
import Testing
@testable import TranscriberApp

@MainActor
enum StateFamilyShots {
    private typealias Shot = ScreenshotReferenceRenderTests.Shot

    static let states: [(name: String, state: TranscriberForcedInteractionState)] = [
        ("rest", .rest), ("hover", .hover), ("pressed", .pressed), ("focused", .focused),
        ("selected", .selected), ("disabled", .disabled),
    ]

    struct Sample {
        let name: String
        let make: @MainActor () -> AnyView
    }

    private static func sample<Content: View>(_ name: String, @ViewBuilder _ content: @escaping @MainActor () -> Content) -> Sample {
        Sample(name: name) { AnyView(content()) }
    }

    /// The control under a forced state, disabled for real where the state says so.
    static func drawn(_ sample: Sample, _ state: TranscriberForcedInteractionState) -> some View {
        sample.make()
            .disabled(state == .disabled)
            .environment(\.transcriberForcedInteractionState, state)
            .fixedSize()
    }

    static let families: [(name: String, state: String, samples: [Sample])] = [
        ("states-links", "Buttons that read as words or a glyph, in every state: close, text, time link, sort chip and a loading button", [
            sample("close") { TranscriberCloseButton {} },
            sample("text button") { TranscriberTextButton("Check again") {} },
            sample("time link") { TranscriberTimeLink(time: "08:24", action: {}) },
            sample("time, playing") { TranscriberTimeLink(time: "08:24", isActive: true, action: {}) },
            sample("sort chip") { TranscriberSortChip(itemID: "states-sort", title: "Name", ascending: true, sections: []) },
            sample("loading") {
                Button {} label: { TranscriberButtonLabel("Save changes") }.buttonStyle(.transcriber(.secondary, isLoading: true))
            },
        ]),
        ("states-choices", "Controls that keep a choice, in every state: switches, segments, tabs and choice chips", [
            sample("switch on") { Toggle("", isOn: .constant(true)).labelsHidden().toggleStyle(.transcriberSwitch) },
            sample("switch off") { Toggle("", isOn: .constant(false)).labelsHidden().toggleStyle(.transcriberSwitch) },
            sample("segments") {
                TranscriberSegmentedControl(options: ["Notes", "Live"], selection: .constant("Notes"),
                                            accessibilityLabel: "View", title: { $0 })
            },
            sample("tabs") {
                TranscriberUnderlineTabs(options: ["Notes", "People"], selection: .constant("Notes"),
                                         accessibilityLabel: "Tabs", title: { $0 }).frame(width: rem(150))
            },
            sample("chip chosen") { TranscriberChoiceChip(title: "All", isChosen: true, count: 7) {} },
            sample("chip") { TranscriberChoiceChip(title: "Company", count: 4) {} },
        ]),
        ("states-fields", "Fields, pickers and sliders in every state, with a searching search field", [
            sample("pop-up") {
                TranscriberPopUpButton(itemID: "states-popup", label: "Language",
                                       choices: [TranscriberAction(id: "en", title: "English", symbol: "")],
                                       selectedIndex: 0, width: 110, onSelect: { _ in })
            },
            sample("date") {
                TranscriberDateField(itemID: "states-date", label: "Start date",
                                     selection: .constant(Date(timeIntervalSince1970: 1_760_000_000)),
                                     locale: Locale(identifier: "en_150"), now: { Date(timeIntervalSince1970: 1_760_000_000) })
            },
            sample("scope chip") { TranscriberScopeChipLabel(title: "All meetings").transcriberScopeChip() },
            sample("search") { SearchSample(isSearching: false) },
            sample("searching") { SearchSample(isSearching: true) },
            sample("slider") {
                TranscriberSlider(values: [1, 2, 3], selection: .constant(2), label: "Size", valueLabel: { "\($0)" })
            },
            sample("stepped") {
                TranscriberSteppedSlider(label: "Effort", steps: [.init(value: "low", title: "Low"), .init(value: "high", title: "High")],
                                         selection: .constant("low")).frame(width: rem(110))
            },
        ]),
        ("states-rows", "Rows that open or fold, in every state", [
            sample("list row") {
                TranscriberListRow(icon: .symbol("waveform"), title: "Quillet", isSelected: false, onSelect: {}, onActivate: {})
                    .frame(width: rem(120))
            },
            sample("chosen row") {
                TranscriberListRow(icon: .symbol("waveform"), title: "Quillet", isSelected: true, onSelect: {}, onActivate: {})
                    .frame(width: rem(120))
            },
            sample("disclosure") {
                TranscriberDisclosure(title: "Sources", icon: .bookOpen, metric: { rem($0) }) { Text("Hidden") }
                    .frame(width: rem(120))
            },
        ]),
    ]

    private struct SearchSample: View {
        let isSearching: Bool
        @State private var text = "launch"
        @FocusState private var focused: Bool
        var body: some View {
            TranscriberSearchField("Search", text: $text, isFocused: $focused, chrome: .boxed, isSearching: isSearching)
                .frame(width: rem(120))
        }
    }

    static func components() -> [ScreenshotReferenceRenderTests.Shot] {
        families.map { family in
            .init(name: family.name, state: family.state, fitWidth: 1180, view: { _ in
                AnyView(sheet(family.samples).padding(rem(20)).frame(maxWidth: .infinity, alignment: .topLeading)
                    .background(TranscriberTheme.backgroundBase))
            }, canvas: .sheet, clearMargin: 14)
        }
    }

    private static func caption(_ words: String) -> some View {
        Text(words).font(TranscriberTheme.caption()).foregroundStyle(TranscriberTheme.textTertiary)
    }

    private static func sheet(_ samples: [Sample]) -> some View {
        Grid(alignment: .leading, horizontalSpacing: rem(24), verticalSpacing: rem(20)) {
            GridRow {
                caption("")
                ForEach(states, id: \.name) { caption($0.name) }
            }
            ForEach(samples, id: \.name) { sample in
                GridRow {
                    caption(sample.name)
                    ForEach(states, id: \.name) { drawn(sample, $0.state) }
                }
            }
        }
    }
}

extension DesignSystemAtomTests {
    @Test("no control changes its size with its state")
    @MainActor
    func statesKeepTheirSize() {
        for family in StateFamilyShots.families {
            for sample in family.samples {
                let sizes = StateFamilyShots.states.map {
                    NSHostingView(rootView: StateFamilyShots.drawn(sample, $0.state)).fittingSize
                }
                #expect(Set(sizes.map { "\($0.width)x\($0.height)" }).count == 1,
                        "\(family.name) \(sample.name): \(sizes)")
            }
        }
    }
}
