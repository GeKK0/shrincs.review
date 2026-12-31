---
id: "SPC-waystone-pr2-python-helpers"
type: "spec-section"
title: "Waystone (PR 2): Python3 reference helpers (tagged_hash, taproot_tree_helper, p2mr_output_script, p2mr_sign_script)"
summary: "Waystone inline Python3 reference helpers for P2MR script-tree hashing, 128-level Merkle depth enforcement, OP_2 32-byte scriptPubKey construction (0x52 0x20 || h), and witness stack assembly."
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
    lines: "115-168"
    symbol: "Python3 tagged_hash, taproot_tree_helper, p2mr_output_script, and p2mr_sign_script"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/e656aaba7c9838165a531de302e754f3c4307cac/bip-waystone.md#L115-L168"
links:
  - type: "part-of"
    target: "PIN-EXT-ext-waystone-pr2-waystone"
  - type: "cites"
    target: "SPC-waystone-pr2-p2mr-consensus"
  - type: "cites"
    target: "SPC-waystone-pr2-tree-construction"
  - type: "cites"
    target: "SPC-hashstone-bip360-p2mr"
license: "MIT"
---

# Waystone (PR 2): Python3 Reference Tree & Witness Helpers

Pinned read-only via `PIN-EXT-ext-waystone-pr2-waystone` (`BitcoinWaystone/bips PR 2`). Covers the inline Python3 functions `tagged_hash`, `taproot_tree_helper`, `p2mr_output_script`, and `p2mr_sign_script` (lines `115-168`), including `ser_script` dependency assumptions, `script_tree` tuple/list shape handling, 128-level depth checks, `0xc0`/`0x50` leaf-version validation gaps, and annex handling.
