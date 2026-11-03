import Foundation
import UserNotifications

/// Thin wrapper around UNUserNotificationCenter.
/// Notifications only work from a proper .app bundle, so every call is a no-op
/// when running as a bare executable (e.g. `swift run`).
enum Notifier {
    private static var isAvailable: Bool { Bundle.main.bundleURL.pathExtension == "app" }

    static func requestAuthorization() {
        guard isAvailable else { return }
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert]) { _, _ in }
    }

    static func notifyCleaned(host: String, removedCount: Int) {
        guard isAvailable else { return }
        let content = UNMutableNotificationContent()
        content.title = String(localized: "Link cleaned")
        content.body = removedCount > 0
            ? String(localized: "\(host): \(removedCount) tracking parameter(s) removed")
            : host
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }
}
