# ZenLink

> Automatic URL cleaning for macOS. Remove tracking parameters and protect your privacy.

[![macOS](https://img.shields.io/badge/macOS-13.0+-blue?style=flat-square&logo=apple)](https://www.apple.com/macos/)
[![Swift](https://img.shields.io/badge/Swift-5.9+-orange?style=flat-square&logo=swift)](https://swift.org)
[![License](https://img.shields.io/badge/License-MIT-green?style=flat-square)](LICENSE)

## Overview

ZenLink is a native macOS menu bar application that automatically removes tracking parameters from URLs in your clipboard. All processing happens locally on your device with zero network requests.

## Key Features

- **Automatic Cleaning** - Continuously monitors and cleans URLs in the background
- **Smart Detection** - Recognizes and removes 50+ types of tracking parameters
- **Privacy Focused** - 100% local processing, no data collection or network requests
- **Lightweight** - Minimal CPU and memory footprint
- **Domain Exclusions** - Whitelist specific domains to skip cleaning
- **Statistics** - Track daily and total cleaned URL count

## Installation

### Download

1. Download the latest version from [Releases](../../releases)
2. Drag `ZenLink.app` to your Applications folder
3. Launch the application
4. Grant clipboard access if prompted

**Note:** On first launch, right-click and select "Open" as the app is not signed with an Apple Developer ID certificate.

### Build from Source

```bash
git clone https://github.com/yourusername/zenlink.git
cd zenlink
open ZenLink.xcodeproj
```

**Requirements:**
- macOS 13.0 (Ventura) or later
- Xcode 15.0+ (for building from source)

## Usage

1. Launch ZenLink - it appears as an icon in your menu bar
2. Copy any URL - it's automatically cleaned
3. Click the menu bar icon to view statistics, settings, and recent activity

### Example

**Before:**
```
https://example.com/article?utm_source=google&gclid=abc123&normal_param=value
```

**After:**
```
https://example.com/article?normal_param=value
```

## Tracking Parameters Removed

ZenLink removes 50+ types of tracking parameters while preserving legitimate URL parameters:

### Categories

- **UTM & Analytics** - `utm_source`, `utm_medium`, `utm_campaign`, `_ga`, `_gl`
- **Google Ads** - `gclid`, `gclsrc`, `gbraid`, `wbraid`, `gad_source`
- **Facebook** - `fbclid`, `fb_action_ids`, `fb_ref`, `fb_source`
- **Microsoft** - `msclkid`
- **Email Marketing** - `mc_cid`, `mc_eid`, `mkt_tok`, `_hsenc`
- **Amazon** - `tag`, `linkCode`, `ref_`, `pf_rd_*`
- **YouTube** - `feature`, `list`, `index`
- **Tracking IDs** - `scid`, `icid`, `ncid`, `tracking_id`
- **Redirects** - `redirect`, `redirect_url`, `rurl`, `target`, `dest`
- **Referrers** - `ref`, `referrer`, `ref_src`, `ref_url`
- **Social Media** - `igshid`, `epik`, `ssid`

## Configuration

Access settings through the menu bar icon:

### General Settings
- Toggle automatic cleaning on/off
- Launch at login
- Show notifications when a link is cleaned
- View and reset statistics

### Exclusions
- Add domains that should skip cleaning
- Manage exclusion list

### Advanced
- Adjust clipboard monitoring interval
- Toggle tracking parameter removal
- Enable URL normalization

## Privacy & Security

ZenLink is designed with privacy as the top priority:

- Zero network requests - all processing is local
- No data collection or analytics
- No URL logging or history storage
- Open source for transparency
- Minimal permissions (clipboard access only)

## Architecture

```
ZenLink/
├── ZenLinkApp.swift              # App entry point
├── MenuBarView.swift             # Menu bar interface
├── SettingsView.swift            # Settings window
└── Services/
    ├── AppSettings.swift         # Settings management
    ├── ClipboardManager.swift    # Clipboard monitoring
    └── URLCleaner.swift          # URL cleaning logic
```

**Technologies:**
- Language: Swift 5.9+
- UI Framework: SwiftUI
- Platform: macOS 13.0+
- Dependencies: None (100% native Apple frameworks)

## Performance

- CPU Usage: < 0.1% average during monitoring
- Memory: ~15-20 MB resident footprint
- Cleaning Speed: < 10ms per URL
- Battery Impact: Negligible

## Development

```bash
# Clone repository
git clone https://github.com/yourusername/zenlink.git
cd zenlink

# Open in Xcode
open ZenLink.xcodeproj

# Build release version
./build_release.sh
```

## Contributing

Contributions are welcome! To contribute:

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Open a Pull Request

**Contribution ideas:**
- Report bugs or issues
- Suggest new features
- Add language translations
- Improve documentation
- Optimize performance

## Known Limitations

- Launch at Login requires manual setup in System Settings
- URL shortener resolution not supported (by design for privacy)
- Initial clipboard check has 2-second delay for app initialization

## Roadmap

- Integrated Launch at Login setup
- Custom tracking parameter rules
- Keyboard shortcuts
- Export/Import settings
- Browser extensions

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

- **Bug Reports:** [GitHub Issues](../../issues)
- **Feature Requests:** [GitHub Discussions](../../discussions)
- **Changelog:** [CHANGELOG.md](CHANGELOG.md)

---

Made for privacy-conscious macOS users. If you find ZenLink useful, please star the repository.
