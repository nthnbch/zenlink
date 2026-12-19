import SwiftUI
import ZenLinkCore

/// The settings window: one scrolling page of cards.
struct SettingsView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DDS.Space.l) {
                Header()
                GeneralSection()
                CleaningSection()
                ClickedLinksSection()
                ExclusionsSection()
                StatisticsSection()
                AboutFooter()
            }
            .padding(.horizontal, DDS.Space.l)
            .padding(.top, DDS.Space.xl)
            .padding(.bottom, DDS.Space.l)
        }
        .frame(width: 440, height: 610)
        .background(DDS.Palette.background.ignoresSafeArea())
        .tint(DDS.Palette.primary)
    }
}

// MARK: - Building blocks

private struct SettingsSection<Content: View>: View {
    let title: LocalizedStringKey
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: DDS.Space.s) {
            SectionLabel(title: title)
            Card {
                VStack(alignment: .leading, spacing: 0) {
                    content
                }
            }
        }
    }
}

private struct Row<Content: View>: View {
    var divider = true
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 0) {
            content
                .padding(.horizontal, DDS.Space.m)
                .padding(.vertical, DDS.Space.m)
            if divider {
                Rectangle().fill(DDS.Palette.border).frame(height: 1).padding(.leading, DDS.Space.m)
            }
        }
    }
}

private struct SwitchRow: View {
    let title: LocalizedStringKey
    var detail: LocalizedStringKey?
    @Binding var isOn: Bool
    var divider = true

    var body: some View {
        Row(divider: divider) {
            Toggle(isOn: $isOn) { RowLabel(title: title, detail: detail) }
                .toggleStyle(DDSSwitchStyle())
        }
    }
}

// MARK: - Sections

private struct Header: View {
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: DDS.Space.s) {
            Text("ZenLink")
                .font(DDS.brand(DDS.Size.display))
                .foregroundStyle(DDS.Palette.text)
                .accessibilityAddTraits(.isHeader)
            Text("Version \(AboutFooter.version)")
                .font(DDS.text(DDS.Size.small))
                .foregroundStyle(DDS.Palette.muted)
        }
        .padding(.horizontal, DDS.Space.m)
    }
}

private struct GeneralSection: View {
    @EnvironmentObject private var settings: AppSettings

    var body: some View {
        SettingsSection(title: "General") {
            SwitchRow(title: "Clean links", detail: "Pause to leave the clipboard and clicked links alone.",
                      isOn: $settings.isEnabled)
            SwitchRow(title: "Launch at login",
                      isOn: Binding(get: { settings.launchAtLogin }, set: { settings.setLaunchAtLogin($0) }),
                      divider: settings.launchAtLoginError != nil)
            if let error = settings.launchAtLoginError {
                Row(divider: false) {
                    Text(error).font(DDS.text(DDS.Size.small)).foregroundStyle(DDS.Palette.danger)
                }
            }
        }
        SettingsSection(title: "Discretion") {
            SwitchRow(title: "Show icon in the menu bar",
                      detail: "When hidden, open ZenLink again from Finder or Spotlight to see these settings.",
                      isOn: $settings.showMenuBarIcon)
            SwitchRow(title: "Show recent links in the menu",
                      detail: "The last five cleaned links, kept in memory only. Off keeps nothing.",
                      isOn: $settings.keepRecentLinks)
            SwitchRow(title: "Notify when a link is cleaned",
                      detail: "Shows only a count, never the link.",
                      isOn: $settings.showNotifications, divider: false)
        }
    }
}

private struct CleaningSection: View {
    @EnvironmentObject private var settings: AppSettings

    var body: some View {
        SettingsSection(title: "Cleaning") {
            SwitchRow(title: "Remove tracking parameters",
                      detail: "utm_*, fbclid, gclid, si and site-specific trackers.",
                      isOn: $settings.removeTrackingParams)
            SwitchRow(title: "Unwrap redirect links",
                      detail: "Turns google.com/url?q=… style links into their destination, without opening them.",
                      isOn: $settings.unwrapRedirects)
            SwitchRow(title: "Normalize links",
                      detail: "Lowercases the domain and drops default ports.",
                      isOn: $settings.normalizeUrls, divider: false)
        }
    }
}

private struct ClickedLinksSection: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var router: LinkRouter

    var body: some View {
        SettingsSection(title: "Clicked links") {
            Row {
                VStack(alignment: .leading, spacing: DDS.Space.m) {
                    RowLabel(title: router.isDefaultHandler ? "ZenLink cleans clicked links" : "Clean links you click",
                             detail: router.isDefaultHandler
                                 ? "Links clicked in Mail, Messages or any app are cleaned, then opened in your browser."
                                 : "ZenLink becomes the default browser: it cleans each clicked link and hands it to your real browser. macOS asks you to confirm.")
                    if router.isDefaultHandler {
                        Button("Stop cleaning clicked links") { router.restoreDefaultHandler() }
                            .buttonStyle(DDSButtonStyle())
                    } else {
                        Button("Clean clicked links") { router.becomeDefaultHandler() }
                            .buttonStyle(DDSButtonStyle(kind: .primary))
                    }
                }
            }
            Row(divider: false) {
                HStack {
                    RowLabel(title: "Open links in")
                    Spacer()
                    Picker("Open links in", selection: Binding(
                        get: { router.targetBrowser?.id ?? "" },
                        set: { settings.browserBundleID = $0 })) {
                        ForEach(router.browsers) { browser in
                            Text(browser.name).tag(browser.id)
                        }
                    }
                    .labelsHidden()
                    .fixedSize()
                    .disabled(router.browsers.isEmpty)
                }
            }
        }
    }
}

private struct ExclusionsSection: View {
    @EnvironmentObject private var settings: AppSettings
    @State private var input = ""
    @State private var invalid = false
    @FocusState private var focused: Bool

    var body: some View {
        SettingsSection(title: "Excluded domains") {
            Row(divider: !settings.excludedDomains.isEmpty) {
                VStack(alignment: .leading, spacing: DDS.Space.s) {
                    RowLabel(title: "Never change links from these domains",
                             detail: "Subdomains are included.")
                    HStack(spacing: DDS.Space.s) {
                        TextField("example.com", text: $input)
                            .textFieldStyle(.plain)
                            .font(DDS.text())
                            .focused($focused)
                            .onSubmit(add)
                            .padding(.horizontal, DDS.Space.m)
                            .frame(height: 34)
                            .background(DDS.Palette.card,
                                        in: RoundedRectangle(cornerRadius: DDS.Radius.medium, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: DDS.Radius.medium, style: .continuous)
                                .strokeBorder(invalid ? DDS.Palette.danger
                                              : focused ? DDS.Palette.primary : DDS.Palette.inputBorder,
                                              lineWidth: 1))
                        Button("Add", action: add)
                            .buttonStyle(DDSButtonStyle(kind: .primary))
                            .disabled(input.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                    if invalid {
                        Label("That does not look like a domain.", systemImage: "exclamationmark.circle")
                            .font(DDS.text(DDS.Size.small))
                            .foregroundStyle(DDS.Palette.danger)
                    }
                }
            }
            let domains = settings.excludedDomains.sorted()
            ForEach(domains, id: \.self) { domain in
                Row(divider: domain != domains.last) {
                    HStack {
                        Text(domain).font(DDS.text()).foregroundStyle(DDS.Palette.text)
                        Spacer()
                        Button { settings.removeExcludedDomain(domain) } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: DDS.Size.small, weight: .medium))
                                .foregroundStyle(DDS.Palette.muted)
                                .frame(width: 21, height: 21)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .help(Text("Remove \(domain)"))
                        .accessibilityLabel(Text("Remove \(domain)"))
                    }
                }
            }
        }
    }

    private func add() {
        guard !input.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        invalid = !settings.addExcludedDomain(input)
        if !invalid { input = "" }
    }
}

private struct StatisticsSection: View {
    @EnvironmentObject private var settings: AppSettings

    var body: some View {
        SettingsSection(title: "Statistics") {
            Row(divider: false) {
                HStack(spacing: DDS.Space.l) {
                    figure(settings.todayCleaned, "Today")
                    figure(settings.totalCleaned, "Total")
                    Spacer()
                    Button("Reset", role: .destructive) { settings.resetStatistics() }
                        .buttonStyle(DDSButtonStyle(kind: .danger))
                }
            }
        }
    }

    private func figure(_ value: Int, _ label: LocalizedStringKey) -> some View {
        VStack(alignment: .leading, spacing: DDS.Space.xxs) {
            Text(value, format: .number)
                .font(DDS.text(DDS.Size.headline, .semibold))
                .monospacedDigit()
                .foregroundStyle(DDS.Palette.text)
            Text(label).font(DDS.text(DDS.Size.small)).foregroundStyle(DDS.Palette.muted)
        }
        .accessibilityElement(children: .combine)
    }
}

private struct AboutFooter: View {
    static var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "dev"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DDS.Space.s) {
            Text("Everything happens on your Mac. No network access, no analytics, nothing you copy is stored or logged.")
                .font(DDS.text(DDS.Size.small))
                .foregroundStyle(DDS.Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: DDS.Space.m) {
                Link("Source code", destination: URL(string: "https://github.com/nthnbch/zenlink")!)
                Link("Report an issue", destination: URL(string: "https://github.com/nthnbch/zenlink/issues")!)
            }
            .font(DDS.text(DDS.Size.small, .medium))
            .foregroundStyle(DDS.Palette.text)
        }
        .padding(.horizontal, DDS.Space.m)
    }
}
