import Foundation

/// Tracking parameter definitions.
///
/// The rules are deliberately conservative: a parameter is only removed when it
/// carries no meaning for the destination page. Generic names such as `ref`,
/// `source`, `s`, `u`, `list` or `index` are never removed globally because they
/// change what the page shows (search queries, playlists, pagination...).
enum TrackingRules {

    /// Parameters removed on every site (compared in lowercase).
    static let global: Set<String> = [
        // Google Analytics / Ads
        "gclid", "gclsrc", "dclid", "gbraid", "wbraid", "gad_source", "gad_campaignid",
        "_ga", "_gl",
        // Meta
        "fbclid", "fb_action_ids", "fb_action_types", "fb_ref", "fb_source", "mibextid",
        // Microsoft
        "msclkid",
        // Other ad networks
        "twclid", "ttclid", "li_fat_id", "yclid", "epik", "rdt_cid", "obclid", "irclickid",
        "wickedid", "zanpid", "ranmid", "raneaid", "ransiteid", "cjevent",
        // Email marketing
        "mc_cid", "mc_eid", "mkt_tok", "_hsenc", "_hsmi", "__hssc", "__hstc", "__hsfp",
        "hsctatracking", "vero_conv", "vero_id", "oly_anon_id", "oly_enc_id",
        "ml_subscriber", "ml_subscriber_hash", "_kx", "elqtrackid", "elqtrack",
        "elqcampaignid",
        // Social share tokens
        "igshid", "igsh", "ref_src", "ref_url",
        // Generic campaign identifiers
        "s_cid", "sc_cid", "icid", "ncid", "ocid", "cmpid", "trkcampaign", "trkemail",
        "at_medium", "at_campaign", "at_source", "at_creation", "at_campaign_type",
        "mkt_campaign", "wt_mc", "dm_i",
    ]

    /// Any parameter starting with one of these prefixes is removed.
    static let globalPrefixes: [String] = [
        "utm_",      // Google Analytics
        "pk_",       // Matomo (legacy)
        "mtm_",      // Matomo
        "matomo_",
        "hsa_",      // HubSpot Ads
        "stm_",      // Mailchimp / Shopify
        "piwik_",
        "_bta_",     // Bronto
        "pd_rd_",    // Amazon
        "pf_rd_",    // Amazon
    ]

    /// Parameters removed only on specific sites. The key is a domain label:
    /// "amazon" matches amazon.com, amazon.fr, smile.amazon.de...
    static let perSite: [String: Set<String>] = [
        "amazon": ["tag", "linkcode", "linkid", "ascsubtag", "creative", "creativeasin",
                   "camp", "qid", "sr", "sprefix", "crid", "dib", "dib_tag", "content-id",
                   "ref", "ref_"],
        "youtube": ["si", "feature", "pp"],
        "youtu": ["si", "feature"],
        "twitter": ["s", "t", "cxt"],
        "x": ["s", "t", "cxt"],
        "spotify": ["si", "nd", "dlsi", "context"],
        "instagram": ["igsh", "igshid"],
        "threads": ["igsh", "igshid", "xmt", "slof"],
        "tiktok": ["_t", "_r", "is_from_webapp", "sender_device", "sender_web_id",
                   "share_app_id", "share_link_id", "share_item_id", "refer",
                   "u_code", "social_sharing", "_d", "checksum"],
        "facebook": ["__cft__[0]", "__tn__", "refsrc", "ref", "sfnsn", "fref"],
        "linkedin": ["trk", "trackingid", "lipi", "midtoken", "midsig", "eid", "otptoken",
                     "refid", "trkinfo", "originalsubdomain"],
        "reddit": ["share_id", "ref", "ref_source", "correlation_id", "ref_campaign",
                   "$deep_link", "rdt"],
        "google": ["ved", "ei", "sxsrf", "gs_lcp", "gs_lp", "sclient", "uact", "sca_esv",
                   "iflsig", "gs_ssp", "oq", "bih", "biw", "dpr", "sourceid"],
        "bing": ["form", "cvid", "pq", "ghsh", "ghacc"],
        "medium": ["source", "sk"],
        "substack": ["r", "triedredirect"],
        "github": ["notification_referrer_id", "notifications_query"],
        "ebay": ["_trkparms", "_trksid", "mkevt", "mkcid", "mkrid", "campid", "customid",
                 "toolid", "amdata"],
        "aliexpress": ["spm", "scm", "scm_id", "pvid", "algo_pvid", "algo_exp_id",
                       "aff_fcid", "aff_fsk", "aff_platform", "aff_trace_key", "sk",
                       "terminal_id", "businesstype", "gatewayadapt"],
        "bilibili": ["spm_id_from", "from_spmid", "vd_source", "share_source",
                     "share_medium", "share_plat", "share_session_id", "share_tag",
                     "unique_k", "bbid"],
        "pinterest": ["invite_code", "sender", "sfo"],
        "wikipedia": ["wprov"],
    ]

    /// Redirect wrappers whose real destination lives in a query parameter.
    static let redirectWrappers: [(label: String, path: String, params: [String])] = [
        ("google", "/url", ["q", "url"]),
        ("facebook", "/l.php", ["u"]),
        ("youtube", "/redirect", ["q"]),
        ("linkedin", "/safety/go", ["url"]),
        ("reddit", "/out", ["url"]),
        ("steampowered", "/linkfilter/", ["url", "u"]),
        ("steamcommunity", "/linkfilter/", ["url", "u"]),
        ("discord", "/external", ["url"]),
    ]

    /// Path segments such as `/ref=sr_1_3` that Amazon appends.
    static let pathSegmentPrefixes: [String: [String]] = [
        "amazon": ["ref="],
    ]
}
