//! Golden-corpus XSS sanitization & HTML structure parity tests for `/node/:id/` SSR (ADR 0050).
mod common;
use common::{Answer, Fake, api::{Api, Who}, status, wait};
use shrincs_api::{
    aws::{KeySource, Keys, S3Object},
    http_boundary::Reply,
    http_client::Stop,
    js,
    node_ssr::{
        SSR_ASSETS_KEY, SSR_ASSETS_LOG_EVERY_MS, SSR_ASSETS_SCHEMA, SsrAssets, SsrAssetsCheck, SsrAssetsSource, TextLinkSegment, fetch_ssr_assets, fit_headings,
        get_ssr_assets, is_valid_node_id, note_ssr_assets_check, render_markdown, set_ssr_assets, set_ssr_assets_source, spawn_ssr_assets_poller,
        split_text_with_record_links, ssr_assets_status,
    },
};
use std::{collections::HashMap, sync::{Arc, Mutex}};

fn hdr<'a>(r: &'a Reply, name: &str) -> Option<&'a str> {
    r.headers.iter().find(|(k, _)| k == name).map(|(_, v)| v.as_str())
}

fn route_resolver(id: &str) -> Option<String> {
    match id {
        "ASK-000468" => Some("/questions/ASK-000468/".into()),
        "FND-024664" => Some("/findings/FND-024664/".into()),
        "TASK-902757" => Some("/questions/ASK-000468/".into()),
        "TASK-030536" => Some("/node/TASK-030536/".into()),
        "GRV-002185" => Some("/node/GRV-002185/".into()),
        "PIN-R4-bip" => Some("/node/PIN-R4-bip/".into()),
        "LEAD-auto-FND-024664-1" => Some("/leads/LEAD-auto-FND-024664-1/".into()),
        "REV-004007" => Some("/node/REV-004007/".into()),
        "QST-000001" => Some("/questions/QST-000001/".into()),
        "CON-prior-art-test-vectors-todo" => Some("/node/CON-prior-art-test-vectors-todo/".into()),
        _ => None,
    }
}

// ---- Golden XSS & Markdown sanitization tests (parity with checker/test/render.test.ts) ----------------------------

#[test]
fn markdown_blocks_all_xss_vectors_and_disallowed_elements() {
    let vectors = [
        ("<script>alert(1)</script>", vec!["<script", "</script"]),
        ("Inline <script>alert(1)</script> payload", vec!["<script", "</script"]),
        ("<img src=x onerror=alert(1)>", vec!["<img", "onerror"]),
        ("![alt](https://evil.example/pixel.png)", vec!["<img", "evil.example"]),
        ("<a href=\"javascript:alert(1)\" onclick=\"alert(2)\">x</a>", vec!["javascript:", "onclick"]),
        ("[click](javascript:alert(1))", vec!["javascript:"]),
        ("[click](JaVaScRiPt:alert(1))", vec!["javascript:", "JaVaScRiPt:"]),
        ("[click](javascript&#58;alert(1))", vec!["javascript"]),
        ("[click](data:text/html,<script>alert(1)</script>)", vec!["data:text/html", "<script"]),
        ("[click](vbscript:msgbox(1))", vec!["vbscript:"]),
        ("[click](//evil.example/phish)", vec!["//evil.example"]),
        ("<iframe src=\"https://evil.example\"></iframe>", vec!["<iframe", "evil.example"]),
        ("<style>body{display:none}</style>", vec!["<style", "display:none"]),
        ("<form action=\"https://evil.example\"><input name=\"tok\"></form>", vec!["<form", "<input", "evil.example"]),
        ("<svg onload=\"alert(1)\"><script>alert(1)</script></svg>", vec!["<svg", "onload", "<script"]),
        ("<div onmouseover=\"alert(1)\" style=\"color:red\">hi</div>", vec!["onmouseover", "style="]),
        ("Raw HTML <b>bold</b> and <script>alert(1)</script>.", vec!["<b>", "<script"]),
        ("- [x] done\n- [ ] todo", vec!["<input"]),
    ];

    for (md, forbidden) in vectors {
        let html = render_markdown(md, Some(&route_resolver));
        let lower = html.to_lowercase();
        for bad in forbidden {
            assert!(!lower.contains(&bad.to_lowercase()), "XSS vector {md:?} leaked {bad:?} in {html:?}");
        }
    }
}

#[test]
fn markdown_sets_ugc_rel_and_prefixes_clobbered_ids() {
    let md = "See [external](https://example.com/path) and [email](mailto:a@example.com).\n\nNote[^1].\n\n[^1]: Footnote about ASK-000468.";
    let html = render_markdown(md, Some(&route_resolver));
    assert!(html.contains(r#"href="https://example.com/path""#), "{html}");
    assert!(html.contains(r#"href="mailto:a@example.com""#), "{html}");
    assert!(html.contains(r#"rel="ugc nofollow noopener""#), "{html}");
    // Footnote IDs & anchors must be prefixed with `ugc-` to prevent DOM clobbering.
    assert!(html.contains(r#"id="ugc-"#), "missing ugc- ID prefix in {html}");
    assert!(html.contains(r##"href="#ugc-"##), "missing #ugc- fragment prefix in {html}");
}

#[test]
fn markdown_record_id_linkification_matches_checker_render_ts() {
    // Plain behavior without resolver.
    let plain = render_markdown("Answer to ASK-000468 and FND-024664.", None);
    assert!(!plain.contains("<a "), "{plain}");
    assert!(plain.contains("ASK-000468"), "{plain}");

    // Known IDs in prose and inline code.
    let linked = render_markdown(
        "Answer to ASK-000468 under `TASK-902757`. Related: FND-024664, GRV-002185, PIN-R4-bip, LEAD-auto-FND-024664-1, CON-prior-art-test-vectors-todo.",
        Some(&route_resolver),
    );
    for expected in [
        r#"<a href="/questions/ASK-000468/" class="id-ref mono" data-record-ref="ASK-000468">ASK-000468</a>"#,
        r#"<a href="/questions/ASK-000468/" class="id-ref mono" data-record-ref="TASK-902757"><code>TASK-902757</code></a>"#,
        r#"<a href="/findings/FND-024664/" class="id-ref mono" data-record-ref="FND-024664">FND-024664</a>"#,
        r#"<a href="/node/GRV-002185/" class="id-ref mono" data-record-ref="GRV-002185">GRV-002185</a>"#,
        r#"<a href="/node/PIN-R4-bip/" class="id-ref mono" data-record-ref="PIN-R4-bip">PIN-R4-bip</a>"#,
        r#"<a href="/leads/LEAD-auto-FND-024664-1/" class="id-ref mono" data-record-ref="LEAD-auto-FND-024664-1">LEAD-auto-FND-024664-1</a>"#,
        r#"<a href="/node/CON-prior-art-test-vectors-todo/" class="id-ref mono" data-record-ref="CON-prior-art-test-vectors-todo">CON-prior-art-test-vectors-todo</a>"#,
    ] {
        assert!(linked.contains(expected), "missing {expected} in {linked}");
    }

    // Never linkify unknown IDs, fenced code blocks, existing links, or raw URL paths.
    let md = [
        "Unknown ASK-999999 stays plain.",
        "Already linked: [see ASK-000468](https://example.com/path).",
        "Raw path: https://shrincs.review/questions/ASK-000468/",
        "```\nASK-000468 FND-024664\n```",
    ]
    .join("\n\n");
    let html = render_markdown(&md, Some(&route_resolver));
    assert!(!html.contains(r#"data-record-ref="ASK-999999""#), "{html}");
    assert!(!html.contains(r#"data-record-ref="ASK-000468""#), "{html}");
    assert!(!html.contains(r#"data-record-ref="FND-024664""#), "{html}");
    assert!(html.contains(r#"<a href="https://example.com/path" rel="ugc nofollow noopener">see ASK-000468</a>"#), "{html}");
    assert!(html.contains("<pre><code>ASK-000468 FND-024664\n</code></pre>"), "{html}");

    // Refuse unsafe non-relative hrefs from a misbehaving resolver.
    let evil_resolver = |id: &str| {
        if id == "ASK-000468" { Some("javascript:alert(1)".into()) } else { Some("//evil.example/x".into()) }
    };
    let safe = render_markdown("<script>alert(1)</script> See ASK-000468 and FND-024664.", Some(&evil_resolver));
    assert!(!safe.contains("<script"), "{safe}");
    assert!(!safe.contains("javascript:"), "{safe}");
    assert!(!safe.contains("evil.example"), "{safe}");
    assert!(!safe.contains("<a "), "{safe}");

    // Split plain text for UntrustedText inline/plain rendering (including 2- and 3-digit EXP-*).
    let segs = split_text_with_record_links(
        "Follow-up to TASK-902757 (ASK-000468) and unknown ASK-888888",
        Some(&route_resolver),
    );
    assert_eq!(
        segs,
        vec![
            TextLinkSegment { text: "Follow-up to ".into(), href: None },
            TextLinkSegment { text: "TASK-902757".into(), href: Some("/questions/ASK-000468/".into()) },
            TextLinkSegment { text: " (".into(), href: None },
            TextLinkSegment { text: "ASK-000468".into(), href: Some("/questions/ASK-000468/".into()) },
            TextLinkSegment { text: ") and unknown ASK-888888".into(), href: None },
        ]
    );
    let exp_resolver = |id: &str| Some(format!("/explainer/{id}/"));
    assert_eq!(
        split_text_with_record_links("EXP-01-intro EXP-003-intro EXP-0003-too-long", Some(&exp_resolver)),
        vec![
            TextLinkSegment { text: "EXP-01-intro".into(), href: Some("/explainer/EXP-01-intro/".into()) },
            TextLinkSegment { text: " ".into(), href: None },
            TextLinkSegment { text: "EXP-003-intro".into(), href: Some("/explainer/EXP-003-intro/".into()) },
            TextLinkSegment { text: " EXP-0003-too-long".into(), href: None },
        ]
    );

    // fit_headings shifts contributor headings to h3+, preserving strictly one h1 per page.
    let shifted = fit_headings("# Same Title\n\n# Section\n\n## Sub\n\n```\n# Not a heading\n```", 3, Some("Same Title"));
    assert!(shifted.contains("### Section") && shifted.contains("#### Sub") && shifted.contains("```\n# Not a heading\n```"), "{shifted}");
    assert!(!shifted.contains("# Same Title"), "{shifted}");
}

// ---- Fixture record SSR parity, headers, redirects, and O(1) 404 fast-path -----------------------------------------

#[test]
fn renders_fixture_records_with_html_parity_and_edge_headers() {
    let api = Api::on(&common::checkout().join("tests/fixtures/content"));
    set_ssr_assets(
        &api.env.app,
        SsrAssets {
            schema: SSR_ASSETS_SCHEMA.into(),
            stylesheets: vec!["/_astro/Base.TEST1234.css".into(), "/_astro/pages-b.TEST5678.css".into()],
            fonts: vec!["/_astro/ibm-plex-sans-latin-400-normal.TEST.woff2".into()],
        },
    );

    for id in ["TASK-000001", "REV-000001", "CON-merkle-tree", "PIN-R0-bip", "FND-000001"] {
        let path = format!("/node/{id}/");
        let reply = api.send("GET", &path, &[("x-forwarded-for", "198.51.100.10")], "");
        assert_eq!(reply.status, 200, "{path}");
        assert_eq!(hdr(&reply, "content-type"), Some("text/html; charset=utf-8"), "{path}");
        assert_eq!(
            hdr(&reply, "cache-control"),
            Some("public, s-maxage=300, max-age=60, stale-while-revalidate=86400, stale-if-error=259200"),
            "{path}"
        );
        assert_eq!(hdr(&reply, "x-shrincs-render"), Some("rust-ssr"), "{path}");
        let etag = hdr(&reply, "etag").expect("strong etag");
        assert!(etag.starts_with('"') && etag.ends_with('"') && !etag.starts_with("W/"), "strong etag required: {etag}");
        assert!(hdr(&reply, "content-security-policy").is_some_and(|c| c.contains("script-src 'self'")), "{path}");

        // Conditional If-None-Match returns 304 Not Modified with empty body.
        let not_mod = api.send("GET", &path, &[("x-forwarded-for", "198.51.100.10"), ("if-none-match", etag)], "");
        assert_eq!(not_mod.status, 304, "{path}");
        assert!(not_mod.body.is_empty(), "{path}");
        assert_eq!(hdr(&not_mod, "etag"), Some(etag), "{path}");

        let html = js::from_utf8(&reply.body);
        assert!(html.starts_with("<!doctype html>"), "{path}");
        assert_eq!(html.matches("<h1").count(), 1, "{path}: expected strictly one <h1>");
        assert!(html.contains(&format!(r#"data-record="{id}""#)), "{path}");
        assert!(html.contains("data-record-type"), "{path}");
        assert!(html.contains(r#"class="record-fields" data-record-fields"#), "{path}");
        assert!(html.contains(r#"data-untrusted="true""#), "{path}");
        assert!(html.contains("untrusted-envelope"), "{path}");
        assert!(html.contains(r#"<time datetime=""#), "{path}");
        assert!(html.contains(r#"<link rel="stylesheet" href="/_astro/Base.TEST1234.css">"#), "{path}");
        assert!(html.contains(r#"<link rel="stylesheet" href="/_astro/pages-b.TEST5678.css">"#), "{path}");
        assert!(html.contains(r#"<link rel="preload" as="font" type="font/woff2" href="/_astro/ibm-plex-sans-latin-400-normal.TEST.woff2" crossorigin>"#), "{path}");
        assert!(html.contains(&format!(r#"<link rel="canonical" href="https://shrincs.review/node/{id}/">"#)), "{path}");
    }

    // Specific cross-check: FND-000001 links to its main /findings/FND-000001/ page and has typed links/backlinks.
    let fnd = api.send("GET", "/node/FND-000001/", &[("x-forwarded-for", "198.51.100.11")], "");
    let fnd_html = js::from_utf8(&fnd.body);
    assert!(fnd_html.contains(r#"<dt>Main page</dt><dd><a href="/findings/FND-000001/">/findings/FND-000001/</a></dd>"#));
    assert!(fnd_html.contains("REV-000001"));

    // Specific cross-check: TASK-000001 renders live task state & slots and pins table.
    let task = api.send("GET", "/node/TASK-000001/", &[("x-forwarded-for", "198.51.100.11")], "");
    let task_html = js::from_utf8(&task.body);
    assert!(task_html.contains("data-task-slots"));
    assert!(task_html.contains("data-pins"));
    assert!(task_html.contains("PIN-R0-bip"));
}

#[test]
fn redirects_missing_trailing_slash_and_fast_paths_404_without_touching_db() {
    let api = Api::on(&common::checkout().join("tests/fixtures/content"));

    // Missing trailing slash on valid ID -> 308 Permanent Redirect.
    let redir = api.send("GET", "/node/TASK-000001", &[("x-forwarded-for", "198.51.100.20")], "");
    assert_eq!(redir.status, 308);
    assert_eq!(hdr(&redir, "location"), Some("/node/TASK-000001/"));
    assert_eq!(hdr(&redir, "x-shrincs-render"), Some("rust-ssr"));

    // Invalid IDs (with or without slash) -> 404 HTML with 60s cache.
    for bad in ["/node/not-a-valid-id/", "/node/not-a-valid-id", "/node/A-1/", "/node/ABCDEF-1/", "/node/TASK_000001/"] {
        let r = api.send("GET", bad, &[("x-forwarded-for", "198.51.100.21")], "");
        assert_eq!(r.status, 404, "{bad}");
        assert_eq!(hdr(&r, "cache-control"), Some("public, max-age=60, s-maxage=60"), "{bad}");
        assert_eq!(hdr(&r, "x-shrincs-render"), Some("rust-ssr"), "{bad}");
    }

    // Valid-format unknown IDs -> O(1) 404 fast-path with 60s cache.
    for missing in ["/node/TASK-999999/", "/node/CON-does-not-exist/", "/node/FND-999999/"] {
        let r = api.send("GET", missing, &[("x-forwarded-for", "198.51.100.22")], "");
        assert_eq!(r.status, 404, "{missing}");
        assert_eq!(hdr(&r, "content-type"), Some("text/html; charset=utf-8"), "{missing}");
        assert_eq!(hdr(&r, "cache-control"), Some("public, max-age=60, s-maxage=60"), "{missing}");
        assert_eq!(hdr(&r, "x-shrincs-render"), Some("rust-ssr"), "{missing}");
    }

    // Sanity check regex boundaries directly.
    assert!(is_valid_node_id("TASK-000001"));
    assert!(is_valid_node_id("PIN-R0-bip"));
    assert!(is_valid_node_id("LEAD-auto-FND-000001-1"));
    assert!(!is_valid_node_id("A-1"));
    assert!(!is_valid_node_id("ABCDEF-1"));
    assert!(!is_valid_node_id("task-000001"));
    assert!(!is_valid_node_id("TASK-000001/../x"));
}

#[test]
fn ssr_assets_parser_rejects_unsafe_paths_and_wrong_schema() {
    let valid = br#"{"schema":"shrincs-ssr-assets/1","stylesheets":["/_astro/Base.abc.css","https://evil.example/x.css","/_astro/../secret.css"],"fonts":["/_astro/font.woff2","javascript:alert(1)"]}"#;
    let parsed = SsrAssets::parse(valid).expect("valid manifest");
    assert_eq!(parsed.stylesheets, vec!["/_astro/Base.abc.css"]);
    assert_eq!(parsed.fonts, vec!["/_astro/font.woff2"]);

    assert!(SsrAssets::parse(br#"{"schema":"wrong/1","stylesheets":["/_astro/Base.abc.css"],"fonts":[]}"#).is_none());
    assert!(SsrAssets::parse(br#"{"schema":"shrincs-ssr-assets/1","stylesheets":[],"fonts":[]}"#).is_none());
}

// ---- The stylesheet manifest: where it is read, what a page does without it, and what says that it is missing ------------------

/// `https://shrincs.review/data/ssr-assets.json` byte for byte, as fetched on 2026-12-29 at 00:04Z (S3 ETag
/// "012389377dfb0fe04405b5d990611508"). The API never loaded it: its record pages linked the defaults, which answer 404.
const LIVE_MANIFEST: &[u8] = include_bytes!("fixtures/ssr-assets-live.json");

#[test]
fn the_live_manifest_parses() {
    let parsed = SsrAssets::parse(LIVE_MANIFEST).expect("the live manifest is valid");
    assert_eq!(parsed.stylesheets, ["/_astro/route-partition.BEg0iAwz.css", "/_astro/work.KT_5AQTR.css"]);
    assert_eq!(parsed.fonts.len(), 3);
}

#[test]
fn without_a_manifest_a_page_links_no_stylesheet() {
    let api = Api::on(&common::checkout().join("tests/fixtures/content"));
    assert!(get_ssr_assets(&api.env.app).stylesheets.is_empty());
    for path in ["/node/TASK-000001/", "/node/TASK-999999/"] {
        let html = js::from_utf8(&api.send("GET", path, &[("x-forwarded-for", "198.51.100.30")], "").body).into_owned();
        assert!(!html.contains(r#"rel="stylesheet""#) && !html.contains(r#"rel="preload""#), "{path}");
        assert!(!html.contains("/_astro/"), "{path}: a guessed name does not exist");
    }
    // Nothing reads a manifest here, so the live status has no field for it.
    let (code, live) = api.get(&Who::Nobody, "/api/v1/status/live");
    assert_eq!(code, 200);
    assert!(live["service"].get("ssr_assets").is_none(), "{}", live["service"]);
}

#[test]
fn a_failing_manifest_is_logged_once_an_hour_and_shown_in_the_live_status() {
    let api = Api::on(&common::checkout().join("tests/fixtures/content"));
    let app = &api.env.app;
    set_ssr_assets_source(app, "site-bucket");
    let t0 = 1_798_500_000_000;
    let failed = |code: &str| SsrAssetsCheck::Failed(code.into());
    assert_eq!(
        note_ssr_assets_check(app, t0, failed("http-403")).as_deref(),
        Some("ssr-assets: no manifest loaded yet from site-bucket; failed checks: 1, the last: http-403; /node/ pages link no stylesheet")
    );
    // Once a minute for the rest of the hour: nothing.
    for minute in 1..60 {
        assert_eq!(note_ssr_assets_check(app, t0 + minute * 60_000, failed("http-403")), None, "{minute}");
    }
    assert_eq!(
        note_ssr_assets_check(app, t0 + SSR_ASSETS_LOG_EVERY_MS, failed("timeout")).as_deref(),
        Some("ssr-assets: no manifest loaded yet from site-bucket; failed checks: 61, the last: timeout; /node/ pages link no stylesheet")
    );
    let (_, live) = api.get(&Who::Nobody, "/api/v1/status/live");
    assert_eq!(
        live["service"]["ssr_assets"],
        serde_json::json!({ "source": "site-bucket", "loaded": false, "loaded_at": null, "checked_at": js::iso(t0 + SSR_ASSETS_LOG_EVERY_MS), "stylesheets": 0, "failures": 61, "last_error": "timeout" })
    );

    // A manifest: loaded, logged, and the pages link it.
    let t1 = t0 + 2 * SSR_ASSETS_LOG_EVERY_MS;
    let loaded = SsrAssetsCheck::Loaded(SsrAssets::parse(LIVE_MANIFEST).unwrap(), Some("\"e1\"".into()));
    assert_eq!(note_ssr_assets_check(app, t1, loaded).as_deref(), Some("ssr-assets: manifest loaded from site-bucket (2 stylesheets, 3 fonts)"));
    let html = js::from_utf8(&api.send("GET", "/node/TASK-000001/", &[("x-forwarded-for", "198.51.100.31")], "").body).into_owned();
    assert!(html.contains(r#"<link rel="stylesheet" href="/_astro/route-partition.BEg0iAwz.css">"#));
    assert!(html.contains(r#"<link rel="stylesheet" href="/_astro/work.KT_5AQTR.css">"#));
    let status = ssr_assets_status(app).unwrap();
    assert_eq!((status["loaded"].as_bool(), status["stylesheets"].as_u64(), status["failures"].as_u64()), (Some(true), Some(2), Some(0)));
    assert_eq!(status["loaded_at"], js::iso(t1));

    // Later failures keep the manifest and say so, again at most once an hour; an answer ends the streak.
    let t2 = t1 + 60_000;
    assert_eq!(
        note_ssr_assets_check(app, t2, failed("unreachable")).as_deref(),
        Some(format!("ssr-assets: site-bucket fails; failed checks in a row: 1, the last: unreachable; /node/ pages keep the manifest loaded at {}", js::iso(t1)).as_str())
    );
    assert_eq!(note_ssr_assets_check(app, t2 + 60_000, failed("unreachable")), None);
    assert_eq!(get_ssr_assets(app).stylesheets.len(), 2);
    assert_eq!(
        note_ssr_assets_check(app, t2 + 120_000, SsrAssetsCheck::Unchanged).as_deref(),
        Some("ssr-assets: site-bucket answers again after failed checks: 2; the manifest is unchanged")
    );
    assert_eq!(note_ssr_assets_check(app, t2 + 180_000, SsrAssetsCheck::Unchanged), None);
    assert_eq!(ssr_assets_status(app).unwrap()["last_error"], serde_json::Value::Null);
}

fn bucket(f: &Fake) -> SsrAssetsSource {
    let keys = KeySource::Fixed(Arc::new(Keys { id: "AKIDTEST".into(), secret: "dummysecret".into(), session: Some("dummysession".into()) }));
    SsrAssetsSource::Bucket(S3Object { base: f.at(), key: SSR_ASSETS_KEY.into(), region: "us-east-1".into(), keys })
}

#[tokio::test]
async fn reads_the_manifest_from_the_site_bucket_with_a_signed_conditional_get() {
    let f = Fake::replies(vec![
        Answer::Http(403, vec![("content-type", "application/xml".into())], b"<Error><Code>AccessDenied</Code></Error>".to_vec()),
        Answer::Http(200, vec![("etag", "\"012389377dfb0fe04405b5d990611508\"".into())], LIVE_MANIFEST.to_vec()),
        Answer::Http(304, vec![], vec![]),
        Answer::Http(200, vec![], b"{\"schema\":\"shrincs-ssr-assets/1\",\"stylesheets\":[\"https://evil.example/x.css\"]}".to_vec()),
        Answer::Http(200, vec![], vec![b' '; 70_000]),
    ]).await;
    let (http, source) = (f.http(), bucket(&f));
    assert!(matches!(fetch_ssr_assets(&http, &source, None).await, SsrAssetsCheck::Failed(e) if e == "http-403"));
    let SsrAssetsCheck::Loaded(assets, etag) = fetch_ssr_assets(&http, &source, None).await else { panic!("not loaded") };
    assert_eq!((assets.stylesheets.len(), etag.as_deref()), (2, Some("\"012389377dfb0fe04405b5d990611508\"")));
    assert!(matches!(fetch_ssr_assets(&http, &source, etag.as_deref()).await, SsrAssetsCheck::Unchanged));
    assert!(matches!(fetch_ssr_assets(&http, &source, None).await, SsrAssetsCheck::Failed(e) if e == "invalid"));
    assert!(matches!(fetch_ssr_assets(&http, &source, None).await, SsrAssetsCheck::Failed(e) if e == "too-large"));

    let seen = f.requests();
    let r = &seen[2];
    assert_eq!((r.method.as_str(), r.path.as_str()), ("GET", "/site/data/ssr-assets.json"));
    assert_eq!(r.header("if-none-match"), Some("\"012389377dfb0fe04405b5d990611508\""));
    assert_eq!(r.header("x-amz-content-sha256"), Some("e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"));
    assert_eq!(r.header("x-amz-security-token"), Some("dummysession"));
    let auth = r.header("authorization").unwrap();
    assert!(auth.starts_with("AWS4-HMAC-SHA256 Credential=AKIDTEST/") && auth.contains("/us-east-1/s3/aws4_request, SignedHeaders=host;x-amz-content-sha256;x-amz-date;x-amz-security-token, Signature="), "{auth}");
    assert!(seen[0].header("if-none-match").is_none());
}

#[tokio::test]
async fn the_poller_looks_at_once_and_says_what_failed() {
    let f = Fake::new(|_| status(403)).await;
    let api = Api::on(&common::checkout().join("tests/fixtures/content"));
    let app = api.env.app.clone();
    let lines = Arc::new(Mutex::new(Vec::<String>::new()));
    let (seen, stop) = (lines.clone(), Stop::default());
    spawn_ssr_assets_poller(app.clone(), bucket(&f), HashMap::new(), Arc::new(move |l: &str| seen.lock().unwrap().push(l.to_owned())), stop.clone());
    wait(|| !lines.lock().unwrap().is_empty()).await;
    stop.stop();
    assert_eq!(*lines.lock().unwrap(), ["ssr-assets: no manifest loaded yet from site-bucket; failed checks: 1, the last: http-403; /node/ pages link no stylesheet"]);
    let status = ssr_assets_status(&app).unwrap();
    assert_eq!((status["source"].as_str(), status["loaded"].as_bool(), status["last_error"].as_str()), (Some("site-bucket"), Some(false), Some("http-403")));
    assert!(get_ssr_assets(&app).stylesheets.is_empty());
}
