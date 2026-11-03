import SwiftUI
import Foundation

@main
struct ZenLinkApp: App {
    @StateObject private var appSettings = AppSettings.shared
    @StateObject private var clipboardManager = ClipboardManager()
    
    var body: some Scene {
        MenuBarExtra {
            MenuBarView()
                .environmentObject(appSettings)
                .environmentObject(clipboardManager)
        } label: {
            Label("ZenLink", systemImage: "link.circle.fill")
        }
        .menuBarExtraStyle(.window)
        
        Settings {
            SettingsView()
                .environmentObject(appSettings)
                .environmentObject(clipboardManager)
                .frame(minWidth: 500, minHeight: 400)
        }
    }
}
