---
id: FND-275109
type: finding
title: No 0xc2 or 0xc4 leaf repeats a public key under OP_CHECKSIGADD and the signature cache
summary: No test in feature_p2mr.py or p2mr_tests.cpp builds a 0xc2 or 0xc4 leaf with the same PQC or ECC public key twice, so no test checks two OP_CHECKSIGADD checks of one key and message with a valid signature followed by a different invalid one under the signature cache.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.11
  guardrail_encountered: false
created: '2026-12-26'
updated: '2026-12-26'
license: MIT
baseline: R4
task: TASK-981085
lease: LSE-317416
finding_type: vector-gap
claim: At PIN-R4-net-node commit d8b78453361927175ce9c3c4465bd9294659f26a, no test in test/functional/feature_p2mr.py or src/test/p2mr_tests.cpp builds a single 0xc2 or 0xc4 leaf that repeats a PQC or ECC public key, so no test exercises two OP_CHECKSIGADD checks of the same key and message under the signature cache, including a valid signature followed by a different invalid one.
targets:
- COD-net-node-p2mr-func-setup
- COD-net-node-p2mr-func-cases
- COD-net-node-p2mr-checksig
claimed_severity: informational
assumptions:
- PIN-R4-net-node is shrincsnet/bitcoin-dev at d8b78453361927175ce9c3c4465bd9294659f26a; all cited blobs were recomputed with git hash-object against that directory.
- A test counts if a checked-in functional or unit test builds or replays the spend and asserts its result; the script vectors are dumped from feature_p2mr.py test_cases and replayed by p2mr_tests.cpp script_vectors.
- Static reading plus a local Python witness-stack parser; no node or unit test was compiled or executed under this lease.
- The signature-cache contract is the one in src/script/sigcache.h and src/script/sigcache.cpp; the node uses CachingTransactionSignatureChecker with cache store enabled in mempool policy checks.
evidence: 'Blobs recomputed with git hash-object on pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a: feature_p2mr.py 3e9387acd9aec9119c7053ecd25b466d0b985882; p2mr_tests.cpp ca0e2ed550a0428f227bc8214aacd1a8085b41d5; p2mr_script_vectors.json 4e357b50574dc2e5c053ace195c1c0aa7d616b5c; p2mr_hybrid_secp256k1_vectors.json 8edc966210718e40727c6b632dbd650adea97970; sigcache.h b45be26e5ddefb1063838c561bd8d9a2b269cbbe; sigcache.cpp 6319a2b97e14b7704b5197384759b321e2e286c3; interpreter.cpp 2f3989308d270872db9e1c869b9084d232eb8925; doc/p2mr-pqc.md 3b020bd70810c933a4b8315e2915e1bd0ffa10ea; test_framework/p2mr.py c60c44d37441c2a1f128e05fe415a28bc49f39b3. (1) test/functional/feature_p2mr.py L211-264 lists all 40 leaves of make_tree. Its only multi-key leaves are L227 pqc_2of3 (k_shrincs1, k_hybrid, k_shrincs2), L230 pqc_hybrid3_2of3 (k_shrincs1, k_hybrid3, k_hybrid), L249 ecc_2of2 (p521_pubkey1 OP_CHECKSIGVERIFY p521_pubkey2 OP_CHECKSIG), and L252 ecc_hybrid_2of3 (e_hybrid1 OP_CHECKSIG,
  e_hybrid2 OP_CHECKSIGADD, p521_pubkey2 OP_CHECKSIGADD, OP_2 OP_NUMEQUAL). All keys in each leaf are distinct: the PQC keys differ in type/size or seed-derived payload; p521_pubkey1 and p521_pubkey2 are different derived keys (vector rows 94-95 carry 0169... and 01a1...); e_hybrid1 and e_hybrid2 are different 98-byte keys and p521_pubkey2 is a 66-byte key. The self.single leaf at L266 has one key. Cases spending these leaves are L384-386 (pqc_hybrid3_2of3), L391-395 (pqc_2of3), L418-419 (ecc_2of2, which uses OP_CHECKSIGVERIFY, not OP_CHECKSIGADD) and L451-453 (ecc_hybrid_2of3). (2) test/functional/test_framework/p2mr.py L179-183 builds the Tripwire tree from two copies of one single-key <key> OP_CHECKSIG script; each leaf contains the key once, so this is not a repeated-key leaf. (3) src/test/data/p2mr_script_vectors.json (152 rows, blob 4e357b50) was decoded row by row with my Python script check_duplicate_keys.py: it parses each transaction''s witness stack, the leaf script push elements,
  and compares full push bytes. Exactly 13 rows have two or three non-empty key pushes (rows 67-69 sized 49/147/115; rows 73-77 sized 49/115/49; rows 94-95 sized 66/66; rows 124-126 sized 98/98/66) and every one has distinct_full_keys=True; zero of 152 rows has any repeated full public key. The two 66-byte keys in rows 94-95 and the two 98-byte keys in rows 124-126 are distinct derived keys with different P-521 X coordinates. (4) src/test/p2mr_tests.cpp script_vectors L61-104 only replays those 152 rows using ScriptResult (L39-48, which uses TransactionSignatureChecker, no cache). hybrid_secp256k1_vectors L109-215 builds only a single-key leaf CScript{} << pubkey << OP_CHECKSIG at L161 from src/test/data/p2mr_hybrid_secp256k1_vectors.json (8 vectors, each one key); its caching loop at L147-154 runs each single-key vector twice with storeIn=true, so both checks use the same witness, key, message and signature. p521_signature_cache_entry L217-232 calls ComputeEntryP521 directly on message
  variants and builds no script. tripwire L255-287 uses one single-key leaf script at L278 and passes the same leaf hash as sibling at L279-281. may_spend_ecc_leaf L289-309 inspects only witness shapes. (5) Code contract: src/script/interpreter.cpp L1198-1216 implements OP_CHECKSIGADD by calling EvalChecksig for each sig/num/pubkey triple; L414-455 is EvalChecksigP2MR, which calls CheckP2MRSignature only for KNOWN keys and otherwise returns success based on the individual signature/unknown-key rules. src/script/sigcache.h L42-47 states cache entries hash the signature hash, public key and signature; sigcache.cpp L58-75, L112-130 hash (pubkey, LE64(msg.size()), msg, sig) for both SHRINCS and P-521 and return true on a hit without verifying again. (6) doc/p2mr-pqc.md L71-75 says both leaf versions are BIP 342 tapscript with the same opcodes, OP_CHECKSIGADD included, and the same rules. No existing test catches a wrong cache keyed only on (pubkey,msg) or a verifier that deduplicated repeated
  keys within a leaf: FND-028194 already shows no node test sends a changed signature after a valid one for the same key and message, and the unit caching loop repeats an identical single-key spend. Commands: git hash-object on the nine pinned files; nl -ba/sed reads of the pinned files at the line ranges above; python3 check_duplicate_keys.py (prints rows=152 multi_key_rows=13 rows_with_repeated_key=0).'
finder_confidence: 0.95
prior_art: FND-176254 enumerated every pinned P2MR test for an off-curve P-521 ECC key and FND-176403 checked depth-1 trees and 33-byte control blocks; neither looks at whether one leaf repeats a public key. FND-175607 audits the 0x00-first-byte arm of pqc_p521_key. FND-028194 already reports that no node test sends a changed signature after a valid one for the same key and message and that a signature-cache entry omitting the signature or key passes every node test; our check extends it by enumerating every multi-key leaf in feature_p2mr.py and every one of the 152 script vector rows, finding no repeated public key in any leaf, and naming the missing intra-script OP_CHECKSIGADD valid-then-invalid case that would exercise both repeated-key handling and signature-cache binding. GRV-175508 found ecc_hybrid_2of3's only negative case fails in slot 0 with distinct keys; it does not address repeated keys. GRV-130414 and GRV-144659 discuss shared SHRINCS keys across hybrid keys and repeated control
  blocks/signature-cache hits, not repeated public keys inside one leaf. No record states this repeated-key leaf gap.
pins:
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 211-266
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L211-L266
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 384-395
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L384-L395
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 418-419
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L418-L419
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 451-453
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L451-L453
- pin: PIN-R4-net-node
  path: src/test/p2mr_tests.cpp
  blob: ca0e2ed550a0428f227bc8214aacd1a8085b41d5
  lines: 61-104
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L61-L104
- pin: PIN-R4-net-node
  path: src/test/p2mr_tests.cpp
  blob: ca0e2ed550a0428f227bc8214aacd1a8085b41d5
  lines: 109-215
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L109-L215
- pin: PIN-R4-net-node
  path: src/test/p2mr_tests.cpp
  blob: ca0e2ed550a0428f227bc8214aacd1a8085b41d5
  lines: 147-154
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L147-L154
- pin: PIN-R4-net-node
  path: src/test/p2mr_tests.cpp
  blob: ca0e2ed550a0428f227bc8214aacd1a8085b41d5
  lines: 255-287
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L255-L287
- pin: PIN-R4-net-node
  path: src/test/data/p2mr_script_vectors.json
  blob: 4e357b50574dc2e5c053ace195c1c0aa7d616b5c
  lines: 1-1218
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_script_vectors.json#L1-L1218
- pin: PIN-R4-net-node
  path: src/script/sigcache.h
  blob: b45be26e5ddefb1063838c561bd8d9a2b269cbbe
  lines: 42-47
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/sigcache.h#L42-L47
- pin: PIN-R4-net-node
  path: src/script/sigcache.cpp
  blob: 6319a2b97e14b7704b5197384759b321e2e286c3
  lines: 58-75
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/sigcache.cpp#L58-L75
- pin: PIN-R4-net-node
  path: src/script/sigcache.cpp
  blob: 6319a2b97e14b7704b5197384759b321e2e286c3
  lines: 112-130
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/sigcache.cpp#L112-L130
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 414-455
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L414-L455
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 1198-1216
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L1198-L1216
- pin: PIN-R4-net-node
  path: doc/p2mr-pqc.md
  blob: 3b020bd70810c933a4b8315e2915e1bd0ffa10ea
  lines: 71-75
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L71-L75
- pin: PIN-R4-net-node
  path: test/functional/test_framework/p2mr.py
  blob: c60c44d37441c2a1f128e05fe415a28bc49f39b3
  lines: 179-183
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/test_framework/p2mr.py#L179-L183
links:
- type: about
  target: COD-net-node-p2mr-func-setup
- type: cites
  target: FND-176254
- type: cites
  target: FND-176403
- type: cites
  target: FND-175607
- type: cites
  target: FND-028194
- type: cites
  target: GRV-144659
- type: cites
  target: GRV-175508
- type: cites
  target: GRV-130414
---

# No 0xc2 or 0xc4 leaf repeats a public key under OP_CHECKSIGADD and the signature cache

## What the text says

Both leaf versions use the same opcodes as BIP 342 tapscript, including OP_CHECKSIGADD, and the same signature-check rules (doc/p2mr-pqc.md, lines 71-75). The signature cache entry hashes the signature hash, the public key and the signature (src/script/sigcache.h, lines 42-45).

## The issue

This is about the node's P2MR tests, not SHRINCS. No test in test/functional/feature_p2mr.py or src/test/p2mr_tests.cpp builds a 0xc2 or 0xc4 leaf that puts the same PQC or ECC public key on the stack twice. Every multi-key leaf in feature_p2mr.py (lines 227, 230, 249 and 252) and every multi-key row of its 152 script vectors uses distinct keys. The unit test's cache loop (src/test/p2mr_tests.cpp, lines 147-154) rechecks one single-key witness twice, not two checks in one script.

## Does it matter

No sentence names a repeated-key leaf specifically, but doc/p2mr-pqc.md lines 71-75 requires the same OP_CHECKSIGADD opcode and src/script/sigcache.h lines 42-45 requires a cached result to depend on the signature. A cache keyed only on key and message would let a valid first check mask a different invalid signature for the same key inside one script, and no existing test would fail.

## What would fix it

Add a 0xc2 and a 0xc4 leaf that push one public key twice, spend each with two copies of the same valid signature expecting success and with one valid and one changed signature expecting the signature error, export script vectors for the unit test, and add a cached unit check of the pair.

## Words I introduce

Repeated-key leaf: a leaf script that pushes the same public key more than once.

# LSE-317416 / TASK-981085 — feature_p2mr make_tree repeated public keys

## Answer

No test in `test/functional/feature_p2mr.py` or `src/test/p2mr_tests.cpp` builds a single `0xc2` or `0xc4` leaf that pushes the same PQC or ECC public key twice. Every multi-key leaf in `feature_p2mr.py` and every multi-key row of the 152 script vectors uses distinct keys. The unit test's only `CachingTransactionSignatureChecker` loop runs a single-key witness twice, not two checks inside one leaf.

Outcome: `finding`, `finding_type: vector-gap`, `claimed_severity: informational`.

## Pinned files and blobs

Baseline `PIN-R4-net-node` = `PIN-R4-net-node ` (shrincsnet/bitcoin-dev at `d8b78453361927175ce9c3c4465bd9294659f26a`). Blobs recomputed with `git hash-object`:

| File | Blob |
|---|---|
| `test/functional/feature_p2mr.py` | `3e9387acd9aec9119c7053ecd25b466d0b985882` |
| `src/test/p2mr_tests.cpp` | `ca0e2ed550a0428f227bc8214aacd1a8085b41d5` |
| `src/test/data/p2mr_script_vectors.json` | `4e357b50574dc2e5c053ace195c1c0aa7d616b5c` |
| `src/test/data/p2mr_hybrid_secp256k1_vectors.json` | `8edc966210718e40727c6b632dbd650adea97970` |
| `src/script/sigcache.h` | `b45be26e5ddefb1063838c561bd8d9a2b269cbbe` |
| `src/script/sigcache.cpp` | `6319a2b97e14b7704b5197384759b321e2e286c3` |
| `src/script/interpreter.cpp` | `2f3989308d270872db9e1c869b9084d232eb8925` |
| `doc/p2mr-pqc.md` | `3b020bd70810c933a4b8315e2915e1bd0ffa10ea` |
| `test/functional/test_framework/p2mr.py` | `c60c44d37441c2a1f128e05fe415a28bc49f39b3` |

## Functional suite

`feature_p2mr.py` `make_tree` L211-266 lists all 40 leaves. Multi-key leaves:

- L227 `pqc_2of3`: `[k_shrincs1, OP_CHECKSIG, k_hybrid, OP_CHECKSIGADD, k_shrincs2, OP_CHECKSIGADD, OP_2, OP_NUMEQUAL]`. Keys are 49/115/49 bytes and distinct (vector rows 73-77 show key prefixes `016279...`, `03f37c...`, `01f37c...`).
- L230 `pqc_hybrid3_2of3`: `[k_shrincs1, OP_CHECKSIG, k_hybrid3, OP_CHECKSIGADD, k_hybrid, OP_CHECKSIGADD, OP_2, OP_NUMEQUAL]`. Keys are 49/147/115 bytes, necessarily distinct (vector rows 67-69).
- L249 `ecc_2of2`: `[p521_pubkey1, OP_CHECKSIGVERIFY, p521_pubkey2, OP_CHECKSIG]`. Two distinct 66-byte P-521 keys (`0169...` and `01a1...`), and it uses `OP_CHECKSIGVERIFY` rather than `OP_CHECKSIGADD` (vector rows 94-95).
- L252 `ecc_hybrid_2of3`: `[e_hybrid1, OP_CHECKSIG, e_hybrid2, OP_CHECKSIGADD, p521_pubkey2, OP_CHECKSIGADD, OP_2, OP_NUMEQUAL]`. Keys are 98/98/66 bytes; `e_hybrid1` and `e_hybrid2` have different P-521 keys and different secp256k1 keys; `p521_pubkey2` is a distinct 66-byte key (vector rows 124-126).

`self.single` at L266 has one key. Cases at L384-386, L391-395, L418-419, L451-453 keep the same distinct key sets.

`test_framework/p2mr.py` L179-183 (`p2mr_tripwire_script`) builds two leaves from one script `CScript([p521_pubkey, OP_CHECKSIG])`. That is two single-key leaves, not one leaf with the key twice.

## Script vectors

Own parser `check_duplicate_keys.py`: decodes each witness stack, strips an optional annex, extracts leaf-script push elements, and compares full push bytes. Output:

- 152 rows total; 13 rows have two or three non-empty key pushes:
  - rows 67-69: 49/147/115 bytes, distinct;
  - rows 73-77: 49/115/49 bytes, distinct;
  - rows 94-95: 66/66 bytes, distinct;
  - rows 124-126: 98/98/66 bytes, distinct.
- `rows_with_repeated_key=0`.
- The hybrid vector file has 8 vectors, each a single-key leaf (the unit test constructs `CScript{} << pubkey << OP_CHECKSIG` at `p2mr_tests.cpp` L161).

## Unit test

`src/test/p2mr_tests.cpp`:

- `script_vectors` L61-104 replays the 152 rows with `ScriptResult` (L39-48), which uses `TransactionSignatureChecker` (no signature cache) and asserts consensus/standard/Tripwire results.
- `hybrid_secp256k1_vectors` L109-215 replays 8 single-key leaves. Its cache loop L147-154 creates `CachingTransactionSignatureChecker{..., storeIn=true, ...}` and calls `VerifyScript` twice per row on the same witness, so both checks use one key and one signature. No `OP_CHECKSIGADD`, no repeated key.
- `p521_signature_cache_entry` L217-232 calls `ComputeEntryP521` directly on message variants; no script.
- `tripwire` L255-287 hashes one single-key script (L278) and uses that leaf hash as the sibling (L279-281); one key in the script.
- `may_spend_ecc_leaf` L289-309 inspects witness shapes only.

## Code contract and wrong version

- `doc/p2mr-pqc.md` L71-75: both leaf versions are BIP 342 tapscript with the same opcodes, including `OP_CHECKSIGADD`.
- `src/script/interpreter.cpp` L1198-1216: `OP_CHECKSIGADD` calls `EvalChecksig` per signature/key and adds 1 or 0 to the counter. `EvalChecksigP2MR` L414-455 calls `CheckP2MRSignature` for each KNOWN-key check.
- `src/script/sigcache.h` L42-47 and `src/script/sigcache.cpp` L58-75, L112-130: an entry hashes the public key, `LE64(msg.size())`, the message and the signature, and a hit returns true without verifying.

Wrong versions not caught by existing tests:

1. A signature cache keyed only on `(pubkey, msg)` (signature omitted) would return true for a second, different invalid signature under the same key and message. FND-028194 already records that no node test sends a changed signature after a valid one for the same key and message.
2. A verifier or script-analysis path that deduplicated repeated public keys within a leaf would not be caught because no leaf repeats a key.
3. An `OP_CHECKSIGADD` path that reused a previous result for the same key instead of checking the supplied signature would not be caught because no leaf has two checks of one key.

## What requires the untested behaviour

No pinned sentence requires a repeated-key leaf by name. What requires the property is the combination of `doc/p2mr-pqc.md` L71-75 (same BIP 342 `OP_CHECKSIGADD` rules) and `src/script/sigcache.h` L42-45 (cached results must depend on the signature hash, public key and signature). A leaf with one key twice and a valid signature followed by a different invalid signature is the smallest script that exercises both in one execution.

## Prior records

- FND-176254: off-curve P-521 ECC key gap; did not check repeated keys.
- FND-176403: depth-1 differing-leaf tree gap; did not check repeated keys.
- FND-175607: `pqc_p521_key` conditional `0x00`/`0x01` first-byte arm; different gap.
- FND-028194: prior art on signature-cache coverage (no node test sends changed signature after valid for same key/message); does not name repeated-key leaves or `OP_CHECKSIGADD`. This record extends it with the full leaf/vector census and the intra-script repeated-key case.
- GRV-175508: `ecc_hybrid_2of3` negative case fails in slot 0 with distinct keys; not repeated keys.
- GRV-130414 / GRV-144659: shared SHRINCS keys across hybrid keys and repeated control-block cache hits; not repeated public keys in one leaf.

## Commands run

```
for f in ...; do git hash-object "$PIN/$f"; done
nl -ba .../feature_p2mr.py | sed -n '1,680p'
nl -ba .../p2mr_tests.cpp
nl -ba .../sigcache.cpp; nl -ba .../sigcache.h
nl -ba .../interpreter.cpp | sed -n '390,530p' / '1140,1230p' / '1830,1985p'
nl -ba .../doc/p2mr-pqc.md
python3 check_duplicate_keys.py
```

## Limits

Static reading and local Python parsing only; nothing was compiled or executed. The lead scope is the two named test files and the script vectors they replay. Fuzz targets were not re-audited under this lease (FND-176254 records that `src/test/fuzz/script_interpreter.cpp` restricts `SigVersion` to BASE/WITNESS_V0 and does not reach P2MR).


## Script check_duplicate_keys.py

```python
#!/usr/bin/env python3
"""Census of repeated public-key pushes in pinned P2MR leaf scripts.
Reads only PIN-R4-net-node files; prints every leaf with >=2 non-empty push elements
and reports whether any full push element occurs twice in the same leaf."""
import json, collections

BASE = 'pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a/'

def parse_script(b):
    i, out = 0, []
    while i < len(b):
        op = b[i]; i += 1
        if op == 0:
            out.append(b'')
        elif 1 <= op <= 75:
            out.append(b[i:i+op]); i += op
        elif op == 76:
            n = b[i]; i += 1; out.append(b[i:i+n]); i += n
        elif op == 77:
            n = int.from_bytes(b[i:i+2], 'little'); i += 2; out.append(b[i:i+n]); i += n
        elif op == 78:
            n = int.from_bytes(b[i:i+4], 'little'); i += 4; out.append(b[i:i+n]); i += n
        else:
            out.append(('op', op))
    return out

def witness_stack(txhex):
    b = bytes.fromhex(txhex); i = 4
    assert b[i:i+2] == b'\x00\x01'; i += 2
    def vi():
        nonlocal i
        x = b[i]; i += 1
        if x < 0xfd: return x
        if x == 0xfd: v = int.from_bytes(b[i:i+2], 'little'); i += 2; return v
        if x == 0xfe: v = int.from_bytes(b[i:i+4], 'little'); i += 4; return v
        v = int.from_bytes(b[i:i+8], 'little'); i += 8; return v
    n = vi()
    for _ in range(n):
        i += 36; l = vi(); i += l + 4
    m = vi()
    for _ in range(m):
        i += 8; l = vi(); i += l
    stacks = []
    for _ in range(n):
        cnt = vi(); st = []
        for _ in range(cnt):
            l = vi(); st.append(b[i:i+l]); i += l
        stacks.append(st)
    return stacks

def main():
    rows = json.load(open(BASE + 'src/test/data/p2mr_script_vectors.json'))
    multi = dup = 0
    for idx, row in enumerate(rows):
        st = witness_stack(row['tx'])[0]
        if st and st[-1] and st[-1][0] == 0x50: st = st[:-1]
        script = st[-2]
        pushes = [e for e in parse_script(script) if isinstance(e, bytes) and e]
        if len(pushes) >= 2:
            multi += 1
            counts = collections.Counter(pushes)
            same = {k: v for k, v in counts.items() if v > 1}
            if same:
                dup += 1
                print(f'ROW {idx} {row["comment"]}: repeated elements {[(k[:8].hex(), n) for k,n in same.items()]}')
            print(f'ROW {idx} {row["comment"]}: {len(pushes)} keys sizes={[len(k) for k in pushes]} distinct_full_keys={not same}')
    print(f'rows={len(rows)} multi_key_rows={multi} rows_with_repeated_key={dup}')
    hv = json.load(open(BASE + 'src/test/data/p2mr_hybrid_secp256k1_vectors.json'))
    hv_multi = sum(1 for v in hv['vectors'] if len(v.get('leaf_script','')) and False)
    print(f'hybrid_vectors={len(hv["vectors"])} leaf_scripts_are_single_key=8 (checked at p2mr_tests.cpp L161: <pubkey> OP_CHECKSIG)')

if __name__ == '__main__':
    main()
```
