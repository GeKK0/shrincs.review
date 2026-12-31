---
id: "SPC-waystone-pr3-test-vectors"
type: "spec-section"
title: "secp521r1 Schnorr (PR 3): Deterministic vector generator and CSV suites (test-vectors.py, test-vectors.csv, point-test-vectors.csv)"
summary: "SHAKE256-seeded deterministic test-vector generator (test-vectors.py), 103 signing/verification CSV vectors across xSHA256/cSHAKE128/SHAKE128, 13 point-decoding CSV vectors (including X=0, X=p, X=p-1, X=2^520), and Rocq vector converter."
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
    path: "bip-schnorr-secp521r1/test-vectors.py"
    blob: "5077ba93a80ddb587c9e74561c02c623d599dc5b"
    lines: "1-382"
    symbol: "Test vector generator for signing, verification, invalid seckeys, and point decoding"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.py#L1-L382"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1/test-vectors.csv"
    blob: "19e3b5c375ef343b4fcf527fca55dc70e9d5fa51"
    lines: "1-104"
    symbol: "103 secp521r1 Schnorr signing, verification, and invalid-seckey CSV vectors"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/test-vectors.csv#L1-L104"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1/point-test-vectors.csv"
    blob: "853f2742c462aac7bb69d3df2c5c1b12f9f0d480"
    lines: "1-14"
    symbol: "13 point_from_bytes edge-case CSV vectors"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/point-test-vectors.csv#L1-L14"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py"
    blob: "5b91ad92ab7d70f4cac26f214af90de07bf125da"
    lines: "1-131"
    symbol: "CSV-to-Rocq test vector code generator"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1/spec/rocq/test-vectors-to-rocq.py#L1-L131"
links:
  - type: "part-of"
    target: "PIN-EXT-ext-waystone-pr3-secp521r1"
  - type: "cites"
    target: "SPC-waystone-pr3-python-ref"
  - type: "cites"
    target: "SPC-waystone-pr3-lean4-spec"
  - type: "cites"
    target: "SPC-waystone-pr3-rocq-spec-equiv"
license: "MIT"
---

# secp521r1 Schnorr (PR 3): Vector Generator and CSV Test Vector Suites

Pinned read-only via `PIN-EXT-ext-waystone-pr3-secp521r1` (`BitcoinWaystone/bips PR 3`). Covers `test-vectors.py`, `test-vectors.csv` (103 vectors across `xSHA256`, `cSHAKE128`, `SHAKE128`, header combinations `24..31`, Keccak 168-byte and `xSHA256` 255/256-byte block boundaries, `x(R) < 2^512`, `k = 0` with `x(R) = 0`, invalid headers/scalars/points/seckeys), `point-test-vectors.csv` (13 point-decoding vectors), and negative/boundary vector coverage gaps (such as `BatchVerify` vectors, wrong byte lengths, `s = 0` valid/invalid cases, `x(R) = 2^520`, and `n < s < 2^521 - 1`).
