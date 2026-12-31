---
id: "FND-346631"
type: "finding"
title: "No P2MR test pairs an OP_SUCCESSx script with a Merkle branch that fails the root check"
summary: "feature_p2mr.py puts the 0x50 leaf at depth 6 and spends it once, with its correct branch. All ten altered control-block or script cases reveal an OP_CHECKSIG script from depth 5. Code that scanned for OP_SUCCESSx before checking the root would match all 160 P2MR vectors."
authors: [281766453]
agent:
  tool: "claude-code"
  model: "claude-opus-5-6"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents: [{model: "claude-fable-5-2", tool: "claude-code", role: "secondary-review"}]
created: "2026-12-30"
updated: "2026-12-30"
license: "MIT"
baseline: "R4"
task: "TASK-1002572"
lease: "LSE-397259"
subject: "COD-net-node-p2mr-func-setup"
finding_type: "vector-gap"
claim: "At shrincsnet/bitcoin-dev d8b78453361927175ce9c3c4465bd9294659f26a, pqc_op_success is a depth-6 leaf and is spent only with its correct six-hash branch. No case in feature_p2mr.py, no row of the two P2MR vector files and no input in p2mr_tests.cpp combines a script that holds an OP_SUCCESSx with a failing root check. A verifier that scans for OP_SUCCESSx before comparing the root therefore gives the recorded result on all 160 vectors, yet accepts in a block a 0x50 script that the output never committed to, contrary to doc/p2mr-pqc.md L55-60."
targets: ["COD-net-node-p2mr-func-setup"]
claimed_severity: "informational"
severity_argument: "A test-coverage gap only. The pinned node checks the root (interpreter.cpp L2266-2268) before it scans for OP_SUCCESSx (L2071-2087), so no defect in the node is claimed."
assumptions:
  - "Depth is the number of 32-byte hashes in the control block, which is 1 + 32m bytes long."
  - "The coverage statement is about P2MR inputs in the files of PIN-R4-net-node. Test files outside that path list, including the Taproot functional test, were not examined."
  - "The other check order is a hypothetical implementation used to measure what the tests can tell apart. It is not the behaviour of the pinned node."
evidence: "Read the pinned sources, then ran an own Python script (reproduced in the body) that reads the pinned files as data. It derives the leaf depths from the source text, lists every case that alters the control block or script, and replays the 152 + 8 vectors through a model of the checks that precede script execution, once in the pinned order and once with the OP_SUCCESSx scan moved above the root check. Result: 0 disagreements with the recorded results and 0 rows where the two orders differ. Changing one bit of the branch in the OP_SUCCESS row separates them. No node, unit test or functional test was built or run."
finder_confidence: 0.96
prior_art: "GRV-187612 records that 0x50 in a PQC leaf is the only OP_SUCCESS spend; it does not look at failing proofs. FND-333527 (title and summary read) covers the same leaf with 1001 initial witness items, a check that comes after the root check. GRV-208358 gives the depth histogram and covers long paths that are accepted. GRV-208384 covers which error strings the failing cases assert. None of them pairs OP_SUCCESSx with a failing root check. The runner's duplicate_check was not available to this session."
pins:
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "211-264"
    symbol: "make_tree: the 40-leaf tree; pqc_shrincs at L224, pqc_op_success at L247"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L211-L264"
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "407-413"
    symbol: "make_cases: the only case that spends pqc_op_success, with its unaltered control block"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L407-L413"
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "470-481"
    symbol: "make_cases: the ten cases that alter the control block or the script, all through pqc_shrincs"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L470-L481"
  - pin: "PIN-R4-net-node"
    path: "test/functional/test_framework/script.py"
    blob: "4db7bd882bbd698b400f2241ea2a0bcd2a36f683"
    lines: "863-900"
    symbol: "taproot_tree_helper: splits the leaf list at len // 2"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/test_framework/script.py#L863-L900"
  - pin: "PIN-R4-net-node"
    path: "src/test/data/p2mr_script_vectors.json"
    blob: "4e357b50574dc2e5c053ace195c1c0aa7d616b5c"
    lines: "723-727"
    symbol: "row 90, OP_SUCCESS: the only row whose script holds an OP_SUCCESSx"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_script_vectors.json#L723-L727"
  - pin: "PIN-R4-net-node"
    path: "src/test/data/p2mr_script_vectors.json"
    blob: "4e357b50574dc2e5c053ace195c1c0aa7d616b5c"
    lines: "1139-1216"
    symbol: "rows 142-151: the Merkle and control-block failures"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_script_vectors.json#L1139-L1216"
  - pin: "PIN-R4-net-node"
    path: "src/script/interpreter.cpp"
    blob: "2f3989308d270872db9e1c869b9084d232eb8925"
    lines: "2258-2291"
    symbol: "VerifyWitnessProgram, version 2: control block checks, root check, then the leaf version"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L2258-L2291"
  - pin: "PIN-R4-net-node"
    path: "src/script/interpreter.cpp"
    blob: "2f3989308d270872db9e1c869b9084d232eb8925"
    lines: "2067-2091"
    symbol: "ExecuteWitnessScript: the OP_SUCCESSx scan"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L2067-L2091"
  - pin: "PIN-R4-net-node"
    path: "src/test/p2mr_tests.cpp"
    blob: "ca0e2ed550a0428f227bc8214aacd1a8085b41d5"
    lines: "61-105"
    symbol: "script_vectors: replays the 152 rows"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L61-L105"
  - pin: "PIN-R4-net-node"
    path: "doc/p2mr-pqc.md"
    blob: "3b020bd70810c933a4b8315e2915e1bd0ffa10ea"
    lines: "50-75"
    symbol: "Spending: the root rule, then the leaf version rules"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L50-L75"
evidence_receipts:
  - claim: "pqc_op_success is leaf 23 of 40 and lies at depth 6; pqc_shrincs is leaf 0 and lies at depth 5."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Depths come from an own implementation of the len // 2 split applied to the parsed source. For these two leaves the control-block lengths in the vector rows agree; the test itself was not run."
  - claim: "All ten cases that alter the control block or the script spend pqc_shrincs, whose script holds no OP_SUCCESSx."
    pin_index: 2
    method: "runner"
    result: "supports"
    limitations: "Covers Case entries with a control or script argument. The short-witness inputs at L555 were checked by reading only."
  - claim: "Moving the OP_SUCCESSx scan above the root check changes the modelled result of none of the 152 script vectors."
    pin_index: 5
    method: "runner"
    result: "supports"
    limitations: "A Python model of the checks before script execution, not the compiled node. Rows that reach execution are marked as handed on and are not evaluated further."
  - claim: "The pinned node compares the root with the witness program before ExecuteWitnessScript looks for OP_SUCCESSx."
    pin_index: 6
    method: "source"
    result: "supports"
    limitations: "Read from the source; the node was not compiled or run."
links:
  - type: "about"
    target: "COD-net-node-p2mr-func-setup"
  - type: "cites"
    target: "GRV-187612"
    note: "That record shows 0x50 in a PQC leaf is the only OP_SUCCESS spend. This one adds that the spend always carries a correct branch, and what that leaves unobserved."
  - type: "cites"
    target: "FND-333527"
    note: "Same leaf, another missing pairing: 1001 initial witness items. Title and summary read."
  - type: "cites"
    target: "GRV-208358"
    note: "Depth histogram of the same tree (24 leaves at depth 5, 16 at depth 6), derived again here with the same result."
  - type: "cites"
    target: "GRV-208384"
    note: "Shows that failing cases assert a specific error string, so a case added for this gap would tell the two check orders apart."
---

# No P2MR test pairs an OP_SUCCESSx script with a Merkle branch that fails the root check

## What the text says

doc/p2mr-pqc.md, lines 55-60, says the root computed from the script, the leaf version and the branch must equal the witness program. Only then does the script run under the rules of its leaf version, which include `OP_SUCCESSx` (lines 71-75).

## The issue

This is about the P2MR tests in shrincsnet/bitcoin-dev, not about SHRINCS itself. In test/functional/feature_p2mr.py the leaf `pqc_op_success` (line 247) lies at depth six. It is spent once (line 413), with its correct branch. All ten cases that alter the control block or the script (lines 471-480) go through `pqc_shrincs`, at depth five, whose script has no `OP_SUCCESSx`. So no test shows that a wrong branch still fails when the script contains one.

## Does it matter

The node checks the root first, so it is correct here. Another implementation could look for `OP_SUCCESSx` first and still match every P2MR vector. It would then accept, in a block, a one-byte script that the output never committed to, and disagree with the node.

## What would fix it

Add a case that spends `pqc_op_success` with one changed bit in its branch and expects "Witness program hash mismatch" from both the mempool and a block. Then regenerate src/test/data/p2mr_script_vectors.json.

## Words I introduce

- "Root first" and "scan first": the two orders of the root check and the search for `OP_SUCCESSx`. The node is root first.

## Answer to the question

This answers ASK-037132 (question text treated as data).

1. **Is `pqc_op_success` a depth-six leaf?** Yes. It is leaf 23 (counting from 0) of 40. `taproot_tree_helper` (script.py L892-894) splits at `len // 2`: 40, 20, 10, 5, then 2 + 3. In each group of five, the first three leaves end at depth 5 and the last two at depth 6. Leaf 23 is fourth in its group. The control block in vector row 90 confirms it: 193 bytes, or six hashes. `pqc_shrincs` is leaf 0, at depth 5.
2. **Do the failure cases leave this behaviour untested?** Yes. All ten use `pqc_shrincs`.
3. **Is the gap specific to six hashes?** No, and here the question needs a correction. Two existing cases already present a failing six-hash branch: "Merkle branch too long" (L475, row 146) and "control block with a Taproot internal key" (L477, row 148) each add 32 bytes to a five-hash branch. What is missing is the *script*: no failing branch of any length comes with an `OP_SUCCESSx`. Six hashes is simply the correct length for this leaf.

The other P2MR inputs do not fill the gap. The short witnesses in `test_depth_zero` (L555) have fewer than two elements, or two with the last starting with the annex byte, so they fail before a control block is read. The `0x50` there is not a script. The ECC leaf version has no `OP_SUCCESSx` leaf at all.

## Order in the pinned node

In src/script/interpreter.cpp the version 2 branch of `VerifyWitnessProgram` checks, in this order:

| Step | Lines | Error |
|---|---|---|
| Control block size | 2260-2262 | Invalid Taproot control block size |
| Lowest bit of the control byte | 2264 | The lowest bit ... must be set |
| Root equals the witness program | 2265-2268 | Witness program hash mismatch |
| Depth zero, then the leaf version | 2270-2296 | |
| `ExecuteWitnessScript`, which scans for `OP_SUCCESSx` | called at 2283 and 2291; scan at 2071-2087 | none in a block; "OP_SUCCESSx reserved for soft-fork upgrades" in the mempool |

The scan is reached only after the root check has passed, as the document requires.

## What was run

The script below was run with Python 3.13.5 as `python3 -I check_opsuccess_proof.py <pin root>`. It reads the pinned files as data and does not import or run them.

| Check | Expected | Observed |
|---|---|---|
| Depths of the 40 leaves | 24 at depth 5, 16 at depth 6 | same |
| Cases that alter the control block or script | all through `pqc_shrincs` | 10 of 10 |
| Root-first model against the recorded results | 0 disagreements | 0 of 152, 0 of 8 |
| Rows where scan first gives another result | 0 if the gap is real | 0 of 152, 0 of 8 |
| Rows whose script holds an `OP_SUCCESSx` | row 90 only | row 90 only |

Inputs made from row 90 (script `50`, six hashes), as block result / mempool result:

| Input | Root first | Scan first |
|---|---|---|
| Unchanged (control) | valid / OP_SUCCESSx reserved | valid / OP_SUCCESSx reserved |
| One bit of the first hash changed | mismatch / mismatch | **valid** / OP_SUCCESSx reserved |
| One bit of the sixth hash changed | mismatch / mismatch | **valid** / OP_SUCCESSx reserved |
| Last hash removed (five) | mismatch / mismatch | **valid** / OP_SUCCESSx reserved |
| Zero hash added (seven) | mismatch / mismatch | **valid** / OP_SUCCESSx reserved |
| Leaf version 0xc4 claimed | mismatch / mismatch | **valid** / OP_SUCCESSx reserved |
| Script replaced by `51`, same branch (control) | mismatch / mismatch | mismatch / mismatch |
| Lowest bit of the control byte clear (control) | control bit error | control bit error |
| One byte added to the control block (control) | size error | size error |

The `51` control shows that the difference comes from the `OP_SUCCESSx` and not from the branch alone.

A possible case, not run:

```python
Case("OP_SUCCESS, Merkle branch changed", "pqc_op_success", lambda s: [], ERR_MISMATCH, control=lambda c: flip(c, 5)),
```

A scan-first node would fail it on both paths of `check_invalid` (L196-199): the mempool would give a different reason, and the block would be accepted.

## Limits

- Nothing from the repository was compiled or run. The results above come from a model of the checks before script execution, matched against the recorded vector results.
- The model takes its list of `OP_SUCCESSx` values from `is_op_success` in the test framework (script.py L943-944), since src/script/script.cpp is not among the pinned files. It does not model the bad-opcode error for a truncated push, or witnesses with fewer than two elements or an annex as the second of two. No vector needs either.
- A secondary review by another model read the same sources and wrote its own parser for the 160 vectors. It also found row 90 to be the only `OP_SUCCESSx` script, and no failing root check that carries one.
- Signature checks and script execution are outside the model. They cannot affect the comparison, because the two orders differ only when a script holds an `OP_SUCCESSx`.
- The fuzz target `script_interpreter` in src/test/fuzz/script_interpreter.cpp covers `SignatureHash` and `CastToBool`, not witness verification. Test files outside the pinned path list were not examined, so this record makes no statement about Taproot coverage of the same pairing.
- `test_network: none`.

## Script

```python
#!/usr/bin/env python3
"""Clean-room check. Reads pinned files as data; imports and runs nothing from them.
Usage: python3 -I check_opsuccess_proof.py <pin root>"""
import ast, hashlib, json, sys
from collections import Counter
from pathlib import Path

root = Path(sys.argv[1])
FEATURE = "test/functional/feature_p2mr.py"
VEC = "src/test/data/p2mr_script_vectors.json"
HYB = "src/test/data/p2mr_hybrid_secp256k1_vectors.json"
raw = {p: (root / p).read_bytes() for p in (FEATURE, VEC, HYB)}
for p, d in raw.items():
    print("blob", hashlib.sha1(b"blob %d\0" % len(d) + d).hexdigest(), p)

# ---- 1. leaf depths, from the source text ----
tree = ast.parse(raw[FEATURE])
fn = {n.name: n for n in ast.walk(tree) if isinstance(n, ast.FunctionDef)}
call = next(n for n in ast.walk(fn["make_tree"]) if isinstance(n, ast.Call)
            and getattr(n.func, "id", "") == "p2mr_construct")
leaves = [(e.elts[0].value, e.lineno) for e in call.args[0].elts]

def depths(n, d=0):
    return [d] if n == 1 else depths(n // 2, d + 1) + depths(n - n // 2, d + 1)
depth = {name: d for (name, _), d in zip(leaves, depths(len(leaves)))}
print("leaves", len(leaves), "depth histogram", dict(sorted(Counter(depth.values()).items())))
for want in ("pqc_shrincs", "pqc_op_success"):
    i = [n for n, _ in leaves].index(want)
    print(f"  {want}: index {i}, line {leaves[i][1]}, depth {depth[want]}")

# ---- 2. cases that alter the control block or the script ----
print("cases that alter control or script:")
altered, on_success = 0, []
for n in ast.walk(fn["make_cases"]):
    if isinstance(n, ast.Call) and getattr(n.func, "id", "") == "Case":
        kw = {k.arg for k in n.keywords}
        leaf = n.args[1].value
        if kw & {"control", "script"}:
            altered += 1
            print(f"  L{n.lineno} leaf={leaf} depth={depth[leaf]} {n.args[0].value!r}")
        if leaf == "pqc_op_success":
            on_success.append((n.lineno, sorted(kw)))
print("altered total", altered, "| cases on pqc_op_success (line, keywords)", on_success)

# ---- 3. witness model ----
def tagged(tag, m):
    t = hashlib.sha256(tag).digest()
    return hashlib.sha256(t + t + m).digest()
def cs(n):
    return bytes([n]) if n < 253 else b"\xfd" + n.to_bytes(2, "little") if n < 65536 else b"\xfe" + n.to_bytes(4, "little")
def rcs(b, p):
    n = b[p]
    if n < 253: return n, p + 1
    w = {253: 2, 254: 4, 255: 8}[n]
    return int.from_bytes(b[p + 1:p + 1 + w], "little"), p + 1 + w
def witness(tx):
    assert tx[4:6] == b"\0\1"
    p = 6
    n, p = rcs(tx, p); assert n == 1
    l, q = rcs(tx, p + 36); p = q + l + 4
    n, p = rcs(tx, p)
    for _ in range(n):
        l, q = rcs(tx, p + 8); p = q + l
    n, p = rcs(tx, p); st = []
    for _ in range(n):
        l, p = rcs(tx, p); st.append(tx[p:p + l]); p += l
    assert p + 4 == len(tx)
    return st
SUCCESS = {80, 98, *range(126, 130), *range(131, 135), 137, 138, 141, 142, *range(149, 154), *range(187, 255)}
def has_success(s):
    """True if the scan meets an OP_SUCCESSx before a malformed push."""
    p = 0
    while p < len(s):
        op = s[p]; p += 1
        if op in SUCCESS: return True
        if op <= 78:
            w = {76: 1, 77: 2, 78: 4}.get(op, 0)
            if p + w > len(s): return False
            l = int.from_bytes(s[p:p + w], "little") if w else op
            p += w + l
            if p > len(s): return False
    return False
def merkle(control, script):
    k = tagged(b"TapLeaf", bytes([control[0] & 0xfe]) + cs(len(script)) + script)
    for i in range(1, len(control), 32):
        k = tagged(b"TapBranch", b"".join(sorted((k, control[i:i + 32]))))
    return k
OPS, MIS, SIZE, BIT = ("OP_SUCCESSx reserved for soft-fork upgrades", "Witness program hash mismatch",
    "Invalid Taproot control block size", "The lowest bit of the first byte of a P2MR control block must be set")
def model(st, program, *, scan_first, standard):
    """Outcome up to script execution. None = valid; 'EXEC' = handed on, beyond this model.
    scan_first=False follows interpreter.cpp L2260-2291; True moves only the scan above the root check."""
    st = list(st)
    if len(st) >= 3 and st[-1][:1] == b"\x50": st.pop()
    control, script = st.pop(), st.pop()
    if len(control) < 1 or len(control) > 4097 or (len(control) - 1) % 32: return SIZE
    if not control[0] & 1: return BIT
    tapscript_like = control[0] & 0xfe in (0xc2, 0xc4) and len(control) > 1
    hit = tapscript_like and has_success(script)
    if scan_first and hit: return OPS if standard else None
    if merkle(control, script) != program: return MIS
    if hit: return OPS if standard else None
    return "EXEC"

rows = json.loads(raw[VEC])
hyb = json.loads(raw[HYB])["vectors"]
sets = [("script", [(r["comment"], bytes.fromhex(r["tx"]), r["prevout"], r["error"], r["standard_error"]) for r in rows]),
        ("hybrid", [(r["comment"], bytes.fromhex(r["tx"]), r["prevouts"][0], r["error"], r["error"]) for r in hyb])]
PRE = {MIS, SIZE, BIT}
for label, vs in sets:
    differ = wrong = 0; hits = []; roots = Counter(); fails = []
    for i, (c, tx, prev, err, serr) in enumerate(vs):
        prog = bytes.fromhex(prev)[-32:]
        st = witness(tx)
        out = {(sf, sd): model(st, prog, scan_first=sf, standard=sd) for sf in (0, 1) for sd in (0, 1)}
        differ += any(out[0, sd] != out[1, sd] for sd in (0, 1))
        for sd, exp in ((0, err), (1, serr)):
            got = out[0, sd]
            # a pre-execution failure must be predicted, and nothing else may be predicted as one
            wrong += (got != exp) if (got != "EXEC") else (exp in PRE)
        w = st[:-1] if len(st) >= 3 and st[-1][:1] == b"\x50" else st
        n = (len(w[-1]) - 1) // 32 if (len(w[-1]) - 1) % 32 == 0 else None
        if has_success(w[-2]): hits.append((i, c, n, err))
        if out[0, 0] in PRE: fails.append((i, c, n, out[0, 0], has_success(w[-2])))
    print(f"{label} vectors: {len(vs)}; pinned-order model disagreeing with recorded results: {wrong}; "
          f"rows where the two orders differ: {differ}")
    print("  rows whose script holds an OP_SUCCESSx (row, comment, hashes, error):", hits)
    for f in fails: print("  commitment/control failure (row, comment, hashes, error, OP_SUCCESSx in script):", f)

# ---- 4. the missing input, made from the OP_SUCCESS row ----
i, r = next((i, r) for i, r in enumerate(rows) if r["comment"] == "OP_SUCCESS")
st = witness(bytes.fromhex(r["tx"])); prog = bytes.fromhex(r["prevout"])[-32:]
script, control = st
flip = lambda b, p: b[:p] + bytes([b[p] ^ 1]) + b[p + 1:]
print(f"row {i}: script {script.hex()}, control {len(control)} bytes = {(len(control) - 1) // 32} hashes")
drop = witness(bytes.fromhex(next(r for r in rows if r["comment"].startswith("stack element of 6000"))["tx"]))
probes = [("control: unchanged row", [script, control]),
          ("six hashes, first hash changed", [script, flip(control, 5)]),
          ("six hashes, last hash changed", [script, flip(control, 1 + 32 * 5)]),
          ("five hashes, last removed", [script, control[:-32]]),
          ("seven hashes, zero hash added", [script, control + bytes(32)]),
          ("six hashes, leaf version 0xc4 claimed", [script, b"\xc5" + control[1:]]),
          ("control: low bit clear", [script, bytes([control[0] & 0xfe]) + control[1:]]),
          ("control: size not 1 + 32n", [script, control + b"\0"]),
          ("control: script without OP_SUCCESSx (0x51), same path", [b"\x51", control]),
          ("pqc_drop witness with script replaced by 0x50", [drop[0], script, drop[-1]])]
name = lambda x: "valid" if x is None else x
for t, s in probes:
    a = [name(model(s, prog, scan_first=False, standard=x)) for x in (0, 1)]
    b = [name(model(s, prog, scan_first=True, standard=x)) for x in (0, 1)]
    print(f"  {t}\n    root first: block={a[0]} | mempool={a[1]}\n    scan first: block={b[0]} | mempool={b[1]}")
```
