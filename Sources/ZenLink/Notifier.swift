import Foundation
import UserNotifications

/// Thin wrapper around UNUserNotificationCenter.
///
/// Notification Center keeps delivered notifications on disk, so they never
/// contain the link or its domain, only a count.
/// Notifications need a real .app bundle, so every call is a no-op under `swift run`.
enum Notifier {
    private static var isAvailable: Bool { Bundle.main.bundleURL.pathExtension == "app" }
    private static let identifier = "link-cleaned"

    static func requestAuthorization() {
        guard isAvailable else { return }
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert]) { _, _ in }
    }

    static func notifyCleaned(removedCount: Int) {
        guard isAvailable else { return }
        let content = UNMutableNotificationContent()
        content.title = String(localized: "Link cleaned")
        content.body = String(localized: "Trackers removed: \(removedCount)")
        // A fixed identifier replaces the previous notification instead of piling up.
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }
}
