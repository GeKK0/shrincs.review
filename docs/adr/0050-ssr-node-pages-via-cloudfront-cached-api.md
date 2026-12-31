# 0050 — CloudFront-cached SSR for `/node/*` detail pages in `rust-api`

Status: ACCEPTED (Phase 1a, 2026-12-21; Phase 1b as amended at the end)
Date: 2026-12-21
Supersedes (narrowly): ADR 0003 for `/node/*` detail pages only
Related: ADR 0003 (static site with API snapshot), ADR 2001 (no-JS reading pages), ADR 5050 / ADR 5051 / T-25 (attested static site deploy), ADR 5072 (edge 404), ADR 5097 (snapshot fallback & survivability), ADR 5100 (Rust Task API), REQ-579, REQ-1203, REQ-1306, REQ-1314

## Context

Under ADR 0003, every record detail page under `/node/<id>/` (tasks, reviews, decisions, coverage notes, graveyard records, curated graph nodes, and baseline pins) is pre-rendered into static HTML during the Astro build, bundled into `site.tgz`, attested with Sigstore, and synced to S3 by `site-deployer`.

As the corpus grows into tens of thousands of records, `/node/<id>/` accounts for the majority of static build time, archive size, and S3 object churn—even though `rust-api` already keeps the full validated `RepoContent` checkout and live SQLite state in memory.

## Decision

Narrowly supersede ADR 0003 for `/node/*` detail pages by serving `GET /node/:id/` and `GET /node/:id` from `rust-api` behind a dedicated CloudFront cache behavior, rolled out in two zero-downtime phases:

- **Phase 1a (this change):**
  1. Implement `GET /node/:id/` (HTML SSR) and `GET /node/:id` (`308 Permanent Redirect` to `/node/:id/`) in `rust-api`, with HTML and Markdown sanitization parity against `site/src/components/NodeView.astro`, `site/src/layouts/Base.astro`, `site/src/components/UntrustedText.astro`, and `checker/src/render.ts`.
  2. Emit `data/ssr-assets.json` (`schema: "shrincs-ssr-assets/1"`) at the end of the static site build listing the exact hashed `/_astro/*.css` stylesheets and preloaded font URLs for node pages, polled by `rust-api` over conditional ETag (`60 s`).
  3. Retain retired `_astro/*.css`, `_astro/*.woff2`, `_astro/*.woff`, and `fonts/*` objects in S3 for **7 days** in `site-deployer` (matching CloudFront's 7-day `max_ttl` and tracked via `retired_assets` timestamps in `state.ndjson.gz`) so CloudFront-cached SSR HTML never 404s a rotated stylesheet or font during a site deploy or outage.
  4. Route `/node/*` in CloudFront (`infra/modules/web-host/main.tf`) to the private `api` VPC origin with:
     - a dedicated `node_ssr` cache policy (`min_ttl = 0`, `default_ttl = 300`, `max_ttl = 604800` [7 days], gzip + brotli, no cookies/query strings/headers in cache key),
     - a `viewer-request` CloudFront Function (`node_viewer_request`) that rejects malformed paths not matching `^/node/[A-Z]{2,5}-[A-Za-z0-9-]+/?$` with a synthetic edge `404` and redirects missing trailing slashes with `308` at the edge (zero origin hits),
     - `response_headers_policy_id = aws_cloudfront_response_headers_policy.site.id` (`site_csp`, `override = true`),
     - a dedicated WAF rate-limit rule (`rate-limit-node`, 300 req / 5 min / IP, `URL_DECODE` + `LOWERCASE`).
  5. Keep `site/src/pages/node/[id].astro` intact during Phase 1a so existing S3 routing serves zero 404s until AWS applies Phase 1a.

- **Phase 1b (follow-up after Phase 1a is live on AWS):**
  - Remove `site/src/pages/node/[id].astro` from the Astro static build once CloudFront routes `/node/*` to `rust-api`.

## Preserved Invariants

- **Zero-JS HTML (ADR 2001, REQ-1314):** `/node/:id/` returns complete server-rendered HTML readable with scripts disabled; only the existing external `/js/theme.js` (and `/js/task-status-check.js` on `lead-research` tasks) are referenced.
- **Stable URLs (REQ-1203):** Every indexed record retains its canonical `/node/<id>/` URL; `/node/<id>` permanently redirects (`308`) to `/node/<id>/`.
- **Attested static core & powerless host (ADR 5050, ADR 5051, T-25, REQ-1306):** All static site pages, JS, CSS, and fonts continue to publish solely through the Sigstore-attested `site.tgz` → `site-deployer` pipeline. `rust-api` remains read-only with no GitHub or AWS write privileges.
- **Untrusted content safety (REQ-579, ADR 0016):** Contributor Markdown is rendered in Rust with `pulldown-cmark` (dropping raw `Event::Html` / `Event::InlineHtml`) and sanitized through `ammonia` with a strict allowlist matching `checker/src/render.ts` (`http`/`https`/`mailto` schemes only, `rel="ugc nofollow noopener"`, `ugc-` ID prefix, no `img`/`input`/`style`/`script`/`iframe`/`form`), and wrapped in the `UntrustedText` envelope (`data-untrusted="true"`). CloudFront enforces `site_csp` (`override = true`).
- **72-hour edge survivability (ADR 5097):** `200` responses emit `Cache-Control: public, s-maxage=300, max-age=60, stale-while-revalidate=86400, stale-if-error=259200` and a strong `ETag` under a 7-day CloudFront `max_ttl`, keeping cached pages available across origin outages.
- **404 flood resistance:** Malformed paths terminate at CloudFront with zero origin traffic; valid-format unknown IDs hit an O(1) in-memory `HashMap` lookup in `rust-api` without touching SQLite or disk and return `404` with `Cache-Control: public, max-age=60, s-maxage=60`.

## Consequences

- Once Phase 1b lands, static site builds no longer emit tens of thousands of `/node/*` HTML pages, sharply cutting Astro build duration, `site.tgz` size, and S3 deploy time.
- `rust-api` takes on a small, read-only SSR surface backed by already-loaded in-memory repo content and read-only SQLite connections, shielded by CloudFront caching, edge path validation, and WAF rate limiting.
- Retired CSS and font assets remain in S3 for 7 days after a static deploy before deletion, covering the full CloudFront `max_ttl` / `stale-if-error` window and preventing broken styling on cached SSR responses.

## Amendment (2026-12-28): Phase 1b keeps a fixed sample of node pages

Phase 1a is live. On 2026-12-28 `GET /node/TASK-157886/` answered with `x-shrincs-render: rust-ssr`. The `/node/*`
behaviour in `infra/modules/web-host/main.tf` has the API as its only origin, and its viewer-request function answers
404 for any other path under `/node/`. So nothing can read the static copies under `site/node/` in S3 any more. The
site build still rendered all of them. In the build of 2026-12-28 20:26Z shard 0 rendered 49,655 node pages. Shard 0
takes 14 of every 100, so the build held about 354,700 node pages among the 415,834 files of `site.tgz` (85%). The
archive was 1,795.8 MiB of the 2,048 MiB that a GitHub release file may hold, and it grew about 100 MiB a day.

Phase 1b as built differs from the Phase 1b line above in one point. **[design choice]**
`site/src/pages/node/[id].astro` stays in the build, but it renders only `sampleNodeEntries`
(`site/src/lib/route-partition.ts`): at most 11 pages per record type (the first 6, the last 4 and the one with the
longest body), or every page when the corpus has 240 records or fewer. `checker/src/model.ts` lists 20 record types,
so at most 220 pages. Shard 0 renders the sample. The page is no longer copied into the worker shards.

Why a sample and not zero pages:

- `extractNodeSsrAssets` in `scripts/site/build.ts` reads the stylesheet and font list of `data/ssr-assets.json` from a
  built node page. With no node page it falls back to a findings page, and nothing keeps a findings page and a node
  page on the same stylesheets.
- `rust-api/src/node_ssr.rs` is written to match this template, and `site/test/security-hardening.test.ts` reads it.
  The e2e fixture site has fewer than 240 records, so it keeps every record page and the template stays built and
  tested.

What follows from it:

- The number of node pages in the archive no longer grows with the corpus.
- The stylesheet names in `data/ssr-assets.json` change once, from the worker-shard names (`route-partition.<hash>.css`,
  `work.<hash>.css`) to the shard-0 names of the same two files (`Base.<hash>.css`, `pages-b.<hash>.css`). The bytes
  are the same and every sharded build ships both sets.
- The first deploy after this change has to remove every other node page from S3: about 353,000 keys at the size
  deployed on 2026-12-28, and about 1,800 more with every 4-hour build. `site-deployer` sends them as `DeleteObjects`
  calls of 1,000 keys, one after another, in one run, and saves its state only after the last call. Its log has one
  delete of comparable size: 61,120 keys on 2026-12-21, in a run of 403.8 s that also uploaded 248,873 files. Two
  other runs of that day give the cost of the uploads, which leaves about 2.3 s per delete call. At that rate 353
  calls need about 800 s of the function's 900 s, before the download and the uploads are counted. One run is not
  expected to finish. A run that times out saves no state, so the next run starts the deletes again.
- Phase 1b therefore requires a deployer that deletes at most a fixed number of keys per run (100,000 keys is about
  230 s) and keeps the paths not yet deleted in its saved state, so that the next deploy removes the next slice. That
  deployer change is separate from the Phase 1b commit and has to be applied first, because merging Phase 1b starts a
  site build and a deploy at once.
- The static copies were also a fallback: before Phase 1b, pointing `/node/*` back at S3 would have served pages at
  most one build old. After Phase 1b that needs this change reverted and one full build and deploy first.
