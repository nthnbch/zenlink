# Changelog

All notable changes to ZenLink will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.1.0] - 2026-02-07

### Added
- ✅ **Major Extension**: Support for **50+ tracking parameters** (vs 35+ previously)
- ✅ **Complete UTM**: Added `utm_id`, `utm_reader`, `utm_social`, `utm_creative`
- ✅ **Redirections**: Full support for redirect parameters (`redirect*`, `rurl`, `target`, `dest*`, `next`, `to`, `continue`, `go`, `u`)
- ✅ **Extended Referrers**: Improved referrer cleaning (`ref*`, `referrer`, `src`, `s`)
- ✅ **Tracking IDs**: Extended support (`scid`, `icid`, `ncid`, `track`, `tracking_id`, `trk*`)
- ✅ **Multi-language**: English, French, Spanish support with dynamic switching
- 📝 **Professional Documentation**: Comprehensive README, CONTRIBUTING, SECURITY guides
- 🔧 **GitHub Templates**: Issue templates and PR template for better collaboration

### Improved
- 🔧 **Documentation**: Updated README with complete list of 50+ parameters
- 🔧 **Organization**: Restructured parameter code by categories
- 🔧 **Performance**: Optimized parameter detection and removal
- 🎨 **Code Quality**: Removed backup files, added professional .gitignore
- 🌍 **Internationalization**: Complete localization system with instant language switching

### Fixed
- 🐛 **Layout Issues**: Fixed activity section layout recursion
- 🐛 **Localization**: Improved localization loading and fallback mechanisms
- ⚡ **Performance**: Optimized clipboard monitoring for better efficiency

## [1.0.0] - 2026-01-15

### Added
- 🎉 Initial release of ZenLink
- ✅ Automatic URL cleaning from clipboard
- ✅ Support for **50+ tracking parameters** (UTM, Google Ads, Facebook, Microsoft, Amazon, redirects, referrers...)
- ✅ Native MenuBarExtra interface for macOS 13+
- ✅ Continuous clipboard monitoring (configurable, 500ms default)
- ✅ Real-time statistics (daily and total)
- ✅ Advanced configuration and domain exclusions
- ✅ Recent activity with cleaned URL details
- ✅ Optional notifications on cleaning
- ✅ Optimized performance (< 0.1% CPU, ~15-20 MB RAM)
- ✅ 100% local processing, no data sent
- ✅ Modern and responsive SwiftUI interface
- ✅ Support for Intel and Apple Silicon architectures
- ✅ Menu-only mode (LSUIElement = YES)

### Supported Tracking Parameters
- **Google Ads/Analytics**: `utm_*`, `gclid`, `gad_source`, `gbraid`, `wbraid`, `dclid`
- **Facebook**: `fbclid`, `fb_action_*`, `fb_ref`, `fb_source`
- **Amazon**: `tag`, `linkCode`, `ref`, `pf_rd_*`
- **YouTube**: `feature`, `list`, `index`
- **Twitter**: `src`, `ref_src`, `ref_url`
- **Email Marketing**: `mc_cid`, `mc_eid`, `mkt_tok`
- **Various Analytics**: `_ga`, `_gl`, `_hsenc`, `_hsmi`
- **Others**: `yclid`, `msclkid`, `epik`, `igshid`, `ssid`, and more...

### Technical
- Swift 5.9+ with SwiftUI
- Minimum macOS 13.0 (Ventura)
- URLComponents for precise URL parsing
- NSPasteboard for system-level monitoring
- UserDefaults for preference persistence
- Configurable Timer for periodic monitoring
- MVVM architecture with ObservableObject

---

## [Unreleased]

### Planned Features
- [ ] Automatic redirect resolution
- [ ] Support for additional tracking parameters
- [ ] Customizable keyboard shortcuts
- [ ] Advanced rule management interface
- [ ] Settings export/import
- [ ] Custom theme support
- [ ] Unit and integration tests
- [ ] Browser extensions (Safari, Chrome, Firefox)
- [ ] iCloud settings sync

