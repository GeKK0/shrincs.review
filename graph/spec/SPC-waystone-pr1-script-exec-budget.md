---
id: "SPC-waystone-pr1-script-exec-budget"
type: "spec-section"
title: "Wayscript (PR 1): Signature opcode execution, witness sigop budget, explicit hash_type, and bitcoin0 context"
summary: "Wayscript OP_CHECKSIG/CHECKSIGVERIFY/CHECKSIGADD step ordering, witness-byte sigop budget without BIP342's +50 bonus, mandatory explicit sighash byte (0x00 SIGHASH_DEFAULT forbidden), fixed-offset signature splitting, and SHRINCS context 'bitcoin0'."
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
    lines: "162-215"
    symbol: "Wayscript Script execution: 1. Signature opcodes"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L162-L215"
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "432-505"
    symbol: "Rationale for witness budget start, SHRINCS cost bound, key_data length, explicit hash_type, and bitcoin0 context"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L432-L505"
links:
  - type: "part-of"
    target: "PIN-EXT-ext-waystone-pr1-wayscript"
  - type: "cites"
    target: "SPC-waystone-pr1-key-types"
  - type: "cites"
    target: "SPC-waystone-pr3-sign-verify-batch"
  - type: "cites"
    target: "SPC-bip363-shrincs"
  - type: "cites"
    target: "SPC-hashstone-tapscript-c2"
license: "MIT"
---

# Wayscript (PR 1): Signature Opcode Execution and Witness Sigop Budget

Pinned read-only via `PIN-EXT-ext-waystone-pr1-wayscript` (`BitcoinWaystone/bips PR 1`). Covers exact failure ordering in `OP_CHECKSIG`, `OP_CHECKSIGVERIFY`, and `OP_CHECKSIGADD` (empty pubkey check, budget deduction before `key_data` length and `hash_type` validation, potentially zero/negative intermediate SHRINCS length prior to step 3 length rejection, explicit `0x01/0x02/0x03/0x81/0x82/0x83` `hash_type` requirement, `SIGHASH_SINGLE` bounds, and `shrincs_verify` with 8-byte ASCII `ctx = "bitcoin0"`).
