---
id: FND-297869
type: finding
title: No test pins ShrincsKey's int(balanced) conversion of numeric versus textual strings
summary: 'ShrincsKey converts balanced with int(): ''0'' gives shape 0 (unbalanced), ''1'' gives shape 1 (balanced), and ''True'' raises ValueError. No pinned test passes a string, so int(bool(balanced)) or bool(balanced) would pass every existing call while changing both results.'
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.11
  guardrail_encountered: false
created: '2026-12-27'
updated: '2026-12-27'
license: MIT
baseline: R4
task: TASK-984065
lease: LSE-341901
finding_type: vector-gap
claim: At PIN-R4-net-node commit d8b78453361927175ce9c3c4465bd9294659f26a, test/functional/test_framework/p2mr.py L81 computes bytes([int(balanced), depth]), so balanced='0' selects shape byte 0 (unbalanced) and balanced='1' selects shape byte 1 (balanced), while balanced='True' raises ValueError; no pinned test passes a string for balanced. Replacing int(balanced) with int(bool(balanced)) or bool(balanced) leaves every existing call passing while making '0' select balanced and accepting 'True'.
targets:
- COD-net-node-p2mr-test-keys
claimed_severity: informational
assumptions:
- PIN-R4-net-node is shrincsnet/bitcoin-dev at d8b78453361927175ce9c3c4465bd9294659f26a; blob hashes recomputed with git hash-object match the pin.
- The only ShrincsKey constructions in the pinned tree are feature_p2mr.py L203, L204 and L207, contrib/p2mr/demo.py L88-90 and contrib/p2mr/gen_hybrid_secp256k1_vectors.py L63; none passes a string for balanced.
- Python int() accepts '0' and '1' as decimal 0 and 1 and raises ValueError for 'True'; confirmed by own script check_balanced.py without importing repository code.
- Nothing in the pinned specification or helper docstring requires ShrincsKey to accept or reject string balanced values; the observed conversion follows from the source expression alone.
evidence: 'Pinned files at PIN-R4-net-node (shrincsnet/bitcoin-dev d8b78453361927175ce9c3c4465bd9294659f26a), blobs rehashed with git hash-object: test/functional/test_framework/p2mr.py blob c60c44d37441c2a1f128e05fe415a28bc49f39b3 L77-85 (L81 self.structure = bytes([int(balanced), depth]); L82 shrincs.shrincs_keygen(hashlib.sha384(seed).digest(), self.structure)); test/functional/test_framework/crypto/shrincs.py blob 7077d4e78af987a3c97d4c58acf4e73be20c3ff8 L140-142 (FXMSS_SHAPE_UNBALANCED = 0, FXMSS_SHAPE_BALANCED = 1) and L1648-1655 (tree_shape check; tree_balanced = tree_shape == FXMSS_SHAPE_BALANCED); test/functional/feature_p2mr.py blob 3e9387acd9aec9119c7053ecd25b466d0b985882 L201-207 (ShrincsKey(b''one'', depth=60), ShrincsKey(b''two'', balanced=True, depth=5), ShrincsKey(b''three'', depth=60)); contrib/p2mr/demo.py blob b92d3cb27e2e29e62b06f9ef86fb2c7ba5fdef91 L88-90 and contrib/p2mr/gen_hybrid_secp256k1_vectors.py blob 792147e870b3af7f5115dedcad5509ed074320a2 L63 (depth only).
  Own script check_balanced.py (python3, no repository code imported) evaluated the exact expression bytes([int(balanced), depth]) with depth 8 and printed False->0008, True->0108, 0->0008, 1->0108, ''0''->0008, ''1''->0108, '' 0 ''->0008, ''00''->0008, ''True''->ValueError, ''False''->ValueError, ''''->ValueError, 2 and ''2''->0208; it also parsed p2mr.py with ast to confirm line 81''s expression and grep found all pinned ShrincsKey constructions. Thus balanced=''0'' selects shape 0 (unbalanced) because int(''0'') is 0, not because of truth testing; balanced=''1'' selects shape 1 (balanced); textual ''True'' never reaches bytes(). Existing tests inspected: feature_p2mr.py L203-207 is the only functional-test construction, with only balanced=True explicit and the rest omitting the default False; no pinned test passes a string. Wrong implementations: int(bool(balanced)) yields 1 for ''0'' (balanced) and 1 for ''True'' (balanced); bool(balanced) yields True/1 for both ''0'' and ''True''; plain
  bytes([balanced, depth]) raises TypeError for strings. All three behave identically for the bool values used by every existing call, so no existing test distinguishes them. Nothing in the pinned text requires string balanced values; the gap is real because the source expression''s conversion behaviour is not pinned by any test.'
finder_confidence: 0.95
prior_art: 'GRV-181955 answered a nearby question by running ShrincsKey with non-boolean balanced values: ''0'' and ''1'' produce the unbalanced and balanced keys, other strings fail in int(), and it treats the helper as having no conformance defect; it does not mention regression tests or name a wrong implementation that passes existing tests. GRV-180027 similarly records that int(balanced) does not coerce truthy strings to 1 and that keygen rejects shape bytes outside 0/1, again without a test-coverage question. GRV-177882 established that balanced, depth and stateless are keyword-only and positional calls raise TypeError; it did not examine the value conversion at line 81. GRV-172888 records only that self.structure is stored for inspection. FND-175607 and FND-176254 are other P2MR test-gap findings on different inputs. This record agrees with GRV-181955 and GRV-180027 on the conversion behaviour but reports the untested distinction between numeric strings (''0''/''1'') and textual strings
  (''True''), and names int(bool(balanced)) and bool(balanced) as replacements that every pinned ShrincsKey call would accept unchanged.'
pins:
- pin: PIN-R4-net-node
  path: test/functional/test_framework/p2mr.py
  blob: c60c44d37441c2a1f128e05fe415a28bc49f39b3
  lines: 77-85
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/test_framework/p2mr.py#L77-L85
- pin: PIN-R4-net-node
  path: test/functional/test_framework/crypto/shrincs.py
  blob: 7077d4e78af987a3c97d4c58acf4e73be20c3ff8
  lines: 140-142
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/test_framework/crypto/shrincs.py#L140-L142
- pin: PIN-R4-net-node
  path: test/functional/test_framework/crypto/shrincs.py
  blob: 7077d4e78af987a3c97d4c58acf4e73be20c3ff8
  lines: 1648-1655
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/test_framework/crypto/shrincs.py#L1648-L1655
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 201-207
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L201-L207
links:
- type: about
  target: COD-net-node-p2mr-test-keys
- type: cites
  target: GRV-181955
- type: cites
  target: GRV-177882
- type: cites
  target: GRV-180027
- type: cites
  target: GRV-172888
- type: cites
  target: FND-175607
- type: cites
  target: FND-176254
---

# No test pins ShrincsKey's int(balanced) conversion of numeric versus textual strings

## What the text says

In the test framework's key wrapper, the structure bytes are built as bytes([int(balanced), depth]) (test/functional/test_framework/p2mr.py, lines 80-82). The key generator reads byte zero as the tree shape: 0 selects an unbalanced tree and 1 selects a balanced tree (test/functional/test_framework/crypto/shrincs.py, lines 140-142 and 1648-1653).

## The issue

This is about the test helper, not the SHRINCS specification. Because the helper converts with int(), balanced='0' produces shape byte 0 (unbalanced) and balanced='1' produces shape byte 1 (balanced) even though both strings are truthy; balanced='True' raises ValueError. No pinned test constructs the helper with a string: test/functional/feature_p2mr.py, lines 203-207, passes only True or omits the option, and the other pinned callers also pass no string. Replacing int(balanced) with int(bool(balanced)) or bool(balanced) passes every existing call while making '0' select a balanced tree and accepting 'True'.

## Does it matter

Only a coverage gap in the test-only Python helper. Nothing in the pinned text requires accepting strings; the behaviour rests solely on the int() conversion on line 81. Current behaviour is as written, but a later edit that substituted truth testing or bool() would not fail any existing call, so the numeric-string distinction is unpinned.

## What would fix it

Add a small regression test around the wrapper asserting that balanced='0' stores shape byte 0, balanced='1' stores shape byte 1, and balanced='True' raises ValueError; alternatively reject strings explicitly if only booleans are intended.

## Words I introduce

Truth testing: Python's conversion of a non-boolean value to True or False with bool(). Coverage gap: a behaviour the source defines that no pinned test exercises. Regression test: a test that pins existing behaviour against future change.

# Working notes for LSE-341901 (TASK-984065, ASK-025475, baseline R4)

## Question (treated as data)

Can numeric strings select a SHRINCS tree configuration through `int(balanced)` in
`test/functional/test_framework/p2mr.py` lines 80-82? Does `balanced='0'` select an
unbalanced tree despite the string being truthy, and does `balanced='1'` select a balanced
tree? Should regression tests distinguish numeric strings from textual values such as
`'True'`?

## Pinned inputs checked

Baseline R4, `PIN-R4-net-node` = `shrincsnet/bitcoin-dev` at
`d8b78453361927175ce9c3c4465bd9294659f26a`.

| Path | Lines | Blob (git hash-object) | What it shows |
| --- | --- | --- | --- |
| `test/functional/test_framework/p2mr.py` | 77-85 | `c60c44d37441c2a1f128e05fe415a28bc49f39b3` | `ShrincsKey.__init__`: L80 `balanced=False, depth=8`; L81 `self.structure = bytes([int(balanced), depth])`; L82 calls `shrincs_keygen(sha384(seed).digest(), self.structure)` |
| `test/functional/test_framework/crypto/shrincs.py` | 140-142 | `7077d4e78af987a3c97d4c58acf4e73be20c3ff8` | `FXMSS_SHAPE_UNBALANCED = 0`, `FXMSS_SHAPE_BALANCED = 1` |
| `test/functional/test_framework/crypto/shrincs.py` | 1648-1655 | same | keygen unpacks `(tree_shape, tree_depth)` and sets `tree_balanced = tree_shape == FXMSS_SHAPE_BALANCED`, rejecting other shapes |
| `test/functional/feature_p2mr.py` | 201-207 | `3e9387acd9aec9119c7053ecd25b466d0b985882` | `ShrincsKey(b"one", depth=60)`, `ShrincsKey(b"two", balanced=True, depth=5)`, `ShrincsKey(b"three", depth=60)` |
| `contrib/p2mr/demo.py` | 88-90 | `b92d3cb27e2e29e62b06f9ef86fb2c7ba5fdef91` | three constructions with `depth=16` only |
| `contrib/p2mr/gen_hybrid_secp256k1_vectors.py` | 63 | `792147e870b3af7f5115dedcad5509ed074320a2` | one construction with `depth=8` only |

## Result

`int()` is used, not truth testing. With the default depth 8:

- `balanced=False` / `0` / `'0'` / `' 0 '` / `'00'` -> structure `00 08` (shape 0, unbalanced)
- `balanced=True` / `1` / `'1'` -> structure `01 08` (shape 1, balanced)
- `balanced='True'` / `'False'` / `''` -> `ValueError` from `int()` at L81, before `bytes()`
- `balanced=2` / `'2'` -> structure `02 08`, then keygen rejects shape 2 with
  `Err(InvalidFxmssStructure())` and the L83 tuple assert fails

So the lead's first two questions are yes: `'0'` selects unbalanced and `'1'` selects
balanced. A textual value such as `'True'` is rejected by `int()`, not treated as truthy.

## The gap

No pinned test or caller passes a string for `balanced`. All 7 constructions in the pin
(`feature_p2mr.py` L203/204/207, `demo.py` L88-90,
`gen_hybrid_secp256k1_vectors.py` L63) pass a bool literal or rely on the default `False`.

Plausible wrong implementations that existing tests do not catch:

1. `int(bool(balanced))`: for `'0'` gives 1 (balanced) instead of 0; for `'True'` gives 1
   instead of raising. Boolean calls `True` and default `False` still give 1 and 0.
2. `bool(balanced)` in place of `int(balanced)`: `bytes([True, depth])` still works because
   bool subclasses int; `'0'` and `'True'` both become 1 instead of 0 / ValueError.
3. Plain `bytes([balanced, depth])`: bool calls still work; strings raise `TypeError` rather
   than numeric strings being accepted by `int()`.

## What requires the behaviour

Nothing in the pinned specification or helper docstring states that `ShrincsKey` must accept
numeric strings or reject textual strings. The only source of the behaviour is the expression
`bytes([int(balanced), depth])` at `p2mr.py` L81. Per the task protocol, a test gap with
nothing requiring the behaviour is still recorded; its consequence is limited to the test
helper (informational).

## Relation to prior records

- `GRV-181955` (ASK-026509) directly records that `int(balanced)` maps `'0'`/`'1'` to the
  unbalanced/balanced keys and other strings fail in `int()`; it calls this a null result and
  does not consider regression-test coverage.
- `GRV-180027` (ASK-025265) records that `int(balanced)` does not coerce truthy values to 1
  and keygen rejects shape bytes outside 0/1; no test-coverage question.
- `GRV-177882` (required prior list) records the keyword-only signature of `balanced`,
  `depth` and `stateless`; does not examine the value conversion or strings.
- `GRV-172888` records that `self.structure` is stored for inspection only.
- `FND-175607`, `FND-176254` are other P2MR test-gap findings, not about `balanced`.

This record differs from `GRV-181955`/`GRV-180027` by reporting the untested distinction and
naming the wrong replacements that pass every pinned call.

## Script and limits

`check_balanced.py` (python3, no repository import) evaluates the exact expression
`bytes([int(balanced), depth])` for the cases above, parses `p2mr.py` with `ast` to confirm
L81 and the call sites, and greps all pinned `.py` files for `ShrincsKey(`. Output was
captured in the session. No node, functional test or keygen was run; only the expression and
source inspection were checked. Verification stopped at the wrapper expression; no signature
or node consensus path depends on this argument because no pinned caller passes a string.


## Script check_balanced.py

```python
#!/usr/bin/env python3
"""Check int(balanced) conversions and the actual source expression, no repo import."""
import ast, pathlib
PIN = pathlib.Path("pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/test_framework/p2mr.py")
# 1. Literal behaviour of the exact expression bytes([int(balanced), depth])
def structure(balanced, depth=8):
    return bytes([int(balanced), depth])
for v in [False, True, 0, 1, '0', '1', ' 0 ', '00', 'True', 'False', '', '2', 2]:
    try:
        r = structure(v)
        print(f"balanced={v!r:10} -> {r.hex()}")
    except Exception as e:
        print(f"balanced={v!r:10} -> {type(e).__name__}: {e}")
# 2. Show balanced='0' differs from truthiness conversion
print("int('0')=", int('0'), "bool('0')=", bool('0'), "int(bool('0'))=", int(bool('0')))
print("int('1')=", int('1'), "bool('1')=", bool('1'))
# 3. Parse pinned file and confirm source expression and call sites
src = PIN.read_text()
tree = ast.parse(src)
for node in ast.walk(tree):
    if isinstance(node, ast.FunctionDef) and node.name == '__init__':
        print("p2mr.py __init__ lines", node.lineno, "-", node.end_lineno)
    if isinstance(node, ast.Assign) and any(isinstance(t, ast.Attribute) and t.attr == 'structure' for t in node.targets):
        print("structure assign line", node.lineno, ":", ast.unparse(node.value))
# 4. Find all ShrincsKey call sites in pinned py files
root = PIN.parent.parent.parent.parent  # pin root
import re
for p in root.rglob('*.py'):
    txt = p.read_text(errors='replace')
    for i, line in enumerate(txt.splitlines(),1):
        if 'ShrincsKey(' in line:
            print(f"CALL {p.relative_to(root)}:{i}: {line.strip()}")
```
