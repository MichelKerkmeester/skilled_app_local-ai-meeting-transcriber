// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Paths
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation

public enum TranscriberPaths {
    public static func defaultSupportDirectoryURL(appName: String = "Transcriber") -> URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support", isDirectory: true)
            .appendingPathComponent(appName, isDirectory: true)
    }

    public static func defaultDatabaseURL(appName: String = "Transcriber") -> URL {
        defaultSupportDirectoryURL(appName: appName).appendingPathComponent("transcriber.db")
    }
}

public enum TranscriberNotifications {
    public static let dataDidChange = Notification.Name("com.transcriber.dataChanged")

    public static func postDataDidChange() {
        DistributedNotificationCenter.default().post(name: dataDidChange, object: nil)
    }
}

/// The notice a second process (the command line) sends after it wrote the dictionary of
/// config.json, so the running app takes the new words in before its next save of any setting.
public enum DictionaryChanges {
    public static let crossProcessDidChange = Notification.Name("com.transcriber.dictionaryChanged")

    /// The one call the notice goes out through, so a test can read the delivery flag it carries.
    public protocol Poster {
        func postNotificationName(_ name: Notification.Name, object: String?, userInfo: [AnyHashable: Any]?, deliverImmediately: Bool)
    }

    /// Posted for immediate delivery because AppKit suspends distributed delivery while an app is
    /// inactive, and Transcriber sits in the menu bar, inactive while the command runs in Terminal. A
    /// suspendable notice would wait for the app to activate, and a save in between would write the
    /// app's older words over the ones the command already reported as written.
    public static func postAcrossProcesses(through poster: Poster = DistributedNotificationCenter.default()) {
        poster.postNotificationName(crossProcessDidChange, object: nil, userInfo: nil, deliverImmediately: true)
    }
}

extension DistributedNotificationCenter: DictionaryChanges.Poster {}
