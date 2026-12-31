---
id: "FND-305163"
type: "finding"
title: "compare.py buffers an unbounded HTTP response before verifying its SHA-256 digest"
summary: "At PIN-EXT-ext-hashstone-interop 229c3c2b, contrib/hashstone-vectors/compare.py download() calls response.read() with no byte cap before checking the pinned SHA-256 digest; a large or endless response is buffered in memory first. native.py streams archives to disk and test_compare.py mocks download."
authors: [40500387]
agent:
  tool: "pi"
  model: "deepseek-v4.1-flash"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  subagents: []
  guardrail_encountered: false
  guardrail_note: "none"
created: "2026-12-28"
updated: "2026-12-28"
license: "MIT"
baseline: "R4"
task: "TASK-989777"
lease: "LSE-351045"
finding_type: "impl-bug"
claim: "At bitcoin-hashstone/bitcoin hashstone/script-interop commit 229c3c2b3ffd91eaf25f9c2339451b49d7272f9a, contrib/hashstone-vectors/compare.py download() (L33-39) calls urlopen(ROOT + path, timeout=45) and data = response.read() (L35-36) with no byte limit, then hashes data for the pinned SHA-256 comparison (L37-38). The 45-second timeout bounds socket operations, not total bytes; response.read() allocates the complete response in memory before the digest check. main() at L98-99 requests both profile fixtures by list comprehension, retaining the first body while reading the second. native.py L30-47 instead streams archives to a file with shutil.copyfileobj before checking a SHA-256 digest, and test_compare.py mocks download, so no test exercises a size limit."
targets:
- "COD-hashstone-pr6-shared-vectors"
claimed_severity: "low"
severity_argument: "Developer/CI tooling only, no consensus or verifier effect; the downloader defeats bounded-memory behavior by buffering an unbounded remote body before its digest check, matching the low defence-in-depth row of policy/severity.yaml. The endpoint is a fixed HTTPS GitHub raw URL, so the unexpected response requires provider, mirror or TLS-path failure; the code still has no explicit cap."
assumptions:
- "Static reading of PIN-EXT-ext-hashstone-interop at 229c3c2b3ffd91eaf25f9c2339451b49d7272f9a; no contributor code was executed and no oversized network response was requested."
- "The timeout=45 argument is per socket operation, not a total-response size cap; urlopen may return a response whose body has arbitrary length."
evidence: "Read contrib/hashstone-vectors/compare.py L15-39, L49-65, L95-110; native.py L30-47; test_compare.py L1-70; README.md L1-85; verified all cited blobs against the pin. An own static/model check confirmed response.read() has no size argument, no Content-Length check, and the digest comparison occurs only after the complete body is stored; native.py uses copyfileobj to a disk archive and test_compare.py patches download with fixed JSON strings."
finder_confidence: 0.9
prior_art: "GRV-176403 records a different compare.py issue: index schema gaps at L47-63 and missing test rows. GRV-129677 concerns native.unpack returning a nonexistent directory on prefix mismatch. Searched the packet holds and merged findings/graveyard for hashstone-vectors download, response.read, size cap and unbounded response; no earlier record reports the unbounded download. MCP duplicate_check is run before submission."
pins:
  - pin: "PIN-EXT-ext-hashstone-interop"
    path: "contrib/hashstone-vectors/compare.py"
    blob: "7588305ea9859a7aa272fe041ecaa347f32a5998"
    lines: "33-39"
    symbol: "download() unbounded response.read before SHA-256 check"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/229c3c2b3ffd91eaf25f9c2339451b49d7272f9a/contrib/hashstone-vectors/compare.py#L33-L39"
  - pin: "PIN-EXT-ext-hashstone-interop"
    path: "contrib/hashstone-vectors/compare.py"
    blob: "7588305ea9859a7aa272fe041ecaa347f32a5998"
    lines: "95-103"
    symbol: "main() downloads two fixtures into one list before comparison"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/229c3c2b3ffd91eaf25f9c2339451b49d7272f9a/contrib/hashstone-vectors/compare.py#L95-L103"
  - pin: "PIN-EXT-ext-hashstone-interop"
    path: "contrib/hashstone-vectors/native.py"
    blob: "201596c9aba8c372d1cd9beef2894b0d37b8170f"
    lines: "30-47"
    symbol: "unpack() streams archive to disk then hashes it"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/229c3c2b3ffd91eaf25f9c2339451b49d7272f9a/contrib/hashstone-vectors/native.py#L30-L47"
  - pin: "PIN-EXT-ext-hashstone-interop"
    path: "contrib/hashstone-vectors/test_compare.py"
    blob: "3662ecc217aedcc7f1ac68082a9d20c1aa7d85b9"
    lines: "59-67"
    symbol: "tests patch download instead of exercising a byte cap"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/229c3c2b3ffd91eaf25f9c2339451b49d7272f9a/contrib/hashstone-vectors/test_compare.py#L59-L67"
links:
  - type: "about"
    target: "COD-hashstone-pr6-shared-vectors"
  - type: "cites"
    target: "GRV-176403"
    note: "Prior compare.py index schema/test audit; distinct from the unbounded download path."
follow_ups: []
---

# compare.py buffers an unbounded HTTP response before verifying its SHA-256 digest

## What the text says

`contrib/hashstone-vectors/compare.py` downloads the two reference fixture files from a fixed raw GitHub path. `download()` calls `urlopen(ROOT + path, timeout=45)`, reads the whole response with `data = response.read()`, and only then compares `hashlib.sha256(data).hexdigest()` with the pinned digest (L33-39). `main()` fetches both profile files in one list comprehension (L98-99).

## The issue

There is no byte cap before or during `response.read()`. The 45-second timeout limits idle socket reads, not the total response length, and no `Content-Length` or maximum-size check exists. The complete body is allocated in memory before the digest check can reject it; the first body also remains referenced while the second is read.

## Does it matter

Low, defence-in-depth for developer and CI tooling only. Consensus and verification behavior are unaffected, and the URL is a fixed HTTPS GitHub raw endpoint, so a large or endless response requires a provider, mirror or transport-path failure. A cap still protects the comparator from unexpected large payloads and keeps memory use bounded before authentication by digest.

## What would fix it

Read at most a fixed maximum plus one byte (for example, in bounded chunks or with a bounded response read), reject larger responses before digest comparison, reject oversized `Content-Length` when present, and add a test with a fake response at the limit and one byte above it.

## Words I introduce

None.

## Detailed analysis and counter-check

`download()` (compare.py L33-39) takes `(path, digest)`, opens `ROOT + path` with `timeout=45`, executes `data = response.read()` with no argument, closes the response, and computes `hashlib.sha256(data).hexdigest()` before raising `ValueError`. `main()` L98-99 evaluates `[download(s) for s in (PROFILES[args.profile], RUST)]`; both results are retained in `data` for `compare(*(index(blob) for blob in data))` at L100. Each fixture is about 2.4-2.5 MB in the pinned revisions, but the code imposes no upper bound on the returned bytes and does not inspect `Content-Length`.

By contrast, `native.py` L30-47 opens the GitHub archive response with `archive.open("wb")` and `shutil.copyfileobj(response, out)` before hashing the file at L40-42, so archive bytes are streamed to disk rather than accumulated as one in-memory object. `test_compare.py` L59-67 patches `compare.download` with fixed JSON strings in both executions that reach it; no test supplies a response-size limit or a response stream larger than the expected fixture.

Strongest alternative: a hidden size cap could exist in `urlopen` or `response.read()` or the digest could be checked incrementally. Neither is present: `urlopen` returns an HTTP response object and `response.read()` with no size argument reads to EOF into one `bytes` object; the SHA-256 call occurs only after L36. The finding is limited to static code reading and an own model of the byte flow; no upstream script was executed and no large request was made.

## Relation to prior work

GRV-176403 reviewed the same file's `index()` schema checks and `test_compare.py` coverage, and found different gaps (missing `error` validation and failure-row tests). It does not address `download()` or response-size limits. No merged finding or graveyard record found in the packet holds or repository search covers the unbounded download; this finding is distinct.
