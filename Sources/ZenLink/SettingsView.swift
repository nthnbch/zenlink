import SwiftUI
import ZenLinkCore

struct SettingsView: View {
    var body: some View {
        TabView {
            GeneralTab().tabItem { Label("General", systemImage: "gearshape") }
            ExclusionsTab().tabItem { Label("Exclusions", systemImage: "nosign") }
            AboutTab().tabItem { Label("About", systemImage: "info.circle") }
        }
        .padding(.top, 8)
    }
}

// MARK: - General

private struct GeneralTab: View {
    @EnvironmentObject private var settings: AppSettings

    var body: some View {
        Form {
            Section {
                Toggle("Clean copied links", isOn: $settings.isEnabled)
                Toggle("Launch at login", isOn: Binding(
                    get: { settings.launchAtLogin },
                    set: { settings.setLaunchAtLogin($0) }))
                if let error = settings.launchAtLoginError {
                    Text(error).font(.caption).foregroundStyle(.red)
                }
                Toggle("Notify when a link is cleaned", isOn: $settings.showNotifications)
            }

            Section("Cleaning") {
                Toggle(isOn: $settings.removeTrackingParams) {
                    Text("Remove tracking parameters")
                    Text("utm_*, fbclid, gclid, si, and site-specific trackers.")
                }
                Toggle(isOn: $settings.unwrapRedirects) {
                    Text("Unwrap redirect links")
                    Text("Replaces google.com/url?q=… style links with their destination. No network request.")
                }
                Toggle(isOn: $settings.normalizeUrls) {
                    Text("Normalize URLs")
                    Text("Lowercases the host and drops default ports.")
                }
            }

            Section("Statistics") {
                LabeledContent("Today", value: "\(settings.todayCleaned)")
                LabeledContent("Total", value: "\(settings.totalCleaned)")
                Button("Reset statistics", role: .destructive) { settings.resetStatistics() }
            }
        }
        .formStyle(.grouped)
        .onAppear { settings.refreshLaunchAtLogin() }
    }
}

// MARK: - Exclusions

private struct ExclusionsTab: View {
    @EnvironmentObject private var settings: AppSettings
    @State private var input = ""
    @State private var invalid = false

    var body: some View {
        Form {
            Section {
                HStack {
                    TextField("example.com", text: $input)
                        .onSubmit(add)
                    Button("Add", action: add)
                        .disabled(input.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                if invalid {
                    Text("That does not look like a domain.").font(.caption).foregroundStyle(.red)
                }
            } header: {
                Text("Links from these domains, and their subdomains, are never modified.")
                    .textCase(nil)
            }

            Section("Excluded domains") {
                if settings.excludedDomains.isEmpty {
                    Text("None").foregroundStyle(.secondary)
                }
                ForEach(settings.excludedDomains.sorted(), id: \.self) { domain in
                    HStack {
                        Text(domain).font(.system(.body, design: .monospaced))
                        Spacer()
                        Button {
                            settings.removeExcludedDomain(domain)
                        } label: {
                            Image(systemName: "minus.circle.fill")
                        }
                        .buttonStyle(.borderless)
                        .foregroundStyle(.secondary)
                        .help("Remove \(domain)")
                    }
                }
            }
        }
        .formStyle(.grouped)
    }

    private func add() {
        guard !input.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        if settings.addExcludedDomain(input) {
            input = ""
            invalid = false
        } else {
            invalid = true
        }
    }
}

// MARK: - About

private struct AboutTab: View {
    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "dev"
    }

    var body: some View {
        VStack(spacing: 14) {
            Spacer()
            Image(systemName: "link.circle.fill")
                .font(.system(size: 48))
                .foregroundStyle(Color.accentColor)
            Text("ZenLink").font(.title.weight(.semibold))
            Text("Version \(version)").font(.callout).foregroundStyle(.secondary)
            Text("ZenLink removes tracking parameters from the links you copy. Everything happens on your Mac: no network access, no analytics, no history written to disk.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .frame(maxWidth: 340)
            HStack(spacing: 16) {
                Link("Source code", destination: URL(string: "https://github.com/nthnbch/zenlink")!)
                Link("Report an issue", destination: URL(string: "https://github.com/nthnbch/zenlink/issues")!)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
}
