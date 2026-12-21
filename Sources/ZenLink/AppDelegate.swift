import AppKit
import Combine
import SwiftUI

@main
enum ZenLinkMain {
    @MainActor
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        // Menu bar only: no Dock icon, even when launched outside an app bundle.
        app.setActivationPolicy(.accessory)
        withExtendedLifetime(delegate) { app.run() }
    }
}

/// Owns the status item, the popover and the settings window.
///
/// Both SwiftUI views are built when opened and released when closed, so an
/// idle ZenLink holds no view hierarchy: only the status item and a timer.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSPopoverDelegate, NSWindowDelegate {
    private let settings = AppSettings.shared
    private lazy var log = ActivityLog(settings: settings)
    private lazy var monitor = ClipboardMonitor(settings: settings, log: log)
    private lazy var router = LinkRouter(settings: settings, log: log)

    private var statusItem: NSStatusItem?
    private var popover: NSPopover?
    private var settingsWindow: NSWindow?
    private var subscriptions: Set<AnyCancellable> = []

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.mainMenu = makeMainMenu()

        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.target = self
        item.button?.action = #selector(togglePopover(_:))
        statusItem = item

        settings.$isEnabled
            .sink { [weak self] enabled in self?.apply(enabled: enabled) }
            .store(in: &subscriptions)
        settings.$showMenuBarIcon
            .sink { [weak self] visible in self?.statusItem?.isVisible = visible }
            .store(in: &subscriptions)
        settings.$keepRecentLinks
            .sink { [weak self] keep in if !keep { self?.log.clear() } }
            .store(in: &subscriptions)
    }

    /// Opening ZenLink again (Finder, Spotlight) shows the settings. This is the
    /// way back when the menu bar icon is hidden.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showSettings()
        return false
    }

    /// Links clicked in other apps, when ZenLink is the default browser.
    func application(_ application: NSApplication, open urls: [URL]) {
        router.open(urls)
    }

    /// The Dominium "z" (UnifrakturCook), as a template image so macOS tints it for light, dark and paused.
    /// Falls back to the system "link" symbol when the bundle has no resources (`swift run`).
    private static let menuBarImage: NSImage? = {
        let image = Bundle.main.image(forResource: "MenuBarTemplate")
            ?? NSImage(systemSymbolName: "link", accessibilityDescription: nil)
        image?.size = NSSize(width: 22, height: 22)
        image?.isTemplate = true
        image?.accessibilityDescription = "ZenLink"
        return image
    }()

    private func apply(enabled: Bool) {
        enabled ? monitor.start() : monitor.stop()
        guard let button = statusItem?.button else { return }
        button.image = Self.menuBarImage
        button.appearsDisabled = !enabled
        button.toolTip = enabled ? "ZenLink" : String(localized: "ZenLink (paused)")
    }

    // MARK: Popover

    @objc private func togglePopover(_ sender: NSStatusBarButton) {
        if let popover, popover.isShown {
            popover.performClose(sender)
            return
        }
        DDS.registerFonts()
        let view = MenuBarView(openSettings: { [weak self] in self?.showSettings() },
                               copy: { [weak self] link in self?.monitor.write(link) })
            .environmentObject(settings)
            .environmentObject(log)
        let controller = NSHostingController(rootView: view)
        controller.sizingOptions = .preferredContentSize

        let popover = NSPopover()
        popover.behavior = .transient
        popover.animates = !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        popover.delegate = self
        popover.contentViewController = controller
        self.popover = popover

        activate()
        popover.show(relativeTo: sender.bounds, of: sender, preferredEdge: .minY)
        popover.contentViewController?.view.window?.makeKey()
    }

    func popoverDidClose(_ notification: Notification) {
        popover?.contentViewController = nil
        popover = nil
    }

    // MARK: Settings window

    @objc func showSettings() {
        popover?.performClose(nil)
        router.refresh()
        settings.refreshLaunchAtLogin()

        if settingsWindow == nil {
            DDS.registerFonts()
            let view = SettingsView()
                .environmentObject(settings)
                .environmentObject(router)
            let window = NSWindow(contentViewController: NSHostingController(rootView: view))
            window.title = String(localized: "ZenLink Settings")
            window.styleMask = [.titled, .closable, .fullSizeContentView]
            window.titlebarAppearsTransparent = true
            window.titleVisibility = .hidden
            window.isMovableByWindowBackground = true
            window.isReleasedWhenClosed = false
            window.delegate = self
            window.center()
            settingsWindow = window
        }
        activate()
        settingsWindow?.makeKeyAndOrderFront(nil)
    }

    func windowWillClose(_ notification: Notification) {
        guard (notification.object as? NSWindow) === settingsWindow else { return }
        // Let AppKit finish closing before the window and its views are released.
        DispatchQueue.main.async { [weak self] in
            self?.settingsWindow?.contentViewController = nil
            self?.settingsWindow = nil
        }
    }

    private func activate() {
        if #available(macOS 14, *) { NSApp.activate() } else { NSApp.activate(ignoringOtherApps: true) }
    }

    // MARK: Main menu

    /// Never shown (ZenLink has no menu bar of its own), but it gives the
    /// settings window the standard shortcuts: ⌘, ⌘W ⌘Q and copy and paste.
    private func makeMainMenu() -> NSMenu {
        let main = NSMenu()

        let app = NSMenu()
        app.addItem(withTitle: String(localized: "Settings…"), action: #selector(showSettings), keyEquivalent: ",")
            .target = self
        app.addItem(.separator())
        app.addItem(withTitle: String(localized: "Quit ZenLink"), action: #selector(NSApplication.terminate(_:)),
                    keyEquivalent: "q")

        let edit = NSMenu(title: "Edit")
        edit.addItem(withTitle: "Undo", action: Selector(("undo:")), keyEquivalent: "z")
        edit.addItem(withTitle: "Redo", action: Selector(("redo:")), keyEquivalent: "Z")
        edit.addItem(.separator())
        edit.addItem(withTitle: "Cut", action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        edit.addItem(withTitle: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        edit.addItem(withTitle: "Paste", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        edit.addItem(withTitle: "Select All", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")

        let window = NSMenu(title: "Window")
        window.addItem(withTitle: "Close", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")

        for submenu in [app, edit, window] {
            let item = NSMenuItem()
            item.submenu = submenu
            main.addItem(item)
        }
        return main
    }
}
