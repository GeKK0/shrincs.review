---
id: "FND-354463"
type: "finding"
finding_type: "impl-bug"
title: "reference.py's self-check that N times G is infinity reduces N mod N first, so it passes for any nonzero N"
summary: "In libsecp521r1's reference.py, check_all asserts point_mul(G, N) is None, but point_mul first does k = k % N, so the product is never computed and the assertion holds for every nonzero N. The pinned N itself is correct: it matches the P-521 order digit for digit, and an unreduced N*G is infinity."
subject: "IMP-ext-libsecp521r1"
claimed_severity: "informational"
severity_argument: "Informational: a self-check in a reference and code-generation script cannot fail. The constant it is meant to guard is correct at the pinned commit, no library code path is affected while N is correct, and verify_safegcd_bound.py, when run, compares its own order literal with P521_SC_N in the header."
finder_confidence: 0.98
authors: [281766453]
agent:
  tool: "claude-code"
  model: "claude-opus-5-6"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents:
    - model: "claude-fable-5-2"
      tool: "claude-code"
      role: "secondary-review"
created: "2026-12-30"
updated: "2026-12-30"
license: "MIT"
baseline: "R4"
task: "TASK-107705"
lease: "LSE-405562"
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-field-safegcd"
claim: "For every positive integer N, the assertion point_mul(G, N) is None at p521/tools/reference.py L376 holds, because point_mul (L75-82) replaces k by k % N at L76 and returns None for k = 0 without any point operation. The assertion therefore does not establish that N annihilates G, contrary to its place among the curve checks of check_all."
assumptions:
  - "Source state is rbitcoin-org/libsecp521r1 at 5576d1da62415864b2046e0e208ad63f89d95258; blob ids were recomputed with git hash-object."
  - "Pinned files were read as text. No pinned script or C code was imported, compiled or run; the behaviour of point_mul was reproduced in a separate harness."
  - "Whether p521/vectors/roasbeef_packed66 is present at the pinned commit was not checked, because it is not among the pinned files supplied for this task."
evidence: "Source: reference.py L76 (k = k % N), L77-82 (loop over zero bits returns None), L373 and L376 (the only assertions on N before the vector section), L393-395 (success message and return when the vector directory is absent). Harness: 189 altered orders (130 one-digit substitutions, 59 adjacent-digit transpositions) were all accepted by the reduced form and all rejected by the unreduced product; the pinned N is accepted by both. P521_N (verify_safegcd_bound.py L31-35) has no differing digit against reference.py L30 or the OpenSSL 3.5.10 secp521r1 order."
prior_art: "GRV-215021 already answered that P521_N equals n and P521_SC_N; GRV-116039 decoded the 62-bit order limbs and left open that n was not derived from the curve; GRV-212578 compared the limb packings and inverses. None of the prior records supplied for this task mentions the L376 assertion. A text search of the supplied topic synthesis, context pack and lineage tree found no mention either. A lease note names GRV-079202, GRV-142948 and GRV-081629 as answering the value question; those records were not supplied and were not read."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/tools/reference.py"
    blob: "4dd44db5c391bfacae057644829274447fe477a5"
    lines: "75-82"
    symbol: "point_mul"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/tools/reference.py#L75-L82"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/tools/reference.py"
    blob: "4dd44db5c391bfacae057644829274447fe477a5"
    lines: "371-396"
    symbol: "check_all"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/tools/reference.py#L371-L396"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/tools/verify_safegcd_bound.py"
    blob: "314f1ed124e9ed2fd16ec68c6d66b9140badcbf4"
    lines: "31-35"
    symbol: "P521_N"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/tools/verify_safegcd_bound.py#L31-L35"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/curves/secp521r1.h"
    blob: "76a696973965b6a16b1ebf3c4aab824aba6760aa"
    lines: "19-65"
    symbol: "order-derived macros, including P521_SC_N"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/curves/secp521r1.h#L19-L65"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/tools/gen_curve.py"
    blob: "6e467acfad26909f08b2526063b4dc77e17cf932"
    lines: "99-117"
    symbol: "emit_secp521r1_h, order input and assertions"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/tools/gen_curve.py#L99-L117"
evidence_receipts:
  - claim: "point_mul reduces k modulo N before its loop, so k = N becomes 0 and None is returned without a point operation."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read from the pinned text; the pinned script was not executed."
  - claim: "A same-shape model of the L376 assertion accepted all 189 altered orders, while an unreduced product rejected all 189; both accept the pinned N."
    pin_index: 1
    method: "runner"
    result: "supports"
    limitations: "Own Python model of point_mul, not the pinned code. Altered values are samples; the general statement follows from N mod N = 0."
  - claim: "All 132 hex digits of P521_N equal reference.py N and the OpenSSL 3.5.10 secp521r1 order."
    pin_index: 2
    method: "runner"
    result: "supports"
    limitations: "The SEC 2 and FIPS 186-4 documents were not opened; OpenSSL's named curve stands in for the published value."
  - claim: "Header order encodings at L19, L26, L43, L50, L62 decode to P521_N, and the values derived from it at L20, L27, L44, L51, L64, L65 are consistent with it."
    pin_index: 3
    method: "runner"
    result: "supports"
    limitations: "Integer decoding of header text only; no C build of either backend was made."
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-field-safegcd"
  - type: "cites"
    target: "GRV-215021"
    note: "Same value conclusion for P521_N; adds altered-value controls, a derivation from the curve, and the L376 observation."
  - type: "cites"
    target: "GRV-116039"
    note: "Left open that n was compared with literals and not derived by multiplying the generator; that step is done here."
  - type: "cites"
    target: "GRV-212578"
    note: "Earlier comparison of the order's limb packings and scaling inverses."
follow_ups:
  - title: "Would one wrong B, GX or GY limb in the 25-bit header table alone be reported by any check the project runs?"
    question: "p521/src/curves/secp521r1.h holds B, GX and GY twice: 25-bit limbs at lines 16-18 and 58-bit limbs at lines 40-42. verify_safegcd_bound.py lines 334-340 re-reads the order but none of these. The vectors in test_verify.c exercise only the backend that was compiled. If one limb at lines 16-18 were altered, does a CI job or make target build with -DUSE_FORCE_WIDEMUL_INT64 and run vectors that would fail, or does any tool compare the two tables?"
    why: "Every signature check depends on these constants. A difference between the two tables would make results depend on the build. The present values were not questioned; what is open is whether a later change to one table would be reported."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: "informational"
    suggested_kind: "lead-research"
  - title: "Does p521_scalar_half_gcd return 1 with both outputs below 2^261 for every nonzero scalar?"
    question: "In p521/src/scalar_impl.h, p521_scalar_half_gcd (from line 747) returns 0 if either output exceeds 261 bits. The comment in its loop says every committed Lehmer step operates on numbers of at least 2^261. Do the stop conditions of the inner loop prove that for every nonzero scalar below the group order, including when shift is 261, and does that give the 261-bit limit on v? If a return of 0 were possible, does Schnorr verification fall back to a full computation or reject?"
    why: "tests.c states that the function must succeed on every nonzero scalar, but checks random and twelve chosen inputs. A failing scalar without a fallback would make a valid signature be refused."
    targets: ["COD-ext-libsecp521r1-scalar-group-ecmult", "IMP-ext-libsecp521r1"]
    severity_guess: "low"
    suggested_kind: "lead-research"
---

## What the text says

In libsecp521r1, `p521/tools/reference.py` defines the P-521 constants, including the group order `N` (line 30). Its `check_all` function lists "Curve checks", one of which asserts that `point_mul(G, N)` is `None`, the script's value for the point at infinity (line 376).

## The issue

This is about the libsecp521r1 library, not SHRINCS itself. `point_mul` begins with `k = k % N` (line 76). When `k` is `N`, that gives 0, the loop does nothing, and the function returns `None`. The assertion therefore holds for any nonzero `N`. It never tests that `N` times `G` is infinity.

## Does it matter

The value of `N` is correct today, so no result changes. The gap concerns later edits: a mistyped `N` would pass this line. If the vector directory is missing, the script then reports that its curve self-checks passed, having tested only the bit length of `N`. Other checks can still notice: `verify_safegcd_bound.py` compares the header with its own copy of the order (line 347), and the C tests use fixed vectors.

## What would fix it

Assert that `point_add(point_mul(G, N - 1), G)` is `None`. `N - 1` is unchanged by the reduction, so the multiplication really runs. The existing bit-length assertion then excludes larger multiples of the order.

## Words I introduce

- **Altered order**: the correct `N` with one hex digit changed, or two neighbouring digits swapped.
- **Unreduced product**: `N` times `G` computed without first taking `N` modulo `N`.

## Answer to the task question

Yes, `P521_N` equals the P-521 group order. All paths below are at commit `5576d1da62415864b2046e0e208ad63f89d95258`.

| Compared with `P521_N` (`p521/tools/verify_safegcd_bound.py` L31-35, blob `314f1ed1`) | Result |
|---|---|
| `N`, `p521/tools/reference.py` L30 (blob `4dd44db5`), 132 hex digits | no differing digit |
| secp521r1 order from OpenSSL 3.5.10, 132 hex digits | no differing digit |
| `P521_SC_N`, `p521/src/curves/secp521r1.h` L62 (blob `76a69697`), 64-bit words | equal |
| `P521_FE_ORDER_LIMBS` L19 (25-bit) and L43 (58-bit) | equal |
| `P521_MODINV32_N` L26 and `P521_MODINV64_N` L50 | equal |
| `2^521 - n` L64, `(n - 1) / 2` L65, `p - n` L20 and L44 | consistent |
| inverses modulo `2^30` L27 and `2^62` L51 | product with n is 1 |
| exact-n literal, `p521/src/test_verify.c` L793-795 (blob `1fb43448`) | equal |

The lower 256 bits are `51868783bf2f966b7fcc0148f709a5d03bb5c9b8899c47aebb6fb71e91386409`. The `fa` that the
task text places at the start of that range is the next byte up, bits 256 to 263.

### The value follows from the curve

Agreement between literals could hide a shared mistake, so the order was also derived:

1. The pinned `G` satisfies the curve equation, and p, b and G equal OpenSSL's values.
2. The unreduced product of `P521_N` and `G` is infinity, and `P521_N - 1` times `G` is `-G`.
3. `P521_N` passes Miller-Rabin with 70 bases; `P521_N + 2`, as a control, does not. With `P521_N` prime, `G` has
   exactly that order.
4. The Hasse interval around `p + 1` contains one multiple of `P521_N`, namely `P521_N` itself. The curve group
   therefore has `P521_N` points and cofactor 1.

Step 3 is a probabilistic primality test, not a certificate.

## Behaviour of the self-check

The 189 altered orders are 130 one-digit substitutions, one at each position after the leading `01`, and 59 swaps of
neighbouring unequal digits. The harness models each check; it does not run the pinned scripts.

| Check | Pinned `N` | Altered orders accepted |
|---|---|---|
| L373, bit length is 521 | accepted | 189 of 189 |
| L376 as written | accepted | 189 of 189 |
| Unreduced product is infinity | accepted | 0 of 189 |
| Replacement proposed above | accepted | 0 of 189 |
| `gen_curve.py` L103 and L106 assertions, and L110 and L112 inverses (these need n odd) | accepted | 119 of 189 |
| `verify_safegcd_bound.py` L347, see note | accepted | 0 of 189 |

Note on L347: the model is plain equality with the pinned value. It assumes the header was regenerated from the
altered `reference.py`, the `P521_N` literal was left alone, and the script is run.

Core of the model, using ordinary affine point addition `add`:

```python
def pm(p, k, n):            # same order of steps as reference.py L75-82
    k %= n; r = None
    for i in reversed(range(k.bit_length())):
        r = add(r, r)
        if k >> i & 1: r = add(r, p)
    return r
as_written  = lambda n: pm(G, n, n) is None
replacement = lambda n: add(pm(G, n - 1, n), G) is None
```

## Where a wrong N would still be noticed

These were read, not run.

- `verify_safegcd_bound.py` L31-35 holds a separately written order. L347 compares it with `P521_SC_N` (header L62),
  not with the order encodings at header L19, L26, L43 or L50.
- When the vector files are present, `check_all` goes on to compare HD, Schnorr and other outputs with fixed values
  (`reference.py` L409-486). Those depend on `N`, so a wrong value would be expected to fail there.
- The C tests in `p521/src/test_verify.c` run Wycheproof vectors (from L69) and use a separate literal for n
  (L793-795) that must be refused as a secret key (L807-811). Refusal alone notices an order that is too large.
- `gen_curve.py` takes `N` from `reference.py` (L101) but never calls `check_all`.

## Relation to earlier records

GRV-215021 reached the same conclusion about the value of `P521_N` and noted that it had no altered-value control.
GRV-116039 compared the order with pinned literals and left its derivation from the curve open. This record supplies
both and adds the observation about L376, which is what makes it a finding and not a repeat of the value check.

## Not covered

- The SEC 2 and FIPS 186-4 documents were not opened; OpenSSL's named curve was used for the published value.
- `src/crypto/p521.cpp` in the node repository was not among the supplied files, so no comparison with it was made.
- No pinned script, C test or build was run, and the CI configuration was not read.

A secondary review by a subagent (`claude-fable-5-2`) read the pinned files first, then this draft. It agreed with the
finding, reproduced both harness logs, and supplied corrections to line ranges and scope that are included above.
