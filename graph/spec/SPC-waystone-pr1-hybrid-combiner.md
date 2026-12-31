---
id: "SPC-waystone-pr1-hybrid-combiner"
type: "spec-section"
title: "Wayscript (PR 1): Sequential TapCombine hybrid combiner, SUF-CMA security, and SHRINCS state hazards"
summary: "Wayscript sequential signature nesting m_{i+1} = hash_TapCombine(m_i || sig_i) (BHMS17 / Bird-of-Prey), SUF-CMA preservation when the final component is strongly unforgeable, single-signer constraint, and SHRINCS state-counter reuse hazard under randomized ECC components."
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
    lines: "82-104"
    symbol: "Hybrid keys design and sequential combining"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L82-L104"
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "199-208"
    symbol: "Sequential TapCombine message chaining and component verification"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L199-L208"
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "292-301"
    symbol: "Security properties of TapCombine and hybrid SHRINCS state reuse prohibition"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L292-L301"
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "467-514"
    symbol: "Rationale for hybrid keys, sequential combining, single-signer rule, and SHRINCS state counter hazard"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L467-L514"
links:
  - type: "part-of"
    target: "PIN-EXT-ext-waystone-pr1-wayscript"
  - type: "cites"
    target: "SPC-waystone-pr1-key-types"
  - type: "cites"
    target: "SPC-waystone-pr1-script-exec-budget"
  - type: "cites"
    target: "SPC-bip363-shrincs"
  - type: "cites"
    target: "CON-bitcoin-state-reuse"
license: "MIT"
---

# Wayscript (PR 1): Sequential `TapCombine` Hybrid Combiner and State Safety

Pinned read-only via `PIN-EXT-ext-waystone-pr1-wayscript` (`BitcoinWaystone/bips PR 1`). Analyzes the sequential combiner `m_1 = m`, `m_{i+1} = hash_TapCombine(m_i || sig_i)`, EUF-CMA and SUF-CMA reductions under collision resistance / QROM, component ordering (`secp256k1`, `secp521r1`, `SHRINCS`), interaction with non-unique randomized ECC nonces when re-signing with a stateful BIP 363 SHRINCS component, and cross-key prefix-sharing splicing resistance.
