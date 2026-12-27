// ───────────────────────────────────────────────────────────────
// MODULE: About Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0

/// The words of the About page, grouped by the part of the page that shows them.
enum AboutCopy {
    /// The About page rows and buttons.
    enum Page {
        static let acknowledgements = "Acknowledgements"
        static let appData = "App data"
        static let appLicenses = "App licenses"
        static let appLicensesDetail = "Apache License 2.0 · Based on work by Pranav Hari, MIT"
        static let appLicensesHelp = "Open the license documents and third-party notices"
        static let autoReporting = "Auto reporting"
        static let coffee = "Coffee"
        static let issuePromptsHelp = "Suggest opening a GitHub issue after an app error"
        static let issuePromptsRow = "Automatic issue reporting prompts"
        static let linkedIn = "LinkedIn"
        static let localDataAndLicenses = "Local data and licenses"
        static let menuBarUpdateGuidance = "Use Check for Updates in the menu bar icon to try again."
        static let modelTermsDetail = "Licenses and usage policies"
        static let modelTermsHelp = "Open the model licenses and usage policies"
        static let openDataFolder = "Open data folder"
        static let openReport = "Open report"
        static let openUpdaterHelp = "Open the updater"
        static let postOnX = "Post on X"
        static let reportProblem = "Report a problem"
        static let sourceCode = "Source code"
        static let spreadTheWord = "Spread the word"
        static let supportDevelopment = "Support development"
        static let supportTitle = "Support"
        static let thirdPartyNoticesDetail = "Libraries and fonts"
        static let thirdPartyNoticesHelp = "Open third-party notices and the bundled licenses"
    }

    /// The About version card.
    enum Version {
        static let busyTitle = "Updater is busy"
        static let checkingTitle = "Checking for updates"
        static let disabledTitle = "Updates are disabled"
        static let failedTitle = "Update check failed"
        static let installedOnThisMac = "Installed on this Mac"
        static let openUpdater = "Open updater"
        static let relaunchNote = "The app may relaunch when installation finishes."
        static let tryAgain = "Try again"
        static let upToDateTitle = "Skilled Transcriber is up to date"
    }

    /// The notices sheet and its links.
    enum Notices {
        static let allNotices = "All notices"
        static let bundledNotices = "Bundled notices"
        static let done = "Done"
        static let externalLinkHint = "External link, opens in your browser"
        static let hideLicense = "Hide license"
        static let jumpTitle = "Jump to section"
        static let modelTerms = "Model terms"
        static let openLink = "Open"
        static let sections = "Sections"
        static let showLicense = "Show license"
        static let thirdPartyNotices = "Third-party notices"
    }

    /// States shared by the About controls.
    enum Common {
        static let collapsed = "Collapsed"
        static let expanded = "Expanded"
    }
}
