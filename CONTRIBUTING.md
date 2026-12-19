# Contributing

Thanks for helping out. ZenLink is small on purpose, so the bar for new features is
"does it help clean links, without breaking them?"

## Reporting a bug

Open an [issue](../../issues/new/choose) with:

- the exact link you copied (replace anything private) and what ZenLink produced
- what you expected instead
- your macOS version and ZenLink version (Settings, About tab)

Links that stop working after cleaning are the most valuable reports.

## Adding or changing tracker rules

Rules live in [`Sources/ZenLinkCore/TrackingRules.swift`](Sources/ZenLinkCore/TrackingRules.swift).

- Only remove a parameter if the destination page does not depend on it.
- Prefer a site-specific rule over a global one. Generic names (`ref`, `source`, `s`, `id`, `list`) must never be global.
- Add a test in `Tests/ZenLinkCoreTests/URLCleanerTests.swift` with a real-looking URL, including one that proves a nearby legitimate parameter survives.

## Development

Requirements: macOS 13+, Xcode Command Line Tools (or Xcode).

```sh
swift test               # unit tests
scripts/build-app.sh     # builds dist/ZenLink.app
open dist/ZenLink.app
```

Notes:

- `ZenLinkCore` has no UI or AppKit dependency and should stay that way so it remains testable.
- Do not add network access of any kind.
- Write user-facing strings in English with `String(localized:)` / `LocalizedStringKey`, and add the key to every `Resources/*.lproj/Localizable.strings` (en, fr, de, it, es).
- Use the `DDS` tokens in `Theme.swift` for colors, spacing, radii and fonts; never hard-code them.
- Never log, print or store clipboard content.

## Pull requests

1. Fork the repository and create a branch from `main`.
2. Keep the change focused; one topic per pull request.
3. Make sure `swift test` passes and update `CHANGELOG.md` under "Unreleased".
4. Describe what changed and why.

## Releasing (maintainers)

1. Update `VERSION` and `CHANGELOG.md`, commit.
2. Tag and push: `git tag v1.2.3 && git push origin v1.2.3`.
3. The release workflow builds, tests and attaches the zip and checksum to a GitHub release.
