import Foundation

/// The outcome of cleaning one URL.
public struct CleaningResult: Equatable, Sendable {
    public let original: String
    public let cleaned: String
    /// Names of the query parameters that were stripped.
    public let removedParameters: [String]

    public var wasChanged: Bool { original != cleaned }
}

/// Removes tracking noise from URLs without touching anything that affects the
/// content of the destination page. Works entirely offline.
public struct URLCleaner: Sendable {

    public struct Options: Sendable, Equatable {
        /// Strip known tracking query parameters.
        public var removeTrackingParameters: Bool
        /// Replace redirect wrappers (google.com/url?q=..., l.facebook.com/l.php?u=...)
        /// with the destination they point to.
        public var unwrapRedirects: Bool
        /// Lowercase scheme and host, drop default ports and empty queries.
        public var normalize: Bool
        /// Domains left untouched (the domain itself and all its subdomains).
        public var excludedDomains: Set<String>

        public init(removeTrackingParameters: Bool = true,
                    unwrapRedirects: Bool = true,
                    normalize: Bool = true,
                    excludedDomains: Set<String> = []) {
            self.removeTrackingParameters = removeTrackingParameters
            self.unwrapRedirects = unwrapRedirects
            self.normalize = normalize
            self.excludedDomains = excludedDomains
        }
    }

    public var options: Options

    public init(options: Options = Options()) {
        self.options = options
    }

    // MARK: - Public API

    /// Returns the single http(s) URL contained in `text`, or nil if the text is
    /// anything else (a sentence, several lines, a non-web scheme...).
    public static func parseURL(from text: String) -> URL? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              trimmed.rangeOfCharacter(from: .whitespacesAndNewlines) == nil,
              let url = URL(string: trimmed),
              let scheme = url.scheme?.lowercased(),
              scheme == "http" || scheme == "https",
              let host = url.host, !host.isEmpty
        else { return nil }
        return url
    }

    /// Longest clipboard payload ZenLink will consider as a link, in bytes.
    public static let maxURLLength = 8192

    /// Cheap check on raw UTF-8 bytes, done before any `String` is created:
    /// true only for a single `http://` or `https://` token, optionally
    /// surrounded by whitespace. Lets the caller drop anything else (passwords,
    /// messages, code) without ever turning it into text.
    public static func looksLikeWebURL<Bytes: Collection>(_ bytes: Bytes) -> Bool where Bytes.Element == UInt8 {
        guard bytes.count <= maxURLLength else { return false }
        func isSpace(_ b: UInt8) -> Bool { b == 0x20 || (0x09...0x0D).contains(b) }

        var start = bytes.startIndex
        while start != bytes.endIndex, isSpace(bytes[start]) { start = bytes.index(after: start) }

        // Case-insensitive "http", optional "s", then "://".
        var index = start
        for expected in Array("http".utf8) {
            guard index != bytes.endIndex, bytes[index] | 0x20 == expected else { return false }
            index = bytes.index(after: index)
        }
        if index != bytes.endIndex, bytes[index] | 0x20 == UInt8(ascii: "s") { index = bytes.index(after: index) }
        for expected in Array("://".utf8) {
            guard index != bytes.endIndex, bytes[index] == expected else { return false }
            index = bytes.index(after: index)
        }
        guard index != bytes.endIndex, !isSpace(bytes[index]) else { return false }

        // No whitespace inside the token; trailing whitespace is fine.
        var sawSpace = false
        while index != bytes.endIndex {
            let space = isSpace(bytes[index])
            if sawSpace && !space { return false }
            sawSpace = sawSpace || space
            index = bytes.index(after: index)
        }
        return true
    }

    /// Cleans the URL contained in `text`. Returns nil when `text` is not a
    /// single web URL or its domain is excluded.
    public func clean(_ text: String) -> CleaningResult? {
        guard let url = Self.parseURL(from: text) else { return nil }
        let original = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !isExcluded(host: url.host) else { return nil }

        var removed: [String] = []
        var current = url

        if options.unwrapRedirects, let target = unwrapRedirect(current) {
            if isExcluded(host: target.host) { return nil }
            current = target
        }
        if options.removeTrackingParameters {
            current = stripTracking(from: current, removed: &removed)
        }
        if options.normalize {
            current = normalize(current)
        }
        return CleaningResult(original: original,
                              cleaned: current.absoluteString,
                              removedParameters: removed)
    }

    public func isExcluded(host: String?) -> Bool {
        guard let host = host?.lowercased() else { return false }
        return options.excludedDomains.contains { host == $0 || host.hasSuffix("." + $0) }
    }

    /// Turns user input ("https://www.Example.com/path") into a bare domain
    /// ("example.com"), or nil if it does not look like a domain.
    public static func normalizedDomain(from input: String) -> String? {
        var value = input.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if let range = value.range(of: "://") { value = String(value[range.upperBound...]) }
        if let end = value.firstIndex(where: { "/?#:".contains($0) }) { value = String(value[..<end]) }
        if value.hasPrefix("www.") { value.removeFirst(4) }
        guard value.contains("."), !value.hasPrefix("."), !value.hasSuffix("."),
              value.allSatisfy({ $0.isLetter || $0.isNumber || $0 == "." || $0 == "-" })
        else { return nil }
        return value
    }

    // MARK: - Tracking parameters

    private func stripTracking(from url: URL, removed: inout [String]) -> URL {
        guard var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else { return url }
        let labels = Self.labels(of: components.host)

        // Work on the percent-encoded query so untouched parameters stay byte-for-byte identical.
        if let query = components.percentEncodedQuery {
            var removedHere: [String] = []
            let kept = query.split(separator: "&", omittingEmptySubsequences: true).filter { pair in
                let rawName = String(pair.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)[0])
                let name = (rawName.removingPercentEncoding ?? rawName).lowercased()
                if Self.isTracking(name, hostLabels: labels) {
                    removedHere.append(name)
                    return false
                }
                return true
            }
            if !removedHere.isEmpty {
                removed.append(contentsOf: removedHere)
                components.percentEncodedQuery = kept.isEmpty ? nil : kept.joined(separator: "&")
            }
        }

        // Fragments made only of tracking keys, e.g. "#utm_source=x&gclid=y".
        if let fragment = components.fragment, fragment.contains("="),
           fragment.split(separator: "&").allSatisfy({
               Self.isTracking(String($0.split(separator: "=", maxSplits: 1)[0]).lowercased(), hostLabels: labels)
           }) {
            components.fragment = nil
        }

        // Amazon-style "/ref=sr_1_3" path suffixes.
        for label in labels {
            guard let prefixes = TrackingRules.pathSegmentPrefixes[label] else { continue }
            let segments = components.percentEncodedPath.split(separator: "/", omittingEmptySubsequences: false)
            let kept = segments.filter { segment in !prefixes.contains { segment.hasPrefix($0) } }
            if kept.count != segments.count {
                components.percentEncodedPath = kept.joined(separator: "/")
            }
        }

        return components.url ?? url
    }

    static func isTracking(_ name: String, hostLabels: [String]) -> Bool {
        if TrackingRules.global.contains(name) { return true }
        if TrackingRules.globalPrefixes.contains(where: { name.hasPrefix($0) }) { return true }
        return hostLabels.contains { TrackingRules.perSite[$0]?.contains(name) == true }
    }

    static func labels(of host: String?) -> [String] {
        host?.lowercased().split(separator: ".").map(String.init) ?? []
    }

    // MARK: - Redirect wrappers

    private func unwrapRedirect(_ url: URL, depth: Int = 0) -> URL? {
        guard depth < 3,
              let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        else { return nil }
        let labels = Self.labels(of: components.host)
        for rule in TrackingRules.redirectWrappers where labels.contains(rule.label) {
            guard components.path.hasPrefix(rule.path) else { continue }
            for param in rule.params {
                guard let value = components.queryItems?.first(where: { $0.name == param })?.value,
                      let target = Self.parseURL(from: value)
                else { continue }
                return unwrapRedirect(target, depth: depth + 1) ?? target
            }
        }
        return nil
    }

    // MARK: - Normalization

    private func normalize(_ url: URL) -> URL {
        guard var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else { return url }
        components.scheme = components.scheme?.lowercased()
        components.host = components.host?.lowercased()
        if let port = components.port {
            if (components.scheme == "http" && port == 80) || (components.scheme == "https" && port == 443) {
                components.port = nil
            }
        }
        if components.percentEncodedQuery?.isEmpty == true { components.percentEncodedQuery = nil }
        if components.fragment?.isEmpty == true { components.fragment = nil }
        return components.url ?? url
    }
}
