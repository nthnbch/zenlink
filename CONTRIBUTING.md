# Contributing to ZenLink

First off, thank you for considering contributing to ZenLink! It's people like you that make ZenLink such a great tool.

## Code of Conduct

By participating in this project, you are expected to uphold our Code of Conduct:
- Be respectful and inclusive
- Welcome newcomers and encourage contributors
- Focus on what is best for the community
- Show empathy towards other community members

## How Can I Contribute?

### Reporting Bugs

Before creating bug reports, please check the existing issues list as you might find out that you don't need to create one. When you are creating a bug report, please include as many details as possible:

* **Use a clear and descriptive title** for the issue
* **Describe the exact steps which reproduce the problem**
* **Provide specific examples** to demonstrate the steps
* **Describe the behavior you observed after following the steps**
* **Explain which behavior you expected to see instead and why**
* **Include screenshots or animated GIFs** if relevant
* **Include your macOS version and ZenLink version**

### Suggesting Enhancements

Enhancement suggestions are tracked as GitHub issues. When creating an enhancement suggestion, please include:

* **Use a clear and descriptive title**
* **Provide a step-by-step description of the suggested enhancement**
* **Provide specific examples to demonstrate the steps**
* **Describe the current behavior and explain which behavior you expected to see instead**
* **Explain why this enhancement would be useful**

### Pull Requests

* Fill in the required template
* Do not include issue numbers in the PR title
* Follow the Swift style guide
* Include thoughtfully-worded, well-structured tests
* Document new code
* End all files with a newline

## Development Process

### Setting Up Your Development Environment

```bash
# Fork and clone the repository
git clone https://github.com/yourusername/zenlink.git
cd zenlink

# Open in Xcode
open ZenLink.xcodeproj
```

### Coding Guidelines

#### Swift Style Guide

We follow the [Swift API Design Guidelines](https://swift.org/documentation/api-design-guidelines/).

**Key points:**
- Use 4 spaces for indentation (no tabs)
- Limit lines to 120 characters
- Use meaningful variable and function names
- Comment complex logic
- Keep functions small and focused

**Example:**
```swift
// Good
func cleanURL(_ urlString: String) -> String {
    guard let url = URL(string: urlString) else {
        return urlString
    }
    // Clean the URL...
}

// Bad
func clean(s: String) -> String {
    // unclear function name and parameter
}
```

#### SwiftUI Best Practices

- Extract complex views into separate structs
- Use `@State` for view-local state
- Use `@StateObject` for observable object creation
- Use `@EnvironmentObject` for shared state
- Prefer immutable data structures
- Keep Views lightweight

### Commit Messages

We use conventional commits format:

```
type(scope): subject

body

footer
```

**Types:**
- `feat`: A new feature
- `fix`: A bug fix
- `docs`: Documentation only changes
- `style`: Changes that don't affect code meaning (white-space, formatting)
- `refactor`: Code change that neither fixes a bug nor adds a feature
- `perf`: Code change that improves performance
- `test`: Adding missing tests
- `chore`: Changes to build process or auxiliary tools

**Examples:**
```
feat(clipboard): add support for custom tracking parameters

Add user-configurable tracking parameter patterns in settings.
Users can now define their own regex patterns to match and remove
custom tracking parameters.

Closes #123
```

### Testing

Before submitting a PR, please test:

1. **Manual Testing:**
   - Copy various URLs with tracking parameters
   - Test domain exclusions
   - Verify statistics are updated correctly
   - Check notification behavior
   - Test language switching
   - Monitor CPU and memory usage

2. **Edge Cases:**
   - Empty clipboard
   - Non-URL content
   - Already clean URLs
   - Malformed URLs
   - Very long URLs

3. **Compatibility:**
   - Test on macOS 13.0 (Ventura) minimum
   - Test on both Intel and Apple Silicon if possible

### Adding Localization

To add a new language:

1. Run the localization script:
```bash
./add_localizations.sh [language_code]
```

2. Translate all strings in `ZenLink/[language].lproj/Localizable.strings`

3. Update `LocalizationManager.swift` to include the new language:
```swift
var availableLanguages: [(code: String, name: String)] {
    return [
        ("en", "English"),
        ("fr", "Français"),
        ("es", "Español"),
        ("de", "Deutsch")  // Add new language
    ]
}
```

4. Test the new language thoroughly

### Adding New Tracking Parameters

To add new tracking parameters to remove:

1. Open `ZenLink/Services/URLCleaner.swift`
2. Add the parameter name to the appropriate category in `trackingParameters` array
3. Add a comment explaining what service uses this parameter
4. Update the README.md to reflect the new count
5. Test with real URLs containing the parameter

Example:
```swift
private let trackingParameters = [
    // ... existing parameters ...
    
    // TikTok
    "tt_content", "tt_medium",  // Add description
]
```

## Project Structure

Understanding the codebase:

```
ZenLink/
├── ZenLinkApp.swift          # App entry, localization setup
├── MenuBarView.swift          # Menu bar interface
├── SettingsView.swift         # Settings window
├── Services/
│   ├── AppSettings.swift      # User preferences
│   ├── ClipboardManager.swift # Clipboard monitoring
│   └── URLCleaner.swift       # Core cleaning logic
└── *.lproj/                   # Localizations
```

**Key Components:**

- **URLCleaner**: Core logic for identifying and removing tracking parameters
- **ClipboardManager**: Monitors clipboard, coordinates cleaning, tracks statistics
- **AppSettings**: Manages user preferences with UserDefaults persistence
- **LocalizationManager**: Custom localization system with language switching

## Release Process

(For maintainers)

1. Update version number in:
   - `SettingsView.swift` (InformationSettingsView)
   - `CHANGELOG.md`

2. Update `CHANGELOG.md` with all changes

3. Build release:
```bash
./build_release.sh
```

4. Create GitHub release with:
   - Version tag (e.g., `v1.2.0`)
   - Release notes from CHANGELOG
   - Attach built `.app` as `.zip`

5. Update README.md if needed

## Questions?

Feel free to ask questions by:
- Opening a [GitHub Discussion](../../discussions)
- Creating an issue tagged with `question`

## Recognition

Contributors will be recognized in:
- README.md Contributors section
- Release notes
- GitHub contributors page

Thank you for contributing to ZenLink! 🎉
