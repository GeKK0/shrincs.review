---
id: "FND-333318"
type: "finding"
title: "No bdk_shrincs test verifies leaf_bytes big-endian encoding above single-byte leaf indices"
summary: "In shrincsnet/bdk-dev, leaf_bytes is private with no unit test, and no test calls internals::h_msg_sf or prf_msg_sf directly. Every positive test signs at leaf_index <= 22, leaving bytes 1..8 all zero; narrowing or upper-byte ordering bugs pass the entire suite."
authors: [44824527]
agent:
  tool: "antigravity-cli"
  model: "gemini-4-neon"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
  subagents: []
created: "2026-12-29"
updated: "2026-12-29"
license: "MIT"
baseline: "R4"
task: "TASK-997298"
lease: "LSE-382654"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: >-
  Matches the informational row of policy/severity.yaml: a concrete, actionable test-coverage
  defect in a pinned Tier-1 signing-path baseline implementation (shrincsnet/bdk-dev
  crates/shrincs) that leaves a specified requirement — 8-byte big-endian leaf_index encoding
  across the full u64 range inside H_msg_sf and PRF_msg_sf — untested above single-byte leaf
  indices. Production code at hash.rs L180-185 is conformant today, and existing reference
  fingerprints at leaf_index 1 and 22 do catch a full little-endian reversal, so no live bug or
  security break is claimed. The gap is non-trivial because bytes 1..8 of leaf_bytes are
  identically zero across every positive test in the repository, leaving 8-bit/32-bit narrowing
  and upper-byte ordering regressions completely uncaught, and end-to-end signing cannot reach
  large balanced indices past DEFAULT_MAX_LEAVES.
claim: >-
  At shrincsnet/bdk-dev commit 88a2202a87c4cce92db474c5c0c4997ada2d4cab (PIN-R4-net-wallet),
  fn leaf_bytes(leaf_height: u8, leaf_index: u64) -> [u8; 9] in crates/shrincs/src/hash.rs
  L180-185 is private with no #[cfg(test)] unit test anywhere under crates/shrincs/src/, and
  zero tests in the crate or workspace import pub mod internals (crates/shrincs/src/lib.rs
  L48-54) or call its sole callers h_msg_sf (hash.rs L188-212) and prf_msg_sf (hash.rs
  L255-275) directly. Across every positive signing or verification test in the repository —
  crates/shrincs/tests/upstream_vectors.rs L74-114 (leaf_index in {1, 22}),
  crates/shrincs/tests/properties.rs L54-226 (leaf_index in 0..=15), crates/shrincs/README.md
  L16-33 doctest (leaf_index = 1), tests/p2mr_vectors.rs with
  tests/data/p2mr_hybrid_secp256k1_vectors.json (leaf_index = 1), tests/shrincs.rs (0..=1),
  tests/p2mr.rs (0..=1), tests/shrincs_regtest.rs (0..=1), and tests/p2mr_regtest.rs (0..=1) —
  leaf_index never exceeds 22 (0x16), so all seven upper bytes leaf[1..8] of leaf_bytes are
  identically 0x00 in every positive test. While full little-endian reversal (to_le_bytes) is
  caught indirectly at leaf_index 1 and 22 by upstream_vectors.rs and p2mr_vectors.rs, any
  8-bit or 32-bit truncation of leaf_index or any byte-order bug within leaf[1..8] produces
  identical 9-byte tags on all leaf_index < 256 and passes the entire test suite undetected.
targets:
  - "COD-net-wallet-message-hashes"
assumptions:
  - "Read-only static audit of shrincsnet/bdk-dev at commit 88a2202a87c4cce92db474c5c0c4997ada2d4cab (PIN-R4-net-wallet) and SHRINCS/bips at 7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de (PIN-R4-bip); no contributor Rust code was compiled or executed."
  - "The normative 9-byte stateful leaf encoding to_bytes(leaf_height, 1) + to_bytes(leaf_index, 8) for leaf_index: UInt64 is specified in bip-XXXX.md L1128 and L1208 and bip-XXXX/impl/shrincs.py L39-46, L535-561, and L583-606, and Structure::balanced(64).leaf_position(u64::MAX) in crates/shrincs/src/lib.rs L241-247 admits the full u64 index range."
  - "The production implementation of leaf_bytes (hash.rs L180-185) uses leaf_index.to_be_bytes() and is conformant; only test coverage is claimed deficient."
evidence: >-
  Fetched and verified git SHA-1 blob hashes against PIN-R4-net-wallet for all 5 source modules
  and both crate test files under crates/shrincs/ (hash.rs 12023b83, lib.rs c5267090,
  fxmss.rs 70de6a36, stateless.rs 54200a89, wots.rs 3b0d213e, properties.rs 1aa0c404,
  upstream_vectors.rs 18214c4b, README.md cb6583e8), plus top-level workspace tests
  (tests/p2mr_vectors.rs 56decfc1, tests/data/p2mr_hybrid_secp256k1_vectors.json 8edc9662,
  tests/shrincs.rs 94b3afda, tests/p2mr.rs 20a45da6, tests/shrincs_regtest.rs 95bd759b,
  tests/p2mr_regtest.rs 7468687e, src/shrincs/state.rs f9e0144a) and PIN-R4-bip
  (bip-XXXX.md 1269d9fa, bip-XXXX/impl/shrincs.py 414ed01c). Enumerated every #[test],
  Structure::balanced/unbalanced call, and sign/verify call to derive the maximum positive
  leaf_index (22 in upstream_vectors.rs L81; 15 in properties.rs L61-70; 1 in p2mr_vectors.rs).
  Executed offline clean-room Python script findings/FND-333318/evidence/verify_leaf_bytes_kats.py
  confirming mutant equivalence for all leaf_index in 0..=255 and computing reference KAT
  digests for h_msg_sf and prf_msg_sf at leaf_index 0, 256, 0x0102030405060708, and u64::MAX.
evidence_receipts:
  - claim: "leaf_bytes (hash.rs L180-185) is private, called only by h_msg_sf (L196) and prf_msg_sf (L264), and crates/shrincs/src/ contains zero #[cfg(test)] unit tests."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Static reading of all five pinned source files under crates/shrincs/src/ at commit 88a2202a; no Rust code was compiled or executed."
  - claim: "upstream_vectors.rs (L74-114) and properties.rs (L20-226) never call internals::h_msg_sf or prf_msg_sf directly and reach leaf_index at most 22 and 15 respectively in positive signing/verification tests."
    pin_index: 2
    method: "source"
    result: "supports"
    limitations: "Static census of crates/shrincs/tests/, README doctest, and workspace tests listed in evidence; properties.rs L214-225 random-garbage verify calls only assert rejection."
  - claim: "8-bit/32-bit truncation and upper-7-byte LE mutants match big-endian on all leaf_index in 0..=255, while 0x0102030405060708 distinguishes all permutations and truncations; clean-room KATs for h_msg_sf and prf_msg_sf match bip-XXXX/impl/shrincs.py."
    pin_index: 5
    method: "runner"
    result: "supports"
    limitations: "Executed offline in Python stdlib hashlib/hmac against the normative specification formulas; does not compile or execute the pinned Rust crate."
    evidence_path: "findings/FND-333318/evidence/verify_leaf_bytes_kats.py"
finder_confidence: 0.95
prior_art: >-
  Checked work-packet knowledge_context, MCP context_pack, topic_synthesis, duplicate_check
  (duplicate=false, nearest GRV-165057 at 0.381 and FND-175305 at 0.316), and CON-prior-art-*
  nodes including CON-prior-art-test-vectors-todo (upstream SHRINCS.md lists comprehensive
  per-algorithm test vectors as future work). GRV-137069, GRV-152693, and GRV-165057 verified
  that leaf_bytes implements 8-byte big-endian encoding without truncation, but did not audit
  whether the wallet test suite exercises bytes 1..8. FND-165745 reported the analogous gap for
  22-byte WOTS+C Adrs::pack serialization at u64::MAX (COD-net-wallet-adrs), not for the
  separate 9-byte leaf_bytes tag in h_msg_sf and prf_msg_sf. FND-175305 and GRV-168835 reported
  that no test signs a stateful signature with a 2- to 8-byte wire index header
  (leaf_index_size at leaf_depth >= 9 or >= 57); crucially, closing FND-175305 with unbalanced
  trees (e.g., unbalanced(9) or unbalanced(64)) still only produces leaf_index in {0, 1},
  leaving bytes 1..8 of leaf_bytes all zero. FND-183935 (empty/multi-part messages),
  FND-231798 (PRF third-block thresholds), and FND-233789 (equal-root matched-inner cross-path
  and all-zero leaf) cover orthogonal message-hash test gaps and do not cover multi-byte or
  full-range u64 leaf_index big-endian encoding in leaf_bytes.
pins:
  - pin: "PIN-R4-net-wallet"
    path: "crates/shrincs/src/hash.rs"
    blob: "12023b83558dad81d2de04f46b3ab829cfb35bd2"
    lines: "180-275"
    symbol: "private leaf_bytes and its sole callers h_msg_sf and prf_msg_sf"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/crates/shrincs/src/hash.rs#L180-L275"
  - pin: "PIN-R4-net-wallet"
    path: "crates/shrincs/src/lib.rs"
    blob: "c5267090cc03f4cbd3c64c1db4fcd3c5fb138258"
    lines: "47-54"
    symbol: "pub mod internals re-exporting hash items for conformance testing"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/crates/shrincs/src/lib.rs#L47-L54"
  - pin: "PIN-R4-net-wallet"
    path: "crates/shrincs/tests/upstream_vectors.rs"
    blob: "18214c4b60d3ba4dc7bd3828e59f9485129aad6c"
    lines: "74-114"
    symbol: "signatures_valid_csv_matches_upstream_fingerprint: stateful leaf_index values 1 and 22"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/crates/shrincs/tests/upstream_vectors.rs#L74-L114"
  - pin: "PIN-R4-net-wallet"
    path: "crates/shrincs/tests/properties.rs"
    blob: "1aa0c404bb13eb8275ace2b882eb8fafeabcef1a"
    lines: "47-101"
    symbol: "leaf_position(u64::MAX) without hashing; round_trip_all_counters max leaf_index 15"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/crates/shrincs/tests/properties.rs#L47-L101"
  - pin: "PIN-R4-net-wallet"
    path: "tests/p2mr_vectors.rs"
    blob: "56decfc13a80948afb3e2e1c296dad4d4510f785"
    lines: "226-269"
    symbol: "hybrid P2MR vectors signing unbalanced(8) counters 0..3 (leaf_index 1)"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/tests/p2mr_vectors.rs#L226-L269"
  - pin: "PIN-R4-bip"
    path: "bip-XXXX/impl/shrincs.py"
    blob: "414ed01cf03ab909cc4c3e1e248b890a33d9b04b"
    lines: "535-606"
    symbol: "H_msg_sf and PRF_msg_sf normative 9-byte big-endian leaf encoding"
    permalink: "https://github.com/SHRINCS/bips/blob/7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de/bip-XXXX/impl/shrincs.py#L535-L606"
links:
  - type: "about"
    target: "COD-net-wallet-message-hashes"
  - type: "cites"
    target: "FND-231798"
    note: "Prior accepted vector-gap on the same message-hash module covering PRF block boundaries; this finding covers the orthogonal leaf_bytes multi-byte u64 index coverage gap."
  - type: "cites"
    target: "FND-165745"
    note: "Analogous accepted vector-gap for 22-byte WOTS+C Adrs::pack at u64::MAX; this finding audits the separate 9-byte leaf_bytes tag in h_msg_sf and prf_msg_sf."
  - type: "cites"
    target: "FND-175305"
    note: "Covers 2- to 8-byte wire signature index headers; closing it with unbalanced trees still yields leaf_index in {0, 1}, leaving leaf_bytes upper bytes 1..8 untested."
  - type: "cites"
    target: "FND-183935"
    note: "Covers empty and multi-part message KATs for the four message functions; does not address multi-byte or full-range u64 leaf_index encoding in leaf_bytes."
  - type: "cites"
    target: "FND-233789"
    note: "Covers matched-inner-digest cross-path separation and the all-zero leaf (0, 0); does not address non-zero upper bytes of leaf_index."
  - type: "cites"
    target: "GRV-168835"
    note: "Established that no signing test reaches leaf_depth >= 57 for wire index headers; this finding extends the census to the untested upper 7 bytes of leaf_bytes."
  - type: "cites"
    target: "GRV-137069"
    note: "Confirmed leaf_bytes implements leaf_index.to_be_bytes() without defect; this finding audits test coverage of that encoding across the u64 range."
  - type: "cites"
    target: "CON-prior-art-test-vectors-todo"
    note: "Upstream SHRINCS.md lists comprehensive per-algorithm test vectors as future work."
follow_ups: []
---

## What the text says

In `crates/shrincs/src/hash.rs` (lines 180–185), `leaf_bytes` builds a nine-byte tag with `leaf_height` at byte 0 and `leaf_index.to_be_bytes()` at bytes 1 to 8, matching `H_msg_sf` and `PRF_msg_sf` in `bip-XXXX.md` (lines 1128 and 1208). Both `h_msg_sf` and `prf_msg_sf` are re-exported through `pub mod internals` in `crates/shrincs/src/lib.rs` (lines 48–54) for conformance testing.

## The issue

This is about the `bdk_shrincs` wallet crate tests in `shrincsnet/bdk-dev`, not the SHRINCS scheme itself. `leaf_bytes` is private and has no inline unit test, and no test in the crate or workspace calls `h_msg_sf` or `prf_msg_sf` directly. Every positive signing or verification test in the repository reaches a `leaf_index` of at most 22 (`crates/shrincs/tests/upstream_vectors.rs`, line 81), so the upper seven bytes of the encoded index are always zero.

## Does it matter

The production code matches the specification today, and existing known-answer tests at indices 1 and 22 catch a full little-endian reversal. However, any eight-bit or thirty-two-bit narrowing or upper-byte reordering across bytes 1 to 7 would pass the entire test suite, and end-to-end signing cannot reach deep balanced indices such as `u64::MAX`.

## What would fix it

Add direct unit or known-answer tests on `leaf_bytes`, `internals::h_msg_sf`, and `internals::prf_msg_sf` covering `leaf_index` values `0`, `256`, an eight-distinct-byte index such as `0x0102030405060708`, and `u64::MAX`.

## Words I introduce

"Known-answer test": a test that compares a function's output bytes against fixed values derived independently from the specification.

## Detailed technical analysis

### 1. Answer to ASK-032945

**No.** At `shrincsnet/bdk-dev` commit `88a2202a87c4cce92db474c5c0c4997ada2d4cab` (`PIN-R4-net-wallet`), there is no test that verifies `leaf_bytes` big-endian encoding across the full `u64` range — or for any `leaf_index >= 256`.

### 2. Visibility and call-site structure

In `crates/shrincs/src/hash.rs` (blob `12023b83558dad81d2de04f46b3ab829cfb35bd2`, 321 lines):

- `fn leaf_bytes(leaf_height: u8, leaf_index: u64) -> [u8; 9]` (`L180-185`) sets `leaf[0] = leaf_height` and copies `leaf_index.to_be_bytes()` into `leaf[1..9]`. It is private, so even `pub mod internals { pub use crate::hash::*; }` (`crates/shrincs/src/lib.rs` `L48-54`) does not expose it to integration tests.
- None of the five source files under `crates/shrincs/src/` (`hash.rs`, `lib.rs`, `fxmss.rs`, `stateless.rs`, `wots.rs`) contains a `#[cfg(test)]` module, so no unit test calls `leaf_bytes`.
- Its only two callers are `pub fn h_msg_sf` (`hash.rs` `L188-212`, calling `leaf_bytes` at `L196` and feeding `&leaf` into both SHA-256 passes at `L201` and `L210`) and `pub fn prf_msg_sf` (`hash.rs` `L255-275`, calling `leaf_bytes` at `L264` and feeding `&leaf` into HMAC-SHA256 at `L267`).
- Both `h_msg_sf` and `prf_msg_sf` are re-exported via `bdk_shrincs::internals` (`lib.rs` `L48-54`, documented as `"for conformance testing only"`), yet zero test files in the repository import `internals` or call `h_msg_sf` or `prf_msg_sf` directly.

### 3. Complete repository test census of `leaf_index` values

| Test file (verified blob) | Structures & counters signed/verified | `leaf_index` values passed to `leaf_bytes` | Bytes `leaf[1..8]` | Reference-pinned? |
|---|---|---|---|---|
| `crates/shrincs/tests/upstream_vectors.rs` (`18214c4b`, `L74-114`) | `UXMSS_6` at `Some(0)`, `Some(2)`; `BXMSS_5` at `Some(22)`; `UXMSS_6` at `None` (stateless) | `{1, 22}` | all `0x00` | Yes (SHA-256 CSV fingerprint) |
| `crates/shrincs/tests/properties.rs` (`1aa0c404`, `L54-226`) | `unbalanced(0/1/2/3/6)`, `balanced(0/1/3/4)` across valid counters | `0..=15` | all `0x00` | No (self-consistent round trips; `L214-225` garbage only asserts `!verify`) |
| `crates/shrincs/README.md` doctest (`cb6583e8`, `L16-33`, via `lib.rs` `L676-678`) | `unbalanced(8)` at `Some(0)` and `None` | `{1}` | all `0x00` | No (round trip) |
| `tests/p2mr_vectors.rs` (`56decfc1`) + `p2mr_hybrid_secp256k1_vectors.json` (`8edc9662`) | `shrincs_structure = "0008"` (`unbalanced(8)`), `shrincs_state_ctr` in `{0, 1, 2, 3}` | `{1}` | all `0x00` | Yes (exact signature bytes) |
| `tests/shrincs.rs` (`94b3afda`) | `unbalanced(2/4/8)`, `balanced(4)` (counter 0) | `{0, 1}` | all `0x00` | No |
| `tests/p2mr.rs` (`20a45da6`) | `unbalanced(8)` | `{0, 1}` | all `0x00` | No |
| `tests/shrincs_regtest.rs` (`95bd759b`) | `unbalanced(4)`, `balanced(5)` (2 spends: counters 0, 1) | `{0, 1}` | all `0x00` | No |
| `tests/p2mr_regtest.rs` (`7468687e`) | `unbalanced(8)` | `{0, 1}` | all `0x00` | No |

Non-signing tests touch `u64::MAX` only in `crates/shrincs/tests/properties.rs` `L47-50` (`Structure::balanced(64).unwrap().leaf_position(u64::MAX) == Some((u64::MAX, 191))`) and `src/shrincs/state.rs` `L403-416` (`KeyState` exhaustion at `u64::MAX`); neither calls `sign`, `verify`, `h_msg_sf`, `prf_msg_sf`, or `leaf_bytes`. `keygen_csv_matches_upstream_fingerprint` (`upstream_vectors.rs` `L39-71`) never signs.

### 4. What existing tests catch versus miss

- **Caught today:** Replacing `leaf_index.to_be_bytes()` with `leaf_index.to_le_bytes()` moves the non-zero byte from `leaf[8]` to `leaf[1]` at `leaf_index = 1` and `leaf_index = 22`, so `signatures_valid_csv_matches_upstream_fingerprint` and `tests/p2mr_vectors.rs` catch a full 8-byte endianness swap.
- **Missed today:** Because `leaf[1..8]` is identically `[0u8; 7]` across every positive test in the repository (`leaf_index <= 22 < 256`), every mutation that agrees with big-endian on `0..=255` passes the entire suite undetected, including:
  - 8-bit truncation (`leaf[8] = leaf_index as u8`, zeroing `leaf[1..8]`);
  - 16-bit or 32-bit truncation (`leaf[5..9] = (leaf_index as u32).to_be_bytes()`, zeroing `leaf[1..5]`);
  - upper-7-byte little-endian ordering or any byte permutation within `leaf[1..8]`.
- **Why end-to-end signing tests cannot close this gap:**
  - Unbalanced trees (`Shape::Unbalanced`, `lib.rs` `L232-239`) only ever yield `leaf_index` in `{0, 1}`, even at depth 64 or 255 — so adding deep unbalanced signing tests (as proposed in `FND-175305`) leaves `leaf[1..8]` all zero.
  - Balanced trees (`Shape::Balanced`) are refused by `sign` above `DEFAULT_MAX_LEAVES = 1 << 16` (`lib.rs` `L82`, `L484-489`, `L598`), and at depth 64 `leaf_count()` returns `None` (`lib.rs` `L218`), so `check_tree_size` refuses signing under any limit; moreover, computing `2^32` or `2^64` WOTS+C leaves in an end-to-end signing test is computationally infeasible.
  - Direct unit tests on `leaf_bytes` and/or direct known-answer tests calling `internals::h_msg_sf` and `internals::prf_msg_sf` execute in `O(1)` time for any `u64` value.

### 5. Clean-room known-answer test vectors

Computed offline in `findings/FND-333318/evidence/verify_leaf_bytes_kats.py` using Python stdlib `hashlib`/`hmac` matching `bip-XXXX/impl/shrincs.py` `L39-46`, `L535-561`, and `L583-606` (fixed inputs: `r = 00..0f`, `sk_prf = 10..1f`, `pk_seed = 20..2f`, `sf_root = 30..3f`, `leaf_height = 191` (`0xbf`, the height of a balanced depth-64 leaf), `parts = &[&[0x00, 0x00], b"leaf-be-test"]`):

| Case | `leaf_index` | 9-byte `leaf_bytes(191, idx)` | Expected `h_msg_sf` (32 B) | Expected `prf_msg_sf` (16 B) |
|---|---|---|---|---|
| Zero | `0x0000000000000000` | `bf0000000000000000` | `063578efe1ff1d6783ee7e6647439377a99d71765a6a191076e4dc9f0c88c2f5` | `9fc4ae0ec961c6c0abd31e7af0fdb441` |
| Byte 7 carry (`256`) | `0x0000000000000100` | `bf0000000000000100` | `d792bd9cdf2bfad66387ffc235fefb11b9b2a6dff345aad1c494ca1d28784d99` | `a21982b5c7f5edf9b197552006f4cfa1` |
| Distinct 8 bytes | `0x0102030405060708` | `bf0102030405060708` | `4e1b7f7967e87415fe91bc3ba8cbd2f4c93ded0fe87ef01c02cab19be41a3746` | `852167c7eff0508a8b17ed1584e364fe` |
| `u64::MAX` | `0xffffffffffffffff` | `bfffffffffffffffff` | `b3b666676c229fe476af45e04648d919c5e3ec58663bec6eb71bb6470cd2c7f2` | `bd5778d5a7dc6f600a42e439fdc11d81` |

Because `0x0102030405060708` assigns eight distinct non-zero byte values to `leaf[1..9]`, pinning its `h_msg_sf` and `prf_msg_sf` outputs distinguishes all `8! - 1 = 40319` non-identity byte permutations and every narrowing truncation in a single test case.

## Attribution

> `shrincsnet/bdk-dev` at commit `88a2202a87c4cce92db474c5c0c4997ada2d4cab`, `crates/shrincs/src/hash.rs` lines 180–275, `crates/shrincs/src/lib.rs` lines 47–54, `crates/shrincs/tests/upstream_vectors.rs` lines 74–114, `crates/shrincs/tests/properties.rs` lines 47–101, and `tests/p2mr_vectors.rs` lines 226–269, https://github.com/shrincsnet/bdk-dev/tree/88a2202a87c4cce92db474c5c0c4997ada2d4cab. Licence not asserted by GitHub. Not copied into this repository.
