---
id: FND-330020
type: finding
title: P2MR tests miss trailing 0x51 item; masked annex tag rejects valid leaf-version-0x50 spend
summary: feature_p2mr.py tests non-0x50 control bytes 0xc1/0xc3/0xc5/0xc7 and a two-element one-byte 0x50 rejection at L555, but no pinned witness or vector ends in 0x51. Masking bit 0 in the annex tag check passes every pinned test yet rejects the valid single-leaf [script, 0x51] spend.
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
task: TASK-995953
lease: LSE-378920
finding_type: vector-gap
claim: At shrincsnet/bitcoin-dev d8b78453361927175ce9c3c4465bd9294659f26a, feature_p2mr.py tests non-0x50 trailing control bytes 0xc1/0xc3/0xc5/0xc7 and a two-element one-byte 0x50 rejection at L555, but no pinned test or script vector has a trailing witness item starting 0x51, the control byte for leaf version 0x50. A wrong annex predicate that masks the low bit, (last[0] & 0xfe) == 0x50, passes every pinned test but rejects the valid single-leaf witness [script, 0x51] that doc/p2mr-pqc.md L50-66 accepts in a block as an unknown non-standard leaf version.
targets:
- COD-net-node-p2mr-func-harness
- SPC-net-node-p2mr-spending
claimed_severity: informational
assumptions:
- Source-level exhaustive check only; no node was built or run. Every witness in the functional test is generated from the deterministic cases at feature_p2mr.py L123-185, L313, L468-479 and L552-558; the unit tests only replay the 152 script vectors or call MaySpendP2MREccLeaf, and transaction_tests only checks output type.
- The proposed wrong version applies the mask only to the P2MR annex check at interpreter.cpp L2247 (for example (stack.back()[0] & 0xfe) == ANNEX_TAG). It leaves empty checks, size checks, control checks, sighash and policy unchanged.
- 'Classifying a witness under this masked predicate is identical to the pinned predicate for every last element in the pinned tests: empty, 0x50 (lengths 6 at row 5 and 1 at L555), and control bytes 0xc1, 0xc2, 0xc3, 0xc5, 0xc7 all either remain non-annex or remain annex exactly as before.'
evidence: 'Blob hashes at PIN-R4-net-node (d8b78453361927175ce9c3c4465bd9294659f26a): test/functional/feature_p2mr.py 3e9387acd9aec9119c7053ecd25b466d0b985882; src/script/interpreter.cpp 2f3989308d270872db9e1c869b9084d232eb8925; doc/p2mr-pqc.md 3b020bd70810c933a4b8315e2915e1bd0ffa10ea; src/test/p2mr_tests.cpp ca0e2ed550a0428f227bc8214aacd1a8085b41d5; src/test/data/p2mr_script_vectors.json 4e357b50574dc2e5c053ace195c1c0aa7d616b5c; src/policy/policy.cpp 5b73ce16ea5c0997fbb3f04a478d46bb83a5b9b1. Read feature_p2mr.py L123, L168-185, L313, L468-479, L552-558: the only non-None case.annex is b''\x50annex'' at L313; spend appends it at L182-183; L555 directly sets one witness stack to [b'''', b''\x50''] with expected ERR_MISMATCH. All other cases end in control blocks 0xc1, 0xc2, 0xc3, 0xc5, 0xc7 or empty. Read interpreter.cpp L2242-2267: L2247 strips a last element only when !empty && last[0] == 0x50; L2249 rejects a two-element 0x50 witness with mismatch; L2260-2267 parse an unknown leaf version
  control block. Read doc/p2mr-pqc.md L48-66: witness layout, exact 0x50 annex tag, control block rule, and any leaf version other than 0xc2/0xc4 valid without running script and non-standard. Ran python3 inspect_vectors.py in the work folder: 152 rows; last-element first bytes are empty (1), 0x50 length 6 stack size 4 (1, row 5 ''SHRINCS, with an annex'', last hex 50616e6e6578), 0xc1 (1), 0xc2 (1), 0xc3, 0xc5, and 0xc7 (1); rows 140/141 are accepted undefined leaf versions 0xc0/0xc6 with control bytes 0xc1/0xc7; row 150 is empty control block. Read p2mr_tests.cpp L61-105 (all 152 vectors through VerifyScript with consensus and standard flags) and L289-309 (one-byte ANNEX_TAG appended in a three-element stack for MaySpendP2MREccLeaf only). No pinned witness or vector has last byte 0x51 or any byte 0x00-0x4f. Under (last[0] & 0xfe) == 0x50, 0x50 is annex as before, 0xc1/0xc2/0xc3/0xc5/0xc7 mask to 0xc0/0xc2/0xc2/0xc4/0xc6 and stay non-annex, and empty is skipped, so all existing tests pass;
  for [script, 0x51] L2247 instead returns ERR_WITNESS_PROGRAM_MISMATCH at L2249, whereas L2254-2259 would otherwise pop 0x51 as a valid one-byte control block and accept the single-leaf spend per doc L52-58 and L66.'
finder_confidence: 0.8
prior_art: FND-270997 (required prior) reports a different coverage gap in feature_p2mr.py, node-reported vsize/weight of large-witness spends; this check concerns the consensus annex tag boundary and all P2MR vectors. FND-258141 reports the untested three-element lower bound of the annex check in relay policy (src/policy/policy.cpp L327) and executed a mutation there; it does not test the exact tag byte in the consensus interpreter. GRV-176914 observed that the helper's only annex case is b'\x50annex' and left a non-0x50 trailing item as an open follow-up; this check adds L555's one-byte 0x50 coverage and enumerates all pinned witness last bytes, finding the residual 0x51 gap. FND-199523 records that the annex is committed in sighash and relay-rejected, not the tag-byte test coverage. GRV-176321 examined an empty case.annex, and GRV-106725 examined a one-byte 0x50 annex as a third element; neither covers a trailing 0x51 or a masked annex predicate.
pins:
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 168-185
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L168-L185
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: '313'
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L313
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 468-479
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L468-L479
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 552-558
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L552-L558
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 2242-2267
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L2242-L2267
- pin: PIN-R4-net-node
  path: doc/p2mr-pqc.md
  blob: 3b020bd70810c933a4b8315e2915e1bd0ffa10ea
  lines: 48-66
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L48-L66
- pin: PIN-R4-net-node
  path: src/test/data/p2mr_script_vectors.json
  blob: 4e357b50574dc2e5c053ace195c1c0aa7d616b5c
  lines: 1-1218
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_script_vectors.json#L1-L1218
- pin: PIN-R4-net-node
  path: src/test/p2mr_tests.cpp
  blob: ca0e2ed550a0428f227bc8214aacd1a8085b41d5
  lines: 61-105
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L61-L105
- pin: PIN-R4-net-node
  path: src/test/p2mr_tests.cpp
  blob: ca0e2ed550a0428f227bc8214aacd1a8085b41d5
  lines: 289-309
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L289-L309
links:
- type: about
  target: COD-net-node-p2mr-func-harness
- type: cites
  target: FND-270997
- type: cites
  target: FND-258141
- type: cites
  target: GRV-176914
- type: cites
  target: FND-199523
- type: cites
  target: GRV-176321
- type: cites
  target: GRV-106725
---

# P2MR tests miss trailing 0x51 item; masked annex tag rejects valid leaf-version-0x50 spend

## What the text says

The spending specification says that with three or more elements, if the last starts with 0x50, it is the annex. Otherwise the last is the control block: one byte plus 32m bytes, lowest bit 1, other seven bits the leaf version. Any leaf version other than 0xc2 and 0xc4 is valid but non-standard (lines 48-66).

## The issue

The functional test's only annex starts 0x50 (line 313); other spends end in control bytes 0xc1, 0xc3, 0xc5, 0xc7, or empty. None ends in 0x51, the control byte for leaf version 0x50. A check masking the annex tag's low bit, accepting 0x50 and 0x51 alike, passes every pinned test and all 152 vectors, yet rejects a valid single-leaf witness with control byte 0x51; line 555 tests only the one-byte 0x50 rejection.

## Does it matter

The specification requires that only a last element starting 0x50 is an annex: "If there are three or more and the last one starts with 0x50, it is the annex" (lines 50-51), and a 0x51 first byte is a control block for leaf version 0x50, valid without running the script (lines 52-54, 62-66). A wrong version masking the annex tag's low bit passes every existing test but rejects a valid single-leaf leaf-version-0x50 spend.

## What would fix it

Add a two-element case with a single-leaf tree at leaf version 0x50 and control block 0x51, expecting block acceptance and policy non-standardness, pinning that a trailing 0x51 is the control block.

## Words I introduce

None; witness, annex, control block, leaf version and tree of a single leaf are the document's terms, and tag byte names the first byte of the annex.

# LSE-378920 working notes — TASK-995953 / ASK-031836

## Lead

At baseline R4, target `COD-net-node-p2mr-func-harness`, PIN-R4-net-node = `shrincsnet/bitcoin-dev` at `d8b78453361927175ce9c3c4465bd9294659f26a`:

> Does `P2MRTest.spend` ever test a non-0x50 trailing stack element that must not be parsed as an annex? In `test/functional/feature_p2mr.py` lines 181-183, `P2MRTest.spend` appends `case.annex` only when `case.annex is not None` and passes the same bytes to `Signer`; does `feature_p2mr.py` ever test a trailing witness item whose first byte is not `0x50` or a 1-byte `0x50` annex edge case?

## Answer

- Non-0x50 trailing items **are** tested in the ordinary control-block cases: every annex-less spend ends with a control block whose first byte is `0xc3` (PQC) or `0xc5` (ECC), modified in some cases to `0xc1`, `0xc2`, `0xc7` or empty. Those are non-0x50 trailing witness elements that must not be parsed as an annex.
- The 1-byte `0x50` edge case **is** tested at `feature_p2mr.py` L555: `([b"", b"\x50"], ERR_MISMATCH)`. A 3-element accepted annex in `feature_p2mr.py` is not tested, but `p2mr_tests.cpp` L299-301 appends `{ANNEX_TAG}` (one-byte `0x50`) in a 3-element stack for `MaySpendP2MREccLeaf`, and any wrong predicate restricting the annex to length >= 2 would change the L555 error from mismatch to control-bit/control-size and be caught.
- **Residual untested boundary (finding):** no pinned test or vector has a trailing witness element starting `0x51` (or any other value `0x00`-`0x4f`), which is the control byte for leaf version `0x50`. A wrong annex predicate that masks the low bit, `(last[0] & 0xfe) == 0x50` (e.g. reusing the control-block leaf-version mask), classifies every pinned witness identically to the real predicate and therefore passes every pinned test, but rejects a valid single-leaf witness `[script, 0x51]` accepted by `doc/p2mr-pqc.md` L50-66.

## Pinned files, blobs, lines

- `test/functional/feature_p2mr.py` blob `3e9387acd9aec9119c7053ecd25b466d0b985882`
  - L123 `Case` namedtuple
  - L168-185 `P2MRTest.spend`: L174 signs with `case.annex`; L181 `stack + [script, control]`; L182-183 appends `case.annex` only if not None
  - L313 only non-None annex: `Case("SHRINCS, with an annex", ..., annex=b"\x50annex")`, 4-element witness, 6-byte annex
  - L468-479 undefined leaf versions `0xc0`/`0xc6` (control bytes `0xc1`/`0xc7`) and control-block mutations (`0xc2`, `0xc5`, empty)
  - L552-558 short-witness rejection; L555 includes `[b"", b"\x50"]` expected `ERR_MISMATCH`
- `src/script/interpreter.cpp` blob `2f3989308d270872db9e1c869b9084d232eb8925`
  - L2242-2267 P2MR witness branch
  - L2247 `if (!stack.back().empty() && stack.back()[0] == ANNEX_TAG)`
  - L2249 two-element stack ending `0x50` returns `SCRIPT_ERR_WITNESS_PROGRAM_MISMATCH`
  - L2258-2267 control/script pop, control size/bit checks, leaf version/root check
- `doc/p2mr-pqc.md` blob `3b020bd70810c933a4b8315e2915e1bd0ffa10ea`
  - L48 witness order `<stack> ... <script> <control> [annex]`
  - L50-51 at least 2 elements; if >=3 and last starts `0x50`, it is the annex
  - L52-58 control block `1+32m`, lowest bit 1, other 7 bits leaf version; single-leaf spends valid without running script
  - L62-66 only `0xc2`/`0xc4` have script rules; any other leaf version is valid without running the script and non-standard
- `src/test/data/p2mr_script_vectors.json` blob `4e357b50574dc2e5c053ace195c1c0aa7d616b5c`
- `src/test/p2mr_tests.cpp` blob `ca0e2ed550a0428f227bc8214aacd1a8085b41d5`
  - L61-105 all 152 vectors through `VerifyScript` consensus + standard flags (and ECC-disabled flags)
  - L289-309 `may_spend_ecc_leaf`; L299-301 appends one-byte `{ANNEX_TAG}` to 3-element stack
- `src/script/script.h` blob `08cd18f2a27ea968a9db49b50743c46b74eb5e30`, L56-59 `ANNEX_TAG = 0x50`
- `src/policy/policy.cpp` blob `5b73ce16ea5c0997fbb3f04a478d46bb83a5b9b1`, L321-341 P2MR standardness annex check (exact `== ANNEX_TAG`)

## Enumeration run

Script: `inspect_vectors.py` (uses `test_framework.messages.CTransaction` from the pin).

Output summary (`python3 inspect_vectors.py`):

- 152 rows.
- Last-element `(first byte, length, stack size)` distribution:
  - empty `''`, length 0, size 3: 1 row (row 150, empty control block)
  - `'50'`, length 6, size 4: 1 row (row 5, "SHRINCS, with an annex", last hex `50616e6e6578`)
  - `'c1'`, length 193, size 2: 1 row (row 140, leaf version 0xc0 undefined)
  - `'c2'`, length 161, size 3: 1 row
  - `'c3'` and `'c5'` control blocks in various lengths/sizes (the rest)
  - `'c7'`, length 193, size 2: 1 row (row 141, leaf version 0xc6 undefined)
- No row's last element starts with `0x51`, or any value other than `0x00` (empty), `0x50`, `0xc1`, `0xc2`, `0xc3`, `0xc5`, `0xc7`.
- Row 5 has error `None` / standard_error `None`; rows 140/141 accepted with standard error `Taproot version reserved for soft-fork upgrades`; row 150 rejects with invalid control size.
- Re-computed feature_p2mr.py blob: `3e9387acd9aec9119c7053ecd25b466d0b985882`.

## Wrong-version check

Wrong version: in `src/script/interpreter.cpp` L2247, test the annex tag after masking the low bit (`(stack.back()[0] & 0xfe) == ANNEX_TAG`), as if the control block's leaf-version mask applied to the annex tag.

- Every pinned test witness last byte is one of: empty, `0x50`, `0xc1`, `0xc2`, `0xc3`, `0xc5`, `0xc7`.
- Under the masked predicate:
  - empty is still skipped (`!empty` unchanged);
  - `0x50` still masks to `0x50` and is annex;
  - `0xc1`, `0xc2`, `0xc3`, `0xc5`, `0xc7` mask to `0xc0`, `0xc2`, `0xc2`, `0xc4`, `0xc6` (none `0x50`) and remain non-annex.
- Therefore every witness in `feature_p2mr.py`, `p2mr_tests.cpp` and the 152 vectors takes the same branch as pinned; feature test assertions still pass.
- New behavior: for a valid two-element witness `[script, 0x51]` where the witness program is the Merkle root of a single leaf with leaf version `0x50`, the pinned interpreter does not strip an annex, accepts control byte `0x51` as `1+32*0`, sees an unknown leaf version (`0x50`), and returns success without running the script (`doc/p2mr-pqc.md` L52-58, L62-66). The masked version treats `0x51` as an annex, sees stack size 2, and returns `SCRIPT_ERR_WITNESS_PROGRAM_MISMATCH` at L2249.
- No confirmatory node build/test run was done. The check is a finite source-level classification over all pinned witnesses; every possible last-byte category present in the tests was enumerated, so the masked mutation cannot change any existing test branch.

## Prior records checked

- FND-270997 (required prior): vsize/weight assertions in `feature_p2mr.py`; different coverage gap.
- FND-258141: untested 3-element lower bound in `src/policy/policy.cpp` L327 relay-policy annex check; executed mutation. Different line and requirement (relay policy vs consensus tag byte in `interpreter.cpp` L2247).
- GRV-176914: found only annex case is `b"\x50annex"` and left non-0x50 trailing item as follow-up; did not check L555 one-byte `0x50` or the 152 vectors.
- FND-199523: annex bound in sighash and tested relay reject; not tag-byte coverage.
- GRV-176321: empty `case.annex` witness behavior; not trailing `0x51`.
- GRV-106725: one-byte `0x50` annex as third element is stripped once (null); not `0x51` mask gap.
- Other context records (FND-275118, FND-276305, FND-276436, FND-292767, FND-299299, GRV-176258, GRV-182933, FND-204980, GRV-106654) concern other targets/behaviors and do not report this gap.

## Outcome

Finding, `finding_type: vector-gap`, `claimed_severity: informational`, `confidence: 0.8`. Lead answered: non-0x50 control blocks and the one-byte `0x50` rejection are tested, but the adjacent exact tag boundary `0x51` is not, and a masked annex tag predicate passes the pinned suite while changing a consensus accept decision.

The finding stands because the pinned specification requires the behaviour: `doc/p2mr-pqc.md` lines 50-51 say "If there are three or more and the last one starts with `0x50`, it is the annex", while lines 52-54 and 62-66 make a first byte `0x51` a control block for leaf version `0x50`, valid without running the script and non-standard. The wrong version is the pinned interpreter's annex check at `src/script/interpreter.cpp` L2247 replaced by a low-bit mask (`(last[0] & 0xfe) == 0x50`); it passes every existing test and all 152 vectors but rejects the valid single-leaf witness `[script, 0x51]`. The unsupported no-consequence sentence from the previous answer's severity argument was removed.


## Script inspect_vectors.py

```python
import json, sys, hashlib
from pathlib import Path
pin=Path('pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a')
sys.path.insert(0,str(pin/'test/functional'))
from test_framework.messages import CTransaction
vec=json.loads((pin/'src/test/data/p2mr_script_vectors.json').read_text())
print('rows',len(vec))
from collections import Counter
lasts=Counter(); annex_cases=[]
for i,r in enumerate(vec):
    tx=CTransaction(); tx.deserialize(__import__("io").BytesIO(bytes.fromhex(r["tx"])))
    stacks=[w.scriptWitness.stack for w in tx.wit.vtxinwit]
    st=stacks[0]
    b=st[-1]
    key=(b[:1].hex(), len(b), len(st))
    lasts[key]+=1
    if 'annex' in r['comment'].lower(): annex_cases.append((i,r['comment'],[bytes(x).hex() for x in st]))
print('annex rows:')
for a in annex_cases: print(a)
print('last element (firstbyte,len,stacksize) distribution:')
for k,v in sorted(lasts.items()): print(k,v)
# any stack last first byte != 0x50 and != c2/c3/c4/c5
odd=[]
for i,r in enumerate(vec):
    tx=CTransaction(); tx.deserialize(__import__("io").BytesIO(bytes.fromhex(r["tx"])))
    st=tx.wit.vtxinwit[0].scriptWitness.stack
    b=st[-1]
    if not b or b[0] not in (0x50,0xc2,0xc3,0xc4,0xc5):
        odd.append((i,r['comment'],b[:4].hex(),len(b),len(st)))
print('odd last elements',len(odd))
for x in odd[:20]: print(x)
# metadata: any row whose stack last starts 0x50 and stack size >=3
for i,r in enumerate(vec):
    tx=CTransaction(); tx.deserialize(__import__("io").BytesIO(bytes.fromhex(r["tx"])))
    st=tx.wit.vtxinwit[0].scriptWitness.stack
    if st and st[-1][:1]==b'\x50':
        print('50-last row',i,r['comment'],'size',len(st),'lastlen',len(st[-1]),'error',r.get('error'),'std',r.get('standard_error'))
# hash pin file
p=pin/'test/functional/feature_p2mr.py'
data=p.read_bytes()
print('feature blob', hashlib.sha1(b'blob %d\0'%len(data)+data).hexdigest())
```
