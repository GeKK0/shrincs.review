---
id: "SPC-waystone-pr3-rocq-spec-equiv"
type: "spec-section"
title: "secp521r1 Schnorr (PR 3): Rocq formal specification (Secp521r1Schnorr.v, Fast.v) and Lean 4/Rocq equivalence proof"
summary: "Rocq 9 formalization (Secp521r1Schnorr.v), proven-equivalent fast arithmetic (Fast.v), Restricted.lean intermediate bridge, and Equivalence.lean + Equivalence.v cross-assistant equivalence theorems via lean4export and rocq-lean-import."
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
    path: "bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v"
    blob: "aaf2c527dfb18a65ebb5b352f79c331d08886204"
    lines: "1-577"
    symbol: "Rocq formal specification of secp521r1 Schnorr"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/rocq/Secp521r1Schnorr.v#L1-L577"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1/spec/rocq/Fast.v"
    blob: "e5b57923c1f3759df8f6654cfcceb2c570750a9f"
    lines: "1-707"
    symbol: "Fast Rocq arithmetic and equivalence theorems for vector execution"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/rocq/Fast.v#L1-L707"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/Restricted.lean"
    blob: "f492ce3266351a9d9a11aaa102abc961030a3171"
    lines: "1-473"
    symbol: "Restricted Lean 4 translatable intermediate specification"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/Restricted.lean#L1-L473"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/Equivalence.lean"
    blob: "defa49219372a701b0352f7f885e711eb3b838c5"
    lines: "1-835"
    symbol: "Lean 4 equivalence proofs between Secp521r1Schnorr.lean and Restricted.lean"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/Equivalence.lean#L1-L835"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/Equivalence.v"
    blob: "4adb8fc4dca2803f81ebda470964118651f259f8"
    lines: "1-221"
    symbol: "Rocq equivalence theorems between imported Restricted.lean and Secp521r1Schnorr.v"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/proofs/rocq-lean4-equiv/Equivalence.v#L1-L221"
links:
  - type: "part-of"
    target: "PIN-EXT-ext-waystone-pr3-secp521r1"
  - type: "cites"
    target: "SPC-waystone-pr3-lean4-spec"
  - type: "cites"
    target: "SPC-waystone-pr3-encodings-xsha256"
  - type: "cites"
    target: "SPC-waystone-pr3-sign-verify-batch"
license: "MIT"
---

# secp521r1 Schnorr (PR 3): Rocq Specification and Lean 4/Rocq Equivalence Proofs

Pinned read-only via `PIN-EXT-ext-waystone-pr3-secp521r1` (`BitcoinWaystone/bips PR 3`). Covers `spec/rocq/Secp521r1Schnorr.v`, `spec/rocq/Fast.v`, and the 15 proof files in `proofs/rocq-lean4-equiv/` (`Restricted.lean`, `Equivalence.lean`, `Equivalence.v`, `Sha256Equiv.v`, `KeccakEquiv.v`, `CurveEquiv.v`, `EncodingEquiv.v`, `SchemeEquiv.v`, `Bytes.v`, `NatBits.v`, `NatLemmas.v`, `IntLemmas.v`, `ListLemmas.v`, `Logic.v`, `Prelude.v`), including trusted translation boundaries (`lean4export`, `rocq-lean-import`, definitional UIP, disabled universe checks on `Acc`/`WellFounded`), embedding domains (`0..255` byte lists, UTF-8 tags), and correspondence to the prose BIP.
