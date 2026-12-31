---
id: "SPC-waystone-pr1-sighash"
type: "spec-section"
title: "Wayscript (PR 1): Epoch 0x01 TapSighash, cross-input P2MR sha_annexes, TapLeafPath, and full-pubkey commitment"
summary: "Wayscript epoch 0x01 TapSighash message specification: cross-input P2MR sha_annexes commitment (all P2MR leaf versions, 0x00 for non-P2MR inputs), ANYONECANPAY sha_annex fallback, TapLeafPath Merkle-path commitment, and unprefixed full-pubkey commitment."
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
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "240-291"
    symbol: "Wayscript Signature message layout (epoch 0x01, sha_annexes, spend_type, TapLeafPath, pubkey, codesep_pos)"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L240-L291"
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "308-326"
    symbol: "Wayscript required test vector scenarios"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L308-L326"
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "607-663"
    symbol: "Rationale for epoch 0x01, cross-input sha_annexes, TapLeafPath, and unprefixed pubkey commitment"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L607-L663"
links:
  - type: "part-of"
    target: "PIN-EXT-ext-waystone-pr1-wayscript"
  - type: "cites"
    target: "SPC-waystone-pr1-key-types"
  - type: "cites"
    target: "SPC-waystone-pr2-p2mr-consensus"
  - type: "cites"
    target: "SPC-hashstone-tapscript-c2"
license: "MIT"
---

# Wayscript (PR 1): Epoch `0x01` `TapSighash` Message Specification

Pinned read-only via `PIN-EXT-ext-waystone-pr1-wayscript` (`BitcoinWaystone/bips PR 1`). Covers the five invasive changes from BIP 342 `SigMsg`: epoch byte `0x01`, `sha_annexes` committing to `compact_size(|a|) || a` across every P2MR input of any leaf version (`0x00` for P2TR/P2A/other output types or annex-free P2MR inputs), `sha_annex` omission when `!SIGHASH_ANYONECANPAY`, `hash_TapLeafPath(tapleaf_hash || merkle_path)` binding exact tree depth and sibling path against duplicate-leaf depth malleability, and variable-length unprefixed `pubkey` binding before 4-byte `codesep_pos`.
