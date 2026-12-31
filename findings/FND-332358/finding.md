---
id: FND-332358
type: finding
title: sign_secp256k1 accepts non-32-byte msg and signs wrong bytes without error
summary: At p2mr.py L105-107, sign_secp256k1 checks nothing; delegated key.py sign_schnorr asserts 32-byte seckey and aux but signs any msg bytes. A 31- or 33-byte sighash returns a 64-byte BIP 340 signature that cannot verify a P2MR spend, contrary to doc/p2mr-pqc.md L118-122 and L284.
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
task: TASK-997054
lease: LSE-381492
finding_type: impl-bug
claim: At PIN-R4-net-node commit d8b78453361927175ce9c3c4465bd9294659f26a, sign_secp256k1 (test/functional/test_framework/p2mr.py L105-107) performs no msg length check, and the imported sign_schnorr (same-commit key.py L267-288) asserts 32-byte seckey and aux lengths but places no length check on msg. A 31- or 33-byte sighash returns a 64-byte BIP 340 signature over those bytes instead of raising, whereas doc/p2mr-pqc.md L105-122 and L284 fix the P2MR secp256k1 signature as BIP 340 over the 32-byte message m.
targets:
- COD-net-node-p2mr-test-keys
claimed_severity: low
severity_argument: 'Low under the row for a deviation with no plausible path to a broken property and for an interface precondition in test-only code. Every pinned caller passes a 32-byte sighash, so no pinned test fails and no consensus or key-secrecy property changes. The consequence is concrete: a direct call with a 31- or 33-byte msg returns a normal 64-byte BIP 340 signature over those bytes instead of raising, and because the node always verifies the secp256k1 part over a 32-byte uint256 sighash (src/script/interpreter.cpp L1946-1965), that signature cannot verify a P2MR spend; a test or vector author can record it before the failure appears.'
assumptions:
- PIN-R4-net-node is shrincsnet/bitcoin-dev at d8b78453361927175ce9c3c4465bd9294659f26a; cited blobs were recomputed with git hash-object and match.
- test/functional/test_framework/key.py is present in the pinned commit tree (blob 796e6e353c16397d2ab41fb5161510278b523c83) but is not listed in the PIN-R4-net-node manifest, so it is cited as same-commit context, not as a pin.
- The failure mode concerns bytes messages; a non-bytes msg with a valid scalar raises TypeError at concatenation, after the length and scalar checks.
evidence: 'Pinned files at d8b78453, blobs recomputed: test/functional/test_framework/p2mr.py c60c44d37441c2a1f128e05fe415a28bc49f39b3 L15-19 (imports sign_schnorr as secp256k1_sign_schnorr), L70-74 (p2mr_sighash returns TaprootSignatureHash), L105-107 (sign_secp256k1 returns the helper result with no length check), L157 and L175 (in-file callers pass sighash), L134-176 (other signing wrappers); doc/p2mr-pqc.md 3b020bd70810c933a4b8315e2915e1bd0ffa10ea L105-122 (m is the BIP 342 signature message; a 0x07 signature is a 64-byte BIP 340 signature of m), L284 (secp256k1 is BIP 340 over the 32-byte message); src/script/interpreter.cpp 2f3989308d270872db9e1c869b9084d232eb8925 L1946-1965 (uint256 sighash; secp256k1 verified over sighash). Same-commit key.py 796e6e353c16397d2ab41fb5161510278b523c83 (unpinned) L267-288: aux None becomes bytes(32) at L270-271, assert_equal(len(key),32) at L273, assert_equal(len(aux),32) at L274, scalar 0 or >=ORDER returns None at L277-278, and msg enters TaggedHash
  at L283 and L287 with no len(msg) check. Own script check_sign_lengths.py imported the pinned test_framework.p2mr read-only and called sign_secp256k1(seckey=(1).to_bytes(32,''big''), msg, aux): seckey lengths 31 and 33 raised AssertionError; aux lengths 0, 31 and 33 raised AssertionError; aux None and 32 zero bytes returned the same signature; msg lengths 0, 31, 32 and 33 each returned 64 bytes with no exception and distinct signatures; a str msg raised TypeError at concatenation. Callers found by grep: p2mr.py L157, L175; feature_p2mr.py L364, L437, L439; contrib/p2mr/gen_hybrid_secp256k1_vectors.py L140, all passing a sighash-derived value.'
finder_confidence: 0.9
prior_art: FND-269932 reports the same missing 32-byte sighash guard in the sibling P2MR helper sign_pqc_shrincs (p2mr.py L134-136) and its review REV-038101 judged it valid informational; this finding extends that check to sign_secp256k1 (L105-107). Four earlier null results on this exact helper - GRV-107070, GRV-172896, GRV-185629 and GRV-184735 - acknowledged that sign_secp256k1 accepts arbitrary-length msg and treated it as harmless or intentional; they answer the factual question but do not report the missing msg-length guard as a defect, and GRV-185629 explicitly records that no P2MR helper asserts len(msg)==32. FND-274659 (required prior) reports a missing P-521 length precondition in the sibling encoder pqc_hybrid_pubkey, and GRV-178941 (required prior) checks whether the 64-byte secp256k1 part is self-verified and concludes it is not, a different property. FND-277083 reports sign_secp256k1 returning None for an invalid key and was refuted as trivial; that is the output check for
  a bad key, not msg length. FND-318011 covers mutation coverage of these helpers, not this precondition. FND-156128 reports missing 32-byte digest checks in the BIP reference implementation at low on a different pin and code.
pins:
- pin: PIN-R4-net-node
  path: test/functional/test_framework/p2mr.py
  blob: c60c44d37441c2a1f128e05fe415a28bc49f39b3
  lines: 105-107
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/test_framework/p2mr.py#L105-L107
- pin: PIN-R4-net-node
  path: test/functional/test_framework/p2mr.py
  blob: c60c44d37441c2a1f128e05fe415a28bc49f39b3
  lines: 70-74
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/test_framework/p2mr.py#L70-L74
- pin: PIN-R4-net-node
  path: test/functional/test_framework/p2mr.py
  blob: c60c44d37441c2a1f128e05fe415a28bc49f39b3
  lines: 134-176
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/test_framework/p2mr.py#L134-L176
- pin: PIN-R4-net-node
  path: doc/p2mr-pqc.md
  blob: 3b020bd70810c933a4b8315e2915e1bd0ffa10ea
  lines: 105-122
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L105-L122
- pin: PIN-R4-net-node
  path: doc/p2mr-pqc.md
  blob: 3b020bd70810c933a4b8315e2915e1bd0ffa10ea
  lines: 275-284
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L275-L284
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 1946-1965
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L1946-L1965
links:
- type: about
  target: COD-net-node-p2mr-test-keys
- type: cites
  target: FND-274659
- type: cites
  target: GRV-178941
- type: cites
  target: FND-269932
- type: cites
  target: GRV-107070
- type: cites
  target: GRV-172896
- type: cites
  target: GRV-185629
- type: cites
  target: GRV-184735
- type: cites
  target: FND-277083
- type: cites
  target: FND-318011
- type: cites
  target: FND-156128
---

# sign_secp256k1 accepts non-32-byte msg and signs wrong bytes without error

## What the text says

doc/p2mr-pqc.md fixes the P2MR signature message m (lines 105-107), calls a type 0x07 secp256k1 part a 64-byte BIP 340 signature of m (lines 118-122), and states secp256k1 is BIP 340 over the 32-byte message (line 284). The node verifies that part over a 32-byte sighash (src/script/interpreter.cpp, lines 1946-1965).

## The issue

This is about the node's P2MR test helper, not SHRINCS itself. In test/functional/test_framework/p2mr.py, lines 105-107, sign_secp256k1 forwards msg with no length check. The called signer asserts 32-byte secret keys and aux values but accepts any msg length: a 31- or 33-byte msg returns a normal 64-byte signature over those bytes instead of raising. Only calls passing a sighash from p2mr_sighash (lines 70-74) supply 32 bytes.

## Does it matter

A caller using a wrong-length sighash gets a well-formed signature over the wrong bytes, not an error. The node always verifies the secp256k1 part over a 32-byte sighash, so the signature cannot verify a P2MR spend and the fault appears only later as a rejected spend or an unverifiable vector. All tree callers supply 32 bytes, and no consensus or key-secrecy property is affected.

## What would fix it

Assert that msg has length 32 in sign_secp256k1, or in the signer it calls, and add a case that a 31- or 33-byte message is rejected.

## Words I introduce

None.

# LSE-381492 / TASK-997054 working notes

Baseline R4, PIN-R4-net-node = shrincsnet/bitcoin-dev at
d8b78453361927175ce9c3c4465bd9294659f26a.

## Lead (data only)

ASK-032760 asks whether `sign_secp256k1` in
`test/functional/test_framework/p2mr.py` lines 105-107 validates 32-byte
`msg`, `seckey` and `aux`, and what happens with a non-32-byte sighash or
a non-32-byte aux value.

## Result

Outcome: finding, informational-to-low assessment set at **low**
(`impl-bug`). The missing check is the `msg` length check; seckey and aux
are checked one level down.

### Pinned text

- `test/functional/test_framework/p2mr.py`, blob
  `c60c44d37441c2a1f128e05fe415a28bc49f39b3`
  - L15-19 imports `ORDER`, `compute_xonly_pubkey`, `sign_schnorr` from
    `.key` (as `secp256k1_sign_schnorr`).
  - L70-74 `p2mr_sighash` returns `TaprootSignatureHash(...)`.
  - L105-107 `sign_secp256k1(seckey, msg, aux=None)` returns
    `secp256k1_sign_schnorr(seckey, msg, aux=aux)` with no checks.
  - L134-176 the signing wrappers pass `sighash` (or `sighash` plus
    signatures) without a length assertion; L157 and L175 call
    `sign_secp256k1` with `sighash`.
- `doc/p2mr-pqc.md`, blob `3b020bd70810c933a4b8315e2915e1bd0ffa10ea`
  - L105-107: the signature message is BIP 342's, called `m`.
  - L118-122: a type 0x07 signature begins with a 64-byte BIP 340
    signature `k` of `m`.
  - L284: `secp256k1 | only as the weakest part of a hybrid key, BIP 340
    over the 32-byte message`.
- `src/script/interpreter.cpp`, blob
  `2f3989308d270872db9e1c869b9084d232eb8925`
  - L1946-1965: `uint256 sighash` from `SignatureHashSchnorr`; the
    secp256k1 part is verified over `sighash` alone.

### Same-commit context (not in the pin manifest)

`test/functional/test_framework/key.py` is present in the pinned commit
tree, blob `796e6e353c16397d2ab41fb5161510278b523c83`, but is not listed
in the PIN-R4-net-node manifest, so it is cited in prose, not as a pin.
Its `sign_schnorr` at L267-288 does:

- L270-271: `aux is None` becomes `bytes(32)`;
- L273: `assert_equal(len(key), 32)` -> `AssertionError` on wrong seckey;
- L274: `assert_equal(len(aux), 32)` -> `AssertionError` on wrong aux;
- L277-278: scalar 0 or `>= ORDER` returns `None`;
- L283 and L287: `msg` enters the nonce and challenge `TaggedHash` with
  no length check.

### Executed check

`check_sign_lengths.py` imports the pinned `test_framework.p2mr`
read-only from the pin directory and calls `sign_secp256k1` with a valid
32-byte secret key (scalar 1). Output:

- seckey len 31 or 33: `AssertionError: not(31 == 32)` / `not(33 == 32)`
- aux len 0, 31 or 33: `AssertionError`; aux None and aux `bytes(32)`
  gave the same signature head `de932f53`
- msg len 0, 31, 32, 33: each returned 64 bytes with no exception, four
  distinct signatures
- `msg` a `str`: `TypeError: can't concat str to bytes`

So: seckey and aux are validated; msg is not. A 31- or 33-byte sighash
yields a well-formed 64-byte signature over the wrong bytes. The node
verifies the secp256k1 part over a 32-byte `uint256` sighash, so that
signature cannot verify a P2MR spend.

### Caller census

`grep -rn sign_secp256k1` over `test/`, `contrib/`, `src/` finds:
`p2mr.py` L157 and L175; `feature_p2mr.py` L364, L437, L439;
`contrib/p2mr/gen_hybrid_secp256k1_vectors.py` L140. Each passes a
sighash-derived value (32 bytes). No pinned caller passes another msg
length.

## Why finding rather than already-reported

Existing records answer the factual question and all call it harmless:

- GRV-107070 (wrong-assumption null): sign_secp256k1 does not enforce
  `len(msg)==32`; sign_schnorr accepts 31/32/33 bytes.
- GRV-172896 (other null): delegates length checks; seckey and aux
  assert 32, msg accepts any length.
- GRV-185629 (other null): does not enforce a 32-byte message; no P2MR
  helper asserts msg length; direct call accepts other lengths.
- GRV-184735 (claim-survived null): check order, msg last.

Their "harmless" judgment is not an answer to what follows: the task
instructions say a null result that concedes an accepted wrong input and
calls it harmless has not answered the lead, and missing checks in code
are defects in that code. The sibling helper `sign_pqc_shrincs` has the
same missing 32-byte sighash guard reported as FND-269932 and reviewed
valid at informational (REV-038101). FND-156128 reports missing 32-byte
digest checks in the BIP reference implementation at low. We therefore
declared the missing msg check here as a low `impl-bug`.

## Prior records read

- Required prior list checked: FND-176254, FND-242509, FND-274659,
  FND-294464, FND-318011, FND-329757, GRV-178941, GRV-184475,
  GRV-185565, GRV-187080, GRV-202821. Cited FND-274659 (sibling missing
  length precondition in `pqc_hybrid_pubkey`) and GRV-178941
  (sign_secp256k1 chains the 64-byte part unchecked, different
  property).
- Same-helper prior: GRV-107070, GRV-172896, GRV-184735, GRV-173587,
  GRV-179617, GRV-185629, FND-277083 (refuted trivial).
- Sibling/nearby: FND-269932 + REV-038101, FND-156128, FND-274659.
- Context records: FND-277083, FND-297869, FND-298613, FND-318011,
  GRV-205607, GRV-205677.
- Also read snippets of GRV-185610, GRV-176874 in checking whether any
  record already reported this missing guard; none does.

## Limits

Static reading plus the standalone runner `check_sign_lengths.py`; no
node was built and no functional test was run. `key.py` is same-commit
context, not a pin-listed path. The finding does not depend on actual
BIP 340 verification of the produced signature: the node's `VerifySchnorr`
over the 32-byte sighash cannot accept a signature computed over a
different byte string except through a hash collision.


## Script check_sign_lengths.py

```python
#!/usr/bin/env python3
"""Exercise pinned p2mr.sign_secp256k1 with non-32-byte seckey/msg/aux.
Reads the same-commit pinned tree only; does not modify it."""
import sys, hashlib
ROOT = "pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a"
sys.path.insert(0, ROOT + "/test/functional")
from test_framework.p2mr import sign_secp256k1

seckey = (1).to_bytes(32, "big")
msg32 = hashlib.sha256(b"probe").digest()

def run(label, **kw):
    try:
        out = sign_secp256k1(kw.get("seckey", seckey), kw.get("msg", msg32), aux=kw.get("aux", None))
        print(f"{label}: returned {type(out).__name__} len={None if out is None else len(out)} head={out[:4].hex() if out else None}")
        return out
    except Exception as e:
        print(f"{label}: raised {type(e).__name__}: {e}")
        return None

print("--- seckey lengths ---")
for n in (31, 32, 33):
    run(f"seckey len {n}", seckey=bytes(range(1, n+1)))
print("--- aux lengths (None means default) ---")
for label, aux in [("aux None", None), ("aux len 0", b""), ("aux len 31", b"\x00"*31), ("aux len 32", b"\x00"*32), ("aux len 33", b"\x00"*33)]:
    run(label, aux=aux)
print("--- msg lengths ---")
sigs = {}
for n in (0, 31, 32, 33):
    sigs[n] = run(f"msg len {n}", msg=bytes([0xAA])*n)
print("32-byte sig == 31-byte sig:", sigs[32] == sigs[31])
print("32-byte sig == 33-byte sig:", sigs[32] == sigs[33])
print("all msg lengths returned 64 bytes:", all(s is not None and len(s)==64 for s in sigs.values()))
try:
    sign_secp256k1(seckey, "not-bytes")
except Exception as e:
    print(f"msg str: raised {type(e).__name__}: {e}")
```
