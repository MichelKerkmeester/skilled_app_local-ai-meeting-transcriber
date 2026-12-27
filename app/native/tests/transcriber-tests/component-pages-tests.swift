// ───────────────────────────────────────────────────────────────
// MODULE: Component Pages Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing

/// The component page contract: every generated block on every page and folder list is current
/// with the Swift code, every page stands beside its Swift file with plain words first, and a
/// planted drift of each block kind fails the generator check by name.
@Suite("Component pages")
struct ComponentPagesTests {
    struct Manifest: Decodable {
        let components: [Component]
    }

    struct Component: Decodable {
        let name: String
        let file: String
        let page: String?
    }

    static var repoApp: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
    }

    static var sourcesRoot: URL { repoApp.appendingPathComponent("native/sources/native-app") }
    static var generator: URL { repoApp.appendingPathComponent("design-system/scripts/component-pages.py") }

    static func manifest() throws -> Manifest {
        try JSONDecoder().decode(Manifest.self, from: Data(contentsOf: repoApp.appendingPathComponent("design-system/components.json")))
    }

    static func runGenerator(root: URL, arguments: [String]) -> (Int32, String) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        process.arguments = ["python3", generator.path, "--root", root.path] + arguments
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = pipe
        do {
            try process.run()
        } catch {
            return (-1, "\(error)")
        }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        return (process.terminationStatus, String(data: data, encoding: .utf8) ?? "")
    }

    @Test("the generated blocks on every page and folder list are current")
    func generatedBlocksAreCurrent() throws {
        // The manifest list is checked with the pages.
        // A copied app tree has no folder above it, so a staging folder links the app in.
        let stage = FileManager.default.temporaryDirectory
            .appendingPathComponent("component-pages-live-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: stage, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: stage) }
        try FileManager.default.createSymbolicLink(
            at: stage.appendingPathComponent("app"), withDestinationURL: Self.repoApp)
        let (status, output) = Self.runGenerator(
            root: stage, arguments: ["--check"])
        #expect(status == 0, "generator check failed:\n\(output)")
        #expect(output.contains("issues 0"), "\(output)")
    }

    @Test("every page stands beside its Swift file with plain words before Swift")
    func pagesBesideSwiftFiles() throws {
        let manifest = try Self.manifest()
        for component in manifest.components {
            let page = try #require(component.page)
            let parts = page.split(separator: "/")
            #expect(parts.count == 3 && parts[0] == "design-system" && parts[2].hasSuffix(".md"),
                    "\(component.name) page \(page) is not a slug page in a tier folder")
            let fileParts = component.file.split(separator: "/")
            #expect(fileParts.count >= 3 && String(parts[1]) == String(fileParts[1]),
                    "\(component.name) page \(page) does not stand beside \(component.file)")
            let url = Self.sourcesRoot.appendingPathComponent(page)
            let text = try String(contentsOf: url, encoding: .utf8)
            #expect(text.hasPrefix("# "), "\(component.name) page has no title first")
            let properties = try #require(text.range(of: "## Properties"))
            let swift = try #require(text.range(of: "\nSwift:"))
            #expect(properties.lowerBound < swift.lowerBound,
                    "\(component.name) page puts Swift before its Properties")
        }
    }

    @Test("every folder README lists each Swift file of its folder")
    func folderReadmesListEveryFile() throws {
        let folders = [
            Self.sourcesRoot.appendingPathComponent("design-system"),
            Self.sourcesRoot.appendingPathComponent("design-system/atoms"),
            Self.sourcesRoot.appendingPathComponent("design-system/molecules"),
            Self.sourcesRoot.appendingPathComponent("design-system/organisms"),
            Self.sourcesRoot.appendingPathComponent("design-system/tokens"),
        ]
        for folder in folders {
            let readme = try String(contentsOf: folder.appendingPathComponent("README.md"), encoding: .utf8)
            for name in try FileManager.default.contentsOfDirectory(atPath: folder.path) where name.hasSuffix(".swift") {
                #expect(readme.contains(name), "\(folder.lastPathComponent)/README.md does not list \(name)")
            }
        }
        let tokens = try String(contentsOf: Self.sourcesRoot.appendingPathComponent("design-system/tokens/README.md"), encoding: .utf8)
        #expect(tokens.range(of: "#[0-9A-Fa-f]{6}", options: .regularExpression) == nil,
                "the tokens README writes a token value by hand")
    }

    @Test("the package exclude lists every page beside the Swift files")
    func packageExcludeListsEveryPage() throws {
        let package = try String(contentsOf: Self.repoApp.appendingPathComponent("native/Package.swift"), encoding: .utf8)
        let designSystem = Self.sourcesRoot.appendingPathComponent("design-system")
        let paths = try FileManager.default.subpathsOfDirectory(atPath: designSystem.path)
            .filter { $0.hasSuffix(".md") }.sorted()
        for path in paths {
            #expect(package.contains("\"design-system/\(path)\""), "Package.swift does not exclude design-system/\(path)")
        }
    }

    // MARK: - Planted drifts on invented parts

    static let widgetSwift = """
    import SwiftUI

    struct DemoWidget: View {
        enum Tone {
            case quiet, loud
        }

        /// The words on the widget.
        let title: String
        var tone: Tone = .quiet

        var body: some View {
            Text(title).foregroundStyle(TranscriberTheme.accentDemo)
        }
    }
    """

    static let callerSwift = """
    import SwiftUI

    struct DemoCaller: View {
        var body: some View {
            DemoWidget(title: "One")
        }
    }
    """

    static func markers(_ kind: String) -> String {
        "<!-- component-pages:\(kind):start -->\nWRONG\n<!-- component-pages:\(kind):end -->"
    }

    static func makeTree() throws -> URL {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("component-pages-\(UUID().uuidString)")
        let sources = root.appendingPathComponent("app/native/sources/native-app/design-system")
        let atoms = sources.appendingPathComponent("atoms")
        try FileManager.default.createDirectory(at: atoms, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: sources.appendingPathComponent("molecules"), withIntermediateDirectories: true)
        try widgetSwift.write(to: atoms.appendingPathComponent("widget.swift"), atomically: true, encoding: .utf8)
        try callerSwift.write(to: atoms.appendingPathComponent("caller.swift"), atomically: true, encoding: .utf8)
        let docs = root.appendingPathComponent("app/design-system")
        try FileManager.default.createDirectory(at: docs.appendingPathComponent("tokens"), withIntermediateDirectories: true)
        let components = """
        {"components": [{"name": "Widget", "tier": 1, "swiftType": "DemoWidget", \
        "file": "design-system/atoms/widget.swift", "page": "design-system/atoms/widget.md", "gallery": "widget"}]}
        """
        try components.write(to: docs.appendingPathComponent("components.json"), atomically: true, encoding: .utf8)
        let tokens = """
        {"Roles": {"color": {"accentDemo": {"$type": "color", "$value": "#112233", \
        "$description": "The demo accent role."}}}}
        """
        try tokens.write(to: docs.appendingPathComponent("tokens/tokens.json"), atomically: true, encoding: .utf8)
        try ("Intro.\n\n" + markers("manifest-list") + "\n").write(
            to: docs.appendingPathComponent("README.md"), atomically: true, encoding: .utf8)
        let page = "# Widget\n\nHand words that stay.\n\n## Properties\n" + markers("properties")
            + "\n\n## Tokens\n" + markers("tokens")
            + "\n\n## Where it is used\n" + markers("where-used") + "\n"
        try page.write(to: atoms.appendingPathComponent("widget.md"), atomically: true, encoding: .utf8)
        try ("# Atoms\n\n" + markers("folder-list") + "\n").write(
            to: atoms.appendingPathComponent("README.md"), atomically: true, encoding: .utf8)
        return root
    }

    static func replace(_ needle: String, with replacement: String, in file: URL) throws {
        var text = try String(contentsOf: file, encoding: .utf8)
        text = text.replacingOccurrences(of: needle, with: replacement)
        try text.write(to: file, atomically: true, encoding: .utf8)
    }

    @Test("a changed default is caught by name as a properties drift")
    func plantedPropertiesDrift() throws {
        let root = try Self.makeTree()
        defer { try? FileManager.default.removeItem(at: root) }
        let applied = Self.runGenerator(root: root, arguments: ["--apply", "--without-manifest-list"])
        #expect(applied.0 == 0, "\(applied.1)")
        let swift = root.appendingPathComponent("app/native/sources/native-app/design-system/atoms/widget.swift")
        try Self.replace(".quiet", with: ".loud", in: swift)
        let (status, output) = Self.runGenerator(root: root, arguments: ["--check", "--without-manifest-list"])
        #expect(status == 1, "\(output)")
        #expect(output.contains("widget.md properties"), "\(output)")
    }

    @Test("a changed token value is caught by name as a tokens drift")
    func plantedTokensDrift() throws {
        let root = try Self.makeTree()
        defer { try? FileManager.default.removeItem(at: root) }
        let applied = Self.runGenerator(root: root, arguments: ["--apply", "--without-manifest-list"])
        #expect(applied.0 == 0, "\(applied.1)")
        let tokens = root.appendingPathComponent("app/design-system/tokens/tokens.json")
        try Self.replace("#112233", with: "#445566", in: tokens)
        let (status, output) = Self.runGenerator(root: root, arguments: ["--check", "--without-manifest-list"])
        #expect(status == 1, "\(output)")
        #expect(output.contains("widget.md tokens"), "\(output)")
    }

    @Test("a new caller is caught by name as a where used drift")
    func plantedWhereUsedDrift() throws {
        let root = try Self.makeTree()
        defer { try? FileManager.default.removeItem(at: root) }
        let applied = Self.runGenerator(root: root, arguments: ["--apply", "--without-manifest-list"])
        #expect(applied.0 == 0, "\(applied.1)")
        let second = root.appendingPathComponent("app/native/sources/native-app/design-system/atoms/second-caller.swift")
        try Self.callerSwift.write(to: second, atomically: true, encoding: .utf8)
        let (status, output) = Self.runGenerator(root: root, arguments: ["--check", "--without-manifest-list"])
        #expect(status == 1, "\(output)")
        #expect(output.contains("widget.md where-used"), "\(output)")
    }

    @Test("a changed folder list entry is caught by name as a folder list drift")
    func plantedFolderListDrift() throws {
        let root = try Self.makeTree()
        defer { try? FileManager.default.removeItem(at: root) }
        let applied = Self.runGenerator(root: root, arguments: ["--apply", "--without-manifest-list"])
        #expect(applied.0 == 0, "\(applied.1)")
        let folder = root.appendingPathComponent("app/native/sources/native-app/design-system/atoms/README.md")
        try Self.replace("`widget.md`", with: "`gone.md`", in: folder)
        let (status, output) = Self.runGenerator(root: root, arguments: ["--check", "--without-manifest-list"])
        #expect(status == 1, "\(output)")
        #expect(output.contains("atoms/README.md folder-list"), "\(output)")
    }
}
