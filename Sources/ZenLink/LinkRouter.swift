import AppKit
import ZenLinkCore

/// Cleans links that are clicked in other apps.
///
/// Optional: once the user makes ZenLink the default browser, macOS hands it
/// every http(s) link that is clicked. ZenLink cleans the link and forwards it
/// to the real browser the user picked. Nothing is fetched or stored.
@MainActor
final class LinkRouter: ObservableObject {
    struct Browser: Identifiable, Hashable {
        let id: String   // bundle identifier
        let name: String
        let url: URL
    }

    @Published private(set) var isDefaultHandler = false
    @Published private(set) var browsers: [Browser] = []

    private let settings: AppSettings
    private let log: ActivityLog
    private let workspace = NSWorkspace.shared
    private static let probe = URL(string: "https://example.com")!
    private static let fallbackBrowserID = "com.apple.Safari"
    private var ownID: String { Bundle.main.bundleIdentifier ?? "" }

    init(settings: AppSettings, log: ActivityLog) {
        self.settings = settings
        self.log = log
    }

    /// Re-reads the installed browsers and the current default. Called when the
    /// settings window opens, not continuously.
    func refresh() {
        let ownID = ownID
        browsers = workspace.urlsForApplications(toOpen: Self.probe)
            .compactMap { url -> Browser? in
                guard let bundle = Bundle(url: url), let id = bundle.bundleIdentifier, id != ownID else { return nil }
                let name = FileManager.default.displayName(atPath: url.path)
                    .replacingOccurrences(of: ".app", with: "")
                return Browser(id: id, name: name, url: url)
            }
            .reduce(into: [Browser]()) { list, browser in
                if !list.contains(where: { $0.id == browser.id }) { list.append(browser) }
            }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }

        let current = defaultHandlerID
        isDefaultHandler = current == ownID
        if settings.browserBundleID == nil, let current, current != ownID {
            settings.browserBundleID = current
        }
    }

    private var defaultHandlerID: String? {
        workspace.urlForApplication(toOpen: Self.probe).flatMap { Bundle(url: $0)?.bundleIdentifier }
    }

    /// The browser clicked links are forwarded to.
    var targetBrowser: Browser? {
        let wanted = settings.browserBundleID ?? Self.fallbackBrowserID
        if let match = browsers.first(where: { $0.id == wanted }) { return match }
        guard wanted != ownID, let url = workspace.urlForApplication(withBundleIdentifier: wanted) else { return nil }
        return Browser(id: wanted, name: FileManager.default.displayName(atPath: url.path), url: url)
    }

    /// Asks macOS to send clicked links to ZenLink. macOS shows its own confirmation.
    func becomeDefaultHandler() {
        refresh()
        setDefaultHandler(Bundle.main.bundleURL)
    }

    /// Gives clicked links back to the chosen browser.
    func restoreDefaultHandler() {
        guard let browser = targetBrowser else { return }
        setDefaultHandler(browser.url)
    }

    private func setDefaultHandler(_ appURL: URL) {
        Task {
            for scheme in ["http", "https"] {
                try? await workspace.setDefaultApplication(at: appURL, toOpenURLsWithScheme: scheme)
            }
            refresh()
        }
    }

    // MARK: Opening

    /// Handles links and files macOS sends to ZenLink as the default browser.
    func open(_ urls: [URL]) {
        // Opening through the default handler would loop back to ZenLink.
        guard let browser = targetBrowser else { return NSSound.beep() }
        let forwarded = urls.map(cleaned)
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = true
        workspace.open(forwarded, withApplicationAt: browser.url, configuration: configuration)
    }

    private func cleaned(_ url: URL) -> URL {
        guard settings.isEnabled,
              let scheme = url.scheme?.lowercased(), scheme == "http" || scheme == "https",
              let result = settings.cleaner.clean(url.absoluteString),
              result.wasChanged,
              let clean = URL(string: result.cleaned)
        else { return url }
        log.record(result, source: .clicked)
        return clean
    }
}
