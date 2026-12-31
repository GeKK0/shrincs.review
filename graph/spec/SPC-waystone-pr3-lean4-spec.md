---
id: "SPC-waystone-pr3-lean4-spec"
type: "spec-section"
title: "secp521r1 Schnorr (PR 3): Lean 4 formal specification (Secp521r1Schnorr.lean & TestVectors.lean)"
summary: "Lean 4 core-library formalization of FIPS 180-4 SHA-256, FIPS 202 / SP 800-185 Keccak/SHAKE128/cSHAKE128, secp521r1 affine arithmetic, header encodings, Sign, Verify, BatchVerify, and vector tests."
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
    path: "bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean"
    blob: "6f7e5214068f05ca13903cb59fdc33bdf378f653"
    lines: "1-458"
    symbol: "Lean 4 formal specification of secp521r1 Schnorr"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean#L1-L458"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1/spec/lean4/TestVectors.lean"
    blob: "e68c3c2542e4ffe9c34e3d6841a0e18fec99ee5d"
    lines: "1-85"
    symbol: "Lean 4 CSV test vector runner"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/lean4/TestVectors.lean#L1-L85"
links:
  - type: "part-of"
    target: "PIN-EXT-ext-waystone-pr3-secp521r1"
  - type: "cites"
    target: "SPC-waystone-pr3-encodings-xsha256"
  - type: "cites"
    target: "SPC-waystone-pr3-sign-verify-batch"
  - type: "cites"
    target: "SPC-waystone-pr3-rocq-spec-equiv"
license: "MIT"
---

# secp521r1 Schnorr (PR 3): Lean 4 Formal Specification

Pinned read-only via `PIN-EXT-ext-waystone-pr3-secp521r1` (`BitcoinWaystone/bips PR 3`). Covers `bip-schnorr-secp521r1/spec/lean4/Secp521r1Schnorr.lean` and `TestVectors.lean`, including totalized `Option`/`Bool` boundary preconditions (`xSHA256` input/length preconditions, `cSHAKE128` empty `N`/`S` comment vs function body, `cxof_shake128` tag-length `167 - len tag` natural subtraction, `point_to_bytes .infinity` sentinel mapping, and `BatchVerify` input-size assertions).
