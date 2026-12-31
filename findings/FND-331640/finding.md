---
id: FND-331640
type: finding
title: make_tree omits a 6001-byte push in an unexecuted OP_IF branch, leaving push-size rule untested
summary: make_tree has no conditional opcode and its only oversized push runs straight-line. An interpreter checking push size only when fExec is true would pass all pinned tests but accept a 6001-byte push in an unexecuted branch.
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
task: TASK-996516
lease: LSE-380667
finding_type: vector-gap
claim: 'At PIN-R4-net-node commit d8b78453361927175ce9c3c4465bd9294659f26a, test/functional/feature_p2mr.py make_tree (L211-266) contains no OP_IF, OP_NOTIF, OP_ELSE or OP_ENDIF; its only oversized inline push is pqc_long_push at L245 (6001 bytes, executed straight-line at L411), and none of the 152 p2mr_script_vectors.json rows has a conditional opcode or a 521-byte push. No pinned P2MR test therefore places an oversized push inside an unexecuted branch: an interpreter that checked push size only when fExec is true would pass every pinned test but accept OP_0 OP_IF <6001-byte push> OP_ENDIF OP_TRUE in a 0xc2 leaf that the pinned interpreter rejects.'
targets:
- COD-net-node-p2mr-func-setup
- COD-net-node-p2mr-func-cases
- SPC-net-node-p2mr-limits
claimed_severity: informational
assumptions:
- PIN-R4-net-node is shrincsnet/bitcoin-dev at d8b78453361927175ce9c3c4465bd9294659f26a; git hash-object matched every cited blob.
- doc/p2mr-pqc.md L71-75 incorporates BIP 342 tapscript rules for both P2MR leaf versions, including the unconditional push-size check executed at src/script/interpreter.cpp L559-562; the code's own fExec placement at L554 and L592-597 confirms it.
- The relevant P2MR test corpus is test/functional/feature_p2mr.py, src/test/data/p2mr_script_vectors.json, src/test/data/p2mr_hybrid_secp256k1_vectors.json and src/test/p2mr_tests.cpp; static reading and parsing only, no node build or execution.
- The proposed 6001-byte push script contains no OP_SUCCESSx, so the pre-execution OP_SUCCESSx path that precedes EvalScript does not apply.
evidence: 'Verified PIN-R4-net-node blobs with git hash-object: test/functional/feature_p2mr.py 3e9387acd9aec9119c7053ecd25b466d0b985882, src/script/interpreter.cpp 2f3989308d270872db9e1c869b9084d232eb8925, doc/p2mr-pqc.md 3b020bd70810c933a4b8315e2915e1bd0ffa10ea, src/test/data/p2mr_script_vectors.json 4e357b50574dc2e5c053ace195c1c0aa7d616b5c, src/test/p2mr_tests.cpp ca0e2ed550a0428f227bc8214aacd1a8085b41d5, test/functional/test_framework/p2mr.py c60c44d37441c2a1f128e05fe415a28bc49f39b3. feature_p2mr.py L54-71 imports no OP_IF/OP_NOTIF/OP_ELSE/OP_ENDIF; make_tree L211-266 has 40 tree leaves plus self.single; L244 pqc_push = CScript([bytes(MAX_PQC_SCRIPT_ELEMENT_SIZE), OP_DROP, OP_TRUE]); L245 pqc_long_push = CScript([bytes(MAX_PQC_SCRIPT_ELEMENT_SIZE + 1), OP_DROP, OP_TRUE]) (6001 bytes); L411 Case("push of 6001 bytes", "pqc_long_push", lambda s: [], ERR_PUSH_SIZE) executes it straight-line. Own script verify_cov.py (python3 -I) reported 0 occurrences of OP_IF, OP_NOTIF, OP_ELSE, OP_ENDIF,
  OP_IFDUP, OP_VERIF or OP_VERNOTIF in feature_p2mr.py, 0 conditional names in its AST, and 0 conditional opcodes across all 152 rows of p2mr_script_vectors.json. Its vector census found rows 87 (L699) and 88 (L707) as the only 6000/6001-byte inline pushes (OP_PUSHDATA2, 0x4d), both in straight-line 0xc2 scripts; no 521-byte inline push exists, and the largest 0xc4 inline push is 99 bytes at row 128. p2mr_tests.cpp L61-104 replays the vector file and adds no conditional script. doc/p2mr-pqc.md L71-75 says both leaf versions are BIP 342 tapscript and L138-140 allows 6000-byte pushes in 0xc2. src/script/interpreter.cpp L377-380 makes P2MR_PQC/P2MR_ECC tapscript-like; L383-386 sets 6000 for P2MR_PQC and 520 otherwise; L547 sets max_element_size; L554 computes fExec; L559-562 rejects vchPushValue.size() > max_element_size; L592-597 dispatches only when fExec is true (or opcode is OP_IF..OP_ENDIF). Commands run: git hash-object on each pinned file; python3 -I verify_cov.py.'
finder_confidence: 0.93
prior_art: 'GRV-180799 (R4, same target) is the prior null result that directly records the omission: its title says make_tree places the 6001-byte push and OP_CHECKMULTISIG only on the executed path and no leaf wraps either in OP_0 OP_IF ... OP_ENDIF, and it answered claim-survived with the untested branch behaviour called harmless. I differ by filing the missing vector as an informational vector-gap: the pinned text requires BIP 342 tapscript enforcement (doc/p2mr-pqc.md L71-75, L138-140), and a plausible wrong version gating src/script/interpreter.cpp L561-562 on fExec passes every pinned test while accepting a 0xc2 script OP_0 OP_IF <6001-byte push> OP_ENDIF OP_TRUE that the pinned code rejects. GRV-177111 (null result, content census of the 6000/6001 pushes) and GRV-178761 (null result, zero conditional opcodes and untaken-branch hybrid-signature CLEANSTACK) state related facts but leave this push-size gap unfiled; GRV-176132 reports zero OP_IF/NOTIF and defers to FND-005967, which
  covers minimal OP_IF, not oversized pushes in unexecuted branches. FND-275541 is the same-shape accepted informational finding for OP_CHECKMULTISIG in an unexecuted branch; this check extends that test-gap analysis to the 6001/521-byte push-size rule, which has a different enforcement site and acceptance consequence. FND-031419 reports that bitcoin-dev never tests the 520-byte inline push limit under 0xc4 at all (it also states the largest 0xc4 inline push is 98 bytes, while make_tree''s ecc_99_byte_key and vector row 128 push 99); it does not cover the unexecuted-branch condition. FND-274659 and FND-275644 are adjacent P2MR test-framework/test-coverage records for key encoding and lazy key classification, not push-size enforcement.'
pins:
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 211-266
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L211-L266
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 244-245
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L244-L245
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 408-411
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L408-L411
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 547-562
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L547-L562
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 592-598
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L592-L598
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
  path: src/test/data/p2mr_script_vectors.json
  blob: 4e357b50574dc2e5c053ace195c1c0aa7d616b5c
  lines: 683-716
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_script_vectors.json#L683-L716
- pin: PIN-R4-net-node
  path: src/test/p2mr_tests.cpp
  blob: ca0e2ed550a0428f227bc8214aacd1a8085b41d5
  lines: 61-104
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L61-L104
links:
- type: about
  target: COD-net-node-p2mr-func-setup
- type: cites
  target: GRV-180799
- type: cites
  target: FND-275541
- type: cites
  target: GRV-177111
- type: cites
  target: GRV-178761
- type: cites
  target: GRV-176132
- type: cites
  target: FND-031419
- type: cites
  target: FND-005967
- type: cites
  target: FND-274659
- type: cites
  target: FND-275644
---

# make_tree omits a 6001-byte push in an unexecuted OP_IF branch, leaving push-size rule untested

## What the text says

doc/p2mr-pqc.md, lines 71-75, says both P2MR leaf versions are BIP 342 tapscript, and lines 138-140 allow 6000-byte pushes in leaf version 0xc2. src/script/interpreter.cpp, lines 547 and 559-562, reads each instruction and rejects a push larger than the version's maximum before any opcode executes.

## The issue

This concerns the node's P2MR tests, not SHRINCS itself. make_tree in test/functional/feature_p2mr.py has no OP_IF, OP_NOTIF, OP_ELSE or OP_ENDIF; its only oversized push is pqc_long_push, a 6001-byte push executed straight-line at line 245 and tested at line 411. The 152 script-vector rows also contain no conditional opcode.

## Does it matter

An interpreter that checked push size only when the branch executes would pass every pinned test, including the straight-line 6001-byte case, yet accept a 0xc2 leaf script OP_0 OP_IF <6001-byte push> OP_ENDIF OP_TRUE that the pinned interpreter rejects. The unconditional rule is therefore untested against a plausible regression.

## What would fix it

Add a 0xc2 leaf and matching vector with OP_0 OP_IF <6001-byte push> OP_ENDIF OP_TRUE expecting the push-size error, plus a 6000-byte variant in the same unexecuted branch expecting success, and the 521/520-byte pair for 0xc4.

## Words I introduce

unexecuted branch: a part of the script where fExec is false.

# LSE-380667 / TASK-996516 / ASK-032320 — working notes

## Result

Outcome: **finding** (`vector-gap`, informational).

The lead asks whether `make_tree` omits an oversized 6001-byte push (0xc2 leaf) or
521-byte push (0xc4 leaf) inside an untaken `OP_0 OP_IF ... OP_ENDIF` branch to test
unconditional push-size enforcement. The answer is **yes**: `feature_p2mr.py`
contains no conditional opcodes at all, and its only oversized inline push is the
straight-line `pqc_long_push` leaf at L245, run unconditionally by the case at L411.
No pinned P2MR vector has a conditional opcode either.

This is filed as an informational vector-gap because both required tests hold:
1. The pinned text requires unconditional push-size enforcement: `doc/p2mr-pqc.md`
   L71-75 makes both P2MR leaf versions BIP 342 tapscript, L138-140 sets the 6000-byte
   push limit for 0xc2, and `src/script/interpreter.cpp` L547, L559-562 rejects
   `vchPushValue.size() > max_element_size` before the `fExec` dispatch at L592-597.
2. A plausible wrong version that moves or guards the L561-562 check with `fExec`
   still passes every pinned test (the only 6001-byte push is executed with
   `fExec == true`; no test has a conditional) but accepts the consensus-invalid
   `0xc2` leaf `OP_0 OP_IF <6001-byte push> OP_ENDIF OP_TRUE`, changing an
   accept/reject result.

## Pinned identity (PIN-R4-net-node, shrincsnet/bitcoin-dev d8b78453361927175ce9c3c4465bd9294659f26a)

All blob hashes recomputed with `git hash-object` on `pins/...` and match:

- `test/functional/feature_p2mr.py` blob `3e9387acd9aec9119c7053ecd25b466d0b985882`
- `src/script/interpreter.cpp` blob `2f3989308d270872db9e1c869b9084d232eb8925`
- `doc/p2mr-pqc.md` blob `3b020bd70810c933a4b8315e2915e1bd0ffa10ea`
- `src/test/data/p2mr_script_vectors.json` blob `4e357b50574dc2e5c053ace195c1c0aa7d616b5c`
- `src/test/p2mr_tests.cpp` blob `ca0e2ed550a0428f227bc8214aacd1a8085b41d5`
- `test/functional/test_framework/p2mr.py` blob `c60c44d37441c2a1f128e05fe415a28bc49f39b3`

## Checks made

Own script `verify_cov.py` (standard library, run `python3 -I verify_cov.py`):

- `feature_p2mr.py`: 0 hits for `OP_IF`, `OP_NOTIF`, `OP_ELSE`, `OP_ENDIF`,
  `OP_IFDUP`, `OP_VERIF`, `OP_VERNOTIF`; AST has no conditional names.
- `make_tree` L211-266 has 40 `self.tree` leaves plus `self.single`.
  - L244 `pqc_push`: `CScript([bytes(6000), OP_DROP, OP_TRUE])`, case L410.
  - L245 `pqc_long_push`: `CScript([bytes(6001), OP_DROP, OP_TRUE])`, case L411
    expects `ERR_PUSH_SIZE`. Both are straight-line; `fExec` is true throughout.
- `src/test/data/p2mr_script_vectors.json`: 152 rows, 0 rows with conditional
  opcodes. Only 6000/6001 inline pushes are rows 87 (L699) and 88 (L707), both
  `OP_PUSHDATA2` in straight-line 0xc2 scripts. No 521-byte inline push; largest
  0xc4 inline push is 99 bytes (row 128, `ecc_99_byte_key`).
- `src/test/p2mr_tests.cpp` L61-104 replays the vector file and adds no script with
  conditionals.
- `src/script/interpreter.cpp`: `IsTapscriptLike` L377-380 includes both P2MR
  versions; `MaxScriptElementSize` L383-386 returns 6000 only for P2MR_PQC, else 520;
  `max_element_size` L547; `fExec` L554; push check L559-562 before push/switch;
  `fExec` dispatch L592-597.
- `doc/p2mr-pqc.md` L71-75 (BIP 342 tapscript inheritance), L138-140 (6000-byte
  pushes in 0xc2).

## Relation to prior records

- `GRV-180799` (R4, same target) already records the omission and left it as a
  null result (`claim-survived`). This record differs by filing it as an
  informational vector-gap under the two-part finding test.
- `FND-275541` is the same-shape accepted informational finding for `OP_CHECKMULTISIG`
  in an unexecuted branch; this check extends the analysis to push-size enforcement.
- `GRV-177111` confirms the push check is length-only and runs on every decoded push
  including unexecuted branches; `GRV-178761` confirms zero conditionals in the P2MR
  functional/unit corpus; `GRV-176132` notes zero OP_IF/NOTIF and points to the
  separate minimal-OP_IF finding `FND-005967`.
- `FND-031419` (accepted) covers the missing 0xc4 inline push-limit test at all; note
  its statement that the largest 0xc4 inline push is 98 bytes is off by one:
  `ecc_99_byte_key` (`make_tree`) and vector row 128 push 99 bytes. Not part of this
  finding.

## Limits

Static reading, AST/JSON parsing and source-derived census only; no node build or
execution. The proposed vector was not built or run. Other functional/unit tests
outside the pinned P2MR corpus were not exhaustively searched.


## Script verify_cov.py

```python
#!/usr/bin/env python3
"""Census of conditional opcodes and oversized inline pushes in PIN-R4-net-node
P2MR tests. Read-only, standard library only."""
import ast, json, re

PIN = "pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a"
FPY = PIN + "/test/functional/feature_p2mr.py"
VEC = PIN + "/src/test/data/p2mr_script_vectors.json"

COND = {0x63: "OP_IF", 0x64: "OP_NOTIF", 0x67: "OP_ELSE", 0x68: "OP_ENDIF",
        0x73: "OP_IFDUP", 0x65: "OP_VERIF", 0x66: "OP_VERNOTIF"}

def varint(b, i):
    x = b[i]; i += 1
    if x < 0xfd: return x, i
    if x == 0xfd: return int.from_bytes(b[i:i+2], "little"), i+2
    if x == 0xfe: return int.from_bytes(b[i:i+4], "little"), i+4
    return int.from_bytes(b[i:i+8], "little"), i+8

def tx_witnesses(hexstr):
    b = bytes.fromhex(hexstr); i = 4
    segwit = b[i:i+2] == b"\x00\x01"
    if segwit: i += 2
    nin, i = varint(b, i)
    for _ in range(nin):
        i += 36
        n, i = varint(b, i); i += n + 4
    nout, i = varint(b, i)
    for _ in range(nout):
        i += 8
        n, i = varint(b, i); i += n
    wits = []
    if segwit:
        for _ in range(nin):
            nw, i = varint(b, i)
            st = []
            for _ in range(nw):
                n, i = varint(b, i)
                st.append(b[i:i+n]); i += n
            wits.append(st)
    return wits

def ops(script):
    """Yield (opcode, push_len, push_bytes). Handles push opcodes."""
    i, n = 0, len(script)
    while i < n:
        op = script[i]; i += 1
        if 0 < op <= 0x4b:
            d = script[i:i+op]; i += op
            yield op, op, d
        elif op == 0x4c:
            L = script[i]; i += 1; d = script[i:i+L]; i += L
            yield op, L, d
        elif op == 0x4d:
            L = int.from_bytes(script[i:i+2], "little"); i += 2; d = script[i:i+L]; i += L
            yield op, L, d
        elif op == 0x4e:
            L = int.from_bytes(script[i:i+4], "little"); i += 4; d = script[i:i+L]; i += L
            yield op, L, d
        else:
            yield op, 0, b""

src = open(FPY).read()
print("== feature_p2mr.py source tokens")
for tok in ("OP_IF", "OP_NOTIF", "OP_ELSE", "OP_ENDIF", "OP_IFDUP", "OP_VERIF", "OP_VERNOTIF"):
    hits = [i for i, l in enumerate(src.splitlines(), 1)
            if re.search(r"\b" + tok + r"\b", l)]
    print(f"  {tok}: {len(hits)} hits {hits}")
print("  pqc_long_push line:",
      [i for i, l in enumerate(src.splitlines(), 1) if "pqc_long_push" in l][:3])
print("  pqc_push line:",
      [i for i, l in enumerate(src.splitlines(), 1) if '"pqc_push"' in l][:3])
print("  MAX_PQC_SCRIPT_ELEMENT_SIZE in L244-245:")
for i in (244, 245):
    print(f"    L{i}: {src.splitlines()[i-1].strip()}")

# AST: list leaves in make_tree self.tree = p2mr_construct([...])
tree = ast.parse(src)
leaves = []
for node in ast.walk(tree):
    if isinstance(node, ast.Call) and isinstance(node.func, ast.Name) and node.func.id == "p2mr_construct":
        arg = node.args[0]
        if isinstance(arg, ast.List):
            for elt in arg.elts:
                if isinstance(elt, ast.Tuple) and len(elt.elts) >= 3:
                    name = elt.elts[0].value if isinstance(elt.elts[0], ast.Constant) else "?"
                    lv = elt.elts[2]
                    lv = lv.id if isinstance(lv, ast.Name) else getattr(lv, "value", "?")
                    leaves.append((name, lv, elt.lineno))
print(f"== make_tree p2mr_construct tuples: {len(leaves)}")
for name, lv, line in leaves:
    if name in ("pqc_long_push", "pqc_push", "pqc_drop", "ecc_drop"):
        print(f"  {name} L{line} leafver={lv}")
# Any OP_IF-like token anywhere in AST leaves?
cond_names = {"OP_IF", "OP_NOTIF", "OP_ELSE", "OP_ENDIF", "OP_IFDUP", "OP_VERIF", "OP_VERNOTIF"}
found = sorted({n.id for n in ast.walk(tree) if isinstance(n, ast.Name) and n.id in cond_names})
print("  conditional names in AST:", found)

# vectors
rows = json.load(open(VEC))
print(f"\n== p2mr_script_vectors.json rows: {len(rows)}")
cond_rows = []; large = []; max_push = {}
for idx, row in enumerate(rows):
    for st in tx_witnesses(row["tx"]):
        s = list(st)
        if len(s) >= 2 and s[-1][:1] == b"\x50":
            s = s[:-1]
        if len(s) < 2: continue
        script, control = s[-2], s[-1]
        lv = control[0] & 0xfe if control else None
        seen_cond = []
        for op, plen, pdata in ops(script):
            if op in COND:
                seen_cond.append((hex(op), COND[op]))
            if op <= 0x4e and plen > 0:
                if lv not in max_push or plen > max_push[lv][0]:
                    max_push[lv] = (plen, idx, row.get("comment"))
                if plen in (521, 6000, 6001):
                    large.append((idx, lv, plen, hex(op), row.get("comment"), script.hex()[:40]))
        if seen_cond:
            cond_rows.append((idx, lv, seen_cond, row.get("comment")))
print("  rows with conditional opcodes:", len(cond_rows), cond_rows[:5])
print("  max inline push per leaf version:", {("none" if k is None else hex(k)): v for k, v in sorted(max_push.items(), key=lambda x: (x[0] is None, x[0] or 0))})
print("  rows with 521/6000/6001-byte inline push:", large)
```
