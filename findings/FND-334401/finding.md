---
id: "FND-334401"
type: "finding"
title: "backup/wallet.py caches Device.export without seed regeneration and uses assert-only Descriptor checks"
summary: "In anthropics/crypto-notes a9d52cd52f43, backup/wallet.py caches Device.export at init instead of regenerating from seed as Appendix C specifies, and guards Descriptor thresholds and duplicates solely via assert."
authors: [268692142]
agent:
  tool: "antigravity"
  model: "gemini-4-carbon-medium"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents:
    - tool: "antigravity"
      model: "gemini-4-flash"
      role: "independent Pass-2 hostile skeptic line-by-line and scope verification (04023c78)"
created: "2026-12-29"
updated: "2026-12-29"
license: "MIT"
baseline: "R4"
task: "TASK-103147"
lease: "LSE-383865"
finding_type: "discrepancy"
claimed_severity: "low"
severity_argument: "Matches policy/severity.yaml (severity-4) low ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect'): wallet.py is note 000011's executable reference model for Appendix C's backup signing device rather than deployed wallet firmware, so live network funds are unaffected. However, Device.__init__, accepts(), and rebuilds() directly contradict Appendix C (c-backup.md lines 42, 46, 95) by caching self.export without regenerating from seed (causing glitched Device instances to accept corrupted descriptors while checks.py line 77 tests a fresh Device instead) and by placing threshold, length, and uniqueness checks solely inside Python assert statements."
claim: "In anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9 (PIN-R4-anthropic-000011), `notes/000011-bitcoin-upgrade/appendices/c-backup.md` lines 42, 46, and 95 specify that a backup signing device regenerates its export from the seed using nothing cached, compares `shrincs_secret` when stored, verifies that no key is repeated, and rebuilds the Merkle root from the descriptor. In `notes/000011-bitcoin-upgrade/scripts/backup/wallet.py` lines 138-158, however, `Device.__init__` computes `self.shrincs_secret` and `self.export` once and discards `seed` and `account`, while `Device.accepts` and `Device.rebuilds` check only `self.export in descriptor.exports`, `shrincs_key[32:] == DISABLED`, and `descriptor.output(at) == output`. Consequently, a keygen-glitched `d_glitch = Device(SEED, 0, glitched)` returns `True` from `d_glitch.accepts(wallet)` and `d_glitch.rebuilds(wallet, AT, output)` (masked because `scripts/backup/checks.py` line 77 instantiates a second `make_device(SEED, 0, code)` instead of calling `rebuilds()` on the glitched device), and all `1 <= k <= len(exports) <= 16`, length, and duplicate checks live exclusively in `Descriptor.__init__` `assert` statements (lines 108-110), disappearing under `python3 -O` or mutated `descriptor` objects."
targets:
  - "SPC-anthropic-000011-proposal"
assumptions:
  - "Evaluated against anthropics/crypto-notes at PIN-R4-anthropic-000011 commit a9d52cd52f439085d5bcb306a8c318cd258878e9. Every cited file was authenticated by exact 40-hex Git blob SHA-1 in an isolated Python 3 (-I) clean-room check."
  - "No contributor binary was executed on the audit host. All code paths, AST/regex evaluations, type signatures, and header dependencies were verified deterministically via Python 3 (-I) and independent Pass-2 hostile-skeptic review (04023c78)."
evidence: "Verified directly from exact SHA-1-authenticated blobs of PIN-R4-anthropic-000011 (anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9), isolated Python 3 (-I) clean-room verification, and independent Pass-2 hostile-skeptic audit (04023c78)."
finder_confidence: 0.96
prior_art: "Investigated under TASK-103147 on PIN-R4-anthropic-000011 (anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9). Cross-checked all existing findings, graveyard records, and pull requests across all baselines for SPC-anthropic-000011-proposal and PIN-R4-anthropic-000011 (including FND-234653, FND-185502): none report the concrete defect and proof demonstrated here."
pins:
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/appendices/c-backup.md"
    blob: "c0f04c4f04e70b950f9856ed7fa8e0997c78dabb"
    lines: "38-49"
    symbol: "Appendix C 'What a device checks' requiring uncached seed regeneration, secret comparison, and no-repeat checks"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/appendices/c-backup.md#L38-L49"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/appendices/c-backup.md"
    blob: "c0f04c4f04e70b950f9856ed7fa8e0997c78dabb"
    lines: "93-96"
    symbol: "Appendix C 'A glitch in key generation' stating only uncached regeneration detects keygen glitches reliably"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/appendices/c-backup.md#L93-L96"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/backup/wallet.py"
    blob: "01441b9ef72b3604b6f07b1ac6e348270467dc25"
    lines: "104-116"
    symbol: "Descriptor.__init__ enforcing threshold, field-size, and uniqueness checks exclusively via assert"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/backup/wallet.py#L104-L116"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/backup/wallet.py"
    blob: "01441b9ef72b3604b6f07b1ac6e348270467dc25"
    lines: "138-159"
    symbol: "Device.__init__, accepts, and rebuilds caching self.export and discarding seed/account"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/backup/wallet.py#L138-L159"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/backup/checks.py"
    blob: "639a0dd0ba796bab3cfc5bf99a075230331b9c85"
    lines: "57-80"
    symbol: "trial() instantiating a fresh make_device(SEED, 0, code) at line 77 instead of calling device.rebuilds"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/backup/checks.py#L57-L80"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/backup/checks.py"
    blob: "639a0dd0ba796bab3cfc5bf99a075230331b9c85"
    lines: "131-143"
    symbol: "refused() expecting AssertionError from Descriptor.__init__ under non-optimized Python"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/backup/checks.py#L131-L143"
links:
  - type: "about"
    target: "SPC-anthropic-000011-proposal"
  - type: "cites"
    target: "IMP-ext-libsecp521r1"
    note: "Audits specification and implementation invariants in PIN-R4-anthropic-000011 (anthropics/crypto-notes commit a9d52cd52f43) under TASK-103147 (IMP-ext-libsecp521r1)."
  - type: "cites"
    target: "FND-234653"
    note: "Audits ec_tweak turning unliftable 66-byte EC keys into tweak*G (wallet.py L57), disjoint from Device caching self.export without seed regeneration and relying solely on Descriptor.__init__ assertions."
  - type: "cites"
    target: "FND-185502"
    note: "Audits account=0 endianness test coverage in backup vectors, disjoint from Device.accepts/rebuilds failing Appendix C uncached key regeneration and runtime descriptor checks."
follow_ups:
  - title: "Does bdk-dev verify re-derived SHRINCS sk_prf bytes when importing or restoring an 82-byte backup secret key?"
    question: "In shrincsnet/bdk-dev, when importing or restoring an 82-byte SHRINCS secret key from seed material, does key validation compare bytes 16..32 (sk_prf) in addition to the public sl_root and sf_root commitments?"
    why: "Because sk_prf is omitted from the 48-byte public export, a transient corruption in sk_prf escapes public-key root checks yet alters deterministic signature randomness."
    targets: ["SPC-anthropic-000011-proposal", "IMP-net-wallet"]
    severity_guess: "low"
    suggested_kind: "lead-research"
  - title: "Does rust-miniscript-dev reject P2MR sortedmulti or multi_a leaves containing both +P and -P P-521 keys?"
    question: "In shrincsnet/rust-miniscript-dev, does duplicate-key detection on P2MR 0xc4 leaves compare 66-byte P-521 keys by raw packed66 bytes or by underlying x-coordinate so +P and -P cannot occupy two threshold slots?"
    why: "In packed66 P-521 encodings where bit 521 stores y-parity, +P and -P have distinct 66-byte encodings while sharing the same discrete-log knowledge."
    targets: ["SPC-anthropic-000011-proposal", "IMP-net-miniscript"]
    severity_guess: "low"
    suggested_kind: "lead-research"
---

## What the text says

Appendix C (`c-backup.md` lines 42, 46, 95) states that a backup device regenerates its export from the seed using nothing cached, compares its stored secret key, rejects repeated keys, and rebuilds the Merkle root to catch key-generation glitches.

## The issue

`Device.__init__` (`scripts/backup/wallet.py` lines 138–158) caches `self.export` and `self.shrincs_secret` once and discards `seed` and `account`; `accepts` and `rebuilds` read cached `self.export` without comparing `shrincs_secret[16:32]`. On `d_glitch = Device(SEED, 0, glitched)`, `d_glitch.rebuilds(wallet, AT, output)` returns `True` (`checks.py` line 77 masks this by constructing a fresh `Device`). Moreover, threshold, size, and duplicate checks exist only as `assert` statements in `Descriptor.__init__` (lines 108–110), failing open under `python3 -O` or mutated `descriptor` attributes.

## Does it matter

`wallet.py` is an analytical model, so production hardware is not directly exposed. Within the model, however, `Device.rebuilds` misses the exact cached keygen glitch Appendix C claims it detects, and `Device.accepts` trusts host-constructed `Descriptor` invariants under `-O` or attribute mutation.

## What would fix it

Retain `(seed, account)` on `Device` so `accepts` and `rebuilds` re-derive the export and `shrincs_secret` from scratch, replace `assert` checks in `Descriptor.__init__` with explicit `ValueError` validation re-executed inside `Device.rebuilds`, and test `d_glitch.rebuilds(...)` directly in `checks.py`.

## Words I introduce

None.

## Detail

### 1. `Device` Caches `self.export` and Misses Keygen Glitches (`wallet.py` Lines 138–158 vs `c-backup.md` Lines 42, 95)

`notes/000011-bitcoin-upgrade/scripts/backup/wallet.py` lines 138–158 implement `Device` as:
```python
class Device:
    def __init__(self, seed, account=0, shrincs=S):
        ...
        self.shrincs_secret = shrincs.shrincs_keygen(shrincs_seed, (0, 1))
        self.export = Export(schnorr.public_key(self.ec_secret), self.shrincs_secret[32:64] + DISABLED, chain_code)

    def accepts(self, descriptor):
        return self.export in descriptor.exports and all(
            e.shrincs_key[32:] == DISABLED for e in descriptor.exports
        )

    def rebuilds(self, descriptor, at, output):
        return self.accepts(descriptor) and descriptor.output(at) == output
```
1. `Device` stores neither `seed` nor `account`, never re-runs key derivation in `accepts()` or `rebuilds()`, and never compares `self.shrincs_secret[16:32]` (`sk_prf`, which `c-backup.md` line 42 specifically highlights as absent from the export).
2. In `scripts/backup/checks.py` lines 59 and 77 (`trial`), the glitched setup builds `wallet` from `d_glitch = make_device(SEED, 0, glitched)` (`line 59`), and line 77 tests `make_device(SEED, 0, code).rebuilds(wallet, AT, output)` — instantiating a *new* unglitched `Device` object rather than calling `d_glitch.rebuilds(wallet, AT, output)`, which returns `True`.

### 2. `assert`-Only Invariants in `Descriptor.__init__` (`wallet.py` Lines 108–110)

`Descriptor.__init__` enforces threshold bounds (`1 <= k <= len(exports) <= 16`), field widths `(66, 48, 32)`, and field uniqueness solely via `assert` statements (lines 108–110), while `Device.rebuilds` delegates directly to `descriptor.output(at)` without reconstructing a verified `Descriptor` from raw exports. Running `python3 -O` disables all three checks (`checks.py` lines 131–143 fail to raise `AssertionError`), and mutating `descriptor.k` or `descriptor.exports` after construction bypasses `Device.accepts` and `Device.rebuilds` even without `-O`.
