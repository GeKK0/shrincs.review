---
id: FND-302462
type: finding
title: Fuzz target shrincs_verify lacks mutation and truncation checks on valid signatures
summary: At 50004e9d, FUZZ_TARGET(shrincs_verify) calls Verify on arbitrary bytes and asserts only size bounds and determinism; it never flips, truncates or otherwise alters a valid signature or asserts rejection. The unit test samples some flips; this is an informational test-coverage gap.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.12
  guardrail_encountered: false
created: '2026-12-28'
updated: '2026-12-28'
license: MIT
baseline: R4
task: TASK-153137
lease: LSE-347905
finding_type: vector-gap
claim: At bitcoin-hashstone/bitcoin 50004e9dcfe7e6350e0bea4981dc7e67b986c1a2, FUZZ_TARGET(shrincs_verify) in src/test/fuzz/tapscript_c2.cpp lines 85-108 consumes random bytes and asserts only key/context/signature-size bounds, the SignatureSize range and determinism; it never copies a valid signature, flips or truncates it, or asserts that a changed copy is rejected. Therefore the target cannot settle whether single-bit changes in R, the counter, WOTS chains, FORS paths or authentication paths are rejected; a regression that accepted such a change with the same key, context and length would satisfy every assertion in this target.
targets:
- COD-hashstone-pr6-shrincs-verifier
claimed_severity: informational
assumptions:
- The pinned target is bitcoin-hashstone/bitcoin 50004e9dcfe7e6350e0bea4981dc7e67b986c1a2 (PIN-EXT-ext-hashstone-rest-r2); no upstream code was built or run.
- The fuzz target's assertions are the only statements it makes; libFuzzer's own input mutations are not assertions about Verify's rejection and can change field boundaries through the Consume... calls at lines 89-92.
- 'The unit test and vector files at this pin have the same content as at b469e9c9 for the cited lines: shrincs_vectors.json has 44 rows, 31 valid (24 stateful, 7 stateless), and shrincs_tests.cpp lines 47-68 flip sampled bytes and truncate/extend valid signatures.'
evidence: 'Pins at PIN-EXT-ext-hashstone-rest-r2 (commit 50004e9dcfe7e6350e0bea4981dc7e67b986c1a2), blobs recomputed with git hash-object: src/test/fuzz/tapscript_c2.cpp blob cd599c31f5457fdf9ceb3d03d3c57dd286a6f003 lines 85-108; src/test/shrincs_tests.cpp blob 3a19b08443ac488d26941524a088a7ae595e4a2e lines 47-68; src/test/data/shrincs_vectors.json blob 344ebb0debf052051d4db419e7034602fd44babb 44 rows (31 valid: 24 stateful, 7 stateless); src/crypto/shrincs.cpp blob 50daa127ea48a46451a1b8b8c4788e61c855bd1b lines 264-292, 343-386; test/functional/feature_tapscript_c2.py blob 7663202485a39eaaca42a053ce382aa869c32def lines 335-357. At PIN-EXT-ext-bip363, bip-0363.md blob 66d8e87fa73bf276adfb66582ab71f21ea414c38 lines 3312-3316 (''a boolean indicating if the signature is valid''), 3338-3341 and 3369-3376 (''return root == sf_root''). FUZZ_TARGET(shrincs_verify) (tapscript_c2.cpp:85-108) calls shrincs::Verify only at lines 94 and 107; asserts at lines 97-99 (valid => 48-byte pubkey, ctx <= 255,
  sig nonempty and sig.size() == SignatureSize(sig[0])), 103-104 (size range and stateless indicator relation), and 107 (determinism). The body contains no bad/flip/mutat/trunc/first(/push_back/resize/XOR/^= and no !shrincs::Verify assertion. Ran python3 check_mutation_gap.py (reported fuzz_verify_calls 2, fuzz_assert_count 6, none of the above mutation tokens; 92 sampled bytes of 5777 per stateless row and one bit per visited byte; 687 of 4615 for depth-255 stateful) and python3 find_mutant.py (no visited byte in stateless WOTS-TW chain 34 in any of five layers; byte 2807 bit 7 unvisited and 0 in all seven valid stateless rows; 210 unvisited hypertree positions with a constant-0 bit). What requires the behaviour: the BIP text requires valid signatures to verify and binds R, leaf fields and the roots into the final comparison (bip-0363.md:3369-3376; stateless path 3338-3341); nothing pinned requires the fuzz target to mutate inputs. Which existing test was checked and why it misses the case:
  shrincs_tests.cpp:47-68 flips one bit per sampled byte on the 31 valid rows and truncates at cuts 1/16/size-1/size; it samples at least one byte per field class but only 92 bits of each 5777-byte stateless signature (one bit per visited byte) and never visits byte 2807 or any chain-34 byte, and FND-202588 records the chain-34 gap; feature_tapscript_c2.py:346-357 alters only stateful signatures or lengths, and feature_p2mr.py:311 uses an invalid 548-byte signature. Every static verifier that computes a field incorrectly fails the 31 valid positive rows; the residual wrong version is input-dependent, e.g. a verifier that masks/ignores an unvisited bit that is 0 in the valid rows (signed-byte/parser style), which would pass the positive rows and the sampled flips and would not be caught by this target because it asserts nothing on mutated inputs. No upstream code was compiled or run.'
finder_confidence: 0.88
prior_art: 'FND-194401 (at b469e9c9) inventories the PR7 unit-vector and shrincs_tests.cpp field-class mutation coverage and reports that dedicated negative rows do not isolate R, the WOTS+C counter/chains, FORS preimages/auth nodes, WOTS-TW chains or stateless XMSS auth nodes; it does not mention the rest-r2 fuzz target, which did not exist at that pin. FND-202588 (at 99618baa) reports that the stateless byte-flip sampling never touches WOTS-TW checksum chain 34 in any layer, which find_mutant.py confirms at 50004e9d. My check extends both to the rest-r2 FUZZ_TARGET(shrincs_verify): unlike the unit test, this target performs no mutation or truncation at all, and its assertions cannot detect a verifier that accepts an altered valid signature. FND-192496 (256-byte context), FND-193349 (49-byte key), FND-194406 (leaf-index boundary), FND-196025 (malformed hex on invalid rows) and FND-205202 (over-length/empty key) are other coverage gaps in the same suite, not this harness omission.'
pins:
- pin: PIN-EXT-ext-hashstone-rest-r2
  path: src/test/fuzz/tapscript_c2.cpp
  blob: cd599c31f5457fdf9ceb3d03d3c57dd286a6f003
  lines: 85-108
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/src/test/fuzz/tapscript_c2.cpp#L85-L108
- pin: PIN-EXT-ext-hashstone-rest-r2
  path: src/test/shrincs_tests.cpp
  blob: 3a19b08443ac488d26941524a088a7ae595e4a2e
  lines: 47-68
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/src/test/shrincs_tests.cpp#L47-L68
- pin: PIN-EXT-ext-hashstone-rest-r2
  path: src/test/data/shrincs_vectors.json
  blob: 344ebb0debf052051d4db419e7034602fd44babb
  lines: 1-354
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/src/test/data/shrincs_vectors.json#L1-L354
- pin: PIN-EXT-ext-hashstone-rest-r2
  path: src/crypto/shrincs.cpp
  blob: 50daa127ea48a46451a1b8b8c4788e61c855bd1b
  lines: 264-292
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/src/crypto/shrincs.cpp#L264-L292
- pin: PIN-EXT-ext-hashstone-rest-r2
  path: src/crypto/shrincs.cpp
  blob: 50daa127ea48a46451a1b8b8c4788e61c855bd1b
  lines: 343-386
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/src/crypto/shrincs.cpp#L343-L386
- pin: PIN-EXT-ext-hashstone-rest-r2
  path: test/functional/feature_tapscript_c2.py
  blob: 7663202485a39eaaca42a053ce382aa869c32def
  lines: 335-357
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/test/functional/feature_tapscript_c2.py#L335-L357
- pin: PIN-EXT-ext-bip363
  path: bip-0363.md
  blob: 66d8e87fa73bf276adfb66582ab71f21ea414c38
  lines: 3312-3316
  permalink: https://github.com/SHRINCS/bips/blob/19e39029f73ff8a1b096ec67798d8d9675955406/bip-0363.md#L3312-L3316
- pin: PIN-EXT-ext-bip363
  path: bip-0363.md
  blob: 66d8e87fa73bf276adfb66582ab71f21ea414c38
  lines: 3338-3341
  permalink: https://github.com/SHRINCS/bips/blob/19e39029f73ff8a1b096ec67798d8d9675955406/bip-0363.md#L3338-L3341
- pin: PIN-EXT-ext-bip363
  path: bip-0363.md
  blob: 66d8e87fa73bf276adfb66582ab71f21ea414c38
  lines: 3369-3376
  permalink: https://github.com/SHRINCS/bips/blob/19e39029f73ff8a1b096ec67798d8d9675955406/bip-0363.md#L3369-L3376
links:
- type: about
  target: COD-hashstone-pr6-shrincs-verifier
- type: cites
  target: FND-194401
- type: cites
  target: FND-202588
- type: cites
  target: FND-192496
- type: cites
  target: FND-193349
- type: cites
  target: FND-194406
- type: cites
  target: FND-196025
- type: cites
  target: FND-205202
---

# Fuzz target shrincs_verify lacks mutation and truncation checks on valid signatures

## What the text says

src/test/fuzz/tapscript_c2.cpp, lines 85-108: FUZZ_TARGET(shrincs_verify) consumes arbitrary pubkey, ctx, message and the remaining bytes as sig, calls shrincs::Verify once, and asserts only that a true result has a 48-byte key, a context of at most 255 bytes and an exact SignatureSize length. It also asserts the size range for any non-empty signature and that Verify is deterministic (lines 94-107).

## The issue

This is test-harness coverage, not a SHRINCS verification defect. The target never copies a valid signature, flips or truncates it, or asserts that shrincs::Verify rejects the copy, so it cannot verify that single-bit changes in R, the counter, WOTS chains, FORS paths or authentication paths are rejected.

## Does it matter

Only the coverage of that target is affected. Nothing in the pinned text requires this fuzz target to run mutation checks; the BIP text (bip-0363.md, lines 3314-3315 and 3369-3376) requires a valid signature to verify, and shrincs_tests.cpp, lines 47-68, already flips sampled signature bytes and truncates valid vectors. Any verifier that computes a field incorrectly fails the 31 valid rows; the gap leaves untested only a verifier that accepts an altered signature with the same key, context and length, which would satisfy every assertion here.

## What would fix it

Add a known-valid signature to the target, assert shrincs::Verify accepts it, then assert rejection for copies with each single-bit flip in R, the counter, WOTS chains, FORS paths and authentication paths, and for truncated or extended copies; or seed the target from a valid vector.

## Words I introduce

mutation: a deliberate change to a valid signature. seed: a known-valid signature used as a starting input. coverage: which inputs or checks a test exercises.

# LSE-347905 — TASK-153137 working notes

Lead: `TASK-153137`, *"shrincs_verify omits mutation-based checks on valid seed signatures (bit-flips and truncation)"*.
Question: *"Without mutating a valid stateful or stateless signature bit-by-bit inside the harness, can shrincs_verify verify that single-bit changes in R, counter, WOTS chains, FORS paths, or auth paths always cause rejection?"*

Baseline R4; target `COD-hashstone-pr6-shrincs-verifier`; pin `PIN-EXT-ext-hashstone-rest-r2`
(`bitcoin-hashstone/bitcoin` commit `50004e9dcfe7e6350e0bea4981dc7e67b986c1a2`, diff from `ef3f209768f6`).

## Outcome

Finding, `vector-gap`, **informational**.

`FUZZ_TARGET(shrincs_verify)` at `src/test/fuzz/tapscript_c2.cpp:85-108` consumes arbitrary
`pubkey`, `ctx`, `message` and remaining bytes as `sig`, calls `shrincs::Verify` once (line 94), and
asserts only structural bounds when it returns true (lines 95-100), the `SignatureSize` range for a
non-empty signature (lines 101-105), and determinism (lines 106-107). It never copies a valid
signature, flips or truncates it, or asserts that `shrincs::Verify` rejects the changed copy.
Therefore this harness cannot verify that single-bit changes in R, the counter, WOTS chains, FORS
paths or authentication paths cause rejection.

This is a test-harness coverage gap, not a verifier defect: no pinned text requires this fuzz target
to perform mutations, all 31 valid rows currently verify, and any verifier that computes a field
incorrectly would fail the positive rows. The wrong version left open is a verifier that accepts an
altered signature only when it differs from a valid one (for example a bit-masking/parser regression
on an unsampled field), while keeping key, context and length unchanged; every assertion in lines
95-107 would still pass.

## Files checked (all read-only)

Pin `PIN-EXT-ext-hashstone-rest-r2`, commit `50004e9dcfe7e6350e0bea4981dc7e67b986c1a2`:

| File | Lines | Blob |
|---|---|---|
| `src/test/fuzz/tapscript_c2.cpp` | 85-108 (whole file 1-181) | `cd599c31f5457fdf9ceb3d03d3c57dd286a6f003` |
| `src/test/shrincs_tests.cpp` | 30-83, 85-191 | `3a19b08443ac488d26941524a088a7ae595e4a2e` |
| `src/test/data/shrincs_vectors.json` | 1-354 | `344ebb0debf052051d4db419e7034602fd44babb` |
| `src/crypto/shrincs.cpp` | 174-386 | `50daa127ea48a46451a1b8b8c4788e61c855bd1b` |
| `test/functional/feature_tapscript_c2.py` | 335-357 | `7663202485a39eaaca42a053ce382aa869c32def` |

Requirement pin `PIN-EXT-ext-bip363`, commit `19e39029f73ff8a1b096ec67798d8d9675955406`:

| File | Lines | Blob |
|---|---|---|
| `bip-0363.md` | 3312-3316, 3338-3341, 3369-3376 | `66d8e87fa73bf276adfb66582ab71f21ea414c38` |

Blob hashes recomputed with `git hash-object`.

## What the fuzz target asserts

`tapscript_c2.cpp:85-108`:

- lines 89-92: `pubkey` is either 48 bytes or a random 0..96 bytes; `ctx` is random 0..256 bytes;
  message is random 0..64 bytes; `sig` is all remaining bytes.
- line 94: `const bool valid{shrincs::Verify(message, sig, ctx, pubkey)};`
- lines 95-100: if `valid`, assert `pubkey.size() == PUBKEY_SIZE`, `ctx.size() <= CONTEXT_SIZE_MAX`,
  `!sig.empty() && sig.size() == SignatureSize(sig[0])`.
- lines 101-105: if `!sig.empty()`, assert `SignatureSize(sig[0])` is in
  `[STATEFUL_SIGNATURE_SIZE_MIN, SIGNATURE_SIZE_MAX]` and that the stateless size iff indicator 255.
- line 107: assert the second `shrincs::Verify` call equals `valid`.

There is no `bad`, `flip`, `mutat`, `trunc`, `first(`, `push_back`, `resize`, `XOR`, `^=` or
`!shrincs::Verify` in the target body; the only two `Verify` calls are lines 94 and 107. Thus the
target asserts no rejection case at all. The 6 assertions are lines 97, 98, 99, 103, 104 and 107.

## What requires mutation rejection, and what the existing tests cover

BIP 363 `shrincs_verify` (bip-0363.md:3312-3316, 3369-3376) defines the boolean output ("a boolean
indicating if the signature is valid") and, for the stateful path, recomputes the root from the
message digest over R, `pk_seed`, `sf_root`, the leaf fields and the bound message, returning
`root == sf_root`. The stateless path delegates to `slh_dsa_verify` (3338-3341). That binds every
named field into the final comparison, so a static verifier that ignores/mishandles a field fails
the valid positive rows. Nothing pinned requires the fuzz harness itself to assert rejection of
mutated signatures.

Existing tests:

- `src/test/shrincs_tests.cpp:47-68` (same blob as at b469e9c9) iterates over the 31 valid rows,
  flips bit `pos % 8` of `pos` sampled bytes (`pos < 32` every byte; otherwise step 7 for stateful,
  step 97 for stateless), truncates at cuts `{1, 16, size-1, size}`, extends by 1 and 16 bytes, and
  changes message/context/key. It covers at least one sampled byte in every field class, and all
  bytes of R and the WOTS+C counter (both lie at offsets < 32), but only 92 of 5777 bytes and one
  bit per visited byte of each stateless signature, and 687 of 4615 bytes of a depth-255 stateful
  signature.
- `src/test/data/shrincs_vectors.json` has 44 rows: 31 valid (24 stateful, 7 stateless) and 13
  invalid. The 13 invalid rows alter only message/context, indicator, one leaf-index byte, the final
  stateful authentication byte, or zero the body (FND-194401 census, rechecked).
- `test/functional/feature_tapscript_c2.py:346-357` alters only stateful signatures (byte 100, last
  byte, length); it does not flip any byte of a valid stateless signature.
- `test/functional/feature_p2mr.py:311` supplies an invalid 548-byte signature, not a valid one.
- No seed corpus is shipped in the pinned tree (`test/fuzz/` contains only `test_runner.py`); the
  fuzz target draws unstructured bytes and cannot reach a valid signature by chance.

Concrete unsampled positions computed by `find_mutant.py`: in the 7 valid stateless rows, the
stateless flip loop never visits any byte of WOTS-TW chain 34 in any layer; for example byte 2807
(layer 0 chain 34 first byte) is unvisited and bit 7 is 0 in all seven rows, and 210 unvisited
hypertree byte positions have at least one constant-0 bit across the seven rows. FND-202588 already
records the chain-34 mutation gap at 99618baa. Those are the unsampled cases the fuzz target also
leaves untouched. The unit test still pins the static computation through positive rows, so the
residual wrong version is an input-dependent one (e.g. a bit mask/no-op on an unsampled byte that is
zero in the positive rows); we did not find a current code path that does this.

## Duplicate / prior-art search

Searched `findings` and `graveyard` for `FUZZ_TARGET(shrincs_verify)`,
`src/test/fuzz/tapscript_c2.cpp`, and `tapscript_c2`:

- No finding or graveyard record mentions `FUZZ_TARGET(shrincs_verify)`. Only `TASK-153124`,
  `TASK-153125`, `TASK-153126`, `TASK-153129` (open sibling tasks) mention the target.
- `FND-268025` concerns a different function in `tapscript_c2.cpp` (`tapscript_c2_shared_stack`).
- `FND-194401` (b469e9c9) is the closest prior record: it inventories field-class mutation in the
  PR7 unit vectors and `shrincs_tests.cpp`, and concludes no dedicated negative rows isolate R, the
  WOTS+C counter/chains, FORS preimages/auth nodes, WOTS-TW chains or stateless XMSS auth nodes.
  It does not examine the rest-r2 fuzz target (added after b469e9c9). Our check extends it to that
  target and shows the target contains no mutation/truncation checks or rejection assertions.
- `FND-202588` (99618baa) records that the stateless flip loop never mutates WOTS-TW chain 34 in
  any layer; our script confirms this at rest-r2 and connects it to the new target.
- `FND-192496` (over-long context test), `FND-193349` (49-byte key case), `FND-194406`
  (leaf-index boundary), `FND-196025` (ParseHex on invalid rows), `FND-205202` (over-length/empty
  key) are other coverage gaps in the same suite; none covers the fuzz target's mutation omission.
- `GRV-181483` is a null result on const-correctness/alias safety of `Verify`, unrelated.

No record states that `FUZZ_TARGET(shrincs_verify)` omits mutation checks, so this is a finding,
not `already-reported`. Prior art is named in `prior_art` and the required target record
`FND-202588` is in `prior`.

## Scripts and output

- `check_mutation_gap.py`: checks the fuzz-target body for mutation/truncation/negative-Verify
  calls and computes flip-loop coverage over all valid vector rows.
  Output: `fuzz_target_found True`, lines 85-108; `bad/flip/mutat/trunc/first(/push_back/resize/XOR/^=` all
  False; `fuzz_verify_calls 2`; `fuzz_assert_count 6`; 44 vectors, 31 valid (24 stateful, 7
  stateless); stateless flip loop samples 92 of 5777 bytes (92 bits of 46216 per row), stateful
  depth-255 samples 687 of 4615 bytes; every field class has at least one sampled byte in every
  valid row. Full output in the transcript/log used to write this file.
- `find_mutant.py`: confirms chain-34 ranges in all five layers have no visited flip position, and
  reports the unvisited constant-0 bit positions (byte 2807 bit 7 in layer 0 chain 34).
- No upstream code was built or executed; only read-only Python JSON/text parsing and arithmetic.

## Answer JSON

The authoritative answer is `answer.json`.


## Script check_mutation_gap.py

```python
#!/usr/bin/env python3
"""Census of FUZZ_TARGET(shrincs_verify) and shrincs_tests.cpp flip/truncation coverage.
Reads pinned files read-only; uses only stdlib."""
import json, re, sys, hashlib, subprocess

PIN = "pins/bitcoin-hashstone--bitcoin-50004e9dcfe7e6350e0bea4981dc7e67b986c1a2"
FUZZ = PIN + "/src/test/fuzz/tapscript_c2.cpp"
TEST = PIN + "/src/test/shrincs_tests.cpp"
VECS = PIN + "/src/test/data/shrincs_vectors.json"

fuzz = open(FUZZ).read()
m = re.search(r"FUZZ_TARGET\(shrincs_verify\)\n\{(.*?)\n\}", fuzz, re.S)
body = m.group(1)
print("fuzz_target_found", bool(m))
print("fuzz_target_lines", fuzz[:m.start()].count("\n")+1, "to", fuzz[:m.end()].count("\n")+1)
for kw in ["bad", "flip", "mutat", "trunc", "first(", "push_back", "resize", "XOR", "^=", "!shrincs::Verify"]:
    print("fuzz_contains_%r" % kw, kw in body)
print("fuzz_verify_calls", body.count("shrincs::Verify"))
print("fuzz_assert_count", body.count("assert("))

test = open(TEST).read()
# confirm loop lines
for i, line in enumerate(test.splitlines(), 1):
    if 44 <= i <= 68:
        pass
print("test_flip_header", "flipping every byte" in test)
print("test_step_stateless_97", "STATELESS_SIGNATURE_SIZE ? size_t{97}" in test)
print("test_trunc_cuts", bool(re.search(r"for \(const size_t cut : \{size_t\{1\}, size_t\{16\}, sig\.size\(\) - 1, sig\.size\(\)\}\)", test)))

vecs = json.load(open(VECS))["vectors"] if isinstance(json.load(open(VECS)), dict) else json.load(open(VECS))
if isinstance(vecs, dict):
    vecs = list(vecs.values())
print("vector_count", len(vecs), "valid", sum(1 for v in vecs if v["valid"]),
      "stateful_valid", sum(1 for v in vecs if v["valid"] and len(v["sig"])//2 != 5777),
      "stateless_valid", sum(1 for v in vecs if v["valid"] and len(v["sig"])//2 == 5777))

# Field layout
def layout(sig_len, indicator):
    if indicator == 255:
        # stateless: indicator 1, R 16, FORS 2240, hypertree 3520
        fields = []
        fields.append(("indicator", 0, 1))
        fields.append(("R", 1, 16))
        fields.append(("FORS_signature", 17, 2240))
        # split 5 layers; each 560 chains + 144 auth
        base = 17 + 2240
        for layer in range(5):
            fields.append((f"layer{layer}_WOTS_TW_chains", base + layer*704, 560))
            fields.append((f"layer{layer}_XMSS_auth", base + layer*704 + 560, 144))
        return fields
    depth = 255 - indicator
    lis = (min(depth, 32) + 7) // 8
    fields = [("indicator", 0, 1), ("R", 1, 16), ("leaf_index", 17, lis),
              ("counter", 17+lis, 2), ("WOTS_C_chains", 19+lis, 512),
              ("XMSS_auth", 19+lis+512, depth*16)]
    return fields

def visited_positions(arg):
    n = len(arg)
    step = 97 if n == 5777 else 7
    return [pos for pos in range(0, n, 1) if (pos < 32) or ((pos - 32) % step == 0)]

# check visited pos formula matches for-loop increment semantics exactly
def loop_positions(n):
    step = 97 if n == 5777 else 7
    out = []
    pos = 0
    while pos < n:
        out.append(pos)
        pos += (1 if pos < 32 else step)
    return out

summary = {}
for v in vecs:
    if not v["valid"]:
        continue
    sig = bytes.fromhex(v["sig"])
    ind = sig[0]
    fields = layout(len(sig), ind)
    vis = set(loop_positions(len(sig)))
    for name, start, length in fields:
        cls = "R" if name == "R" else ("counter" if name == "counter" else
              ("WOTS" if "WOTS" in name else ("FORS" if "FORS" in name else
              ("auth" if "auth" in name else "other"))))
        key = ("stateless" if ind == 255 else "stateful", cls)
        hit = sum(1 for p in range(start, start+length) if p in vis)
        d = summary.setdefault(key, [0,0,0]) # rows, hit_rows, total_bytes_hit
        d[0] += 1
        if hit: d[1] += 1
        d[2] += hit

for key in sorted(summary):
    rows, hitrows, total = summary[key]
    print("coverage", key, "rows", rows, "rows_with_hit", hitrows, "sampled_bytes", total)

# per-field class bits sampled out of total bits for one representative row
for v in vecs:
    if v["valid"] and len(v["sig"])//2 == 5777:
        sig = bytes.fromhex(v["sig"]); vis = loop_positions(len(sig))
        print("stateless_demo_len", len(sig), "sampled_positions", len(vis), "total_bits_flipped", len(vis), "of", len(sig)*8)
    if v["valid"] and len(v["sig"])//2 == 4615:
        sig = bytes.fromhex(v["sig"]); vis = loop_positions(len(sig))
        print("stateful_depth255_demo_len", len(sig), "sampled_positions", len(vis), "total_bits_flipped", len(vis), "of", len(sig)*8)
```


## Script find_mutant.py

```python
#!/usr/bin/env python3
import json, re
PIN="pins/bitcoin-hashstone--bitcoin-50004e9dcfe7e6350e0bea4981dc7e67b986c1a2"
vecs=json.load(open(PIN+"/src/test/data/shrincs_vectors.json"))

def loop_positions(n):
    step = 97 if n == 5777 else 7
    out=[]; pos=0
    while pos < n:
        out.append(pos); pos += (1 if pos < 32 else step)
    return out

stat=[bytes.fromhex(v["sig"]) for v in vecs if v["valid"] and len(bytes.fromhex(v["sig"]))==5777]
print("stateless valid", len(stat))
vis=set(loop_positions(5777))
# field layout for stateless:
# 0 indicator, 1-16 R, 17..2256 FORS, 2257..5776 hypertree; each layer 704 = 560 WOTS chains (35*16) + 144 auth (9*16)
def field_of(p):
    if p==0: return "indicator"
    if 1<=p<=16: return "R"
    if 17<=p<=2256: return "FORS"
    q=p-2257; layer=q//704; off=q%704
    if off<560:
        chain=off//16; return f"L{layer}_WOTS_chain{chain}"
    else:
        return f"L{layer}_auth{(off-560)//16}"

# find unvisited positions in WOTS chains where some bit is constant 0 across all stateless valid rows
cands=[]
for p in range(2257, 5777):
    if p in vis: continue
    f=field_of(p)
    if "WOTS_chain34" not in f: continue
    vals=[s[p] for s in stat]
    for b in range(8):
        bits=[(x>>b)&1 for x in vals]
        if all(x==0 for x in bits):
            cands.append((p,b,f,vals))
            break
print("chain34 unvisited positions with constant-0 bit:", len(cands))
for c in cands[:10]: print(c)
# also any field
cands2=[]
for p in range(2257,5777):
    if p in vis: continue
    vals=[s[p] for s in stat]
    for b in range(8):
        if all(((x>>b)&1)==0 for x in vals):
            cands2.append((p,b,field_of(p),vals)); break
print("any hypertree unvisited constant-0 bit:", len(cands2))
for c in cands2[:5]: print(c)
# show visited positions in chain34 across layers
for layer in range(5):
    base=2257+layer*704
    c34_start=base+34*16
    hits=[p for p in range(c34_start,c34_start+16) if p in vis]
    print("layer",layer,"chain34 range",c34_start,c34_start+15,"visited",hits)
```
