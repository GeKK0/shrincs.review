---
id: FND-325928
type: finding
title: Spec warning misstates SHRINCSnet leaf 0xc0 as an earlier SHRINCS draft
summary: bip-tapscript-c2.md L451-454 says SHRINCSnet follows an earlier SHRINCS draft in leaf 0xc0, but the pinned SHRINCSnet documentation and interpreter list 0xc0 among undefined versions and dispatch only 0xc2 and 0xc4; opcode 126 (OP_CAT) is OP_SUCCESSx in both 0xc2 paths.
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
task: TASK-156409
lease: LSE-374509
finding_type: discrepancy
claim: bip-tapscript-c2.md L451-454 states that SHRINCSnet follows an earlier draft of the proposal in leaf version 0xc0 with an earlier SHRINCS signature encoding, but the pinned SHRINCSnet documentation (PIN-R4-net-node doc/p2mr-pqc.md L62-69) lists 0xc0 among the undefined leaf versions valid without running the script, and its interpreter (src/script/interpreter.cpp L2278-2296) dispatches only 0xc2 (PQC) and 0xc4 (ECC), letting every other version succeed unexecuted.
targets:
- SPC-hashstone-tapscript-c2
- CON-bitcoin-hashstone
- SPC-net-node-p2mr-pqc-leaf
claimed_severity: informational
assumptions:
- The pinned SHRINCSnet tree PIN-R4-net-node at d8b78453361927175ce9c3c4465bd9294659f26a is the source for 'that network's current chain rules' named by bip-tapscript-c2.md L451-454; the live deployed signet was not consulted.
- Static reading only; no pinned node or test was compiled or run. check_pins.py verifies the cited blobs and lines.
evidence: 'Verified blobs with git hash-object --no-filters: bip-tapscript-c2.md (PIN-EXT-ext-hashstone-bips, 621d3bb8) = 5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59; doc/p2mr-pqc.md (PIN-R4-net-node, d8b78453) = 3b020bd70810c933a4b8315e2915e1bd0ffa10ea; src/script/interpreter.cpp = 2f3989308d270872db9e1c869b9084d232eb8925; src/script/interpreter.h = edd2912195585fd0d795dcefb7c6104d75c8eff9. bip-tapscript-c2.md L451-454 says SHRINCSnet follows an earlier draft in leaf 0xc0 with an earlier SHRINCS signature encoding. SHRINCSnet doc/p2mr-pqc.md L62-69 lists only 0xc2 (PQC) and 0xc4 (ECC); every other version including 0xc0 is ''valid without running the script; non-standard'', and L68-69 says leaf version 0xc0 is among the undefined ones. interpreter.cpp L2278-2296 dispatches only P2MR_LEAF_PQC (0xc2) and P2MR_LEAF_ECC (0xc4), then L2293-2296 discourages or returns success for any other version; interpreter.h L254, L288, L314 define 0xc0, 0xc2, 0xc4 respectively. For the OP_CAT part of the lead:
  bip-tapscript-c2.md L108-111 lists 126-129 among OP_SUCCESSx and returns success before the L114-115 stack/element checks; SHRINCSnet doc L71-75 says both leaf versions share BIP342 OP_SUCCESSx, and interpreter.cpp L2071-2096 scans for OP_SUCCESSx before element-size checks or execution. SHRINCSnet doc L138 gives the PQC 0xc2 leaf a 6000-byte stack/push limit and L71-74 a 50-unit-per-check validation weight budget. Ran check_pins.py: all hashes and line assertions matched.'
finder_confidence: 0.9
prior_art: GRV-196592 (TASK-156885) records that bip-tapscript-c2.md L451-454 disclaims SHRINCSnet's divergent 0xc2 rules, and its analysis itself lists SHRINCSnet 0xc0 as undefined while concluding no defect; our check reports that mismatch as a defect. GRV-196845 (TASK-157383) relies on L451-454 to analyze an earlier 0xc0 SHRINCS wallet on hashstone rules but did not read the earlier draft or SHRINCSnet. GRV-121233 compared leaf-version dispatch and limits and recorded that the test-network P2MR 0xc0 leaf is unexecuted, but took L451-454 at face value. GRV-196079 and GRV-199248 cover OP_CAT/opcode 126 on the hashstone tree (126 is OP_SUCCESSx in both 0xc0 and 0xc2; OP_CAT is not dispatched in the execution loop), not the pinned SHRINCSnet 0xc0 claim. No prior record reports the 0xc0 warning clause as a defect.
pins:
- pin: PIN-EXT-ext-hashstone-bips
  path: bip-tapscript-c2.md
  blob: 5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59
  lines: 451-454
  permalink: https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2.md#L451-L454
- pin: PIN-EXT-ext-hashstone-bips
  path: bip-tapscript-c2.md
  blob: 5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59
  lines: 107-115
  permalink: https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2.md#L107-L115
- pin: PIN-R4-net-node
  path: doc/p2mr-pqc.md
  blob: 3b020bd70810c933a4b8315e2915e1bd0ffa10ea
  lines: 62-75
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L62-L75
- pin: PIN-R4-net-node
  path: doc/p2mr-pqc.md
  blob: 3b020bd70810c933a4b8315e2915e1bd0ffa10ea
  lines: 138-140
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L138-L140
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 2071-2096
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L2071-L2096
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 2278-2296
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L2278-L2296
- pin: PIN-R4-net-node
  path: src/script/interpreter.h
  blob: edd2912195585fd0d795dcefb7c6104d75c8eff9
  lines: 253-254
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.h#L253-L254
- pin: PIN-R4-net-node
  path: src/script/interpreter.h
  blob: edd2912195585fd0d795dcefb7c6104d75c8eff9
  lines: 288-288
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.h#L288-L288
- pin: PIN-R4-net-node
  path: src/script/interpreter.h
  blob: edd2912195585fd0d795dcefb7c6104d75c8eff9
  lines: 314-314
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.h#L314-L314
links:
- type: about
  target: SPC-hashstone-tapscript-c2
- type: cites
  target: GRV-196592
- type: cites
  target: GRV-196845
- type: cites
  target: GRV-121233
- type: cites
  target: GRV-196079
- type: cites
  target: GRV-199248
---

# Spec warning misstates SHRINCSnet leaf 0xc0 as an earlier SHRINCS draft

## What the text says

The leaf-version-0xc2 document's backward-compatibility note states that SHRINCSnet, a test network, assigns leaf version 0xc2 of P2MR outputs to other rules and follows an earlier draft of the proposal in leaf version 0xc0, with an earlier SHRINCS signature encoding, and that implementations of the document do not follow that network's chain rules.

## The issue

The issue is in the specification's description of the test network, not in the leaf-0xc2 rules themselves. The pinned SHRINCSnet documentation lists leaf version 0xc0 among the undefined leaf versions, valid without running the script and non-standard, and its interpreter dispatches only 0xc2 to its PQC leaf rules and 0xc4 to its ECC leaf rules; every other version succeeds unexecuted unless policy discourages it. At that pin no earlier SHRINCS draft lives in 0xc0.

## Does it matter

A reader or test author preparing 0xc0 comparisons on SHRINCSnet from this note expects an earlier SHRINCS draft and its signature encoding, but instead gets an undefined version accepted without executing the script, or a policy refusal. Tests built on that expectation mischaracterize 0xc0 behavior. The 0xc2 part of the warning remains accurate.

## What would fix it

Replace the 0xc0 clause with the pinned network's actual dispatch, 0xc2 PQC leaf, 0xc4 ECC leaf, 0xc0 undefined, or name the earlier network state to which the 0xc0 clause applies.

## Words I introduce

None.

# LSE-374509 — SHRINCSnet leaf 0xc0/0xc2 warning and OP_CAT testing

Baseline R4. Read-only analysis of the pinned files in `sources.txt`; no pinned
code was built or run. Own check script: `check_pins.py` (verifies blobs and
prints the cited lines). It recomputes `git hash-object --no-filters` for:

- `PIN-EXT-ext-hashstone-bips` `bip-tapscript-c2.md` = `5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59`
- `PIN-R4-net-node` `doc/p2mr-pqc.md` = `3b020bd70810c933a4b8315e2915e1bd0ffa10ea`
- `PIN-R4-net-node` `src/script/interpreter.cpp` = `2f3989308d270872db9e1c869b9084d232eb8925`

## Answer to the lead's question

The lead asks whether OP_CAT compatibility testing against SHRINCSnet can
mischaracterize leaf-version 0xc2 behavior because bip-tapscript-c2 warns that
SHRINCSnet assigns 0xc2 to other rules and follows an earlier SHRINCS draft in
0xc0.

1. **Yes, results from SHRINCSnet's 0xc2 do not carry over to the pinned
   bip-tapscript-c2 0xc2 rules.** `bip-tapscript-c2.md` L451-454 says
   SHRINCSnet assigns P2MR leaf version 0xc2 to other rules and that
   implementations of the document do not follow that network's current chain
   rules. In the pinned SHRINCSnet tree, leaf 0xc2 is the PQC leaf version
   (`doc/p2mr-pqc.md` L62-65), which uses type-prefixed public keys, a mandatory
   hash-type byte and a flat 50-unit validation weight per non-empty signature
   check (L71-74, L77-138; `interpreter.cpp` L2278-2284, L420-440). It is not
   the length-dispatched 32/48/66-byte key scheme with 50/160/750/201 charges
   in `bip-tapscript-c2.md` L154-201. So a signature or charge test on
   SHRINCSnet's 0xc2 does not test the pinned 0xc2 scheme.

2. **For opcode 126 (OP_CAT) specifically, both pinned trees return early at the
   OP_SUCCESSx scan.** `bip-tapscript-c2.md` L108-111 lists 126-129 among
   BIP342's OP_SUCCESSx opcodes and says validation succeeds with none of the
   later rules applied; the 6,000-byte element limit (L114-115), execution and
   sigops budget are never reached. SHRINCSnet says both of its P2MR leaf
   versions are BIP342 tapscript with the same opcodes and OP_SUCCESSx
   (`doc/p2mr-pqc.md` L71-75), and its interpreter scans for OP_SUCCESSx before
   checking stack size or element size (`interpreter.cpp` L2071-2096). Thus a
   0xc2 script containing opcode 126 succeeds at that scan in both trees and
   exercises neither the 6,000-byte limit nor the validation weight budget. The
   lead's "why it matters" sentence therefore has the mechanism wrong: the
   pinned SHRINCSnet 0xc2 PQC leaf does have a 6,000-byte stack/push limit
   (`doc/p2mr-pqc.md` L138) and a 50-unit-per-check validation weight budget
   (`doc/p2mr-pqc.md` L71-74, `interpreter.cpp` L2281), although its per-check
   charges and key dispatch differ from bip-tapscript-c2.

3. **Concrete defect found in the pinned specification's warning:** the 0xc0
   part of `bip-tapscript-c2.md` L451-454 is not true of the pinned SHRINCSnet
   tree. `doc/p2mr-pqc.md` L62-69 lists only 0xc2 (PQC) and 0xc4 (ECC); every
   other leaf version, including 0xc0, is "valid without running the script;
   non-standard", and L68-69 explicitly says "Leaf version `0xc0`, BIP 342
   tapscript with secp256k1 keys, is among the undefined ones here, unlike in
   BIP 360." `interpreter.cpp` L2278-2296 dispatches only `P2MR_LEAF_PQC`
   (0xc2, defined in `interpreter.h` L288) and `P2MR_LEAF_ECC` (0xc4,
   `interpreter.h` L314); all other versions fall through to the
   discourage-upgradable check or `set_success` (L2293-2296). There is no
   earlier SHRINCS draft or earlier SHRINCS signature encoding in 0xc0 at this
   pin. This is the finding filed in `answer.json`.

## Prior records read and relation

- **GRV-196592** (TASK-156885) records the disclaimer at L451-454 and its
  analysis itself writes "`0xc0`: undefined (valid without running;
  non-standard)", yet concludes "No defect found." Our check reports the
  mismatch as a defect rather than accepting the 0xc0 clause.
- **GRV-196845** (TASK-157383) uses L451-454 to model a wallet holding the
  earlier 0xc0 SHRINCS draft on hashstone rules; it explicitly did not read the
  earlier draft or the SHRINCSnet network. Our check reads the pinned SHRINCSnet
  tree and finds its 0xc0 has no SHRINCS draft.
- **GRV-121233** compared dispatch and limits and records that the test-network
  node leaves 0xc0 (P2MR) unexecuted; it still took L451-454 at face value and
  did not report the specification's 0xc0 clause as wrong.
- **GRV-196079** and **GRV-199248** cover OP_CAT/opcode 126 on the hashstone
  tree (OP_CAT disabled in the execution loop but OP_SUCCESSx at the scan; 126
  is OP_SUCCESSx in both 0xc0 and 0xc2 at that pin). They do not check the
  SHRINCSnet 0xc0 statement.
- Also read: GRV-196694, GRV-196700, GRV-195935, GRV-125914, GRV-126198,
  FND-186555, FND-192588, FND-194715, FND-196782, FND-196958, FND-311339,
  FND-321993, FND-321998, FND-322001, and the context JSON/notes files.

## Boundary / limits

- Static reading only; `check_pins.py` verifies blobs and quoted lines but
  does not build or execute either pinned node. The live SHRINCSnet deployment
  is not consulted; "SHRINCSnet" here is the pinned `PIN-R4-net-node` tree at
  `d8b78453361927175ce9c3c4465bd9294659f26a`.
- I did not inspect any unpinned SHRINCSnet test vectors for OP_CAT; the
  conclusion rests on the pinned SHRINCSnet documentation, the pinned
  interpreter's OP_SUCCESSx pre-scan and leaf-version dispatch, and the pinned
  bip-tapscript-c2 rules.


## Script check_pins.py

```python
import subprocess, pathlib
BIP='pins/bitcoin-hashstone--bips-621d3bb8e3ccf8643a1313177a997361cb538d52'
NET='pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a'
files={
 'bip-tapscript-c2.md':(BIP+'/bip-tapscript-c2.md', '5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59'),
 'doc/p2mr-pqc.md':(NET+'/doc/p2mr-pqc.md', '3b020bd70810c933a4b8315e2915e1bd0ffa10ea'),
 'src/script/interpreter.cpp':(NET+'/src/script/interpreter.cpp', '2f3989308d270872db9e1c869b9084d232eb8925'),
}
def blob(p):
    return subprocess.check_output(['git','hash-object','--no-filters',p],text=True).strip()
for name,(p,expect) in files.items():
    b=blob(p); print(name, b, 'OK' if b==expect else 'MISMATCH expected '+expect)
def show(p,a,b):
    lines=pathlib.Path(p).read_text().splitlines()
    print(f'--- {p}:{a}-{b}')
    for i in range(a,b+1): print(f'{i}: {lines[i-1]}')
show(BIP+'/bip-tapscript-c2.md',451,454)
show(BIP+'/bip-tapscript-c2.md',107,115)
show(NET+'/doc/p2mr-pqc.md',62,75)
show(NET+'/doc/p2mr-pqc.md',138,140)
show(NET+'/src/script/interpreter.cpp',2071,2096)
show(NET+'/src/script/interpreter.cpp',2278,2296)
# assertions
bip=pathlib.Path(BIP+'/bip-tapscript-c2.md').read_text()
doc=pathlib.Path(NET+'/doc/p2mr-pqc.md').read_text()
itr=pathlib.Path(NET+'/src/script/interpreter.cpp').read_text()
assert 'follows an earlier draft of this proposal in leaf version' in bip
assert 'Leaf version `0xc0`, BIP 342 tapscript with secp256k1 keys, is among the\nundefined ones here' in doc
assert 'P2MR_LEAF_PQC' in itr and 'P2MR_LEAF_ECC' in itr
assert 'Stack elements and pushes can be **6000 bytes** in this leaf version' in doc
assert 'same validation weight budget of 50 units per signature check' in doc
assert '126-129' in bip
print('assertions OK')
```
