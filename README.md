# ZenLink

A small macOS menu bar app that removes tracking parameters from the links you copy or click.

Copy `https://example.com/article?utm_source=newsletter&fbclid=abc&id=42` and paste
`https://example.com/article?id=42`. Everything happens on your Mac, with no network access.

## Install

1. Download `ZenLink-<version>.zip` from the [latest release](https://github.com/nthnbch/zenlink/releases/latest).
2. Unzip it and move `ZenLink.app` to `/Applications`.
3. Open it. A link icon appears in the menu bar.

The app is not notarized (there is no paid Apple Developer account behind it), so macOS
blocks the first launch. Either right-click the app and choose **Open**, or run:

```sh
xattr -dr com.apple.quarantine /Applications/ZenLink.app
```

Requires macOS 13 Ventura or later. The build is universal (Apple Silicon and Intel).
Each release ships a `.sha256` file you can check the download against.

## What it does

- Watches the clipboard and rewrites any copied web link that contains known trackers.
- Optionally cleans links you **click** in Mail, Messages, Slack or any other app: ZenLink becomes
  the default browser, cleans the link and hands it straight to your real browser (Settings >
  Clicked links). macOS asks you to confirm the change, and one button gives links back to your browser.
- Leaves everything else alone: text, passwords from a password manager, links with no trackers.
- Keeps parameters that change the page. A YouTube playlist keeps `list`, a search keeps `q`.
- Optionally unwraps redirect links such as `google.com/url?q=...` or `l.facebook.com/l.php?u=...`
  by reading the destination out of the URL, without visiting it.
- Lets you exclude domains and launch at login. English, French, German, Italian and Spanish.

### Discreet by design

- No Dock icon, no windows at launch, no sound. A monochrome link icon in the menu bar, dimmed when paused.
- The menu bar icon can be hidden entirely. Open ZenLink again from Finder or Spotlight to reach the settings.
- Notifications are off by default and, when on, show a count only, never the link.

### Light on resources

- About 15 MB of memory when idle and no measurable CPU use.
- macOS has no clipboard notification, so ZenLink reads the clipboard *change counter* (one integer)
  twice a second with a coalesced timer. The content is read only after a change, and the timer stops
  while ZenLink is paused.
- The menu and the settings window are built when opened and released when closed. The bundled fonts
  are loaded the first time one of them opens.

### What gets removed

| Scope | Examples |
| --- | --- |
| Everywhere | `utm_*`, `gclid`, `fbclid`, `msclkid`, `mc_eid`, `_ga`, `igsh`, `twclid`, `ttclid`, `pk_*`, `mtm_*` |
| Amazon | `tag`, `linkCode`, `pf_rd_*`, `pd_rd_*`, the `/ref=...` path suffix |
| YouTube | `si`, `feature`, `pp` |
| X / Twitter | `s`, `t` |
| Spotify | `si`, `context` |
| Google Search | `ved`, `ei`, `sxsrf`, `gs_lcp` |
| LinkedIn, Reddit, TikTok, eBay, AliExpress and more | site-specific share and tracking tokens |

Site-specific rules only apply to that site, so a `si` or `tag` parameter on another domain is left alone.
The full list is in [`TrackingRules.swift`](Sources/ZenLinkCore/TrackingRules.swift).

## Privacy

- No network requests, no analytics, no telemetry, no logs.
- Anything you copy that is not a single web link is dropped as soon as it is seen: the raw bytes are
  checked in place and never turned into text, kept, logged or displayed.
- Clipboard content flagged as concealed or transient by password managers is not read at all.
- Links are never written to disk. Up to five cleaned links are kept in memory for the menu, and you
  can turn that off. They are gone when you quit.
- Only two counters (today and total) and your settings are stored in `UserDefaults`.

## Design

The interface follows the Dominium design system: pure black and white (red only for destructive
actions), Fibonacci spacing (3, 5, 8, 13, 21, 34), radii of 5, 13 and 21, Inter for text and
UnifrakturCook for the brand title. It follows the system light or dark appearance. Both fonts are
bundled under the SIL Open Font License (see [`Resources/Fonts`](Resources/Fonts/LICENSE.md)).

## Build from source

You need the Xcode Command Line Tools (`xcode-select --install`). Full Xcode is not required.

```sh
git clone https://github.com/nthnbch/zenlink.git
cd zenlink
scripts/build-app.sh      # produces dist/ZenLink.app and dist/ZenLink-<version>.zip
swift test                # runs the URL cleaning tests
```

You can also open `Package.swift` in Xcode.

### Layout

```
Sources/ZenLinkCore/   URL cleaning engine and tracker rules (no UI, unit tested)
Sources/ZenLink/       Menu bar app: SwiftUI views, clipboard monitor, settings
Tests/                 Tests for the cleaning engine
Resources/             Info.plist, app icon, fonts and translations (*.lproj)
scripts/               build-app.sh (app bundle and zip), make-icon.sh (icon, from the Dominium design system)
```

## Contributing

Bug reports, new tracker rules and fixes are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).
Security issues: see [SECURITY.md](SECURITY.md).

## License

[MIT](LICENSE)
