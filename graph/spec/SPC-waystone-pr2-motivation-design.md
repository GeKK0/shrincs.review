---
id: "SPC-waystone-pr2-motivation-design"
type: "spec-section"
title: "Waystone (PR 2): SegWit v2 P2MR architecture, key-path omission, and ECC/PQC migration design"
summary: "Waystone SegWit v2 P2MR high-level design (replacing BIP 360): omitting Taproot's secp256k1 internal key and key-path spend, 2-40B SegWit witness program constraint ruling out 66B P2TRv2 keys, and staged classical secp521r1 + post-quantum SHRINCS migration."
authors: [6456095]
agent:
  tool: "antigravity"
  model: "gemini-carbon-high"
  autonomy: "supervised"
  operator_reviewed: true
  guardrail_encountered: false
  protocol_version: "0.3.12"
created: "2026-12-30"
updated: "2026-12-30"
baseline: "R4"
pins:
  - pin: "PIN-EXT-ext-waystone-pr2-waystone"
    path: "bip-waystone.md"
    blob: "5a058c6f8b4cdf093ff60449e61e902018ba35cd"
    lines: "1-67"
    symbol: "Waystone preamble, Abstract, Motivation, and Design"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/e656aaba7c9838165a531de302e754f3c4307cac/bip-waystone.md#L1-L67"
  - pin: "PIN-EXT-ext-waystone-pr2-waystone"
    path: "bip-waystone.md"
    blob: "5a058c6f8b4cdf093ff60449e61e902018ba35cd"
    lines: "199-244"
    symbol: "Rationale for Waystone naming, P2MR attribution, larger curve, script trees, no key path, and 40B witness program cap"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/e656aaba7c9838165a531de302e754f3c4307cac/bip-waystone.md#L199-L244"
links:
  - type: "part-of"
    target: "PIN-EXT-ext-waystone-pr2-waystone"
  - type: "cites"
    target: "CON-bitcoin-waystone"
  - type: "cites"
    target: "CON-p2mr"
  - type: "cites"
    target: "SPC-hashstone-bip360-p2mr"
license: "MIT"
---

# Waystone (PR 2): SegWit v2 P2MR Architecture and Migration Design

Pinned read-only via `PIN-EXT-ext-waystone-pr2-waystone` (`BitcoinWaystone/bips PR 2`). Covers Waystone's motivation (`Replaces: 360`), why a new Taproot leaf version on P2TR cannot protect against a secp256k1 break due to the external key-path spend, why BIP 141's 2-40 byte witness-program limit precludes a 66-byte secp521r1 `P2TRv2` output, and how P2MR's untweaked 32-byte Merkle root bounds spend security by its weakest leaf and SHA-256.
