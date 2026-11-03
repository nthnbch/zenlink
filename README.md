# ZenLink

A small macOS menu bar app that removes tracking parameters from the links you copy.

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
- Leaves everything else alone: text, passwords from a password manager, links with no trackers.
- Keeps parameters that change the page. A YouTube playlist keeps `list`, a search keeps `q`.
- Optionally unwraps redirect links such as `google.com/url?q=...` or `l.facebook.com/l.php?u=...`
  by reading the destination out of the URL, without visiting it.
- Lets you exclude domains, launch at login, and get a notification when a link is cleaned.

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

- No network requests. The app does not link against any networking code.
- No analytics and no telemetry.
- Links are never written to disk. The five most recent ones are kept in memory for the menu and are gone when you quit.
- Clipboard content flagged as concealed or transient by password managers is never read.
- Only two counters (today and total) and your settings are stored in `UserDefaults`.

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
Resources/             Info.plist and app icon
scripts/               build-app.sh (app bundle and zip), make-icon.swift (icon)
```

## Contributing

Bug reports, new tracker rules and fixes are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).
Security issues: see [SECURITY.md](SECURITY.md).

## License

[MIT](LICENSE)
