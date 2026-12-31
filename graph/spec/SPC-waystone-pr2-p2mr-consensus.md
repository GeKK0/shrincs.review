---
id: "SPC-waystone-pr2-p2mr-consensus"
type: "spec-section"
title: "Waystone (PR 2): P2MR SegWit v2 consensus validation, annex 0x50, control blocks, and leaf versions"
summary: "Normative SegWit v2 32-byte P2MR spending rules: annex 0x50 removal, >=2 remaining witness elements, 1+32m (0<=m<=128) control block, whole-byte leaf version v=c[0] (odd allowed, 0x50 collision, 0xc2 defined, 0xc0 undefined anyone-can-spend), and lexicographic TapLeaf/TapBranch verification."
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
    lines: "68-92"
    symbol: "Waystone Specification: P2MR SegWit v2 validation rules"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/e656aaba7c9838165a531de302e754f3c4307cac/bip-waystone.md#L68-L92"
  - pin: "PIN-EXT-ext-waystone-pr2-waystone"
    path: "bip-waystone.md"
    blob: "5a058c6f8b4cdf093ff60449e61e902018ba35cd"
    lines: "256-276"
    symbol: "Rationale for omitting BIP342 0xc0 Tapscript and allowed whole-byte P2MR leaf versions"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/e656aaba7c9838165a531de302e754f3c4307cac/bip-waystone.md#L256-L276"
links:
  - type: "part-of"
    target: "PIN-EXT-ext-waystone-pr2-waystone"
  - type: "cites"
    target: "SPC-waystone-pr1-sighash"
  - type: "cites"
    target: "SPC-waystone-pr1-key-types"
  - type: "cites"
    target: "SPC-hashstone-bip360-p2mr"
  - type: "cites"
    target: "CON-p2mr"
license: "MIT"
---

# Waystone (PR 2): P2MR SegWit v2 Consensus Validation Rules

Pinned read-only via `PIN-EXT-ext-waystone-pr2-waystone` (`BitcoinWaystone/bips PR 2`). Covers SegWit version 2 32-byte witness-program identification (vs non-32-byte v2 programs under BIP 141), annex `0x50` extraction and post-removal witness count check, `1 + 32m` (`0 <= m <= 128`) control-block framing, whole-byte `v = c[0]` leaf versions without parity masking, `0x50` control-block vs annex ambiguity, `TapLeaf`/`TapBranch` lexicographic Merkle root equality `k_m == r`, and unconditional consensus success on undefined leaf versions including `0xc0` (BIP 342 Tapscript).
