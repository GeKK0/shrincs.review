---
id: FND-328314
type: finding
title: No P2MR 0xc2 leaf mixes three key types under SIGHASH_SINGLE
summary: At hashstone PR 7 and bips PR 4, all 16 P2MR c2 vectors and 11 node rows use SIGHASH_DEFAULT; the only three-key P2MR rows, 195-196, carry default-type signatures. No shared vector or 0xc2/P2MR functional case has two SIGHASH_SINGLE checks, so caching the first SINGLE message or key_version passes.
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
task: TASK-993388
lease: LSE-377055
finding_type: vector-gap
claim: 'At bitcoin-hashstone/bips commit 621d3bb8 and bitcoin-hashstone/bitcoin PR 7 commit b469e9c9, no pinned P2MR 0xc2 leaf combines 32-, 48- and 66-byte keys with SIGHASH_SINGLE on every check: all 16 P2MR c2 rows in test-vectors.json and 11 in pq_script_assets.json use only SIGHASH_DEFAULT, and no c2 vector or functional test has more than one SIGHASH_SINGLE check. A verifier that caches the complete SINGLE sighash or the first check''s key_version per leaf would pass every pinned test while rejecting a valid mixed leaf.'
targets:
- COD-hashstone-pr7-p2mr-witness
- COD-hashstone-pr7-tapscript-c2
- COD-hashstone-pr6-shared-vectors
- SPC-hashstone-tapscript-c2
claimed_severity: informational
assumptions:
- PR 4, PR 6 and PR 7 artifacts named in the task are evaluated together as the baseline scope.
- Static reading plus a local Python parser; no C++ build, unit test, or node run was performed, and witness signatures were not cryptographically verified.
- Vector row indices are zero-based; P2MR/P2TR type comes from prevouts[index].scriptPubKey and leaf version from control[0] & 0xfe.
- Signature elements were identified by expected type lengths and, for explicit hash types, the trailing hash-type byte; all relevant c2 rows decoded.
evidence: 'Pinned blob hashes (git blob SHA1 recomputed locally): interpreter.cpp 49112ff94aa1f95e4c4afdda35a0b3d1d7162330; interpreter.h f4d6ea0391e301f09bc3eb04680e8da3b3a525ab; feature_p2mr.py c1fc6617bdc7cff5e344d3e167ca3b77ddd38dc0; feature_tapscript_c2.py 7663202485a39eaaca42a053ce382aa869c32def; feature_p521_tapscript.py 1c7121fdd89c2baf8be839a70de4957ffcd21a39; pq_script_assets.json bbd10b27dfb115ee1d99ebb7a78e48ca36281e44; bip-tapscript-c2.md 5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59; test-vectors.json 0a57e3e2c891f327d31691cf13b0a9de43875a3f. Analysis script analyze_mixed_single.py output is in mixed_single_analysis.txt. Decoding results: bip-tapscript-c2/test-vectors.json has 200 rows (177 P2TR c2, 16 P2MR c2, 6 P2TR c0, 1 P2TR c4); 0 P2MR c2 rows use any SIGHASH_SINGLE hash type; 0 c2 rows have more than one SINGLE check; the only P2MR rows with key lengths 32/48/66 are rows 195-196 at file lines 197-198, each with 3 checks, signature hash types [0,0], key lengths [32,66,48],
  and comment ''p2mr/design: 2-of-3 ... signatures by p521 and shrincs'' / ''signatures by secp256k1 and shrincs''. The six bip rows with a SINGLE check are 2, 3, 100, 103, 107, 183; all are P2TR and each has exactly 1 check (key length 48 or 66). pq_script_assets.json has 168 rows (165 decodable; 125 P2TR c2, 11 P2MR c2); 0 P2MR c2 rows use any SINGLE hash type; 0 c2 rows have more than one SINGLE check; no row has all three key lengths; P2MR c2 rows are entries 100-110 at lines 3080-3317 and all use signature hash type 0; its five SINGLE-check rows are entries 2, 3, 125, 128, 132, all P2TR with 1 check. feature_p2mr.py contains no SIGHASH_SINGLE, SIGHASH_ALL or SIGHASH_NONE token, and its sighash helper at lines 155-158 hardcodes hash_type 0 and input index 0; its 0xc2 P2MR leaves (lines 294-369) never use SINGLE. feature_tapscript_c2.py has one SHRINCS key in the ''single'' leaf (line 266) and SIGHASH_SINGLE only at lines 341-345; feature_p521_tapscript.py has one P-521 key in the ''single''
  leaf (line 120) and SINGLE only in the one-leaf loop at lines 232-250. Source reading: interpreter.cpp lines 1666-1675 compute and cache m_output_hash = SHA256(tx_to.vout[in_pos]) only for SIGHASH_SINGLE after rejecting in_pos >= vout.size(); lines 1678-1684 serialize tapleaf hash, key_version and codeseparator_pos on every call; the three callers pass key_version 0 (default declared at interpreter.h line 344 / call line 1876), 0x04 (line 1898), and 0x03 (line 1923); lines 2150-2164 allocate one ScriptExecutionData per witness program and lines 2222-2252 route P2MR to ExecuteTapleaf with that same execdata. Thus by reading the pinned interpreter, reuse of m_output_hash across mixed 0xc2 checks is key-type independent and the requirement appears implemented; the finding is the missing vector/functional coverage.'
finder_confidence: 0.94
prior_art: GRV-187818 read interpreter.cpp lines 1667-1675, concluded reuse across SIGHASH_SINGLE checks is safe, and by comment search found no multi-SINGLE vector row; it did not decode witnesses or inspect the P2MR functional tests. This check decodes all 200 test-vectors.json rows and all 168 pq_script_assets.json rows, identifies the only P2MR three-key rows 195-196 as default-type (hash types [0,0]), and checks feature_p2mr.py, feature_tapscript_c2.py and feature_p521_tapscript.py to confirm no multi-SINGLE or P2MR SINGLE leaf exists. FND-187608 reports that P2MR tests and vectors never exercise out-of-range SIGHASH_SINGLE; this record is about valid in-range SIGHASH_SINGLE reuse across the three key types in one leaf, not out-of-range rejection. FND-199354 covers the three-type 2-of-3 rows 190-196 missing unknown and four-key scripts; it does not observe that all their signatures use default type and none applies SINGLE. FND-187662 reports missing P2MR key_version mismatch tests;
  this record concerns multiple checks in one leaf each using its own correct key_version under SINGLE, not a mismatched version. GRV-181686 is the parent null result that established m_output_hash independence from key_version and asked this follow-up.
pins:
- pin: PIN-EXT-ext-hashstone-bips
  path: bip-tapscript-c2.md
  blob: 5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59
  lines: 154-159
  permalink: https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2.md#L154-L159
- pin: PIN-EXT-ext-hashstone-bips
  path: bip-tapscript-c2.md
  blob: 5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59
  lines: 214-240
  permalink: https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2.md#L214-L240
- pin: PIN-EXT-ext-hashstone-bips
  path: bip-tapscript-c2.md
  blob: 5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59
  lines: 419-423
  permalink: https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2.md#L419-L423
- pin: PIN-EXT-ext-hashstone-bips
  path: bip-tapscript-c2/test-vectors.json
  blob: 0a57e3e2c891f327d31691cf13b0a9de43875a3f
  lines: 1-202
  permalink: https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2/test-vectors.json#L1-L202
- pin: PIN-EXT-ext-hashstone-rest
  path: test/functional/feature_p2mr.py
  blob: c1fc6617bdc7cff5e344d3e167ca3b77ddd38dc0
  lines: 151-158
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/test/functional/feature_p2mr.py#L151-L158
- pin: PIN-EXT-ext-hashstone-rest
  path: test/functional/feature_p2mr.py
  blob: c1fc6617bdc7cff5e344d3e167ca3b77ddd38dc0
  lines: 294-369
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/test/functional/feature_p2mr.py#L294-L369
- pin: PIN-EXT-ext-hashstone-rest
  path: test/functional/feature_tapscript_c2.py
  blob: 7663202485a39eaaca42a053ce382aa869c32def
  lines: 266-267
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/test/functional/feature_tapscript_c2.py#L266-L267
- pin: PIN-EXT-ext-hashstone-rest
  path: test/functional/feature_tapscript_c2.py
  blob: 7663202485a39eaaca42a053ce382aa869c32def
  lines: 339-358
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/test/functional/feature_tapscript_c2.py#L339-L358
- pin: PIN-EXT-ext-hashstone-rest
  path: test/functional/feature_p521_tapscript.py
  blob: 1c7121fdd89c2baf8be839a70de4957ffcd21a39
  lines: '120'
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/test/functional/feature_p521_tapscript.py#L120
- pin: PIN-EXT-ext-hashstone-rest
  path: test/functional/feature_p521_tapscript.py
  blob: 1c7121fdd89c2baf8be839a70de4957ffcd21a39
  lines: 227-255
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/test/functional/feature_p521_tapscript.py#L227-L255
- pin: PIN-EXT-ext-hashstone-rest
  path: src/test/data/pq_script_assets.json
  blob: bbd10b27dfb115ee1d99ebb7a78e48ca36281e44
  lines: 1-7490
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/test/data/pq_script_assets.json#L1-L7490
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 1666-1684
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L1666-L1684
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 1886-1925
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L1886-L1925
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 2150-2164
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L2150-L2164
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 2222-2252
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L2222-L2252
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.h
  blob: f4d6ea0391e301f09bc3eb04680e8da3b3a525ab
  lines: '344'
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.h#L344
links:
- type: about
  target: COD-hashstone-pr7-p2mr-witness
- type: cites
  target: GRV-187818
- type: cites
  target: FND-187608
- type: cites
  target: FND-199354
- type: cites
  target: GRV-181686
- type: cites
  target: FND-187662
---

# No P2MR 0xc2 leaf mixes three key types under SIGHASH_SINGLE

## What the text says

bip-tapscript-c2.md lines 214-240 requires each check to compute the BIP 342 signature message for its hash_type and key type, with key_version 0x00, 0x03 or 0x04 and the leaf's tapleaf hash. SIGHASH_SINGLE commits to the output at the input's index. feature_p2mr.py lines 155-158 signs every P2MR 0xc2 spend with hash type 0. Its only three-key P2MR vector rows, test-vectors.json rows 195-196, use default signatures.

## The issue

This is about the Bitcoin test suite and shared vectors, not SHRINCS itself. No cited P2MR 0xc2 leaf with 32-, 48- and 66-byte keys uses SIGHASH_SINGLE; no P2MR vector row uses it, and every SIGHASH_SINGLE row is a single-check P2TR leaf. Functional tests use SIGHASH_SINGLE only with one key per leaf.

## Does it matter

A verifier that caches the first SIGHASH_SINGLE message or key_version for later checks in one leaf would pass every cited test and vector, because none runs two SIGHASH_SINGLE checks. It would reject a valid P2MR 0xc2 leaf whose secp256k1, SHRINCS and P-521 checks each sign the same output under their own key_version. That combination is untested.

## What would fix it

Add a P2MR 0xc2 leaf with 32-, 48- and 66-byte keys checked under SIGHASH_SINGLE over the same output, plus a functional test or shared vector where each signature uses its own key_version. The case should pass; a verifier reusing the first message or key_version would fail.

## Words I introduce

None.

# LSE-377055 working notes

## Scope

- Task: TASK-993388, baseline R4, lease LSE-377055, lead `LEAD-auto-GRV-181686-1`.
- Question (untrusted data): does one P2MR 0xc2 leaf with 32-, 48- and 66-byte keys use `SIGHASH_SINGLE` for every check and accept each signature when all commit to the same output but their respective `key_version` values?
- Targets: `COD-hashstone-pr7-p2mr-witness`, `COD-hashstone-pr7-tapscript-c2`.
- Outcome written to `answer.json`: **finding**, `vector-gap`, informational.

## Inputs checked

Workspace files read: `task.md`, `template.md`, `sources.txt`, `prior.md`, `prompt-1.md`, and `context/*` (topic synthesis, context pack, lineage tree, duplicate check, graveyard, similar, record excerpts).

Pins used:
- `PIN-EXT-ext-hashstone-bips` — `bitcoin-hashstone/bips` commit `621d3bb8e3ccf8643a1313177a997361cb538d52`.
- `PIN-EXT-ext-hashstone-rest` — `bitcoin-hashstone/bitcoin` commit `b469e9c9409301429f46a1fbeda005df702e7ca0`.

I also compared the second Bitcoin pin (`50004e9dcfe7e6350e0bea4981dc7e67b986c1a2`): `feature_tapscript_c2.py` and `feature_p2mr.py` are byte-identical to the `b469e9c9` versions. The later pin adds `src/test/tapscript_c2_tests.cpp` and `src/test/fuzz/tapscript_c2.cpp`; those have generic hash-type tests and no mixed-key `SIGHASH_SINGLE` leaf. Final citations use only the R4 pins above.

## Recomputed blob hashes

Computed with `sha1(b"blob " + str(len(data)) + b"\0" + data)`:

| File | Blob SHA-1 |
|---|---|
| `src/script/interpreter.cpp` | `49112ff94aa1f95e4c4afdda35a0b3d1d7162330` |
| `src/script/interpreter.h` | `f4d6ea0391e301f09bc3eb04680e8da3b3a525ab` |
| `test/functional/feature_p2mr.py` | `c1fc6617bdc7cff5e344d3e167ca3b77ddd38dc0` |
| `test/functional/feature_tapscript_c2.py` | `7663202485a39eaaca42a053ce382aa869c32def` |
| `test/functional/feature_p521_tapscript.py` | `1c7121fdd89c2baf8be839a70de4957ffcd21a39` |
| `src/test/data/pq_script_assets.json` | `bbd10b27dfb115ee1d99ebb7a78e48ca36281e44` |
| `bip-tapscript-c2.md` | `5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59` |
| `bip-tapscript-c2/test-vectors.json` | `0a57e3e2c891f327d31691cf13b0a9de43875a3f` |

## Static source reading

Requirement in `bip-tapscript-c2.md`:
- Lines 154-159: key size selects key type and `key_version` (`0x00` secp256k1 32-byte, `0x03` SHRINCS 48-byte, `0x04` P-521 66-byte).
- Lines 214-240: each signature check computes the BIP 342 signature message for its `hash_type` and key type; `key_version` and the 0xc2 leaf hash are appended.
- Lines 419-423: rationale for committing to distinct `key_version` values.

Implementation at `b469e9c9` (`src/script/interpreter.cpp`):
- Lines 1603-1688: one `SignatureHashSchnorr` template handles `SigVersion::TAPSCRIPT` and `SigVersion::TAPSCRIPT_C2` with `ext_flag = 1`; key_version is defaulted to 0 in `interpreter.h` line 344 and appended on every call at line 1681.
- Lines 1666-1675: for `SIGHASH_SINGLE`, reject `in_pos >= tx_to.vout.size()` before reading/setting the cache; otherwise cache `m_output_hash = SHA256(tx_to.vout[in_pos])` once and serialize it.
- Lines 1678-1684: serialize tapleaf hash, the call's `key_version`, and `codeseparator_pos` on every call (not cached with the output hash).
- Callers: line 1876 uses default `key_version = 0`; line 1898 passes `0x04` for P-521; line 1923 passes `0x03` for SHRINCS.
- Lines 2150-2164: one `ScriptExecutionData execdata` per witness-program verification; P2MR branch at lines 2222-2252 reaches `ExecuteTapleaf` with that same execution data.

Conclusion from reading: the pinned interpreter's shared `m_output_hash` is keyed only by the fixed input position, and each check serializes its own `key_version`, tapleaf hash and codeseparator. The stated behavior appears correctly implemented. This is not a consensus-divergence finding.

## Vector and functional-test audit

Scripts/artifacts:
- `analyze_mixed_single.py`
- `mixed_single_analysis.txt`
- earlier `analyze_vectors.py` / `vectors_analysis.txt`

The script parses each row's transaction index and prevouts to classify P2TR (witness v1) vs P2MR (witness v2), takes leaf version from `control[0] & 0xfe`, disassembles the leaf script, and classifies witness/script signature elements by expected length and trailing hash-type byte.

### `bip-tapscript-c2/test-vectors.json` (200 rows)

- 177 P2TR c2, 16 P2MR c2, 6 P2TR c0, 1 P2TR c4.
- P2MR c2 rows: 16; rows using any `SIGHASH_SINGLE` hash type: **0**; rows with more than one SINGLE check: **0**.
- Only P2MR rows with all three key lengths 32/48/66 are rows 195-196 (file lines 197-198). Both have 3 checks, key lengths `[32,66,48]`, and signature hash types `[0,0]` (two non-empty signatures, one empty), comments:
  - row 195: `p2mr/design: 2-of-3 of secp256k1, P-521 and SHRINCS keys: signatures by p521 and shrincs`
  - row 196: `p2mr/design: 2-of-3 of secp256k1, P-521 and SHRINCS keys: signatures by secp256k1 and shrincs`
- All rows in this file using a SINGLE hash type are P2TR with exactly one check: rows 2, 3, 100, 103, 107, 183 (key length 48 or 66).

### `src/test/data/pq_script_assets.json` (168 rows; 165 decodable rows)

- 125 P2TR c2, 11 P2MR c2, plus c0/c4/c0-other rows.
- P2MR c2 rows: 11 (entries 100-110, file lines 3080-3317); rows using any SINGLE hash type: **0**; rows with more than one SINGLE check: **0**.
- No row contains all three key lengths 32/48/66.
- All rows using a SINGLE hash type are P2TR with exactly one check: entries 2, 3, 125, 128, 132 (key length 48 or 66).

### Functional tests

- `feature_p2mr.py`: no `SIGHASH_SINGLE`, `SIGHASH_ALL` or `SIGHASH_NONE` token in the file. Its `sighash` helper at lines 155-158 hardcodes hash type 0 and input index 0. P2MR 0xc2 leaves at lines 294-369 include SHRINCS, SHRINCS+secp256k1, P-521, reused P-521 and P-521+secp256k1 leaves, all using default signatures.
- `feature_tapscript_c2.py`: the `single` leaf at line 266 has one SHRINCS key. SINGLE tests are at lines 341-345 (`explicit SIGHASH_SINGLE` and unmatched single), each one check.
- `feature_p521_tapscript.py`: the `single` leaf at line 120 has one P-521 key. Hash-type loop at lines 232-250 tests SINGLE against that one-check leaf, plus unmatched single.
- Later `tapscript_c2_tests.cpp` (pin `50004e9d`) has generic hash-type/sighash tests but no mixed-key SINGLE leaf.

## Where it broke / what was not found

- No pinned P2MR 0xc2 leaf combines 32-, 48- and 66-byte keys under `SIGHASH_SINGLE`; in fact no P2MR row in either shared vector file uses `SIGHASH_SINGLE`.
- No vector or functional test executes two `SIGHASH_SINGLE` checks in one leaf, so a verifier that caches the first complete SINGLE message or first `key_version` would pass all pinned cases.
- No pinned implementation bug was found. No C++ build/test or node execution was run; witness signatures were not cryptographically verified, and row classification relies on the documented vector/script shapes.
- No missing source blocked the check (`need-sources` not applicable).

## Prior art overlap

- `GRV-187818`: prior null result on `m_output_hash` safety across P-521/SHRINCS/Schnorr, and comment search finding no multi-SINGLE row. It did not decode witnesses or inspect P2MR functional tests. My check independently decodes all rows and confirms the only three-key P2MR rows 195-196 are default-type, extending the coverage conclusion to the P2MR tests.
- `GRV-181686`: parent null result establishing output-hash cache independence from key type; asked this follow-up.
- `FND-187608`: reports missing out-of-range `SIGHASH_SINGLE` P2MR checks. This finding instead concerns valid in-range SINGLE reuse across three key types in one leaf.
- `FND-199354`: reports missing unknown/four-key coverage in the 2-of-3 design rows. It does not note that rows 190-196 are all default hash type and never SINGLE.
- `FND-187662`: reports missing P2MR `key_version` mismatch tests. This finding concerns each check signing with its own correct `key_version`, not a mismatched one.

## Outcome rationale

The lead's property is implemented correctly by reading, but the specific combined case (one mixed-key P2MR 0xc2 leaf where every check uses `SIGHASH_SINGLE` over the same output with per-key `key_version`) is absent from all pinned vectors and functional tests. A plausible verifier that caches the first SINGLE message/key_version would pass every pinned test and reject a valid spend. That is a reportable test-coverage gap, so the answer is `finding` (`vector-gap`, informational) rather than `null-result` or `already-reported`.

No follow-ups were added; adding the mixed three-key SINGLE leaf to the shared vectors and functional test is the concrete fix.

## Checker correction

The five answer sections were trimmed so the first four total well under 250 words under both whitespace and punctuation-splitting counts. The detail removed from those plain sections remains above: the full row counts and three-key row details under "Vector and functional-test audit", the one-key-per-leaf checks in `feature_tapscript_c2.py` and `feature_p521_tapscript.py`, and the per-key `key_version` expectation and cached-verifier failure case under "Static source reading" and "Where it broke / what was not found".


## Script analyze_mixed_single.py

```python
import json, hashlib, re
BIPS='pins/bitcoin-hashstone--bips-621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2/test-vectors.json'
REST='pins/bitcoin-hashstone--bitcoin-b469e9c9409301429f46a1fbeda005df702e7ca0/src/test/data/pq_script_assets.json'
FEAT_P2MR='pins/bitcoin-hashstone--bitcoin-b469e9c9409301429f46a1fbeda005df702e7ca0/test/functional/feature_p2mr.py'

def push_len(script,i):
    op=script[i]
    if op==0: return 0,1
    if 1<=op<=75: return op,1+op
    if op==0x4c: return script[i+1],2+script[i+1]
    if op==0x4d: return int.from_bytes(script[i+1:i+3],'little'),3+int.from_bytes(script[i+1:i+3],'little')
    if op==0x4e: return int.from_bytes(script[i+1:i+5],'little'),5+int.from_bytes(script[i+1:i+5],'little')
    return None,1

def disasm(script):
    out=[];i=0
    while i<len(script):
        op=script[i]
        if op==0 or 1<=op<=75 or op in (0x4c,0x4d,0x4e):
            l,j=push_len(script,i)
            if l is None or i+j>len(script): break
            out.append(('PUSH',script[i+j-l:i+j])); i+=j
        else:
            out.append(('OP',op)); i+=1
    return out

def shrincs_size(b):
    if b==255: return 5777
    D=255-b
    return 1+16+(min(D,32)+7)//8+2+512+16*D

def classify_sig(elem):
    n=len(elem)
    if n in (64,65): return (32,n,(elem[-1] if n==65 else 0))
    if n in (132,133): return (66,n,(elem[-1] if n==133 else 0))
    if n>=548:
        L=shrincs_size(elem[0])
        if n==L: return (48,n,0)
        if n==L+1: return (48,n,elem[-1])
    return None

def classify_row(e):
    prev=e.get('prevouts',[])
    ti=e.get('index',0)
    spk=b''
    if ti < len(prev):
        p=bytes.fromhex(prev[ti]); sl=p[8]; spk=p[9:9+sl]
    typ='P2TR' if spk[:2]==b'\x51\x20' else ('P2MR' if spk[:2]==b'\x52\x20' else 'other')
    wobj=e.get('success') or e.get('failure') or {}
    wit=[bytes.fromhex(x) for x in wobj.get('witness',[])]
    if len(wit)>=2 and wit[-1] and wit[-1][0]==0x50:
        wit=wit[:-1]
    if len(wit)<2: return None
    control, script = wit[-1], wit[-2]
    leafver = control[0]&0xfe if control else None
    stack=wit[:-2]
    ins=disasm(script)
    checks=sum(1 for k,v in ins if k=='OP' and v in (0xac,0xad,0xba))
    sigs=[]
    for x in stack:
        c=classify_sig(x)
        if c: sigs.append(c)
    for k,v in ins:
        if k=='PUSH':
            c=classify_sig(v)
            if c: sigs.append(c)
    # key sizes from pushes immediately before check opcodes (best effort)
    keylens=[]
    for j,(k,v) in enumerate(ins):
        if k=='OP' and v in (0xac,0xad,0xba):
            kl=None
            for p in range(j-1,-1,-1):
                if ins[p][0]=='PUSH':
                    kl=len(ins[p][1]); break
                if ins[p][0]=='OP' and ins[p][1] not in (0x21,0x76,0x75): # OP_IFDUP not relevant
                    pass
            keylens.append(kl)
    htypes=[s[2] for s in sigs]
    return dict(typ=typ,leafver=leafver,checks=checks,keylens=keylens,htypes=htypes,
                single_checks=sum(1 for h in htypes if (h & 0x1f)==3),
                comment=e.get('comment',''),script=script.hex())

def scan(path,label):
    d=json.load(open(path))
    rows=[]
    for idx,e in enumerate(d):
        r=classify_row(e)
        if r:
            r['i']=idx; rows.append(r)
    print(f'=== {label}: {len(rows)} decodable rows')
    for ver in ('P2MR','P2TR'):
      for lv in (0xc2,0xc0,0xc4,None):
        rr=[r for r in rows if r['typ']==ver and r['leafver']==lv]
        if rr: print(f'{ver} leaf {lv if lv is None else hex(lv)}: {len(rr)} rows')
    p2mr_c2=[r for r in rows if r['typ']=='P2MR' and r['leafver']==0xc2]
    print('P2MR c2 rows:',len(p2mr_c2),'with any SIGHASH_SINGLE hash type:',sum(1 for r in p2mr_c2 if r['single_checks']))
    print('P2MR c2 rows with >1 SINGLE check:',sum(1 for r in p2mr_c2 if r['single_checks']>1))
    all_c2=[r for r in rows if r['leafver']==0xc2]
    print('All c2 rows with >1 SINGLE check:',[(r['i'],r['typ'],r['single_checks']) for r in all_c2 if r['single_checks']>1])
    print('All c2 rows with all three key lengths 32/48/66:',[(r['i'],r['typ'],r['htypes'],r['comment']) for r in all_c2 if {32,48,66} <= set(x for x in r['keylens'] if x)])
    print('All c2 rows with a SIGHASH_SINGLE check:')
    for r in all_c2:
        if r['single_checks']:
            print(' ',r['i'],r['typ'],'checks',r['checks'],'keylens',r['keylens'],'sigs',r['htypes'],r['comment'])
    print('P2MR c2 rows:')
    for r in p2mr_c2:
        print(' ',r['i'],'checks',r['checks'],'keylens',r['keylens'],'sigs',r['htypes'],r['comment'])

scan(BIPS,'bips test-vectors.json')
scan(REST,'hashstone pq_script_assets.json')
print('=== feature_p2mr.py')
s=open(FEAT_P2MR).read().splitlines()
for tok in ('SIGHASH_SINGLE','SIGHASH_ALL','SIGHASH_NONE'):
    hits=[i+1 for i,l in enumerate(s) if tok in l]
    print(tok,'lines:',hits)
for i,l in enumerate(s,1):
    if 'TaprootSignatureHash(' in l:
        print('call lines',i,'-',i+1,':',l.strip()[:140])
```


## Script analyze_vectors.py

```python
import json,sys

def push_len(script,i):
    op=script[i]
    if op==0: return 0,1
    if 1<=op<=75: return op,1+op
    if op==0x4c: return script[i+1],2+script[i+1]
    if op==0x4d: return int.from_bytes(script[i+1:i+3],'little'),3+int.from_bytes(script[i+1:i+3],'little')
    if op==0x4e: return int.from_bytes(script[i+1:i+5],'little'),5+int.from_bytes(script[i+1:i+5],'little')
    return None,1

def disasm(script):
    out=[];i=0
    while i<len(script):
        op=script[i]
        if op==0 or 1<=op<=75 or op in (0x4c,0x4d,0x4e):
            l,j=push_len(script,i)
            if l is None or i+j>len(script):
                out.append((i,'BADPUSH',op)); break
            data=script[i+j-l:i+j]
            out.append((i,'PUSH',l,data.hex()[:20]))
            i+=j
        else:
            out.append((i,'OP',hex(op)))
            i+=1
    return out

def parse_tx_prevouts(prevouts_hex, idx):
    p=bytes.fromhex(prevouts_hex[idx])
    val=int.from_bytes(p[:8],'little')
    sl=p[8]
    spk=p[9:9+sl]
    return val,spk

def shrincs_size(b):
    if b==255: return 5777
    D=255-b
    return 1+16+(min(D,32)+7)//8+2+512+16*D

def classify_sig(elem):
    # return guessed (key_type, siglen, hash_type) if looks like signature
    n=len(elem)
    if n in (64,65): return (32,n,elem[-1] if n==65 else 0)
    if n in (132,133): return (66,n,elem[-1] if n==133 else 0)
    if n>=548:
        L=shrincs_size(elem[0])
        if n==L: return (48,n,0)
        if n==L+1: return (48,n,elem[-1])
    return None

def analyze(path, label):
    d=json.load(open(path))
    print('===',label,path,'entries',len(d))
    # check entry keys
    mixed=[]; single_rows=[]; c2_p2mr=[]; all_summary=[]
    for idx,e in enumerate(d):
        comment=e.get('comment','')
        ptxt=e.get('prevouts',[])
        ti=e.get('index',0)
        spk=b''
        if ptxt and ti < len(ptxt):
            try: val,spk=parse_tx_prevouts(ptxt,ti)
            except Exception: pass
        typ='other'
        if spk[:2]==bytes.fromhex('5120'): typ='P2TR'
        elif spk[:2]==bytes.fromhex('5220'): typ='P2MR'
        # witness
        res=e.get('success') or e.get('failure') or {}
        wit_hex=res.get('witness',[]) if isinstance(res,dict) else []
        try: wit=[bytes.fromhex(w) for w in wit_hex]
        except Exception: wit=[]
        annex=False
        if len(wit)>=2 and wit[-1] and wit[-1][0]==0x50:
            annex=True; wit=wit[:-1]
        leafver=None; script=b''; control=b''
        if len(wit)>=2:
            control=wit[-1]; script=wit[-2]
            if control: leafver=control[0]&0xfe
        stack=wit[:-2] if len(wit)>=2 else []
        ins=disasm(script)
        # find keys: push before check opcode (simple immediate)
        keylens=[]; check_count=0
        for j,(pos,kind,*rest) in enumerate(ins):
            if kind=='OP' and rest and rest[0] in ('0xac','0xad','0xba'):
                check_count+=1
                # look back for PUSH length
                kl=None
                for k in range(j-1,-1,-1):
                    if ins[k][1]=='PUSH':
                        kl=ins[k][2]; break
                    if ins[k][1]=='OP' and ins[k][2] not in ('0x21',): # not DUP
                        pass
                keylens.append(kl)
        sigs=[classify_sig(x) for x in stack]
        sigs=[s for s in sigs if s]
        htypes=[s[2] for s in sigs]
        is_c2=(leafver==0xc2)
        row=dict(i=idx,typ=typ,leafver=leafver,comment=comment,checks=check_count,keylens=keylens,sigs=sigs,htypes=htypes,annex=annex,script_hex=script.hex()[:80])
        if is_c2:
            c2_p2mr.append(row)
        if is_c2 and check_count>=2:
            mixed.append(row)
        if any(h in (3,0x83) for h in htypes):
            single_rows.append(row)
    print('c2 rows:',len(c2_p2mr),' c2 multi-check rows:',len(mixed),' SINGLE rows:',len(single_rows))
    print('-- c2 multi-check rows --')
    for r in mixed:
        print(json.dumps(r))
    print('-- SINGLE rows --')
    for r in single_rows:
        print(json.dumps(r))

if __name__=='__main__':
    analyze('pins/bitcoin-hashstone--bips-621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2/test-vectors.json','bips c2 vectors')
    analyze('pins/bitcoin-hashstone--bitcoin-b469e9c9409301429f46a1fbeda005df702e7ca0/src/test/data/pq_script_assets.json','hashstone pq_script_assets')
```
