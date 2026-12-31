---
id: FND-334185
type: finding
title: No node test exercises shrincs_keygen structure rejection or depth boundary
summary: At the pinned node commit, every SHRINCS test key has shape 0 or 1 and depth 5, 8, 16 or 60; no test calls shrincs_keygen with an unknown shape, a balanced depth above 64, or balanced depth 64. Wrong bounds pass every test. Informational test-coverage gap.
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
task: TASK-997603
lease: LSE-383638
finding_type: vector-gap
claim: At PIN-R4-net-node, no test passes shrincs_keygen (test/functional/test_framework/crypto/shrincs.py L1648-1654) a shape byte other than 0 or 1, a balanced depth above 64, or the accepted boundary balanced depth 64, although its docstring at L1639 states the function returns Err(InvalidFxmssStructure()) for an unknown shape or a balanced depth above BXMSS_MAX_DEPTH = 64, and the R4 BIP says the same at bip-XXXX.md L2312-2315 and L3051-3056. A keygen that accepted shape 2, refused balanced depth 64, or refused only depth 65 and accepted 66..255 therefore passes every existing node test while changing an accept or reject decision those texts fix.
targets:
- COD-net-node-p2mr-func-setup
- COD-net-node-p2mr-test-keys
claimed_severity: informational
assumptions:
- The requirement for this copy is the function's own docstring and checks at test/functional/test_framework/crypto/shrincs.py L1639 and L1648-1654; the R4 BIP text states the same rule at bip-XXXX.md L2312-2316 and L3050-3056. This vendored copy also accepts depth 0, a separate divergence reported in FND-242509 and outside this claim.
- Balanced depth 64 is accepted by the comparison but cannot be generated without stubbing the tree computations, which I treat as a testability constraint rather than a reason to leave the boundary untested.
- Static reading of the pinned files plus a call-site census of the pinned Python tree; no node, functional test, or upstream code was built or executed.
evidence: 'Read PIN-R4-net-node (shrincsnet/bitcoin-dev d8b78453) and PIN-R4-bip (SHRINCS/bips 7bfbd444); blob hashes recomputed with git hash-object match the manifests: test/functional/test_framework/crypto/shrincs.py 7077d4e78af987a3c97d4c58acf4e73be20c3ff8, test/functional/test_framework/p2mr.py c60c44d37441c2a1f128e05fe415a28bc49f39b3, test/functional/feature_p2mr.py 3e9387acd9aec9119c7053ecd25b466d0b985882, contrib/p2mr/demo.py b92d3cb27e2e29e62b06f9ef86fb2c7ba5fdef91, contrib/p2mr/gen_hybrid_secp256k1_vectors.py 792147e870b3af7f5115dedcad5509ed074320a2, bip-XXXX.md 1269d9fabe800d835f1cec0a09066c6c3a4cb763, bip-XXXX/impl/shrincs.py 414ed01cf03ab909cc4c3e1e248b890a33d9b04b. Node copy: BXMSS_MAX_DEPTH = 64 at shrincs.py L98, shape constants 0 and 1 at L141-142, shrincs_keygen docstring L1627-1647 states Err for unknown shape or balanced depth above 64, guards at L1648-1654 return Err(InvalidFxmssStructure()) for shape not in {0,1} and for balanced depth >64; there is no depth-zero guard
  in this copy. R4 BIP: bip-XXXX.md L2312-2316 and L3051-3056 require the same shape and balanced cap and also reject depth zero; bip-XXXX/impl/shrincs.py L1713-1719 has all three checks. ShrincsKey (p2mr.py L80-85) builds self.structure = bytes([int(balanced), depth]) and passes it unchanged to shrincs_keygen at L82, then asserts isinstance(result, tuple); a non-bool balanced or balanced depth >64 would reach Err and raise a bare AssertionError. Call-site census with census_calls.py over every pinned .py file found exactly seven ShrincsKey calls in three files: feature_p2mr.py L203 depth=60 unbalanced (structure 00 3c), L204 balanced=True depth=5 (01 05), L207 depth=60 (00 3c); contrib/p2mr/demo.py L88-90 depth=16 unbalanced three times; contrib/p2mr/gen_hybrid_secp256k1_vectors.py L63 depth=8 unbalanced. There is one shrincs_keygen call, the wrapper at p2mr.py L82. Text search over the whole pinned tree finds InvalidFxmssStructure only in shrincs.py (L223, L1626, L1637, L1639, L1650, L1654,
  L1734, L1753, L1780, L1784) and never in a test. No pinned Python test passes shape byte 2..255 or balanced depth 64 or 65..255 to ShrincsKey or shrincs_keygen; grep in test/functional and contrib found no depth=64 or depth=65 and the only balanced=True is feature_p2mr.py L204. All seven existing structures are accepted by both guards, so the fixtures (unbalanced depth 60 and balanced depth 5) sit inside the accepted range. The node''s C++ code (src/crypto/shrincs.h) exposes only Verify and has no key generation.'
finder_confidence: 0.93
prior_art: Required target record GRV-187592 maps which SHRINCS structure each hybrid leaf type uses and does not examine keygen structure rejection; this check covers the keygen guards, the accepted range and the missing negative tests. GRV-177793 and GRV-185732 already record that no pinned test reaches InvalidFxmssStructure and that the balanced depth-64/65 boundary is untested, but treated the gap as harmless; here the docstring and BIP fix the accept/reject decision and plausible wrong bounds pass every test, so this record files the coverage gap as an informational vector-gap. GRV-172867, GRV-184430 and GRV-179324 establish the accepted range in this copy (shape bytes 0 and 1; unbalanced depth 0..255; balanced depth 0..64), GRV-184475 censuses all seven call sites as accepted, and GRV-184474 records a full-run signature census for the three feature keys. FND-242509 owns the separate depth-0 acceptance divergence in this copy. FND-027005 and FND-201896 record analogous untested balanced-depth
  caps in the BIP tests and the Hashstone reference; FND-147811 records missing negative vectors in SHRINCS/bips; GRV-106644 records the same vector gap for FXMSS shapes; GRV-112309 records that the node tests only reach depth 60/5 and empty context; GRV-024844 records the leaf-selector side of invalid-structure coverage.
pins:
- pin: PIN-R4-net-node
  path: test/functional/test_framework/crypto/shrincs.py
  blob: 7077d4e78af987a3c97d4c58acf4e73be20c3ff8
  lines: 1624-1655
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/test_framework/crypto/shrincs.py#L1624-L1655
- pin: PIN-R4-net-node
  path: test/functional/test_framework/crypto/shrincs.py
  blob: 7077d4e78af987a3c97d4c58acf4e73be20c3ff8
  lines: 97-101
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/test_framework/crypto/shrincs.py#L97-L101
- pin: PIN-R4-net-node
  path: test/functional/test_framework/crypto/shrincs.py
  blob: 7077d4e78af987a3c97d4c58acf4e73be20c3ff8
  lines: 140-142
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/test_framework/crypto/shrincs.py#L140-L142
- pin: PIN-R4-net-node
  path: test/functional/test_framework/p2mr.py
  blob: c60c44d37441c2a1f128e05fe415a28bc49f39b3
  lines: 77-95
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/test_framework/p2mr.py#L77-L95
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 201-209
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L201-L209
- pin: PIN-R4-net-node
  path: contrib/p2mr/demo.py
  blob: b92d3cb27e2e29e62b06f9ef86fb2c7ba5fdef91
  lines: 88-90
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/contrib/p2mr/demo.py#L88-L90
- pin: PIN-R4-net-node
  path: contrib/p2mr/gen_hybrid_secp256k1_vectors.py
  blob: 792147e870b3af7f5115dedcad5509ed074320a2
  lines: 61-64
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/contrib/p2mr/gen_hybrid_secp256k1_vectors.py#L61-L64
- pin: PIN-R4-bip
  path: bip-XXXX.md
  blob: 1269d9fabe800d835f1cec0a09066c6c3a4cb763
  lines: 2312-2316
  permalink: https://github.com/SHRINCS/bips/blob/7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de/bip-XXXX.md#L2312-L2316
- pin: PIN-R4-bip
  path: bip-XXXX.md
  blob: 1269d9fabe800d835f1cec0a09066c6c3a4cb763
  lines: 3050-3056
  permalink: https://github.com/SHRINCS/bips/blob/7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de/bip-XXXX.md#L3050-L3056
- pin: PIN-R4-bip
  path: bip-XXXX/impl/shrincs.py
  blob: 414ed01cf03ab909cc4c3e1e248b890a33d9b04b
  lines: 1713-1719
  permalink: https://github.com/SHRINCS/bips/blob/7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de/bip-XXXX/impl/shrincs.py#L1713-L1719
links:
- type: about
  target: COD-net-node-p2mr-func-setup
- type: cites
  target: GRV-187592
- type: cites
  target: GRV-177793
- type: cites
  target: GRV-185732
- type: cites
  target: GRV-172867
- type: cites
  target: GRV-179324
- type: cites
  target: GRV-184430
- type: cites
  target: GRV-184475
- type: cites
  target: GRV-184474
- type: cites
  target: GRV-112309
- type: cites
  target: GRV-106644
- type: cites
  target: GRV-024844
- type: cites
  target: FND-242509
- type: cites
  target: FND-027005
- type: cites
  target: FND-201896
- type: cites
  target: FND-147811
---

# No node test exercises shrincs_keygen structure rejection or depth boundary

## What the text says

The node's test-framework SHRINCS key-generation function (test/functional/test_framework/crypto/shrincs.py, lines 1633-1654) takes a two-byte structure of shape followed by depth and returns InvalidFxmssStructure for an unknown shape or a balanced depth above BXMSS_MAX_DEPTH = 64. The BIP text states the same rejection at bip-XXXX.md lines 2312-2316 and 3050-3056.

## The issue

This finding is about the node's Python test helper and its tests, not the C++ verifier. Every test key uses shape byte 0 or 1 and depth 5, 8, 16 or 60 (feature_p2mr.py lines 201-209; contrib/p2mr/demo.py lines 88-90; contrib/p2mr/gen_hybrid_secp256k1_vectors.py line 63). No test calls shrincs_keygen with shape 2 to 255, balanced depth 65 to 255, or balanced depth 64, and no test names InvalidFxmssStructure. A bound that accepts shape 2 or balanced depths 66 to 255, or refuses 64, passes every test.

## Does it matter

A structure check wrong in any of these three ways passes the node test suite, so the documented rejection and the inclusive depth-64 limit are left untested. Only the test helper is affected: the node's C++ code verifies signatures and has no key generation, so consensus verification does not change.

## What would fix it

Add direct checks of key generation to the Python test suite: shape bytes 2 and 255 at a small depth, and balanced depths 65 and 255, each expecting InvalidFxmssStructure; and, with the tree computations replaced by stand-ins, balanced depth 64 expecting a key pair. These checks stay cheap because the rejection returns before any tree work.

## Words I introduce

None.

# LSE-383638 — ASK-033161 lead research

Baseline R4. Task TASK-997603. Targets: COD-net-node-p2mr-func-setup, COD-net-node-p2mr-test-keys.

## Answer to the lead

At PIN-R4-net-node (shrincsnet/bitcoin-dev d8b78453), the test-framework `shrincs_keygen` (`test/functional/test_framework/crypto/shrincs.py`, blob `7077d4e78af987a3c97d4c58acf4e73be20c3ff8`) accepts:

- shape byte 0 = `FXMSS_SHAPE_UNBALANCED`, shape byte 1 = `FXMSS_SHAPE_BALANCED` (L141-142);
- unbalanced depths 0 to 255 (no depth cap beyond the byte);
- balanced depths 0 to `BXMSS_MAX_DEPTH` = 64 (L98, L1652-1654).

It returns `Err(InvalidFxmssStructure())` for a shape byte other than 0 or 1 (L1648-1650) and for a balanced depth above 64 (L1652-1654), before seed splitting and tree work. This older vendored copy has no depth-zero rejection; R4 BIP `impl/shrincs.py` L1713-1719 also rejects depth zero, which is already reported in FND-242509. The lead's wording ("unknown shape or a balanced depth above BXMSS_MAX_DEPTH") matches the node copy.

The fixture keys are inside the accepted range:

| key | call | structure | accepted? |
|---|---|---|---|
| shrincs1 | feature_p2mr.py L203 `ShrincsKey(b"one", depth=60)` | `00 3c` unbalanced 60 | yes |
| shrincs2 | feature_p2mr.py L204 `ShrincsKey(b"two", balanced=True, depth=5)` | `01 05` balanced 5 | yes |
| shrincs3 | feature_p2mr.py L207 `ShrincsKey(b"three", depth=60)` | `00 3c` unbalanced 60 | yes |

Other in-tree constructions: `contrib/p2mr/demo.py` L88-90 unbalanced depth 16 (three keys), `contrib/p2mr/gen_hybrid_secp256k1_vectors.py` L63 unbalanced depth 8.

No test presents a structure `shrincs_keygen` would reject. The wrapper `ShrincsKey.__init__` (`test/functional/test_framework/p2mr.py` L80-85) only builds `bytes([int(balanced), depth])`, calls keygen, and asserts the result is a tuple; a rejected structure would become a bare `AssertionError`. `InvalidFxmssStructure` occurs only in `shrincs.py`, never in a test.

## Why this is filed as an informational vector gap, not a null result

- Requirement: the node function's own docstring L1639 says it returns `Err(InvalidFxmssStructure())` for an unknown shape or a balanced depth above `BXMSS_MAX_DEPTH`; the guards at L1648-1654 implement that. R4 BIP `bip-XXXX.md` L2312-2316 and L3050-3056 state the same (plus depth zero).
- Existing tests miss it: all seven `ShrincsKey` calls in the pinned tree use shape 0/1 and depths 5, 8, 16 or 60. No test passes shape 2..255, balanced depth 64 or balanced depth 65..255; no test names `InvalidFxmssStructure`.
- Plausible wrong versions pass every test: changing `>` to `>=` (refuses valid depth 64), changing the bound to `== 65` (accepts 66..255), or removing/reversing the shape check changes only accept/reject decisions fixed by the docstring and BIP, and none is caught.
- Impact is confined to the test-only Python helper. The node's C++ code (`src/crypto/shrincs.h`) exposes only `Verify` on a 48-byte public key and has no key generation; consensus verification is unchanged.

Prior records GRV-177793 (same target) and GRV-185732 already observed the untested path/boundary but left them as null results. GRV-172867, GRV-179324, GRV-184430, GRV-184474 and GRV-184475 already answer the accepted-range/fixture/census parts. This record follows the two-part missing-test test and files the actionable coverage gap as informational. FND-242509 separately owns the depth-zero acceptance divergence; it is not re-reported here.

## Method and checks

Pinned files read and hashed:

- PIN-R4-net-node:
  - `test/functional/test_framework/crypto/shrincs.py` blob `7077d4e7...` — L90-150, L205-230, L1620-1730, L1770-1800.
  - `test/functional/test_framework/p2mr.py` blob `c60c44d3...` — L70-100.
  - `test/functional/feature_p2mr.py` blob `3e9387ac...` — L195-215.
  - `contrib/p2mr/demo.py` blob `b92d3cb2...` — L80-100.
  - `contrib/p2mr/gen_hybrid_secp256k1_vectors.py` blob `792147e8...` — L50-75.
- PIN-R4-bip:
  - `bip-XXXX.md` blob `1269d9fa...` — L2235-2280, L2300-2320, L3040-3070.
  - `bip-XXXX/impl/shrincs.py` blob `414ed01c...` — L1700-1725, L1838-1855.

Checks run (inside the work folder only; /data/repo read-only):

1. `python3 census_calls.py` — AST scan of every pinned `.py` file:
   - 7 `ShrincsKey` calls in 3 files:
     - `contrib/p2mr/demo.py:88`, `:89`, `:90` — `depth=16`;
     - `contrib/p2mr/gen_hybrid_secp256k1_vectors.py:63` — `depth=8`;
     - `test/functional/feature_p2mr.py:203` — `depth=60`;
     - `test/functional/feature_p2mr.py:204` — `balanced=True, depth=5`;
     - `test/functional/feature_p2mr.py:207` — `depth=60`.
   - 1 `shrincs_keygen` call: `test/functional/test_framework/p2mr.py:82` (wrapper only).
   - 4 `InvalidFxmssStructure()` constructs, all inside `shrincs.py` L1650, L1654, L1780, L1784; text search over all pinned files found the identifier only in `shrincs.py`.
2. `grep` over `test/functional` and `contrib` for `ShrincsKey(`, `balanced=`, `depth=64`, `depth=65`, `depth=255`, `BXMSS_MAX_DEPTH` — only the calls above and framework definitions; no depth 64/65/255 in test callers.
3. Re-hashed the cited files with `git hash-object`; all matched the source manifests.

## Limits

Static reading and call-site census only. No node build, functional test run, or mutation run was performed; the "wrong version passes" statements follow from the call-site census and the guard locations. Balanced depth 64 itself is infeasible to generate (2**64 WOTS+C leaves), so a test of the accepting side needs stubs for `xmss_node` and `fxmss_node`. The C++ verifier has no keygen, so no consensus path was tested.


## Script census_calls.py

```python
import ast, pathlib, sys
root = pathlib.Path('pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a')
targets = ['ShrincsKey', 'shrincs_keygen', 'InvalidFxmssStructure', 'BXMSS_MAX_DEPTH', 'shrincs_sf_leaf_select']
hits = {t: [] for t in targets}
for p in sorted(root.rglob('*.py')):
    try:
        src = p.read_text()
        tree = ast.parse(src)
    except Exception as e:
        print('ERR', p, e); continue
    rel = p.relative_to(root)
    for n in ast.walk(tree):
        if isinstance(n, ast.Call):
            f = n.func
            name = f.id if isinstance(f, ast.Name) else (f.attr if isinstance(f, ast.Attribute) else None)
            if name in targets:
                hits[name].append((str(rel), n.lineno, ast.unparse(n)[:200]))
        if isinstance(n, ast.Name) and n.id in ('ShrincsKey','shrincs_keygen','InvalidFxmssStructure','BXMSS_MAX_DEPTH','shrincs_sf_leaf_select'):
            pass
# text occurrences outside .py not needed
for t in targets:
    print(f'== {t}: {len(hits[t])} calls')
    for r in hits[t]:
        print(f'{r[0]}:{r[1]}: {r[2]}')
print('== text occurrences of InvalidFxmssStructure in pinned tree:')
for p in sorted(root.rglob('*')):
    if p.is_file():
        try: txt = p.read_text()
        except Exception: continue
        if 'InvalidFxmssStructure' in txt:
            lines = [i for i,l in enumerate(txt.splitlines(),1) if 'InvalidFxmssStructure' in l]
            print(p.relative_to(root), lines[:20], 'total', len(lines))
```
