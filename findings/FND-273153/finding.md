---
id: FND-273153
type: finding
title: No unknown key type in either P2MR leaf is spent through OP_NOT
summary: Neither P2MR leaf has an unknown key type under OP_NOT in feature_p2mr.py or p2mr_script_vectors.json; ECC unknown-size cases always use a non-empty signature, so the empty-signature false result and its OP_NOT inversion are unpinned.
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
task: TASK-979861
lease: LSE-315160
finding_type: vector-gap
claim: 'At PIN-R4-net-node commit d8b78453361927175ce9c3c4465bd9294659f26a, test/functional/feature_p2mr.py defines no leaf with an unknown public key type followed by OP_NOT: all unknown PQC key leaves and all unknown ECC size leaves end in OP_CHECKSIG (lines 235-238, 387-389, 397-398, 454-455, 459-460), while every OP_NOT leaf uses a known key, a wrong-size known key or an empty key (lines 228-242, 250-259). The 152 script vectors repeat this: none of the nine unknown-key rows uses OP_NOT, and the four ECC unknown-size rows (indices 127, 128, 132, 133, lines 1018-1073) all use a non-empty one-byte signature, so neither the empty-signature false result for an ECC unknown key nor the OP_NOT inversion for either leaf is pinned.'
targets:
- COD-net-node-p2mr-func-cases
- COD-net-node-p2mr-script-vectors
- COD-net-node-p2mr-checksig
claimed_severity: informational
assumptions:
- PIN-R4-net-node is shrincsnet/bitcoin-dev at d8b78453361927175ce9c3c4465bd9294659f26a; git hash-object recomputed feature_p2mr.py 3e9387ac, p2mr_script_vectors.json 4e357b50, interpreter.cpp 2f398930, doc/p2mr-pqc.md 3b020bd7, p2mr_hybrid_secp256k1_vectors.json 8edc9662 and p2mr_tests.cpp ca0e2ed5.
- 'The test surface is the full pinned P2MR test set: feature_p2mr.py, test_framework/p2mr.py, p2mr_script_vectors.json, p2mr_hybrid_secp256k1_vectors.json, p2mr_tests.cpp and the fuzz target.'
- 'Unknown key type means what GetP2MRKeyType returns UNKNOWN for: in a 0xc2 leaf any non-empty key whose first byte is not 0x01, 0x03 or 0x07; in a 0xc4 leaf any non-empty key whose size is not 66 or 98 bytes.'
- Static reading plus my own Python witness parser; nothing in the node repository was compiled or executed under this lease.
evidence: 'Static inspection and an own-Python census of all 152 rows of src/test/data/p2mr_script_vectors.json; blobs checked with git hash-object. (1) Specification: doc/p2mr-pqc.md L92-99 says every other type is an unknown public key type, as in BIP 342, a check with a non-empty signature succeeds, and an empty signature makes the check false. (2) Code: interpreter.cpp L422 sets success = !sig.empty(); L443-452 for UNKNOWN checks DISCOURAGE_UPGRADABLE_PUBKEYTYPE and returns true without modifying success; L1183-1187 shows OP_CHECKSIG pushing vchTrue/vchFalse from fSuccess; L1037-1051 is OP_NOT. So under OP_NOT an unknown key with a non-empty signature becomes false (EVAL_FALSE) and with an empty signature becomes true (valid). (3) Functional leaves: feature_p2mr.py L228-242 and L250-259 define 14 OP_NOT leaves: pqc_not (49-byte 0x01), pqc_hybrid3_not (147-byte 0x07), pqc_short_hybrid3_key/pqc_long_hybrid3_key (MALFORMED 0x07 sizes), pqc_short_shrincs_key (MALFORMED 0x01 size), pqc_long_hybrid_key
  (MALFORMED 0x03 size), pqc_empty_key (empty key), ecc_not (66-byte ECC), ecc_hybrid_not (98-byte ECC), ecc_empty_key (empty key). None is UNKNOWN. Unknown-key leaves at L235-238 (types 0x04, 0x05, 0x06, 0x02), L239/L401-402 (bare P-521 key; currently ERR_PUBKEY_SIZE), and ECC sizes at L255-258 (97, 99, 32-byte, 49-byte SHRINCS key) all end in plain OP_CHECKSIG. Their cases at L387-389, L397-398, L454-455, L459-460 all use plain OP_CHECKSIG; L398 is the only unknown-key case with an empty signature and it is in the PQC leaf, expecting ERR_EVAL_FALSE. The four ECC unknown-size cases all use a one-byte non-empty signature. (4) Vector census (check_not_keys.py): parsing witness stacks and disassembling each leaf script finds 14 OP_NOT rows, all with KNOWN, MALFORMED or EMPTY keys, none UNKNOWN; the nine genuine unknown-key rows are indices 70, 71, 72, 78, 79 (PQC) and 127, 128, 132, 133 (ECC), all plain OP_CHECKSIG; the only empty-signature unknown row is index 79 (PQC, EVAL_FALSE), and the
  four ECC rows all carry a one-byte signature. (5) p2mr_tests.cpp L59-104 replays the same JSON under consensus and standard flags; p2mr_hybrid_secp256k1_vectors.json has 8 rows, all known 0x07 or 98-byte keys. No OP_CHECKSIGADD case uses an unknown key type either. (6) Existing tests examined and why they miss the case: L329-331, L379, L449, L457 pin OP_NOT on known empty/valid/invalid signatures; L387-389 and L397 pin unknown non-empty success; L398 pins only the terminal EVAL_FALSE of an empty signature on an unknown PQC key, which also matches an implementation that aborts from EvalChecksig with that error instead of continuing. The wrong versions that survive all pinned tests are (a) an always-true unknown-size ECC branch (all four ECC unknown vectors are non-empty) and (b) aborting an empty unknown-key signature with the expected false-result error text before OP_NOT, while still checking the discourage flag first; both are caught by an unknown-key OP_NOT row with an empty signature
  expecting success and a non-empty signature expecting EVAL_FALSE. By contrast, always-true on PQC unknown keys is already caught by L398. Commands: python3 check_not_keys.py; git hash-object on the six pinned files.'
finder_confidence: 0.94
prior_art: 'FND-175607 and FND-177662 both inspect the unknown PQC key cases in feature_p2mr.py: FND-175607 shows the L401-402 conditional never builds the 0x00 UNKNOWN arm, and FND-177662 shows the separate 0x00-leading key case is unasserted. Neither checks whether any unknown key type is placed under OP_NOT, nor the ECC unknown-size cases at L454-460, so both leave this question open. FND-054465 inventories the 14 OP_NOT rows and covers known 0x01/0x03/0x07/0xc4 failing signatures under OP_NOT; it does not mention unknown key types. GRV-009666 is a R1 null result noting that the empty-signature unknown-key vector uses bare OP_CHECKSIG; it did not inspect feature_p2mr.py or the ECC leaf and treated the point as harmless rather than recording the missing OP_NOT/empty-signature ECC coverage. This check adds the full 152-row witness census, the functional matrix''s OP_NOT leaves, the absence of any empty-signature ECC unknown-size case, and the concrete surviving wrong implementations. GRV-113119
  concerns hash-type mutation in the same signer matrix, not key-type coverage; FND-176254/FND-176403/FND-269932 concern off-curve P-521 keys, depth-1 trees and sighash length respectively.'
pins:
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 228-259
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L228-L259
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 387-402
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L387-L402
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 454-460
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L454-L460
- pin: PIN-R4-net-node
  path: src/test/data/p2mr_script_vectors.json
  blob: 4e357b50574dc2e5c053ace195c1c0aa7d616b5c
  lines: 163-185
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_script_vectors.json#L163-L185
- pin: PIN-R4-net-node
  path: src/test/data/p2mr_script_vectors.json
  blob: 4e357b50574dc2e5c053ace195c1c0aa7d616b5c
  lines: 626-641
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_script_vectors.json#L626-L641
- pin: PIN-R4-net-node
  path: src/test/data/p2mr_script_vectors.json
  blob: 4e357b50574dc2e5c053ace195c1c0aa7d616b5c
  lines: 1018-1073
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_script_vectors.json#L1018-L1073
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 414-455
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L414-L455
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 1037-1051
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L1037-L1051
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 1183-1192
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L1183-L1192
- pin: PIN-R4-net-node
  path: doc/p2mr-pqc.md
  blob: 3b020bd70810c933a4b8315e2915e1bd0ffa10ea
  lines: 90-99
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L90-L99
- pin: PIN-R4-net-node
  path: src/test/p2mr_tests.cpp
  blob: ca0e2ed550a0428f227bc8214aacd1a8085b41d5
  lines: 59-104
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L59-L104
links:
- type: about
  target: COD-net-node-p2mr-func-cases
- type: cites
  target: FND-175607
- type: cites
  target: FND-177662
- type: cites
  target: FND-054465
- type: cites
  target: GRV-009666
- type: cites
  target: GRV-113119
- type: cites
  target: FND-176254
- type: cites
  target: FND-176403
- type: cites
  target: FND-269932
---

# No unknown key type in either P2MR leaf is spent through OP_NOT

## What the text says

The node document says every other key type is an unknown public key type, as in BIP 342: a non-empty signature succeeds and an empty signature makes the check false (doc/p2mr-pqc.md, lines 92-99). The interpreter sets the check result from whether the signature is non-empty, leaves it unchanged for an unknown type, and lets the script continue (src/script/interpreter.cpp, lines 422 and 443-452).

## The issue

These are node P2MR tests, not SHRINCS. The unknown PQC key leaves and unknown ECC size leaves all end in OP_CHECKSIG (test/functional/feature_p2mr.py, lines 235-238, 387-389, 397-398 and 454-460); the OP_NOT leaves use only known keys, wrong-size known keys or an empty key (lines 228-242 and 250-259). No pinned test spends an unknown key type through OP_NOT. All four ECC unknown-size cases use a one-byte signature; the script vectors repeat this (src/test/data/p2mr_script_vectors.json, lines 626-641 and 1018-1073).

## Does it matter

Informational coverage gap; the code matches the document. An implementation that treats an unknown ECC key as always true, or aborts an empty unknown-key signature with the expected false-result error instead of continuing, passes every existing row. An OP_NOT spend catches it: an empty signature must become true and a non-empty one false. For PQC, line 398 already catches always-true.

## What would fix it

Add an unknown-key OP_NOT leaf in each leaf version: an empty-signature case that succeeds, a non-empty case that ends on a false stack without error, and both script vector rows.

## Words I introduce

None.

# Working notes — LSE-315160 (ASK-022261)

Question: Does any unknown public key type case use an `OP_NOT` leaf to test its false result?

Baseline: R4. Pinned node source:
`PIN-R4-net-node `
(commit `d8b78453361927175ce9c3c4465bd9294659f26a`).

## Outcome

Finding, `vector-gap`, informational. No unknown key type sits under `OP_NOT`
in either P2MR leaf in the pinned functional tests or script vectors, and the
ECC leaf never pairs an unknown key size with an empty signature.

## Pin / blob checks

`git hash-object` on the read-only pinned tree:

| path | blob |
|---|---|
| `test/functional/feature_p2mr.py` | `3e9387acd9aec9119c7053ecd25b466d0b985882` |
| `src/test/data/p2mr_script_vectors.json` | `4e357b50574dc2e5c053ace195c1c0aa7d616b5c` |
| `src/script/interpreter.cpp` | `2f3989308d270872db9e1c869b9084d232eb8925` |
| `doc/p2mr-pqc.md` | `3b020bd70810c933a4b8315e2915e1bd0ffa10ea` |
| `src/test/data/p2mr_hybrid_secp256k1_vectors.json` | `8edc966210718e40727c6b632dbd650adea97970` |
| `src/test/p2mr_tests.cpp` | `ca0e2ed550a0428f227bc8214aacd1a8085b41d5` |

## What the specification and code require

`doc/p2mr-pqc.md` L92-99: every type other than the defined ones is an unknown
public key type, as in BIP 342; a non-empty signature succeeds and an empty
signature makes the check false.

`src/script/interpreter.cpp`:
- L388-412: `GetP2MRKeyType` returns KNOWN/MALFORMED/UNKNOWN. For 0xc2:
  types 0x01/0x03/0x07 with sizes 49/115/147; other non-empty first bytes are
  UNKNOWN. For 0xc4: sizes 66/98 are KNOWN; other non-empty sizes are UNKNOWN.
- L422: `success = !sig.empty();` set before key-type dispatch.
- L443-452: UNKNOWN branch checks `SCRIPT_VERIFY_DISCOURAGE_UPGRADABLE_PUBKEYTYPE`
  and returns `true` without changing `success`.
- L1037-1051: `OP_NOT` negates the stack value.
- L1183-1187: `OP_CHECKSIG` pushes true/false from `fSuccess`.

So for an unknown key type, consensus result is `success = !sig.empty()`;
under `OP_NOT`, empty signature -> valid, non-empty -> EVAL_FALSE.

## Functional-test leaf matrix (`test/functional/feature_p2mr.py`)

Unknown-key leaves (all plain `OP_CHECKSIG`, no `OP_NOT`):
- L235 `pqc_type4_key` (`0x04` + rest)
- L236 `pqc_type5_key` (`0x05` + rest)
- L237 `pqc_type6_key` (`0x06` + rest)
- L238 `pqc_unknown_key` (`0x02` + 32 zero bytes)
- L239 `pqc_p521_key` (P-521 first byte is 0 or 1; currently 0x01 -> known-size error)
- L255 `ecc_97_byte_key`
- L256 `ecc_99_byte_key`
- L257 `ecc_unknown_key` (32 bytes)
- L258 `ecc_shrincs_key` (49-byte 0x01 key)

`OP_NOT` leaves:
- L228 `pqc_not` (known 49-byte 0x01 key)
- L231 `pqc_hybrid3_not` (known 147-byte 0x07 key)
- L233 `pqc_short_hybrid3_key` (wrong-size known 0x07)
- L234 `pqc_long_hybrid3_key` (wrong-size known 0x07)
- L240 `pqc_short_shrincs_key` (wrong-size known 0x01)
- L241 `pqc_long_hybrid_key` (wrong-size known 0x03)
- L242 `pqc_empty_key` (empty key)
- L250 `ecc_not` (known 66-byte)
- L253 `ecc_hybrid_not` (known 98-byte)
- L259 `ecc_empty_key` (empty key)

Cases:
- L387-389: type 0x04/0x05/0x06 unknown, one-byte signature, consensus valid,
  nonstandard `NONSTD_PUBKEY`.
- L397: unknown key type, one-byte signature, consensus valid.
- L398: unknown key type, empty signature, consensus EVAL_FALSE, standard
  error NONSTD_PUBKEY.
- L454-455, L459, L460: all four ECC unknown-size/key cases use one-byte
  non-empty signature, consensus valid, nonstandard NONSTD_PUBKEY.
- No ECC case with unknown key and empty signature, in either plain or OP_NOT
  form.

## Vector census (`src/test/data/p2mr_script_vectors.json`)

`check_not_keys.py` (kept in this directory) parses each row's witness stack,
extracts the control-block leaf version, disassembles the leaf script, and
classifies the key by leaf version.

Result: 152 rows total; 14 rows have `OP_NOT`.
Every `OP_NOT` row uses a KNOWN, MALFORMED or EMPTY key. None is UNKNOWN:

| idx | comment | leaf | key class | sig len | expected |
|---:|---|---|---|---:|---|
| 20 | SHRINCS, empty signature, negated | c2 | KNOWN 49 | 0 | ok |
| 21 | SHRINCS, valid signature, negated | c2 | KNOWN 49 | 742 | EVAL_FALSE |
| 22 | SHRINCS, invalid signature, negated | c2 | KNOWN 49 | 758 | Invalid SHRINCS signature |
| 62 | hybrid secp256k1, empty signature, negated | c2 | KNOWN 147 | 0 | ok |
| 64-66 | hybrid key short/long | c2 | MALFORMED | 0/0/5000 | ERR_PUBKEY_SIZE |
| 81-82 | SHRINCS key too short | c2 | MALFORMED | 0/549 | ERR_PUBKEY_SIZE |
| 83 | hybrid key too long | c2 | MALFORMED | 0 | ERR_PUBKEY_SIZE |
| 84 | empty key | c2 | EMPTY | 0 | ERR_EMPTY_PUBKEY |
| 122 | P-521+secp256k1, empty signature, negated | c4 | KNOWN 98 | 0 | ok |
| 130 | P-521, empty signature, negated | c4 | KNOWN 66 | 0 | ok |
| 134 | empty key in ECC leaf | c4 | EMPTY | 0 | ERR_EMPTY_PUBKEY |

Genuine UNKNOWN-key rows: 9 total, all plain `OP_CHECKSIG` and no `OP_NOT`:
- idx 70-72 (types 0x04/0x05/0x06): non-empty sig, consensus ok,
  NONSTD_PUBKEY.
- idx 78-79 (`0x02` + 32 zero): idx 78 non-empty sig ok; idx 79 empty sig
  EVAL_FALSE + NONSTD_PUBKEY.
- idx 127-128 (97/99-byte ECC): non-empty sig, ok + NONSTD_PUBKEY.
- idx 132 (32-byte ECC), 133 (49-byte SHRINCS key in ECC): non-empty sig,
  ok + NONSTD_PUBKEY.

`p2mr_hybrid_secp256k1_vectors.json`: 8 rows, all keys are known 0x07 (147
bytes) or 98-byte ECC keys; no unknown key cases.

`p2mr_tests.cpp` L59-104 replays `p2mr_script_vectors.json` under consensus
and standard flags. No other pinned P2MR test path adds an unknown key under
`OP_NOT`; `OP_CHECKSIGADD` unknown-key cases are also absent from the functional
matrix.

## Two-questions gap analysis

What REQUIRES the behaviour: `doc/p2mr-pqc.md` L92-99 and `interpreter.cpp`
L422/L443-452/L1037-1051. An unknown key with an empty signature leaves the
check false, and `OP_NOT` turns that into a continuing true stack; a non-empty
signature leaves the check true, and `OP_NOT` turns it into EVAL_FALSE.

Which existing tests miss it and what wrong implementation they would catch:
- Existing unknown-key tests use plain `OP_CHECKSIG`. For PQC, L397-398 test
  successful non-empty and terminal EVAL_FALSE empty, so always-true is caught.
  They do not distinguish "continue with false" from "abort script with the
  expected false-result error" under `OP_NOT`.
- For ECC, all four unknown-size tests (L454-455, L459, L460; vectors 127-128,
  132-133) use a non-empty signature. An implementation whose ECC unknown-size
  branch always sets success=true passes all of them. An unknown ECC key with
  empty signature under `OP_NOT` would catch it.
- An implementation that checks `DISCOURAGE_UPGRADABLE_PUBKEYTYPE` first and
  then aborts on an empty unknown signature with the same error text passes
  both consensus and standard expectations for vector 79/L398, but fails an
  unknown-key `OP_NOT` empty-signature spend under consensus flags.

Suggested fix: add an unknown-key `OP_NOT` leaf for each leaf version, with an
empty-signature case expected valid and a non-empty-signature case expected
EVAL_FALSE, plus vector rows for both.

## Prior records checked

- `FND-175607`: dead `self.p521_pubkey1[0] == 0` arm at L401-402; does not
  address `OP_NOT` or ECC unknown sizes.
- `FND-177662`: examines the same dead arm / 0x00-first-byte path.
- `FND-176403`: no depth-1 tree with two distinct leaves shows divergence.
- `FND-176254`, `FND-269932`, `GRV-113119`: off-curve P-521, sighash length,
  hash-type mutation; not key-type/OP_NOT coverage.
- `FND-054465`: inventory of the same 14 `OP_NOT` rows; covers known-key
  failing signatures under `OP_NOT`, not unknown key types.
- `GRV-009666`: R1 null result noting the empty-signature unknown-key vector
  uses bare `OP_CHECKSIG`; no functional-matrix or ECC inspection and treated
  the point as harmless.
- `GRV-000747`: R1 regtest experiments, includes an unknown 0x09 key under
  `OP_NOT` as a direct spend with empty signature valid; not in the pinned R4
  test matrix.
- `GRV-019039`: similar R1/previous run direct-node observation of unknown
  key under `OP_NOT`; not pinned R4 repository coverage.

No node build or execution was performed. Only read-only access to `/data/pins`
and writes under `the work folder`.


## Script check_not_keys.py

```python
import json
p='pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_script_vectors.json'
rows=json.load(open(p))
def rd_compact(b,i):
    x=b[i]
    if x<253: return x,i+1
    if x==253: return int.from_bytes(b[i+1:i+3],'little'),i+3
    if x==254: return int.from_bytes(b[i+1:i+5],'little'),i+5
    return int.from_bytes(b[i+1:i+9],'little'),i+9
def parse_tx(h):
    b=bytes.fromhex(h); i=4
    seg=False
    if b[i]==0 and b[i+1]==1: seg=True; i+=2
    nin,i=rd_compact(b,i)
    for _ in range(nin):
        i+=32+4; sl,i=rd_compact(b,i); i+=sl+4
    nout,i=rd_compact(b,i)
    for _ in range(nout):
        i+=8; sl,i=rd_compact(b,i); i+=sl
    wit=[]
    if seg:
        for _ in range(nin):
            n,i=rd_compact(b,i); items=[]
            for _ in range(n):
                l,i=rd_compact(b,i); items.append(b[i:i+l]); i+=l
            wit.append(items)
    return wit
def parse_ops(s):
    i=0; ops=[]
    while i<len(s):
        op=s[i]; i+=1
        if 1<=op<=75: ops.append(('push',s[i:i+op])); i+=op
        elif op==0x4c:
            n=s[i]; i+=1; ops.append(('push',s[i:i+n])); i+=n
        elif op==0x4d:
            n=int.from_bytes(s[i:i+2],'little'); i+=2; ops.append(('push',s[i:i+n])); i+=n
        elif op==0x4e:
            n=int.from_bytes(s[i:i+4],'little'); i+=4; ops.append(('push',s[i:i+n])); i+=n
        else: ops.append(('op',op))
    return ops
def classify(leafver,key):
    if leafver==0xc2:
        if not key: return 'EMPTY'
        if key[0]==0x01: return 'KNOWN' if len(key)==49 else 'MALFORMED'
        if key[0]==0x03: return 'KNOWN' if len(key)==115 else 'MALFORMED'
        if key[0]==0x07: return 'KNOWN' if len(key)==147 else 'MALFORMED'
        return 'UNKNOWN'
    if leafver==0xc4:
        if not key: return 'EMPTY'
        return 'KNOWN' if len(key) in (66,98) else 'UNKNOWN'
    return 'OTHERLEAF'
notrows=[]; unknown_notrows=[]; unknown_rows=[]
for idx,r in enumerate(rows):
    wit=parse_tx(r['tx'])
    stack=wit[0]
    if stack and len(stack[-1])>0 and stack[-1][0]==0x50:
        stack=stack[:-1]
    ctrl=stack[-1]; script=stack[-2]; args=stack[:-2]
    leafver=(ctrl[0]&0xfe) if ctrl else 0
    ops=parse_ops(script)
    has_not=any(k=='op' and v==0x91 for k,v in ops)
    pushes=[v for k,v in ops if k=='push']
    key=pushes[0] if pushes else b''
    c=classify(leafver,key)
    sig=args[0] if args else b''
    if has_not:
        notrows.append((idx,r['comment'],hex(leafver),c,len(key),len(sig),r['error'],r['standard_error']))
        if c=='UNKNOWN': unknown_notrows.append(idx)
    if c=='UNKNOWN':
        unknown_rows.append((idx,r['comment'],hex(leafver),len(key),has_not,len(sig),r['error']))
print("total rows",len(rows))
print("OP_NOT rows",len(notrows))
for x in notrows: print(x)
print("UNKNOWN rows",len(unknown_rows))
for x in unknown_rows: print(x)
print("UNKNOWN under OP_NOT:",unknown_notrows)
```
