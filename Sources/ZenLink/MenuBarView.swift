import SwiftUI

/// Content of the popover opened from the menu bar icon.
struct MenuBarView: View {
    let openSettings: () -> Void
    let copy: (String) -> Void

    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var log: ActivityLog

    var body: some View {
        VStack(alignment: .leading, spacing: DDS.Space.m) {
            header
            statistics
            if settings.keepRecentLinks { recent }
            footer
        }
        .padding(DDS.Space.m)
        .frame(width: 300)
        .background(DDS.Palette.background)
    }

    private var header: some View {
        Toggle(isOn: $settings.isEnabled) {
            HStack(alignment: .firstTextBaseline, spacing: DDS.Space.s) {
                Text("ZenLink")
                    .font(DDS.brand(DDS.Size.headline))
                    .foregroundStyle(DDS.Palette.text)
                    .accessibilityAddTraits(.isHeader)
                (settings.isEnabled ? Text("Active") : Text("Paused"))
                    .font(DDS.text(DDS.Size.small))
                    .foregroundStyle(DDS.Palette.muted)
            }
        }
        .toggleStyle(DDSSwitchStyle())
        .padding(.horizontal, DDS.Space.xs)
    }

    private var statistics: some View {
        Card(radius: DDS.Radius.medium) {
            HStack(spacing: 0) {
                stat(settings.todayCleaned, label: "Today")
                Rectangle().fill(DDS.Palette.border).frame(width: 1, height: 34)
                stat(settings.totalCleaned, label: "Total")
            }
            .padding(.vertical, DDS.Space.m)
        }
    }

    private func stat(_ value: Int, label: LocalizedStringKey) -> some View {
        VStack(spacing: DDS.Space.xxs) {
            Text(value, format: .number)
                .font(DDS.text(DDS.Size.headline, .semibold))
                .monospacedDigit()
                .foregroundStyle(DDS.Palette.text)
            Text(label)
                .font(DDS.text(DDS.Size.small))
                .foregroundStyle(DDS.Palette.muted)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private var recent: some View {
        VStack(alignment: .leading, spacing: DDS.Space.xs) {
            HStack {
                SectionLabel(title: "Recent")
                Spacer()
                if !log.items.isEmpty {
                    Button("Clear") { log.clear() }
                        .buttonStyle(.plain)
                        .font(DDS.text(DDS.Size.small))
                        .foregroundStyle(DDS.Palette.muted)
                        .padding(.horizontal, DDS.Space.s)
                }
            }
            if log.items.isEmpty {
                Text("Copy or click a link with trackers and it shows up here.")
                    .font(DDS.text(DDS.Size.small))
                    .foregroundStyle(DDS.Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, DDS.Space.s)
            } else {
                VStack(spacing: 0) {
                    ForEach(log.items) { item in
                        ActivityRow(item: item) { copy(item.cleaned) }
                    }
                }
            }
        }
    }

    private var footer: some View {
        VStack(spacing: 0) {
            Rectangle().fill(DDS.Palette.border).frame(height: 1).padding(.bottom, DDS.Space.xs)
            MenuRow(title: "Settings…", shortcut: "⌘,", action: openSettings)
            MenuRow(title: "Quit ZenLink", shortcut: "⌘Q") { NSApp.terminate(nil) }
        }
    }
}

private struct ActivityRow: View {
    let item: Activity
    let copy: () -> Void
    @State private var copied = false

    var body: some View {
        HoverRow(action: {
            copy()
            copied = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { copied = false }
        }) {
            HStack(spacing: DDS.Space.s) {
                Image(systemName: item.source == .clicked ? "cursorarrow.click" : "doc.on.clipboard")
                    .font(.system(size: DDS.Size.small))
                    .foregroundStyle(DDS.Palette.muted)
                    .frame(width: 21)
                    .accessibilityLabel(item.source == .clicked ? Text("Clicked") : Text("Copied"))
                VStack(alignment: .leading, spacing: 1) {
                    Text(item.host)
                        .font(DDS.text(DDS.Size.body, .medium))
                        .foregroundStyle(DDS.Palette.text)
                        .lineLimit(1)
                        .truncationMode(.middle)
                    Text(copied ? "Copied to clipboard" : detail)
                        .font(DDS.text(DDS.Size.caption))
                        .foregroundStyle(DDS.Palette.muted)
                }
                Spacer(minLength: DDS.Space.s)
                Text(item.date, format: .dateTime.hour().minute())
                    .font(DDS.text(DDS.Size.caption))
                    .monospacedDigit()
                    .foregroundStyle(DDS.Palette.muted)
            }
        }
        .help(item.cleaned)
        .accessibilityHint(Text("Copies the clean link"))
    }

    private var detail: LocalizedStringKey {
        item.removedCount > 0 ? "Trackers removed: \(item.removedCount)" : "Link simplified"
    }
}

private struct MenuRow: View {
    let title: LocalizedStringKey
    let shortcut: String
    let action: () -> Void

    var body: some View {
        HoverRow(action: action) {
            HStack {
                Text(title).font(DDS.text()).foregroundStyle(DDS.Palette.text)
                Spacer()
                Text(shortcut).font(DDS.text(DDS.Size.small)).foregroundStyle(DDS.Palette.muted)
            }
        }
    }
}
