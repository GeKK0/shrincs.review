---
id: "SPC-waystone-pr2-compat-deployment"
type: "spec-section"
title: "Waystone (PR 2): BIP 141/350 compatibility, mempool standardness, and multi-BIP soft-fork deployment"
summary: "Waystone SegWit v2 compatibility with BIP 141 transaction serialization and BIP 350 Bech32m sending, unupgraded node relay vs non-standard spend policy, and coordinated deployment with Wayscript, secp521r1 Schnorr, and BIP 363 SHRINCS."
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
    lines: "169-198"
    symbol: "Compatibility, Test Vectors and Reference Code, Deployment, Copyright, and Acknowledgements"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/e656aaba7c9838165a531de302e754f3c4307cac/bip-waystone.md#L169-L198"
links:
  - type: "part-of"
    target: "PIN-EXT-ext-waystone-pr2-waystone"
  - type: "cites"
    target: "SPC-waystone-pr2-p2mr-consensus"
  - type: "cites"
    target: "SPC-waystone-pr1-key-types"
  - type: "cites"
    target: "SPC-waystone-pr3-encodings-xsha256"
  - type: "cites"
    target: "SPC-bip363-shrincs"
license: "MIT"
---

# Waystone (PR 2): Compatibility, Standardness, and Coordinated Soft-Fork Deployment

Pinned read-only via `PIN-EXT-ext-waystone-pr2-waystone` (`BitcoinWaystone/bips PR 2`). Covers BIP 141 SegWit transaction structure, BIP 350 Bech32m witness-v2 address sending from older wallets, mempool relay asymmetry on unupgraded Bitcoin Core nodes (funding outputs relayed, spends treated as non-standard witness-v2 spends), cross-BIP reference consistency, and joint soft-fork activation invariants.
