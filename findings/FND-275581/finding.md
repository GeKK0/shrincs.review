---
id: FND-275581
type: finding
title: No threshold leaf in feature_p2mr.py tests an unknown or wrong-length key
summary: All four multi-key leaves in feature_p2mr.py hold only well-formed keys. No case puts an unknown or wrong-length key in a 2-of-3 or 2-of-2 slot, so OP_CHECKSIGADD handling of such keys (count one, count zero, or fail the whole script) is untested.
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
task: TASK-981377
lease: LSE-317965
finding_type: vector-gap
claim: At PIN-R4-net-node commit d8b78453361927175ce9c3c4465bd9294659f26a, test/functional/feature_p2mr.py defines four multi-key leaves (pqc_2of3 L227, pqc_hybrid3_2of3 L230, ecc_2of2 L249, ecc_hybrid_2of3 L252), and every key in every slot is a well-formed key (49/115/147 bytes in 0xc2; 66/98 bytes in 0xc4). Every unknown-type, wrong-length and empty key leaf is single-key (L233-242, L255-259), and all 13 multi-key rows of the 152 exported script vectors also use only well-formed keys; consequently no pinned case exercises OP_CHECKSIGADD with an UNKNOWN or MALFORMED key.
targets:
- COD-net-node-p2mr-func-setup
- COD-net-node-p2mr-func-cases
- COD-net-node-p2mr-checksig
claimed_severity: informational
assumptions:
- PIN-R4-net-node is shrincsnet/bitcoin-dev at d8b78453361927175ce9c3c4465bd9294659f26a; blob hashes recomputed locally match feature_p2mr.py 3e9387acd9aec9119c7053ecd25b466d0b985882, interpreter.cpp 2f3989308d270872db9e1c869b9084d232eb8925, interpreter.h edd2912195585fd0d795dcefb7c6104d75c8eff9, doc/p2mr-pqc.md 3b020bd70810c933a4b8315e2915e1bd0ffa10ea and p2mr_script_vectors.json 4e357b50574dc2e5c053ace195c1c0aa7d616b5c.
- The 152 rows of p2mr_script_vectors.json are the exported spends of feature_p2mr.py make_cases/make_tree (file docstring L13-14; matching comments). Each row's witness stack was decoded by my own Python script check_threshold_keys.py; nothing in the node repository was built or executed.
- The four multi-key leaves are the three 2-of-3 leaves (pqc_2of3, pqc_hybrid3_2of3, ecc_hybrid_2of3) and the 2-of-2 leaf ecc_2of2; the 2-of-2 leaf uses OP_CHECKSIGVERIFY rather than OP_CHECKSIGADD.
evidence: 'Static read of pinned test/functional/feature_p2mr.py, src/script/interpreter.cpp, src/script/interpreter.h, src/test/data/p2mr_script_vectors.json and doc/p2mr-pqc.md, plus my own Python parser check_threshold_keys.py (output in check_threshold_keys.out). (1) feature_p2mr.py L227 pqc_2of3 = [k_shrincs1 (49B, 0x01), k_hybrid (115B, 0x03), k_shrincs2 (49B, 0x01)]; L230 pqc_hybrid3_2of3 = [k_shrincs1 (49B), k_hybrid3 (147B, 0x07), k_hybrid (115B)]; L249 ecc_2of2 = [p521_pubkey1 (66B), p521_pubkey2 (66B)]; L252 ecc_hybrid_2of3 = [e_hybrid1 (98B), e_hybrid2 (98B), p521_pubkey2 (66B)]. All are KNOWN by GetP2MRKeyType (interpreter.cpp L395-412; sizes in interpreter.h L289-320). (2) The malformed/truncated/ extended/unknown/empty key leaves at L233-242 and L255-259 are all single-key OP_CHECKSIG leaves (some with OP_NOT); their cases are L381-383, 387-389, 397-398, 403-406, 450, 454-455, 459-461. (3) Threshold cases L384-386, 391-395 and 451-453 vary only signatures and their order;
  L418-419 vary only the two valid P-521 signatures. (4) Python decode of all 152 vector rows: 13 multi-key rows (rows 67-69, 73-77, 94-95, 124-126) all hold KNOWN keys only; 19 single-key rows contain UNKNOWN, MALFORMED or EMPTY keys (rows 64-66, 70-72, 78-84, 127-128, 132-134, 143), and every one of those rows has a single OP_CHECKSIG, never OP_CHECKSIGADD or OP_CHECKSIGVERIFY. (5) Required behaviour: doc/p2mr-pqc.md L83-99 states a known type with wrong size fails the script with or without a signature, an unknown type with non-empty signature succeeds (non-standard), and an empty signature makes the check false; interpreter.cpp L435-452 implements this and L1198-1216 makes OP_CHECKSIGADD add 1 only when EvalChecksig returns success and continue on failure, while MALFORMED returns SCRIPT_ERR_P2MR_PUBKEY_SIZE and aborts. In the 0xc4 leaf, size is the type (L398-401), so 97- and 99-byte keys are UNKNOWN, not MALFORMED. Commands run: python3 check_threshold_keys.py; local git-blob SHA-1
  recomputation from the pinned files.'
finder_confidence: 0.94
prior_art: At PIN-R4-net-node, GRV-017052 already answered that OP_CHECKSIGADD counts an unknown P2MR key type as 1 for a non-empty signature and 0 for an empty one, and recorded that p2mr_script_vectors.json tests unknown types only with OP_CHECKSIG while every 2-of-3 row uses known keys. GRV-019039 and GRV-019223 executed malformed 0xc2 keys through OP_CHECKSIGADD on regtest and found SCRIPT_ERR_P2MR_PUBKEY_SIZE even for an empty signature, while GRV-087448's follow-up asks whether any k-of-n vector pairs an empty signature with a malformed key beside a valid one. FND-175607 and FND-177662 recorded that the single-key P-521-in-PQC-leaf Case runs only the wrong-size arm, FND-182077 recorded missing malformed-length cells in single-key leaves, and GRV-176068 recorded the missing 65/67-byte single-key ECC lengths. This check differs by enumerating all four multi-key leaves in feature_p2mr.py and all 152 exported vector rows, showing every slot in them holds a well-formed key and that every
  unknown/wrong-length/empty key is single-key, and by naming the discriminating threshold cases (including the 0xc4 case where a wrong length is an UNKNOWN type) that would catch a verifier diverging only on OP_CHECKSIGADD.
pins:
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 223-264
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L223-L264
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 381-406
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L381-L406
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
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 395-455
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L395-L455
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 1198-1216
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L1198-L1216
- pin: PIN-R4-net-node
  path: doc/p2mr-pqc.md
  blob: 3b020bd70810c933a4b8315e2915e1bd0ffa10ea
  lines: 77-99
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L77-L99
- pin: PIN-R4-net-node
  path: src/test/data/p2mr_script_vectors.json
  blob: 4e357b50574dc2e5c053ace195c1c0aa7d616b5c
  lines: 1-1218
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_script_vectors.json#L1-L1218
links:
- type: about
  target: COD-net-node-p2mr-func-setup
- type: cites
  target: FND-175607
- type: cites
  target: GRV-176068
- type: cites
  target: GRV-017052
- type: cites
  target: GRV-019039
- type: cites
  target: GRV-019223
- type: cites
  target: GRV-087448
- type: cites
  target: FND-177662
- type: cites
  target: FND-182077
---

# No threshold leaf in feature_p2mr.py tests an unknown or wrong-length key

## What the text says

P2MR rules in doc/p2mr-pqc.md, lines 77-99, and src/script/interpreter.cpp, lines 395-455, make a key of type 0x01/0x03/0x07 with another length malformed, failing the script even with an empty signature. Other types are unknown: a non-empty signature succeeds in a block, an empty one fails, and relay policy rejects them. feature_p2mr.py, lines 223-264, builds four multi-key leaves.

## The issue

This is a functional-test coverage issue, not a scheme defect. All four multi-key leaves hold well-formed keys. Every unknown-type, wrong-length and empty key is in a single-key leaf, and all 13 multi-key rows of the 152 vectors use well-formed keys. No case reaches OP_CHECKSIGADD with such a key; a verifier mishandling that opcode passes every pinned case.

## Does it matter

Shipped code is correct: the interpreter classifies keys before updating the counter, so unknown types preserve the success bit and malformed keys fail the script. Yet the rule is unpinned for threshold leaves: a verifier mishandling these keys there would pass feature_p2mr.py and its vectors, letting a key count differently or an unspendable leaf appear spendable.

## What would fix it

Add 2-of-3 cases with a slot holding an unknown-type key and another a wrong-length known-type key, with empty and non-empty signatures. A non-empty unknown-key signature must count one under consensus and fail only relay policy; an empty one must count zero. A wrong-length known-type key must fail the script with the key-size error. Export as vectors.

## Words I introduce

Multi-key leaf: a leaf script with more than one signature check. Slot: one key and its signature position in such a script.

# LSE-317965 / TASK-981377 / ASK-023209 working notes

## Lead

Does any threshold leaf in `test/functional/feature_p2mr.py` hold an unknown or wrong-length key in one of its slots? Does any case put an unknown-type or wrong-length key into one slot of a multi-key script, and in that script does the opcode that adds to the counter treat such a key as a check that succeeded, as a check that failed, or as a reason to fail the whole script?

Pins used: `PIN-R4-net-node` (`shrincsnet/bitcoin-dev` at `d8b78453361927175ce9c3c4465bd9294659f26a`), not `/data/repo`.

## Answer

**No.** None of the multi-key leaves in `feature_p2mr.py` holds an unknown-type or wrong-length key. Every unknown-type, wrong-length and empty key sits in a single-key leaf. The same holds for all 13 multi-key rows of the 152 exported rows of `src/test/data/p2mr_script_vectors.json`.

There are **four** multi-key leaves, not three:

| Leaf | Line | Script keys (bytes / type) | Leaf version | Signature opcode |
|---|---|---|---|---|
| `pqc_2of3` | L227 | `k_shrincs1` 49 / 0x01, `k_hybrid` 115 / 0x03, `k_shrincs2` 49 / 0x01 | 0xc2 | `OP_CHECKSIG`, `OP_CHECKSIGADD`, `OP_CHECKSIGADD`, `OP_2 OP_NUMEQUAL` |
| `pqc_hybrid3_2of3` | L230 | `k_shrincs1` 49 / 0x01, `k_hybrid3` 147 / 0x07, `k_hybrid` 115 / 0x03 | 0xc2 | same 2-of-3 shape |
| `ecc_2of2` | L249 | `p521_pubkey1` 66, `p521_pubkey2` 66 | 0xc4 | `OP_CHECKSIGVERIFY`, `OP_CHECKSIG` |
| `ecc_hybrid_2of3` | L252 | `e_hybrid1` 98, `e_hybrid2` 98, `p521_pubkey2` 66 | 0xc4 | same 2-of-3 shape |

Every key above is KNOWN under `GetP2MRKeyType` (`src/script/interpreter.cpp` L395-412; sizes in `src/script/interpreter.h` L289-320).

All malformed/truncated/extended/unknown/empty key leaves are single-key:
- 0xc2: L233-242, cases L381-383, L387-389, L397-398, L401-406.
- 0xc4: L255-259, cases L450, L454-455, L456-457, L459-461.

Threshold cases L384-386, L391-395, L451-453 vary only signatures/order. L418-419 vary only the two P-521 signatures.

## What the code would do if such a key were in a threshold slot

From `src/script/interpreter.cpp` L414-455 and L1198-1216:

- **0xc2 leaf, known type byte 0x01/0x03/0x07 with wrong size** (MALFORMED): `EvalChecksigP2MR` returns `SCRIPT_ERR_P2MR_PUBKEY_SIZE` at L441-442 without reading `success`; `OP_CHECKSIGADD` returns false at L1211 before updating the counter. Outcome: **the whole script fails**, with or without a signature (subject to the validation-weight check first, L426-430).
- **0xc2 leaf, unknown type byte (anything other than 0x01/0x03/0x07)**: `success = !sig.empty()` at L422; the UNKNOWN arm returns true at L443-452. **Non-empty signature: check succeeds, `OP_CHECKSIGADD` adds 1** (L1215). **Empty signature: check fails, adds 0** and the script keeps counting. Under relay flags (`SCRIPT_VERIFY_DISCOURAGE_UPGRADABLE_PUBKEYTYPE`, L449-451), **both cases fail the whole script** with `SCRIPT_ERR_DISCOURAGE_UPGRADABLE_PUBKEYTYPE`; block consensus accepts the non-empty case and counts 0 for the empty case.
- **0xc4 leaf, wrong-length key**: size is the key type (L398-401). 66 bytes = P-521 known, 98 bytes = P-521+secp256k1 known; any other non-empty size (including 97 or 99 bytes) is UNKNOWN, with the same success/failure/policy outcomes as the unknown 0xc2 case. There is no MALFORMED class in 0xc4.
- **empty key**: fails with `SCRIPT_ERR_TAPSCRIPT_EMPTY_PUBKEY` at L432-434 regardless of signature.

This is required by `doc/p2mr-pqc.md` L77-99 and by the interpreter's own comments at L416-421 and L444-448. It is already recorded behavior: GRV-017052 (unknown key in `OP_CHECKSIGADD` adds 1/0, only tested with `OP_CHECKSIG`), GRV-019039 and GRV-019223 (malformed c2 key fails `OP_CHECKSIGADD` with key-size error even for empty sig, confirmed on regtest).

## Exported vector check

Script `check_threshold_keys.py` decodes every row of `src/test/data/p2mr_script_vectors.json` (152 rows) and classifies each key push preceding `OP_CHECKSIG`/`OP_CHECKSIGVERIFY`/`OP_CHECKSIGADD`:

- 13 multi-key rows:
  - 67-69: 2-of-3, 0xc2, keys 49/0x01, 147/0x07, 115/0x03 (all KNOWN)
  - 73-77: 2-of-3, 0xc2, keys 49/0x01, 115/0x03, 49/0x01 (all KNOWN)
  - 94-95: 2-of-2, 0xc4, keys 66, 66 (both KNOWN)
  - 124-126: 2-of-3, 0xc4, keys 98, 98, 66 (all KNOWN)
- 19 single-key rows carry UNKNOWN, MALFORMED or EMPTY keys (rows 64-66, 70-72, 78-84, 127-128, 132-134, 143); every one uses `OP_CHECKSIG` only, none uses `OP_CHECKSIGADD` or `OP_CHECKSIGVERIFY`.

Command: `python3 check_threshold_keys.py` (output kept in `check_threshold_keys.out`).

Local blob SHA-1 recomputation matched:
- `test/functional/feature_p2mr.py` `3e9387acd9aec9119c7053ecd25b466d0b985882`
- `src/script/interpreter.cpp` `2f3989308d270872db9e1c869b9084d232eb8925`
- `src/script/interpreter.h` `edd2912195585fd0d795dcefb7c6104d75c8eff9`
- `doc/p2mr-pqc.md` `3b020bd70810c933a4b8315e2915e1bd0ffa10ea`
- `src/test/data/p2mr_script_vectors.json` `4e357b50574dc2e5c053ace195c1c0aa7d616b5c`

## Outcome decision

Outcome: **finding** (`vector-gap`, informational).

The lead's premise is correct: every unknown/wrong-length/empty key is in a single-key leaf. That leaves the `OP_CHECKSIGADD` threshold path untested for unknown-type and wrong-length keys. A verifier whose `OP_CHECKSIGADD` branch alone either treats an unknown key as a failed check (adds 0), or treats a wrong-length known-type key as a skipped slot rather than aborting the script, passes every pinned functional case and all 152 exported vectors. This is a real gap on a shared path, not coverage by `EvalChecksigP2MR` being shared.

GRV-017052 already noted the same gap for **unknown-type keys in the vector file** and suggested a 2-of-3 row with an unknown key. This record extends that to the functional test's four multi-key leaves, includes wrong-length known-type keys (MALFORMED in 0xc2) and wrong-length ECC keys (UNKNOWN in 0xc4), and identifies the 13 multi-key rows and 19 single-key special-key rows in the exported vectors. Required prior citations: FND-175607 and FND-177662 (single-key P-521-in-PQC-leaf wrong-size branch), GRV-176068 (single-key ECC length census), FND-182077 (malformed length matrix gaps in single-key leaves). GRV-019039/GRV-019223/GRV-087448 establish the malformed-key threshold behavior or ask the open k-of-n coverage question.

No node build or regtest run was needed: the question is settled by pinned text plus the local JSON decode; behaviour matches doc and code.


## Script check_threshold_keys.py

```python
#!/usr/bin/env python3
"""Decode p2mr_script_vectors.json witness stacks and classify keys in multi-key leaves."""
import json, sys
from pathlib import Path

PIN = Path('pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a')
rows = json.loads((PIN / 'src/test/data/p2mr_script_vectors.json').read_text())

def varint(b, i):
    x = b[i]
    if x < 0xfd:
        return x, i + 1
    if x == 0xfd:
        return int.from_bytes(b[i+1:i+3], 'little'), i + 3
    if x == 0xfe:
        return int.from_bytes(b[i+1:i+5], 'little'), i + 5
    return int.from_bytes(b[i+1:i+9], 'little'), i + 9

def parse_witness(tx):
    i = 4
    assert tx[i:i+2] == b'\x00\x01', tx[i:i+2]
    i += 2
    nvin, i = varint(tx, i)
    assert nvin == 1
    i += 32 + 4
    slen, i = varint(tx, i)
    i += slen + 4
    nvout, i = varint(tx, i)
    assert nvout == 1
    i += 8
    plen, i = varint(tx, i)
    i += plen
    nitems, i = varint(tx, i)
    stack = []
    for _ in range(nitems):
        l, i = varint(tx, i)
        stack.append(tx[i:i+l])
        i += l
    return stack

def script_ops(script):
    i = 0
    out = []
    while i < len(script):
        op = script[i]; i += 1
        if 1 <= op <= 0x4b:
            out.append(('push', script[i:i+op])); i += op
        elif op == 0:
            out.append(('push', b''))
        elif op == 0x4c:
            l = script[i]; i += 1
            out.append(('push', script[i:i+l])); i += l
        elif op == 0x4d:
            l = int.from_bytes(script[i:i+2], 'little'); i += 2
            out.append(('push', script[i:i+l])); i += l
        elif op == 0x4e:
            l = int.from_bytes(script[i:i+4], 'little'); i += 4
            out.append(('push', script[i:i+l])); i += l
        else:
            out.append(('op', op))
    return out

def classify(version, key):
    if not key:
        return 'EMPTY'
    if version == 0xc2:
        if key[0] == 0x01:
            return 'KNOWN' if len(key) == 49 else 'MALFORMED'
        if key[0] == 0x03:
            return 'KNOWN' if len(key) == 115 else 'MALFORMED'
        if key[0] == 0x07:
            return 'KNOWN' if len(key) == 147 else 'MALFORMED'
        return 'UNKNOWN'
    if version == 0xc4:
        return 'KNOWN' if len(key) in (66, 98) else 'UNKNOWN'
    return 'OUT_OF_SCOPE'

multi = []
bad_multi = []
single_bad = []
for idx, row in enumerate(rows):
    tx = bytes.fromhex(row['tx'])
    stack = parse_witness(tx)
    annex = len(stack) >= 2 and stack[-1][:1] == b'\x50'
    if annex:
        # This fixture has no annex rows under 0xc2/0xc4 except where noted; drop it.
        stack = stack[:-1]
    if len(stack) < 2 or not stack[-1]:
        print('short/empty-control row', idx, row['comment'], [len(x) for x in stack])
        continue
    ctrl = stack[-1]
    script = stack[-2]
    version = ctrl[0] & 0xfe
    ops = script_ops(script)
    keys = []
    sigops = []
    for j, (kind, val) in enumerate(ops):
        if kind == 'op' and val in (0xac, 0xad, 0xba): # CHECKSIG, CHECKSIGVERIFY, CHECKSIGADD
            # preceding decoded push is the key push
            prev = ops[j-1] if j > 0 else ('none', b'')
            if prev[0] == 'push':
                key = prev[1]
                keys.append((val, len(key), classify(version, key), key[:1].hex()))
                sigops.append(val)
    if len(sigops) >= 2:
        multi.append((idx, row['comment'], hex(version), [hex(x) for x in sigops], keys))
        if any(c not in ('KNOWN',) for _, _, c, _ in keys):
            bad_multi.append((idx, keys))
    else:
        for op, ln, cls, first in keys:
            if cls in ('UNKNOWN', 'MALFORMED', 'EMPTY'):
                single_bad.append((idx, row['comment'], cls, ln, first, hex(version), hex(op)))

print('total rows:', len(rows))
print('multi-key rows:', len(multi))
for m in multi:
    print(m)
print('multi-key rows with non-KNOWN key:', bad_multi)
print('single-key rows with UNKNOWN/MALFORMED/EMPTY key:', len(single_bad))
for s in single_bad:
    print(s)
```
