import Foundation

/// Cleans URLs by removing tracking parameters and normalizing format
class URLCleaner {
    
    // Common tracking parameters to remove
    private let trackingParameters = [
        // UTM Parameters (Google Analytics)
        "utm_source", "utm_medium", "utm_campaign", "utm_term", "utm_content",
        "utm_id", "utm_reader", "utm_social", "utm_creative",
        
        // Google Ads & Analytics
        "gclid", "gclsrc", "gbraid", "wbraid", "gad_source", "gad", "dclid",
        "_ga", "_gl", "_hsenc", "_hsmi",
        
        // Facebook
        "fbclid", "fb_action_ids", "fb_action_types", "fb_ref", "fb_source",
        
        // Microsoft/Bing
        "msclkid",
        
        // Email Marketing
        "mc_cid", "mc_eid", "mkt_tok",
        
        // Various tracking IDs
        "scid", "icid", "ncid", "yclid", "s_cid", "elqTrackId", "elqTrack",
        "igshid", "epik", "pp", "ssid",
        
        // Redirects & Navigation
        "redirect", "redirect_url", "rurl", "url", "target", "dest", "destination",
        "next", "to", "continue", "go", "u",
        
        // Referrer tracking
        "ref", "referrer", "ref_src", "ref_url", "src", "s",
        
        // Tracking & Campaign
        "track", "tracking_id", "trk", "trkCampaign", "trkEmail",
        "source", "medium", "campaign", "content", "term",
        
        // Amazon
        "tag", "linkCode", "ref_", "pf_rd_p", "pf_rd_r", "pf_rd_s", "pf_rd_t", "pf_rd_i", "pf_rd_m",
        
        // YouTube
        "feature", "list", "index",
        
        // Other platforms
        "at_medium", "at_campaign", "at_source",
        "vero_conv", "vero_id",
        "CNDID", "amp;CNDID",
        "zanpid", "ranMID", "ranEAID", "ranSiteID"
    ]
    
    // URL shortener and redirect domains
    private let redirectDomains = [
        "bit.ly", "tinyurl.com", "t.co", "short.link", "ow.ly",
        "buff.ly", "soo.gd", "s2r.co", "clicky.me", "lnkd.in",
        "youtu.be", "goo.gl", "amzn.to", "trib.al"
    ]
    
    func cleanURL(_ urlString: String) -> String {
        guard let url = URL(string: urlString) else {
            return urlString
        }
        
        var cleanedURL = url
        
        // 1. Remove tracking parameters
        if AppSettings.shared.removeTrackingParams {
            cleanedURL = removeTrackingParameters(from: cleanedURL)
        }
        
        // 2. Normalize URL format
        if AppSettings.shared.normalizeUrls {
            cleanedURL = normalizeURL(cleanedURL)
        }
        
        // 3. Handle redirects (optional, more complex)
        if AppSettings.shared.removeRedirects {
            cleanedURL = handleRedirects(cleanedURL)
        }
        
        return cleanedURL.absoluteString
    }
    
    private func removeTrackingParameters(from url: URL) -> URL {
        guard var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            return url
        }
        
        // Filter query parameters to remove tracking ones
        if let queryItems = components.queryItems {
            let filteredItems = queryItems.filter { item in
                !trackingParameters.contains(item.name.lowercased())
            }
            
            components.queryItems = filteredItems.isEmpty ? nil : filteredItems
        }
        
        // Clean fragment (hash) if it contains tracking parameters
        if let fragment = components.fragment, fragment.contains("utm_") || fragment.contains("fbclid") {
            components.fragment = nil
        }
        
        return components.url ?? url
    }
    
    private func normalizeURL(_ url: URL) -> URL {
        guard var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            return url
        }
        
        // Normalize scheme to lowercase
        components.scheme = components.scheme?.lowercased()
        
        // Normalize host to lowercase
        components.host = components.host?.lowercased()
        
        // Remove default port numbers
        if let port = components.port {
            let scheme = components.scheme?.lowercased()
            if (scheme == "http" && port == 80) || (scheme == "https" && port == 443) {
                components.port = nil
            }
        }
        
        // Normalize path encoding
        if let path = components.path.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) {
            components.path = path
        }
        
        // Remove trailing slash if unnecessary
        if components.path.hasSuffix("/") && components.path.count > 1 {
            components.path = String(components.path.dropLast())
        }
        
        // Sort query parameters for canonical URL
        if let queryItems = components.queryItems {
            components.queryItems = queryItems.sorted { $0.name < $1.name }
        }
        
        return components.url ?? url
    }
    
    private func handleRedirects(_ url: URL) -> URL {
        // For redirects, we only detect known domains
        // Full implementation would require network requests
        guard let host = url.host?.lowercased() else {
            return url
        }
        
        // Special handling for certain shorteners
        if host == "youtu.be" {
            return convertYouTuBeURL(url)
        }
        
        // For other redirect domains, keep URL as-is
        // since resolving would require network request
        return url
    }
    
    private func convertYouTuBeURL(_ url: URL) -> URL {
        // Convert youtu.be/ID to youtube.com/watch?v=ID
        let pathComponents = url.pathComponents
        guard pathComponents.count >= 2,
              let videoId = pathComponents.last else {
            return url
        }
        
        var components = URLComponents()
        components.scheme = "https"
        components.host = "www.youtube.com"
        components.path = "/watch"
        components.queryItems = [URLQueryItem(name: "v", value: videoId)]
        
        // Preserve time parameters if present
        if let query = url.query, let tParam = extractTimeParameter(from: query) {
            components.queryItems?.append(URLQueryItem(name: "t", value: tParam))
        }
        
        return components.url ?? url
    }
    
    private func extractTimeParameter(from query: String) -> String? {
        let pairs = query.components(separatedBy: "&")
        for pair in pairs {
            let keyValue = pair.components(separatedBy: "=")
            if keyValue.count == 2 && keyValue[0] == "t" {
                return keyValue[1]
            }
        }
        return nil
    }
}
