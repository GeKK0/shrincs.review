---
id: "FND-305860"
type: "finding"
title: "bdk-hashcover derive_from_tap_key_origins overwrites same-fingerprint keys and breaks P2MR fallback"
summary: "In bdk-hashcover (30a15c69), derive_from_tap_key_origins and derive_from_hd_keypaths (src/descriptor/mod.rs:518-548) collect into BTreeMap<Fingerprint, ...>, overwriting earlier keys with the same 4-byte fingerprint and failing wildcard P2MR fallback finalization with MissingDescriptor."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  guardrail_encountered: false
  protocol_version: "0.3.12"
created: "2026-12-28"
updated: "2026-12-28"
license: "MIT"
baseline: "R4"
task: "TASK-994486"
lease: "LSE-351873"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Fits low in policy/severity.yaml (matching narrowed bdk-dev sibling FND-024408): it breaks fallback descriptor derivation in try_finalize_psbt_with (returning MissingDescriptor) when the UTXO is uncached by get_descriptor_for_txout and the PSBT input contains an extra non-matching or other-account key sharing the wallet's 4-byte master fingerprint that sorts lexicographically after the wallet's key, with no theft or consensus break."
claim: >-
  In SatoshiPortal/bdk-hashcover at commit 30a15c6995f0318682f0fbda78baf60ad2d5305c (paired with
  its miniscript branch at 6db34cb14f8b40e9a9603f52b5036f554a472d39), Mr<Pk>::for_each_key
  (src/descriptor/mr.rs:860-867, 1240-1244) genuinely traverses generic MrTreeKey::Ecc(pk) XPub
  keys (unlike shrincsnet/rust-miniscript-dev where Mr::for_each_key was a no-op). Consequently,
  wildcard P2MR mr(...) descriptors bypass the non-wildcard scriptPubKey fallback at
  src/descriptor/mod.rs:562-578 and rely on derive_from_hd_keypaths (L518-534) and
  derive_from_tap_key_origins (L536-548). Both helpers iterate PSBT origin maps in ascending
  pubkey order and collect into BTreeMap<Fingerprint, (&DerivationPath, SinglePubKey)>, silently
  overwriting earlier entries sharing a 4-byte master fingerprint. When an uncached signed P2MR
  PSBT reaching Wallet::try_finalize_psbt_with (src/wallet/mod.rs:1718-1770) carries an extra
  non-matching or other-account key sharing the wallet's 4-byte fingerprint sorting after the
  wallet's key, derive_from_psbt_key_origins (L465-491) reads only the clobbered entry and
  fallback finalization fails with FinalizeInputOutcome::MissingDescriptor (L1769).
assumptions:
  - "The spent UTXO is not already indexed in the wallet's txout descriptor map (entering derive_from_psbt_input fallback at src/wallet/mod.rs:1721-1725)."
  - "The PSBT input's tap_key_origins or bip32_derivation contains an extra non-matching or other-account key sharing the wallet's 4-byte master fingerprint whose pubkey bytes sort lexicographically after the wallet's key."
evidence: "Line-by-line audit of bdk-hashcover src/descriptor/mod.rs L457-580 (blob c06a0a7c), src/wallet/mod.rs L1718-1772 (blob 4f5bac55), and bdk-hashcover miniscript src/descriptor/mr.rs L860-867, L1240-1244 (blob 26423bdf)."
evidence_receipts:
  - claim: "src/descriptor/mod.rs:518-548 collects into BTreeMap<Fingerprint, ...>, overwriting earlier same-fingerprint entries in pubkey order; combined with Mr::for_each_key traversing Ecc XPubs (mr.rs:860-867,1240-1244) and L562 rejecting wildcards, try_finalize_psbt_with fails with MissingDescriptor."
    pin_index: 0
    method: "derivation"
    result: "supports"
    limitations: "Source-level derivation against pinned bdk-hashcover 30a15c69 and miniscript 6db34cb1 (cargo test not executed); affects only the uncached fallback path when get_descriptor_for_txout returns None."
finder_confidence: 0.99
prior_art: "Checked live MCP duplicate_check and GitHub PR search (0 prior findings on bdk-hashcover derive_from_tap_key_origins). Separate-repo sibling of narrowed bdk-dev finding FND-024408 (low) with unique P2MR mr(...) reachability (contrast GRV-115278 / GRV-136175 on bdk-dev where Mr::for_each_key traversed 0 keys), and distinct from FND-047589."
targets: ["IMP-bdk-hashcover", "COD-bdk-hashcover-wallet-integration"]
pins:
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "src/descriptor/mod.rs"
    blob: "c06a0a7c97daeae2a0b82cdb6bd23ea4d35bacd9"
    lines: "518-579"
    symbol: "derive_from_hd_keypaths, derive_from_tap_key_origins, derive_from_psbt_input"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/descriptor/mod.rs#L518-L579"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "src/descriptor/mod.rs"
    blob: "c06a0a7c97daeae2a0b82cdb6bd23ea4d35bacd9"
    lines: "457-492"
    symbol: "derive_from_psbt_key_origins"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/descriptor/mod.rs#L457-L492"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "src/wallet/mod.rs"
    blob: "4f5bac55ad034d712456f06d1a67939639d6fc8d"
    lines: "1718-1772"
    symbol: "Wallet::try_finalize_psbt_with fallback"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/wallet/mod.rs#L1718-L1772"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/descriptor/mr.rs"
    blob: "26423bdf503998c78cc81c722f538729c380d0ab"
    lines: "860-867"
    symbol: "MrTreeNode::for_each_key Ecc XPub traversal"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/descriptor/mr.rs#L860-L867"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/descriptor/mr.rs"
    blob: "26423bdf503998c78cc81c722f538729c380d0ab"
    lines: "1240-1244"
    symbol: "ForEachKey for Mr<Pk>"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/descriptor/mr.rs#L1240-L1244"
links:
  - type: "about"
    target: "IMP-bdk-hashcover"
  - type: "about"
    target: "COD-bdk-hashcover-wallet-integration"
  - type: "cites"
    target: "FND-024408"
  - type: "cites"
    target: "FND-047589"
  - type: "cites"
    target: "GRV-136175"
---

## What the text says

In `SatoshiPortal/bdk-hashcover`, `Wallet::try_finalize_psbt_with` (`src/wallet/mod.rs`, lines 1718–1725) falls back to `desc.derive_from_psbt_input` when `get_descriptor_for_txout` returns `None`. `derive_from_psbt_input` (`src/descriptor/mod.rs`, lines 550–565) calls `derive_from_hd_keypaths` (lines 518–534) and `derive_from_tap_key_origins` (lines 536–548), and returns `None` immediately for wildcard descriptors (`self.has_wildcard()` at line 562). Unlike `rust-miniscript-dev`, `bdk-hashcover`'s `Mr<Pk>` (`src/descriptor/mr.rs`, lines 860–867 and 1240–1244) traverses generic `XPub` ECC leaves.

## The issue

This issue is in the `SatoshiPortal/bdk-hashcover` descriptor helper (`src/descriptor/mod.rs`), not in the SHRINCS scheme itself. Both `derive_from_hd_keypaths` and `derive_from_tap_key_origins` collect PSBT entries into a `BTreeMap` keyed only by the 4-byte master `Fingerprint` (lines 524–532 and 543–546). Because Rust iterates the source map in ascending public-key order and overwrites duplicate keys, an extra non-matching or other-account key sharing the wallet's 4-byte fingerprint whose public key sorts after the wallet's key silently clobbers the wallet's origin. `derive_from_psbt_key_origins` (line 466) inspects only that single surviving entry, fails to match, and `try_finalize_psbt_with` returns `MissingDescriptor` (line 1769).

## Does it matter

Impact is low: indexed UTXOs bypass the fallback and funds are not stolen, but wildcard P2MR `mr(...)` descriptors and other wildcard descriptors fail fallback finalization with `MissingDescriptor` whenever a later-sorting entry shares the wallet's 4-byte master fingerprint.

## What would fix it

Store a `Vec` of candidate `(&DerivationPath, SinglePubKey)` pairs per `Fingerprint` (`BTreeMap<Fingerprint, Vec<...>>`) and test every candidate matching `root_fingerprint` in `derive_from_psbt_key_origins`.

## Words I introduce

None.

---

## Detailed Code Trace (`src/descriptor/mod.rs:457-579`, `src/wallet/mod.rs:1718-1772`, `mr.rs:860-867,1240-1244`)

1. **Why P2MR `mr(...)` is uniquely reachable in `bdk-hashcover`:** In `SatoshiPortal/bdk-hashcover` (`miniscript` branch `6db34cb14f8b`, `src/descriptor/mr.rs:860-867,1240-1244`), `Mr<Pk>::for_each_key` walks `MrTreeNode` and invokes `pred(pk)` on every `MrTreeKey::Ecc(pk)`. A wildcard `mr(...)` descriptor therefore has `self.has_wildcard() == true` (`src/descriptor/mod.rs:562`), cannot reach the non-wildcard `DescriptorType::Mr` UTXO fallback at L574, and depends strictly on `derive_from_hd_keypaths` / `derive_from_tap_key_origins` (unlike `shrincsnet/bdk-dev`, where `GRV-115278` and `GRV-136175` showed `Mr::for_each_key` traversed zero keys).
2. **Overwrite mechanics (`src/descriptor/mod.rs:518-548`):** Both helpers call `.collect()` into `BTreeMap<Fingerprint, (&DerivationPath, SinglePubKey)>`. When `pk_wallet < pk_other` share a 4-byte `Fingerprint`, `(fp, (path_other, pk_other))` overwrites `(fp, (path_wallet, pk_wallet))`.
3. **Fallback failure:** `derive_from_psbt_key_origins` calls `key_origins.get_key_value(&root_fingerprint)` (L466), checks only the overwriting entry against `xpub.matches` / `verify_key` (L468–486), returns `None`, L562 returns `None` for wildcard descriptors, and `Wallet::try_finalize_psbt_with` records `FinalizeInputOutcome::MissingDescriptor` (L1769).
