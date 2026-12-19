import Testing
@testable import ZenLinkCore

private func clean(_ url: String, _ options: URLCleaner.Options = .init()) -> String? {
    URLCleaner(options: options).clean(url)?.cleaned
}

@Suite("Tracking parameters")
struct TrackingTests {
    @Test func removesUTMAndClickIDs() {
        #expect(clean("https://example.com/a?utm_source=x&gclid=1&id=42&fbclid=z")
                == "https://example.com/a?id=42")
    }

    @Test func removesQueryEntirelyWhenOnlyTracking() {
        #expect(clean("https://example.com/a?utm_medium=mail") == "https://example.com/a")
    }

    @Test func preservesLegitimateGenericParameters() {
        // These used to be stripped and broke links.
        let urls = [
            "https://www.youtube.com/watch?v=abc&list=PL123&index=4&t=30",
            "https://example.com/search?s=hello&u=bob&to=me&next=2&source=rss",
            "https://example.com/?url=foo&ref=main&target=blank",
        ]
        for url in urls { #expect(clean(url) == url) }
    }

    @Test func keepsUntouchedParametersByteForByte() {
        let url = "https://example.com/p?q=a+b%20c&x=%E2%9C%93&y"
        #expect(clean(url) == url)
    }

    @Test func doesNotReorderOrStripTrailingSlash() {
        let url = "https://example.com/dir/?z=1&a=2"
        #expect(clean(url) == url)
    }

    @Test func parameterNamesAreCaseInsensitive() {
        #expect(clean("https://example.com/?UTM_Source=a&FBCLID=b&k=v") == "https://example.com/?k=v")
    }

    @Test func reportsRemovedParameters() {
        let r = URLCleaner().clean("https://example.com/?utm_source=a&gclid=b&keep=1")
        #expect(r?.removedParameters == ["utm_source", "gclid"])
        #expect(r?.wasChanged == true)
    }

    @Test func removesTrackingFragment() {
        #expect(clean("https://example.com/a#utm_source=x&gclid=1") == "https://example.com/a")
        #expect(clean("https://example.com/a#section-2") == "https://example.com/a#section-2")
    }
}

@Suite("Site-specific rules")
struct SiteTests {
    @Test func youtube() {
        #expect(clean("https://youtu.be/abc123?si=TRACK&t=42") == "https://youtu.be/abc123?t=42")
        #expect(clean("https://www.youtube.com/watch?v=abc&si=TRACK&feature=shared")
                == "https://www.youtube.com/watch?v=abc")
    }

    @Test func amazon() {
        #expect(clean("https://www.amazon.fr/dp/B000/ref=sr_1_3?tag=aff-21&qid=1&th=1&psc=1&pf_rd_p=x")
                == "https://www.amazon.fr/dp/B000?th=1&psc=1")
    }

    @Test func siteRulesDoNotLeakToOtherSites() {
        #expect(clean("https://example.com/?si=1&tag=news&feature=x") == "https://example.com/?si=1&tag=news&feature=x")
    }

    @Test func twitter() {
        #expect(clean("https://x.com/user/status/1?s=20&t=abc") == "https://x.com/user/status/1")
    }

    @Test func googleSearchKeepsQuery() {
        #expect(clean("https://www.google.com/search?q=swift&ved=2ah&ei=abc&sxsrf=1")
                == "https://www.google.com/search?q=swift")
    }
}

@Suite("Redirects and normalization")
struct RedirectTests {
    @Test func unwrapsGoogleRedirect() {
        #expect(clean("https://www.google.com/url?q=https%3A%2F%2Fexample.com%2Fpage%3Futm_source%3Dx&sa=t")
                == "https://example.com/page")
    }

    @Test func unwrapsFacebookRedirect() {
        #expect(clean("https://l.facebook.com/l.php?u=https%3A%2F%2Fexample.com%2F&h=AT0")
                == "https://example.com/")
    }

    @Test func redirectUnwrappingCanBeDisabled() {
        let url = "https://www.google.com/url?q=https%3A%2F%2Fexample.com%2F"
        #expect(clean(url, .init(unwrapRedirects: false)) == url)
    }

    @Test func ignoresRedirectWithNonWebTarget() {
        let url = "https://www.google.com/url?q=javascript%3Aalert(1)"
        #expect(clean(url) == url)
    }

    @Test func normalizesHostAndPort() {
        #expect(clean("HTTPS://Example.COM:443/Path") == "https://example.com/Path")
        #expect(clean("http://example.com:8080/") == "http://example.com:8080/")
    }

    @Test func normalizationCanBeDisabled() {
        #expect(clean("https://Example.com:443/", .init(normalize: false)) == "https://Example.com:443/")
    }
}

@Suite("Input handling")
struct InputTests {
    @Test func rejectsNonURLs() {
        for text in ["hello world", "", "ftp://example.com", "mailto:a@b.c",
                     "https://example.com and more", "line1\nhttps://example.com", "https://"] {
            #expect(URLCleaner().clean(text) == nil, "should reject: \(text)")
        }
    }

    @Test func trimsSurroundingWhitespace() {
        #expect(clean("  https://example.com/?utm_source=a\n") == "https://example.com/")
    }

    @Test func excludedDomainsMatchSubdomainsOnly() {
        let opts = URLCleaner.Options(excludedDomains: ["example.com"])
        #expect(clean("https://example.com/?utm_source=a", opts) == nil)
        #expect(clean("https://shop.example.com/?utm_source=a", opts) == nil)
        // Previously matched by substring.
        #expect(clean("https://notexample.com/?utm_source=a", opts) == "https://notexample.com/")
        #expect(clean("https://example.com.evil.org/?utm_source=a", opts) == "https://example.com.evil.org/")
    }

    @Test func domainNormalization() {
        #expect(URLCleaner.normalizedDomain(from: " https://www.Example.com/path?x=1 ") == "example.com")
        #expect(URLCleaner.normalizedDomain(from: "sub.example.org") == "sub.example.org")
        #expect(URLCleaner.normalizedDomain(from: "localhost") == nil)
        #expect(URLCleaner.normalizedDomain(from: "not a domain") == nil)
        #expect(URLCleaner.normalizedDomain(from: "") == nil)
    }

    @Test func idempotent() {
        let once = clean("https://www.amazon.com/dp/B0/ref=x?tag=a&utm_source=b&th=1")!
        #expect(clean(once) == once)
    }
}

@Suite("Clipboard pre-check")
struct PreCheckTests {
    private func check(_ text: String) -> Bool { URLCleaner.looksLikeWebURL(Array(text.utf8)) }

    @Test func acceptsSingleWebLinks() {
        #expect(check("https://example.com/a?b=c"))
        #expect(check("HTTP://EXAMPLE.COM"))
        #expect(check("  https://example.com/\n"))
    }

    @Test func rejectsEverythingElse() {
        let rejected = [
            "", "   ", "hunter2", "correct horse battery staple",
            "https://", "https:// example.com", "ftp://example.com",
            "see https://example.com", "https://a.com https://b.com",
            "httpx://example.com", "https:/example.com", "mailto:a@b.c",
        ]
        for text in rejected { #expect(!check(text), "\(text)") }
    }

    @Test func rejectsOversizedPayloads() {
        let long = "https://example.com/" + String(repeating: "a", count: URLCleaner.maxURLLength)
        #expect(!check(long))
    }
}
