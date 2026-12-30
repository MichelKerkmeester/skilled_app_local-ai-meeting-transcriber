// swift-tools-version: 5.9
// ───────────────────────────────────────────────────────────────
// MODULE: Package
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import PackageDescription
import Foundation

// Opt-in optimized benchmark suite; unrelated tests require DEBUG-only hooks.
let cleanupEvaluationOnly = ProcessInfo.processInfo.environment["TRANSCRIBER_CLEANUP_EVALUATION_ONLY"] == "1"

let package = Package(
    name: "TranscriberNative",
    platforms: [
        .macOS("14.2"),
    ],
    products: [
        .library(name: "TranscriberCore", targets: ["TranscriberCore"]),
        .library(name: "TranscriberAppCore", targets: ["TranscriberApp"]),
        .executable(name: "TranscriberApp", targets: ["TranscriberAppShell"]),
        .executable(name: "transcriber-cli", targets: ["TranscriberCLI"]),
    ],
    dependencies: [
        .package(url: "https://github.com/weichsel/ZIPFoundation.git", exact: "0.9.20"),
        .package(url: "https://github.com/ml-explore/mlx-swift-lm.git", exact: "3.32.3"),
        .package(url: "https://github.com/huggingface/swift-transformers.git", exact: "1.3.2"),
        .package(url: "https://github.com/ml-explore/mlx-swift.git", exact: "0.32.3"),
        // v0.1.7: the last release that accepts the pinned mlx-swift 0.32.3 and swift-transformers 1.3.2.
        .package(url: "https://github.com/Blaizzy/mlx-audio-swift.git", revision: "6fd938669e45412f5c35e011e7086ecd20397dbd"),
        .package(url: "https://github.com/apple/swift-argument-parser", from: "1.3.0"),
        .package(url: "https://github.com/FluidInference/FluidAudio.git", exact: "0.17.3"),
        // Fork owner: salmonumbrella; Transcriber maintainers own the pin and review fork-only
        // changes against argmaxinc/WhisperKit before advancing its exact revision.
        // Producer-owned local-only model/tokenizer loading.
        .package(url: "https://github.com/salmonumbrella/WhisperKit.git", revision: "b0495d85f2e2cdc5b86ce58b0d1b814f01f2c0ca"),
        // Ghost Pepper uses this LLM.swift fork for local Qwen cleanup. Before production, replace it with upstream
        // eastriverlee/LLM.swift once explicit Qwen/ChatML template behavior is validated against our GGUF models.
        .package(url: "https://github.com/obra/LLM.swift.git", revision: "f1e1e11982dbc59662be191b8bed408dfb48e9df"),
        .package(url: "https://github.com/sparkle-project/Sparkle", from: "2.9.3"),
        .package(url: "https://github.com/MimicScribe/dtln-aec-coreml.git", from: "0.4.0-beta"),
        .package(url: "https://github.com/apple/swift-atomics.git", from: "1.2.0"),
        // Terminal view of the Agent terminal screen. Pinned to one tag so a new release cannot change how
        // a child shell draws until someone reads it.
        .package(url: "https://github.com/migueldeicaza/SwiftTerm.git", exact: "1.99.6"),
    ],
    targets: [
        // Local source patch of the pinned wrapper; reuse its existing runtime and macros.
        .target(
            name: "TranscriberLLM",
            dependencies: [.product(name: "LLM", package: "LLM.swift")],
            path: "sources/transcriber-llm",
            exclude: ["README.md", "generation-limit.patch"],
            resources: [.copy("LICENSE")]
        ),

        .target(
            name: "TranscriberCore",
            dependencies: [.product(name: "ZIPFoundation", package: "ZIPFoundation")],
            path: "sources/transcriber-core",
            exclude: ["README.md", "qwen3-asr/README.md", "qwen3-asr/LICENSE-Apache-2.0"],
            resources: [.copy("resources/ZIPFoundation-LICENSE.txt"), .copy("resources/med-asr"), .copy("resources/skills")],
            linkerSettings: [
                .linkedLibrary("sqlite3"),
            ]
        ),
        .target(
            name: "TranscriberApp",
            dependencies: [
                "TranscriberCore",
                "GemmaAudioEvaluation",
                .product(name: "MLXNN", package: "mlx-swift"),
                .product(name: "MLX", package: "mlx-swift"),
                .product(name: "MLXLLM", package: "mlx-swift-lm"),
                .product(name: "MLXVLM", package: "mlx-swift-lm"),
                .product(name: "MLXLMCommon", package: "mlx-swift-lm"),
                .product(name: "MLXGuidedGeneration", package: "mlx-swift-lm"),
                .product(name: "MLXAudioSTT", package: "mlx-audio-swift"),
                .product(name: "MLXAudioCore", package: "mlx-audio-swift"),
                .product(name: "Tokenizers", package: "swift-transformers"),
                .product(name: "Hub", package: "swift-transformers"),
                .product(name: "FluidAudio", package: "FluidAudio"),
                "TranscriberLLM",
                .product(name: "WhisperKit", package: "WhisperKit"),
                .product(name: "Sparkle", package: "Sparkle"),
                .product(name: "Atomics", package: "swift-atomics"),
                .product(name: "DTLNAecCoreML", package: "dtln-aec-coreml"),
                .product(name: "DTLNAec512", package: "dtln-aec-coreml"),
                .product(name: "SwiftTerm", package: "SwiftTerm"),
                "AudioGraphExceptionBridge",
                "LocalVQEBridge",
            ],
            path: "sources/native-app",
            exclude: [
            "README.md",
            "design-system/README.md",
            "design-system/atoms/README.md",
            "design-system/atoms/avatar.md",
            "design-system/atoms/badge.md",
            "design-system/atoms/button.md",
            "design-system/atoms/brand-mark.md",
            "design-system/atoms/divider.md",
            "design-system/atoms/field.md",
            "design-system/atoms/floating-glass-button.md",
            "design-system/atoms/icon-button.md",
            "design-system/atoms/icon-label.md",
            "design-system/atoms/icon.md",
            "design-system/atoms/key-cap.md",
            "design-system/atoms/phosphor-icon.md",
            "design-system/atoms/shimmer.md",
            "design-system/atoms/shortcut-hint.md",
            "design-system/atoms/stored-icon.md",
            "design-system/atoms/switch.md",
            "design-system/atoms/text-button.md",
            "design-system/atoms/time-link.md",
            "design-system/atoms/trigger-chrome.md",
            "design-system/atoms/update-badge.md",
            "design-system/atoms/zoomed-checkbox.md",
            "design-system/molecules/README.md",
            "design-system/molecules/action-item-row.md",
            "design-system/molecules/activity-row.md",
            "design-system/molecules/attachment-preview.md",
            "design-system/molecules/attachment.md",
            "design-system/molecules/block-handle.md",
            "design-system/molecules/callout.md",
            "design-system/molecules/capture-mode-switch.md",
            "design-system/molecules/choice-chip.md",
            "design-system/molecules/close-button.md",
            "design-system/molecules/creation-actions.md",
            "design-system/molecules/decision-row.md",
            "design-system/molecules/disclosure.md",
            "design-system/molecules/drag-plate.md",
            "design-system/molecules/drop-area.md",
            "design-system/molecules/drop-outline.md",
            "design-system/molecules/empty-state.md",
            "design-system/molecules/event-card.md",
            "design-system/molecules/form-section-header.md",
            "design-system/molecules/line-numbered-editor.md",
            "design-system/molecules/list-row.md",
            "design-system/molecules/menu-label.md",
            "design-system/molecules/message.md",
            "design-system/molecules/model-picker-header.md",
            "design-system/molecules/model-uses.md",
            "design-system/molecules/notice.md",
            "design-system/molecules/overlay-dismiss-layer.md",
            "design-system/molecules/page-actions.md",
            "design-system/molecules/page-bar.md",
            "design-system/molecules/pane-divider.md",
            "design-system/molecules/pane-header.md",
            "design-system/molecules/popover-title.md",
            "design-system/molecules/progress-bar.md",
            "design-system/molecules/sample-notes-preview.md",
            "design-system/molecules/scope-chip.md",
            "design-system/molecules/search-bar.md",
            "design-system/molecules/search-field.md",
            "design-system/molecules/search-highlight.md",
            "design-system/molecules/section-header.md",
            "design-system/molecules/selectable-card.md",
            "design-system/molecules/segmented-control.md",
            "design-system/molecules/selection-plate.md",
            "design-system/molecules/setup-steps.md",
            "design-system/molecules/sheet-footer.md",
            "design-system/molecules/skeleton-row.md",
            "design-system/molecules/slider.md",
            "design-system/molecules/source-passage.md",
            "design-system/molecules/sparkline.md",
            "design-system/molecules/starting-bar.md",
            "design-system/molecules/stat-strip.md",
            "design-system/molecules/stats-line.md",
            "design-system/molecules/stepped-slider.md",
            "design-system/molecules/tag-group.md",
            "design-system/molecules/text-area.md",
            "design-system/molecules/tool.md",
            "design-system/molecules/toolbar-tabs.md",
            "design-system/molecules/transcript-turn.md",
            "design-system/molecules/underline-tabs.md",
            "design-system/organisms/README.md",
            "design-system/organisms/achievement-badge.md",
            "design-system/organisms/achievement-card.md",
            "design-system/organisms/achievement-gallery.md",
            "design-system/organisms/action-bar.md",
            "design-system/organisms/action-panel.md",
            "design-system/organisms/avatar-stack.md",
            "design-system/organisms/bar-chart.md",
            "design-system/organisms/calendar-heatmap.md",
            "design-system/organisms/calendar.md",
            "design-system/organisms/call-notice.md",
            "design-system/organisms/card.md",
            "design-system/organisms/context-menu.md",
            "design-system/organisms/context-rail.md",
            "design-system/organisms/date-field.md",
            "design-system/organisms/dialog.md",
            "design-system/organisms/detail-pane.md",
            "design-system/organisms/donut-chart.md",
            "design-system/organisms/editable-table.md",
            "design-system/organisms/folder-tile.md",
            "design-system/organisms/folder-tree-row.md",
            "design-system/organisms/line-chart.md",
            "design-system/organisms/list-screen.md",
            "design-system/organisms/markdown-box.md",
            "design-system/organisms/markdown-response.md",
            "design-system/organisms/meeting-model-control.md",
            "design-system/organisms/meeting-now-overlay.md",
            "design-system/organisms/menu-trigger.md",
            "design-system/organisms/month-grid.md",
            "design-system/organisms/notch-instruction.md",
            "design-system/organisms/notes-toolbar.md",
            "design-system/organisms/panel-button.md",
            "design-system/organisms/path-bar.md",
            "design-system/organisms/person-card.md",
            "design-system/organisms/player-controls.md",
            "design-system/organisms/pop-up-button.md",
            "design-system/organisms/pull-down-button.md",
            "design-system/organisms/reasoning.md",
            "design-system/organisms/recording-bar.md",
            "design-system/organisms/recording-indicator-style-picker.md",
            "design-system/organisms/selection-bubble.md",
            "design-system/organisms/setting-control.md",
            "design-system/organisms/settings-form-skeleton.md",
            "design-system/organisms/side-panel.md",
            "design-system/organisms/sidebar-overlay.md",
            "design-system/organisms/sidebar.md",
            "design-system/organisms/sort-chip.md",
            "design-system/tokens/README.md",
        ],
            resources: [.copy("resources/fonts"), .copy("resources/licenses"), .copy("resources/export-logo.png"), .copy("resources/recording-announcement.aiff")],
            linkerSettings: [
                .linkedLibrary("sqlite3"),
                .linkedFramework("Contacts"),
                .linkedFramework("ContactsUI"),
            ]
        ),
        // Thin executable shell: main.swift + App Intents. Kept separate from
        // the existing TranscriberApp module so a genuine Xcode Application
        // target (see xcodegen project used for release builds) can wrap it
        // and get App Intents metadata extraction, which only runs for real
        // Application-type targets, not SwiftPM executables or libraries.
        .executableTarget(
            name: "TranscriberAppShell",
            dependencies: [
                "TranscriberApp",
            ],
            path: "sources/native-app-shell",
            exclude: ["README.md", "app-intents/README.md"],
            swiftSettings: [
                .unsafeFlags(["-parse-as-library"]),
            ]
        ),
        .executableTarget(
            name: "TranscriberCLI",
            dependencies: [
                "TranscriberCore",
                "TranscriberApp",
                .product(name: "ArgumentParser", package: "swift-argument-parser"),
                .product(name: "FluidAudio", package: "FluidAudio"),
                .product(name: "WhisperKit", package: "WhisperKit"),
            ],
            path: "sources/transcriber-cli",
            exclude: ["README.md"],
            // The shared app runtimes add framework dependencies. Xcode app
            // packaging places them beside Resources, rather than the CLI.
            linkerSettings: [
                .unsafeFlags(["-Xlinker", "-rpath", "-Xlinker", "@executable_path/../Frameworks"]),
            ]
        ),
        .target(
            name: "AudioGraphExceptionBridge",
            path: "sources/audio-graph-exception-bridge",
            exclude: ["README.md"],
            publicHeadersPath: "include",
            linkerSettings: [
                .linkedFramework("AudioToolbox"),
                .linkedFramework("AVFAudio"),
            ]
        ),
        .target(
            name: "LocalVQEBridge",
            path: "sources/local-vqe-bridge",
            exclude: ["README.md"],
            publicHeadersPath: "include"
        ),
        .target(
            name: "AudioGraphTestSupport",
            path: "tests/audio-graph-test-support",
            exclude: ["README.md"],
            publicHeadersPath: "include"
        ),
        // Linked into the test bundle only: keeps every test window off the real screen.
        .target(
            name: "HeadlessPresentationTestSupport",
            path: "tests/headless-presentation-test-support",
            exclude: ["README.md"],
            publicHeadersPath: "include"
        ),
        // Native E-series audio encoder, with separate opt-in reference-parity tests.
        .target(name: "GemmaAudioEvaluation",
                dependencies: [.product(name: "MLX", package: "mlx-swift")],
                path: "sources/gemma-audio-evaluation", exclude: ["README.md"], resources: [.copy("LICENSE")]),
        .testTarget(name: "GemmaAudioEvaluationTests", dependencies: ["GemmaAudioEvaluation"],
                    path: "tests/gemma-audio-evaluation-tests", exclude: ["README.md"]),
        .testTarget(
            name: "TranscriberTests",
            dependencies: ["GemmaAudioEvaluation", .product(name: "MLXNN", package: "mlx-swift"), "TranscriberApp", "TranscriberLLM", "TranscriberCore", "TranscriberCLI", "AudioGraphExceptionBridge", "AudioGraphTestSupport", "HeadlessPresentationTestSupport", "LocalVQEBridge", .product(name: "ZIPFoundation", package: "ZIPFoundation")],
            path: "tests/transcriber-tests",
            exclude: ["README.md"],
            sources: cleanupEvaluationOnly ? ["backend-tests.swift", "cleanup-v2-tests.swift", "writing-transformation-tests.swift", "computer-use-local-planner-benchmark-tests.swift", "cleanup-mlx-evaluation-tests.swift", "gemma-audio-end-to-end-tests.swift", "gemma-native-audio-tests.swift", "bodhan-backend-tests.swift", "bodhan-artifact-validation-tests.swift", "bodhan-lifecycle-tests.swift"] : nil,
            linkerSettings: [
                .linkedLibrary("sqlite3"),
            ]
        ),
    ],
    cxxLanguageStandard: .cxx17
)
