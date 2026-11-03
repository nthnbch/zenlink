import SwiftUI

struct MenuBarView: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var monitor: ClipboardMonitor
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            Divider()
            statistics
            Divider()
            activity
            Divider()
            footer
        }
        .frame(width: 300)
    }

    private var header: some View {
        HStack {
            Text("ZenLink").font(.headline)
            Spacer()
            Text(settings.isEnabled ? "Active" : "Paused")
                .font(.caption)
                .foregroundStyle(.secondary)
            Toggle("Enable ZenLink", isOn: $settings.isEnabled)
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.small)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }

    private var statistics: some View {
        HStack(spacing: 0) {
            stat(value: settings.todayCleaned, label: "Today")
            Divider().frame(height: 28)
            stat(value: settings.totalCleaned, label: "Total")
        }
        .padding(.vertical, 10)
    }

    private func stat(value: Int, label: LocalizedStringKey) -> some View {
        VStack(spacing: 2) {
            Text("\(value)")
                .font(.system(.title2, design: .rounded).weight(.semibold))
                .monospacedDigit()
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private var activity: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Recent")
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 14)
                .padding(.top, 8)

            if monitor.recentActivity.isEmpty {
                Text("Copy a link and it will show up here.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
            } else {
                ForEach(monitor.recentActivity) { item in
                    ActivityRow(item: item) { monitor.write(item.cleaned) }
                }
            }
        }
        .padding(.bottom, 6)
    }

    private var footer: some View {
        VStack(spacing: 0) {
            MenuButton(title: "Settings…", shortcut: ",") {
                NSApp.activate(ignoringOtherApps: true)
                openWindow(id: SettingsWindow.id)
            }
            MenuButton(title: "Quit ZenLink", shortcut: "q") {
                NSApp.terminate(nil)
            }
        }
        .padding(.vertical, 4)
    }
}

private struct ActivityRow: View {
    let item: Activity
    let copy: () -> Void
    @State private var copied = false
    @State private var hovering = false

    var body: some View {
        Button {
            copy()
            copied = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { copied = false }
        } label: {
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(item.host).font(.callout).lineLimit(1)
                    Text(removedLabel).font(.caption2).foregroundStyle(.secondary)
                }
                Spacer(minLength: 8)
                Text(copied ? "Copied" : "Copy")
                    .font(.caption)
                    .foregroundStyle(copied ? Color.green : Color.secondary)
                    .opacity(copied || hovering ? 1 : 0)
                Text(item.date, style: .relative)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 4)
            .background(hovering ? Color.primary.opacity(0.08) : .clear)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .help(item.cleaned)
    }

    private var removedLabel: String {
        item.removedCount > 0 ? String(localized: "\(item.removedCount) parameter(s) removed") : String(localized: "Link simplified")
    }
}

private struct MenuButton: View {
    let title: LocalizedStringKey
    let shortcut: KeyEquivalent
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                Spacer()
                Text("⌘" + String(shortcut.character).uppercased())
                    .foregroundStyle(.secondary)
            }
            .font(.callout)
            .padding(.horizontal, 14)
            .padding(.vertical, 5)
            .background(hovering ? Color.accentColor.opacity(0.9) : .clear)
            .foregroundStyle(hovering ? Color.white : Color.primary)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .keyboardShortcut(shortcut, modifiers: .command)
        .onHover { hovering = $0 }
    }
}
