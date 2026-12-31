---
id: FND-331574
type: finding
title: ECC tests stop at depth 6 and leave the 520-byte control-block exemption untested
summary: At feature_p2mr.py lines 223-264 all 14 ECC leaves sit at depths 5-6 (161/193-byte control blocks), and all 152 script vectors and 8 hybrid vectors have no deeper 0xc4 leaf. No test reaches depth 17-128 (545-4097-byte control blocks), where the control block is exempt from that 520-byte ECC limit.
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
task: TASK-996494
lease: LSE-380595
finding_type: vector-gap
claim: At PIN-R4-net-node commit d8b78453361927175ce9c3c4465bd9294659f26a, test/functional/feature_p2mr.py make_tree (L223-264) places all 14 0xc4 leaves at depths 5 and 6 (161- and 193-byte control blocks), and the remaining functional cases, the 152 p2mr_script_vectors.json rows, the 8 hybrid vectors and p2mr_tests.cpp also contain no 0xc4 spend with a control block larger than 193 bytes. Consequently no test exercises a valid 0xc4 control block of 545 to 4097 bytes (depth 17 to 128), which VerifyWitnessProgram validates at interpreter.cpp L2260-2262 before the 520-byte ECC stack-element check at L2093-2097; a version that capped 0xc4 control blocks at 520 bytes would pass every existing test while rejecting valid spends.
targets:
- COD-net-node-p2mr-func-setup
claimed_severity: informational
assumptions:
- PIN-R4-net-node is shrincsnet/bitcoin-dev at commit d8b78453361927175ce9c3c4465bd9294659f26a; the cited blobs recomputed with git hash-object match the pinned files.
- Depth m is the number of 32-byte nodes in the control block, so control size is 1 + 32m; 520 bytes is first exceeded at m=17 (545 bytes), while m=16 is 513 bytes.
- Static reading plus local Python parsers; no node or unit test was compiled or run under this lease.
- Every existing test means the pinned functional and unit test sources and vector fixtures read or searched here; the functional make_cases matrix is the source of the 152 script vectors.
evidence: 'Blobs recomputed with git hash-object at pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a: test/functional/feature_p2mr.py 3e9387acd9aec9119c7053ecd25b466d0b985882; test/functional/test_framework/script.py 4db7bd882bbd698b400f2241ea2a0bcd2a36f683; src/script/interpreter.cpp 2f3989308d270872db9e1c869b9084d232eb8925; src/script/interpreter.h edd2912195585fd0d795dcefb7c6104d75c8eff9; src/test/data/p2mr_script_vectors.json 4e357b50574dc2e5c053ace195c1c0aa7d616b5c; src/test/data/p2mr_hybrid_secp256k1_vectors.json 8edc966210718e40727c6b632dbd650adea97970; src/test/p2mr_tests.cpp ca0e2ed550a0428f227bc8214aacd1a8085b41d5; doc/p2mr-pqc.md 3b020bd70810c933a4b8315e2915e1bd0ffa10ea. (1) feature_p2mr.py L211-266 make_tree builds one 40-leaf tree; taproot_tree_helper (script.py L890-900) splits the list in half recursively. check_depth.py parsed the 40 leaf tuples at L223-264: depths {5:24, 6:16}; the 14 0xc4 leaves at depths {5:9, 6:5}; control sizes {161, 193}; max non-ECC
  depth 6. (2) feature_p2mr.py L464-465 tests 521-byte stack elements with the ecc_drop leaf (0xc4, depth 6, 193-byte control block); L470-479''s control-block mutations all use the pqc_shrincs leaf (0xc2, shallow branch), and L476''s 129-hash branch expects ERR_CONTROL_SIZE. grep finds no 128 or 4097 in feature_p2mr.py. (3) check_vectors.py decoded all 152 rows of p2mr_script_vectors.json: 0xc4 rows only depths 5 (31) and 6 (19), max control block 193 bytes; 0xc2 rows depths 4 (1), 5 (77), 6 (19), one malformed 162-byte control and one rejected depth-129 control; plus one 0xc0 and one 0xc6 row at depth 6 and one empty control. (4) p2mr_hybrid_secp256k1_vectors.json has 8 rows, all with 33-byte control blocks (depth 1). (5) p2mr_tests.cpp L59-105 replays the 152 script vectors; L277-282 builds an ECC control block of 33 bytes (depth 1); grep over pinned test/functional and src/test finds no other P2MR control block deeper than 6. (6) doc/p2mr-pqc.md L52-54 allows 1 + 32m bytes for 0 <= m
  <= 128 with no leaf-version exception; L142-160 sets the ECC leaf stack-element limit to 520 bytes. (7) interpreter.cpp L2258-2259 pops the control block and script; L2260-2262 checks control size 1..4097 and 1 + 32n; L2273-2291 dispatches to ExecuteWitnessScript, whose loop at L2093-2097 checks only the remaining stack elements against MaxScriptElementSize, which L382-386 defines as 520 for P2MR_ECC and 6000 for P2MR_PQC (and MAX_SCRIPT_ELEMENT_SIZE is 520). (8) A plausible wrong version that replaces the P2MR control-size upper bound for leaf version 0xc4 with 520 bytes, or checks MaxScriptElementSize before removing the control block, passes all 152 functional cases: every 0xc4 control block tested is 33 to 193 bytes; the existing 521-byte test still fails on its 521-byte script stack element; and the 129-hash rejection uses a 0xc2 leaf. It would reject the valid depth-17 (545-byte) through depth-128 (4097-byte) ECC spends that the pinned interpreter accepts.'
finder_confidence: 0.96
prior_art: 'GRV-000603 (R1, same commit d8b78453) is the relevant earlier null result: it computed make_tree''s 40 leaves at depths 5-6 with 161/193-byte control blocks, stated that no pinned test or vector accepts more than 6 hashes, and explained that the control block is popped before any element-size limit, but it declined to file the gap and did not decode the vector depths. My check differs by treating the missing depth-17+ ECC case as a reportable test-coverage defect under the two-question test, and by measuring all 152 script rows (0xc4 only depths 5 and 6) and all 8 hybrid rows. GRV-092817 (R4) and GRV-204343 (R4) trace the same pop order in VerifyWitnessProgram and IsWitnessStandard and show the 520-byte ECC limit never sees a 33- to 4097-byte control block. FND-173711 decoded the 152 rows but reported the separate absent depths 0, 1 and 32 for both leaf versions, not the 520-byte exemption threshold or the functional tree. FND-275228 reports no passing 128-hash control block
  in make_cases for the 4097-byte maximum boundary (an off-by-one lowering the maximum); this record is about a different rule and place, the ECC leaf''s 520-byte stack-element limit not applying to a control block at depth 17-128, which a depth-128 0xc2 case would not catch. FND-275541, on the same make_tree target, reports a different gap (no unexecuted OP_CHECKMULTISIG branch); this check differs by measuring control-block depths and leaf versions across make_tree and the vectors. FND-274659 and FND-275109 concern other gaps on the same target (missing P-521 length precondition; repeated public keys under OP_CHECKSIGADD) and do not address control-block depth.'
pins:
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 211-266
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L211-L266
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 460-480
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L460-L480
- pin: PIN-R4-net-node
  path: test/functional/test_framework/script.py
  blob: 4db7bd882bbd698b400f2241ea2a0bcd2a36f683
  lines: 890-900
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/test_framework/script.py#L890-L900
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 374-386
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L374-L386
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 2088-2100
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L2088-L2100
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 2256-2291
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L2256-L2291
- pin: PIN-R4-net-node
  path: src/script/interpreter.h
  blob: edd2912195585fd0d795dcefb7c6104d75c8eff9
  lines: 257-262
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.h#L257-L262
- pin: PIN-R4-net-node
  path: doc/p2mr-pqc.md
  blob: 3b020bd70810c933a4b8315e2915e1bd0ffa10ea
  lines: 44-60
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L44-L60
- pin: PIN-R4-net-node
  path: doc/p2mr-pqc.md
  blob: 3b020bd70810c933a4b8315e2915e1bd0ffa10ea
  lines: 142-160
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L142-L160
- pin: PIN-R4-net-node
  path: src/test/data/p2mr_script_vectors.json
  blob: 4e357b50574dc2e5c053ace195c1c0aa7d616b5c
  lines: 1-1218
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_script_vectors.json#L1-L1218
- pin: PIN-R4-net-node
  path: src/test/data/p2mr_hybrid_secp256k1_vectors.json
  blob: 8edc966210718e40727c6b632dbd650adea97970
  lines: 1-269
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_hybrid_secp256k1_vectors.json#L1-L269
- pin: PIN-R4-net-node
  path: src/test/p2mr_tests.cpp
  blob: ca0e2ed550a0428f227bc8214aacd1a8085b41d5
  lines: 59-105
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L59-L105
- pin: PIN-R4-net-node
  path: src/test/p2mr_tests.cpp
  blob: ca0e2ed550a0428f227bc8214aacd1a8085b41d5
  lines: 277-282
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L277-L282
links:
- type: about
  target: COD-net-node-p2mr-func-setup
- type: cites
  target: GRV-000603
- type: cites
  target: GRV-092817
- type: cites
  target: GRV-204343
- type: cites
  target: FND-173711
- type: cites
  target: FND-275228
- type: cites
  target: FND-275541
- type: cites
  target: FND-274659
- type: cites
  target: FND-275109
---

# ECC tests stop at depth 6 and leave the 520-byte control-block exemption untested

## What the text says

The P2MR spending rules set the control block at 1 + 32m bytes for 0 <= m <= 128, whatever the leaf version (doc/p2mr-pqc.md, lines 52-54), and cap ECC leaf stack elements at 520 bytes (doc/p2mr-pqc.md, line 160). Validation removes the control block and script before that limit is checked (src/script/interpreter.cpp, lines 2258-2262, 2093-2097).

## The issue

This is a gap in the node's tests, not in the spending rules. test/functional/feature_p2mr.py, lines 223-264 builds 40 leaves in one tree; its 14 ECC leaves are all at depth 5 or 6, with 161- and 193-byte control blocks. No other test or vector has a deeper ECC leaf, leaving depth 17 to 128 (545- to 4097-byte control blocks) unspent and untested.

## Does it matter

An implementation that applied the ECC leaf's 520-byte limit to the control block, or capped ECC control blocks at 520 bytes, would pass every existing ECC test but reject valid deeper ECC spends. The 521-byte case at test/functional/feature_p2mr.py, lines 464-465 puts 521 bytes on the script stack of a depth-6 ECC leaf; the control-size cases at lines 470-479 mutate a shallow 0xc2 leaf.

## What would fix it

Add a passing spend of an ECC leaf at depth 17 or greater, ideally depth 128, to the P2MR functional test or its exported vectors. Assert that validation accepts it and does not refuse it as non-standard; depth 17 has a 545-byte control block.

## Words I introduce

Depth: the number m of 32-byte nodes in the Merkle branch, so the control block is 1 + 32m bytes.

# LSE-380595 / TASK-996494 — working notes (baseline R4)

## Lead

Does `make_tree` in `test/functional/feature_p2mr.py` (L223-264) omit a depth-17 or
deeper ECC (0xc4) leaf whose control block exceeds the 520-byte script-element limit,
leaving untested whether consensus exempts such a control block from that limit?

## Pinned files checked (PIN-R4-net-node = shrincsnet/bitcoin-dev d8b78453)

Blobs recomputed with `git -C pins/shrincsnet--bitcoin-dev-d8b78453... hash-object`:

- test/functional/feature_p2mr.py — 3e9387acd9aec9119c7053ecd25b466d0b985882
- test/functional/test_framework/script.py — 4db7bd882bbd698b400f2241ea2a0bcd2a36f683
- src/script/interpreter.cpp — 2f3989308d270872db9e1c869b9084d232eb8925
- src/script/interpreter.h — edd2912195585fd0d795dcefb7c6104d75c8eff9
- src/test/p2mr_tests.cpp — ca0e2ed550a0428f227bc8214aacd1a8085b41d5
- src/test/data/p2mr_script_vectors.json — 4e357b50574dc2e5c053ace195c1c0aa7d616b5c
- src/test/data/p2mr_hybrid_secp256k1_vectors.json — 8edc966210718e40727c6b632dbd650adea97970
- doc/p2mr-pqc.md — 3b020bd70810c933a4b8315e2915e1bd0ffa10ea

The PIN-R4-net-node and PIN-R1-net-node directories are the same commit
d8b78453361927175ce9c3c4465bd9294659f26a, so GRV-000603 (R1) applies to the same blobs.

## What I verified

1. `feature_p2mr.py` L223-264 constructs 40 leaves. `taproot_tree_helper` splits a list
   in half at each level (`test_framework/script.py` L890-900), giving depths
   {5: 24, 6: 16}. The 14 0xc4 leaves are at depths {5: 9, 6: 5}; their control blocks
   are 1+32*5 = 161 or 1+32*6 = 193 bytes. None reaches depth 17 (control block 545 B)
   or the 128-node / 4097-byte maximum.
2. The control-block cases in `make_cases` (L470-479) only mutate that short branch;
   L476 builds a 129-hash (4129-byte) branch and expects ERR_CONTROL_SIZE. No case has
   a passing control block above 193 bytes.
3. `VerifyWitnessProgram` (interpreter.cpp L2258-2259) pops the control block and the
   leaf script before the control-size check (L2260-2262, max P2MR_CONTROL_MAX_SIZE =
   1+32*128 = 4097 from interpreter.h L261-262) and before dispatching the remaining
   stack to ExecuteWitnessScript (L2278-2291). ExecuteWitnessScript applies
   MaxScriptElementSize to the remaining stack only (L2093-2097); for P2MR_ECC that
   is MAX_SCRIPT_ELEMENT_SIZE = 520 (L382-386). Policy similarly pops both
   (policy.cpp L331-339). So the control block is exempt in the code as written.
4. `src/test/data/p2mr_script_vectors.json`: my independent transaction/witness decoder
   `check_vectors.py` parsed all 152 rows. Results: 0xc2 depths 4 (1), 5 (77), 6 (19),
   malformed 162 (1), rejected depth 129 (1); 0xc4 depths 5 (31), 6 (19); one 0xc0
   depth 6; one 0xc6 depth 6; one empty control. Thus no vector exercises a 0xc4 control
   block > 193 bytes or anywhere near the 520-byte threshold.
5. `src/test/data/p2mr_hybrid_secp256k1_vectors.json`: all 8 rows have 33-byte control
   blocks (depth 1), two 0xc4 and six 0xc2.
6. `src/test/p2mr_tests.cpp` L59-105 replays the 152 script vectors; L277-282 builds a
   33-byte ECC tripwire control block. No other pinned test or vector has a deeper
   P2MR control block.
7. Scripts kept: `check_depth.py` (make_tree leaf/depth parse) and `check_vectors.py`
   (witness/control depth census). Both were run with python3 in the work folder.

## Prior records and outcome

- **GRV-000603** (accepted, R1) already computes the make_tree 40-leaf depths 5/6,
  states control blocks are 161/193 bytes, says "So no test or vector at the pin accepts
  a spend with more than 6 hashes, and none accepts one at 128", and says "The control
  block is taken off the stack before any element size limit, so 4097 bytes is usable in
  both leaf versions." It left the vector file unmeasured.
- **GRV-092817** (accepted, R4) answers the companion question "Does the P2MR ECC leaf's
  520-byte consensus stack-element limit ... reject a control block for a tree of depth
  128?" with no, tracing the same pop order and the 197-byte policy rule.
- **GRV-204343** (accepted, R4) gives the same result on the hashstone baseline.
- **FND-173711** (valid, R4) independently decoded all 152 vectors and recorded 0xc4
  depths only 5 and 6, matching my decoder.
- **FND-275228** (R4) reports the separate missing passing case at the 128-hash/4097-byte
  maximum. That is the deeper boundary; the lead's 520-byte threshold is already crossed
  at depth 17 and its exemption is what GRV-092817/GRV-204343 establish.

## Outcome decision

`make_tree` does omit any depth >= 17 ECC leaf: all 14 ECC leaves are depths 5-6
(control blocks 161 and 193 bytes), and all pinned tests and vectors together have no
0xc4 spend deeper than 6 (largest 0xc4 control block 193 bytes). The code at the pin
does exempt the control block from the 520-byte ECC stack-element limit, because the
control block and script are popped at interpreter.cpp L2258-2259 before the element
loop at L2093-2097, and the control block is separately bounded at 4097 bytes at
L2260-2262.

Early notes and my first draft said `already-reported` because GRV-000603 states the
missing test. That was wrong under the prompt's rule for a null result that concedes
the behaviour and calls it harmless: GRV-000603 explicitly declines to file the gap
("I do not file this as a finding") and does not decode the vector depths. Under the
two questions for a missing test, both hold:

- The requirement is written: doc/p2mr-pqc.md L52-54 allows a control block of
  1+32m bytes for 0 <= m <= 128 for every leaf version, while L160 caps ECC stack
  elements at 520 bytes; interpreter.cpp L2258-2262 and L2093-2097 remove the control
  block before applying the 520-byte limit.
- A plausible wrong version (cap 0xc4 control blocks at 520 bytes, or apply the ECC
  element limit to the whole witness before popping the control block) passes every
  existing test: the only 521-byte test is a script stack item on a depth-6 ECC leaf
  (feature_p2mr.py L464-465), and the 129-hash rejection is on a 0xc2 leaf (L476). It
  rejects valid depth-17 (545-byte) through depth-128 (4097-byte) ECC spends.

So the outcome is `finding` (vector-gap, informational), with GRV-000603 named in
`prior` and the differences stated in `prior_art`; the other target records
(FND-275541 on an unexecuted OP_CHECKMULTISIG branch, FND-274659 on a key-length
precondition, FND-275109 on repeated public keys) concern different gaps, and
FND-275228 covers the 4097-byte maximum boundary rather than the ECC 520-byte
exemption.

## Notes on other records (not part of the finding)

- GRV-000603 says FND-000148 "already collects the gaps in the node's vector files",
  but FND-000148 does not mention the missing deep control-block spend in
  p2mr_script_vectors.json (it lists single-leaf, Tripwire, policy results and
  validation weight). Not treated as a finding on this lead.
- FND-196330 (in findings) claims a passing 128-hash / 4097-byte spend at
  feature_p2mr.py L240 and 129-hash rejection at L241-242. The pinned file contains
  no 128 or 4097 at all; the 129-hash rejection is L476 on a 0xc2 leaf, and L240-242
  are pqc_short_shrincs_key / pqc_long_hybrid_key / pqc_empty_key leaves. Disregarded as inaccurate.


## Script check_depth.py

```python
import re, json, hashlib, sys
P='pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a'
# --- feature_p2mr.py make_tree leaves ---
src=open(P+'/test/functional/feature_p2mr.py').read().splitlines()
# lines 223..264 (1-based)
block=src[222:264]
leaves=[]
for ln,line in enumerate(block,start=223):
    m=re.match(r'\s*\("([^"]+)",\s*CScript\((.*)\),\s*(pqc|ecc|0xc0|0xc6)\),?',line)
    if m:
        name,expr,ver=m.groups()
        v={'pqc':'0xc2','ecc':'0xc4'}.get(ver,ver)
        leaves.append((name,v,ln))
print("parsed leaves:",len(leaves))
# reimplement taproot_tree_helper depths for list of n leaves (balanced split len//2)
def depths(n):
    if n==1: return [0]
    if n==2: return [1,1]
    k=n//2
    return [d+1 for d in depths(k)] + [d+1 for d in depths(n-k)]
# NOTE taproot_tree_helper special-cases len==2 with callable; for plain list, len==2 falls to else? Let's inspect: script.py 884 handles len==2 and callable(scripts[1]). If not callable, goes to else at 890, split_pos=1 -> two 1-leaf -> depth1. So same.
ds=depths(len(leaves))
assert len(ds)==len(leaves)
from collections import Counter
print("depth counts:",dict(sorted(Counter(ds).items())))
ecc=[(name,v,ln,d,1+32*d) for (name,v,ln),d in zip(leaves,ds) if v=='0xc4']
print("ecc leaves:",len(ecc))
print("ecc depth counts:",dict(sorted(Counter(d for *_,d,_ in ecc).items())))
print("ecc control sizes:",sorted(set(c for *_,c in ecc)))
print("max non-ecc depth:",max(d for (name,v,ln),d in zip(leaves,ds) if v!='0xc4'))
# print ecc names/depth
for row in ecc: print(row)
# --- p2mr_script_vectors.json ---
j=json.load(open(P+'/src/test/data/p2mr_script_vectors.json'))
# find list of vectors
rows = j if isinstance(j,list) else (j.get('vectors') or j.get('script_vectors') or next(v for v in j.values() if isinstance(v,list)))
print("json top type:",type(j).__name__,"rows:",len(rows))
def parse_witness(txhex):
    b=bytes.fromhex(txhex)
    # minimal parser: skip version(4), marker/flag, inputs, outputs, witness
    pos=4
    assert b[pos]==0 and b[pos+1]==1, (pos,b[pos:pos+4].hex())
    pos+=2
    nin=b[pos]; pos+=1
    for _ in range(nin):
        pos+=32 # prevout hash
        pos+=4 # vout
        l=b[pos]; pos+=1; pos+=l
        pos+=4 # sequence
    nout=b[pos]; pos+=1
    for _ in range(nout):
        pos+=8
        l=b[pos]; pos+=1; pos+=l
    for _ in range(nin):
        nitems=b[pos]; pos+=1
        for _ in range(nitems):
            l=b[pos]; pos+=1
            if l==0xfd: l=int.from_bytes(b[pos:pos+2],'little'); pos+=2
            elif l==0xfe: l=int.from_bytes(b[pos:pos+4],'little'); pos+=4
            elif l==0xff: l=int.from_bytes(b[pos:pos+8],'little'); pos+=8
            pos+=l
    return b[pos:]
# inspect row keys
print("row keys sample:",list(rows[0].keys()))
# find field containing raw tx
def get_tx(r):
    for k in ('tx','raw_tx','tx_hex','hex','transaction'):
        if k in r: return r[k]
    # nested?
    return None
txcount=0
mat={}
for r in rows:
    # recursively find hex string of length > 40
    tx=None
    for k,v in r.items():
        if isinstance(v,str) and len(v)>60 and all(c in '0123456789abcdefABCDEF' for c in v):
            tx=v; break
    if tx is None:
        continue
    w=parse_witness(tx)
    # parse witness items
    pos=0; items=[]
    nitems=w[0]; pos=1
    for _ in range(nitems):
        l=w[pos]; pos+=1
        if l==0xfd: l=int.from_bytes(w[pos:pos+2],'little'); pos+=2
        elif l==0xfe: l=int.from_bytes(w[pos:pos+4],'little'); pos+=4
        elif l==0xff: l=int.from_bytes(w[pos:pos+8],'little'); pos+=8
        items.append(w[pos:pos+l]); pos+=l
    if not items: 
        mat.setdefault(('none',None),0); mat[('none',None)]+=1; continue
    # remove annex if last item starts 0x50 and len>=2 and nitems>=3
    # actually annex rule: last elem >=2 and first byte 0x50? Bitcoin ANNEX_TAG=0x50, and if stack.size()>=2
    if len(items)>=2 and len(items[-1])>0 and items[-1][0]==0x50:
        items=items[:-1]
    if len(items)>=2:
        ctrl=items[-1]
    else:
        ctrl=b''
    ver = (ctrl[0] & 0xfe) if ctrl else None
    if not ctrl:
        key=('empty',None)
    elif (len(ctrl)-1)%32==0:
        key=(hex(ver), (len(ctrl)-1)//32)
    else:
        key=(hex(ver), 'malformed%d'%len(ctrl))
    mat[key]=mat.get(key,0)+1
    txcount+=1
print("parsed tx rows:",txcount)
for k in sorted(mat, key=lambda x:(str(x[0]),str(x[1]))):
    print(k,mat[k])
```


## Script check_vectors.py

```python
import json
P='pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a'
rows=json.load(open(P+'/src/test/data/p2mr_script_vectors.json'))
def cs(b,pos):
    l=b[pos]; pos+=1
    if l==0xfd: l=int.from_bytes(b[pos:pos+2],'little'); pos+=2
    elif l==0xfe: l=int.from_bytes(b[pos:pos+4],'little'); pos+=4
    elif l==0xff: l=int.from_bytes(b[pos:pos+8],'little'); pos+=8
    return l,pos
def witness_items(txhex):
    b=bytes.fromhex(txhex); pos=4
    assert b[pos]==0 and b[pos+1]==1
    pos+=2
    nin=b[pos]; pos+=1
    for _ in range(nin):
        pos+=36
        l,pos=cs(b,pos); pos+=l+4
    nout=b[pos]; pos+=1
    for _ in range(nout):
        pos+=8
        l,pos=cs(b,pos); pos+=l
    items=[]
    for _ in range(nin):
        nitems,pos=cs(b,pos)
        its=[]
        for _ in range(nitems):
            l,pos=cs(b,pos); its.append(b[pos:pos+l]); pos+=l
        items.append(its)
    assert pos+4==len(b),(pos,len(b))
    return items[0]
from collections import Counter
mat=Counter(); versions=Counter()
for r in rows:
    its=witness_items(r['tx'])
    # annex: last item starts 0x50 and there are >=2 items (after script/control? rule: if len>=2 and last starts 0x50)
    if len(its)>=2 and len(its[-1])>0 and its[-1][0]==0x50:
        its=its[:-1]
    ctrl=its[-1] if len(its)>=2 else (its[0] if its else b'')
    if not ctrl:
        ver=None; depth='empty'
    else:
        ver=ctrl[0]&0xfe
        if (len(ctrl)-1)%32==0:
            depth=(len(ctrl)-1)//32
        else:
            depth='malformed%d'%len(ctrl)
    mat[(ver,depth)]+=1
print("rows",len(rows))
for k in sorted(mat,key=lambda x:(str(x[0]),str(x[1]))):
    print(k,mat[k])
ecc_depths=Counter(d for (v,d),n in mat.items() if v==0xc4 for _ in range(n))
print("0xc4 depths:",dict(ecc_depths))
```
