---
id: FND-275644
type: finding
title: P2MR functional tests omit a dropped malformed key, leaving parse-time key validation untested
summary: 'feature_p2mr.py never pushes a key and then drops it without a check: its drop leaves carry no key and its malformed keys all feed a signature opcode. A node validating pushed keys during parsing would reject a dropped malformed key that the node accepts; no test catches this.'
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
task: TASK-981402
lease: LSE-318059
finding_type: vector-gap
claim: 'Under PIN-R4-net-node (shrincsnet/bitcoin-dev d8b78453), no leaf in test/functional/feature_p2mr.py pushes a well-formed or malformed public key that is then discarded without a signature check: the OP_DROP leaves carry no key and every key-bearing leaf feeds OP_CHECKSIG, OP_CHECKSIGVERIFY or OP_CHECKSIGADD. The suite therefore has no test distinguishing lazy key classification in EvalChecksigP2MR from eager parse-time validation: a node validating pushed keys during script decoding would reject a malformed known-type key followed by OP_DROP OP_TRUE while the pinned node accepts it, with every pinned test still passing.'
targets:
- COD-net-node-p2mr-func-setup
- SPC-net-node-p2mr-pqc-leaf
- COD-net-node-p2mr-checksig
claimed_severity: informational
assumptions:
- 'Read at PIN-R4-net-node (shrincsnet/bitcoin-dev commit d8b78453361927175ce9c3c4465bd9294659f26a); git blob oids matched the pins: feature_p2mr.py 3e9387acd9aec9119c7053ecd25b466d0b985882, interpreter.cpp 2f3989308d270872db9e1c869b9084d232eb8925, doc/p2mr-pqc.md 3b020bd70810c933a4b8315e2915e1bd0ffa10ea.'
- Static AST and byte-level census plus source reading only; no upstream node or test code was built or executed.
- An eager parser is taken as a plausible wrong implementation that applies GetP2MRKeyType when a pushed value of a known key type is decoded, using the same error code as EvalChecksigP2MR; this is the failure mode the missing malformed-key-drop leaf would catch.
evidence: 'Read test/functional/feature_p2mr.py lines 200-481 and 535-540, src/script/interpreter.cpp lines 383-455, 502-562, 1178-1215 and 2067-2106, src/script/interpreter.h lines 264-319, and doc/p2mr-pqc.md lines 71-150. Ran own parser check_key_leaves.py (read-only AST parse of feature_p2mr.py): 41 leaves counted (40 in make_tree plus self.single); every leaf expression classified KEY_OR_DATA or DATA_CONST is immediately followed by OP_CHECKSIG, OP_CHECKSIGVERIFY or OP_CHECKSIGADD; UNCONSUMED_KEY_OR_DATA is empty; the five OP_DROP leaves are pqc_drop (OP_DROP OP_TRUE), pqc_push (6000 zero bytes, OP_DROP, OP_TRUE), pqc_long_push (6001 zero bytes, OP_DROP, OP_TRUE), pqc_checkmultisig (OP_0 OP_0 OP_0 OP_CHECKMULTISIG OP_DROP OP_TRUE) and ecc_drop (OP_DROP OP_TRUE). No OP_DROP leaf pushes a 49-, 115- or 147-byte key or a malformed key. The only script= override in make_cases is line 480, which appends OP_1 to pqc_shrincs (a key plus OP_CHECKSIG); p2mr_tripwire_script in test_framework/p2mr.py
  builds CScript([p521_pubkey, OP_CHECKSIG]). No OP_IF, OP_NOTIF, OP_ELSE, OP_ENDIF, OP_SIZE or OP_NIP occurs in feature_p2mr.py. Source trace: GetP2MRKeyType is called only from EvalChecksigP2MR (interpreter.cpp L435), EvalChecksigP2MR only from EvalChecksig (L502-512), and EvalChecksig only from executed OP_CHECKSIG, OP_CHECKSIGVERIFY and OP_CHECKSIGADD (L1184, L1211); EvalScript''s GetOp loop checks only vchPushValue.size() > max_element_size at L559-562, regardless of fExec; ExecuteWitnessScript enforces cleanstack at L2103-2104. Thus a malformed 0x01/0x03/0x07 key followed by OP_DROP OP_TRUE is accepted with no signature opcode executed, while an eager parser calling GetP2MRKeyType at decode time would return SCRIPT_ERR_P2MR_PUBKEY_SIZE. Sizing the gap: the requirement follows from the implementation''s own layering (GetP2MRKeyType only inside EvalChecksigP2MR) and doc/p2mr-pqc.md L90-91 attaches the malformed-key failure to signature checking with or without a signature; no pinned
  text requires validation of dropped bytes. Existing tests that might catch the wrong implementation do not: all malformed-key leaves (L233-242) feed a checksig and already expect SCRIPT_ERR_P2MR_PUBKEY_SIZE, so an eager validator using that error would still pass them; the drop leaves (L243-246, L260) carry only empty items, OP_0 or zero-byte fills (first byte 0x00 is UNKNOWN, not MALFORMED), so none separates eager from lazy validation. The 152 generated vectors in src/test/data/p2mr_script_vectors.json are the make_cases spends over these same leaves and likewise contain no key-then-drop leaf (GRV-168495 and FND-202727).'
finder_confidence: 0.9
prior_art: 'GRV-176047 counted opcodes in feature_p2mr.py make_tree and found OP_CHECKSIGVERIFY only in ecc_2of2; this check extends that leaf census by testing whether each key-bearing leaf feeds a signature opcode and whether each OP_DROP leaf carries a key. GRV-168495 (same area, null result) already observed that neither the 152 vectors nor feature_p2mr.py has a 0xc2 leaf of the form <K> OP_DROP OP_TRUE and that key-type validation does not run when no signature opcode executes; it filed no finding because row 87 (pqc_push) exercises push-drop-true with a 6,000-byte payload and other gaps are recorded. I differ by filing the missing vector: row 87''s payload begins 0x00, so GetP2MRKeyType would return UNKNOWN rather than MALFORMED, and no existing test uses a wrong-size 0x01/0x03/0x07 key in a dropped or unexecuted position. FND-202727 decoded OP_DROP across the same artifacts for a different leaf shape (a data push or salt dropped before a key check) and leaves this key-then-drop case
  unanswered. FND-005967 covers six untested P2MR interpreter rules; none places a malformed key where no signature check executes. GRV-160213 traced <K> OP_DROP OP_TRUE and <K> OP_SIZE OP_NIP in the proposal context, and GRV-144364 confirmed the key parser''s gates and that its only caller is EvalChecksigP2MR; neither records the missing functional test or an eager-validation mutant.'
pins:
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 223-264
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L223-L264
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 243-246
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L243-L246
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 260-266
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L260-L266
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 306-413
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L306-L413
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 470-481
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L470-L481
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 395-455
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L395-L455
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 502-512
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L502-L512
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 559-562
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L559-L562
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 1180-1211
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L1180-L1211
- pin: PIN-R4-net-node
  path: doc/p2mr-pqc.md
  blob: 3b020bd70810c933a4b8315e2915e1bd0ffa10ea
  lines: 77-99
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L77-L99
links:
- type: about
  target: COD-net-node-p2mr-func-setup
- type: cites
  target: GRV-176047
- type: cites
  target: GRV-168495
- type: cites
  target: FND-202727
- type: cites
  target: FND-005967
- type: cites
  target: GRV-160213
- type: cites
  target: GRV-144364
---

# P2MR functional tests omit a dropped malformed key, leaving parse-time key validation untested

## What the text says

test/functional/feature_p2mr.py, lines 223-264, builds the leaves. Every public key in leaf version 0xc2 or 0xc4 goes straight into OP_CHECKSIG, OP_CHECKSIGVERIFY or OP_CHECKSIGADD. The OP_DROP leaves carry no key. The node classifies a key only inside EvalChecksigP2MR, in src/script/interpreter.cpp, lines 395-455, reached only by an executed signature opcode.

## The issue

This concerns test coverage in one implementation, not SHRINCS itself. No leaf pushes a malformed public key and then discards it without a signature check, and no conditional opcode places a key in an unexecuted branch. No test therefore distinguishes lazy classification at the check from eager validation while parsing: a parser validating pushed keys would reject a malformed key followed by OP_DROP and OP_TRUE, while the node accepts it.

## Does it matter

The missing case leaves a consensus-relevant ordering untested. Scripts with branches or dropped data may contain byte strings whose first byte matches a key type; whether such a value invalidates a spend depends on validation occurring only at the check. A refactor moving classification into parsing would change acceptance undetected.

## What would fix it

Add a leaf version 0xc2 functional case and vector whose leaf pushes a malformed type-0x01, type-0x03 or type-0x07 key of the wrong size, then OP_DROP, then OP_TRUE, with an empty initial stack, and expect acceptance. Add a well-formed key variant and an untaken branch variant.

## Words I introduce

lazy key classification: reading and checking a public key only when a signature opcode executes. eager parse-time validation: validating pushed bytes as a public key while decoding the script.

# LSE-318059 / TASK-981402 / ASK-023231 — working notes

## Result

Outcome: **finding** (`vector-gap`, informational), written to `answer.json`.

Question answered: `test/functional/feature_p2mr.py` contains no leaf that pushes a
well-formed or malformed public key and then discards it without a signature
check. Its key-bearing leaves push each key straight into
`OP_CHECKSIG`/`OP_CHECKSIGVERIFY`/`OP_CHECKSIGADD`; the `OP_DROP` leaves carry no
key (empty pushes, `OP_0`, or 6,000/6,001 zero-byte fills). Because key
classification in the pinned node happens only inside `EvalChecksigP2MR`, a leaf
with a malformed known-type key followed by `OP_DROP OP_TRUE` would be accepted,
whereas a node that validated pushed keys while parsing the script would reject
it; no pinned test exercises that difference.

## Pinned identity

- Baseline R4; `PIN-R4-net-node` = `PIN-R4-net-node `
  (commit `d8b78453361927175ce9c3c4465bd9294659f26a`).
- `test/functional/feature_p2mr.py` lines 1-680, blob `3e9387acd9aec9119c7053ecd25b466d0b985882`.
- `src/script/interpreter.cpp` lines 1-2524, blob `2f3989308d270872db9e1c869b9084d232eb8925`.
- `doc/p2mr-pqc.md` lines 1-325, blob `3b020bd70810c933a4b8315e2915e1bd0ffa10ea`.
- `test/functional/test_framework/p2mr.py` lines 1-183, blob `c60c44d37441c2a1f128e05fe415a28bc49f39b3`.
- `src/test/data/p2mr_script_vectors.json` lines 1-1218, blob `4e357b50574dc2e5c053ace195c1c0aa7d616b5c`.

## Leaf census (static, own script)

`check_key_leaves.py` parses the AST of `feature_p2mr.py` without importing or
executing it. Command:

```
python3 check_key_leaves.py \
  PIN-R4-net-node test/functional/feature_p2mr.py
```

Output (`key_leaves.out`):

- `leaf_count 41` (40 leaves in `self.tree` plus `self.single`).
- Every `KEY_OR_DATA` / `DATA_CONST` expression is immediately followed by
  `OP_CHECKSIG`, `OP_CHECKSIGVERIFY` or `OP_CHECKSIGADD`;
  `UNCONSUMED_KEY_OR_DATA []`.
- Key-error leaves lines 233-242 (`pqc_short_hybrid3_key`, `pqc_long_hybrid3_key`,
  `pqc_type4_key`, `pqc_type5_key`, `pqc_type6_key`, `pqc_unknown_key`,
  `pqc_p521_key`, `pqc_short_shrincs_key`, `pqc_long_hybrid_key`, `pqc_empty_key`)
  and ECC error leaves lines 255-259 all feed a signature opcode.
- The five `OP_DROP` leaves:
  - `pqc_drop` L243: `OP_DROP OP_TRUE`.
  - `pqc_push` L244: `bytes(MAX_PQC_SCRIPT_ELEMENT_SIZE) OP_DROP OP_TRUE` (6,000 zero bytes, first byte 0x00).
  - `pqc_long_push` L245: `bytes(MAX_PQC_SCRIPT_ELEMENT_SIZE + 1) OP_DROP OP_TRUE` (6,001 zero bytes).
  - `pqc_checkmultisig` L246: `OP_0 OP_0 OP_0 OP_CHECKMULTISIG OP_DROP OP_TRUE`.
  - `ecc_drop` L260: `OP_DROP OP_TRUE`.
- Only `script=` override in `make_cases`: L480 appends `bytes([OP_1])` to the
  committed `pqc_shrincs` script (`k_shrincs1, OP_CHECKSIG`), not a drop.
- `p2mr_tripwire_script` in `test_framework/p2mr.py` builds
  `CScript([p521_pubkey, OP_CHECKSIG])`.
- No `OP_IF`, `OP_NOTIF`, `OP_ELSE`, `OP_ENDIF`, `OP_SIZE` or `OP_NIP` occurs in
  `feature_p2mr.py`.

Adjacent work: `src/test/data/p2mr_script_vectors.json` is dumped by
`feature_p2mr.py` L535-540 from the same `make_cases` leaf spends; its 152 rows
also contain no key-then-drop leaf (GRV-168495 and FND-202727 decoded all rows).
`src/test/p2mr_tests.cpp` has no `OP_DROP`.

## Interpreter call-site trace (static)

Read `src/script/interpreter.cpp` lines 383-455, 502-562, 1178-1215, 2067-2106
and `src/script/interpreter.h` lines 264-319; `doc/p2mr-pqc.md` lines 71-150.

- `GetP2MRKeyType` (L395-412) returns `KNOWN`, `MALFORMED` (a 0x01/0x03/0x07 key
  of the wrong size), or `UNKNOWN` (other first bytes). Its only call is at L435
  inside `EvalChecksigP2MR` (L414-455).
- `EvalChecksigP2MR` is reached only through `EvalChecksig` (L502-512), called
  from `OP_CHECKSIG`/`OP_CHECKSIGVERIFY` (L1184) and `OP_CHECKSIGADD` (L1211).
- `EvalScript`'s decode loop (L559-562) checks only
  `vchPushValue.size() > max_element_size` (`SCRIPT_ERR_PUSH_SIZE`), independent
  of `fExec`; no key-type check occurs there.
- `ExecuteWitnessScript` checks final cleanstack (L2103) and `CastToBool`
  (L2104); an empty-stack `0xc2` leaf `<malformed key> OP_DROP OP_TRUE` ends with
  `[{0x01}]` and passes.
- `doc/p2mr-pqc.md` L90-91 says a key of type 0x01/0x03/0x07 with another size
  "fails the script, with or without a signature"; the implementation comment
  L416-420 places this in `EvalChecksigP2MR`. Dropped bytes never reach it.

## Why this is a finding rather than null-result / already-reported

The lead's literal first answer is "no leaf does that", and the pinned node's
lazy behaviour is correct. But the draft rule says a missing test case with a
plausible wrong implementation is a reportable vector gap:

- Required behaviour: lazy key classification follows from the implementation's
  own layering (`GetP2MRKeyType` only inside `EvalChecksigP2MR`), and the spec's
  malformed-key failure is stated in the signature-check context. Nothing
  requires validating a pushed value that is never used as a key.
- Existing tests missed: all malformed-key leaves feed a checksig and already
  expect `SCRIPT_ERR_P2MR_PUBKEY_SIZE`, so an eager parser that returns the same
  error would still pass them. `pqc_push` L244 pushes 6,000 zero bytes, whose
  first byte 0x00 is `UNKNOWN`, not `MALFORMED`, so it does not catch an eager
  validator of known-type malformed keys.
- Plausible wrong implementation: calling `GetP2MRKeyType` while decoding a
  pushed value (or pre-validating known-type push operands) instead of only in
  `EvalChecksigP2MR`. It would reject `<malformed 0x01/0x03/0x07 key> OP_DROP
  OP_TRUE` where the pinned node accepts, and all pinned tests still pass.
- Severity: informational (test-coverage gap; no shipped-code defect claimed).

### Prior records and overlap

- `GRV-176047` (required target record): counted opcodes in `make_tree` (only
  `ecc_2of2` uses `OP_CHECKSIGVERIFY`); did not check key-drop shape or validation
  timing. This extends its opcode census.
- `GRV-168495` (same area, null result): already observed that neither the 152
  vectors nor `feature_p2mr.py` has a 0xc2 `<K> OP_DROP OP_TRUE`, and traced that
  key-type validation never runs without a signature opcode. It filed no finding
  because node rules are enforced, row 87 (`pqc_push`) exercises push-drop-true
  with 6,000 zero bytes, and other gaps are recorded. Difference: row 87's first
  byte is 0x00 (`UNKNOWN`), not a malformed known-type key, and no prior finding
  records the missing malformed-key-drop vector or the eager-validation mutant.
- `FND-202727`: audits `OP_DROP` in the same artifacts for the different shape
  "data push/salt dropped before a key check" (salted backup leaf); not a key
  pushed and discarded.
- `FND-005967`: six P2MR interpreter rules untested (minimal `OP_IF`, weight
  budget, etc.); none involves a malformed key dropped or in an untaken branch.
- `GRV-160213`: traces `<K> OP_DROP OP_TRUE` and `<K> OP_SIZE OP_NIP` in the
  Option 2 proposal context; no audit of `feature_p2mr.py` for this gap.
- `GRV-144364`: confirms key parser gates and that `EvalChecksigP2MR` is the only
  caller; this finding records that no test pins that call-site timing.
- `GRV-129159` (external hashstone): analogous null result that no 0xc2 vector
  applies `OP_DROP`/`OP_SIZE` to a 48/66-byte element; different repository and
  target, no key-then-drop case either.

## Verification boundary

Static AST/byte census and source reading only; no upstream node or test code was
built or run. `check_key_leaves.py` is included in the work folder and its name is
recorded in `reusable_parts` implicitly via the answer evidence; no network used.

## Detail moved out of the short answer sections

The first four sections of `answer.json` were shortened to fit the 40-250 word
limit. Their earlier, longer wording is kept here:

> `test/functional/feature_p2mr.py`, lines 223-264, builds the leaves. Every public
> key in leaf version 0xc2 or 0xc4 goes directly into `OP_CHECKSIG`,
> `OP_CHECKSIGVERIFY` or `OP_CHECKSIGADD`. The `OP_DROP` leaves carry no key:
> `pqc_drop` and `ecc_drop` push nothing, `pqc_push` and `pqc_long_push` push zero
> bytes (6,000 or 6,001), and `pqc_checkmultisig` pushes three empty items. The node
> classifies a key only inside `EvalChecksigP2MR` (`src/script/interpreter.cpp`,
> lines 395-455), reached only by an executed signature opcode.
>
> This is about test coverage in one implementation, not about SHRINCS itself. No
> leaf pushes a malformed public key and then discards it without a signature check,
> and no conditional opcode places a key in an unexecuted branch. No test therefore
> distinguishes lazy key classification at the check from eager parse-time
> validation: an implementation validating pushed keys while decoding would reject a
> malformed key followed by `OP_DROP` and `OP_TRUE`, while the node accepts it, and
> every existing test would still pass.
>
> The missing case leaves a consensus-relevant ordering untested. Scripts with
> branches or dropped data may contain byte strings whose first byte matches a key
> type; whether such a value invalidates a spend depends on validation occurring
> only at the check. A refactor moving classification into parsing would change
> acceptance undetected.
>
> Add a leaf version 0xc2 functional case and vector whose leaf pushes a malformed
> type-0x01, type-0x03 or type-0x07 key of the wrong size, then `OP_DROP`, then
> `OP_TRUE`, with an empty initial stack, and expect acceptance. Add a well-formed
> key variant and a branch variant that leaves the malformed key untaken.


## Script check_key_leaves.py

```python
#!/usr/bin/env python3
"""Static recheck of every script leaf in test/functional/feature_p2mr.py.

Usage: python3 check_key_leaves.py /path/to/feature_p2mr.py
Reads only (never imports or executes the repository file), parses the AST, and
prints every leaf from make_tree() (including self.single), the CScript element
list, and whether each pushed data/key expression is immediately followed by a
signature-checking opcode (OP_CHECKSIG, OP_CHECKSIGVERIFY, OP_CHECKSIGADD).
Also prints every `script=` override in make_cases and the Tripwire script.
"""
import ast, os, sys

path = sys.argv[1] if len(sys.argv) > 1 else "pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py"
src = open(path).read()
tree = ast.parse(src)
CHECKS = {"OP_CHECKSIG", "OP_CHECKSIGVERIFY", "OP_CHECKSIGADD"}
OPS = {"OP_0", "OP_1", "OP_2", "OP_TRUE", "OP_DROP", "OP_NOT", "OP_NUMEQUAL",
       "OP_CHECKMULTISIG", "OP_CHECKSIG", "OP_CHECKSIGVERIFY", "OP_CHECKSIGADD"}

def script_items(node):
    """Return source expressions inside CScript([...]) or [expr], else None."""
    if isinstance(node, ast.Call) and getattr(node.func, "id", None) == "CScript":
        if node.args and isinstance(node.args[0], (ast.List, ast.Tuple)):
            return [ast.unparse(e) for e in node.args[0].elts]
        if node.args:
            return [ast.unparse(node.args[0])]
    return None

def classify(expr):
    if expr in CHECKS: return "CHECK"
    if expr in OPS: return "OP"
    if expr.startswith("bytes("): return "ZERO_FILL"
    if expr == "b'P'": return "RAW_SCRIPT"
    if expr.startswith("b\"") or expr.startswith("b'"): return "DATA_CONST"
    return "KEY_OR_DATA"

leaves = []
for fn in ast.walk(tree):
    if isinstance(fn, ast.FunctionDef) and fn.name == "make_tree":
        for stmt in fn.body:
            for node in ast.walk(stmt):
                if isinstance(node, ast.Call) and getattr(node.func, "id", None) == "p2mr_construct":
                    arg = node.args[0]
                    if isinstance(arg, ast.List):
                        for elt in arg.elts:
                            if isinstance(elt, ast.Tuple) and len(elt.elts) == 3:
                                name = ast.literal_eval(elt.elts[0])
                                ver = ast.unparse(elt.elts[2])
                                items = script_items(elt.elts[1])
                                leaves.append((name, ver, items, elt.lineno))

print("leaf_count", len(leaves))
print(f"{'name':32} {'ver':4} {'line':4} items")
unconsumed = []
drop_leaves = []
for name, ver, items, line in leaves:
    classes = [classify(x) for x in items]
    issues = []
    for i, (x, c) in enumerate(zip(items, classes)):
        if c in ("KEY_OR_DATA", "DATA_CONST"):
            nxt = classes[i+1] if i+1 < len(classes) else None
            if nxt != "CHECK":
                issues.append(f"{x}->{items[i+1] if i+1<len(items) else 'END'}")
    if "OP_DROP" in items:
        drop_leaves.append((name, line, items, classes))
    print(f"{name:32} {ver:4} {line:4} {items} classes={classes} issues={issues}")
    if issues:
        unconsumed.append((name, issues))
print("UNCONSUMED_KEY_OR_DATA", unconsumed)
print("DROP_LEAVES")
for row in drop_leaves:
    print(" ", row)

print("--- script=lambda overrides in make_cases ---")
for fn in ast.walk(tree):
    if isinstance(fn, ast.FunctionDef) and fn.name == "make_cases":
        for node in ast.walk(fn):
            if isinstance(node, ast.keyword) and node.arg == "script":
                print("line", node.value.lineno, ast.unparse(node.value))

tp = os.path.join(os.path.dirname(path), "test_framework", "p2mr.py")
if os.path.exists(tp):
    tsrc = open(tp).read()
    tt = ast.parse(tsrc)
    for fn in ast.walk(tt):
        if isinstance(fn, ast.FunctionDef) and fn.name == "p2mr_tripwire_script":
            print("--- p2mr_tripwire_script ---")
            print(ast.get_source_segment(tsrc, fn))
```
