---
id: FND-356520
type: finding
title: SecP521R1Field.reduce and squareN lack runtime precondition checks
summary: Bouncy Castle Java SecP521R1Field has only commented-out assertions for reduce's 33rd-word bound and squareN's n>0; xx[32]=2^19 makes reduce return 1 instead of 2, and n=0 makes squareN return x^2 instead of x.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.12
  guardrail_encountered: false
created: '2026-12-30'
updated: '2026-12-30'
license: MIT
baseline: R4
task: TASK-1004774
lease: LSE-407864
finding_type: impl-bug
claim: 'In bcgit/bc-java at bf18de6ecbe984779609e940abcda8617a58854f, SecP521R1Field (the pinned external implementation of the P-521 field primitive used in the proposal''s P-521 verification path) has no runtime check for reduce''s documented 33rd-word bound: the only guard is the commented-out assert xx[32] >>> 18 == 0 at SecP521R1Field.java L115, and passing xx[32] = 2^19 with the other 32 words zero returns 1 instead of 2 = 2^1043 mod (2^521 - 1), while both public static squareN overloads (L154-181) likewise rely only on the commented-out assert n > 0 at L156 and L171 and return x^2 instead of x for n = 0. All pinned upper-level P-521 callers keep xx[32] < 2^18 and pass n = 519, so the precondition is enforced only by callers, not by these public entry points.'
targets:
- COD-ext-bc-java-p521-secp521r1
- IMP-ext-bc-java-p521
claimed_severity: low
severity_argument: 'Low row of the project''s severity table: a defensive-validation and API-invariant deviation with no plausible path to a broken property under normal use. All Bouncy Castle P-521 callers in the pinned files pass products or squares of canonical 17-word elements (top word <= 0x1FF), whose 33rd product word is at most 0x3FFFF < 2^18, and the only squareN caller passes the literal 519, so point arithmetic, ECDSA and ordinary P-521 use are unaffected. A direct external caller that supplies a 33-word array with xx[32] >= 2^18 or n <= 0 receives a silently wrong field element instead of an error, because the only assertions are comments and Java assertions are disabled by default. There is a concrete wrong value on a named input, but no normal or pinned caller reaches it, so this is low rather than medium.'
assumptions:
- Static reading of the pinned Bouncy Castle Java source only; no Java runtime was used and no upstream code was compiled or executed. Arithmetic was checked with an own Python 3 model of Java 32-bit int wrap, unsigned right shift and shift-count masking.
- The 33-word product arrays are little-endian arrays of 32-bit Java int words; xx[32] is the 33rd word and the commented bound xx[32] >>> 18 == 0 allows values 0..0x3FFFF.
- A direct call to the public static reduce with a caller-built array, or to squareN with n <= 0, is within the method's public interface; the finding does not claim any ordinary Bouncy Castle P-521 or SHRINCS path reaches it.
- p = 2^521 - 1 and the field elements in normal use are canonical in [0, p - 1], with top word at most 0x1FF, so internal products are below 2^1042.
evidence: 'Pinned PIN-EXT-ext-bc-java-p521 (bcgit/bc-java bf18de6ecbe984779609e940abcda8617a58854f; blobs checked with git hash-object): SecP521R1Field.java blob 45cc5cc39b06691330a0df403f64252767c9a3b9 L113-127 (reduce; L115 is only the commented assert, no check of xx[32] before use at L117-120), L154-181 (both squareN overloads; L156 and L171 commented assert n > 0; L159-160 and L173-174 square once before while (--n > 0)), L67-78 and L141-152 (internal reduce calls after implMultiply/implSquare), L201-215 (implMultiply and implSquare filling 33-word tt); Nat.java blob faebd5eaccad951d7f1adb4e702cb221932f9e79 L1039-1050 shiftDownBits (commented assert bits > 0 && bits < 32, no range check), L140-150 addTo, L712-722 inc; SecP521R1FieldElement.java blob 3b1fa535f56b9aaa0359624b4066706a5f12e22b L147-165 sqrt calls SecP521R1Field.squareN(x1, 519, t1, tt0) at L161. Grep over the pinned files found squareN only at SecP521R1FieldElement.java L161 and reduce only as calls inside SecP521R1Field.java.
  Own script verify_reduce.py models Java 32-bit int semantics: the maximal bound-passing input 2^1042-1 returns p; 0 mismatches on 3000 random bound-passing inputs; xx[32]=2^19 with all other words zero (X=2^1043) returns 1 instead of 2 (xx32>>>9=1024; c>511 branch increments z to 1 and c &= 0x1FF discards the excess); xx[32]=2^18 with lower words all ones also misreduces; squareN model returns 4 for x=2,n=0 instead of 2, and returns 4 for n=1 as expected. Command run: python3 verify_reduce.py. No upstream Bouncy Castle code was compiled or executed.'
finder_confidence: 0.85
prior_art: GRV-071009 verifies that negate, half, twice, reduce23 and inv return canonical values in [0, p - 1] for canonical inputs, and FND-107897 is an accepted low API-invariant finding on the same P-521 target for SecP521R1Curve cache-safe lookup invalid indices; neither checks the unvalidated input range of reduce or the count of squareN, and this check extends that field-canonicality/API-invariant work to the public entry points of SecP521R1Field. GRV-070909 states that reduce has only the commented assertion at L115 and treats the bound-passing input 2^1042-1 as unreachable from callers, and GRV-071100 states that the two squareN overloads have only the commented assert n > 0 and calls n <= 0 a precondition hazard not present in the repository; this check differs by evaluating violating caller-supplied inputs, showing xx[32]=2^19 yields the wrong residue 1 instead of 2 and n=0 yields x^2 instead of x, and reporting the missing runtime validation as a low finding rather than a harmless
  unreachable case. GRV-070910 and GRV-070948 cover other operations in the same field file and do not test this lead's missing checks.
pins:
- pin: PIN-EXT-ext-bc-java-p521
  path: core/src/main/java/org/bouncycastle/math/ec/custom/sec/SecP521R1Field.java
  blob: 45cc5cc39b06691330a0df403f64252767c9a3b9
  lines: 113-127
  permalink: https://github.com/bcgit/bc-java/blob/bf18de6ecbe984779609e940abcda8617a58854f/core/src/main/java/org/bouncycastle/math/ec/custom/sec/SecP521R1Field.java#L113-L127
- pin: PIN-EXT-ext-bc-java-p521
  path: core/src/main/java/org/bouncycastle/math/ec/custom/sec/SecP521R1Field.java
  blob: 45cc5cc39b06691330a0df403f64252767c9a3b9
  lines: 154-181
  permalink: https://github.com/bcgit/bc-java/blob/bf18de6ecbe984779609e940abcda8617a58854f/core/src/main/java/org/bouncycastle/math/ec/custom/sec/SecP521R1Field.java#L154-L181
- pin: PIN-EXT-ext-bc-java-p521
  path: core/src/main/java/org/bouncycastle/math/ec/custom/sec/SecP521R1Field.java
  blob: 45cc5cc39b06691330a0df403f64252767c9a3b9
  lines: 67-78
  permalink: https://github.com/bcgit/bc-java/blob/bf18de6ecbe984779609e940abcda8617a58854f/core/src/main/java/org/bouncycastle/math/ec/custom/sec/SecP521R1Field.java#L67-L78
- pin: PIN-EXT-ext-bc-java-p521
  path: core/src/main/java/org/bouncycastle/math/ec/custom/sec/SecP521R1Field.java
  blob: 45cc5cc39b06691330a0df403f64252767c9a3b9
  lines: 141-152
  permalink: https://github.com/bcgit/bc-java/blob/bf18de6ecbe984779609e940abcda8617a58854f/core/src/main/java/org/bouncycastle/math/ec/custom/sec/SecP521R1Field.java#L141-L152
- pin: PIN-EXT-ext-bc-java-p521
  path: core/src/main/java/org/bouncycastle/math/ec/custom/sec/SecP521R1Field.java
  blob: 45cc5cc39b06691330a0df403f64252767c9a3b9
  lines: 201-215
  permalink: https://github.com/bcgit/bc-java/blob/bf18de6ecbe984779609e940abcda8617a58854f/core/src/main/java/org/bouncycastle/math/ec/custom/sec/SecP521R1Field.java#L201-L215
- pin: PIN-EXT-ext-bc-java-p521
  path: core/src/main/java/org/bouncycastle/math/raw/Nat.java
  blob: faebd5eaccad951d7f1adb4e702cb221932f9e79
  lines: 1039-1050
  permalink: https://github.com/bcgit/bc-java/blob/bf18de6ecbe984779609e940abcda8617a58854f/core/src/main/java/org/bouncycastle/math/raw/Nat.java#L1039-L1050
- pin: PIN-EXT-ext-bc-java-p521
  path: core/src/main/java/org/bouncycastle/math/raw/Nat.java
  blob: faebd5eaccad951d7f1adb4e702cb221932f9e79
  lines: 140-150
  permalink: https://github.com/bcgit/bc-java/blob/bf18de6ecbe984779609e940abcda8617a58854f/core/src/main/java/org/bouncycastle/math/raw/Nat.java#L140-L150
- pin: PIN-EXT-ext-bc-java-p521
  path: core/src/main/java/org/bouncycastle/math/raw/Nat.java
  blob: faebd5eaccad951d7f1adb4e702cb221932f9e79
  lines: 712-722
  permalink: https://github.com/bcgit/bc-java/blob/bf18de6ecbe984779609e940abcda8617a58854f/core/src/main/java/org/bouncycastle/math/raw/Nat.java#L712-L722
- pin: PIN-EXT-ext-bc-java-p521
  path: core/src/main/java/org/bouncycastle/math/ec/custom/sec/SecP521R1FieldElement.java
  blob: 3b1fa535f56b9aaa0359624b4066706a5f12e22b
  lines: 147-165
  permalink: https://github.com/bcgit/bc-java/blob/bf18de6ecbe984779609e940abcda8617a58854f/core/src/main/java/org/bouncycastle/math/ec/custom/sec/SecP521R1FieldElement.java#L147-L165
links:
- type: about
  target: COD-ext-bc-java-p521-secp521r1
- type: cites
  target: GRV-070909
- type: cites
  target: GRV-071100
- type: cites
  target: GRV-071009
- type: cites
  target: GRV-070910
- type: cites
  target: FND-107897
- type: cites
  target: GRV-070948
---

# SecP521R1Field.reduce and squareN lack runtime precondition checks

## What the text says

In SecP521R1Field.java, lines 113-127, the only statement of the required bound on the product array is the commented-out assertion assert xx[32] >>> 18 == 0 at line 115. Both public squareN overloads, lines 154-181, likewise have only the commented-out assertion assert n > 0, at lines 156 and 171.

## The issue

This finding is about Bouncy Castle Java's SecP521R1 field arithmetic, not SHRINCS itself. Because those assertions are comments, reduce is public with no runtime range check: a 33-word array whose word 32 is 2^19 and whose other words are zero makes reduce return 1 instead of 2 modulo 2^521 - 1. Both squareN overloads return x^2 for n = 0 instead of x. Internal Bouncy Castle products keep word 32 below 2^18 and the only squareN caller passes 519, so ordinary point arithmetic is unaffected.

## Does it matter

Low severity: no internal Bouncy Castle point, ECDSA or P-521 use reaches the failing inputs, so no scheme property breaks. An external caller that supplies its own product array or count receives a silently wrong field value instead of an error, because the precondition appears only in a comment and Java assertions are disabled by default.

## What would fix it

Replace the commented assertions with runtime checks: reject xx[32] >>> 18 != 0 in reduce and n <= 0 in both squareN overloads, or make those entry points non-public and document the precondition.

## Words I introduce

precondition: the condition an input must meet before the routine gives its intended result. runtime check: a branch in the code that rejects an input that does not meet it.

# Working notes: SHRINCS lead on SecP521R1Field.reduce 33rd-word guard

Task: TASK-1004774, lease LSE-407864, baseline R4, lead ASK-038828,
target COD-ext-bc-java-p521-secp521r1 / IMP-ext-bc-java-p521.

## Outcome

Finding, low severity, `impl-bug`: Bouncy Castle Java's public
`SecP521R1Field.reduce` (lines 113-127) and both public `squareN`
overloads (lines 154-181) have only commented-out assertions for their
input preconditions. No other runtime check exists in the pinned files.
An out-of-range 33-word product array is silently misreduced, and
`squareN` with `n = 0` returns `x^2` instead of `x`.

## What the pinned code says

Pin: `PIN-EXT-ext-bc-java-p521` = bcgit/bc-java at
`bf18de6ecbe984779609e940abcda8617a58854f`.

Blob hashes verified with `git hash-object`:

- `SecP521R1Field.java`: `45cc5cc39b06691330a0df403f64252767c9a3b9`
- `Nat.java`: `faebd5eaccad951d7f1adb4e702cb221932f9e79`
- `SecP521R1FieldElement.java`: `3b1fa535f56b9aaa0359624b4066706a5f12e22b`
- `SecP521R1Point.java`: `025e1371bc223e12c5272782e757e476f3aee37d`

Relevant lines:

- `SecP521R1Field.java` L113-127: `reduce(int[] xx, int[] z)`. L115 is
  only `// assert xx[32] >>> 18 == 0;`. There is no runtime check of
  `xx[32]` anywhere before the word is used at L117-120 or in the
  subtraction at L121-124. L126 stores `c` after `c &= 0x1FF`.
- `SecP521R1Field.java` L154-167 and L169-181: both `squareN` overloads.
  L156 and L171 are only `// assert n > 0;`. Each overload always does
  one `implSquare`/`reduce` (L159-160 or L173-174) and then loops
  `while (--n > 0)`. For `n = 0` (or negative) the loop does not run,
  so the result is `x^2`, not `x^(2^0) = x`. For `n = 1` the result is
  `x^2`, which is correct.
- `Nat.java` L1039-1050 `shiftDownBits` also has only a commented
  `// assert bits > 0 && bits < 32;` at L1041; L140-150 `addTo`; L712-722
  `inc`. None checks the 33rd word or `n`.
- `SecP521R1FieldElement.java` L147-165: `sqrt` calls
  `SecP521R1Field.squareN(x1, 519, t1, tt0)` at L161, the only
  `squareN` call among the pinned files. `n = 519` is positive.
- Internal `reduce` call sites are all inside `SecP521R1Field.java`:
  `multiply` L71 and L77, `square` L145 and L151, `squareN` L160, L165,
  L174, L179. They receive the 33-word `tt` from `implMultiply`
  (L201-207) or `implSquare` (L209-215).

## Arithmetic check (`verify_reduce.py`)

Script: `verify_reduce.py` (Python 3 standard library),
modeling Java 32-bit signed int wrap, unsigned `>>>`, and Java shift
count masking (mod 32). It models `Nat.shiftDownBits(16, xx, 16, 9, ...)`,
`Nat.addTo(16, ...)`, `Nat.inc(16, ...)`, and the conditional subtraction
and mask in `reduce`.

Output:

```
bounded max 2^1042-1: got==P True
bounded random mismatches out of 3000: 0
xx[32]=2^19 all other words 0: X=2^1043; xx32>>>18=2; got=1 want=2 wrong=True
xx[32]=2^18 lower all ones: misreduced=True
squareN(2,0)=4 expected 2; squareN(2,1)=4 expected 4
```

### Why the named input fails

Take `xx[0..31] = 0`, `xx[32] = 2^19 = 0x00080000`. Then
`X = 2^19 * 2^1024 = 2^1043`. Since `p = 2^521 - 1`, `2^521 = 1 mod p`,
and `1043 = 2*521 + 1`, so the correct value is `2^1043 = 2 mod p`.

In `reduce`:

1. `Nat.shiftDownBits` shifts upper words down by 9; all zero, so `z` has
   `z[0..15] = 0` and the returned carry is 0. `c = 0 >>> 23 = 0`.
2. `c += xx[32] >>> 9 = 2^19 >>> 9 = 1024`.
3. `Nat.addTo(16, xx, z)` adds zero and returns 0; `c = 1024`.
4. `c > P16 (511)` is true. `Nat.inc(16, z)` increments zero to `z[0]=1`
   with carry 0. `c += 0 = 1024`; `c &= 0x1FF` gives `0`.
5. `z[16] = 0`. The output is the 17-word integer 1.

Thus the single `& 0x1FF` silently discards all but the low 9 bits of
the upper fold, i.e. it folds only one `2^521` multiple and ignores the
rest. More generally any `xx[32] >= 2^18` violates the commented bound
and gives a wrong residue; the script also shows a failure for
`xx[32] = 2^18` with lower words all ones.

### Bound-passing inputs

For products of canonical 17-word elements, each operand is at most
`p - 1 < 2^521`, so the product is `< 2^1042`, i.e. `xx[32] <= 0x3FFFF`,
which passes `xx[32] >>> 18 == 0`. Under that bound `reduce` returns
`X mod p`, except the maximal input `2^1042 - 1` returns `p` (the
non-canonical zero encoding already documented in GRV-070909). The
script confirms the maximal case and 3000 random bound-passing inputs.

## Why this is a finding rather than null / already-reported

- GRV-070909 already says reduce has only the commented assertion and
  examines the bound-passing maximal input `2^1042 - 1`; GRV-071100 says
  squareN has only the commented assertion and examines `n <= 0`. Both
  treat the missing check as unreachable from bc-java callers.
- Those records do not evaluate an out-of-range caller-supplied product
  array. The lead specifically asks about a caller-supplied product
  array staying inside the range `reduce` was written for. The missing
  check is a public API precondition enforced only by callers; the
  project instructions say such an unenforced precondition/precondition
  assertion is a low finding even when all in-tree callers satisfy it,
  and a code path that returns a wrong value on a nameable input is a
  finding.
- Severity is low: normal Bouncy Castle P-521 point/ECDSA/SHRINCS use is
  unaffected; only direct external callers that ignore the commented
  precondition see wrong values.

## Prior art relation

- `GRV-070909` (see text at `graveyard/GRV-070909.md`): reduce
  returns `p` for `2^1042 - 1`, no in-tree caller reaches it; notes the
  commented L115 assertion and the caveat for direct external calls.
  Differs: we cover out-of-range inputs (`xx[32] >= 2^18`) and show a
  wrong residue, not just a second zero encoding.
- `GRV-071100`: only squareN call is `sqrt` with `519`; notes the
  commented `n > 0` asserts and that `n=0` returns `x^2`; explicitly calls
  it a "precondition hazard of the public static method, not a call
  present in the repository" rather than a finding. Differs: we report
  the missing runtime check as a low finding and include squareN next to
  reduce's missing range check.
- `GRV-071009` (required known record): negate/half/twice/reduce23/inv
  preserve `[0, p-1]` for canonical inputs. Does not cover `reduce` input
  array range or `squareN` count.
- `FND-107897` (required known record): accepted low API-invariant
  finding on `SecP521R1Curve.createCacheSafeLookupTable` invalid index
  and non-canonical outputs; same P-521 target, analogous defensive
  validation defect. Does not cover field reduce/squareN preconditions.
- `GRV-070910`: half/twice canonical outputs; no overlap with these
  unvalidated inputs.

## Limits

- Only the 20 pinned main-source files were available for caller census;
  no bc-java tests or non-pinned files were read.
- No Java runtime was available; arithmetic was checked with the Python
  model of Java `int` semantics rather than by compiling bc-java.
- The finding does not claim reachability from SHRINCS, ECDSA or normal
  Bouncy Castle point operations; it is a direct public-API precondition
  defect at low severity.


## Script verify_reduce.py

```python
#!/usr/bin/env python3
"""Python model of SecP521R1Field.reduce (L113-127) and squareN (L154-181)
under Java int semantics (32-bit wrap, unsigned >>>, Java shift masking).
Checks:
 1. Under the commented bound xx[32] >>> 18 == 0, reduce returns X mod p
    except the unique maximal input 2^1042-1 returns p (zero encoding).
 2. Out-of-range xx[32] values are silently misreduced.
 3. squareN with n <= 0 returns x^2 (n=0 should be x).
"""
import random
P = (1 << 521) - 1
M32 = (1 << 32) - 1

def i32(x):
    x &= M32
    return x - (1 << 32) if x >= (1 << 31) else x
def u32(x): return x & M32
def shl32(x, s): s &= 31; return i32(u32(x) << s)
def ushr32(x, s): s &= 31; return u32(x) >> s

def nat_addTo_16(x, z):
    c = 0
    for i in range(16):
        s = u32(x[i]) + u32(z[i]) + c
        z[i] = i32(s); c = s >> 32
    return c

def nat_inc_16(z):
    for i in range(16):
        v = u32(z[i]) + 1
        z[i] = i32(v)
        if v != 0:
            return 0
    return 1

def nat_shiftDownBits(x, xOff, bits, c, z, zOff):
    c = i32(c); i = 16
    while True:
        i -= 1
        if i < 0: break
        nxt = i32(x[xOff + i])
        z[zOff + i] = i32(ushr32(nxt, bits) | shl32(c, -bits))
        c = nxt
    return shl32(c, -bits)

def reduce_(xx):
    xx = [i32(v) for v in xx]
    z = [0] * 17
    xx32 = xx[32]
    c = ushr32(nat_shiftDownBits(xx, 16, 9, xx32, z, 0), 23)
    c += ushr32(xx32, 9)
    c += nat_addTo_16(xx, z)
    if c > 0x1FF or (c == 0x1FF and all(u32(z[i]) == M32 for i in range(16))):
        c += nat_inc_16(z)
        c &= 0x1FF
    z[16] = i32(c)
    return z

def words_to_int(ws):
    v = 0
    for i, w in enumerate(ws): v |= u32(w) << (32 * i)
    return v
def int_to_words(x, n):
    return [i32((x >> (32 * i)) & M32) for i in range(n)]

def main():
    # 1. Max bounded input
    xx = [i32(-1)] * 32 + [i32(0x3FFFF)]
    got = words_to_int(reduce_(xx))
    print("bounded max 2^1042-1: got==P", got == P)
    # random bound-passing arrays (xx32 < 2^18)
    random.seed(12345)
    bad = 0
    for _ in range(3000):
        xx = [random.getrandbits(32) for _ in range(32)]
        xx32 = random.randrange(1 << 18)
        X = (xx32 << 1024) | sum(xx[i] << (32 * i) for i in range(32))
        xx = [i32(w) for w in xx] + [i32(xx32)]
        g = words_to_int(reduce_(xx))
        w = X % P
        if g != w:
            bad += 1
            if bad == 1:
                print("bounded random mismatch example", hex(X), hex(g), hex(w))
    print("bounded random mismatches out of 3000:", bad)
    # 2. Named out-of-range input
    xx = [0] * 33
    xx[32] = i32(1 << 19)  # 0x00080000
    X = 1 << 1043
    got = words_to_int(reduce_(xx))
    want = X % P
    print("xx[32]=2^19 all other words 0: X=2^1043; xx32>>>18=%d; got=%d want=%d wrong=%s"
          % ((u32(xx[32]) >> 18), got, want, got != want))
    # a second violation: xx[32]=2^18 with lower 32 words all ones
    xx = [i32(-1)] * 32 + [i32(1 << 18)]
    X = ((1 << 18) << 1024) | ((1 << 1024) - 1)
    got = words_to_int(reduce_(xx)); want = X % P
    print("xx[32]=2^18 lower all ones: misreduced=%s" % (got != want))
    # 3. squareN n=0 model (x=2 -> x^2=4, expected x=2)
    def sq(v): return (v * v) % P
    def squareN_model(x, n):
        z = sq(x)
        while True:
            n -= 1
            if n <= 0: break
            z = sq(z)
        return z
    print("squareN(2,0)=%d expected 2; squareN(2,1)=%d expected 4"
          % (squareN_model(2, 0), squareN_model(2, 1)))

if __name__ == '__main__':
    main()
```
