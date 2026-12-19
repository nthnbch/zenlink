import Foundation
import ServiceManagement
import ZenLinkCore

/// User preferences and the two counters, persisted in UserDefaults.
/// Nothing that was copied or clicked is ever stored here.
@MainActor
final class AppSettings: ObservableObject {
    static let shared = AppSettings()

    private let defaults = UserDefaults.standard

    @Published var isEnabled: Bool { didSet { defaults.set(isEnabled, forKey: Key.isEnabled) } }
    @Published var showNotifications: Bool {
        didSet {
            defaults.set(showNotifications, forKey: Key.showNotifications)
            if showNotifications { Notifier.requestAuthorization() }
        }
    }
    @Published var showMenuBarIcon: Bool { didSet { defaults.set(showMenuBarIcon, forKey: Key.showMenuBarIcon) } }
    /// Keep the last few cleaned links in memory for the menu. Off means nothing is kept.
    @Published var keepRecentLinks: Bool { didSet { defaults.set(keepRecentLinks, forKey: Key.keepRecentLinks) } }
    @Published var removeTrackingParams: Bool { didSet { defaults.set(removeTrackingParams, forKey: Key.removeTrackingParams) } }
    @Published var unwrapRedirects: Bool { didSet { defaults.set(unwrapRedirects, forKey: Key.unwrapRedirects) } }
    @Published var normalizeUrls: Bool { didSet { defaults.set(normalizeUrls, forKey: Key.normalizeUrls) } }
    @Published private(set) var excludedDomains: Set<String> {
        didSet { defaults.set(excludedDomains.sorted(), forKey: Key.excludedDomains) }
    }
    /// Browser that receives clicked links once ZenLink has cleaned them.
    @Published var browserBundleID: String? { didSet { defaults.set(browserBundleID, forKey: Key.browserBundleID) } }

    @Published private(set) var totalCleaned: Int { didSet { defaults.set(totalCleaned, forKey: Key.totalCleaned) } }
    @Published private(set) var todayCleaned: Int { didSet { defaults.set(todayCleaned, forKey: Key.todayCleaned) } }
    private var todayStamp: String { didSet { defaults.set(todayStamp, forKey: Key.todayStamp) } }

    /// Mirrors the real login item, which the user can also change in System Settings.
    @Published private(set) var launchAtLogin: Bool
    @Published private(set) var launchAtLoginError: String?

    private enum Key {
        static let isEnabled = "isEnabled"
        static let showNotifications = "showNotifications"
        static let showMenuBarIcon = "showMenuBarIcon"
        static let keepRecentLinks = "keepRecentLinks"
        static let removeTrackingParams = "removeTrackingParams"
        static let unwrapRedirects = "unwrapRedirects"
        static let legacyRemoveRedirects = "removeRedirects"
        static let normalizeUrls = "normalizeUrls"
        static let excludedDomains = "excludedDomains"
        static let browserBundleID = "browserBundleID"
        static let totalCleaned = "totalCleaned"
        static let todayCleaned = "todayCleaned"
        static let todayStamp = "todayStamp"
    }

    private init() {
        let defaults = UserDefaults.standard
        func bool(_ key: String, _ fallback: Bool) -> Bool { defaults.object(forKey: key) as? Bool ?? fallback }
        isEnabled = bool(Key.isEnabled, true)
        showNotifications = bool(Key.showNotifications, false)
        showMenuBarIcon = bool(Key.showMenuBarIcon, true)
        keepRecentLinks = bool(Key.keepRecentLinks, true)
        removeTrackingParams = bool(Key.removeTrackingParams, true)
        unwrapRedirects = bool(Key.unwrapRedirects, bool(Key.legacyRemoveRedirects, true))
        normalizeUrls = bool(Key.normalizeUrls, true)
        excludedDomains = Set(defaults.stringArray(forKey: Key.excludedDomains) ?? [])
        browserBundleID = defaults.string(forKey: Key.browserBundleID)
        totalCleaned = defaults.integer(forKey: Key.totalCleaned)
        todayCleaned = defaults.integer(forKey: Key.todayCleaned)
        todayStamp = defaults.string(forKey: Key.todayStamp) ?? ""
        launchAtLogin = SMAppService.mainApp.status == .enabled
        rollOverDayIfNeeded()
    }

    /// A cleaner configured with the current preferences.
    var cleaner: URLCleaner {
        URLCleaner(options: .init(removeTrackingParameters: removeTrackingParams,
                                  unwrapRedirects: unwrapRedirects,
                                  normalize: normalizeUrls,
                                  excludedDomains: excludedDomains))
    }

    // MARK: Statistics

    func recordCleaned() {
        rollOverDayIfNeeded()
        totalCleaned += 1
        todayCleaned += 1
    }

    func resetStatistics() {
        totalCleaned = 0
        todayCleaned = 0
    }

    func rollOverDayIfNeeded() {
        let stamp = Self.dayFormatter.string(from: Date())
        if stamp != todayStamp {
            todayStamp = stamp
            todayCleaned = 0
        }
    }

    private static let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    // MARK: Exclusions

    /// Returns false when the input is not a valid domain.
    @discardableResult
    func addExcludedDomain(_ input: String) -> Bool {
        guard let domain = URLCleaner.normalizedDomain(from: input) else { return false }
        excludedDomains.insert(domain)
        return true
    }

    func removeExcludedDomain(_ domain: String) {
        excludedDomains.remove(domain)
    }

    // MARK: Launch at login

    func setLaunchAtLogin(_ enabled: Bool) {
        do {
            if enabled { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
            launchAtLoginError = nil
        } catch {
            launchAtLoginError = error.localizedDescription
        }
        refreshLaunchAtLogin()
    }

    func refreshLaunchAtLogin() {
        launchAtLogin = SMAppService.mainApp.status == .enabled
    }
}
