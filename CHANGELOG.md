# Changelog

All notable changes are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses
[Semantic Versioning](https://semver.org/).

## [1.2.0] - 2026-11-03

A rewrite of the core with a focus on not breaking links.

### Fixed
- Links were being broken by overly aggressive rules. Generic parameters such as `list`, `index`,
  `s`, `u`, `to`, `url`, `source`, `next`, `ref`, `target`, `content` and `term` are no longer
  removed everywhere; YouTube playlists, searches and pagination now work after cleaning.
- URLs are no longer reordered or stripped of their trailing slash, and untouched parameters keep
  their exact original encoding.
- Domain exclusions matched by substring (`example.com` also excluded `notexample.com`).
  They now match the domain and its subdomains only.
- Settings opened a new window on every click. There is now a single settings window.
- "Launch at login" and notifications were placeholders that did nothing. Both work now.
- The "today" counter lived in memory only and reset at every launch. It is now persisted.
- The version shown in the About tab was hardcoded.

### Added
- Site-specific rules (Amazon, YouTube, X, Spotify, Google, LinkedIn, Reddit, TikTok, eBay and others).
- Offline unwrapping of Google, Facebook, YouTube, LinkedIn, Reddit, Steam and Discord redirect links.
- Clipboard content marked as concealed or transient (password managers) is ignored.
- Click a recent item in the menu to copy its cleaned link again.
- Unit tests for the cleaning engine and a GitHub Actions workflow for CI and releases.
- Universal binary (Apple Silicon and Intel) with an app icon.

### Changed
- Project is now a Swift Package; the Xcode project file was removed. Build with `scripts/build-app.sh`.
- Polling uses the pasteboard change counter instead of comparing strings every tick.
- Redesigned menu bar popover and settings window. Interface is English only for now.
- Notifications are off by default.

### Removed
- The monitoring-interval setting (fixed at 0.4 s), the Spanish and French strings, and the old helper scripts.

## [1.1.0] - 2026-02-07

### Added
- Extended list of tracking parameters, localization (English, French, Spanish), documentation and GitHub templates.

### Fixed
- Layout recursion in the activity section.

## [1.0.0] - 2026-01-15

Initial release: menu bar app that cleans tracking parameters from copied URLs, with statistics,
domain exclusions and launch-at-login option.
