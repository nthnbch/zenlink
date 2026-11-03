import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Menu bar only: no Dock icon, even when launched outside an app bundle.
        NSApp.setActivationPolicy(.accessory)
    }
}

@main
struct ZenLinkApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate
    @StateObject private var settings = AppSettings.shared
    @StateObject private var monitor = ClipboardMonitor()

    var body: some Scene {
        MenuBarExtra {
            MenuBarView()
                .environmentObject(settings)
                .environmentObject(monitor)
        } label: {
            Image(systemName: settings.isEnabled ? "link.circle.fill" : "link.circle")
        }
        .menuBarExtraStyle(.window)

        Window("ZenLink Settings", id: SettingsWindow.id) {
            SettingsView()
                .environmentObject(settings)
                .frame(width: 480, height: 420)
        }
        .windowResizability(.contentSize)
    }
}

enum SettingsWindow {
    static let id = "settings"
}
