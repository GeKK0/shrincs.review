---
id: "SPC-waystone-pr3-sign-verify-batch"
type: "spec-section"
title: "secp521r1 Schnorr (PR 3): Sign, cSHAKE128/SHAKE128 alternatives, 256-bit challenge Verify, and BatchVerify"
summary: "Waystone secp521r1 Schnorr Sign (pubkey-bound mask, unreduced 521-bit rejection nonce), cSHAKE128/SHAKE128 cXOF alternatives, MuSig2/FROST short-challenge caveats, 256-bit SHA-256 challenge Verify, and 128-bit randomized BatchVerify."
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
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1.md"
    blob: "b80141c52cb872323be3912cfe3435a066ace341"
    lines: "228-335"
    symbol: "Default Signing, Alternative Signing (cSHAKE128/SHAKE128/multi-party), Verification, and Batch Verification"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L228-L335"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1.md"
    blob: "b80141c52cb872323be3912cfe3435a066ace341"
    lines: "536-615"
    symbol: "Rationale for message size, DPA key masking, pubkey in mask/nonce, rejection nonce, alternative cXOFs, and 128-bit batch randomizers"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L536-L615"
links:
  - type: "part-of"
    target: "PIN-EXT-ext-waystone-pr3-secp521r1"
  - type: "cites"
    target: "SPC-waystone-pr3-encodings-xsha256"
  - type: "cites"
    target: "SPC-waystone-pr1-script-exec-budget"
  - type: "cites"
    target: "SPC-hashstone-p521-schnorr"
license: "MIT"
---

# secp521r1 Schnorr (PR 3): Signing, 256-Bit Challenge Verification, and Batch Verification

Pinned read-only via `PIN-EXT-ext-waystone-pr3-secp521r1` (`BitcoinWaystone/bips PR 3`). Covers `Sign(sk, m, a)` (`len(m) < 2^32 - 132`, `mask = xSHA256_{secp521r1-schnorr/aux}(a || point_to_bytes(P), 66)`, `t = int_to_bytes(d, 66) XOR mask`, 521-bit nonce rejection `k == 0 or k >= n`, mandatory `Verify` self-check), `cSHAKE128` and 168-byte padded `SHAKE128` alternatives, MuSig2/FROST security-proof gaps under a 256-bit challenge space vs 521-bit scalar group, `Verify` hashing `point_to_bytes(R)` (header `8..11`) rather than `sig[0:66]` (header `24..31`), and `BatchVerify` with 8-byte message-length-prefixed seed inputs and `u - 1` 128-bit randomizers.
