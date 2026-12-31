---
id: "SPC-waystone-pr2-tree-construction"
type: "spec-section"
title: "Waystone (PR 2): Wallet output construction, sigop budget shift, key-hiding hazard, and pre-activation safety"
summary: "Wallet guidance for constructing and spending P2MR outputs: 82-unit sigop budget reduction vs Taproot (-32B control block and no +50 bonus), key-type prefix requirement, standalone secp256k1 leaf key-hiding anti-pattern, and pre-activation BIP 141 anyone-can-spend risk."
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
    lines: "93-116"
    symbol: "Constructing and Spending P2MR Outputs: wallet guidance, sigop budget recheck, and pre-activation warning"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/e656aaba7c9838165a531de302e754f3c4307cac/bip-waystone.md#L93-L116"
  - pin: "PIN-EXT-ext-waystone-pr2-waystone"
    path: "bip-waystone.md"
    blob: "5a058c6f8b4cdf093ff60449e61e902018ba35cd"
    lines: "238-255"
    symbol: "Rationale on standalone secp256k1 leaves and public-key-hiding exposure vectors"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/e656aaba7c9838165a531de302e754f3c4307cac/bip-waystone.md#L238-L255"
links:
  - type: "part-of"
    target: "PIN-EXT-ext-waystone-pr2-waystone"
  - type: "cites"
    target: "SPC-waystone-pr2-p2mr-consensus"
  - type: "cites"
    target: "SPC-waystone-pr1-script-exec-budget"
  - type: "cites"
    target: "SPC-waystone-pr1-key-types"
license: "MIT"
---

# Waystone (PR 2): Wallet Construction, Sigop Budget Shift, and Key-Hiding Anti-Pattern

Pinned read-only via `PIN-EXT-ext-waystone-pr2-waystone` (`BitcoinWaystone/bips PR 2`). Covers wallet-level invariants when porting BIP 342 scripts to P2MR + Wayscript: adding the 1-byte key-type prefix, rechecking signature-reusing scripts against the reduced witness budget, avoiding unhedged standalone `secp256k1` leaves relying on off-chain public-key secrecy, and preventing pre-activation P2MR funding.
