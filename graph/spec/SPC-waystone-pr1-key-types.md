---
id: "SPC-waystone-pr1-key-types"
type: "spec-section"
title: "Wayscript (PR 1): Key-type bitmask encoding, component order, and unknown key types"
summary: "Wayscript 1-byte key-type bitmask t (0x01 secp256k1 32B/64B cost 50, 0x02 secp521r1 66B/131B cost 131, 0x40 SHRINCS 48B/variable cost |sig|), hybrids in ascending bit order, unknown key types (including 0x00 and undefined bits) at cost 0, and key-type byte omission hazards."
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
    lines: "122-161"
    symbol: "Wayscript Scope and Key types specification"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L122-L161"
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "349-431"
    symbol: "Rationale for leaf 0xc2, key-type bitmask, component order, and unknown key types"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L349-L431"
links:
  - type: "part-of"
    target: "PIN-EXT-ext-waystone-pr1-wayscript"
  - type: "cites"
    target: "CON-bitcoin-waystone"
  - type: "cites"
    target: "SPC-bip363-shrincs"
  - type: "cites"
    target: "SPC-hashstone-tapscript-c2"
  - type: "cites"
    target: "CON-checksigmux"
license: "MIT"
---

# Wayscript (PR 1): Key-Type Bitmask Encoding and Component Order

Pinned read-only via `PIN-EXT-ext-waystone-pr1-wayscript` (`BitcoinWaystone/bips PR 1`). Specifies the 1-byte `t || key_data` public-key dispatch for leaf version `0xc2`, defined bitmasks (`0x01`, `0x02`, `0x40` and their 7 non-zero subsets), ascending bit component order (`secp256k1 -> secp521r1 -> SHRINCS`), reserved `0x80` extension bit, zero-cost unknown key types (`0x00` or any other set bit), and the anyone-can-spend hazard of omitting the key-type prefix byte.
