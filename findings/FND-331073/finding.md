---
id: FND-331073
type: finding
title: No 0xc2 script test commits two distinct P-521 keys to hybrid checks
summary: All 24 PQC leaves in feature_p2mr.py use only p521_pubkey1 for every hybrid key, including both keys of pqc_hybrid3_2of3; every 0xc2 script in the functional cases and 152 script vectors holds at most one P-521 key. A verifier reusing one P-521 key across hybrid checks would pass every test.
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
task: TASK-996497
lease: LSE-380062
finding_type: vector-gap
claim: 'At PIN-R4-net-node commit d8b78453361927175ce9c3c4465bd9294659f26a, all 24 PQC leaves of feature_p2mr.py make_tree (lines 223-247) contain only p521_pubkey1 as a P-521 key: 13 embed it and 11 embed none; p521_pubkey2 appears only in the ECC leaves at lines 249 and 252. Both hybrid keys of pqc_hybrid3_2of3 (line 230) carry p521_pubkey1, and every 0xc2 script in its three cases (lines 384-386) and in the 152 rows of p2mr_script_vectors.json has at most one distinct P-521 key (rows 67-69 repeat 0169c5ae8b7ec175). No pinned test therefore exercises a 0xc2 script with two distinct committed P-521 keys.'
targets:
- COD-net-node-p2mr-func-setup
- SPC-net-node-p2mr-pqc-leaf
claimed_severity: informational
assumptions:
- 'PIN-R4-net-node is shrincsnet/bitcoin-dev at d8b78453361927175ce9c3c4465bd9294659f26a; local git hash-object values match the pin: feature_p2mr.py 3e9387acd9aec9119c7053ecd25b466d0b985882, test_framework/p2mr.py c60c44d37441c2a1f128e05fe415a28bc49f39b3, p2mr_script_vectors.json 4e357b50574dc2e5c053ace195c1c0aa7d616b5c, p2mr_hybrid_secp256k1_vectors.json 8edc966210718e40727c6b632dbd650adea97970, interpreter.cpp 2f3989308d270872db9e1c869b9084d232eb8925, doc/p2mr-pqc.md 3b020bd70810c933a4b8315e2915e1bd0ffa10ea, p2mr_tests.cpp ca0e2ed550a0428f227bc8214aacd1a8085b41d5.'
- The P2MR test surface is feature_p2mr.py, its exported 152 script vectors, p2mr_hybrid_secp256k1_vectors.json and p2mr_tests.cpp; a grep of src/test, test/functional and contrib for P2MR_LEAF_PQC, LEAF_VERSION_PQC and OP_CHECKSIGADD found no other 0xc2 multi-key script.
- The required behaviour is per-key P-521 verification for each hybrid key in a 0xc2 script, as stated in doc/p2mr-pqc.md lines 79-130 and implemented per call at interpreter.cpp lines 1918-1970; the record claims a missing test, not a defect in that implementation.
evidence: 'Read PIN-R4-net-node files: test/functional/feature_p2mr.py (blob 3e9387ac) lines 201-266 and 332-386; test/functional/test_framework/p2mr.py (c60c44d3) lines 110-131; src/test/data/p2mr_script_vectors.json (4e357b50) rows 67-69 at lines 538-561 and all 152 rows by parser; src/test/data/p2mr_hybrid_secp256k1_vectors.json (8edc9662) all 8 rows; src/test/p2mr_tests.cpp (ca0e2ed5) lines 58-135; doc/p2mr-pqc.md (3b020bd7) lines 71-122; src/script/interpreter.cpp (2f398930) lines 1914-1977. Ran check_tree.py: AST census of make_tree gives 40 leaves = 24 pqc + 14 ecc + 0xc0 + 0xc6; all P-521 keys in the 24 pqc leaves are p521_pubkey1, 13 leaves carry it, and only pqc_hybrid3_2of3 carries two hybrid keys (both p521_pubkey1). Ran check_p521.py: decoded all 152 script-vector witnesses; the maximum number of distinct P-521 components in any 0xc2 script is 1; the only 0xc2 scripts with two hybrid keys are rows 67-69 and both keys carry 0169c5ae8b7ec175 (p521_pubkey1); 0xc4 scripts reach
  2 distinct P-521 keys (ecc_2of2, ecc_hybrid_2of3). The 8 hybrid_secp256k1 vectors are single 0x07-key scripts (four 0xc2 rows, each 1 distinct P-521 key). No node, unit test or functional test was compiled or run; the finding rests on static reading and the two Python parsers.'
finder_confidence: 0.86
prior_art: FND-275109 reports that no 0xc2 or 0xc4 leaf repeats one exact public key under OP_CHECKSIGADD for the signature-cache path; here the public keys are different but share a P-521 component, so the repeated-component case is distinct. GRV-187134 observed that both hybrid keys of pqc_hybrid3_2of3 share p521_pubkey1 (secret e1) and counted the secret sets of that leaf, but did not assess whether any PQC script commits two distinct P-521 keys. GRV-177072 (ASK-023171) already records that all PQC hybrid keys use p521_pubkey1 and that case L355 bounds a single hybrid key to its committed p521_pubkey; it did not examine the case of two hybrid keys in one 0xc2 script. GRV-185161 re-censused the tree and recorded the cross-version use of p521_pubkey1, concluding no new defect; it did not test the two-distinct-P-521-keys-in-one-script case either. This check extends those records by parsing all 152 script-vector scripts and the make_tree leaf construction and showing that every 0xc2 script
  has at most one distinct P-521 key, while 0xc4 scripts do have two.
pins:
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 201-266
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L201-L266
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 332-386
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L332-L386
- pin: PIN-R4-net-node
  path: src/test/data/p2mr_script_vectors.json
  blob: 4e357b50574dc2e5c053ace195c1c0aa7d616b5c
  lines: 538-561
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_script_vectors.json#L538-L561
- pin: PIN-R4-net-node
  path: doc/p2mr-pqc.md
  blob: 3b020bd70810c933a4b8315e2915e1bd0ffa10ea
  lines: 71-122
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L71-L122
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 1914-1976
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L1914-L1976
- pin: PIN-R4-net-node
  path: src/test/data/p2mr_hybrid_secp256k1_vectors.json
  blob: 8edc966210718e40727c6b632dbd650adea97970
  lines: 1-269
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_hybrid_secp256k1_vectors.json#L1-L269
- pin: PIN-R4-net-node
  path: src/test/p2mr_tests.cpp
  blob: ca0e2ed550a0428f227bc8214aacd1a8085b41d5
  lines: 55-135
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L55-L135
- pin: PIN-R4-net-node
  path: test/functional/test_framework/p2mr.py
  blob: c60c44d37441c2a1f128e05fe415a28bc49f39b3
  lines: 110-131
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/test_framework/p2mr.py#L110-L131
links:
- type: about
  target: COD-net-node-p2mr-func-setup
- type: cites
  target: FND-275109
- type: cites
  target: GRV-187134
- type: cites
  target: GRV-177072
- type: cites
  target: GRV-185161
---

# No 0xc2 script test commits two distinct P-521 keys to hybrid checks

## What the text says

doc/p2mr-pqc.md, lines 71-122, defines a PQC-leaf key of type 0x03 or 0x07 as carrying its own 66-byte P-521 key, requires every component of a hybrid signature to verify, and says both leaf versions use the same opcodes including OP_CHECKSIGADD. Each hybrid check must therefore verify against the P-521 key committed in its own public key.

## The issue

This is a test-coverage issue in one implementation's test suite, not in the consensus code. In test/functional/feature_p2mr.py, lines 201-266, every hybrid key in a 0xc2 leaf uses p521_pubkey1, and the two hybrid keys of pqc_hybrid3_2of3 (lines 230 and 384-386) use that same key twice. No case, and no row of the 152 script vectors, places two distinct P-521 keys in one 0xc2 script; distinct P-521 keys in one script occur only under the other leaf version.

## Does it matter

A 0xc2 implementation that reused the first hybrid key's P-521 component for later hybrid checks in the same script would pass every existing test, yet reject a valid two-key script or accept a signature under the wrong key. Implementers porting the verifier therefore get no test that distinguishes independent per-key P-521 verification.

## What would fix it

Add a 0xc2 leaf whose two hybrid keys carry distinct P-521 keys, with one valid spend and one spend that swaps or alters one P-521 signature, and export the cases into the script vectors.

## Words I introduce

test-coverage issue: a behaviour the document requires that no checked-in test exercises.

# Working notes, lease LSE-380062, lead ASK-032301

## Question

Does `make_tree` in `test/functional/feature_p2mr.py` embed only `p521_pubkey1` across all 24
PQC (leaf version `0xc2`) leaves, including both hybrid keys in `pqc_hybrid3_2of3`, and does that
leave verification of two distinct P-521 public keys within one PQC script untested?

## Answer

Yes to both, and the second is a real test-coverage gap (informational vector-gap).

- The only P-521 public key embedded in any of the 24 PQC leaves of `make_tree` is
  `p521_pubkey1`. Thirteen of the 24 PQC leaves embed it (the other 11 embed no P-521 key at
  all). `p521_pubkey2` appears only in the 0xc4 ECC leaves `ecc_2of2` (line 249) and
  `ecc_hybrid_2of3` (line 252). Both hybrid keys of `pqc_hybrid3_2of3` -- `k_hybrid3` (type
  0x07, line 215) and `k_hybrid` (type 0x03, line 214) -- carry `p521_pubkey1`.
- No pinned test places two distinct committed P-521 public keys in one 0xc2 script. The only
  0xc2 script with two hybrid keys is `pqc_hybrid3_2of3`; its three cases (lines 384-386) and
  its three exported vector rows 67-69 all use `p521_pubkey1` twice. The 0xc4 script
  `ecc_hybrid_2of3` does contain two distinct P-521 keys (lines 220, 252), so the contrast is
  specific to the 0xc2/PQC branch.
- Consequence: a 0xc2 verifier that bound every hybrid `OP_CHECKSIGADD` in a script to the
  first hybrid key's P-521 component would pass every pinned test, yet reject a valid script
  whose second hybrid key commits a different P-521 key, or accept a signature under the wrong
  key. The behaviour required is stated in `doc/p2mr-pqc.md` lines 71-122 (each 0x03/0x07 key
  carries its own 66-byte P-521 key; all components must verify; both leaf versions use the
  same opcodes including `OP_CHECKSIGADD`).

## Pinned files and blob hashes

Computed with `git hash-object` in
`pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a` (PIN-R4-net-node,
commit `d8b78453361927175ce9c3c4465bd9294659f26a`):

| path | blob |
|---|---|
| `test/functional/feature_p2mr.py` | `3e9387acd9aec9119c7053ecd25b466d0b985882` |
| `test/functional/test_framework/p2mr.py` | `c60c44d37441c2a1f128e05fe415a28bc49f39b3` |
| `src/test/data/p2mr_script_vectors.json` | `4e357b50574dc2e5c053ace195c1c0aa7d616b5c` |
| `src/test/data/p2mr_hybrid_secp256k1_vectors.json` | `8edc966210718e40727c6b632dbd650adea97970` |
| `src/script/interpreter.cpp` | `2f3989308d270872db9e1c869b9084d232eb8925` |
| `doc/p2mr-pqc.md` | `3b020bd70810c933a4b8315e2915e1bd0ffa10ea` |
| `src/test/p2mr_tests.cpp` | `ca0e2ed550a0428f227bc8214aacd1a8085b41d5` |

## Key source lines

- `test/functional/feature_p2mr.py` lines 201-209: `p521_pubkey1` from seed `b"one"`,
  `p521_pubkey2` from seed `b"two"`.
- lines 211-221: `k_hybrid = pqc_hybrid_pubkey(shrincs2, p521_pubkey1)`,
  `k_hybrid3 = pqc_hybrid_secp256k1_pubkey(shrincs3, p521_pubkey1, secp_pubkey1)`,
  `k_hybrid3_bad_secp` also `p521_pubkey1`, `e_hybrid1` `p521_pubkey1`, `e_hybrid2`
  `p521_pubkey2`.
- lines 223-247: the 24 `pqc` leaves; line 230 `pqc_hybrid3_2of3` =
  `k_shrincs1 CHECKSIG, k_hybrid3 CHECKSIGADD, k_hybrid CHECKSIGADD, 2 NUMEQUAL`.
- lines 248-261: the 14 `ecc` leaves; line 249 `ecc_2of2` and line 252
  `ecc_hybrid_2of3` are the only leaves containing `p521_pubkey2`.
- lines 384-386: the three `pqc_hybrid3_2of3` cases. L384 spends hybrid + hybrid3;
  L385 spends SHRINCS + hybrid3; L386 puts a hybrid3 signature at the hybrid slot and
  expects `ERR_P521` (a key-type/signature-format failure, not a distinct-P-521-key case).
- `doc/p2mr-pqc.md` lines 71-75 (both leaf versions are BIP 342 tapscript opcodes including
  `OP_CHECKSIGADD`), 79-85 (0x03 and 0x07 key layout with 66-byte P-521 key), 112-122 (both /
  all components must verify), 124-130 (general rule).
- `src/script/interpreter.cpp` lines 1914-1977: PQC branch extracts `p521_pubkey` from each
  popped `pubkey` (lines 1922-1930) and verifies at line 1970. The current code is per-key
  and sound; the finding is missing test coverage, not a code defect.
- `src/test/p2mr_tests.cpp` lines 58-105 and 107-135: unit test replays the 152 script vectors
  (exported from `feature_p2mr.py`) and the 8 separate hybrid-secp256k1 vectors, whose leaf
  scripts each contain one 0x07 key.
- `test/functional/test_framework/p2mr.py` lines 115-124: 0x03 key = type || 48-byte SHRINCS
  || 66-byte P-521; 0x07 key = type || SHRINCS || P-521 || 32-byte secp256k1.

## Scripts run

Both scripts live in this folder and only read pinned files:

- `check_tree.py`: AST-parses `make_tree`. Output:
  - total leaves 40, by version 24 pqc, 14 ecc, one 0xc0, one 0xc6
  - all P-521 keys in pqc leaves = `['p521_pubkey1']`
  - 13 pqc leaves carry a P-521 key; only `pqc_hybrid3_2of3` carries two hybrid keys, both
    `p521_pubkey1`
- `check_p521.py`: parses all 152 transactions in `p2mr_script_vectors.json`, extracts witness
  script and control block, parses script pushes, classifies leaf version. Output:
  - 152 rows
  - 0xc2 max distinct P-521 components in one script = 1
  - only 0xc2 scripts with two hybrid keys: rows 67-69 (`2 of 3, hybrid secp256k1 and hybrid`;
    `2 of 3, SHRINCS and hybrid secp256k1`; `2 of 3, hybrid secp256k1 signature for the hybrid
    key`), each with two hybrid components both equal to `0169c5ae8b7ec175...` (`p521_pubkey1`)
  - 0xc4 max distinct P-521 components in one script = 2 (contrast: `ecc_2of2`,
    `ecc_hybrid_2of3`)
  - 8 `p2mr_hybrid_secp256k1_vectors.json` rows; the four PQC 0xc2 rows each have one hybrid
    key
  - `p521_pubkey2` occurs in `feature_p2mr.py` only at lines 206, 220, 249, 252.

Additional grep: `P2MR_LEAF_PQC`, `LEAF_VERSION_PQC`, `0xc2`, `OP_CHECKSIGADD` across
`src/test`, `test/functional`, `contrib` (excluding `feature_p2mr.py`) found no other P2MR
0xc2 multi-key script; `contrib/p2mr/demo.py` lines 94-98 builds only single-key leaves and
`contrib/p2mr/gen_hybrid_secp256k1_vectors.py` lines 67-72 builds single-key 0x07/98-byte
leaves.

## Verification boundary

Static reading plus the two Python parsers above; the node, unit tests and functional test
were not built or run. The claim is about what the pinned tests exercise, not about any
observed execution or about a defect in the pinned C++ verifier.

## Prior records read / relation

- `FND-275109`: no 0xc2 or 0xc4 leaf repeats one exact PQC/ECC public key under
  OP_CHECKSIGADD (signature-cache path). Different case: here the two hybrid public keys are
  distinct byte strings but share their P-521 component.
- `GRV-187134`: counts distinct secrets in the `pqc_hybrid3_2of3` leaf and notes both hybrids
  share `e1` (`p521_pubkey1`); it does not assess two distinct P-521 keys per 0xc2 script.
- `GRV-177072` (ASK-023171): already records that PQC hybrid keys all reuse `p521_pubkey1` and
  that single-key case L355 binds the committed `p521_pubkey`. It does not examine a script
  with two hybrid keys and two distinct P-521 components.
- `GRV-185161`: census confirming `p521_pubkey2` is in no 0xc2 leaf and `p521_pubkey1` is
  shared across leaf versions; concludes no new defect and does not test the two-distinct-key
  case.
- Other required prior records read: `FND-274659`, `FND-275541`, `FND-288057`, `FND-292767`,
  `FND-294302`, `GRV-186792`, `GRV-186830`, `GRV-187592`, `GRV-187612`; none concerns
  two distinct P-521 keys in one 0xc2 script.

## Outcome

Finding, `vector-gap`, informational severity. Suggested fix: add a 0xc2 leaf whose two hybrid
keys carry distinct P-521 keys (for example one with `p521_pubkey1` and one with
`p521_pubkey2`), with a valid spend and a spend with one P-521 signature from the other key,
and export it to `p2mr_script_vectors.json`.


## Script check_p521.py

```python
import json
from pathlib import Path

ROOT = Path('pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a')

def read_varint(b, i):
    c = b[i]; i += 1
    if c < 0xfd: return c, i
    if c == 0xfd: return int.from_bytes(b[i:i+2],'little'), i+2
    if c == 0xfe: return int.from_bytes(b[i:i+4],'little'), i+4
    return int.from_bytes(b[i:i+8],'little'), i+8

def parse_tx_witness(txhex):
    b = bytes.fromhex(txhex)
    i = 4
    has_wit = False
    if b[i] == 0 and b[i+1] == 1:
        has_wit = True; i += 2
    nin, i = read_varint(b, i)
    for _ in range(nin):
        i += 32 + 4
        sl, i = read_varint(b, i); i += sl
        i += 4
    nout, i = read_varint(b, i)
    for _ in range(nout):
        i += 8
        sl, i = read_varint(b, i); i += sl
    wit = []
    if has_wit:
        for _ in range(nin):
            n, i = read_varint(b, i)
            stack = []
            for _ in range(n):
                l, i = read_varint(b, i)
                stack.append(b[i:i+l]); i += l
            wit.append(stack)
    return wit

def parse_script_pushes(script):
    out = []
    i = 0
    while i < len(script):
        op = script[i]; i += 1
        if 1 <= op <= 75:
            out.append(script[i:i+op]); i += op
        elif op == 0:
            out.append(b'')
        elif op == 76:
            n = script[i]; i += 1; out.append(script[i:i+n]); i += n
        elif op == 77:
            n = int.from_bytes(script[i:i+2],'little'); i += 2; out.append(script[i:i+n]); i += n
        elif op == 78:
            n = int.from_bytes(script[i:i+4],'little'); i += 4; out.append(script[i:i+n]); i += n
        else:
            out.append(None)
    return out

def get_leaf(wit):
    items = wit[:]
    if len(items) >= 3 and items[-1] and items[-1][0] == 0x50:
        return items[-2], items[-3]
    if len(items) >= 2:
        return items[-1], items[-2]
    return b'', b''

def pqc_p521_components(script):
    comps = []
    for item in parse_script_pushes(script):
        if item is None: continue
        if len(item) == 115 and item[0] == 0x03: comps.append(item[49:115])
        elif len(item) == 147 and item[0] == 0x07: comps.append(item[49:115])
    return comps

def ecc_p521_components(script):
    comps = []
    for item in parse_script_pushes(script):
        if item is None: continue
        if len(item) == 66: comps.append(item)
        elif len(item) == 98: comps.append(item[:66])
    return comps

vecs = json.load(open(ROOT/'src/test/data/p2mr_script_vectors.json'))
pqc_max = 0; ecc_max = 0; two_hybrid_rows = []
for idx, row in enumerate(vecs):
    control, script = get_leaf(parse_tx_witness(row['tx'])[0])
    if not control or not script:
        continue
    lv = control[0] & 0xfe
    if lv == 0xc2:
        comps = pqc_p521_components(script)
        pqc_max = max(pqc_max, len(set(comps)))
        if len(comps) >= 2:
            two_hybrid_rows.append((idx, row['comment'], len(comps), len(set(comps)), comps[0].hex()[:16]))
    elif lv == 0xc4:
        comps = ecc_p521_components(script)
        ecc_max = max(ecc_max, len(set(comps)))

print('script vector rows:', len(vecs))
print('0xc2 max distinct P-521 components in one script:', pqc_max)
print('0xc2 rows with two hybrid keys:', two_hybrid_rows)
print('0xc4 max distinct P-521 components in one script:', ecc_max)

hv = json.load(open(ROOT/'src/test/data/p2mr_hybrid_secp256k1_vectors.json'))
counts = []
for row in hv['vectors']:
    script = bytes.fromhex(row['leaf_script'])
    if row['leaf_version'] == 0xc2:
        counts.append(len(set(pqc_p521_components(script))))
print('hybrid_secp256k1_vectors rows:', len(hv['vectors']), 'PQC rows distinct-P-521-per-script:', counts)

src = (ROOT/'test/functional/feature_p2mr.py').read_text().splitlines()
print('feature_p2mr.py p521_pubkey2 lines:')
for i, l in enumerate(src, 1):
    if 'p521_pubkey2' in l:
        print(' ', i, l.strip())
```


## Script check_tree.py

```python
import ast
from pathlib import Path
ROOT = Path('pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a')
src = (ROOT/'test/functional/feature_p2mr.py').read_text()
tree = ast.parse(src)
fn = next(n for n in ast.walk(tree) if isinstance(n, ast.FunctionDef) and n.name == 'make_tree')

# map key variable -> list of p521 key names it embeds
p521_vars = {
    'k_shrincs1': [], 'k_shrincs2': [],
    'k_hybrid': ['p521_pubkey1'],
    'k_hybrid3': ['p521_pubkey1'],
    'k_hybrid3_bad_secp': ['p521_pubkey1'],
    'e_hybrid1': ['p521_pubkey1'],
    'e_hybrid2': ['p521_pubkey2'],
    'e_hybrid_bad_secp': ['p521_pubkey1'],
    'bad_secp': [],
}

def p521_in_expr(node):
    found = []
    if isinstance(node, ast.Name):
        if node.id in p521_vars:
            found += p521_vars[node.id]
    elif isinstance(node, ast.Attribute):
        if node.attr in ('p521_pubkey1','p521_pubkey2'):
            found.append(node.attr)
    else:
        for ch in ast.iter_child_nodes(node):
            found += p521_in_expr(ch)
    return found

leaves = []
for node in ast.walk(fn):
    if isinstance(node, ast.Assign):
        for t in node.targets:
            if isinstance(t, ast.Attribute) and t.attr == 'tree':
                call = node.value
                assert isinstance(call, ast.Call)
                lst = call.args[0]
                for elt in lst.elts:
                    name = elt.elts[0].value
                    script = elt.elts[1]
                    version = elt.elts[2]
                    v = version.id if isinstance(version, ast.Name) else version.value
                    leaves.append((name, v, p521_in_expr(script)))

print('total leaves', len(leaves))
from collections import Counter
print('by version', Counter(v for _,v,_ in leaves))
pqc = [(n, keys) for n,v,keys in leaves if v == 'pqc']
print('pqc leaves', len(pqc))
print('pqc leaves with p521 keys:', [(n,k) for n,k in pqc if k])
print('all p521 keys in pqc leaves:', sorted(set(k for n,keys in pqc for k in keys)))
hyb = [(n,keys) for n,keys in pqc if any(k.startswith('p521') for k in keys)]
print('pqc hybrid leaves:', len(hyb))
for n,keys in hyb:
    print(' ', n, keys)
print('leaves with >=2 hybrid keys:', [(n,k) for n,k in pqc if sum(1 for x in k if x) >= 2])
```
