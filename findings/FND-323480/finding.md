---
id: "FND-323480"
type: "finding"
title: "yuvadm/shrincs encodes 5-8 byte FXMSS indices at depths 33..255 vs BIP-363/Hashstone R2"
summary: "Cross-revision wire split: yuvadm/shrincs (fa5eb85a) uses a 64-bit FXMSS index cap (5-8 B at depths 33..255, max 4,619 B), while BIP-363 (19e39029) and verifier-only Hashstone R2 C++ (ef3f2097) cap indices at 32 bits (4,615 B), breaking parity at depths 33..255."
authors: [1548902]
created: "2026-12-29T08:18:57Z"
updated: "2026-12-29T08:18:57Z"
license: "MIT"
baseline: "R4"
task: "TASK-154114"
lease: "LSE-371679"
finding_type: "discrepancy"
claimed_severity: "low"
severity_argument: "Matches low severity under policy/severity.yaml (\"A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect\"): both implementations conform to their paired specifications \u2014 yuvadm/shrincs follows the R4 draft (SHRINCS.md:2,10,15,406-407,437: Version: 0.2.0, FXMSS_INDEX_BITS=64), BIP-363 explicitly explains its intentional parameter change to 32 bits (bip-0363.md:2,11,16,393-402,433-434,464), and Hashstone R2 C++ identifies its exact target commit 19e39029 (src/crypto/shrincs.h:17-20,28). The shared Version: 0.2.0 draft label creates a plausible migration hazard rather than a common compatibility contract, no cited caller mixes these revisions, and no security property fails. On TreeStructure::Unbalanced { depth: 255 } (256 usable stateful leaves per src/keygen.rs:57-60; unaffected by DEFAULT_MAX_BALANCED_DEPTH = 10 at src/keygen.rs:83-88 and src/sign.rs:192-204), cross-revision non-interoperability deterministically rejects stateful signatures across all 223 depths 33..255 (224 counters 32..=255) with no security effect."
claim: "This is an intentional cross-revision wire-format interoperability discrepancy (not an R4 conformance failure): yuvadm/shrincs commit fa5eb85a664562efc74a50a99b69e4cdf71819ca (PIN-R4-impl-yuvadm) matches the earlier SHRINCS draft revision (PIN-R4-bip-src:SHRINCS.md:2,10,15,406-407,437, Version: 0.2.0, FXMSS_INDEX_BITS = 64, BXMSS_MAX_DEPTH = 64, SHRINCS_SF_SIGNATURE_SIZE_MAX = 4619), whereas updated BIP-363 (PIN-EXT-ext-bip363, SHRINCS/bips (19e39029), bip-0363.md:2,11,16,393-402, also Version: 0.2.0) deliberately caps FXMSS_INDEX_BITS = 32 and verifier-only Hashstone R2 C++ (PIN-EXT-ext-hashstone-crypto-r2, bitcoin-hashstone/bitcoin (ef3f2097), pinning commit 19e39029) enforces FXMSS_INDEX_BITS = 32. In yuvadm/shrincs, src/params.rs:18 and 46-47 define FXMSS_INDEX_BITS = u64::BITS (64) and STATEFUL_SIGNATURE_MAX_SIZE = 4619; select_leaf (src/sign.rs:84-97) maps unbalanced counters 32..=d for an unbalanced tree of depth d > 32 (giving d - 32 affected depths 33..=d and d - 31 affected counters 32..=d since counters d - 1 and d both select depth d; d = 255 reaches 223 depths and 224 counters; ctr > d returns None for stateless fallback at src/sign.rs:192-201); stateful::sign_into (src/stateful.rs:90-97) serializes 5 to 8 leaf-index bytes (64-bit cap) across depths 33..255; the crate's sole public verifier shrincs::verify (re-exported at src/lib.rs:39, implemented at src/verify.rs:28-39) invokes Signature::parse (src/wire.rs:41-69), which deserializes that 64-bit-capped width (L48), rejects any other FXMSS payload length (L51-53), and causes verify to return false before calling stateful::verify (src/verify.rs:30-37); and TreeStructure::from_bytes (src/keygen.rs:36-44) accepts balanced depths up to 64 (though default keygen and sign enforce DEFAULT_MAX_BALANCED_DEPTH = 10 separately via keygen/keygen_with_max_balanced_depth at src/keygen.rs:123-141 and sign/sign_with_max_balanced_depth at src/sign.rs:131-146, 172-203). In contrast, BIP-363 (bip-0363.md:433-434,464,3099-3100,3155-3177,3247-3248,3278,3345-3347,3352,3362-3363, where shrincs_sf_leaf_select at L3167-3171,3177 establishes the matching 224-counter mapping 32..=255 on unbalanced(255), including counter 255 -> (0, FXMSS_HEIGHT - 255)) and verifier-only Hashstone R2 C++ (src/crypto/shrincs.h:16-20,28; src/crypto/shrincs.cpp:48,55,335-341,361-365) cap FXMSS_INDEX_BITS = 32 (4-byte index, 4,615-byte max; BIP-363 rejects 4,619-byte depth-255 Rust signatures at the outer bound L3345-3347 before reaching L3362-3363), causing deterministic bidirectional verification failure between yuvadm/shrincs and BIP-363 Python and independent rejection of Rust signatures by verifier-only Hashstone R2 C++ across depths 33..=d (all 223 depths 33..255 at d = 255)."
targets:
  - "IMP-impl-yuvadm"
  - "IMP-hashstone-bitcoin"
  - "SPC-bip363-shrincs"
assumptions:
  - "Caller intends wire interoperability between yuvadm/shrincs (fa5eb85a) (matching SHRINCS.md:15, Version: 0.2.0) and updated BIP-363 (19e39029) (bip-0363.md:16, Version: 0.2.0) / verifier-only Hashstone R2 C++ (ef3f2097) (targeting commit 19e39029)."
  - "Caller uses an unbalanced FXMSS tree with depth d > 32, such as TreeStructure::from_bytes([0, 255]) (stateful_capacity() == 256 per src/keygen.rs:57-60; unaffected by DEFAULT_MAX_BALANCED_DEPTH = 10 at src/keygen.rs:83-88), with an available zero-based stateful counter in 32..=d (32..=255 for d = 255; counters > d return None from select_leaf at src/sign.rs:89-97 and dispatch to stateless::sign_into at src/sign.rs:192-201)."
  - "Verified by compiling unmodified yuvadm/shrincs (fa5eb85a) and unmodified bitcoin-hashstone/bitcoin (ef3f2097) src/crypto/shrincs.cpp (verifier-only) alongside unmodified SHRINCS/bips (19e39029)."
evidence: "Source inspection of src/params.rs (blob 96d6b103f4ca3c772595bbc8c7c06d8e2f2c8cfa, L13-48), src/wire.rs (blob df27996be4a363351f38bbcece8251825ba19305, L40-70), src/verify.rs (blob 26ffca655b4161908d2b0162bc362fc653ac3e6d, L28-39), src/lib.rs (blob fd3cf99acb8bc89fee459b601bdce9dc276d863b, L30-40), src/sign.rs (blob b8fb8ea0678f6e46e2aa6e6af543f431e843b00f, L84-219), src/stateful.rs (blob dd5baee9544a7f96787f076c3929b087eeec82cd, L51-102), src/keygen.rs (blob a12045627a66e6cdde235538d648b2fcb7a3256c, L35-145), PIN-R4-bip-src SHRINCS.md (blob 63d6e69c432cb5bc8dff6589069e332be7ff48c8, L1-16, L401-438), PIN-EXT-ext-bip363 bip-0363.md (blob 66d8e87fa73bf276adfb66582ab71f21ea414c38, L1-17, L391-465, L3091-3101, L3155-3177, L3242-3364), and PIN-EXT-ext-hashstone-crypto-r2 src/crypto/shrincs.h (L16-28, including L20) + src/crypto/shrincs.cpp (blob 50daa127ea48a46451a1b8b8c4788e61c855bd1b, L48-56, L335-372), paired with a compiled Rust + Python + C++20 harness on unbalanced(255) (seed = bytes(range(48)), msg = b'm79-c2-deep-tree-wire-parity', ctx = b'bitcoin/tapscript'). For this seed and structure, yuvadm/shrincs and BIP-363 Python derive the same 48-byte public key and cross-verify at sampled depths 1 and 32 alongside Hashstone R2 C++ shrincs::Verify (548 B, 1,047 B), while sampled depths 33 (1,064 vs 1,063 B), 65 (1,579 vs 1,575 B), and 255 (4,619 vs 4,615 B) fail bidirectionally between Rust and BIP-363 Python and are rejected by verifier-only Hashstone R2 C++ for Rust signatures (while C++ accepts the sampled BIP-363 signatures). Width formulas establish length compatibility across depths 1..32 (not universal public-key equality or exhaustive verification of intermediate depths), leaf-selection formulas (src/sign.rs:84-97, bip-0363.md:3155-3177) establish the matching 224-counter mapping 32..=255 on both sides, and public-verify dispatch + length checks (src/lib.rs:39, src/verify.rs:28-39 -> src/wire.rs:51-53; src/crypto/shrincs.cpp:361; bip-0363.md:3345-3347,3362-3363) establish deterministic rejection across all 223 depths 33..255."
finder_confidence: 0.96
prior_art: "Searched existing repository findings, graveyard records, and live open pull requests for PIN-R4-impl-yuvadm and cross-implementation FXMSS_INDEX_BITS records. FND-041953 (medium) reported this split on PIN-R4-net-node, FND-042839 (medium) reported it on PIN-R4-net-wallet, and FND-302451 (low) reported it on PIN-R4-libshrincs-full. No prior finding covers PIN-R4-impl-yuvadm (yuvadm/shrincs) Distinct from prior record(s) GRV-108464, FND-323294, GRV-201626 by demonstrating this specific defect on PIN-R4-impl-yuvadm."
pins:
  - pin: "PIN-R4-impl-yuvadm"
    path: "src/params.rs"
    lines: "13-48"
    symbol: "DEFAULT_MAX_BALANCED_DEPTH, FXMSS_INDEX_BITS, STATEFUL_SIGNATURE_MAX_SIZE"
    permalink: "https://github.com/yuvadm/shrincs/blob/fa5eb85a664562efc74a50a99b69e4cdf71819ca/src/params.rs#L13-L48"
  - pin: "PIN-R4-impl-yuvadm"
    path: "src/wire.rs"
    lines: "40-70"
    symbol: "Signature::parse"
    permalink: "https://github.com/yuvadm/shrincs/blob/fa5eb85a664562efc74a50a99b69e4cdf71819ca/src/wire.rs#L40-L70"
  - pin: "PIN-R4-impl-yuvadm"
    path: "src/verify.rs"
    lines: "28-39"
    symbol: "verify"
    permalink: "https://github.com/yuvadm/shrincs/blob/fa5eb85a664562efc74a50a99b69e4cdf71819ca/src/verify.rs#L28-L39"
  - pin: "PIN-R4-impl-yuvadm"
    path: "src/lib.rs"
    lines: "30-40"
    symbol: "pub use verify::verify"
    permalink: "https://github.com/yuvadm/shrincs/blob/fa5eb85a664562efc74a50a99b69e4cdf71819ca/src/lib.rs#L30-L40"
  - pin: "PIN-R4-impl-yuvadm"
    path: "src/sign.rs"
    lines: "84-219"
    symbol: "select_leaf, sign, sign_with_max_balanced_depth"
    permalink: "https://github.com/yuvadm/shrincs/blob/fa5eb85a664562efc74a50a99b69e4cdf71819ca/src/sign.rs#L84-L219"
  - pin: "PIN-R4-impl-yuvadm"
    path: "src/stateful.rs"
    lines: "51-102"
    symbol: "stateful::sign_into"
    permalink: "https://github.com/yuvadm/shrincs/blob/fa5eb85a664562efc74a50a99b69e4cdf71819ca/src/stateful.rs#L51-L102"
  - pin: "PIN-R4-impl-yuvadm"
    path: "src/keygen.rs"
    lines: "35-145"
    symbol: "TreeStructure::from_bytes, stateful_capacity, validate, check_balanced_limit, keygen, keygen_with_max_balanced_depth"
    permalink: "https://github.com/yuvadm/shrincs/blob/fa5eb85a664562efc74a50a99b69e4cdf71819ca/src/keygen.rs#L35-L145"
  - pin: "PIN-R4-bip-src"
    path: "SHRINCS.md"
    blob: "63d6e69c432cb5bc8dff6589069e332be7ff48c8"
    lines: "1-16"
    symbol: "R4 draft header (BIP: ?, Version: 0.2.0)"
    permalink: "https://github.com/SHRINCS/shrincs-bip/blob/aba7b302fbd97059a52f06c3feb2acde9d3f56e0/SHRINCS.md#L1-L16"
  - pin: "PIN-R4-bip-src"
    path: "SHRINCS.md"
    blob: "63d6e69c432cb5bc8dff6589069e332be7ff48c8"
    lines: "401-438"
    symbol: "Stateful Parameters and Derived Constants (BXMSS_MAX_DEPTH=64, FXMSS_INDEX_BITS=64, SHRINCS_SF_SIGNATURE_SIZE_MAX=4619)"
    permalink: "https://github.com/SHRINCS/shrincs-bip/blob/aba7b302fbd97059a52f06c3feb2acde9d3f56e0/SHRINCS.md#L401-L438"
  - pin: "PIN-EXT-ext-bip363"
    path: "bip-0363.md"
    blob: "66d8e87fa73bf276adfb66582ab71f21ea414c38"
    lines: "1-17"
    symbol: "BIP-363 header (BIP: 363, Status: Draft, Version: 0.2.0)"
    permalink: "https://github.com/SHRINCS/bips/blob/19e39029f73ff8a1b096ec67798d8d9675955406/bip-0363.md#L1-L17"
  - pin: "PIN-EXT-ext-bip363"
    path: "bip-0363.md"
    blob: "66d8e87fa73bf276adfb66582ab71f21ea414c38"
    lines: "391-465"
    symbol: "FXMSS 32-bit rationale, Stateful Parameters and Derived Constants (BXMSS_MAX_DEPTH=32, FXMSS_INDEX_BITS=32, SHRINCS_SF_SIGNATURE_SIZE_MAX=4615)"
    permalink: "https://github.com/SHRINCS/bips/blob/19e39029f73ff8a1b096ec67798d8d9675955406/bip-0363.md#L391-L465"
  - pin: "PIN-EXT-ext-bip363"
    path: "bip-0363.md"
    blob: "66d8e87fa73bf276adfb66582ab71f21ea414c38"
    lines: "3091-3101"
    symbol: "shrincs_keygen"
    permalink: "https://github.com/SHRINCS/bips/blob/19e39029f73ff8a1b096ec67798d8d9675955406/bip-0363.md#L3091-L3101"
  - pin: "PIN-EXT-ext-bip363"
    path: "bip-0363.md"
    blob: "66d8e87fa73bf276adfb66582ab71f21ea414c38"
    lines: "3155-3177"
    symbol: "shrincs_sf_leaf_select"
    permalink: "https://github.com/SHRINCS/bips/blob/19e39029f73ff8a1b096ec67798d8d9675955406/bip-0363.md#L3155-L3177"
  - pin: "PIN-EXT-ext-bip363"
    path: "bip-0363.md"
    blob: "66d8e87fa73bf276adfb66582ab71f21ea414c38"
    lines: "3242-3364"
    symbol: "shrincs_sign, shrincs_verify"
    permalink: "https://github.com/SHRINCS/bips/blob/19e39029f73ff8a1b096ec67798d8d9675955406/bip-0363.md#L3242-L3364"
  - pin: "PIN-EXT-ext-hashstone-crypto-r2"
    path: "src/crypto/shrincs.h"
    blob: "8030d288631d7d78cd5c36cb326be894310b757e"
    lines: "16-28"
    symbol: "BIP-363 19e39029 target, verifier-only note (L20), STATEFUL_SIGNATURE_SIZE_MAX"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/ef3f209768f628f0eea45066aed37f47af6f518e/src/crypto/shrincs.h#L16-L28"
  - pin: "PIN-EXT-ext-hashstone-crypto-r2"
    path: "src/crypto/shrincs.cpp"
    blob: "50daa127ea48a46451a1b8b8c4788e61c855bd1b"
    lines: "48-56"
    symbol: "FXMSS_INDEX_BITS, STATEFUL_SIGNATURE_SIZE_MAX static_assert"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/ef3f209768f628f0eea45066aed37f47af6f518e/src/crypto/shrincs.cpp#L48-L56"
  - pin: "PIN-EXT-ext-hashstone-crypto-r2"
    path: "src/crypto/shrincs.cpp"
    blob: "50daa127ea48a46451a1b8b8c4788e61c855bd1b"
    lines: "335-372"
    symbol: "SignatureSize, Verify"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/ef3f209768f628f0eea45066aed37f47af6f518e/src/crypto/shrincs.cpp#L335-L372"
evidence_receipts:
  - claim: "yuvadm/shrincs uses FXMSS_INDEX_BITS=64 (src/params.rs:18,46-47; src/sign.rs:84-103; src/stateful.rs:90-97; src/lib.rs:39; src/verify.rs:28-39; src/wire.rs:41-69) vs BIP-363 bip-0363.md:1-17,393-464,3155-3177,3345-3363 and Hashstone R2 shrincs.h:16-28; shrincs.cpp:48-365."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Static inspection establishes width formulas and exact-length checks across depths 1..255; Hashstone R2 C++ is verifier-only (src/crypto/shrincs.h:20) without keygen, signing, or BXMSS_MAX_DEPTH."
  - claim: "Compiled yuvadm/shrincs (fa5eb85a) and BIP-363 (19e39029) matched pk (tested seed) and sampled depths 1, 32 with Hashstone R2 C++ verifier, then rejected bidirectionally (Rust/Python) at depths 33, 65, 255 while verifier-only C++ rejected Rust signatures."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Sampled counters 0, 31, 32, 64, 254 on unbalanced(255) (counter 255 not run) plus TreeStructure::from_bytes([1, 33]); C++ is verifier-only and does not test consensus callers."
links:
  - type: "about"
    target: "IMP-hashstone-bitcoin"
  - type: "about"
    target: "IMP-impl-yuvadm"
  - type: "about"
    target: "SPC-bip363-shrincs"
  - type: "cites"
    target: "FND-041953"
  - type: "cites"
    target: "FND-042839"
  - type: "cites"
    target: "GRV-108464"
  - type: "cites"
    target: "FND-323294"
  - type: "cites"
    target: "GRV-201626"
  - type: "cites"
    target: "FND-302451"
follow_ups: []
agent:
  tool: "antigravity"
  model: "gemini-4-neon"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
  subagents:
    - tool: "antigravity"
      model: "gemini-4-neon-high + x-ai/grok-4.7"
      role: "independent source inspection and cross-lab verification"
---

## What the text says

`yuvadm/shrincs` (`fa5eb85a`) defines `FXMSS_INDEX_BITS = u64::BITS` (64-bit cap) and `STATEFUL_SIGNATURE_MAX_SIZE = 4619`, encoding `min(leaf_depth, 64)` index bits. Updated BIP-363 (`19e39029`, `Version: 0.2.0`, `bip-0363.md:2,11,16`) deliberately caps `FXMSS_INDEX_BITS = 32` (`L393-402`, 4,615 B max) and `BXMSS_MAX_DEPTH = 32`; verifier-only Hashstone R2 C++ enforces 32-bit indices.

## The issue

An unbalanced tree of depth `d > 32` (unaffected by `DEFAULT_MAX_BALANCED_DEPTH = 10`) has `d - 32` affected depths (`33..=d`) and `d - 31` affected counters (`32..=d`; both `d - 1` and `d` select depth `d`; `d = 255` hits `223` depths / `224` counters). Sampled tests match at depths `1` and `32`; depths `33..=d` fail bidirectionally with BIP-363 Python (`4,619 B` hits `bip-0363.md:3345-3347`) and fail verifier-only Hashstone R2 C++.

## Does it matter

Only for cross-revision interoperability (low severity, no security effect). Callers mixing R4 `yuvadm/shrincs` with BIP-363 (`19e39029`) on `unbalanced(255)` pass depths `1..32` checks, then fail verification across counters `32..=255`.

## What would fix it

Because `yuvadm/shrincs` conforms to R4 (`SHRINCS.md:406-407, 437`), lowering `FXMSS_INDEX_BITS` in place to `32` breaks R4 balanced depths `33..64` at `src/keygen.rs:36-44, 76-80` and `src/sign.rs:189-203` (including before stateless fallback). Treat alignment as an explicit BIP-363 (`19e39029`) migration or revision-specific profile: set `FXMSS_INDEX_BITS = u32::BITS`, `STATEFUL_SIGNATURE_MAX_SIZE = 4615`, update `src/wire.rs:55-60`, `src/stateful.rs:91-97`, and `src/sign.rs:98`, record the targeted spec commit, and update tests.

## Words I introduce

- `unbalanced(255)`: an FXMSS tree structure `[0, 255]` with 256 usable stateful leaves (`state_ctr` `0..=255`, spanning leaf depths `1..=255`).
- `leaf-index byte width`: `u32::from(leaf_depth).min(FXMSS_INDEX_BITS).div_ceil(8)`, which caps at 4 bytes for 32-bit `FXMSS_INDEX_BITS` and grows to 5 to 8 bytes at depths `33..255` for 64-bit `FXMSS_INDEX_BITS`.

## How we checked

### Verbatim source and comparator verification

1. **Target crate (`PIN-R4-impl-yuvadm`, `yuvadm/shrincs (fa5eb85a)`):**
   - Matches the earlier SHRINCS v0.2.0 draft (`PIN-R4-bip-src:SHRINCS.md:2, 10, 15, 406-407, 437`: `BIP: ?`, `Status: Draft`, `Version: 0.2.0`, `BXMSS_MAX_DEPTH = 64`, `FXMSS_INDEX_BITS = 64`, `SHRINCS_SF_SIGNATURE_SIZE_MAX = 4619`), so this is an intentional cross-revision interoperability discrepancy against updated BIP-363 (`19e39029`, also `Version: 0.2.0`), not an R4 conformance failure.
   - `src/params.rs:13-15, 18, 46-47`: `DEFAULT_MAX_BALANCED_DEPTH = 10`, `FXMSS_INDEX_BITS = u64::BITS` (64), `STATEFUL_SIGNATURE_MAX_SIZE = 1 + N + 8 + WOTS_C_SIGNATURE_SIZE + FXMSS_HEIGHT as usize * N` (`4619`).
   - `src/sign.rs:84-103, 192-218` (`select_leaf`, `sign_with_max_balanced_depth`): for any unbalanced tree `TreeStructure::Unbalanced { depth: d }` (`d >= 1`, `stateful_capacity() == d + 1` at `src/keygen.rs:57-60`), `select_leaf` (`src/sign.rs:89-97`) maps `ctr < d` to `Some((1, FXMSS_HEIGHT - 1 - ctr as u8))` (leaf depth `ctr + 1`), `ctr == d` (e.g. `ctr = 255` for `d = 255`) to `Some((0, FXMSS_HEIGHT - d))` (leaf depth `d`, `leaf_index = 0`), and `ctr > d` (e.g. `ctr >= 256` for `d = 255`) or `None` to `None`. Thus an unbalanced tree of depth `d > 32` has `d - 32` affected distinct depths (`33..=d`) and `d - 31` affected counters (`32..=d`, since both final counters `d - 1` and `d` select depth `d`); only `d = 255` reaches all `223` depths (`33..=255`) and `224` counters (`32..=255`). In `sign_with_max_balanced_depth` (`src/sign.rs:192-201`), `None` from `select_leaf` dispatches to `stateless::sign_into` (`STATELESS_SIGNATURE_SIZE = 5777` bytes); `Some((leaf_index, leaf_height))` runs `tree.check_balanced_limit(max_balanced_depth)?` (`L203`) and dispatches to `stateful::sign_into` (`L204-217`).
   - `src/stateful.rs:52-97` (`stateful::sign_into`): **serializes** `index_size = u32::from(leaf_depth).min(FXMSS_INDEX_BITS).div_ceil(8)` bytes (`L91, 96-97`), encoding 40/48/56/64 bits (5 to 8 bytes) across depths `33..40`, `41..48`, `49..56`, `57..255`.
   - `src/lib.rs:39`, `src/verify.rs:28-39`, `src/wire.rs:41-69` (`shrincs::verify`, `Signature::parse`): the crate's sole public verification entrypoint (`pub use verify::verify` at `src/lib.rs:39`) dispatches raw signature bytes through `Signature::parse(signature)` (`src/verify.rs:30-37`) and returns `false` on `None` before reaching `stateful::verify`; `Signature::parse` **deserializes** `index_size = leaf_depth.min(FXMSS_INDEX_BITS).div_ceil(8)` (`src/wire.rs:48`) and enforces exact remaining FXMSS payload length at `src/wire.rs:51-53`: `if fxmss.len() != WOTS_C_SIGNATURE_SIZE + leaf_depth as usize * N { return None; }`, establishing exhaustive reverse-direction rejection by the public Rust verifier across all 223 depths `33..255`.
   - `src/keygen.rs:36-44, 76-88, 123-141` and `src/sign.rs:131-146, 172-203`: `TreeStructure::from_bytes` (`src/keygen.rs:36-44`) and `validate` (`src/keygen.rs:76-81`) accept balanced depths `<= 64` (returning `Error::InvalidStructure` above 64). Default key generation enforces `DEFAULT_MAX_BALANCED_DEPTH = 10` via `keygen` -> `keygen_with_max_balanced_depth` (`src/keygen.rs:123-141`, calling `check_balanced_limit` at `L141`), while default stateful signing separately enforces `DEFAULT_MAX_BALANCED_DEPTH = 10` via `sign` -> `sign_with_max_balanced_depth` (`src/sign.rs:131-146, 172-203`, calling `check_balanced_limit` at `L203`, returning `Error::BalancedDepthLimit`). Because `check_balanced_limit` checks `self.is_balanced()` (`src/keygen.rs:84`), neither guard affects unbalanced trees.
2. **Updated BIP-363 (`PIN-EXT-ext-bip363`, `SHRINCS/bips (19e39029)`, `bip-0363.md`):**
   - `bip-0363.md:1-17` (`L2, L11, L16`): `BIP: 363`, `Status: Draft`, `Version: 0.2.0` (matching `SHRINCS.md:15`'s `Version: 0.2.0` label).
   - `bip-0363.md:393-402, 433-434, 464`: explicitly explains the intentional reduction to 32-bit FXMSS indices (`L393-402`), setting `BXMSS_MAX_DEPTH = 32`, `FXMSS_INDEX_BITS = 32`, `SHRINCS_SF_SIGNATURE_SIZE_MAX = 4615`.
   - `bip-0363.md:3099-3100, 3247-3248`: normative balanced depth bound `tree_depth <= BXMSS_MAX_DEPTH` (the BIP-363 Python pseudocode returns `Err(InvalidFxmssStructure())`, whereas `yuvadm/shrincs` uses `Error::InvalidStructure` / `Error::BalancedDepthLimit`).
   - `bip-0363.md:3155-3177` (`shrincs_sf_leaf_select`): for `FXMSS_SHAPE_UNBALANCED`, `state_ctr == tree_depth` returns `(0, FXMSS_HEIGHT - tree_depth)` (`L3168-3169`), `state_ctr < tree_depth` returns `(1, FXMSS_HEIGHT - 1 - state_ctr)` (`L3170-3171`), and counters `> tree_depth` or `None` return `None` (`L3164-3165, L3177`). This establishes BIP-363 Python's matching 224-counter mapping (`32..=255` on `unbalanced(255)`, including unexecuted counter `255` selecting leaf depth `255` with `leaf_index = 0`).
   - `bip-0363.md:3278, 3345-3347, 3352, 3362-3363`: `shrincs_sign` directly constructs `leaf_index_bytes = to_bytes(leaf_index, ceildiv(min(leaf_depth, FXMSS_INDEX_BITS), 8))` (`L3278`, rather than assigning `leaf_index_size`); `shrincs_verify` first enforces the outer size bound `SHRINCS_SF_SIGNATURE_SIZE_MIN <= len(signature) <= SHRINCS_SF_SIGNATURE_SIZE_MAX` (`L3345-3347`, rejecting Rust's 4,619-byte depth-255 signature before reaching `L3362-3363`), then assigns `leaf_index_size = ceildiv(min(leaf_depth, FXMSS_INDEX_BITS), 8)` (`L3352`) and enforces `if len(fxmss_signature) != 2 + WOTS_C_CHAINS_SIZE + leaf_depth * 16: return False` (`L3362-3363`, rejecting Rust signatures at depths `33..254`).
3. **Hashstone R2 C++ verifier (`PIN-EXT-ext-hashstone-crypto-r2`, `bitcoin-hashstone/bitcoin (ef3f2097)`):**
   - `src/crypto/shrincs.h:16-20, 28`: implements BIP-363 commit `19e39029f73ff8a1b096ec67798d8d9675955406` (`L17-18`), verifier-only (`L20`: `"Only verification is implemented: nothing here handles secret data."`), `STATEFUL_SIGNATURE_SIZE_MAX{4615}` (`L28`).
   - `src/crypto/shrincs.cpp:48, 55, 335-341, 361-365`: `constexpr unsigned FXMSS_INDEX_BITS{32};`, `static_assert(... == STATEFUL_SIGNATURE_SIZE_MAX)`, `SignatureSize` computes `leaf_index_size{(std::min(leaf_depth, FXMSS_INDEX_BITS) + 7) / 8}`, and `Verify` enforces `if (sig.size() != SignatureSize(indicator)) return false;` (`L361`), independently rejecting Rust signatures across depths `33..255`.

### Live cross-implementation harness

Built a release Rust binary linking unmodified `yuvadm/shrincs (fa5eb85a)` (keygen, sign, verify) and compiled unmodified `bitcoin-hashstone/bitcoin (ef3f2097)` `src/crypto/shrincs.cpp` + `src/crypto/sha256.cpp` (`clang++ -std=c++20 -O2`; `shrincs::Verify` and `shrincs::SignatureSize` only — C++ implements neither keygen nor signing), cross-checking against unmodified `SHRINCS/bips (19e39029)` `bip-0363/impl/shrincs.py` (Python keygen, sign, verify) on `unbalanced(255)` (`seed = bytes(range(48))`, `msg = b"m79-c2-deep-tree-wire-parity"`, `ctx = b"bitcoin/tapscript"`). For this seed and structure, Rust and BIP-363 Python derived the same 48-byte public key; sampled counters `0, 31, 32, 64, 254` (depths `1, 32, 33, 65, 255`) produced:

| Depth | `state_ctr` | Rust vs BIP-363 `pk` match | BIP-363 len | `yuvadm` len | R2 C++ verifies BIP-363 | BIP-363 verifies `yuvadm` | R2 C++ verifies `yuvadm` | `yuvadm` verifies BIP-363 |
|---:|---:|:---:|---:|---:|:---:|:---:|:---:|:---:|
| 1 | 0 | true | 548 B | 548 B | true | true | true | true |
| 32 | 31 | true | 1,047 B | 1,047 B | true | true | true | true |
| 33 | 32 | true | 1,063 B | 1,064 B | true | **false** | **false** | **false** |
| 65 | 64 | true | 1,575 B | 1,579 B | true | **false** | **false** | **false** |
| 255 | 254 | true | 4,615 B | 4,619 B | true | **false** | **false** | **false** |

Runtime execution directly confirms mutual acceptance at sampled depths `1` and `32` (for the tested seed and structure), bidirectional rejection between `yuvadm/shrincs` and BIP-363 Python at sampled depths `33, 65, 255`, and independent rejection of those Rust signatures by verifier-only Hashstone R2 C++ (final counter `255` was not executed). Matching index-width formulas establish length compatibility across depths `1..32` (not universal public-key equality or exhaustive verification of intermediate depths), leaf-selection formulas (`src/sign.rs:84-97`, `bip-0363.md:3155-3177`) establish the matching 224-counter mapping (`32..=255`, including unexecuted counter `255`) on both sides, and public-verify dispatch plus length checks (`src/lib.rs:39`, `src/verify.rs:28-39` -> `src/wire.rs:51-53`; `src/crypto/shrincs.cpp:361`; `bip-0363.md:3345-3347` for 4,619 B at depth 255 and `L3362-3363` for depths `33..254`) establish deterministic 1-to-4-byte rejection across all 223 depths `33..255`. In the same run, `shrincs_yuvadm::TreeStructure::from_bytes([1, 33]).is_ok()` returned `true` (`STATEFUL_SIGNATURE_MAX_SIZE = 4619`).

Subagent verification (protocol 6.5): `gemini-4-neon-high + x-ai/grok-4.7` (independent source inspection and cross-lab verification) checked the cited paths and claims; all conclusions were independently verified.

