import Foundation
import Combine

/// Localized strings for ZenLink
enum Strings {
    // MARK: - Menu Bar
    static let appName = "ZenLink"
    static let statusActive = "Active"
    static let statusInactive = "Inactive"
    static let tooltipDisable = "Disable ZenLink"
    static let tooltipEnable = "Enable ZenLink"
    
    // MARK: - Statistics
    static let today = "Today"
    static let total = "Total"
    
    // MARK: - Activity
    static let recentActivity = "Recent Activity"
    static let noRecentActivity = "No recent activity"
    static let activityCleaned = "Cleaned: %@"
    static let activityIgnored = "Ignored: %@"
    static let timeNow = "Now"
    
    // MARK: - Actions
    static let settingsMenu = "Settings…"
    static let tooltipSettings = "Open ZenLink settings"
    static let quitZenlink = "Quit ZenLink"
    static let tooltipQuit = "Quit ZenLink"
    
    // MARK: - Settings
    static let settingsTitle = "ZenLink Settings"
    static let tabGeneral = "General"
    static let tabExclusions = "Exclusions"
    static let tabAdvanced = "Advanced"
    static let tabInformation = "Information"
    
    // MARK: - General Settings
    static let sectionFunctionality = "Functionality"
    static let enableZenlink = "Enable ZenLink"
    static let enableZenlinkHelp = "Enables or disables automatic URL cleaning"
    static let launchAtLogin = "Launch at startup"
    static let launchAtLoginHelp = "Automatically launch ZenLink when macOS starts"
    static let showNotifications = "Show notifications"
    static let showNotificationsHelp = "Show a notification when a link is cleaned"
    static let sectionStatistics = "Statistics"
    static let resetStatistics = "Reset Statistics"
    
    // MARK: - Exclusions
    static let exclusionsDescription = "Links from these domains will not be modified"
    static let addDomain = "Add a domain"
    static let domainPlaceholder = "example.com"
    static let addButton = "Add"
    static let excludedDomains = "Excluded domains"
    static let noExcludedDomains = "No excluded domains"
    static let removeButton = "Remove"
    
    // MARK: - Advanced Settings
    static let sectionUrlCleaning = "URL Cleaning  "
    static let removeTrackingParams = "Remove tracking parameters"
    static let removeTrackingParamsHelp = "Removes utm_*, fbclid, gclid, etc."
    static let removeRedirects = "Remove redirections"
    static let removeRedirectsHelp = "Unfolds shortened links and redirections"
    static let normalizeUrls = "Normalize URLs"
    static let normalizeUrlsHelp = "Standardizes URL format"
    static let sectionPerformance = "Performance"
    static let monitoringDelay = "Monitoring delay"
    static let monitoringDelayHelp = "A shorter delay improves responsiveness but uses more resources"
    static let sectionPrivacy = "Privacy"
    static let privacyLocal = "100% local processing"
    static let privacyNoData = "No data collection"
    static let privacyOpenSource = "Open source code"
    static let privacyNoHistory = "No history stored"
    
    // MARK: - Information
    static let informationTitle = "About ZenLink"
    static let appDescription = "ZenLink automatically cleans tracking parameters from URLs you copy, protecting your privacy while maintaining functionality."
    static let versionLabel = "Version"
    static let repositoryLabel = "Source Code"
    static let websiteLabel = "Website"
    static let developerLabel = "Developer"
    static let supportLabel = "Support"
    static let supportDescription = "If you encounter any issues or have suggestions, please visit our GitHub repository."
}

/// Convenience extension to use Strings enum with .localized syntax
extension String {
    var localized: String {
        switch self {
        case "app_name": return Strings.appName
        case "status_active": return Strings.statusActive
        case "status_inactive": return Strings.statusInactive
        case "tooltip_disable": return Strings.tooltipDisable
        case "tooltip_enable": return Strings.tooltipEnable
        case "today": return Strings.today
        case "total": return Strings.total
        case "recent_activity": return Strings.recentActivity
        case "no_recent_activity": return Strings.noRecentActivity
        case "activity_cleaned": return Strings.activityCleaned
        case "activity_ignored": return Strings.activityIgnored
        case "time_now": return Strings.timeNow
        case "settings_menu": return Strings.settingsMenu
        case "tooltip_settings": return Strings.tooltipSettings
        case "quit_zenlink": return Strings.quitZenlink
        case "tooltip_quit": return Strings.tooltipQuit
        case "settings_title": return Strings.settingsTitle
        case "tab_general": return Strings.tabGeneral
        case "tab_exclusions": return Strings.tabExclusions
        case "tab_advanced": return Strings.tabAdvanced
        case "tab_information": return Strings.tabInformation
        case "section_functionality": return Strings.sectionFunctionality
        case "enable_zenlink": return Strings.enableZenlink
        case "enable_zenlink_help": return Strings.enableZenlinkHelp
        case "launch_at_login": return Strings.launchAtLogin
        case "launch_at_login_help": return Strings.launchAtLoginHelp
        case "show_notifications": return Strings.showNotifications
        case "show_notifications_help": return Strings.showNotificationsHelp
        case "section_statistics": return Strings.sectionStatistics
        case "reset_statistics": return Strings.resetStatistics
        case "exclusions_description": return Strings.exclusionsDescription
        case "add_domain": return Strings.addDomain
        case "domain_placeholder": return Strings.domainPlaceholder
        case "add_button": return Strings.addButton
        case "excluded_domains": return Strings.excludedDomains
        case "no_excluded_domains": return Strings.noExcludedDomains
        case "remove_button": return Strings.removeButton
        case "section_url_cleaning": return Strings.sectionUrlCleaning
        case "remove_tracking_params": return Strings.removeTrackingParams
        case "remove_tracking_params_help": return Strings.removeTrackingParamsHelp
        case "remove_redirects": return Strings.removeRedirects
        case "remove_redirects_help": return Strings.removeRedirectsHelp
        case "normalize_urls": return Strings.normalizeUrls
        case "normalize_urls_help": return Strings.normalizeUrlsHelp
        case "section_performance": return Strings.sectionPerformance
        case "monitoring_delay": return Strings.monitoringDelay
        case "monitoring_delay_help": return Strings.monitoringDelayHelp
        case "section_privacy": return Strings.sectionPrivacy
        case "privacy_local": return Strings.privacyLocal
        case "privacy_no_data": return Strings.privacyNoData
        case "privacy_open_source": return Strings.privacyOpenSource
        case "privacy_no_history": return Strings.privacyNoHistory
        case "information_title": return Strings.informationTitle
        case "app_description": return Strings.appDescription
        case "version_label": return Strings.versionLabel
        case "repository_label": return Strings.repositoryLabel
        case "website_label": return Strings.websiteLabel
        case "developer_label": return Strings.developerLabel
        case "support_label": return Strings.supportLabel
        case "support_description": return Strings.supportDescription
        case "subtitle": return "Automatic link cleaning"
        default: return self
        }
    }
    
    func localized(comment: String = "") -> String {
        return self.localized
    }
}

class AppSettings: ObservableObject {
    static let shared = AppSettings()
    
    @Published var isEnabled: Bool {
        didSet {
            UserDefaults.standard.set(isEnabled, forKey: "isEnabled")
        }
    }
    
    @Published var launchAtLogin: Bool {
        didSet {
            UserDefaults.standard.set(launchAtLogin, forKey: "launchAtLogin")
            configureLaunchAtLogin()
        }
    }
    
    @Published var showNotifications: Bool {
        didSet {
            UserDefaults.standard.set(showNotifications, forKey: "showNotifications")
        }
    }
    
    @Published var removeTrackingParams: Bool {
        didSet {
            UserDefaults.standard.set(removeTrackingParams, forKey: "removeTrackingParams")
        }
    }
    
    @Published var removeRedirects: Bool {
        didSet {
            UserDefaults.standard.set(removeRedirects, forKey: "removeRedirects")
        }
    }
    
    @Published var normalizeUrls: Bool {
        didSet {
            UserDefaults.standard.set(normalizeUrls, forKey: "normalizeUrls")
        }
    }
    
    @Published var clipboardCheckInterval: Double {
        didSet {
            UserDefaults.standard.set(clipboardCheckInterval, forKey: "clipboardCheckInterval")
        }
    }
    
    @Published var excludedDomains: Set<String> {
        didSet {
            UserDefaults.standard.set(Array(excludedDomains), forKey: "excludedDomains")
        }
    }
    
    @Published var totalCleaned: Int {
        didSet {
            UserDefaults.standard.set(totalCleaned, forKey: "totalCleaned")
        }
    }
    
    private init() {
        self.isEnabled = UserDefaults.standard.object(forKey: "isEnabled") as? Bool ?? true
        self.launchAtLogin = UserDefaults.standard.object(forKey: "launchAtLogin") as? Bool ?? false
        self.showNotifications = UserDefaults.standard.object(forKey: "showNotifications") as? Bool ?? true
        self.removeTrackingParams = UserDefaults.standard.object(forKey: "removeTrackingParams") as? Bool ?? true
        self.removeRedirects = UserDefaults.standard.object(forKey: "removeRedirects") as? Bool ?? false
        self.normalizeUrls = UserDefaults.standard.object(forKey: "normalizeUrls") as? Bool ?? true
        self.clipboardCheckInterval = UserDefaults.standard.object(forKey: "clipboardCheckInterval") as? Double ?? 0.5
        self.totalCleaned = UserDefaults.standard.object(forKey: "totalCleaned") as? Int ?? 0
        
        let savedDomains = UserDefaults.standard.array(forKey: "excludedDomains") as? [String] ?? []
        self.excludedDomains = Set(savedDomains)
    }
    
    func addExcludedDomain(_ domain: String) {
        let cleanDomain = domain.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !cleanDomain.isEmpty {
            excludedDomains.insert(cleanDomain)
        }
    }
    
    func removeExcludedDomain(_ domain: String) {
        excludedDomains.remove(domain)
    }
    
    func incrementTotalCleaned() {
        totalCleaned += 1
    }
    
    func resetStatistics() {
        totalCleaned = 0
    }
    
    private func configureLaunchAtLogin() {
        // Launch at login configuration
        // TODO: Implement using ServiceManagement framework or Login Items API
        // Note: Requires proper app entitlements and configuration
    }
}
