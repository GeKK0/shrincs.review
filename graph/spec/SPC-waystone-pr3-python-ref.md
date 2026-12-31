---
id: "SPC-waystone-pr3-python-ref"
type: "spec-section"
title: "secp521r1 Schnorr (PR 3): Python 3 reference implementation (reference.py)"
summary: "Pure-Python reference implementation of secp521r1 affine arithmetic, 1-byte header point/scalar/signature codecs, xSHA256, Keccak-f[1600]/cSHAKE128/SHAKE128 cXOFs, schnorr_seckey_gen, schnorr_pubkey_gen, schnorr_sign, schnorr_verify, and CSV test runner."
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
    path: "bip-schnorr-secp521r1/reference.py"
    blob: "f72163cf3874a793a030723451eb064e5e990e71"
    lines: "1-414"
    symbol: "Pure Python 3 reference implementation and CSV vector verifier"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/reference.py#L1-L414"
links:
  - type: "part-of"
    target: "PIN-EXT-ext-waystone-pr3-secp521r1"
  - type: "cites"
    target: "SPC-waystone-pr3-encodings-xsha256"
  - type: "cites"
    target: "SPC-waystone-pr3-sign-verify-batch"
  - type: "cites"
    target: "SPC-waystone-pr3-test-vectors"
license: "MIT"
---

# secp521r1 Schnorr (PR 3): Python 3 Reference Implementation (`reference.py`)

Pinned read-only via `PIN-EXT-ext-waystone-pr3-secp521r1` (`BitcoinWaystone/bips PR 3`). Covers `bip-schnorr-secp521r1/reference.py` (`point_add`, 521-bit fixed-loop `point_mul`, `point_from_bytes`, `scalar_from_bytes_checked`, `sig_from_bytes`, `xsha256`, `keccak_f1600`, `cshake128`, `cxof_shake128`, `schnorr_sign`, `schnorr_verify`, absence of `BatchVerify` in `reference.py`, `assert` vs `ValueError` exception contracts, and `len(msg) < 2^32 - 132` vs `len(msg) < 2^32` boundary parity with the prose BIP and Lean/Rocq specs).
