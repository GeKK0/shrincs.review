---
id: FND-331101
type: finding
title: No 0xc2 leaf moves a 521-6000-byte item through the altstack into the 1000-item test
summary: 'Yes: make_tree and all 152 script vectors use no OP_TOALTSTACK or OP_FROMALTSTACK, so no P2MR test checks the 6000-byte allowance across altstack moves or the combined 1000-item stack-plus-altstack cap. A 520-byte altstack cap or separate stack count would pass all existing tests.'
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
task: TASK-996517
lease: LSE-380091
finding_type: vector-gap
claim: At PIN-R4-net-node commit d8b78453361927175ce9c3c4465bd9294659f26a, make_tree in test/functional/feature_p2mr.py has no leaf version 0xc2 script that moves a 521-to-6000-byte element through OP_TOALTSTACK and OP_FROMALTSTACK, and no P2MR functional or vector test exercises the 6000-byte allowance across altstack moves or the combined 1000-item stack-plus-altstack limit. An implementation that caps the altstack at 520 bytes or counts the two stacks separately passes every existing P2MR test but disagrees on such a spend.
targets:
- COD-net-node-p2mr-func-setup
claimed_severity: informational
assumptions:
- PIN-R4-net-node is shrincsnet/bitcoin-dev at d8b78453361927175ce9c3c4465bd9294659f26a; cited line numbers are from that commit's pinned files.
- The functional test surface is test/functional/feature_p2mr.py, src/test/p2mr_tests.cpp and the two P2MR vector files; no other test was claimed to lack altstack coverage.
- The node was not built or run; statements about interpreter behaviour come from reading the pinned source, and the leaf/vector census was done with a read-only Python parser.
evidence: 'Pinned files at PIN-R4-net-node d8b78453: test/functional/feature_p2mr.py L223-266 lists 40 make_tree leaves plus self.single; L243 pqc_drop is CScript([OP_DROP, OP_TRUE]), L244 pqc_push is CScript([bytes(6000), OP_DROP, OP_TRUE]), L245 pqc_long_push is CScript([bytes(6001), OP_DROP, OP_TRUE]); L408-411 spend pqc_drop and pqc_push with a single witness element or push and no altstack opcode. doc/p2mr-pqc.md L71-75 says both P2MR leaf versions are BIP 342 tapscript with the same opcodes, and L138-140 permits 6000-byte stack elements in 0xc2. src/script/interpreter.cpp L791-808 implements OP_TOALTSTACK and OP_FROMALTSTACK as unchanged copies between stack and altstack; L1335-1337 rejects stack.size()+altstack.size() > MAX_STACK_SIZE; L547/L561-562 and L2093-2097 apply MaxScriptElementSize (6000 for P2MR_PQC at L382-386) to pushes and witness elements. Own script scan_altstack.py (python3) AST-parsed make_tree and decoded all 152 rows of src/test/data/p2mr_script_vectors.json via
  the pinned test_framework CTransaction parser, plus the 8 rows of p2mr_hybrid_secp256k1_vectors.json. Output: p2mr_construct at line 223 has 40 leaves, line 266 has 1; no leaf references altstack; OP_TOALTSTACK and OP_FROMALTSTACK counts in feature_p2mr.py are 0 and 0; 152 vectors have no row whose leaf script contains OP_TOALTSTACK or OP_FROMALTSTACK, max witness items 5, versions {0xc2:99, 0xc4:50, 0xc0:1, 0xc6:1, none:1}; 80 rows have some 521-6000-byte witness item but none moves one through the altstack; 8 hybrid vectors have no altstack row; src/test/p2mr_tests.cpp has 0 ALTSTACK mentions. No node binary was built or run.'
finder_confidence: 0.93
prior_art: GRV-179659 surveyed the same P2MR leaves and vectors for OP_TOALTSTACK/OP_FROMALTSTACK but framed the question around moving a CHECKSIG result and cleanstack, and did not examine the 521-6000-byte element allowance or the combined 1000-item stack-plus-altstack limit. GRV-185552 reported that make_tree lacks a combined 0xc2 1000-element/6000-byte count test and ran an ad hoc compiled alternate-stack harness, but it neither added nor pointed to a checked-in make_tree altstack leaf and did not test moving a 521-6000-byte element across the altstack; it treated the gap as already recorded by FND-005967 and GRV-023327. FND-005967's proposed stack-limit cases use 999/1001 initial main-stack elements and OP_2DROP, not altstack moves, and GRV-023327 counts only initial witness items. FND-190003 reports the 1000-element stack-plus-altstack gap for the separate hashstone implementation, not this node. Among the records already known on this target, FND-005967 is the nearest; my check differs
  by enumerating every make_tree leaf and all 152 node vectors for both altstack opcodes and by isolating the missing 0xc2 leaf that moves a 521-to-6000-byte element and crosses the joint 1000-item count. FND-274659, FND-275109, FND-275541, FND-288057, FND-292767 and FND-294302 address other feature_p2mr.py coverage (encoders, repeated keys, multisig conditionals, leaf versions, key exhaustion and Tripwire annex/hash types), GRV-187612 addresses OP_SUCCESS leaves, and GRV-186792, GRV-186830, GRV-187134 and GRV-187592 address markers, Tripwire leaves, multi-key spends and key structure, none of which covers altstack moves.
pins:
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 223-266
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L223-L266
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 243-245
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L243-L245
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 407-411
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L407-L411
- pin: PIN-R4-net-node
  path: doc/p2mr-pqc.md
  blob: 3b020bd70810c933a4b8315e2915e1bd0ffa10ea
  lines: 71-75
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L71-L75
- pin: PIN-R4-net-node
  path: doc/p2mr-pqc.md
  blob: 3b020bd70810c933a4b8315e2915e1bd0ffa10ea
  lines: 138-140
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L138-L140
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 791-808
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L791-L808
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 1335-1337
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L1335-L1337
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 547-562
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L547-L562
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 2093-2100
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L2093-L2100
- pin: PIN-R4-net-node
  path: src/test/data/p2mr_script_vectors.json
  blob: 4e357b50574dc2e5c053ace195c1c0aa7d616b5c
  lines: 1-1218
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_script_vectors.json#L1-L1218
links:
- type: about
  target: COD-net-node-p2mr-func-setup
- type: cites
  target: GRV-179659
- type: cites
  target: GRV-185552
- type: cites
  target: FND-005967
- type: cites
  target: GRV-023327
- type: cites
  target: FND-190003
- type: cites
  target: FND-274659
- type: cites
  target: FND-275109
- type: cites
  target: FND-275541
- type: cites
  target: FND-288057
- type: cites
  target: FND-292767
- type: cites
  target: FND-294302
- type: cites
  target: GRV-186792
- type: cites
  target: GRV-186830
- type: cites
  target: GRV-187134
- type: cites
  target: GRV-187592
- type: cites
  target: GRV-187612
---

# No 0xc2 leaf moves a 521-6000-byte item through the altstack into the 1000-item test

## What the text says

doc/p2mr-pqc.md, lines 71-75, says both P2MR leaf versions are BIP 342 tapscript with the same opcodes and rules, and lines 138-140 permit 6000-byte stack elements in leaf version 0xc2. The interpreter moves the top item between the main stack and the alternate stack unchanged (src/script/interpreter.cpp, lines 791-808), and limits the combined count of both stacks to 1000 items (lines 1335-1337).

## The issue

This concerns the node's P2MR functional tests, not SHRINCS. The 40 leaves of the main tree in make_tree (test/functional/feature_p2mr.py, lines 223-264) and the depth-zero leaf at line 266 never use OP_TOALTSTACK or OP_FROMALTSTACK. The only size-limit cases, pqc_drop and pqc_push (lines 243-244), place one 6000-byte item on the main stack and drop it (lines 408-411); no leaf moves a 521-to-6000-byte item through the alternate stack or reaches the combined 1000-item limit.

## Does it matter

The alternate stack is never exercised in a P2MR leaf. An implementation that applied a 520-byte limit to the alternate stack, or counted the two stacks separately for the 1000-item limit, would pass every existing P2MR test while rejecting a valid leaf version 0xc2 spend that moves a 6000-byte item through the alternate stack or uses the joint capacity.

## What would fix it

Add a leaf version 0xc2 functional case and script vector that supplies a 521-to-6000-byte item, moves it with OP_TOALTSTACK and OP_FROMALTSTACK, and expects success; add cases that keep 1000 items across both stacks and expect success and 1001 expecting the stack-size error.

## Words I introduce

None.

# LSE-380091 — Working notes

Target: COD-net-node-p2mr-func-setup. Baseline R4.
Pin: PIN-R4-net-node = shrincsnet/bitcoin-dev at
`d8b78453361927175ce9c3c4465bd9294659f26a`.

## Answer

Yes, `make_tree` omits a `0xc2` leaf that moves a 521-to-6000-byte element
through `OP_TOALTSTACK` and `OP_FROMALTSTACK`. More generally, no P2MR
functional leaf, unit-test leaf or vector in the pinned tree uses either
altstack opcode, so neither the 6000-byte allowance across an altstack move nor
the combined 1000-item stack-plus-altstack cap is exercised.

Outcome filed: `finding`, type `vector-gap`, severity `informational`.
Reason: (1) `doc/p2mr-pqc.md` L71-75 requires both P2MR leaf versions to follow
BIP 342 tapscript with the same opcodes and rules, and L138-140 permits
6000-byte stack elements in `0xc2`; (2) a plausible wrong implementation with a
520-byte cap on the altstack or with the two stacks counted separately passes
every existing P2MR test, because no P2MR test invokes either altstack opcode.

## Pinned files read

All under PIN-R4-net-node:

- `test/functional/feature_p2mr.py`: L201-266 (`make_keys`, `make_tree`),
  L268-482 (`make_cases`), L407-411 (single 6000/6001-byte size cases),
  L484-680 (remaining tests).
- `doc/p2mr-pqc.md`: L60-150.
- `src/script/interpreter.cpp`: L360-390 (`IsTapscriptLike`,
  `MaxScriptElementSize`), L520-620 (push and size checks), L760-820
  (`OP_TOALTSTACK`, `OP_FROMALTSTACK`), L1310-1360 (combined stack check),
  L2060-2115 (`ExecuteWitnessScript`).
- `src/test/data/p2mr_script_vectors.json`: all 152 rows decoded.
- `src/test/data/p2mr_hybrid_secp256k1_vectors.json`: all 8 rows.
- `src/test/p2mr_tests.cpp`: grepped for ALTSTACK/TOALTSTACK, inspected
  vector replay and leaf construction around L53-104, L161, L268-278.

## Own script

`scan_altstack.py` (kept in the work folder) AST-parses `make_tree` to count
leaves and looks for altstack references, then imports the pinned
`test_framework.messages.CTransaction` and `test_framework.script.CScript` to
decode witnesses and leaf opcodes. It reads only pinned source as data; no node
was built or run.

Output:

```
p2mr_construct at AST line 223: 40 leaves
  leaves referencing altstack: []
  leaf "pqc_drop" version pqc script CScript([OP_DROP, OP_TRUE])
  leaf "pqc_push" version pqc script CScript([bytes(MAX_PQC_SCRIPT_ELEMENT_SIZE), OP_DROP, OP_TRUE])
  leaf "pqc_long_push" version pqc script CScript([bytes(MAX_PQC_SCRIPT_ELEMENT_SIZE + 1), OP_DROP, OP_TRUE])
  leaf "ecc_drop" version ecc script CScript([OP_DROP, OP_TRUE])
p2mr_construct at AST line 266: 1 leaves
  leaves referencing altstack: []
OP_TOALTSTACK/OP_FROMALTSTACK anywhere in feature_p2mr.py: 0 0
OP_6b/OP_6c byte-literal mentions in feature_p2mr.py: 0 0
p2mr_script_vectors: {'rows': 152, 'altstack_rows': [], 'max_item': 6006,
  'max_witness_items': 5,
  'versions': {'194': 99, '196': 50, '192': 1, '198': 1, 'None': 1},
  'rows_with_521_to_6000_byte_witness_items': 80,
  'big_examples': [(0, 'SHRINCS, stateful', [549, 51, 161]), ...]}
p2mr_hybrid_secp256k1_vectors: rows= 8 altstack_rows= [] versions= {'194', '196'}
p2mr_tests.cpp ALTSTACK mentions: 0 OP_TOALTSTACK mentions: 0
```

## Relevant code and specification behaviour

- `doc/p2mr-pqc.md` L71-75: both leaf versions are BIP 342 tapscript with the
  same opcodes and rules.
- `doc/p2mr-pqc.md` L138-140: stack elements and pushes can be 6000 bytes in
  leaf version `0xc2` (520 in tapscript).
- `src/script/interpreter.cpp` L791-808: `OP_TOALTSTACK` pushes a copy of
  `stacktop(-1)` to `altstack` and pops the main stack; `OP_FROMALTSTACK`
  pushes a copy back and pops the altstack. Neither changes the item or checks
  a size.
- `src/script/interpreter.cpp` L1335-1337: after every opcode,
  `stack.size() + altstack.size() > MAX_STACK_SIZE` fails with
  `SCRIPT_ERR_STACK_SIZE`.
- `src/script/interpreter.cpp` L382-386: `MaxScriptElementSize` returns 6000 for
  `P2MR_PQC`; L547/L561-562 and L2093-2097 apply it to pushes and witness
  elements. No separate altstack cap exists.
- `feature_p2mr.py` L243-245 builds `pqc_drop`, `pqc_push` (6000 bytes) and
  `pqc_long_push` (6001 bytes); L408-411 spends them with one initial element
  or inline push and expects success / `ERR_PUSH_SIZE`. They drop immediately
  and never touch the altstack.

## Prior-record assessment

- `GRV-179659` (ASK-024914): already surveyed the same leaves and vectors for
  `OP_TOALTSTACK`/`OP_FROMALTSTACK`, finding none, but its question was moving a
  CHECKSIG result through the altstack and whether cleanstack inspects the
  altstack. It did not address 521-6000-byte items or the combined 1000-item
  cap. Prior art, not a complete duplicate.
- `GRV-185552` (ASK-025393): reports that `make_tree` has no combined `0xc2`
  test of 1000 elements of 6000 bytes and runs an ad hoc compiled harness
  including alternate-stack splits. It did not add or identify a checked-in
  altstack leaf, and treated the gap as already recorded in `FND-005967` and
  `GRV-023327`. Those records cover initial main-stack count only (999/1001
  initial elements / 0 of 152 vectors), not altstack moves.
- `FND-005967`: files the missing initial 1000/1001-element P2MR stack test
  among six untested rules; its proposed cases use OP_2DROP on the main stack and
  no altstack.
- `GRV-023327`: counts initial witness items in the 152 vectors (max 5) and
  points to FND-005967; no altstack.
- `FND-190003`: same class of stack-plus-altstack coverage gap for the separate
  hashstone implementation, not this node.
- Required prior records on this target (FND-274659, FND-275109, FND-275541,
  FND-288057, FND-292767, FND-294302, GRV-186792, GRV-186830, GRV-187134,
  GRV-187592, GRV-187612) concern other feature_p2mr.py areas and do not cover
  altstack opcodes; they are cited in prior and distinguished in prior_art.

## Limits

Static reading and a read-only Python census only. No node binary was built or
run. The claim is limited to the pinned test/vector surface named in
assumptions; it does not assert that no other implementation or ad hoc run ever
moved a large item through an altstack.


## Script scan_altstack.py

```python
#!/usr/bin/env python3
"""Static census of P2MR test leaves/vectors for altstack opcodes and large items."""
import ast, io, json, sys

PIN = 'pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a'
sys.path.insert(0, PIN + '/test/functional')
from test_framework.messages import CTransaction
from test_framework.script import CScript, OP_TOALTSTACK, OP_FROMALTSTACK

SRC = PIN + '/test/functional/feature_p2mr.py'
text = open(SRC).read()
tree = ast.parse(text)

constructs = []
for node in ast.walk(tree):
    if isinstance(node, ast.FunctionDef) and node.name == 'make_tree':
        for n in ast.walk(node):
            if isinstance(n, ast.Call) and isinstance(n.func, ast.Name) and n.func.id == 'p2mr_construct':
                arg = n.args[0]
                if isinstance(arg, ast.List):
                    leaves = []
                    for elt in arg.elts:
                        if isinstance(elt, ast.Tuple) and len(elt.elts) >= 3:
                            leaves.append((
                                ast.get_source_segment(text, elt.elts[0]),
                                ast.get_source_segment(text, elt.elts[1]),
                                ast.get_source_segment(text, elt.elts[2])))
                    constructs.append((getattr(n.args[0], 'lineno', None), leaves))
for lineno, leaves in constructs:
    print(f'p2mr_construct at AST line {lineno}: {len(leaves)} leaves')
    alt = [x[0] for x in leaves if x[1] and ('ALTSTACK' in x[1] or '\\x6b' in x[1] or '\\x6c' in x[1])]
    print('  leaves referencing altstack:', alt)
    for name, script_s, ver_s in leaves:
        if name and ('drop' in name or 'push' in name):
            print('  leaf', name, 'version', ver_s, 'script', script_s)
print('OP_TOALTSTACK/OP_FROMALTSTACK anywhere in feature_p2mr.py:',
      text.count('OP_TOALTSTACK'), text.count('OP_FROMALTSTACK'))
print('OP_6b/OP_6c byte-literal mentions in feature_p2mr.py:',
      text.count('\\x6b'), text.count('\\x6c'))

def stack_of_tx(hexstr):
    tx = CTransaction()
    tx.deserialize(io.BytesIO(bytes.fromhex(hexstr)))
    return tx.wit.vtxinwit[0].scriptWitness.stack

def analyse_tx_vectors(path):
    rows = json.load(open(path))
    alt_rows = []
    big_rows = []
    max_item = 0
    max_items = 0
    versions = {}
    for i, row in enumerate(rows):
        stack = stack_of_tx(row['tx'])
        max_items = max(max_items, len(stack))
        for item in stack:
            max_item = max(max_item, len(item))
        if any(521 <= len(x) <= 6000 for x in stack):
            big_rows.append((i, row.get('comment'), [len(x) for x in stack]))
        s = list(stack)
        if s and s[-1] and s[-1][0] == 0x50 and len(s) >= 3:
            s = s[:-1]
        script = s[-2] if len(s) >= 2 else b''
        control = s[-1] if s else b''
        ver = (control[0] & 0xfe) if control else None
        versions[ver] = versions.get(ver, 0) + 1
        ops = []
        try:
            ops = [op for op, data, idx in CScript(script).raw_iter()]
        except Exception:
            pass
        if OP_TOALTSTACK in ops or OP_FROMALTSTACK in ops:
            alt_rows.append((i, row.get('comment')))
    return dict(rows=len(rows), altstack_rows=alt_rows, max_item=max_item,
                max_witness_items=max_items, versions={str(k): v for k, v in versions.items()},
                rows_with_521_to_6000_byte_witness_items=len(big_rows), big_examples=big_rows[:3])

print('p2mr_script_vectors:', analyse_tx_vectors(PIN + '/src/test/data/p2mr_script_vectors.json'))

# hybrid vectors: leaf_script hex directly
hv = json.load(open(PIN + '/src/test/data/p2mr_hybrid_secp256k1_vectors.json'))
hyb_alt = []
for i, row in enumerate(hv['vectors']):
    ops = [op for op, data, idx in CScript(bytes.fromhex(row['leaf_script'])).raw_iter()]
    if OP_TOALTSTACK in ops or OP_FROMALTSTACK in ops:
        hyb_alt.append(i)
print('p2mr_hybrid_secp256k1_vectors: rows=', len(hv['vectors']),
      'altstack_rows=', hyb_alt,
      'versions=', {str(r.get('leaf_version')) for r in hv['vectors']})
cpp = open(PIN + '/src/test/p2mr_tests.cpp').read()
print('p2mr_tests.cpp ALTSTACK mentions:', cpp.count('ALTSTACK'),
      'OP_TOALTSTACK mentions:', cpp.count('TOALTSTACK'))
```
