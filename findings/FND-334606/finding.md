---
id: FND-334606
type: finding
title: No test verifies the distinct SHRINCS state counters in the hybrid vectors
summary: The four PQC hybrid rows embed shrincs_state_ctr 0, 1, 2 and 3 and their signatures encode matching leaf heights, but no test reads the field. A generator resetting the counter per row or recording it after signing would still pass every test while misstating or reusing state.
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
task: TASK-997665
lease: LSE-384087
finding_type: vector-gap
claim: At PIN-R4-net-node commit d8b78453361927175ce9c3c4465bd9294659f26a, contrib/p2mr/gen_hybrid_secp256k1_vectors.py writes shrincs_state_ctr for four PQC rows (0, 1, 2, 3) from one ShrincsKey, but src/test/p2mr_tests.cpp hybrid_secp256k1_vectors never reads that field and no other pinned test does. A generator that used a fresh ShrincsKey per vector, or recorded the counter after signing, would pass every existing test while producing duplicate or shifted embedded counters, contrary to bip-XXXX.md lines 314-316 and 2977-2982 and the fixture comment at line 2.
targets:
- COD-net-node-p2mr-func-setup
- COD-net-node-p2mr-hybrid-vector-gen
- COD-net-node-p2mr-hybrid-secp256k1-vectors
claimed_severity: informational
assumptions:
- 'PIN-R4-net-node is shrincsnet/bitcoin-dev at d8b78453361927175ce9c3c4465bd9294659f26a; recomputed git hash-object blobs match: gen_hybrid_secp256k1_vectors.py 792147e870b3af7f5115dedcad5509ed074320a2, p2mr_hybrid_secp256k1_vectors.json 8edc966210718e40727c6b632dbd650adea97970, p2mr_tests.cpp ca0e2ed550a0428f227bc8214aacd1a8085b41d5, test_framework/p2mr.py c60c44d37441c2a1f128e05fe415a28bc49f39b3, shrincs.py 7077d4e78af987a3c97d4c58acf4e73be20c3ff8, doc/p2mr-pqc.md 3b020bd70810c933a4b8315e2915e1bd0ffa10ea.'
- PIN-R4-bip is SHRINCS/bips at 7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de; bip-XXXX.md blob 1269d9fabe800d835f1cec0a09066c6c3a4cb763.
- All four PQC rows in the hybrid vector file were generated through the one ShrincsKey instance at gen_hybrid_secp256k1_vectors.py line 63; the two invalid PQC rows (indices 4 and 5) still call shrincs_key.sign at lines 144-146.
- The observable statement 'signatures use stateful SHRINCS signing at shrincs_state_ctr' in the fixture comment fixes the value of the embedded field to the counter actually passed to shrincs_sign.
- Static reading, grep, and an own Python parser of the committed JSON fixture; no node, unit test or contributor generator was compiled or executed under this lease.
evidence: 'Pinned files read at PIN-R4-net-node d8b78453 and PIN-R4-bip 7bfbd444. (1) Requirement: src/test/data/p2mr_hybrid_secp256k1_vectors.json line 2 states ''Signatures use zero auxiliary randomness and stateful SHRINCS signing at shrincs_state_ctr with an empty context''; the same file publishes one shrincs_seckey and shrincs_structure 0008 for the keys (line 2) and carries shrincs_state_ctr 0, 1, 2, 3 at lines 39, 72, 165 and 198. bip-XXXX.md lines 314-316 say the security of stateful signing requires that a state counter value is never reused under the same key pair, and lines 2979-2982 say the counter increments once for every stateful FXMSS signature created and must never decrement. (2) Generator: contrib/p2mr/gen_hybrid_secp256k1_vectors.py line 63 creates one ShrincsKey(shrincs_seed, depth=8); its chained() records parts[''shrincs_state_ctr''] = shrincs_key.counter at line 145 before calling shrincs_key.sign(parts[''shrincs_msg'']) at line 146; ShrincsKey.sign (test/functional/test_framework/p2mr.py
  L87-95) captures self.counter, increments it, and passes the pre-increment counter to shrincs_sign. All four PQC vectors (indices 0, 1, 4, 5) call chained(), so the counters are 0, 1, 2, 3; the two invalid PQC rows also consume a counter. (3) Existing test: src/test/p2mr_tests.cpp L109-215 hybrid_secp256k1_vectors reads keys.pubkeys, each row''s tx, prevouts, error, leaf_version, witness stack, pubkey, leaf_script, control_block, leaf_hash, merkle_root, script_pubkey, hash_type, key_version, sighash, secp256k1_msg/sig, p521_msg/sig, shrincs_msg/sig, signature and error, and checks shrincs::Verify, chained messages and the signature cache. It never reads shrincs_state_ctr. A git grep for shrincs_state_ctr over the pinned tree finds it only in contrib/p2mr/gen_hybrid_secp256k1_vectors.py (L127, L145, L170) and src/test/data/p2mr_hybrid_secp256k1_vectors.json (L2, L39, L72, L165, L198); no test or other source reads it. (4) Own script check_counters.py read the committed fixture and printed:
  PQC rows [0, 1, 4, 5]; embedded shrincs_state_ctr [0, 1, 2, 3]; all distinct True; contiguous 0..3 True; structure 0008 unbalanced depth 8; row 0 ctr 0 indicator 0xfe expected_height 254 match True; row 1 ctr 1 indicator 0xfd expected 253 match True; row 4 ctr 2 indicator 0xfc expected 252 match True; row 5 ctr 3 indicator 0xfb expected 251 match True; all leaf_index 1, widths 1, sig lengths 548, 564, 580, 596. This uses the signature layout from shrincs.py L1812-1816 (first byte is leaf_height) and the unbalanced leaf selection (ctr < depth -> leaf_index 1, leaf_height 254 - ctr). (5) Wrong versions that pass every existing test: (a) constructing a fresh ShrincsKey in each add()/chained() call, or resetting shrincs_key.counter, makes all four PQC rows write shrincs_state_ctr 0 and sign four different messages at counter 0 with the same WOTS+C leaf; each signature still verifies independently, all row errors are unchanged, shrincs::Verify passes on shrincs_msg, and valid remains 4, so
  p2mr_tests.cpp passes. (b) assigning parts[''shrincs_state_ctr''] = shrincs_key.counter after the sign call writes 1, 2, 3, 4 while the signatures used 0, 1, 2, 3; the field remains distinct, so even a mere distinctness assertion would miss it, and no existing test compares the field with the signature, so p2mr_tests.cpp passes. (6) Doc: doc/p2mr-pqc.md L258-269 describes the hybrid vector file as test vectors for other implementations, including the secret keys and each part of the signature with its message, so a misstated or reused counter affects independent signer reproduction or models forbidden state reuse. Commands run: git hash-object on the cited pinned files; python3 check_counters.py (reads fixture_hybrid.json, a copy of the pinned fixture). No node, unit test, or contributor generator was built or run.'
finder_confidence: 0.88
prior_art: 'GRV-108850 (R4, COD-net-node-p2mr-hybrid-vector-gen) is the closest record: it established that gen_hybrid_secp256k1_vectors.py asserts nothing about nonces, that the four PQC vectors (0, 1, 4, 5) use SHRINCS counters 0-3, and that the committed fixture has four distinct SHRINCS signatures and 8 of 8 distinct secp256k1 and P-521 nonce points; it concluded the generator ''needs none'' and filed no defect. My check confirms its facts (counters 0, 1, 2, 3; all distinct; additionally each matches the leaf height encoded in the row''s shrincs_sig) and differs by finding the absent test assertion a reportable informational vector-gap, by naming two plausible wrong generator versions that pass every existing test, and by checking that p2mr_tests.cpp never reads shrincs_state_ctr. GRV-175343 (R4) verified that shrincs_state_ctr is the pre-increment counter passed to shrincs_sign and its follow-up asked whether the invalid PQC rows advance the counter; it did not report that no test checks
  the field or that a reset would pass. FND-067989 (R4) is prior art on the same harness: its evidence states that shrincs_state_ctr does not appear in p2mr_tests.cpp and the harness never reads it, but its finding concerns missing or spare witness stack elements and it does not examine counter distinctness or generator counter reuse. FND-274811 reports fixed transaction header fields in the same hybrid generator; this check concerns shrincs_state_ctr instead. FND-066839 documents that the signer seed and counter rules are not written down and that the hybrid file documents its seed; it does not address whether the embedded counters are checked. GRV-187592, FND-275541, FND-331078, FND-331574, FND-332418, GRV-186792, GRV-186830, GRV-187134 and GRV-187612 are other coverage records on the functional-test target (hybrid key structures, unexecuted OP_CHECKMULTISIG, OP_SUCCESS size, control-block depth, unknown key type signatures, Tripwire marker and leaf b, shared P-521 key in 2-of-3, and OP_SUCCESS
  opcode values); none examines the hybrid vector state counter.'
pins:
- pin: PIN-R4-net-node
  path: src/test/data/p2mr_hybrid_secp256k1_vectors.json
  blob: 8edc966210718e40727c6b632dbd650adea97970
  lines: 1-269
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_hybrid_secp256k1_vectors.json#L1-L269
- pin: PIN-R4-net-node
  path: contrib/p2mr/gen_hybrid_secp256k1_vectors.py
  blob: 792147e870b3af7f5115dedcad5509ed074320a2
  lines: 60-64
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/contrib/p2mr/gen_hybrid_secp256k1_vectors.py#L60-L64
- pin: PIN-R4-net-node
  path: contrib/p2mr/gen_hybrid_secp256k1_vectors.py
  blob: 792147e870b3af7f5115dedcad5509ed074320a2
  lines: 138-149
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/contrib/p2mr/gen_hybrid_secp256k1_vectors.py#L138-L149
- pin: PIN-R4-net-node
  path: src/test/p2mr_tests.cpp
  blob: ca0e2ed550a0428f227bc8214aacd1a8085b41d5
  lines: 109-215
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L109-L215
- pin: PIN-R4-net-node
  path: test/functional/test_framework/p2mr.py
  blob: c60c44d37441c2a1f128e05fe415a28bc49f39b3
  lines: 77-95
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/test_framework/p2mr.py#L77-L95
- pin: PIN-R4-bip
  path: bip-XXXX.md
  blob: 1269d9fabe800d835f1cec0a09066c6c3a4cb763
  lines: 314-316
  permalink: https://github.com/SHRINCS/bips/blob/7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de/bip-XXXX.md#L314-L316
- pin: PIN-R4-bip
  path: bip-XXXX.md
  blob: 1269d9fabe800d835f1cec0a09066c6c3a4cb763
  lines: 2974-2998
  permalink: https://github.com/SHRINCS/bips/blob/7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de/bip-XXXX.md#L2974-L2998
- pin: PIN-R4-net-node
  path: doc/p2mr-pqc.md
  blob: 3b020bd70810c933a4b8315e2915e1bd0ffa10ea
  lines: 258-269
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L258-L269
- pin: PIN-R4-net-node
  path: test/functional/test_framework/crypto/shrincs.py
  blob: 7077d4e78af987a3c97d4c58acf4e73be20c3ff8
  lines: 1810-1816
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/test_framework/crypto/shrincs.py#L1810-L1816
links:
- type: about
  target: COD-net-node-p2mr-func-setup
- type: cites
  target: GRV-108850
- type: cites
  target: GRV-175343
- type: cites
  target: FND-067989
- type: cites
  target: FND-274811
- type: cites
  target: GRV-187592
- type: cites
  target: FND-275541
- type: cites
  target: FND-331078
- type: cites
  target: FND-331574
- type: cites
  target: FND-332418
- type: cites
  target: GRV-186792
- type: cites
  target: GRV-186830
- type: cites
  target: GRV-187134
- type: cites
  target: GRV-187612
- type: cites
  target: FND-066839
---

# No test verifies the distinct SHRINCS state counters in the hybrid vectors

## What the text says

The published hybrid vector file, src/test/data/p2mr_hybrid_secp256k1_vectors.json, line 2, states that its signatures use stateful SHRINCS signing at shrincs_state_ctr with an empty context, and publishes one shrincs_seckey and shrincs_structure for all rows. The BIP text, lines 314-316 and 2977-2982, requires that a state counter value is never reused under one key pair and increments once for every stateful signature.

## The issue

This concerns the node's hybrid vector file and its unit test, not SHRINCS itself. The generator records shrincs_key.counter from one ShrincsKey before signing, so the four PQC rows carry counters 0, 1, 2 and 3, but src/test/p2mr_tests.cpp, lines 109-215, never reads shrincs_state_ctr and no other test does. A generator using a fresh key per row, or recording the counter after signing, would write duplicate or shifted counters while keeping every signature valid; every existing check would still pass.

## Does it matter

Informational. The committed counters are correct and distinct, and verification does not need the field. A later generator edit that reused a counter would go unnoticed: the file would show state reuse that the BIP text forbids for one key pair, and an implementer reproducing signatures from the published secret key at the published counter could get different signatures.

## What would fix it

Add an assertion to the hybrid vector test that the four PQC rows have distinct shrincs_state_ctr values and that each value maps, under the published structure, to the leaf height carried in that row's SHRINCS signature.

## Words I introduce

None.

# LSE-384087 — ASK-033208 working notes

## Question

Does any test verify that the `shrincs_state_ctr` values embedded in the committed
`src/test/data/p2mr_hybrid_secp256k1_vectors.json` are distinct for the single embedded
SHRINCS key? The lead notes that the generator signs all four PQC vectors (including the
two invalid ones) through one `ShrincsKey`, that the C++ `hybrid_secp256k1_vectors` test
checks the signature parts but never reads the counter field, and that counter reuse would
mean two signatures shared one one-time key.

## Answer

No test verifies the field. The pinned fixture is currently correct: the four PQC rows
(indices 0, 1, 4, 5) carry `shrincs_state_ctr` 0, 1, 2 and 3, and each value matches the
`leaf_height` encoded in that row's SHRINCS signature under the published unbalanced depth-8
structure. Because the field is read by no test, a plausible generator edit that reset the
counter per row (writing 0, 0, 0, 0) or recorded the counter after signing (1, 2, 3, 4)
would pass every existing test. I report this as an informational vector-gap finding and
name GRV-108850, which saw the same absence and judged it harmless, in prior art.

## Pinned files and blobs

All under PIN-R4-net-node = shrincsnet/bitcoin-dev
d8b78453361927175ce9c3c4465bd9294659f26a; blobs recomputed with `git hash-object`:

- `contrib/p2mr/gen_hybrid_secp256k1_vectors.py` — `792147e870b3af7f5115dedcad5509ed074320a2`
  - L63: `shrincs_key = ShrincsKey(shrincs_seed, depth=8)` (one key for all rows).
  - L78-87: every vector gets its own prevout index, so its message differs.
  - L140-146: `chained()` records `parts["shrincs_state_ctr"] = shrincs_key.counter` at
    L145 and signs at L146 (`shrincs_key.sign(parts["shrincs_msg"])`).
  - L150-155: `add(...)` calls for the four PQC rows: two valid (indices 0, 1) and two
    invalid (indices 4, 5).
- `src/test/data/p2mr_hybrid_secp256k1_vectors.json` — `8edc966210718e40727c6b632dbd650adea97970`
  - L2: comment states stateful SHRINCS signing "at shrincs_state_ctr with an empty context",
    and publishes one `shrincs_seckey` / `shrincs_structure` (0008).
  - L39, L72, L165, L198: `shrincs_state_ctr` = 0, 1, 2, 3.
- `src/test/p2mr_tests.cpp` — `ca0e2ed550a0428f227bc8214aacd1a8085b41d5`
  - L109-215: `hybrid_secp256k1_vectors`; checks spend result, standard/consensus errors,
    Tripwire-disabled result, signature cache, key construction, leaf script, control block,
    leaf hash, Merkle root, scriptPubKey, sighash, every signature part and message chaining.
  - Never mentions `shrincs_state_ctr`.
- `test/functional/test_framework/p2mr.py` — `c60c44d37441c2a1f128e05fe415a28bc49f39b3`
  - L77-95: `ShrincsKey.sign` captures `counter = self.counter`, increments `self.counter`,
    and passes the pre-increment value to `shrincs_sign`.
- `test/functional/test_framework/crypto/shrincs.py` — `7077d4e78af987a3c97d4c58acf4e73be20c3ff8`
  - L1812-1816: stateful signature starts with `bytes([leaf_height])`, then `R`, leaf index
    bytes, and the FXMSS signature.
  - L1712-1723: for unbalanced depth 8, `state_ctr < 8` selects
    `(leaf_index=1, leaf_height=254-state_ctr)`.
- `doc/p2mr-pqc.md` — `3b020bd70810c933a4b8315e2915e1bd0ffa10ea`
  - L258-269: the hybrid file is test vectors for other implementations, including secret
    keys, the signature message and each signature part with its message.
- `bip-XXXX.md` (PIN-R4-bip = SHRINCS/bips at 7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de) —
  `1269d9fabe800d835f1cec0a09066c6c3a4cb763`
  - L314-316: security of stateful signing requires a state counter value never reused under
    the same key pair; reuse can enable forgeries.
  - L2977-2982: reusing a one-time keypair within FXMSS breaks security; the state counter
    increments once for every stateful signature and must never decrement.

## Own check

`check_counters.py` (in this folder) parses a copy of the pinned fixture, `fixture_hybrid.json`,
and re-derives the expected leaf height from each embedded counter. Output:

```
PQC rows: [0, 1, 4, 5]
embedded shrincs_state_ctr: [0, 1, 2, 3]
all distinct: True
contiguous 0..n-1: True
structure: 0008 unbalanced depth: 8
row 0: ctr=0 indicator=0xfe expected_height=254 match=True leaf_index=1 expected_index=1 width=1 sig_len=548
row 1: ctr=1 indicator=0xfd expected_height=253 match=True leaf_index=1 expected_index=1 width=1 sig_len=564
row 4: ctr=2 indicator=0xfc expected_height=252 match=True leaf_index=1 expected_index=1 width=1 sig_len=580
row 5: ctr=3 indicator=0xfb expected_height=251 match=True leaf_index=1 expected_index=1 width=1 sig_len=596
non-PQC rows with shrincs_state_ctr: []
```

A tree-wide `grep -rn shrincs_state_ctr` finds it only in the generator (L127, L145, L170)
and the JSON fixture (L2, L39, L72, L165, L198). No test reads it.

## Two-question test for the untested behaviour

1. **What requires it?** The fixture comment (L2) states the signatures use stateful SHRINCS
   signing at `shrincs_state_ctr` under the single published key; the BIP text L314-316 and
   L2977-2982 require that a state counter never be reused under one key pair and increments
   once per stateful signature. Under the published key, the four embedded counters therefore
   must equal the counters actually used and must be distinct.
2. **What existing test misses it, and which wrong version passes?**
   `src/test/p2mr_tests.cpp` L109-215 checks each row independently and never reads
   `shrincs_state_ctr`. Wrong version (a): use a fresh `ShrincsKey` per row (or reset the
   counter), giving counters 0, 0, 0, 0 and four valid signatures over different messages at
   counter 0 with the same WOTS+C leaf. Wrong version (b): record `shrincs_key.counter` after
   signing, giving 1, 2, 3, 4 while the signatures used 0, 1, 2, 3 (distinct, so a plain
   distinctness assertion alone would not catch this; comparing with `leaf_height` does). In
   both cases every row's expected error, every part signature, `shrincs::Verify` on
   `shrincs_msg`, message chaining and `valid >= 4` still pass.

## Relation to prior records

- **GRV-108850** already answered the factual part: the generator asserts nothing about
  nonces, the PQC rows use SHRINCS counters 0-3, and the fixture's signatures/nonces are
  distinct; it called the missing check "needs none". I agree with its facts and differ in
  judgement: I report the absent test as an informational vector-gap and name two wrong
  generator versions that pass every test.
- **GRV-175343** verified pre-increment semantics and its follow-up asked whether the invalid
  PQC rows still advance the counter; it did not report test coverage.
- **FND-067989** noted in its evidence that `shrincs_state_ctr` does not appear in
  `p2mr_tests.cpp`; its finding is about missing/spare witness stack elements, not counter
  distinctness.
- **FND-274811** reports fixed transaction header fields in the same hybrid generator; this
  check is about the state counter field instead.

## Limits

Static reading, grep, and an own Python parser of the fixture. No node, unit test, or
contributor generator was compiled or run under this lease. The wrong generator versions are
described, not built and regenerated. The scan of `shrincs_state_ctr` references covers the
pinned tree at PIN-R4-net-node d8b78453.


## Script check_counters.py

```python
#!/usr/bin/env python3
"""Re-check the embedded SHRINCS state counters in the pinned hybrid vector fixture.
Reads only src/test/data/p2mr_hybrid_secp256k1_vectors.json (PIN-R4-net-node d8b78453).
For an unbalanced FXMSS structure depth d=8, shrincs_sf_leaf_select gives
  state_ctr < d  -> (leaf_index=1, leaf_height=255-1-state_ctr)
so counter = 254 - leaf_height, and leaf_height is the first byte of a
stateful SHRINCS signature (shrincs.py L1815)."""
import json, sys
p = "fixture_hybrid.json"
d = json.load(open(p))
rows = d["vectors"]
pqc = [(i, v) for i, v in enumerate(rows) if "shrincs_state_ctr" in v]
print("PQC rows:", [i for i, _ in pqc])
ctrs = [v["shrincs_state_ctr"] for _, v in pqc]
print("embedded shrincs_state_ctr:", ctrs)
print("all distinct:", len(ctrs) == len(set(ctrs)))
print("contiguous 0..n-1:", sorted(ctrs) == list(range(len(ctrs))))
depth = int(d["keys"]["shrincs_structure"], 16) & 0xff
print("structure:", d["keys"]["shrincs_structure"], "unbalanced depth:", depth)
for i, v in pqc:
    sig = bytes.fromhex(v["shrincs_sig"])
    ind = sig[0]
    ctr = v["shrincs_state_ctr"]
    if ctr < depth:
        exp_idx, exp_h = 1, 254 - ctr
    elif ctr == depth:
        exp_idx, exp_h = 0, 255 - depth
    else:
        exp_idx = exp_h = None
    # leaf_index byte width = ceil(min(leaf_depth,64)/8), leaf_depth = 255-leaf_height
    width = ((min(255 - exp_h, 64) + 7) // 8) if exp_h is not None else None
    idx_bytes = sig[17:17 + width] if width else b""
    parsed_idx = int.from_bytes(idx_bytes, "big") if idx_bytes else None
    print(f"row {i}: ctr={ctr} indicator=0x{ind:02x} expected_height={exp_h} match={ind==exp_h} "
          f"leaf_index={parsed_idx} expected_index={exp_idx} width={width} sig_len={len(sig)}")
# confirm no non-PQC row has the field
print("non-PQC rows with shrincs_state_ctr:", [i for i, v in enumerate(rows) if "shrincs_state_ctr" not in v and v["leaf_version"] == 194])
```
