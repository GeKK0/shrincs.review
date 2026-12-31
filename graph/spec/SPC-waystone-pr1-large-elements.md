---
id: "SPC-waystone-pr1-large-elements"
type: "spec-section"
title: "Wayscript (PR 1): 6,000-byte witness element cap and >520-byte read/copy opcode prohibition"
summary: "Wayscript 6,000-byte initial witness stack limit (unchanged 520-byte script push limit) and consensus rule forbidding any executed opcode other than OP_SIZE and signature opcodes from reading or copying elements >520 bytes while permitting stack/altstack moves and drops."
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
    lines: "217-239"
    symbol: "Wayscript Script execution: 2. Large elements specification and opcode table"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L217-L239"
  - pin: "PIN-EXT-ext-waystone-pr1-wayscript"
    path: "bip-wayscript.md"
    blob: "bbe36819e707c2c717e83e26086d982b05427224"
    lines: "515-606"
    symbol: "Rationale for 6,000-byte cap, unchunked signatures, OP_SIZE exception, and Invariants 1 & 2"
    permalink: "https://github.com/BitcoinWaystone/bips/blob/411ae09456b249a0410ce0a06d2600cd4137f228/bip-wayscript.md#L515-L606"
links:
  - type: "part-of"
    target: "PIN-EXT-ext-waystone-pr1-wayscript"
  - type: "cites"
    target: "SPC-waystone-pr1-script-exec-budget"
  - type: "cites"
    target: "SPC-hashstone-tapscript-c2"
  - type: "cites"
    target: "CON-checksigmux"
license: "MIT"
---

# Wayscript (PR 1): 6,000-Byte Witness Element Cap and Large-Element (>520B) Rule

Pinned read-only via `PIN-EXT-ext-waystone-pr1-wayscript` (`BitcoinWaystone/bips PR 1`). Covers the 6,000-byte initial witness element limit (accommodating 5,973-byte `0x43` stateless hybrid signatures), 520-byte in-script push limit, semantic definitions of opcode *reads* and *copies*, exact per-opcode failure conditions (`OP_TUCK`, `OP_OVER`, `OP_2OVER`, `OP_PICK`, `OP_ROLL`, `OP_IF`/`OP_NOTIF`, `OP_IFDUP`, `OP_SUCCESSx`, unexecuted branches, final BIP342 cleanstack/truthiness evaluation), Miniscript `j:` and `s:` wrapper compatibility, and contrast with Hashstone's `SharedStackItem` memoization assumption.
