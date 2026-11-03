import Foundation
import ServiceManagement
import ZenLinkCore

/// User preferences, persisted in UserDefaults.
@MainActor
final class AppSettings: ObservableObject {
    static let shared = AppSettings()

    private let defaults = UserDefaults.standard

    @Published var isEnabled: Bool { didSet { defaults.set(isEnabled, forKey: "isEnabled") } }
    @Published var showNotifications: Bool {
        didSet {
            defaults.set(showNotifications, forKey: "showNotifications")
            if showNotifications { Notifier.requestAuthorization() }
        }
    }
    @Published var removeTrackingParams: Bool { didSet { defaults.set(removeTrackingParams, forKey: "removeTrackingParams") } }
    @Published var unwrapRedirects: Bool { didSet { defaults.set(unwrapRedirects, forKey: "unwrapRedirects") } }
    @Published var normalizeUrls: Bool { didSet { defaults.set(normalizeUrls, forKey: "normalizeUrls") } }
    @Published var excludedDomains: Set<String> {
        didSet { defaults.set(excludedDomains.sorted(), forKey: "excludedDomains") }
    }
    @Published private(set) var totalCleaned: Int { didSet { defaults.set(totalCleaned, forKey: "totalCleaned") } }
    @Published private(set) var todayCleaned: Int { didSet { defaults.set(todayCleaned, forKey: "todayCleaned") } }

    /// Reflects the real state of the login item, which the user can also change
    /// from System Settings.
    @Published private(set) var launchAtLogin: Bool
    @Published private(set) var launchAtLoginError: String?

    private var todayStamp: String {
        didSet { defaults.set(todayStamp, forKey: "todayStamp") }
    }

    private init() {
        let defaults = UserDefaults.standard
        func bool(_ key: String, _ fallback: Bool) -> Bool { defaults.object(forKey: key) as? Bool ?? fallback }
        isEnabled = bool("isEnabled", true)
        showNotifications = bool("showNotifications", false)
        removeTrackingParams = bool("removeTrackingParams", true)
        unwrapRedirects = bool("unwrapRedirects", bool("removeRedirects", true))
        normalizeUrls = bool("normalizeUrls", true)
        excludedDomains = Set(defaults.stringArray(forKey: "excludedDomains") ?? [])
        totalCleaned = defaults.integer(forKey: "totalCleaned")
        todayCleaned = defaults.integer(forKey: "todayCleaned")
        todayStamp = defaults.string(forKey: "todayStamp") ?? ""
        launchAtLogin = SMAppService.mainApp.status == .enabled
        rollOverDayIfNeeded()
    }

    /// The cleaner configuration matching the current preferences.
    var cleanerOptions: URLCleaner.Options {
        .init(removeTrackingParameters: removeTrackingParams,
              unwrapRedirects: unwrapRedirects,
              normalize: normalizeUrls,
              excludedDomains: excludedDomains)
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
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f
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
        launchAtLogin = SMAppService.mainApp.status == .enabled
    }

    func refreshLaunchAtLogin() {
        launchAtLogin = SMAppService.mainApp.status == .enabled
    }
}
