---
id: FND-337812
type: finding
title: Coinbase nLockTime becomes a 1985 timestamp at height 500,000,001 on a one-second signet
summary: With -signetblocktime=1 accepted, CreateNewBlock sets coinbase nLockTime to nHeight - 1. At height 500,000,001 this is 500,000,000, at or above LOCKTIME_THRESHOLD, so it is a 1985 Unix timestamp, not a height, and the non-final sequence no longer makes the coinbase non-final before its block.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.12
  guardrail_encountered: false
created: '2026-12-30'
updated: '2026-12-30'
license: MIT
baseline: R4
task: TASK-999102
lease: LSE-387632
finding_type: impl-bug
claim: At shrincsnet/bitcoin-dev commit d8b78453361927175ce9c3c4465bd9294659f26a, ReadSigNetArgs accepts -signetblocktime=1 on a custom signet (src/chainparams.cpp L123-133) and BlockAssembler::CreateNewBlock sets coinbaseTx.nLockTime = static_cast<uint32_t>(nHeight - 1) without checking LOCKTIME_THRESHOLD (src/node/miner.cpp L211), so at height 500,000,001 the coinbase nLockTime is 500,000,000, at or above the 500,000,000 threshold, and is interpreted as a Unix timestamp (1985-11-05) rather than a block height. Because the signet genesis time is 1,598,918,400 (src/kernel/chainparams.cpp L546), validation via IsFinalTx (src/validation.cpp L4212-4216) treats the coinbase as final at every height, so the MAX_SEQUENCE_NONFINAL setting at miner.cpp L182 no longer makes the coinbase non-final before its own block.
targets:
- COD-net-node-signet-blocktime-option
- IMP-net-node
claimed_severity: low
severity_argument: 'policy/severity.yaml low row: a deviation with no plausible path to a broken property. On a permitted one-second custom signet, from height 500,000,001 the coinbase nLockTime is a 1985 timestamp and the coinbase is final at every height, so the stated timelock-enforcement comment and the BIP54-style non-finality property no longer hold. Block validity still passes because IsFinalTx compares the timestamp against the signet median time past, the numeric value still equals nHeight - 1, and the height remains bound in the coinbase scriptSig by BIP34; the trigger is an edge height reached only after about 15.84 years at one second per block, which makes it low rather than informational or a null result.'
assumptions:
- A custom signet node is started with -signetchallenge and -signetblocktime=1; ReadSigNetArgs accepts 1 because 1 is positive, at most 1,209,600, and divides 1,209,600.
- The locktime threshold and two-domain interpretation stated in src/script/interpreter.cpp L1982-1992 also govern IsFinalTx at this commit; the same-commit file src/consensus/tx_verify.cpp L23-43 confirms the branch.
- The custom signet's median time past remains above 500,000,000 because the signet genesis time is 1,598,918,400.
evidence: 'Pinned files at PIN-R4-net-node (shrincsnet/bitcoin-dev d8b78453361927175ce9c3c4465bd9294659f26a), blobs recomputed with git hash-object: src/node/miner.cpp 358df02a2005145132e5f9aae26a6a6c1884c7e4 (L180-212; the lead''s lines 178 and 209 are L182 and L211 at this commit); src/chainparams.cpp bd45bd37a4cd259f6d081c286c6cfaf9fe4b66a7 (L123-133); src/kernel/chainparams.cpp 485b51301810b5da4cb362e265fe582821df3d91 (L521-522, L546); src/script/interpreter.cpp 2f3989308d270872db9e1c869b9084d232eb8925 (L1982-1992); test/functional/test_framework/script.py 4db7bd882bbd698b400f2241ea2a0bcd2a36f683 (L29, LOCKTIME_THRESHOLD = 500000000); src/validation.cpp eba2764918c84faf84d79da5546a1df8e25420a5 (L4208-4216); src/test/transaction_tests.cpp 95c09c65e77876e811fead8877e0f140eeaaa24d (L1189-1208 tests IsFinalTx only at height 100, below the threshold). Same-commit files outside the manifest path list, cited in prose only: src/consensus/tx_verify.cpp blob e580a9d2947b82500aca6037de75ab2877f42736
  (L23-43: IsFinalTx takes the timestamp branch when nLockTime >= LOCKTIME_THRESHOLD) and src/primitives/transaction.h blob f1bd8fe7ae025cc45167eb97c23ab5c38dde9ac6 (L77-83: SEQUENCE_FINAL 0xffffffff, MAX_SEQUENCE_NONFINAL 0xfffffffe). Ran python3 check_threshold.py: TIMESPAN=1209600 accepts 1; signet genesis 1598918400 is 2020-09-01; height 500,000,000 gives nLockTime 499,999,999 (height domain), height 500,000,001 gives 500,000,000 (timestamp domain, 1985-11-05T00:53:20Z), and both are final at the signet median time past; 500,000,001 / (365.25*24*3600) = 15.84 years. No node was built or run.'
finder_confidence: 0.93
prior_art: GRV-192766 established that ReadSigNetArgs accepts -signetblocktime=1 with no floor; this check follows that accepted spacing to CreateNewBlock and the coinbase nLockTime threshold crossing. GRV-100535 recorded the miner.cpp coinbase assignments and concluded no defect, but did not examine LOCKTIME_THRESHOLD or height 500,000,001. GRV-105430 recorded that validation checks coinbase finality only through IsFinalTx, not exact nLockTime equality; this check shows that above the threshold the generic check still accepts the coinbase because the crossed value is a past timestamp. FND-331506 records a different effect of a one-second custom signet (the mempool fee floor gate); neither it nor GRV-192766 reaches the coinbase locktime domain boundary.
pins:
- pin: PIN-R4-net-node
  path: src/node/miner.cpp
  blob: 358df02a2005145132e5f9aae26a6a6c1884c7e4
  lines: 180-212
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/node/miner.cpp#L180-L212
- pin: PIN-R4-net-node
  path: src/chainparams.cpp
  blob: bd45bd37a4cd259f6d081c286c6cfaf9fe4b66a7
  lines: 123-133
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/chainparams.cpp#L123-L133
- pin: PIN-R4-net-node
  path: src/kernel/chainparams.cpp
  blob: 485b51301810b5da4cb362e265fe582821df3d91
  lines: 521-522
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/kernel/chainparams.cpp#L521-L522
- pin: PIN-R4-net-node
  path: src/kernel/chainparams.cpp
  blob: 485b51301810b5da4cb362e265fe582821df3d91
  lines: '546'
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/kernel/chainparams.cpp#L546
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 1982-1992
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L1982-L1992
- pin: PIN-R4-net-node
  path: test/functional/test_framework/script.py
  blob: 4db7bd882bbd698b400f2241ea2a0bcd2a36f683
  lines: '29'
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/test_framework/script.py#L29
- pin: PIN-R4-net-node
  path: src/validation.cpp
  blob: eba2764918c84faf84d79da5546a1df8e25420a5
  lines: 4208-4216
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/validation.cpp#L4208-L4216
- pin: PIN-R4-net-node
  path: src/test/transaction_tests.cpp
  blob: 95c09c65e77876e811fead8877e0f140eeaaa24d
  lines: 1189-1208
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/transaction_tests.cpp#L1189-L1208
links:
- type: about
  target: COD-net-node-signet-blocktime-option
- type: cites
  target: GRV-192766
- type: cites
  target: FND-331506
- type: cites
  target: GRV-100535
- type: cites
  target: GRV-105430
---

# Coinbase nLockTime becomes a 1985 timestamp at height 500,000,001 on a one-second signet

## What the text says

In src/node/miner.cpp, lines 182 and 211, CreateNewBlock gives the coinbase input a non-final sequence, commenting "Make sure timelock is enforced", and sets nLockTime to nHeight - 1. src/script/interpreter.cpp, lines 1982-1992, distinguishes lock-by-blockheight from lock-by-blocktime by whether nLockTime is below LOCKTIME_THRESHOLD; test/functional/test_framework/script.py, line 29, sets that threshold at 500,000,000. src/chainparams.cpp, lines 123-133, accepts one-second custom signet spacing, stored at src/kernel/chainparams.cpp, lines 521-522.

## The issue

This is about the SHRINCSNET node, not the SHRINCS scheme. At height 500,000,001, nHeight - 1 is 500,000,000, so the coinbase locktime is read as a Unix timestamp in 1985, not a block height. The signet genesis time is 1,598,918,400 (src/kernel/chainparams.cpp, line 546), so median time past is above that timestamp; src/validation.cpp, lines 4208-4216, finds the coinbase final at every height, and the non-final sequence no longer makes it non-final before its block.

## Does it matter

A one-second custom signet reaches height 500,000,001 in about 15.84 years. The block remains valid and the numeric value still equals height minus one, so this is an edge-case loss of height-based non-finality, not a break of validity or uniqueness; BIP34 still binds the height in the coinbase scriptSig.

## What would fix it

State the boundary in the miner comment and test heights 500,000,000 and 500,000,001. If height-based non-finality is required, it needs a separate rule: values at or above 500,000,000 cannot be height locks, and clamping would stop the value equalling height minus one.

## Words I introduce

Height-based non-finality: a coinbase that is not final at a block height below its own because nLockTime is read as a block height and is not below that height. Unix timestamp: a time value in seconds since 1970-01-01, the lock-by-blocktime reading of nLockTime.

# Working notes for LSE-387632 (TASK-999102, baseline R4)

## Question

On a 1-second custom signet, does `coinbaseTx.nLockTime` cross
`LOCKTIME_THRESHOLD` into a timestamp lock at height 500,000,001?

## Answer

Yes. At the pinned commit, `BlockAssembler::CreateNewBlock` sets
`coinbaseTx.nLockTime = static_cast<uint32_t>(nHeight - 1)` (src/node/miner.cpp
L211), with `nSequence = CTxIn::MAX_SEQUENCE_NONFINAL` (L182). The threshold is
500,000,000 (test/functional/test_framework/script.py L29); values below it are
lock-by-blockheight and values at or above it are lock-by-blocktime
(src/script/interpreter.cpp L1982-1992; IsFinalTx in same-commit
src/consensus/tx_verify.cpp L23-43). At height 500,000,001, `nHeight - 1` is
exactly 500,000,000, so the coinbase locktime switches from block-height
semantics to Unix-timestamp semantics (1985-11-05T00:53:20Z).

Because the signet genesis time is 1,598,918,400 (src/kernel/chainparams.cpp
L546, 2020-09-01), every block's median time past is above 500,000,000.
`ContextualCheckBlock` passes `nHeight` and the median-time-past cutoff to
`IsFinalTx` for every transaction (src/validation.cpp L4208-4216), so from
height 500,000,001 the coinbase is final at every height. The non-final
sequence no longer makes the coinbase non-final before its own block. Below
the threshold it did: at height N < 500,000,001, nLockTime = N - 1 is a height
and is not below an earlier block height M <= N - 1.

The lead's line numbers 178 and 209 are off by four and two lines at this
commit; the statements are at src/node/miner.cpp L182 and L211. `nSequence` and
`nLockTime` are also mirrored into the IPC coinbase template at L183 and L212.

## Why this is a low finding, not null-result

The behaviour happens on a permitted configuration (`-signetblocktime=1`,
accepted by ReadSigNetArgs at src/chainparams.cpp L123-133 because 1 divides
1,209,600; stored as `nPowTargetSpacing` at src/kernel/chainparams.cpp
L521-522). The code's own comment at miner.cpp L182 says the non-final
sequence makes sure the timelock is enforced, and a BIP54-style coinbase rule
relies on nLockTime = height - 1 making the coinbase non-final before its
block. From height 500,000,001 that property is lost: the value is a 1985
timestamp already below every signet block time.

It is not a validity or uniqueness break in this fork: the coinbase still
passes IsFinalTx because the timestamp is below median time past, the numeric
value still equals nHeight - 1, and BIP34 binds the block height in the
coinbase scriptSig (validation.cpp L4219-4225). GRV-105430 also records that
validation has no exact coinbase nLockTime check. The defect is the silent
domain change / loss of height-based non-finality at a rare edge height
(~15.84 years at 1 s/block), which fits the low row: a deviation with no
plausible path to a broken property.

## Pinned facts (PIN-R4-net-node, shrincsnet/bitcoin-dev d8b78453361927175ce9c3c4465bd9294659f26a)

| File | Blob | Lines |
|---|---|---|
| src/node/miner.cpp | 358df02a2005145132e5f9aae26a6a6c1884c7e4 | 180-212 |
| src/chainparams.cpp | bd45bd37a4cd259f6d081c286c6cfaf9fe4b66a7 | 123-133 |
| src/kernel/chainparams.cpp | 485b51301810b5da4cb362e265fe582821df3d91 | 521-522, 546 |
| src/script/interpreter.cpp | 2f3989308d270872db9e1c869b9084d232eb8925 | 1982-1992 |
| test/functional/test_framework/script.py | 4db7bd882bbd698b400f2241ea2a0bcd2a36f683 | 29 |
| src/validation.cpp | eba2764918c84faf84d79da5546a1df8e25420a5 | 4208-4216 |
| src/test/transaction_tests.cpp | 95c09c65e77876e811fead8877e0f140eeaaa24d | 1189-1208 |

Same-commit files read but outside the manifest path list (prose evidence
only): src/consensus/tx_verify.cpp blob
e580a9d2947b82500aca6037de75ab2877f42736 L23-43 and
src/primitives/transaction.h blob
f1bd8fe7ae025cc45167eb97c23ab5c38dde9ac6 L77-83.

## Recompute

`python3 check_threshold.py` output:

- TIMESPAN=1209600, accepted `-signetblocktime=1`: True
- signet genesis time=1598918400 (2020-09-01T00:00:00+00:00)
- height=499999998 nLockTime=499999997 domain=height final_at_signet_MTP=True
- height=500000000 nLockTime=499999999 domain=height final_at_signet_MTP=True
- height=500000001 nLockTime=500000000 domain=timestamp date=1985-11-05 final_at_signet_MTP=True
- height=500000002 nLockTime=500000001 domain=timestamp date=1985-11-05 final_at_signet_MTP=True
- 500,000,000 Unix time: 1985-11-05T00:53:20+00:00
- years at 1 s/block to height 500,000,001: 15.84

No node was built or run. Test coverage checked:
src/test/transaction_tests.cpp L1189-1208 tests IsFinalTx only with
nLockTime = 100 at height 100, below the threshold; no pinned test covers the
coinbase locktime at heights 500,000,000 and 500,000,001.

## Prior work considered

- GRV-192766: confirms `-signetblocktime=1` is accepted with no floor. This
  check follows that accepted configuration to the coinbase locktime domain
  boundary.
- GRV-100535: records miner.cpp L182/L211 and says no defect (no underflow),
  but does not examine `LOCKTIME_THRESHOLD`.
- GRV-105430: records validation checks coinbase finality only through
  `IsFinalTx`, not exact nLockTime equality; here the timestamp branch still
  accepts the coinbase.
- FND-331506: another effect of 1-second custom signet spacing (mempool fee
  floor gate), not the coinbase locktime.
- FND-275573, FND-276037, FND-291755, FND-292040, FND-331515, FND-335016,
  GRV-186447, GRV-188218, GRV-188376, GRV-192853: option parsing/help/other
  custom-spacing effects, none on coinbase nLockTime.
- GRV-048205, GRV-051063: BIP-54 coinbase equality/uniqueness context, not
  the threshold crossing at this pin.


## Script check_threshold.py

```python
#!/usr/bin/env python3
"""Recompute the coinbase nLockTime domain boundary at height 500,000,001."""
import datetime

THRESHOLD = 500_000_000          # test/functional/test_framework/script.py L29
TIMESPAN = 14 * 24 * 60 * 60     # src/chainparams.cpp L128
GENESIS_TIME = 1_598_918_400     # src/kernel/chainparams.cpp L546

# ReadSigNetArgs: value > 0, <= TIMESPAN and divides TIMESPAN
assert 1 <= 1 <= TIMESPAN and TIMESPAN % 1 == 0

def lock_domain(nlock):
    return "height" if nlock < THRESHOLD else "timestamp"

def is_final(nlock, height, block_time, sequence):
    if nlock == 0:
        return True
    cutoff = height if nlock < THRESHOLD else block_time
    if nlock < cutoff:
        return True
    return sequence == 0xFFFFFFFF

print(f"TIMESPAN={TIMESPAN}, accepted -signetblocktime=1: {TIMESPAN % 1 == 0}")
print(f"signet genesis time={GENESIS_TIME} ({datetime.datetime.fromtimestamp(GENESIS_TIME, datetime.UTC).isoformat()})")
for height in (499_999_998, 500_000_000, 500_000_001, 500_000_002):
    nlock = (height - 1) & 0xFFFFFFFF
    domain = lock_domain(nlock)
    # A signet block's MTP is at least the genesis time, far above 500,000,000.
    block_time = GENESIS_TIME
    final = is_final(nlock, height, block_time, 0xFFFFFFFE)
    print(f"height={height} nLockTime={nlock} domain={domain} date={datetime.datetime.fromtimestamp(nlock, datetime.UTC).date()} final_at_signet_MTP={final}")

nlock = THRESHOLD
print(f"500,000,000 Unix time: {datetime.datetime.fromtimestamp(THRESHOLD, datetime.UTC).isoformat()}")
print(f"threshold - 1 is height: {lock_domain(THRESHOLD - 1)}; threshold is timestamp: {lock_domain(THRESHOLD)}")
print(f"years at 1 s/block to height 500,000,001: {500_000_001 / (365.25 * 24 * 3600):.2f}")
```
