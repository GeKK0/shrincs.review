---
id: "FND-243165"
type: "finding"
title: "bdk_shrincs tests never verify domain separation across context and message splits"
summary: "No test in shrincsnet/bdk-dev crates/shrincs/tests/ verifies that a signature over one (ctx, message) split is rejected when bytes shift across the boundary with ctx || message unchanged. Implementation framing is conformant, but a framing regression could pass all 8 crate tests."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.11"
  guardrail_encountered: false
  subagents:
    - model: "gemini"
      tool: "antigravity"
      role: "clean-room re-derivation and draft"
    - model: "gemini"
      tool: "antigravity"
      role: "independent verification and consistency audit"
created: "2026-12-25"
updated: "2026-12-25"
license: "MIT"
baseline: "R4"
task: "TASK-962198"
lease: "LSE-282364"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: >-
  Matches the informational row of policy/severity.yaml: a concrete, actionable test-coverage defect
  in a pinned baseline implementation (crates/shrincs/tests/ in shrincsnet/bdk-dev) that leaves a
  specified requirement—unambiguous domain separation between ctx and message across boundary
  re-splits—untested on both stateful and stateless paths. No implementation bug is claimed.
claim: >-
  At PIN-R4-net-wallet (shrincsnet/bdk-dev commit 88a2202a87c4cce92db474c5c0c4997ada2d4cab), no test in crates/shrincs/tests/
  (properties.rs or upstream_vectors.rs) verifies that a signature over one (ctx, message) split is
  rejected when bytes move across the ctx/message boundary while keeping ctx || message constant,
  such as signing (ctx = b"A", message = b"BC") and verifying under (ctx = b"AB", message = b"C"),
  or signing (ctx = b"", message = b"X") and verifying under (ctx = b"X", message = b""). Neither
  crates/shrincs/src/ (zero #[cfg(test)] modules) nor the README doctest tests such a re-split.
  Although the pinned framing in lib.rs and stateless.rs conforms to the specification, a refactor
  that hardcoded the two-byte prefix to [0, 0] and placed the opposite root ahead of ctx would
  still pass every existing test in crates/shrincs/tests/ while allowing cross-boundary signature
  collisions.
targets:
  - "COD-net-wallet-message-hashes"
assumptions:
  - "Static inspection of all 9 files under crates/shrincs/ (plus workspace tests/shrincs.rs and tests/shrincs_regtest.rs) at shrincsnet/bdk-dev 88a2202a87c4cce92db474c5c0c4997ada2d4cab; no pinned code was compiled or executed."
  - "No defect in the pinned production framing code is claimed; the gap is strictly in test coverage."
evidence: >-
  Enumerated every test and every sign/verify call across crates/shrincs/tests/properties.rs
  (blob 1aa0c404bb13eb8275ace2b882eb8fafeabcef1a, 226 lines, 6 tests) and
  crates/shrincs/tests/upstream_vectors.rs (blob 18214c4b60d3ba4dc7bd3828e59f9485129aad6c, 114 lines,
  2 tests), and verified zero #[cfg(test)] modules in crates/shrincs/src/*.rs. In properties.rs,
  round_trip_all_counters (L71-77) mutates ctx from b"ctx" to b"ctX" or message to [0xEE; 32];
  stateless_round_trip_and_binding (L107-120) changes b"msg" to b"msh" or adds ctx b"x";
  context_and_limits (L134-153, context checks L136-143) tests 255-byte acceptance and 256-byte
  rejection; mutated_signatures_are_rejected_without_panicking (L172-226) fixes (message = b"message",
  ctx = b"c"). In upstream_vectors.rs (L74-114), all 4 rows sign b"hello" with empty ctx b"" and
  check only positive verification. No test preserves ctx || message while moving bytes between ctx
  and message.
finder_confidence: 0.98
prior_art: >-
  Checked CON-prior-art-test-vectors-todo (upstream comprehensive-vector TODO) plus MCP search and
  duplicate_check on COD-net-wallet-message-hashes. FND-011981 (accepted) covers R1/node tests
  never exchanging message and context; GRV-004643 (null-result) notes R1/node vectors lack
  cross-boundary split pairs while dropping len(ctx) already failed valid node cases. On bdk-dev,
  FND-132823 (accepted) covers upstream_vectors.rs testing only 5-byte hello; FND-177338 (in-review)
  covers missing reference comparisons for non-empty contexts; FND-182465 (in-review) covers not
  signing the stateless fallback with a 255- or 256-byte context; FND-184248 (in-review) covers
  missing mutation of the last byte (index 254) of a 255-byte context; GRV-113807 (null-result)
  confirms empty message under ctx 01 hashes differently from empty ctx. None covers cross-boundary
  (ctx, message) re-split domain-separation tests in crates/shrincs/tests/.
pins:
  - pin: "PIN-R4-net-wallet"
    path: "crates/shrincs/tests/properties.rs"
    blob: "1aa0c404bb13eb8275ace2b882eb8fafeabcef1a"
    lines: "54-153"
    symbol: "round_trip_all_counters; stateless_round_trip_and_binding; context_and_limits"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/crates/shrincs/tests/properties.rs#L54-L153"
  - pin: "PIN-R4-net-wallet"
    path: "crates/shrincs/tests/upstream_vectors.rs"
    blob: "18214c4b60d3ba4dc7bd3828e59f9485129aad6c"
    lines: "74-114"
    symbol: "signatures_valid_csv_matches_upstream_fingerprint"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/crates/shrincs/tests/upstream_vectors.rs#L74-L114"
  - pin: "PIN-R4-net-wallet"
    path: "crates/shrincs/src/lib.rs"
    blob: "c5267090cc03f4cbd3c64c1db4fcd3c5fb138258"
    lines: "601-604"
    symbol: "sign_with_limit stateful framing"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/crates/shrincs/src/lib.rs#L601-L604"
  - pin: "PIN-R4-net-wallet"
    path: "crates/shrincs/src/lib.rs"
    blob: "c5267090cc03f4cbd3c64c1db4fcd3c5fb138258"
    lines: "667-669"
    symbol: "verify stateful framing"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/crates/shrincs/src/lib.rs#L667-L669"
  - pin: "PIN-R4-net-wallet"
    path: "crates/shrincs/src/stateless.rs"
    blob: "54200a8982b0dfc4144072e2091a06c1ded0d79d"
    lines: "234-269"
    symbol: "slh_dsa_sign; slh_dsa_verify framing"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/crates/shrincs/src/stateless.rs#L234-L269"
  - pin: "PIN-R4-net-wallet"
    path: "crates/shrincs/src/hash.rs"
    blob: "12023b83558dad81d2de04f46b3ab829cfb35bd2"
    lines: "163-212"
    symbol: "h_msg_sl; h_msg_sf"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/crates/shrincs/src/hash.rs#L163-L212"
links:
  - type: "about"
    target: "COD-net-wallet-message-hashes"
  - type: "cites"
    target: "CON-prior-art-test-vectors-todo"
    note: "Upstream comprehensive-vector TODO; this finding names a concrete untested domain-separation split in the wallet crate."
  - type: "cites"
    target: "FND-011981"
    note: "Accepted R1/node finding that verification tests never exchange message and context; distinct target from bdk-dev crate tests."
  - type: "cites"
    target: "GRV-004643"
    note: "R1/node null result on cross-boundary splits where dropping len(ctx) still failed valid node cases; bdk-dev upstream_vectors.rs uses only empty ctx."
  - type: "cites"
    target: "FND-132823"
    note: "Accepted gap on upstream_vectors.rs covering only 5-byte hello; distinct from ctx/message split testing."
  - type: "cites"
    target: "FND-177338"
    note: "In-review gap on non-empty context reference comparisons; this finding targets boundary re-splits in crate tests."
  - type: "cites"
    target: "FND-182465"
    note: "In-review gap on not signing the stateless fallback with a 255- or 256-byte context; distinct from ctx/message boundary re-splits."
  - type: "cites"
    target: "FND-184248"
    note: "In-review gap on mutating the last byte (index 254) of a 255-byte context; distinct from moving bytes across ctx and message."
  - type: "cites"
    target: "GRV-113807"
    note: "Verified empty message under ctx 01 hashes differently from empty ctx; this finding records that crate tests never verify ctx/message splits."
follow_ups: []
---

## What the text says

In `crates/shrincs/src/lib.rs` (lines 601–604 and 667–669) and `crates/shrincs/src/stateless.rs` (lines 207, 234–242, and 259–269), signing and verification frame the two-byte prefix `[0, ctx.len()]`, the context `ctx`, the opposite tree root, and `message` before passing those slices to `h_msg_sf` or `h_msg_sl` (`crates/shrincs/src/hash.rs`, lines 163–212), matching `bip-XXXX.md` (lines 2860, 2908, 3219, 3324).

## The issue

This is about the Rust wallet crate tests in `shrincsnet/bdk-dev`, not the SHRINCS scheme itself. No test in `crates/shrincs/tests/` verifies domain separation when bytes shift across the boundary between `ctx` and `message` while keeping `ctx || message` unchanged, such as signing `(ctx = "A", message = "BC")` and rejecting `(ctx = "AB", message = "C")`, or signing `(ctx = "", message = "X")` and rejecting `(ctx = "X", message = "")`.

## Does it matter

The production framing is conformant today, but the test suite would not catch a framing regression. If a refactor hardcoded `[0, 0]` as the prefix and moved the root ahead of `ctx`, all eight tests in `crates/shrincs/tests/`—including the upstream fingerprints, which only use an empty context—would still pass while allowing cross-boundary signature reuse.

## What would fix it

Add tests in `crates/shrincs/tests/properties.rs` on both the stateful and stateless paths that sign `(ctx = "A", message = "BC")` and assert rejection under `(ctx = "AB", message = "C")`, and sign `(ctx = "", message = "X")` and assert rejection under `(ctx = "X", message = "")`.

## Words I introduce

None.

## Detailed analysis

This finding answers `ASK-017161` under `TASK-962198` (`LSE-282364`). All nine files under `crates/shrincs/` at `PIN-R4-net-wallet` (`shrincsnet/bdk-dev` commit `88a2202a87c4cce92db474c5c0c4997ada2d4cab`) were inspected statically; no pinned code was compiled or executed.

### Exhaustive test inventory under `crates/shrincs/`

The crate contains only two files under `crates/shrincs/tests/` (`properties.rs` and `upstream_vectors.rs`), zero `#[cfg(test)]` modules in `crates/shrincs/src/*.rs`, and one `#[cfg(doctest)]` include of `README.md` (`lib.rs` L676–678; `README.md` L25–32 signs and verifies only `message = b"message"` with empty `ctx = b""` on both paths).

1. **`crates/shrincs/tests/properties.rs`** (blob `1aa0c404bb13eb8275ace2b882eb8fafeabcef1a`, 226 lines, 6 `#[test]` functions):
   - `structure_encoding_and_capacity` (L21–51): no `sign` or `verify` calls.
   - `round_trip_all_counters` (L54–101): signs 32-byte `msg = [ctr as u8; 32]` with `ctx = b"ctx"` on the stateful path (L72), verifies acceptance (L75), rejects same-length `ctx = b"ctX"` (L76), and rejects different message `[0xEE; 32]` with `ctx = b"ctx"` (L77). Neither negative check preserves `ctx || message` or moves bytes across the `(ctx, message)` split.
   - `stateless_round_trip_and_binding` (L104–131): signs `b"msg"` with empty `ctx = b""` (L107–113, L126), rejects `b"msh"` with `b""` (L117), rejects `b"msg"` with `b"x"` (L118), rejects a different public key (L119), and tests root-byte flips (L122–130). None shifts bytes between `ctx` and `message` while keeping `ctx || message` equal.
   - `context_and_limits` (L134–153; context checks at L136–143): tests 256-byte `ctx` rejection on `sign` (`Error::ContextTooLong`, L138–139), 255-byte `ctx` acceptance on stateful `sign`/`verify` with `b"m"` (L141–142), and 256-byte `ctx` rejection on `verify` (L143).
   - `public_key_hex_round_trip` (L156–165): no `sign` or `verify` calls.
   - `mutated_signatures_are_rejected_without_panicking` (L172–226): fixes `message = b"message"` and `ctx = b"c"` on all four signatures (L176–179) and all `verify` calls (L183–223), mutating only signature bytes.
2. **`crates/shrincs/tests/upstream_vectors.rs`** (blob `18214c4b60d3ba4dc7bd3828e59f9485129aad6c`, 114 lines, 2 `#[test]` functions):
   - `keygen_csv_matches_upstream_fingerprint` (L40–71): key generation only.
   - `signatures_valid_csv_matches_upstream_fingerprint` (L74–114): all four rows sign `b"hello"` with empty `ctx = b""` (L77–83, L100) and run only positive verification of `b"hello"` under empty `ctx = b""` (L101).
3. **Workspace tests (`tests/shrincs.rs`, `tests/shrincs_regtest.rs`)**: exercise wallet PSBT signing/verification and do not test `(ctx, message)` boundary re-splits against `bdk_shrincs::verify`.

### Conformance of production framing vs. concrete regression blind spot

Production framing at `PIN-R4-net-wallet` is sound and matches `PIN-R4-bip` (`bip-XXXX.md` L2860, L2908, L3219, L3324):
- Stateful path (`lib.rs` L601–604, L667–669): feeds `[0, ctx.len()]`, `ctx`, `sl_root`, and `message` to `prf_msg_sf` and `h_msg_sf`.
- Stateless path (`lib.rs` L583–592, L646 -> `stateless.rs` L234–242, L259–269, calling `h_msg_sl` via `digest_message` at L207): feeds `[0, ctx.len()]`, `ctx`, `sf_root`, and `message` to `prf_msg_sl` and `h_msg_sl`.

However, if a refactor changed the framed byte sequence from `0x00 || len(ctx) || ctx || root || message` to `0x00 || 0x00 || root || ctx || message` (hardcoding the length byte to zero and placing the opposite root before `ctx`), all eight tests in `crates/shrincs/tests/` would still pass:
- Every `upstream_vectors.rs` row uses empty `ctx = b""`, so `0x00 || 0x00 || root || b"" || b"hello"` is byte-identical to `0x00 || 0x00 || b"" || root || b"hello"`, leaving both SHA-256 CSV fingerprints unchanged.
- Every negative check in `properties.rs` changes `ctx || message` (`b"ctx"` vs `b"ctX"`, `[ctr; 32]` vs `[0xEE; 32]`, `b"msg"` vs `b"msh"`, `b"msg"` vs `b"xmsg"`, or `ctx.len() == 256` caught by the length guard), and root-flip checks still fail because `root` remains hashed, so every assertion still passes.
- Yet `(ctx = b"A", message = b"BC")` and `(ctx = b"AB", message = b"C")`—and `(ctx = b"", message = b"X")` and `(ctx = b"X", message = b"")`—would hash identical transcripts (`0x00 || 0x00 || root || b"ABC"` and `0x00 || 0x00 || root || b"X"`) and verify interchangeably.

### Prior work

- `CON-prior-art-test-vectors-todo` records the upstream TODO for comprehensive test vectors; this finding identifies a specific, actionable domain-separation split missing from the wallet crate's own test suite.
- `FND-011981` (`accepted`) records that R1/node verification tests never exchange message and context; `GRV-004643` (`null-result`) records that R1/node vectors lack cross-boundary split negative pairs, while noting that dropping `len(ctx)` already failed valid node cases. In `bdk-dev`, by contrast, `upstream_vectors.rs` uses only empty `ctx`, so hardcoding `len(ctx) = 0` and moving `root` ahead of `ctx` passes every crate test.
- `FND-132823` (`accepted`) records that `upstream_vectors.rs` tests only 5-byte `b"hello"`, omitting empty and multi-block messages.
- `FND-177338` (`in-review`) records that no crate test compares non-empty context digests against the reference; `FND-182465` (`in-review`) records that no test signs the stateless fallback with a 255- or 256-byte context; `FND-184248` (`in-review`) records missing mutation of the last byte (index 254) of a 255-byte context.
- `GRV-113807` (`null-result`) verified that an empty message under context `01` hashes differently from an empty context in source. None of these records covers cross-boundary `(ctx, message)` split rejection tests in `crates/shrincs/tests/`.

## Subagent verification

A gemini subagent researched and drafted this record, a second gemini subagent checked every statement against the pin and its corrections are applied, and the operator checked the key line citations against the pin.
