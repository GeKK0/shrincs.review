---
id: FND-337076
type: finding
title: No unit test exercises the FAIL missing-data return of the P-521 and SHRINCS checks
summary: At bitcoin-hashstone/bitcoin b469e9c9 no unit test builds a checker with MissingDataBehavior::FAIL and calls CheckP521Signature or CheckShrincsSignature; a flipped FAIL return passes every pinned test yet treats missing txdata as a valid signature.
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
task: TASK-998608
lease: LSE-386831
finding_type: vector-gap
claim: At bitcoin-hashstone/bitcoin b469e9c9409301429f46a1fbeda005df702e7ca0 (PIN-EXT-ext-hashstone-rest), no pinned unit test constructs a transaction signature checker with MissingDataBehavior::FAIL and calls CheckP521Signature or CheckShrincsSignature on a null or unready txdata; the sole src/test occurrence of FAIL is a direct SignatureHashSchnorr call at src/test/script_tests.cpp line 1705 with ready txdata. Changing HandleMissingData (src/script/interpreter.cpp lines 1596-1597) so the FAIL arm returns true instead of false passes every pinned test while treating missing transaction data as a valid signature in the signing and PSBT callers, contrary to the documented MissingDataBehavior::FAIL contract (src/script/interpreter.h line 340).
targets:
- COD-hashstone-pr7-tapscript-c2
claimed_severity: informational
assumptions:
- PIN-EXT-ext-hashstone-rest is bitcoin-hashstone/bitcoin commit b469e9c9409301429f46a1fbeda005df702e7ca0; blob hashes of the cited source and test files were recomputed with git hash-object and match the pinned tree.
- The 96 paths listed for PIN-EXT-ext-hashstone-rest in sources.txt are the pinned set. The full pinned tree was also searched under src/test at the same commit to answer the lead's 'any src/test file' wording; the same single FAIL occurrence was found.
- 'No C++ or node binary was built or run. The census and the wrong-version argument are static: a test that never invokes HandleMissingData with MissingDataBehavior::FAIL is unaffected by changing only that arm''s return value.'
- The wrong version considered is a one-line flip of the documented FAIL return value, not a special case at an unreachable input; the current pinned code is correct and no runtime bug is claimed.
evidence: 'Read at PIN-EXT-ext-hashstone-rest (bitcoin-hashstone/bitcoin b469e9c9409301429f46a1fbeda005df702e7ca0), blobs recomputed with git hash-object: src/script/interpreter.h f4d6ea0391e301f09bc3eb04680e8da3b3a525ab (MissingDataBehavior lines 337-341; constructors 365-366); src/script/interpreter.cpp 49112ff94aa1f95e4c4afdda35a0b3d1d7162330 (HandleMissingData 1590-1600; SignatureHashSchnorr ready check 1621-1623; EvalChecksigTapscript 368-423 with dispatch at 404-411; CheckP521Signature 1884-1903; CheckShrincsSignature 1906-1928); src/script/sign.cpp 2eadb594a55c05ed5bae20d6632366d81e0d7e55 (FAIL constructors 40-51, DataFromTransaction 869, SignTransaction 1077); src/psbt.cpp 222fe2cee5f843b91126c16349eff29067a97275 (null-txdata FAIL branch 579-583). Test census using census.py over all 17 manifest src/test files and the full pinned src/test tree: the only MissingDataBehavior::FAIL occurrence is src/test/script_tests.cpp:1705, BOOST_CHECK(SignatureHashSchnorr(sighash, sed, tx, txinpos,
  hashtype, SigVersion::TAPROOT, txdata, MissingDataBehavior::FAIL)), with txdata filled at script_tests.cpp:1661; it never calls a checker or HandleMissingData''s guard. The c2 unit tests miss the case: pq_script_assets_tests.cpp 59-62 builds PrecomputedTransactionData with txdata.Init(tx, prevouts) and a CachingTransactionSignatureChecker (ASSERT_FAIL), and 75-122 replays rows; p521_tests.cpp 134-158 and shrincs_tests.cpp 159-189 build CachingTransactionSignatureChecker and call VerifyP521Signature/VerifyShrincsSignature directly, bypassing CheckP521Signature/CheckShrincsSignature; large_stack_item_tests.cpp 36-48 uses MockChecker overriding CheckShrincsSignature; script_tests.cpp 140,150 and transaction_tests.cpp 96,455 use ASSERT_FAIL; fuzz/script_flags.cpp 54-59 builds ready txdata with ASSERT_FAIL; script_tests.cpp 1729 only computes a 0xc2 tapleaf hash. Pinned c2 functional tests have no signing, PSBT or VerifyScript path and run node validation with ready data. Wrong-version check:
  changing HandleMissingData at interpreter.cpp 1596-1597 from return false to return true for FAIL changes no pinned unit test, because none constructs a checker with FAIL or reaches the null/unready guard under FAIL; yet it makes the null-txdata guard at 1897 and 1922, and the unready guard at 1621, treat a missing-data signature as valid in sign.cpp and psbt.cpp callers. Commands: python3 -I census.py; nl -ba on pinned files; grep for MissingDataBehavior::FAIL, CheckP521Signature, CheckShrincsSignature in src/test and test/functional. No C++ was compiled or run.'
finder_confidence: 0.9
prior_art: 'GRV-208118 raised this follow-up after comparing the three checkers and reporting that a null txdata leaves the error code unchanged; it did not search the unit tests. GRV-127201 already answered the factual part: no pinned unit test runs CheckP521Signature or CheckShrincsSignature with FAIL and null or unready txdata, and all script test checkers are built with ASSERT_FAIL or initialised txdata; it treated the gap as coverage only with no divergence to detect, whereas this record applies the wrong-version test and files the missing FAIL-result coverage as an informational defect. GRV-122426 mapped a false SignatureHashSchnorr, including FAIL with unready data, to the scheme hash-type error and noted the null path sets no code; this record adds that no test covers either checker''s FAIL outcome and that a flipped FAIL return passes every pinned test. GRV-195350''s compiled probe confirms the null-txdata FAIL return value and untouched serror at runtime but does not examine test
  coverage. GRV-196676 reports the TAPSCRIPT_C2, key-size and non-empty SHRINCS asserts, not missing-data behavior. FND-194609 reports the signer''s misleading hash-type error when precomputed data is unready under FAIL; this record concerns the missing unit test for the null-txdata FAIL result, not the RPC error string. FND-188649 reports DummySignatureChecker omitting the P-521 and SHRINCS overrides and leaving serror unset; this record concerns GenericTransactionSignatureChecker''s null-txdata FAIL branch and its absent test. FND-195500 reports absent 5,777/5,778-byte stateful-indicator rows in the shared 0xc2 vectors; it does not address missing-data FAIL tests. FND-195845 reports that no functional test relays a P-521 or SHRINCS spend to the mempool and mines it; that is the functional relay and cache path, not unit coverage of FAIL. FND-197123 reports no functional test pins the cached stateless SHRINCS weight-boundary charge; it is unrelated to missing-data FAIL. FND-302602 reports
  an omitted discourage-flag case in the R2 unit test tapscript_c2_tests.cpp; that file does not exist at b469e9c9 and its case is a policy flag, not FAIL. The pre-existing GRV-127201 also links GRV-122426 for the default checker construction; this record verifies the pinned test files independently and extends the judgment to the wrong-version test.'
pins:
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.h
  blob: f4d6ea0391e301f09bc3eb04680e8da3b3a525ab
  lines: 334-341
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.h#L334-L341
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 1590-1600
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L1590-L1600
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 1884-1903
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L1884-L1903
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 1906-1928
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L1906-L1928
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 368-423
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L368-L423
- pin: PIN-EXT-ext-hashstone-rest
  path: src/test/script_tests.cpp
  blob: c5e716eabb322c20ac170a89c7de72d31771cde7
  lines: 1660-1706
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/test/script_tests.cpp#L1660-L1706
- pin: PIN-EXT-ext-hashstone-rest
  path: src/test/script_tests.cpp
  blob: c5e716eabb322c20ac170a89c7de72d31771cde7
  lines: 129-151
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/test/script_tests.cpp#L129-L151
- pin: PIN-EXT-ext-hashstone-rest
  path: src/test/pq_script_assets_tests.cpp
  blob: be665dc9f96bfee5ac12eb9f8e6eb0bba1ff159c
  lines: 49-63
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/test/pq_script_assets_tests.cpp#L49-L63
- pin: PIN-EXT-ext-hashstone-rest
  path: src/test/pq_script_assets_tests.cpp
  blob: be665dc9f96bfee5ac12eb9f8e6eb0bba1ff159c
  lines: 75-122
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/test/pq_script_assets_tests.cpp#L75-L122
- pin: PIN-EXT-ext-hashstone-rest
  path: src/test/p521_tests.cpp
  blob: 25a5f59ba526a5bcf89c447cb55fa53303ce40b3
  lines: 120-159
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/test/p521_tests.cpp#L120-L159
- pin: PIN-EXT-ext-hashstone-rest
  path: src/test/shrincs_tests.cpp
  blob: 3a19b08443ac488d26941524a088a7ae595e4a2e
  lines: 134-189
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/test/shrincs_tests.cpp#L134-L189
- pin: PIN-EXT-ext-hashstone-rest
  path: src/test/large_stack_item_tests.cpp
  blob: 4f3797fbca5c7a3d8903924486b6bd93447bdbe3
  lines: 35-48
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/test/large_stack_item_tests.cpp#L35-L48
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/sign.cpp
  blob: 2eadb594a55c05ed5bae20d6632366d81e0d7e55
  lines: 40-52
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/sign.cpp#L40-L52
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/sign.cpp
  blob: 2eadb594a55c05ed5bae20d6632366d81e0d7e55
  lines: 859-874
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/sign.cpp#L859-L874
- pin: PIN-EXT-ext-hashstone-rest
  path: src/psbt.cpp
  blob: 222fe2cee5f843b91126c16349eff29067a97275
  lines: 576-584
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/psbt.cpp#L576-L584
- pin: PIN-EXT-ext-hashstone-rest
  path: src/test/transaction_tests.cpp
  blob: dd08046e9a5e0212a4dc76c27bac6e1548936b60
  lines: 87-100
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/test/transaction_tests.cpp#L87-L100
- pin: PIN-EXT-ext-hashstone-rest
  path: src/test/fuzz/script_flags.cpp
  blob: 1fcdfc0d34a814581c0d49e1ea99a4f4c874c0e3
  lines: 50-62
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/test/fuzz/script_flags.cpp#L50-L62
links:
- type: about
  target: COD-hashstone-pr7-tapscript-c2
- type: cites
  target: GRV-208118
- type: cites
  target: GRV-127201
- type: cites
  target: GRV-122426
- type: cites
  target: GRV-195350
- type: cites
  target: FND-194609
- type: cites
  target: FND-188649
- type: cites
  target: FND-195500
- type: cites
  target: FND-195845
- type: cites
  target: FND-197123
- type: cites
  target: FND-302602
- type: cites
  target: GRV-196676
---

# No unit test exercises the FAIL missing-data return of the P-521 and SHRINCS checks

## What the text says

The header documents MissingDataBehavior::FAIL as 'Just act as if the signature was invalid' (src/script/interpreter.h, lines 337-341). CheckP521Signature and CheckShrincsSignature return HandleMissingData(m_mdb) when txdata is null (src/script/interpreter.cpp, lines 1897 and 1922), and HandleMissingData returns false under FAIL (lines 1590-1600). EvalChecksigTapscript treats a false signature check as a failed spend (lines 404-411).

## The issue

This is about one implementation, not the SHRINCS scheme itself. No test under src/test constructs a signature checker with MissingDataBehavior::FAIL and calls CheckP521Signature or CheckShrincsSignature on a null or unready txdata. The only test use of FAIL is a direct SignatureHashSchnorr call with ready transaction data (src/test/script_tests.cpp, line 1705). The P-521 and SHRINCS tests either call the verifiers directly or build a checker with ASSERT_FAIL and ready data. The error code left unchanged on the null-txdata return is not fixed by any quoted text; the false result is.

## Does it matter

A checker changed to return true for missing transaction data under FAIL would treat the signature as valid instead of invalid, changing the result in the signing and PSBT callers that use FAIL, while every test under src/test still passes. The documented FAIL result is therefore left untested. This is an informational test-coverage defect in the implementation, not a defect in the current checker.

## What would fix it

Add a unit test that builds GenericTransactionSignatureChecker without transaction data and with MissingDataBehavior::FAIL, calls CheckP521Signature and CheckShrincsSignature with valid-length signatures, and asserts that both return false. A second case with unready precomputed transaction data would cover the other FAIL route.

## Words I introduce

I use 'unit test' for the Boost test cases under src/test, and 'false result' for a check method returning false.

# TASK-998608 — working notes

## Lead

Question (treated as data): in bitcoin-hashstone/bitcoin at b469e9c9, does any `src/test` file construct
`GenericTransactionSignatureChecker` with null or unready txdata and call `CheckP521Signature` or
`CheckShrincsSignature` with `MissingDataBehavior::FAIL`, asserting a false return and a recorded error?
The lead suggests a defect if none does, on the ground that the unset error code is untested.

Pin: `PIN-EXT-ext-hashstone-rest`, commit `b469e9c9409301429f46a1fbeda005df702e7ca0`.
All paths/lines below are from the 96-file manifest for that pin in `sources.txt` unless noted.

## Answer

Yes, the factual question is already answered by GRV-127201: **no pinned unit test does this**. I verified the
census independently and it holds, including across the full pinned `src/test` tree:

- The only `MissingDataBehavior::FAIL` occurrence anywhere under `src/test` is
  `src/test/script_tests.cpp:1705`:
  `BOOST_CHECK(SignatureHashSchnorr(sighash, sed, tx, txinpos, hashtype, SigVersion::TAPROOT, txdata, MissingDataBehavior::FAIL));`
  `txdata` is filled at line 1661 (`txdata.Init(tx, {utxos}, true)`), so the ready guard at
  `src/script/interpreter.cpp:1621` is not taken. This call is not a checker call and never reaches
  `CheckP521Signature` or `CheckShrincsSignature`.
- `src/test/pq_script_assets_tests.cpp:59-62` builds ready data with `txdata.Init(tx, prevouts)` and a
  `CachingTransactionSignatureChecker` (which passes `ASSERT_FAIL`, `src/script/sigcache.h:76`). It replays the
  stored rows at lines 75-122 and never constructs a `FAIL` checker.
- `src/test/p521_tests.cpp:134-158` and `src/test/shrincs_tests.cpp:159-189` construct
  `CachingTransactionSignatureChecker` but call `VerifyP521Signature` / `VerifyShrincsSignature` directly;
  they bypass `CheckP521Signature` / `CheckShrincsSignature` and the null-txdata guard.
- `src/test/large_stack_item_tests.cpp:36-48` uses `MockChecker`, which overrides
  `CheckShrincsSignature` (and `CheckSchnorrSignature`) itself; it does not call the pinned methods.
- `src/test/script_tests.cpp:140,150`, `src/test/transaction_tests.cpp:96,455`, and
  `src/test/fuzz/script_flags.cpp:54-59` construct checkers with `ASSERT_FAIL` (and the fuzz target fills
  txdata). `src/test/script_tests.cpp:1729` only computes a `0xc2` tapleaf hash.
- Pinned `0xc2` functional tests (`feature_tapscript_c2.py`, `feature_p521_tapscript.py`, `feature_p2mr.py`)
  contain no signing, PSBT or `VerifyScript` path and exercise node validation with ready data/ASSERT_FAIL.

## The two-question test for an untested behaviour

**1. What requires the behaviour?**
`src/script/interpreter.h:337-341` documents `MissingDataBehavior::FAIL` as
“Just act as if the signature was invalid”. `CheckP521Signature` (interpreter.cpp:1897) and
`CheckShrincsSignature` (interpreter.cpp:1922) call `HandleMissingData(m_mdb)` when `txdata` is null;
`HandleMissingData` (interpreter.cpp:1590-1600) returns false under `FAIL`. So the required outcome is a false
result. The *error code* is not required: no pinned text names an error for missing txdata, and the caller
comment “serror is set” (interpreter.cpp:406,410) does not specify one. The lead's error-code premise alone
would not be a finding.

**2. Which existing test misses the case, and what wrong version passes it?**
No pinned test constructs a checker with `FAIL` at all, so none reaches `HandleMissingData` under `FAIL`.
A plausible wrong version is a one-line flip in the existing `FAIL` arm of `HandleMissingData`
(interpreter.cpp:1596-1597): return true instead of false. This is not a special case planted at an unused
input; it flips the documented missing-data result. Every pinned unit test is unchanged because:

- `script_tests.cpp:1705` has ready txdata and never takes the guard;
- all `0xc2` unit vectors use ready txdata and `ASSERT_FAIL`;
- `p521_tests.cpp` / `shrincs_tests.cpp` bypass the checkers;
- `large_stack_item_tests.cpp` uses its own mock.

Yet the flip changes accept/reject results in the production `FAIL` callers:

- `src/script/sign.cpp:40-51` (transaction signature creator), `859-874` (`DataFromTransaction`, null txdata),
  and `1076-1085` (`SignTransaction`, possibly unready txdata) pass `FAIL`;
- `src/psbt.cpp:576-584` (`PSBTInputSignedAndVerified`) passes `FAIL` and a null or possibly unready txdata;
- the `SignatureHashSchnorr` guard at interpreter.cpp:1621-1623 also uses `HandleMissingData`.

A missing-data signature would be treated as valid instead of invalid in those callers, while every test
under `src/test` stayed green. Both prongs therefore hold for the false result, so this is an informational test-coverage
finding (`vector-gap`).

## Relation to prior records (all listed in `prior`)

- **GRV-208118** (source of this follow-up): compared the three checkers and reported that null txdata leaves
  the error unchanged, but did not search unit tests. This record does.
- **GRV-127201**: already answered the factual no-test question for both null and unready txdata and called
  it “coverage only … no divergence to detect”. This record confirms the census, then applies the
  wrong-version test; the missing FAIL result is a specified requirement left untested, so it is filed as an
  informational finding rather than left as a null.
- **GRV-122426**: established that unready FAIL maps to `SCRIPT_ERR_*_SIG_HASHTYPE` and null txdata leaves
  the code unchanged; did not search tests.
- **GRV-195350**: compiled probe confirming the null-txdata FAIL return and untouched `serror`; no test census.
- **GRV-196676**: asserts on `TAPSCRIPT_C2`, key size and non-empty SHRINCS signature; not missing-data.
- **FND-194609**: signer emits the hash-type error under unready txdata/FAIL; concerns the RPC string, not the
  missing unit test.
- **FND-188649**: `DummySignatureChecker` omits the two new overrides and leaves `serror` unset; different
  class and pathway.
- **FND-195500**: missing 5,777/5,778-byte stateful-indicator vectors; different coverage gap.
- **FND-195845**: no functional test relays and mines a P-521/SHRINCS spend; functional relay/cache path.
- **FND-197123**: no functional test pins the stateless SHRINCS weight boundary; unrelated boundary.
- **FND-302602**: omitted discourage-flag case in R2 `tapscript_c2_tests.cpp` (file absent at b469e9c9).

Also read during the work: FND-168177, FND-185972, FND-186932, FND-187690, FND-194364, FND-323368,
FND-328305, FND-331655, FND-335140, FND-335528, FND-285349, GRV-120466, GRV-120164.

## Method and limits

Wrote and ran `census.py` (in this work folder) with `python3 -I`. It parsed the 96 manifest paths from
`sources.txt`, recomputed blob hashes, searched all manifest `src/test` files and the full pinned `src/test`
tree for `MissingDataBehavior` / `FAIL` / `CheckP521Signature` / `CheckShrincsSignature`, and listed checker
constructions. Output: 96 manifest files, 17 manifest `src/test` files, one `FAIL` hit at
`script_tests.cpp:1705`, all cited blob hashes matched.

No C++ or node binary was built or run. The wrong-version argument is a static derivation from the census:
a change confined to the `FAIL` arm cannot affect a test that never calls `HandleMissingData` with `FAIL`.
Functional tests were checked only by searching the pinned functional files for signing/PSBT/VerifyScript and
c2 markers; no mutated node was run.


## Script census.py

```python
#!/usr/bin/env python3
"""Census of MissingDataBehavior::FAIL and checker constructions in the pinned test tree.

Reads source text only; does not build or run any C++ from the pinned tree.
"""
import hashlib
import re
from pathlib import Path

PIN = Path("pins/bitcoin-hashstone--bitcoin-b469e9c9409301429f46a1fbeda005df702e7ca0")
SOURCES = Path("sources.txt")

# Parse the manifest paths for PIN-EXT-ext-hashstone-rest.
manifest = []
in_rest = False
for line in SOURCES.read_text().splitlines():
    if line.startswith("PIN-EXT-ext-hashstone-rest ="):
        in_rest = True
        continue
    if in_rest and line.startswith("PIN-"):
        break
    if in_rest:
        m = re.match(r"\s+(\S+)\s+\(lines", line)
        if m:
            manifest.append(m.group(1))
print(f"manifest files: {len(manifest)}")
manifest_tests = [p for p in manifest if p.startswith("src/test/")]
print(f"manifest src/test files: {len(manifest_tests)}")


def blob_sha1(path: Path) -> str:
    data = path.read_bytes()
    return hashlib.sha1(f"blob {len(data)}\0".encode() + data).hexdigest()


for rel in ["src/script/interpreter.cpp", "src/script/interpreter.h",
            "src/script/sign.cpp", "src/psbt.cpp", "src/test/script_tests.cpp",
            "src/test/pq_script_assets_tests.cpp", "src/test/p521_tests.cpp",
            "src/test/shrincs_tests.cpp", "src/test/large_stack_item_tests.cpp"]:
    print(f"blob {rel} {blob_sha1(PIN / rel)}")

print("\n-- MissingDataBehavior::FAIL occurrences under full pinned src/test --")
full_test_files = sorted((PIN / "src/test").rglob("*"))
full_hits = []
for p in full_test_files:
    if not p.is_file() or p.suffix not in {".cpp", ".h"}:
        continue
    try:
        text = p.read_text(errors="replace")
    except Exception:
        continue
    for i, line in enumerate(text.splitlines(), 1):
        if "MissingDataBehavior::FAIL" in line:
            rel = p.relative_to(PIN)
            full_hits.append((str(rel), i, line.strip()))
            print(f"{rel}:{i}: {line.strip()}")
println = print
if not full_hits:
    print("none")
print(f"full pinned src/test FAIL hits: {len(full_hits)}")

print("\n-- MissingDataBehavior occurrences in manifest src/test files --")
for rel in manifest_tests:
    p = PIN / rel
    if not p.is_file():
        continue
    for i, line in enumerate(p.read_text(errors="replace").splitlines(), 1):
        if "MissingDataBehavior" in line or "CheckP521Signature" in line or "CheckShrincsSignature" in line:
            print(f"{rel}:{i}: {line.strip()}")

print("\n-- Checker constructions in manifest src/test files --")
for rel in manifest_tests:
    p = PIN / rel
    if not p.is_file() or p.suffix not in {".cpp", ".h"}:
        continue
    text = p.read_text(errors="replace")
    if "SignatureChecker" not in text:
        continue
    for i, line in enumerate(text.splitlines(), 1):
        if "SignatureChecker(" in line or "SignatureChecker{" in line:
            print(f"{rel}:{i}: {line.strip()}")

# Confirm no manifest test reaches HandleMissingData with FAIL.
assert len(full_hits) == 1 and full_hits[0][0] == "src/test/script_tests.cpp"
assert "SignatureHashSchnorr" in full_hits[0][2] and "SigVersion::TAPROOT" in full_hits[0][2]
print("\nPASS: sole src/test FAIL use is direct SignatureHashSchnorr with TAPROOT and ready txdata")
```
