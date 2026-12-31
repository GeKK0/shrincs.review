---
id: "FND-323030"
type: "finding"
title: "AppliedPQC/shrincs-rs, yuvadm/shrincs, and bdk-hashcover release faulted top-layer WOTS-TW chains unchecked"
summary: "AppliedPQC/shrincs-rs, yuvadm/shrincs, and SatoshiPortal/bdk-hashcover return stateless signatures as Ok without verifying against sl_root. One short-walked layer-4 WOTS-TW chain (even 1 skipped step on c0) enables no-retry offline subtree forgery down to 33.78b median."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  guardrail_encountered: false
  protocol_version: "0.3.12"
  subagents: []
created: "2026-12-29"
updated: "2026-12-29"
license: "MIT"
baseline: "R4"
task: "TASK-995459"
lease: "LSE-371128"
pins:
  - pin: "PIN-R4-impl-appliedpqc"
    path: "src/lib.rs"
    lines: "298-312"
    symbol: "Shrincs::sign_with_limit (stateless branch)"
    permalink: "https://github.com/AppliedPQC/shrincs-rs/blob/e4b37e8c7536ae54f616f55d7e5f73970ad18918/src/lib.rs#L298-L312"
  - pin: "PIN-R4-impl-appliedpqc"
    path: "src/stateless.rs"
    lines: "77-99"
    symbol: "hypertree_sign"
    permalink: "https://github.com/AppliedPQC/shrincs-rs/blob/e4b37e8c7536ae54f616f55d7e5f73970ad18918/src/stateless.rs#L77-L99"
  - pin: "PIN-R4-impl-appliedpqc"
    path: "src/wots.rs"
    lines: "24-39"
    symbol: "chain"
    permalink: "https://github.com/AppliedPQC/shrincs-rs/blob/e4b37e8c7536ae54f616f55d7e5f73970ad18918/src/wots.rs#L24-L39"
  - pin: "PIN-R4-impl-appliedpqc"
    path: "src/wots.rs"
    lines: "167-177"
    symbol: "wots_tw_message_to_indexes"
    permalink: "https://github.com/AppliedPQC/shrincs-rs/blob/e4b37e8c7536ae54f616f55d7e5f73970ad18918/src/wots.rs#L167-L177"
  - pin: "PIN-R4-impl-yuvadm"
    path: "src/sign.rs"
    lines: "172-201"
    symbol: "sign_with_max_balanced_depth (stateless branch)"
    permalink: "https://github.com/yuvadm/shrincs/blob/fa5eb85a664562efc74a50a99b69e4cdf71819ca/src/sign.rs#L172-L201"
  - pin: "PIN-R4-impl-yuvadm"
    path: "src/stateless.rs"
    lines: "114-161"
    symbol: "sign_into"
    permalink: "https://github.com/yuvadm/shrincs/blob/fa5eb85a664562efc74a50a99b69e4cdf71819ca/src/stateless.rs#L114-L161"
  - pin: "PIN-R4-impl-yuvadm"
    path: "src/stateless.rs"
    lines: "326-363"
    symbol: "wots_tw_digits, wots_tw_sign_into"
    permalink: "https://github.com/yuvadm/shrincs/blob/fa5eb85a664562efc74a50a99b69e4cdf71819ca/src/stateless.rs#L326-L363"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "crates/shrincs/src/lib.rs"
    blob: "1a254b48903249262a0626039f0dc5ef31979941"
    lines: "553-604"
    symbol: "sign, sign_with_limit"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/crates/shrincs/src/lib.rs#L553-L604"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "crates/shrincs/src/stateless.rs"
    blob: "54200a8982b0dfc4144072e2091a06c1ded0d79d"
    lines: "44-62"
    symbol: "xmss_sign"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/crates/shrincs/src/stateless.rs#L44-L62"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "crates/shrincs/src/stateless.rs"
    blob: "54200a8982b0dfc4144072e2091a06c1ded0d79d"
    lines: "89-103"
    symbol: "hypertree_sign"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/crates/shrincs/src/stateless.rs#L89-L103"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "crates/shrincs/src/wots.rs"
    blob: "3b0d213eefd015cb38d0e433f6d4969aacf0a25b"
    lines: "71-92"
    symbol: "wots_tw_sign"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/crates/shrincs/src/wots.rs#L71-L92"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "src/shrincs/signer.rs"
    blob: "ddd13dd77816c4d6c32c3c3f2e3673d2ff87fc94"
    lines: "168-199"
    symbol: "ShrincsSigner::sign_message"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/shrincs/signer.rs#L168-L199"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "src/p2mr/mod.rs"
    blob: "c96086275f1d1e0e6af53d17aea50c12005951c6"
    lines: "297-321"
    symbol: "sign_matching_keys"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/p2mr/mod.rs#L297-L321"
links:
  - type: "about"
    target: "IMP-impl-appliedpqc"
  - type: "about"
    target: "IMP-impl-yuvadm"
  - type: "about"
    target: "IMP-bdk-hashcover"
  - type: "about"
    target: "COD-apqc-fors-slh-dsa"
  - type: "about"
    target: "COD-yuvadm-sign"
  - type: "about"
    target: "COD-bdk-hashcover-p2mr-sign"
  - type: "about"
    target: "CON-wots-tw"
  - type: "cites"
    target: "FND-034017"
  - type: "cites"
    target: "FND-001258"
  - type: "cites"
    target: "FND-184084"
  - type: "cites"
    target: "FND-198599"
  - type: "cites"
    target: "FND-011770"
  - type: "cites"
    target: "GRV-087031"
  - type: "cites"
    target: "GRV-169944"
  - type: "cites"
    target: "GRV-000096"
targets: ["IMP-impl-appliedpqc", "IMP-impl-yuvadm", "IMP-bdk-hashcover", "COD-apqc-fors-slh-dsa", "COD-yuvadm-sign", "COD-bdk-hashcover-p2mr-sign", "CON-wots-tw"]
finding_type: "impl-bug"
claim: "Across three pinned Family A Rust SHRINCS implementations — AppliedPQC/shrincs-rs (commit e4b37e8c7536ae54f616f55d7e5f73970ad18918, src/lib.rs L298-312, src/stateless.rs L77-99, src/wots.rs L24-39, L117-133, L167-177, L220-227), yuvadm/shrincs (commit fa5eb85a664562efc74a50a99b69e4cdf71819ca, src/sign.rs L124-146, L172-201, src/stateless.rs L114-161, L286-307, L326-363, src/tweak.rs L21-32), and SatoshiPortal/bdk-hashcover (commit 30a15c6995f0318682f0fbda78baf60ad2d5305c, crates/shrincs/src/lib.rs L553-604, crates/shrincs/src/stateless.rs L44-62, L89-103, L223-246 sharing blob 54200a8982b0dfc4144072e2091a06c1ded0d79d, crates/shrincs/src/wots.rs L28-35, L71-92, src/shrincs/signer.rs L168-199, src/p2mr/mod.rs L297-321, L398-412) — stateless hypertree signing returns Ok (or inserts the unchecked signature into a P2MR PSBT at src/p2mr/mod.rs L297-321) without verifying the finished signature or comparing the reconstructed top-layer (d - 1 = 4) XMSS root against sl_root (yuvadm/shrincs already holds sl_root at src/stateless.rs L119, computes the final layer-4 node = xmss_root(...) at L156, and discards it). Under Family A stateless parameters (w = 16, len1 = 32, len2 = 3, d = 5, h' = 9), a single transient fault shortening one top-layer WOTS-TW chain enables no-retry, single-signature, arbitrary-message offline forgery that breaks hedged opt_rand: skipping just 1 hash step on checksum chain c0 (1 -> 0, occurring on 27.6944% of roots theoretically / 27.2% in 1,000 SHA-256 samples) collapses offline forgery cost from 128 bits to median 33.78 bits (min 25.31b, p10 28.90b), and shortening c1 -> 0 (83.6% of roots) drops median cost to 43.86 bits (min 34.59b). Distinct from FND-034017, FND-001258, FND-184084/FND-198599, GRV-087031, GRV-169944, and GRV-000096."
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect.') and matches decided precedents FND-034017 (low, valid-narrower), FND-185385 (low, valid), and FND-198599 (low, valid). Although a single skipped hash step on checksum chain c0 (1 -> 0, 27.6944% of roots) collapses arbitrary-message offline forgery to median 33.78 bits with zero retry and breaks hedged opt_rand, triggering requires a local transient computation fault on hardware none of the three pins claims to harden against faults, and fault-free signing retains full 128-bit security."
assumptions:
  - "Read-only static audit of AppliedPQC/shrincs-rs (e4b37e8c7536), yuvadm/shrincs (fa5eb85a6645), and SatoshiPortal/bdk-hashcover (30a15c6995f0) paired with standalone stdlib Python 3 DP and SHA-256 verification scripts (no upstream Rust code compiled or executed)."
  - "A single transient computation fault shortens one WOTS-TW chain walk at top hypertree layer d - 1 = 4 during stateless signing, and the resulting faulted signature is released to an observer."
evidence: "Standalone stdlib Python 3 script (evidence/repro.py) and exact stdout log (evidence/repro.log) reproducing: (1) full-parameter (w=16, len1=32, len2=3) exact DP cross-checked against small-parameter brute force, theoretical P(c0==1)=27.6944%, unfaulted control count==1 (128.00b), and 1,000 SHA-256 roots (c0: 1->0 med 33.78b, min 25.31b; c1->0 med 43.86b); (2) a full 35-chain c0: 1->0 secret-free forwarding witness reproducing wots_pk (True); and (3) an end-to-end miniature d=5 SHA-256 hypertree grafting model forging arbitrary messages M2 and M3 passing slh_dsa_verify == True in 265 hashes with zero retry."
evidence_receipts:
  - claim: "AppliedPQC/shrincs-rs (src/lib.rs L298-312, src/stateless.rs L77-99) skips xmss_pubkey_from_sig when j == p.d - 1 and returns Ok(out) without checking sl_root; yuvadm/shrincs (src/stateless.rs L119, L156) already holds sl_root, computes final layer-4 node = xmss_root(...), and discards it."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "Verified directly against pinned source blobs at commits e4b37e8c7536 and fa5eb85a6645 (blob SHAs confirmed via git hash-object); upstream Rust crates were not compiled."
  - claim: "SatoshiPortal/bdk-hashcover (crates/shrincs/src/lib.rs L553-604, stateless.rs L44-103 blob 54200a89, src/shrincs/signer.rs L168-199, src/p2mr/mod.rs L297-321) derives layer roots from xmss_leaves independently of wots_tw_sign and inserts unchecked stateless signatures into P2MR PSBTs."
    pin_index: 8
    method: "source"
    result: "supports"
    limitations: "Verified directly against pinned source blobs at commit 30a15c6995f0 (blob SHAs confirmed via git hash-object); upstream Rust workspace was not compiled."
  - claim: "Exact DP over full Family A WOTS-TW (w=16, len1=32, len2=3, cross-checked against brute force; unfaulted control=1) confirms 1-step c0: 1->0 fault (P=27.6944%) drops forgery cost to 33.78b median (25.31b min) and c1->0 to 43.86b; full 35-chain SHA-256 forwarding reproduces wots_pk=True."
    pin_index: 3
    method: "runner"
    result: "supports"
    evidence_path: "findings/FND-323030/evidence/repro.py"
    limitations: "Exact DP and 35-chain SHA-256 forwarding witness executed directly via python3 -I evidence/repro.py over full w=16, len1=32, len2=3 parameters."
  - claim: "Miniature d=5 SHA-256 hypertree grafting model (4-byte nodes, len1=8, len2=2, h'=4) illustrates clean M1 passing slh_dsa_verify, layer-4 c0 fault failing slh_dsa_verify, and secret-free offline grafting of arbitrary M2 and M3 passing slh_dsa_verify in 265 hashes with zero retry."
    pin_index: 1
    method: "derivation"
    result: "supports"
    evidence_path: "findings/FND-323030/evidence/repro.py"
    limitations: "Standalone Python simulation of the unexecuted Rust hypertree verification logic using miniature 4-byte nodes for instant deterministic search; upstream Rust crates were not compiled."
finder_confidence: 0.96
prior_art: "Distinct from FND-034017 (which claimed intermediate layer-0..3 XMSS tree faults requiring two signing calls sharing a layer-(i+1) WOTS-TW keypair, omitted SatoshiPortal/bdk-hashcover entirely, and was explicitly narrowed in REV-006982 and REV-006991 to exclude verify-before-release / top-layer sl_root checks), FND-001258 (R1 spec-text docs finding on SHRINCS.md L3359-3363 that assumed a retry / second signature on the same leaf, analyzed only c2 with retry, and did not cover AppliedPQC/shrincs-rs or SatoshiPortal/bdk-hashcover), FND-184084 and FND-198599 (stateful WOTS+C signing paths only), FND-011770 (yuvadm # Security doc claim regarding opt_rand and intermediate roots), GRV-087031 and GRV-169944 (null results on the Python reference impl/shrincs.py showing j=4 loop uniformity and noting sl_root checks miss layers 0..3 faults, without covering top-layer c0: 1->0 no-retry forgery or any of these three Rust crates), and GRV-000096 (R1 null result checking fault-hardware compliance on bdk_shrincs sharing stateless.rs blob 54200a89, without analyzing single-step c0: 1->0 zero-retry forgery, bdk-hashcover's src/p2mr/mod.rs:297-321 P2MR PSBT insertion, AppliedPQC/shrincs-rs, or yuvadm/shrincs)."
---

## What the text says
In `AppliedPQC/shrincs-rs` (`e4b37e8c7536`, `src/lib.rs` lines 298–312, `src/stateless.rs` lines 77–99), `yuvadm/shrincs` (`fa5eb85a6645`, `src/sign.rs` lines 124–201, `src/stateless.rs` lines 114–161), and `SatoshiPortal/bdk-hashcover` (`30a15c6995f0`, `crates/shrincs/src/lib.rs` lines 553–604, `crates/shrincs/src/stateless.rs` lines 44–103, `src/p2mr/mod.rs` lines 297–321), stateless signing walks a 5-layer WOTS-TW hypertree anchored at `sl_root`.

## The issue
All three crates return stateless signatures as `Ok` — or insert them unchecked into a P2MR PSBT (`src/p2mr/mod.rs` lines 297–321) — without checking the reconstructed top-layer XMSS root against `sl_root`. `AppliedPQC/shrincs-rs` skips `xmss_pubkey_from_sig` on layer 4, `yuvadm/shrincs` holds `sl_root` while computing and discarding layer-4 `node` at line 156, and `bdk-hashcover` discards the independently derived top root.

## Does it matter
A single transient fault shortening one top-layer WOTS-TW chain releases earlier chain values enabling offline arbitrary-message forgery with zero retry, breaking hedged `opt_rand`. Skipping just 1 hash step on checksum chain `c0` (`1 -> 0`, 27.6944% of roots) collapses forgery cost from 128 bits to 33.78 bits median.

## What would fix it
Reconstruct the top-layer XMSS root from the produced layer-4 WOTS-TW signature and compare it against `sl_root` (in `yuvadm/shrincs`, checking `node == *sl_root` on the already computed `node` at line 156), or verify the signature before returning `Ok` or inserting it into a P2MR PSBT.

## Words I introduce
None.

## Detailed Analysis

### Verified Pinned Files and Blob SHAs Across All Three Repositories
| Repository & Commit | File Path | Verified Git Blob SHA-1 | Audited Lines | Symbol(s) |
|---|---|---|---|---|
| `AppliedPQC/shrincs-rs` (`e4b37e8c7536ae54f616f55d7e5f73970ad18918`) | `src/lib.rs` | `edf3abec7c15da30a2a9b45bfe8196b42756351b` | L298–312, L417–425 | `Shrincs::sign_with_limit`, `sign` |
| `AppliedPQC/shrincs-rs` (`e4b37e8c7536ae54f616f55d7e5f73970ad18918`) | `src/stateless.rs` | `52ca4bce79946125670366b87682534146929577` | L33–48, L77–99, L240–282 | `xmss_sign`, `hypertree_sign`, `slh_dsa_sign`, `slh_dsa_sign_internal` |
| `AppliedPQC/shrincs-rs` (`e4b37e8c7536ae54f616f55d7e5f73970ad18918`) | `src/wots.rs` | `b292df63cb7cf16638da305bf56cefe05e39e475` | L24–39, L117–159, L167–177, L220–227 | `chain`, `sign`, `pubkey_from_sig`, `wots_tw_message_to_indexes`, `wots_tw_sign` |
| `AppliedPQC/shrincs-rs` (`e4b37e8c7536ae54f616f55d7e5f73970ad18918`) | `src/params.rs` | `51cb51f290518405fb873c4ada592eb5dc48bda8` | L39–54 | `WOTS_TW_*`, `SPHX_*` |
| `yuvadm/shrincs` (`fa5eb85a664562efc74a50a99b69e4cdf71819ca`) | `src/sign.rs` | `b8fb8ea0678f6e46e2aa6e6af543f431e843b00f` | L124–126, L131–146, L172–201 | `sign`, `sign_with_max_balanced_depth` |
| `yuvadm/shrincs` (`fa5eb85a664562efc74a50a99b69e4cdf71819ca`) | `src/stateless.rs` | `eef3540ab395302fc96e18c14b539741fde8ac67` | L114–161, L286–307, L326–393 | `sign_into`, `xmss_sign_into`, `wots_tw_digits`, `wots_tw_sign_into`, `wots_tw_root` |
| `yuvadm/shrincs` (`fa5eb85a664562efc74a50a99b69e4cdf71819ca`) | `src/tweak.rs` | `e81498dfca56adc06507f1fc1540b190aee0b5ad` | L21–32 | `TweakHash::chain` |
| `SatoshiPortal/bdk-hashcover` (`30a15c6995f0318682f0fbda78baf60ad2d5305c`) | `crates/shrincs/src/lib.rs` | `1a254b48903249262a0626039f0dc5ef31979941` | L553–604 | `sign`, `sign_with_limit` |
| `SatoshiPortal/bdk-hashcover` (`30a15c6995f0318682f0fbda78baf60ad2d5305c`) | `crates/shrincs/src/stateless.rs` | `54200a8982b0dfc4144072e2091a06c1ded0d79d` | L44–62, L89–103, L223–246 | `xmss_sign`, `hypertree_sign`, `slh_dsa_sign` |
| `SatoshiPortal/bdk-hashcover` (`30a15c6995f0318682f0fbda78baf60ad2d5305c`) | `crates/shrincs/src/wots.rs` | `3b0d213eefd015cb38d0e433f6d4969aacf0a25b` | L28–35, L42–51, L71–119 | `chain_iter`, `wots_tw_message_to_indexes`, `wots_tw_sign`, `wots_tw_pubkey_from_sig` |
| `SatoshiPortal/bdk-hashcover` (`30a15c6995f0318682f0fbda78baf60ad2d5305c`) | `src/shrincs/signer.rs` | `ddd13dd77816c4d6c32c3c3f2e3673d2ff87fc94` | L168–199 | `ShrincsSigner::sign_message` |
| `SatoshiPortal/bdk-hashcover` (`30a15c6995f0318682f0fbda78baf60ad2d5305c`) | `src/p2mr/mod.rs` | `c96086275f1d1e0e6af53d17aea50c12005951c6` | L297–321, L398–412 | `sign_matching_keys`, `sign_shrincs` |

### Code Trace: Three Distinct Unchecked Top-Layer Paths
1. **`AppliedPQC/shrincs-rs` (`e4b37e8c7536`):** `Shrincs::sign_with_limit` (`src/lib.rs` L298–312, wrapped by `pub fn sign` L417–425) appends `stateless::slh_dsa_sign` (`src/stateless.rs` L240–282) and returns `Ok(out)`. Inside `hypertree_sign` (`src/stateless.rs` L77–99), `xmss_pubkey_from_sig` executes only when `j < p.d - 1` (L91); on top layer `j == 4`, `wots_tw_sign` (`src/wots.rs` L220–227 -> `sign` L117–133 -> `chain` L24–39) runs unchecked and `sl_root` is never compared.
2. **`yuvadm/shrincs` (`fa5eb85a6645`):** `sign` / `sign_with_max_balanced_depth` (`src/sign.rs` L131–146, L172–201) invokes `stateless::sign_into` (`src/stateless.rs` L114–161) and immediately returns `Ok(Signature { bytes, len: STATELESS_SIGNATURE_SIZE })`. Crucially, `sign_into` already receives `sl_root: &[u8; N]` as a direct parameter at L119, reconstructs `node = xmss_root(&hash, location, layer_out, &node)` on every layer including final layer `4` (L156), and then discards `node` without checking `node == *sl_root`. Moreover, `src/sign.rs` L124–126 explicitly recommends hedged `opt_rand` to harden stateless signing against fault hazards, which mitigates fault-plus-retry scenarios but is completely broken by this single-signature, zero-retry top-layer defect.
3. **`SatoshiPortal/bdk-hashcover` (`30a15c6995f0`):** `bdk_shrincs::sign` / `sign_with_limit` (`crates/shrincs/src/lib.rs` L553–604), `ShrincsSigner::sign_message` (`src/shrincs/signer.rs` L168–199), and `p2mr::sign_shrincs` / `sign_matching_keys` (`src/p2mr/mod.rs` L297–321, L398–412) call `stateless::slh_dsa_sign` (`crates/shrincs/src/stateless.rs` L223–246, sharing exact blob `54200a8982b0dfc4144072e2091a06c1ded0d79d` with `PIN-R1-net-wallet`) -> `hypertree_sign` (L89–103) -> `xmss_sign` (L44–62) -> `wots_tw_sign` (`crates/shrincs/src/wots.rs` L71–92) -> `chain_iter` (L28–35). Because `xmss_sign` derives each layer's root directly from `xmss_leaves` rather than `wots_tw_pubkey_from_sig`, WOTS-TW chain faults at any layer never affect upper layers and top-layer faults are never checked against `sl_root`. At the wallet layer, `sign_matching_keys` (`src/p2mr/mod.rs` L297–321) validates only pre-existing PSBT signatures via `check_signature` (L298–305) before calling `make_sig` (L307) and inserting the newly produced, unchecked stateless signature directly into `psbt.inputs[input_index].proprietary` (L318–320).

### Cryptographic Mechanics: Why One Skipped Step (`c0: 1 -> 0`) Collapses Forgery to 33.78 Bits With Zero Retry
All three crates use identical Family A stateless parameters (`w = 16`, `len1 = 32`, `len2 = 3`, `d = 5`, `h' = 9`), signing each chain from `0` to `digit` and verifying from `digit` to `15`, with big-endian checksum nibbles `c0 = (csum >> 8) & 0xF`, `c1 = (csum >> 4) & 0xF`, `c2 = csum & 0xF` where `csum = 480 - sum(m_0..m_31)`.
- Whenever `sum(m) <= 224` (exact probability `27.6944%` over uniform 16-byte layer-3 roots `R_3`), `csum >= 256` so **`c0 == 1`**.
- If a single transient fault skips just **1 hash step** on checksum chain 32 (`c0: 1 -> 0`) at top layer `d - 1 = 4`, the released signature contains `sk_32` at height `0` alongside the valid layer-4 authentication path `auth_4`.
- An offline observer holding only `(pk_seed, sl_root, faulted_sig)` — with **zero secret keys, zero retry, and breaking hedged `opt_rand`** — fixes an observer-owned left half of layer-3 tree `leaf_4` and varies the right top sibling node at **1 SHA-256 call per candidate 16-byte root `R'_3`**. Any `R'_3` whose 32 message nibbles satisfy `m'_i >= m_i` and whose sum crosses above `224` causes `csum'` to drop into `[0, 255]`, making `c0' == 0` while `(c1', c2')` wrap upward (e.g., `sum: 216 -> 225` wraps `c: (1, 0, 8) -> (0, 15, 15)`), dominating all 35 revealed chain heights simultaneously.
- Forwarding the revealed layer-4 chains using `pk_seed` certifies `R'_3` under `sl_root`. To forge **any arbitrary target message `M'`**, the observer grinds randomizer `R'` (~`2^9 = 512` hashes to hit `leaf_4`, plus 2x to land in the owned half of layer 3), puts dummy bytes in FORS, signs layers `0..3` under the observer's own seed, and attaches the forged layer-4 signature.

### Deterministic Reproduction Output (`evidence/repro.py` -> `evidence/repro.log`)
Running `python3 -I evidence/repro.py` verifies all three layers of evidence:
1. **Full-parameter exact DP (`w = 16, len1 = 32, len2 = 3, d = 5, h' = 9`) across 1,000 SHA-256 roots:**
   - Brute-force cross-check (`W = 4, len1 = 4, len2 = 2`): **PASS**.
   - Exact theoretical `P(c0 == 1) = P(sum(m) <= 224) = 27.6944%` (sample: `272/1000 = 27.2%`).
   - **Unfaulted control:** `count_dominating_roots = 1` (`128.00 bits`).
   - **Single-chain top-layer fault offline forgery costs:**
     - `checksum c0: 1 -> 0 (1 step skipped!)`: `n = 272`, `min = 25.31b`, `p10 = 28.90b`, **`med = 33.78b`**, `mean = 33.60b`
     - `checksum c1 -> 0 (c1 > 0)`: `n = 836`, `min = 34.59b`, `p10 = 37.81b`, **`med = 43.86b`**, `mean = 48.39b`
     - `checksum c1 -> 0 (c1 >= 12)`: `n = 682`, `min = 34.59b`, `p10 = 37.61b`, **`med = 42.59b`**, `mean = 42.83b`
     - `1 max msg chain -> 0`: `n = 1000`, `min = 88.61b`, `p10 = 88.91b`, `med = 89.83b`, `mean = 89.92b`
     - `1 msg chain[0] -> 0 (m[0] > 0)`: `n = 945`, `min = 88.69b`, `p10 = 91.81b`, `med = 102.36b`, `mean = 103.87b`
     - `checksum c2 -> 0 (c2 > 0)`: `n = 940`, `min = 88.79b`, `p10 = 91.79b`, `med = 102.66b`, `mean = 103.81b`
2. **Full 35-chain (`w = 16, len1 = 32, len2 = 3`) secret-free forwarding witness:**
   - Clean control (`sum = 216, c = (1, 0, 8)`): `wots_tw_pk_from_sig == pk_true` (`True`).
   - Faulted 1-step skip (`c0: 1 -> 0`): `wots_tw_pk_from_sig != pk_true` (`False`).
   - Secret-free chain forwarding to dominating root (`sum = 225, c = (0, 15, 15)`): `wots_tw_pk_from_sig == pk_true` (`True`).
3. **End-to-end miniature `d = 5` SHA-256 hypertree grafting model (`4-byte` nodes, `w = 16, len1 = 8, len2 = 2, h' = 4`):**
   - Clean `M1` (`leaf_4 = 9, R_3 = c2cb3921, c = (4, 4)`): `slh_dsa_verify = True`.
   - Faulted `M1` (layer-4 `c0: 4 -> 0`): `slh_dsa_verify = False`.
   - Offline observer (zero `sk_seed`, zero retry) grinds observer-owned layer-3 root `R'_3 = dededf4a` (`c = (1, 8)`) in `265` hashes and forges arbitrary messages `M2` (`leaf_4 = 9, leaf_3 = 0`) and `M3` (`leaf_4 = 9, leaf_3 = 1`), both passing `slh_dsa_verify = True`.

### Honest Caveats & Prior-Art Distinction
1. **Local fault prerequisite:** Triggering requires a local transient computation fault during stateless signing on hardware none of the three repositories claims to harden against faults; fault-free signing retains full 128-bit security (`count == 1`).
2. **Distinction from `FND-034017`:** `FND-034017` claimed intermediate layer-`0..3` XMSS tree faults requiring two signing calls sharing a layer-`(i+1)` WOTS-TW keypair, omitted `SatoshiPortal/bdk-hashcover` completely, and was explicitly narrowed by reviewers (`REV-006982`, `REV-006991`) to exclude verify-before-release / checking the top-layer root against `sl_root`. By contrast, this finding establishes the single-signature, zero-retry, hedged-`opt_rand`-breaking top-layer `wots_tw_sign` chain-shortening mechanism across all three crates (including `bdk-hashcover`'s P2MR PSBT path at `src/p2mr/mod.rs` L297–321), which is 100% caught by comparing the reconstructed top-layer XMSS root against `sl_root`.
3. **Distinction from `FND-001258`, `FND-184084`, `FND-198599`, and `FND-011770`:** `FND-001258` is an R1 spec-text `docs` finding on `SHRINCS.md` L3359–3363 that assumed a retry / second signature on the same leaf, analyzed only `c2` with retry, and did not cover `AppliedPQC/shrincs-rs` or `SatoshiPortal/bdk-hashcover`; `FND-184084` and `FND-198599` cover stateful WOTS+C signing only; `FND-011770` covers a `yuvadm` `# Security` documentation claim about `opt_rand` and intermediate roots.
4. **Distinction from `GRV-087031`, `GRV-169944`, and `GRV-000096`:** `GRV-087031` (`IMP-bip-impl`) and `GRV-169944` (`COD-bip-impl-r1-hypertree`) are null results on the Python reference demo `impl/shrincs.py` documenting that its uniform 5-layer loop discards the `j = 4` root and noting that checking `sl_root` is insufficient against lower-layer `0..3` grafting faults; neither audited `AppliedPQC/shrincs-rs`, `yuvadm/shrincs`, or `SatoshiPortal/bdk-hashcover` nor quantified the single-step `c0: 1 -> 0` zero-retry top-layer forgery that `sl_root` comparison catches 100%. `GRV-000096` (`SPC-computation-faults`) audited `bdk_shrincs` at `PIN-R1-net-wallet` (which shares `crates/shrincs/src/stateless.rs` blob `54200a8982b0dfc4144072e2091a06c1ded0d79d` with `SatoshiPortal/bdk-hashcover`) solely against R1's conditional fault-prone-hardware `MUST`, without analyzing `c0: 1 -> 0` zero-retry offline forgery, `bdk-hashcover`'s `src/p2mr/mod.rs` L297–321 P2MR PSBT insertion of unchecked stateless signatures, `AppliedPQC/shrincs-rs`, or `yuvadm/shrincs` computing and discarding `node` while holding `sl_root`.
