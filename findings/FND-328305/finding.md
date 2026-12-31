---
id: FND-328305
type: finding
title: A null transaction pointer is accepted unchecked and dereferenced by all six checker methods
summary: Constructors accept a null transaction pointer unchecked while all six check methods dereference it; MissingDataBehavior handles only missing fields. With valid inputs a check crashes; production callers pass non-null and the sole null caller is a fuzz target that calls only verify overrides.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.12
  guardrail_encountered: false
created: '2026-12-29'
updated: '2026-12-29'
license: MIT
baseline: R4
task: TASK-993170
lease: LSE-377046
finding_type: impl-bug
claim: Both GenericTransactionSignatureChecker constructors accept and store txToIn without asserting non-null, and CachingTransactionSignatureChecker forwards it unchecked; all six check methods dereference it, while MissingDataBehavior handles only missing amount and precomputed data. Constructing with nullptr and calling a check with otherwise valid inputs reaches a null dereference; production callers pass non-null and the sole nullptr caller is a fuzz target that calls only verify overrides.
targets:
- COD-hashstone-pr7-sigcache
- COD-hashstone-pr7-tapscript-c2
claimed_severity: low
severity_argument: 'A direct caller that constructs GenericTransactionSignatureChecker or CachingTransactionSignatureChecker with a null transaction pointer and then invokes any check method reaches a null dereference: CheckLockTime reads txTo->nLockTime at interpreter.cpp lines 1941-1948, CheckSequence reads txTo->vin[nIn].nSequence at line 1972, and the four signature checks pass *txTo to SignatureHash or SignatureHashSchnorr at lines 1847, 1876, 1898, and 1923, where the transaction is read at line 1620 or 1724. All 96 manifest files at this pin show production and test constructions passing address-of or reference-derived non-null values, and the sole nullptr construction is the out-of-manifest script_sigcache fuzz target, which calls only the verify overrides. The defect therefore has no plausible path to a broken consensus property and no node path crashes; under the low row it is still a concrete consequence (a crash in a directly constructed helper or future caller on a named input).'
assumptions:
- The class requires a live, non-null transaction for the duration of any check; the four verify overrides are the only methods that do not read it, so a check method called on a nullptr-built checker is an unchecked precondition violation.
- The 96-file manifest enumerated in sources.txt for PIN-EXT-ext-hashstone-rest is the set of citable pinned files; src/test/fuzz/script_sigcache.cpp is outside that manifest and was read only at the same commit by its recomputed blob hash e78259a08f6cbdc54a3abdb0f05b4c4bd961cc7a.
- 'No compilation or runtime execution was needed: the dereference of a null pointer follows directly from the unchecked pointer stored in the constructor and read by the check bodies.'
evidence: 'Read at PIN-EXT-ext-hashstone-rest (bitcoin-hashstone/bitcoin commit b469e9c9409301429f46a1fbeda005df702e7ca0), recomputing each git blob hash: src/script/interpreter.h f4d6ea0391e301f09bc3eb04680e8da3b3a525ab (MissingDataBehavior 334-341; members and both constructors 347-366; CheckLockTime/CheckSequence declarations 371-372), src/script/interpreter.cpp 49112ff94aa1f95e4c4afdda35a0b3d1d7162330 (HandleMissingData 1590-1600; SignatureHashSchnorr cache check 1621-1623 after assert(in_pos < tx_to.vin.size()) at 1620; CheckECDSASignature 1831-1853 with *txTo at 1847; CheckSchnorrSignature 1856-1881 with txdata guard 1875 and *txTo at 1876; CheckP521Signature 1884-1903 with guard 1897 and *txTo at 1898; CheckShrincsSignature 1906-1928 with guard 1922 and *txTo at 1923; CheckLockTime 1931-1965 reading txTo->nLockTime at 1941-1948 and txTo->vin at 1961; CheckSequence 1968-2012 reading txTo->vin at 1972 and txTo->version at 1976; SignatureHash assert at 1724), src/script/sigcache.h ffb13df3e43093859f67051fc9bbb22eed55452b
  (constructor line 76 forwarding txToIn and ASSERT_FAIL), src/script/sigcache.cpp 97e351b85fd6b2c5f683f785d6c9e34c6cf34f75 (verify overrides 90-131 use only sighash, key, signature, and never txTo), and src/validation.cpp 616cda9f587e724789f6bfb419216575eb89798f (line 2021 CScriptCheck passes ptxTo). I parsed the 96 paths listed under PIN-EXT-ext-hashstone-rest in sources.txt and grepped them for TransactionSignatureChecker constructions: all use &tx, &m_txto, &txConst, &txSpend, &input/&inputi, indexed addresses, ptxTo, or tx.get(), never nullptr. At the same commit, outside the manifest, src/test/fuzz/script_sigcache.cpp (blob e78259a08f6cbdc54a3abdb0f05b4c4bd961cc7a) line 40 is the only conditional nullptr construction; lines 41-55 call only VerifySchnorrSignature and VerifyECDSASignature with a supplied sighash and never a Check method. Commands used: nl -ba and git hash-object on the pinned files, plus a Python grep of the manifest paths parsed from sources.txt. No code was executed.'
finder_confidence: 0.88
prior_art: 'GRV-175950 established the split between the six check methods that dereference txTo and the four verify overrides that ignore it, and raised this follow-up without choosing a remedy. GRV-184763 and GRV-182390 showed that direct construction with null txTo reaches the sighash dereference and that no in-tree production caller supplies null; GRV-184763 treated a constructor assertion as hardening of an internal precondition and not a reachable defect. GRV-185883 showed CheckLockTime and CheckSequence likewise assume a non-null transaction, and GRV-175277 noted that a null would crash in sighash and raised the constructor-assertion question. This check differs by treating the unchecked constructor precondition as a low-severity implementation defect with a named crash, and by answering the three-way question: an assertion at construction covers all six methods at one point, taking a reference would enforce the same precondition but change every caller, and routing a null pointer
  through MissingDataBehavior is the wrong place; the sole null caller today is the out-of-manifest fuzz target, which already builds a transaction and calls only the verify overrides.'
pins:
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.h
  blob: f4d6ea0391e301f09bc3eb04680e8da3b3a525ab
  lines: 334-341
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.h#L334-L341
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.h
  blob: f4d6ea0391e301f09bc3eb04680e8da3b3a525ab
  lines: 347-366
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.h#L347-L366
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 1590-1600
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L1590-L1600
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 1602-1623
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L1602-L1623
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 1831-1928
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L1831-L1928
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 1931-2012
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L1931-L2012
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/sigcache.h
  blob: ffb13df3e43093859f67051fc9bbb22eed55452b
  lines: 69-82
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/sigcache.h#L69-L82
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/sigcache.cpp
  blob: 97e351b85fd6b2c5f683f785d6c9e34c6cf34f75
  lines: 90-131
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/sigcache.cpp#L90-L131
- pin: PIN-EXT-ext-hashstone-rest
  path: src/validation.cpp
  blob: 616cda9f587e724789f6bfb419216575eb89798f
  lines: 2016-2028
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/validation.cpp#L2016-L2028
links:
- type: about
  target: COD-hashstone-pr7-sigcache
- type: cites
  target: GRV-175950
- type: cites
  target: GRV-184763
- type: cites
  target: GRV-182390
- type: cites
  target: GRV-185883
- type: cites
  target: GRV-175277
---

# A null transaction pointer is accepted unchecked and dereferenced by all six checker methods

## What the text says

The generic checker's constructors store txTo untested (interpreter.h, lines 365-366), and the caching checker forwards it unchanged (sigcache.h, line 76). MissingDataBehavior is documented for missing transaction data (interpreter.h, lines 334-341) and consulted for a negative amount, null txdata, and an unready cache (interpreter.cpp, lines 1621-1622, 1845, 1875, 1897, 1922). All six check methods dereference txTo without a null test (interpreter.cpp, lines 1847, 1876, 1898, 1923, 1941-1962, 1972-1976).

## The issue

This is an implementation defect, not a SHRINCS defect. A null transaction pointer is the one missing-data input outside the facility: construction accepts it silently, while every check method requires a transaction and dereferences it. The facility covers absent fields a checker can continue past; a null transaction removes the object all six methods read.

## Does it matter

A direct caller that constructs with null and calls a check method with valid inputs reaches a null dereference, for example in CheckLockTime or a signature check's sighash. Every production caller passes a real transaction, and the only null construction is a fuzz target calling only verify overrides, so no node path crashes and no security property changes.

## What would fix it

Assert non-null in both generic constructors, covering the caching constructor and all six checks, and have that fuzz caller pass the transaction it already builds. A reference would make null impossible but changes every caller. Routing through the missing-data facility is wrong: a null transaction is a caller precondition, not data the checker can proceed without, and six guards would make a construction error a mode-dependent assert or false result.

## Words I introduce

None.

# Working notes for LSE-377046 (TASK-993170, LEAD-auto-GRV-175950-2)

## Question

The follow-up from GRV-175950 asks whether a null transaction pointer belongs in the
`MissingDataBehavior` facility, or should instead be asserted at construction or made
impossible by taking a reference, and which of the three fits callers that pass null today.

## Files checked

Pin `PIN-EXT-ext-hashstone-rest`, bitcoin-hashstone/bitcoin at
`b469e9c9409301429f46a1fbeda005df702e7ca0` (96-file manifest from `sources.txt`):

- `src/script/interpreter.h` (blob `f4d6ea0391e301f09bc3eb04680e8da3b3a525ab`)
  - `MissingDataBehavior` documented at lines 334-341 as behavior "when dealing with
    missing transaction data".
  - Members at 349-355: `const T* txTo`, `const MissingDataBehavior m_mdb`,
    `const PrecomputedTransactionData* txdata`.
  - Constructors at 365-366 store `txToIn` directly with no null test; the second stores
    `&txdataIn` (reference, so precomputed data cannot be null in that form).
  - Six check methods declared at 367-372: ECDSA, Schnorr, P-521, SHRINCS, LockTime, Sequence.
- `src/script/interpreter.cpp` (blob `49112ff94aa1f95e4c4afdda35a0b3d1d7162330`)
  - `HandleMissingData` at 1590-1600: `ASSERT_FAIL` asserts, `FAIL` returns false.
  - `SignatureHashSchnorr` at 1602-1623: `assert(in_pos < tx_to.vin.size())` at 1620,
    then cache readiness test at 1621-1623; missing/ready flags are the only route to
    `HandleMissingData` there.
  - ECDSA check 1831-1853: amount guard 1845, then `SignatureHash(..., *txTo, ...)` 1847.
  - Schnorr check 1856-1881: `txdata` guard 1875, `*txTo` at 1876.
  - P-521 check 1884-1903: `txdata` guard 1897, `*txTo` at 1898.
  - SHRINCS check 1906-1928: `txdata` guard 1922, `*txTo` at 1923.
  - `CheckLockTime` 1931-1965: reads `txTo->nLockTime` at 1941-1948 and
    `txTo->vin[nIn]` at 1961.
  - `CheckSequence` 1968-2012: reads `txTo->vin[nIn]` at 1972 and `txTo->version` at 1976.
- `src/script/sigcache.h` (blob `ffb13df3e43093859f67051fc9bbb22eed55452b`)
  - `CachingTransactionSignatureChecker` constructor line 76 forwards `txToIn` to the base
    with `MissingDataBehavior::ASSERT_FAIL`; no null test.
- `src/script/sigcache.cpp` (blob `97e351b85fd6b2c5f683f785d6c9e34c6cf34f75`)
  - Four verify overrides at 90-131 use only `sighash`, signature, key and cache; none
    reads `txTo`.
- `src/validation.cpp` (blob `616cda9f587e724789f6bfb419216575eb89798f`)
  - Consensus `CScriptCheck` passes `ptxTo` at line 2021.
- `src/test/fuzz/script_sigcache.cpp` at the same commit, outside the 96-file manifest
  (blob recomputed as `e78259a08f6cbdc54a3abdb0f05b4c4bd961cc7a`)
  - Line 40 constructs the caching checker with `mutable_transaction ? &tx : nullptr`.
  - Line 35 always constructs a `CTransaction tx` (empty if deserialization failed), so a
    non-null transaction object is available even when the optional is empty.
  - Lines 41-55 call only `VerifySchnorrSignature` / `VerifyECDSASignature` with a supplied
    sighash and never a `Check*` method.

## Caller census

Parsed the 96 paths listed under `PIN-EXT-ext-hashstone-rest` in `sources.txt` and grepped
for `TransactionSignatureChecker` constructions. All constructions in the manifest use
address-of or reference-derived values (`&tx`, `&m_txto`, `&txConst`, `&txSpend`,
`&input`/`&inputi`, indexed addresses, `ptxTo`, or `tx.get()` after earlier dereferences).
None passes `nullptr`. The sole null construction found is the out-of-manifest fuzz target
above, which never reaches a check method.

## Answer to the three-way question

- Routing a null transaction pointer through `MissingDataBehavior`: wrong fit. The enum
  covers absent fields/precomputed data that a checker can continue past with an assert or
  invalid result. A null transaction removes the object all six check methods read. Routing
  it would require six guards and would turn a construction precondition violation into a
  runtime assert/false result, and the caching subclass always uses `ASSERT_FAIL` anyway.
- Assert at construction: minimal correct fix. An assertion in both generic constructors
  covers all six check methods and the caching subclass at one point, preserves the pointer
  API, and catches the error before any check can dereference it. The one fuzz caller that
  passes null today can be changed to pass the transaction it already builds (`tx`); it
  only calls the verify overrides and does not rely on the null value.
- Take a reference: makes null impossible at compile time, but ripples to every caller
  because current call sites pass pointers. It fits the same callers only after changing
  them all; stronger structurally, larger change than the assertion.

## Outcome rationale

The earlier GRV-184763 null result observed the same unchecked pointer and direct null
dereference, but treated a constructor assertion as non-actionable hardening because no
in-tree production path reaches it. Under the task's rule that a missing assert/check in
shipped code and code going wrong on a named input (a crash) are defects, this is filed as
a low-severity implementation defect: direct construction with null and any check method
reaches a null dereference, while all production callers pass non-null and the sole null
caller never calls a check method. No compiler/runtime execution was needed or done.
