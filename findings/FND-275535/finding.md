---
id: FND-275535
type: finding
title: No test presents a non-empty control block for the shared 0xc2 leaf to the single-leaf output
summary: The 40-leaf and depth-zero trees in feature_p2mr.py share the same 0xc2 leaf and tapleaf hash, while their output keys differ. No test presents the 40-leaf control block to the depth-zero output; a verifier accepting on hash equality before folding would pass all existing cases and accept it.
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
task: TASK-981336
lease: LSE-317913
finding_type: vector-gap
claim: At PIN-R4-net-node commit d8b78453361927175ce9c3c4465bd9294659f26a, feature_p2mr.py L224 builds CScript([k_shrincs1, OP_CHECKSIG]) under leaf version 0xc2 as self.tree leaf pqc_shrincs, and L266 builds the same script under the same version as the only leaf of self.single; both tapleaf hashes are 627056566a5a13cc333f58b52f60f63373c6b00355877b3f1639b88275c8dd1a, while their witness programs are c33a0854f8b5ef91ba988d30355e1f480e7ffee37ff8b63968d4ddf6d2847628 and 627056566a5a13cc333f58b52f60f63373c6b00355877b3f1639b88275c8dd1a respectively. No pinned test presents the 161-byte control block of pqc_shrincs to the self.single output; the interpreter rejects it, but a verifier that accepts when the tapleaf hash equals the program before folding the branch would pass every pinned P2MR case and accept that spend.
targets:
- COD-net-node-p2mr-func-setup
claimed_severity: informational
assumptions:
- PIN-R4-net-node is shrincsnet/bitcoin-dev at d8b78453361927175ce9c3c4465bd9294659f26a; repo-relative blob hashes computed with git hash-object match the pinned sources.
- The shared script and leaf version imply the same ComputeTapleafHash value; key generation uses the deterministic pinned feature_p2mr.py make_keys and make_tree helpers.
- The cross-tree witness against self.single is checked at the commitment level; to be accepted by a verifier that still executes the script, it also needs a valid SHRINCS signature over that self.single input, which the test's known k_shrincs1 secret can produce.
- No node binary was built or run; the exact roots and fold outcomes were recomputed in Python from the pinned test helpers and ComputeTapleafHash/TapBranch definitions.
evidence: 'Static census plus an exact Python recomputation from the pinned test helpers. (1) feature_p2mr.py L223-264 passes 40 leaves to p2mr_construct, with L224 (''pqc_shrincs'', CScript([k_shrincs1, OP_CHECKSIG]), 0xc2); L266 builds self.single with the identical tuple under the name ''only''. grep -n ''self\.single'' feature_p2mr.py returns only L266, L543 and L545. test_depth_zero L540-558 funds self.single twice, spends both with the one-byte control block c3, and then only tests short stacks against self.tree.leaves[''pqc_drop'']; it never presents self.tree.leaves[''pqc_shrincs''] or its 161-byte control block to self.single. (2) test_framework/p2mr.py L55-67 shows the output program is OP_2 plus the tree root and the control block is version|1 plus the Merkle branch; test_framework/script.py L889-900 splits at len//2, giving 40 leaves depths 5 and 6 (161 or 193 byte controls). (3) Running verify_leaf_pair.py, which imports the pinned feature_p2mr.py and calls make_keys/make_tree
  plus the pinned tagged-hash rules, gives: script equal True; version 0xc2 equal True; tapleaf hash 627056566a5a13cc333f58b52f60f63373c6b00355877b3f1639b88275c8dd1a for both; self.single control c3 length 1; self.tree leaf control length 161 (5 siblings); self.tree merkle_root c33a0854f8b5ef91ba988d30355e1f480e7ffee37ff8b63968d4ddf6d2847628; self.single root 627056...dd1a; root equal False. Fold results: 40-leaf leaf+control -> 40-leaf output correct True, no-fold False, equality-shortcut True; depth-zero leaf+control -> depth-zero output correct True, no-fold True, equality-shortcut True; 40-leaf leaf+control -> depth-zero output correct False, no-fold True, equality-shortcut True; depth-zero leaf+control -> 40-leaf output correct False, no-fold False, equality-shortcut False. Thus the lead''s stated direction (depth-zero witness against 40-leaf output) is rejected even by a leaf-hash-only verifier because the tapleaf hash differs from the 40-leaf output key; the accepted cross-tree direction
  is the 40-leaf control against the depth-zero output. (4) src/script/interpreter.cpp L2242-2276 pops control and script, validates control size, hashes the leaf, tests ComputeP2MRMerkleRoot(control, leaf_hash) == program at L2266-2268, and only then, at L2270-2276, treats a 1-byte control block as a depth-zero anyone-can-spend case. ComputeP2MRMerkleRoot L2146-2152 and ComputeMerkleRootFromPath L2125-2137 fold every 32-byte branch node with sorted TapBranch, so the interpreter rejects the 161-byte control against self.single. (5) src/test/p2mr_tests.cpp L61-104 replays the 152-row script vector file; decoding every row''s witness stack with the pinned CTransaction parser gives control lengths 0 (1), 129 (1), 161 (108), 162 (1), 193 (40), 4129 (1), with no 1-byte control block and no self.single pair. hybrid_secp256k1_vectors uses only 33-byte controls (all 8 rows), tripwire L275-282 uses a 33-byte control whose leaf and sibling hash are the same ECC leaf, and may_spend_ecc_leaf L289-308
  only inspects witness shapes. (6) doc/p2mr-pqc.md L46-59 requires the root computed from the script, leaf version and branch to equal the witness program, and permits skipping the script only when m=0; a 161-byte control block has m=5 and must fold to the program.'
finder_confidence: 0.93
prior_art: FND-176403 found that no pinned P2MR test spends a depth-1 tree whose two leaves differ, and noted the 40-leaf tree has only depths 5-6 while Tripwire uses two equal leaves. This check differs by pairing the identical tapleaf hash of the 40-leaf leaf pqc_shrincs with the single-leaf output program, which equals that hash, and by naming the equality-shortcut verifier that passes all existing tests. GRV-176002 established the 24 depth-5 and 16 depth-6 control lengths, and GRV-176083 established that self.single is built only with leaf version 0xc2; neither compares the two trees' tapleaf hashes or tests a non-empty control block against self.single.
pins:
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 223-266
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L223-L266
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 540-558
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L540-L558
- pin: PIN-R4-net-node
  path: test/functional/test_framework/p2mr.py
  blob: c60c44d37441c2a1f128e05fe415a28bc49f39b3
  lines: 55-67
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/test_framework/p2mr.py#L55-L67
- pin: PIN-R4-net-node
  path: test/functional/test_framework/script.py
  blob: 4db7bd882bbd698b400f2241ea2a0bcd2a36f683
  lines: 889-900
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/test_framework/script.py#L889-L900
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 2125-2152
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L2125-L2152
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 2258-2276
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L2258-L2276
- pin: PIN-R4-net-node
  path: doc/p2mr-pqc.md
  blob: 3b020bd70810c933a4b8315e2915e1bd0ffa10ea
  lines: 46-59
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L46-L59
- pin: PIN-R4-net-node
  path: src/test/p2mr_tests.cpp
  blob: ca0e2ed550a0428f227bc8214aacd1a8085b41d5
  lines: 61-104
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L61-L104
- pin: PIN-R4-net-node
  path: src/test/p2mr_tests.cpp
  blob: ca0e2ed550a0428f227bc8214aacd1a8085b41d5
  lines: 275-308
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L275-L308
- pin: PIN-R4-net-node
  path: src/test/data/p2mr_script_vectors.json
  blob: 4e357b50574dc2e5c053ace195c1c0aa7d616b5c
  lines: 1-1218
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_script_vectors.json#L1-L1218
links:
- type: about
  target: COD-net-node-p2mr-func-setup
- type: cites
  target: FND-176403
- type: cites
  target: GRV-176002
- type: cites
  target: GRV-176083
---

# No test presents a non-empty control block for the shared 0xc2 leaf to the single-leaf output

## What the text says

P2MR commits to a Merkle root in the witness program. The witness supplies the leaf script, leaf version and a control block: one version byte plus 32-byte branch entries. The root computed from the script, version and branch must equal the program; only a zero-entry branch skips the script (doc/p2mr-pqc.md, lines 46-59; src/script/interpreter.cpp, lines 2258-2276).

## The issue

This is about the node's P2MR functional tests, not SHRINCS itself. The 40-leaf and depth-zero trees both contain the same 0xc2 script, so their tapleaf hash is identical, while the 40-leaf program is a Merkle root and the depth-zero program equals that hash. The interpreter folds the branch before comparing the root with the program. No test presents the 40-leaf control block to the depth-zero output: the depth-zero test spends only its one-byte control block, and other cases spend only the 40-leaf output. A verifier that accepted when the tapleaf hash equalled the program before folding the branch would pass every existing case and accept the 40-leaf leaf and 161-byte control block against the depth-zero output.

## Does it matter

Informational. The interpreter performs the fold correctly, so this is a test-coverage gap, not a runtime defect. A verifier that compares only the tapleaf hash on every spend fails the existing valid 40-leaf spends; the untested case is accepting on tapleaf-hash equality before folding while still folding otherwise.

## What would fix it

Add a functional negative case and a script vector that present the 40-leaf control block for the shared 0xc2 leaf to the depth-zero output, and assert the witness-program mismatch.

## Words I introduce

None.

# LSE-317913 working notes

## Question

Do the 40-leaf tree and the depth-zero tree in `feature_p2mr.py` share an identical leaf hash? Does any case use that pair to check that a spend cannot present one tree's leaf with the other tree's control block, and what would a verifier that compared the leaf hash without folding the Merkle branch into the root accept?

## Pinned files read

All paths are under `PIN-R4-net-node ` (`PIN-R4-net-node`):

- `test/functional/feature_p2mr.py` (blob `3e9387acd9aec9119c7053ecd25b466d0b985882`): L201-266, L308-482, L520-592.
- `test/functional/test_framework/p2mr.py` (blob `c60c44d37441c2a1f128e05fe415a28bc49f39b3`): L1-183.
- `test/functional/test_framework/script.py` (blob `4db7bd882bbd698b400f2241ea2a0bcd2a36f683`): L863-905.
- `src/script/interpreter.cpp` (blob `2f3989308d270872db9e1c869b9084d232eb8925`): L2112-2152, L2242-2295.
- `src/test/p2mr_tests.cpp` (blob `ca0e2ed550a0428f227bc8214aacd1a8085b41d5`): L1-308.
- `src/test/data/p2mr_script_vectors.json` (blob `4e357b50574dc2e5c053ace195c1c0aa7d616b5c`): all 152 rows decoded.
- `src/test/data/p2mr_hybrid_secp256k1_vectors.json`: all 8 rows decoded.
- `doc/p2mr-pqc.md` (blob `3b020bd70810c933a4b8315e2915e1bd0ffa10ea`): L28-99.

## Exact recomputation

I wrote and ran `verify_leaf_pair.py`, which imports the pinned functional test module and calls `P2MRTest.make_keys()` and `P2MRTest.make_tree()` on a dummy logger, then computes the roots with the pinned TapLeaf/TapBranch rules. Output:

```
script equal: True
version equal: True 0xc2
leaf_hash equal: True
leaf_hash: 627056566a5a13cc333f58b52f60f63373c6b00355877b3f1639b88275c8dd1a
leaf0.leaf_hash: 627056566a5a13cc333f58b52f60f63373c6b00355877b3f1639b88275c8dd1a
control0: c3
control0 len: 1
control40 len: 161 branch len: 160
tree merkle_root: c33a0854f8b5ef91ba988d30355e1f480e7ffee37ff8b63968d4ddf6d2847628
single merkle_root: 627056566a5a13cc333f58b52f60f63373c6b00355877b3f1639b88275c8dd1a
root equal: False
root40 != leaf: True
fold(control40, leaf40) == root40: True
fold(control40, leaf40) == single root: False
fold(control0 branch empty, leaf40) == root40: False
fold(branch40 of leaf40, leaf0 hash) == root0: False
leaf40.scriptpubkey: 5220c33a0854f8b5ef91ba988d30355e1f480e7ffee37ff8b63968d4ddf6d2847628
single.scriptpubkey: 5220627056566a5a13cc333f58b52f60f63373c6b00355877b3f1639b88275c8dd1a
```

So yes: `feature_p2mr.py` L224 and L266 construct the same `CScript([k_shrincs1, OP_CHECKSIG])` under leaf version `0xc2`; the tapleaf hashes are identical while the witness programs differ. The 40-leaf tree has 24 leaves at depth 5 (161-byte control block) and 16 at depth 6 (193-byte control block) because `taproot_tree_helper` splits at `len // 2`; `pqc_shrincs` is at depth 5.

## Correct verifier behavior

`src/script/interpreter.cpp` L2242-2276:

1. checks the control block size and lowest bit;
2. computes `execdata.m_tapleaf_hash = ComputeTapleafHash(control[0] & 0xfe, script)` at L2263;
3. compares `ComputeP2MRMerkleRoot(control, tapleaf_hash)` with the witness program at L2266-2268;
4. only after that equality, at L2270-2276, returns success for a 1-byte control block (depth zero).

`ComputeMerkleRootFromPath` (L2125-2137) starts with the leaf hash and folds every 32-byte sibling in the control block with sorted `TapBranch`. Therefore:

- 40-leaf leaf+control against 40-leaf output: fold yields `c33a...` = program, accepted.
- depth-zero leaf+1-byte control against depth-zero output: fold yields `6270...` = program, accepted.
- 40-leaf leaf+161-byte control against depth-zero output: fold yields `c33a...` != `6270...`, rejected with `Witness program hash mismatch`.
- depth-zero leaf+1-byte control against 40-leaf output: fold yields `6270...` != `c33a...`, rejected.

`doc/p2mr-pqc.md` L55-59 requires the root computed from script, leaf version and branch to equal the program, and permits skipping the script only for `m = 0`; a 161-byte control has `m = 5`, so it must fold to the program.

## Answer to the two halves

### Does any test use the pair?

No.

- `grep -n 'self\.single' feature_p2mr.py` returns only L266 (`make_tree` construction), L543 (funding `self.single.scriptPubKey`), and L545 (`leaf = self.single.leaves["only"]`). `test_depth_zero` (L540-558) spends `self.single` only with its own 1-byte control block (`assert_equal(p2mr_control_block(leaf), bytes([0xc3]))`). Its later short-witness loop uses `self.tree.leaves["pqc_drop"]` against `self.tree.scriptPubKey`, not `self.single`.
- `make_cases` spends the 40-leaf tree's leaves against `self.tree.scriptPubKey` outputs only.
- Decoding all 152 rows of `p2mr_script_vectors.json` with the pinned `CTransaction` parser gives control-block lengths: 0 (1 row), 129 (1), 161 (108), 162 (1), 193 (40), 4129 (1). No row has a 1-byte control block, and no row is the `self.single` output.
- `p2mr_tests.cpp` reuses those vectors; its `hybrid_secp256k1_vectors` has 8 rows all with 33-byte control blocks; its `tripwire` test (L275-282) uses a 33-byte control with the leaf hash as sibling (same ECC leaf, different script); `may_spend_ecc_leaf` only inspects witness shapes.

### What would a leaf-hash-only verifier accept?

There are two distinct wrong versions, and the direction in the lead's "Why it was asked" is reversed for the pure version:

| Witness | Program | Correct fold | Leaf-hash-only (`leaf_hash == program`) | Equality shortcut (`leaf_hash == program || fold == program`) |
|---|---|---|---|---|
| 40-leaf leaf+control | 40-leaf root | accept | reject | accept |
| depth-zero leaf+control | depth-zero hash | accept | accept | accept |
| 40-leaf leaf+control | depth-zero hash | reject | accept | accept |
| depth-zero leaf+control | 40-leaf root | reject | reject | reject |

- A verifier that compares only the leaf hash on every spend **rejects valid 40-leaf spends** because `6270... != c33a...`. Existing positive 40-leaf cases catch it. It does **not** accept the depth-zero witness against the 40-leaf output, because the tapleaf hash is not the 40-leaf output key.
- It would accept the **40-leaf leaf and 161-byte control block against the depth-zero output**, because that output key equals the tapleaf hash. To pass full verification it still needs a valid SHRINCS signature over the depth-zero input, which is constructible because the test knows `k_shrincs1`; the branch is simply ignored.
- A more plausible escaping implementation is the equality shortcut: accept if the tapleaf hash equals the program before folding, otherwise fold and compare. It passes every existing pinned case—valid 40-leaf rows take the fold path, depth-zero rows take the equality path, and all negative 40-leaf rows have a different leaf hash—and it accepts the cross-tree 40-leaf control block against the depth-zero output.
- `test_tripwire` and the Tripwire unit test do not catch this: their depth-1 tree has two equal ECC leaf hashes, and no depth-zero output is funded with that script.

Thus the missing pair is a genuine vector gap for the equality-shortcut implementation. It is not a runtime defect: the pinned interpreter folds before the depth-zero exit and rejects the mismatched control block.

## Prior records

- `FND-176403` (in `context/records/`, listed in `prior.md`) reports that no pinned P2MR test spends a depth-1 tree whose two leaves differ. This check differs: it uses the identical leaf hash shared by the 40-leaf and depth-zero trees, tests a non-empty control block against the depth-zero output, and names the equality-shortcut verifier that survives all existing test rows.
- `GRV-176002` (summary in `context/2-context_pack.json`) established the 40-leaf split into 24 depth-5 and 16 depth-6 leaves. It did not compare the `pqc_shrincs` tapleaf hash with `self.single`.
- `GRV-176083` (summary in `context/2-context_pack.json`) established that `self.single` is built only with leaf version `0xc2` and never tested as a `0xc4` leaf. It did not test a non-empty control block against `self.single`.
- Other mandatory prior records (`GRV-176062`, `GRV-176068`, `GRV-176047`, etc.) concern unrelated aspects of the same tree setup (no `OP_CODESEPARATOR`, ECC key sizes, `OP_CHECKSIGVERIFY`).

## Limitations

No node binary was compiled or run. The conclusion about rejection comes from the pinned `interpreter.cpp` control flow and the exact Python recomputation of the roots; no live mempool/block test was executed under this lease.


## Script verify_leaf_pair.py

```python
#!/usr/bin/env python3
"""Recompute the P2MR leaf hash and roots for LSE-317913 from the pinned test code."""
import sys, hashlib

PIN = "pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a"
sys.path.insert(0, PIN + "/test/functional")

import feature_p2mr as f

class Log:
    def info(self, *a, **k):
        pass

t = object.__new__(f.P2MRTest)
t.log = Log()
t.make_keys()
t.make_tree()

def tagged(tag, data):
    th = hashlib.sha256(tag).digest()
    return hashlib.sha256(th + th + data).digest()

def tapbranch(a, b):
    if a < b:
        return tagged(b"TapBranch", a + b)
    return tagged(b"TapBranch", b + a)

def fold(path, leaf_hash):
    k = leaf_hash
    for i in range(0, len(path), 32):
        k = tapbranch(k, path[i:i+32])
    return k

leaf40 = t.tree.leaves["pqc_shrincs"]
leaf0 = t.single.leaves["only"]
print("script equal:", bytes(leaf40.script) == bytes(leaf0.script))
print("version equal:", leaf40.version == leaf0.version, hex(leaf40.version))
print("leaf_hash equal:", leaf40.leaf_hash == leaf0.leaf_hash)
print("leaf_hash:", leaf40.leaf_hash.hex())
print("leaf0.leaf_hash:", leaf0.leaf_hash.hex())
print("control0:", f.p2mr_control_block(leaf0).hex())
print("control0 len:", len(f.p2mr_control_block(leaf0)))
print("control40 len:", len(f.p2mr_control_block(leaf40)), "branch len:", len(leaf40.merklebranch))
print("tree merkle_root:", t.tree.merkle_root.hex())
print("single merkle_root:", t.single.merkle_root.hex())
print("root equal:", t.tree.merkle_root == t.single.merkle_root)
print("root40 != leaf:", t.tree.merkle_root != leaf40.leaf_hash)
print("fold(control40, leaf40) == root40:", fold(leaf40.merklebranch, leaf40.leaf_hash) == t.tree.merkle_root)
print("fold(control40, leaf40) == single root:", fold(leaf40.merklebranch, leaf40.leaf_hash) == t.single.merkle_root)
print("fold(control0 branch empty, leaf40) == root40:", fold(b"", leaf40.leaf_hash) == t.tree.merkle_root)
print("fold(branch40 of leaf40, leaf0 hash) == root0:", fold(leaf40.merklebranch, leaf0.leaf_hash) == t.single.merkle_root)
print("leaf40.scriptpubkey:", t.tree.scriptPubKey.hex())
print("single.scriptpubkey:", t.single.scriptPubKey.hex())

print("\nCommitment-level outcomes (script/signature assumed valid for 40-tree leaf):")
def correct(control_branch, leaf_hash, program):
    return fold(control_branch, leaf_hash) == program
def no_fold(control_branch, leaf_hash, program):
    return leaf_hash == program
def equal_shortcut(control_branch, leaf_hash, program):
    return leaf_hash == program or fold(control_branch, leaf_hash) == program

cases = [
    ("40-tree leaf+control -> 40-tree output (valid)", leaf40.merklebranch, leaf40.leaf_hash, t.tree.merkle_root),
    ("depth-zero leaf+control -> depth-zero output (valid)", b"", leaf0.leaf_hash, t.single.merkle_root),
    ("40-tree leaf+control -> depth-zero output (cross)", leaf40.merklebranch, leaf40.leaf_hash, t.single.merkle_root),
    ("depth-zero leaf+control -> 40-tree output (cross)", b"", leaf0.leaf_hash, t.tree.merkle_root),
]
for name, branch, lh, prog in cases:
    print(f"{name}: correct={correct(branch,lh,prog)} no_fold={no_fold(branch,lh,prog)} equal_shortcut={equal_shortcut(branch,lh,prog)}")
```
