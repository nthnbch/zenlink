import AppKit
import SwiftUI

/// Dominium design system tokens, ported to SwiftUI.
///
/// Pure black and white (red only for destructive actions), Fibonacci spacing,
/// a type scale of 13 pt x phi^(n/4), Inter for text and UnifrakturCook for the
/// brand title only. Fonts ship inside the app bundle and are registered the
/// first time a window opens (see `registerFonts`); when they are missing, e.g.
/// under `swift run`, the system font is used.
enum DDS {

    /// Registering Inter costs about 20 MB, so it waits until the popover or the
    /// settings window is first shown. An idle ZenLink never pays for it.
    @MainActor
    static func registerFonts() {
        guard !fontsRegistered else { return }
        fontsRegistered = true
        guard let folder = Bundle.main.resourceURL?.appendingPathComponent("Fonts"),
              let files = try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
        else { return }
        let fonts = files.filter { $0.pathExtension == "ttf" } as CFArray
        CTFontManagerRegisterFontURLs(fonts, .process, true, nil)
    }

    @MainActor private static var fontsRegistered = false

    enum Palette {
        static let background = dynamic(light: 0xFAFAFA, dark: 0x0A0A0A)
        static let card = dynamic(light: 0xFFFFFF, dark: 0x141414)
        static let hover = dynamic(light: 0xF4F4F4, dark: 0x1A1A1A)
        static let border = dynamic(light: 0xE5E5E5, dark: 0x2E2E2E)
        /// Borders that identify a control (>= 3:1, WCAG 1.4.11).
        static let inputBorder = dynamic(light: 0x858585, dark: 0x757575)
        static let text = dynamic(light: 0x0D0D0D, dark: 0xF5F5F5)
        static let muted = dynamic(light: 0x6B6B6B, dark: 0xA3A3A3)
        /// Inverted surfaces: primary buttons, switch track when on.
        static let primary = text
        static let onPrimary = dynamic(light: 0xFFFFFF, dark: 0x0D0D0D)
        /// Switch knob when off: white on light, mid grey on dark so it stays visible.
        static let knobOff = dynamic(light: 0xFFFFFF, dark: 0x737373)
        /// Danger text and icons (>= 4.5:1). Red is only for destructive actions.
        static let danger = dynamic(light: 0xB91C1C, dark: 0xF87171)

        private static func dynamic(light: UInt32, dark: UInt32) -> Color {
            Color(nsColor: NSColor(name: nil) { appearance in
                let isDark = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
                return NSColor(hex: isDark ? dark : light)
            })
        }
    }

    /// Fibonacci spacing.
    enum Space {
        static let xxs: CGFloat = 3
        static let xs: CGFloat = 5
        static let s: CGFloat = 8
        static let m: CGFloat = 13
        static let l: CGFloat = 21
        static let xl: CGFloat = 34
    }

    enum Radius {
        static let small: CGFloat = 5
        static let medium: CGFloat = 13
        static let large: CGFloat = 21
    }

    /// 13 pt x phi^(n/4).
    enum Size {
        static let caption: CGFloat = 10.2   // n = -2
        static let small: CGFloat = 11.5     // n = -1
        static let body: CGFloat = 13        // n = 0
        static let headline: CGFloat = 21    // n = 4
        static let display: CGFloat = 34     // n = 8
    }

    static func text(_ size: CGFloat = Size.body, _ weight: Font.Weight = .regular) -> Font {
        .custom("Inter", size: size).weight(weight)
    }

    static func brand(_ size: CGFloat) -> Font {
        .custom("UnifrakturCook-Bold", size: size)
    }

    static func animation(reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .timingCurve(0.4, 0, 0.2, 1, duration: 0.144) // Fibonacci ms
    }
}

// MARK: - Components

/// A card: white (or near-black) surface with a hairline border.
struct Card<Content: View>: View {
    var radius: CGFloat = DDS.Radius.large
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) { content }
            .background(DDS.Palette.card, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous)
                .strokeBorder(DDS.Palette.border, lineWidth: 1))
    }
}

/// Section title shown above a card.
struct SectionLabel: View {
    let title: LocalizedStringKey
    var body: some View {
        Text(title)
            .font(DDS.text(DDS.Size.small, .semibold))
            .foregroundStyle(DDS.Palette.muted)
            .padding(.horizontal, DDS.Space.m)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Monochrome switch: black track when on in light mode, white in dark mode.
struct DDSSwitchStyle: ToggleStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: DDS.Space.m) {
            configuration.label
            Spacer(minLength: 0)
            ZStack(alignment: configuration.isOn ? .trailing : .leading) {
                Capsule()
                    .fill(configuration.isOn ? DDS.Palette.primary : DDS.Palette.hover)
                    .overlay(Capsule().strokeBorder(configuration.isOn ? .clear : DDS.Palette.inputBorder,
                                                    lineWidth: 1))
                Circle()
                    .fill(configuration.isOn ? DDS.Palette.onPrimary : DDS.Palette.knobOff)
                    .overlay(Circle().strokeBorder(DDS.Palette.border, lineWidth: configuration.isOn ? 0 : 1))
                    .padding(DDS.Space.xxs)
            }
            .frame(width: 34, height: 21)
            .opacity(isEnabled ? 1 : 0.4)
            .animation(DDS.animation(reduceMotion: reduceMotion), value: configuration.isOn)
        }
        .contentShape(Rectangle())
        .onTapGesture { configuration.isOn.toggle() }
    }
}

/// Title plus optional muted description, used as a toggle or row label.
struct RowLabel: View {
    let title: LocalizedStringKey
    var detail: LocalizedStringKey?

    var body: some View {
        VStack(alignment: .leading, spacing: DDS.Space.xxs) {
            Text(title).font(DDS.text()).foregroundStyle(DDS.Palette.text)
            if let detail {
                Text(detail)
                    .font(DDS.text(DDS.Size.small))
                    .foregroundStyle(DDS.Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

enum DDSButtonKind { case primary, secondary, danger }

struct DDSButtonStyle: ButtonStyle {
    var kind: DDSButtonKind = .secondary
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(DDS.text(DDS.Size.body, .medium))
            .foregroundStyle(foreground)
            .padding(.horizontal, DDS.Space.m)
            .frame(minHeight: 34)
            .background(background, in: RoundedRectangle(cornerRadius: DDS.Radius.medium, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: DDS.Radius.medium, style: .continuous)
                .strokeBorder(kind == .primary ? .clear : DDS.Palette.inputBorder, lineWidth: 1))
            .opacity(isEnabled ? (configuration.isPressed ? 0.7 : 1) : 0.382)
            .contentShape(RoundedRectangle(cornerRadius: DDS.Radius.medium, style: .continuous))
    }

    private var foreground: Color {
        switch kind {
        case .primary: DDS.Palette.onPrimary
        case .secondary: DDS.Palette.text
        case .danger: DDS.Palette.danger
        }
    }

    private var background: Color {
        kind == .primary ? DDS.Palette.primary : DDS.Palette.card
    }
}

/// Full-width row that highlights in grey on hover, like a menu item.
struct HoverRow<Label: View>: View {
    let action: () -> Void
    @ViewBuilder var label: Label
    @State private var hovering = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: action) {
            label
                .padding(.horizontal, DDS.Space.s)
                .padding(.vertical, DDS.Space.xs)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(hovering ? DDS.Palette.hover : .clear,
                            in: RoundedRectangle(cornerRadius: DDS.Radius.small, style: .continuous))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { over in withAnimation(DDS.animation(reduceMotion: reduceMotion)) { hovering = over } }
    }
}

// MARK: - Helpers

extension NSColor {
    convenience init(hex: UInt32) {
        self.init(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
                  green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255,
                  alpha: 1)
    }
}

extension Color {
    init(hex: UInt32) { self.init(nsColor: NSColor(hex: hex)) }
}
