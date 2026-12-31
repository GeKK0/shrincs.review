---
id: "SPC-waystone-pr3-encodings-xsha256"
type: "spec-section"
title: "secp521r1 Schnorr (PR 3): Curve parameters, xSHA256 cXOF, and 66B/131B object-typed header encodings"
summary: "Waystone secp521r1 Schnorr notation, xSHA256 MGF1-like SHA-256 cXOF (len(x)<2^32, l<=2^37), 1-byte object-typed header encodings (66B pubkey 0x08..0x0B, 66B seckey 0x10/0x14, 131B signature 0x18..0x1F), valid X=0 points, infinity sentinel, and SEC 1 conversion."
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
    lines: "42-227"
    symbol: "Overview, Notation, xSHA256, Encodings, Secret Key Generation, and Public Key Generation"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L42-L227"
  - pin: "PIN-EXT-ext-waystone-pr3-secp521r1"
    path: "bip-schnorr-secp521r1.md"
    blob: "b80141c52cb872323be3912cfe3435a066ace341"
    lines: "445-535"
    symbol: "Rationale for full-point encoding, header byte types, xSHA256 indifferentiability/PRF, HKDF comparison, infinity encoding, and square roots"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/4e6529a7e412a38498730c7822c78ea8332fe367/bip-schnorr-secp521r1.md#L445-L535"
links:
  - type: "part-of"
    target: "PIN-EXT-ext-waystone-pr3-secp521r1"
  - type: "cites"
    target: "CON-bitcoin-waystone"
  - type: "cites"
    target: "SPC-nist-sp800-186-p521"
  - type: "cites"
    target: "SPC-hashstone-p521-schnorr"
  - type: "cites"
    target: "CON-ecc-primitives-p521-vs-decaf448"
license: "MIT"
---

# secp521r1 Schnorr (PR 3): `xSHA256` cXOF and 66B/131B Object-Typed Encodings

Pinned read-only via `PIN-EXT-ext-waystone-pr3-secp521r1` (`BitcoinWaystone/bips PR 3`). Covers NIST P-521 parameters (`p = 2^521 - 1`, `n`, `b`, `G`), `xSHA256_name(x, l)` prefix-free length-framed MGF1 construction and tag non-reuse rule vs `hash_name`, the shared 1-byte header encoding (`bit 0 = x>>520`, `bit 1 = y&1`, `bit 2 = s>>520`, `bit 3 = has_point`, `bit 4 = has_scalar`, `bits 5..7 = 0`) yielding canonical 66-byte keys and 131-byte signatures, valid `X = 0` curve points, `X = n` infinity sentinel convention, and conversion to/from 67-byte SEC 1 compressed public keys.
