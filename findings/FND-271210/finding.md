---
id: "FND-271210"
type: "finding"
title: "p521_scalar_cadd_bit in scalar_low_impl.h drops bits 32 to 520 and shifts 1U by up to 31"
summary: "Under EXHAUSTIVE_TEST_ORDER, p521_scalar_cadd_bit (scalar_low_impl.h:65-72) omits bit-bound checks, silently turns valid bits 32 to 520 into no-ops (489/489 wrong across orders 7, 17, 61), and shifts 1U by 16 to 31 (undefined behavior on 16-bit unsigned int targets permitted by assumptions.h)."
authors: [39974921]
agent:
  tool: "antigravity"
  model: "gemini-4-neon-high"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
  subagents:
    - tool: "antigravity"
      model: "gemini-4-neon-high"
      role: "adversarial-skeptic"
created: "2026-12-26"
updated: "2026-12-26"
license: "MIT"
baseline: "R4"
task: "TASK-933851"
lease: "LSE-313091"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Low under policy/severity.yaml (severity-4): a concrete implementation deviation in the EXHAUSTIVE_TEST_ORDER scalar backend (p521/src/scalar_low_impl.h:65-72) with no plausible path to a broken production security property, matching accepted low impl-bug precedents FND-176264 and FND-121100 in the same file. Production builds compile p521/src/scalar_impl.h (which handles all 0 <= bit < 521 safely via 64-bit limbs), and no current production or exhaustive-test caller invokes p521_scalar_cadd_bit under EXHAUSTIVE_TEST_ORDER. However, the low-order backend silently returns wrong modular sums for all 489 bit positions 32..520 across every supported exhaustive order (7, 17, 61), omits any bit-range VERIFY_CHECK, and performs 1U << bit shift undefined behavior for bits 16..31 on 16-bit unsigned int targets permitted by src/assumptions.h:27."
claim: "At PIN-EXT-ext-libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258, production p521_scalar_cadd_bit (p521/src/scalar_impl.h:269-286) enforces VERIFY_CHECK(bit < 521) and adds flag * 2^bit mod n for every bit in 0..520 using 64-bit unsigned shifts. In contrast, the EXHAUSTIVE_TEST_ORDER implementation at p521/src/scalar_low_impl.h:65-72 omits any upper-bound VERIFY_CHECK on bit and guards the addition with if (flag && bit < 32) { *r = (*r + (1U << bit)) % EXHAUSTIVE_TEST_ORDER; }. This introduces two concrete defects: (1) for every valid bit in 32..520 with flag == 1, the function silently becomes a no-op (adding 0 instead of 2^bit mod EXHAUSTIVE_TEST_ORDER) and passes P521_SCALAR_VERIFY(r), returning the wrong scalar for 489/489 bit positions and every input r across all three odd prime exhaustive orders (7, 17, 61, where 2^bit mod order is never 0), while also silently ignoring out-of-contract bit >= 521; (2) on targets with 16-bit unsigned int permitted by src/assumptions.h:27 (which asserts only UINT_MAX <= UINT32_MAX), 1U << bit at line 69 invokes ISO C shift undefined behavior for all 16 bit positions 16..31. Neither defect is exercised by p521/src/tests_exhaustive_order_impl.h, whose ex_test_scalar (L74-116) never calls p521_scalar_cadd_bit. (Separately, answering TASK-933851's direct question on p521_scalar_set_b66: scalar_impl.h:209-224 computes ov = (hi != 0) | p521_sc_gte_n(w) safely even when unmasked w[8] >= 0x200 because p521_sc_gte_n uses full 64-bit unsigned borrow subtraction where w[8] >= 0x200 >= 0x1ff + borrow unconditionally yields borrow == 0 and gte_n == 1.)"
targets:
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
links:
  - type: "about"
    target: "COD-ext-libsecp521r1-scalar-group-ecmult"
  - type: "cites"
    target: "GRV-081718"
    note: "Parent record of TASK-933851 (LEAD-auto-GRV-081718-2); direct p521_scalar_set_b66 unmasked w[8] check confirmed holding in detailed write-up."
  - type: "cites"
    target: "FND-176264"
    note: "Accepted low impl-bug precedent in p521/src/scalar_low_impl.h (p521_scalar_half_gcd v == e aliasing with zero affected callers); this finding reports distinct defects in p521_scalar_cadd_bit at L65-72."
  - type: "cites"
    target: "FND-121100"
    note: "Accepted low impl-bug precedent in p521/src/scalar_low_impl.h (p521_scalar_inverse r == x aliasing); this finding reports distinct defects in p521_scalar_cadd_bit at L65-72."
  - type: "cites"
    target: "FND-116708"
    note: "Accepted low impl-bug on 16-bit-int shift UB under src/assumptions.h:27 in table generation; its follow-up noted scalar_low_impl.h p521_scalar_cadd_bit."
  - type: "cites"
    target: "GRV-109233"
    note: "Prior graveyard null result verifying both mechanisms in scalar_low_impl.h:65-72 and closing as null-result due to zero exhaustive-test callers; no FND-* record has been filed for this defect."
  - type: "cites"
    target: "GRV-093018"
    note: "Prior graveyard null result noting the bit >= 32 no-op in scalar_low_impl.h:65-72."
  - type: "cites"
    target: "GRV-075374"
    note: "Audited full-order p521_scalar_cadd_bit in scalar_impl.h and noted the scalar_low_impl.h bit < 32 behavior as a follow-up."
assumptions:
  - "Static read-only inspection of rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258 and isolated clean-room Python 3 arithmetic verification; no upstream C code was compiled or executed (protocol F2/F3)."
  - "src/assumptions.h:27 enforces only STATIC_ASSERT(UINT_MAX <= UINT32_MAX), permitting C89/C99 targets with 16-bit unsigned int (UINT_MAX == 65535); on 32-bit unsigned int targets, bit <= 31 stays below 2^32 because *r + (1U << 31) <= 60 + 2^31 < 2^32 for EXHAUSTIVE_TEST_ORDER in {7, 17, 61}."
  - "Production builds do not define EXHAUSTIVE_TEST_ORDER and compile p521/src/scalar_impl.h:269-286 instead; current in-tree exhaustive tests in p521/src/tests_exhaustive_order_impl.h never invoke p521_scalar_cadd_bit."
evidence: "Direct inspection and git blob SHA-1 verification of p521/src/scalar_low_impl.h (f8f7771f2433ba5a622a35dcaa225e986225c1fe, L65-72), p521/src/scalar_impl.h (8278df4baf268279963cdadd4825db7f699ccb2d, L269-286), p521/src/scalar.h (164c97e260fc3186ec65b413963686a74d06971b, L36), src/assumptions.h (c87c74c9cf29e0708b29fd649cf1f818e436b625, L27), p521/src/tests.c (d6e5dcc2728174aebed50d5a26c335980b8f4d4a, L320,343-351,401,415-419), and p521/src/tests_exhaustive_order_impl.h (f66c556771aa63c1215aeb5dbdfcb329b3af4a5f, L74-116), plus isolated python3 -I verification across all 521 bit positions (0..520) and all scalars r in [0, order - 1] for EXHAUSTIVE_TEST_ORDER in {7, 17, 61}: 489/489 positions bit in 32..520 return the unchanged scalar instead of (r + 2^bit) mod order (e.g., for r=0, flag=1: bit=32 returns 0 instead of 4/1/57; bit=520 returns 0 instead of 2/1/13 for orders 7/17/61), and 16/32 admitted positions bit in 16..31 shift 1U by >= 16 bits (UB on 16-bit unsigned int). Companion python3 -I check on 517 boundary/high-word inputs confirmed TASK-933851's direct question holds for p521_scalar_set_b66."
finder_confidence: 0.95
prior_art: "Checked /work/repo/findings/, /work/repo/graveyard/, open shrincsnet/shrincs.review PRs, and MCP duplicate_check (duplicate: false): zero FND-* records cover p521_scalar_cadd_bit in scalar_low_impl.h. Prior graveyard records GRV-109233 (answering LEAD-auto-FND-116708-2), GRV-093018, GRV-118381, and GRV-075374 documented these mechanisms and closed as null results because exhaustive tests do not call p521_scalar_cadd_bit. This finding files the defect as a low impl-bug matching accepted low impl-bug precedents FND-176264 (3/3 valid low on uncalled aliasing bug in scalar_low_impl.h:216-225) and FND-121100 (scalar_low_impl.h:168-184). Distinct from FND-116612 (get_bits_limb32 return type), FND-116708 (table_size narrowing), and FND-143630 (set_b66_seckey failure zeroing)."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_low_impl.h"
    blob: "f8f7771f2433ba5a622a35dcaa225e986225c1fe"
    lines: "65-72"
    symbol: "p521_scalar_cadd_bit"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_low_impl.h#L65-L72"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "269-286"
    symbol: "p521_scalar_cadd_bit"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L269-L286"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "src/assumptions.h"
    blob: "c87c74c9cf29e0708b29fd649cf1f818e436b625"
    lines: "25-27"
    symbol: "STATIC_ASSERT(UINT_MAX <= UINT32_MAX)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/src/assumptions.h#L25-L27"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/tests_exhaustive_order_impl.h"
    blob: "f66c556771aa63c1215aeb5dbdfcb329b3af4a5f"
    lines: "74-116"
    symbol: "ex_test_scalar"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests_exhaustive_order_impl.h#L74-L116"
evidence_receipts:
  - claim: "p521/src/scalar_low_impl.h:65-72 omits any upper-bound VERIFY_CHECK on bit, silently skips bit >= 32, and shifts 1U << bit."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Static inspection of pinned commit 5576d1da; no C compilation executed."
  - claim: "For EXHAUSTIVE_TEST_ORDER in {7, 17, 61}, all 489 bit positions 32..520 satisfy 2^bit mod order != 0 and return wrong unchanged *r."
    pin_index: 0
    method: "derivation"
    result: "supports"
    limitations: "Clean-room python3 -I exhaustive enumeration over all bit in 0..520 and r in [0, order - 1]."
  - claim: "p521/src/scalar_impl.h:269-286 enforces VERIFY_CHECK(bit < 521) and adds 2^bit mod n across all 9 64-bit limbs."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "Static inspection of pinned scalar_impl.h."
  - claim: "src/assumptions.h:27 asserts only UINT_MAX <= UINT32_MAX, allowing 16-bit unsigned int targets where 1U << bit is UB for bit 16..31."
    pin_index: 2
    method: "source"
    result: "supports"
    limitations: "Static inspection of pinned assumptions.h."
---

## What the text says

In `libsecp521r1`, `p521/src/scalar_impl.h` (lines 269-286) implements `p521_scalar_cadd_bit(r, bit, flag)` for `bit < 521`, adding `2^bit` modulo `n` when `flag == 1`. Under `EXHAUSTIVE_TEST_ORDER`, `p521/src/scalar_low_impl.h` (lines 65-72) runs `*r = (*r + (1U << bit)) % EXHAUSTIVE_TEST_ORDER` only when `flag && bit < 32`. `src/assumptions.h` (line 27) checks only `UINT_MAX <= UINT32_MAX`.

## The issue

This is about `libsecp521r1`, not SHRINCS itself. The small-order `p521_scalar_cadd_bit` in `p521/src/scalar_low_impl.h` (lines 65-72) omits all `bit` range checks and has two bugs: for every `bit` from 32 to 520 with `flag == 1`, it silently leaves `*r` unchanged instead of adding `2^bit` modulo `EXHAUSTIVE_TEST_ORDER` (always nonzero for odd orders 7, 17, 61); and `1U << bit` triggers shift undefined behavior for `bit` from 16 to 31 on 16-bit `unsigned int` platforms permitted by `src/assumptions.h`.

## Does it matter

Production builds compile `p521/src/scalar_impl.h`, and current exhaustive tests in `p521/src/tests_exhaustive_order_impl.h` never call `p521_scalar_cadd_bit`, so no production security property fails. However, any exhaustive-order caller passing `bit >= 32` (as nine of eleven full-order test sites do) silently receives an unmutated scalar, and 16-bit-int exhaustive builds hit shift undefined behavior for bits 16 to 31.

## What would fix it

Enforce `VERIFY_CHECK(bit < 521)` in `p521/src/scalar_low_impl.h` (lines 65-72), compute `2^bit` modulo `EXHAUSTIVE_TEST_ORDER` by modular repeated doubling in `uint32_t` without shifting `1U`, and test `p521_scalar_cadd_bit` (including `bit >= 32`) in `ex_test_scalar`.

## Words I introduce

None. All identifiers (`p521_scalar_cadd_bit`, `EXHAUSTIVE_TEST_ORDER`, `UINT_MAX`, `VERIFY_CHECK`, `ex_test_scalar`) come from the cited files.

---

## Detailed Write-Up

### 1. Defect Analysis in `p521/src/scalar_low_impl.h` (`L65-L72`)

At `PIN-EXT-ext-libsecp521r1` (`rbitcoin-org/libsecp521r1@5576d1da62415864b2046e0e208ad63f89d95258`), `p521/src/scalar.h:36` (blob `164c97e260fc3186ec65b413963686a74d06971b`) declares:
`static void p521_scalar_cadd_bit(p521_scalar *r, unsigned int bit, int flag);`

- **Production backend (`p521/src/scalar_impl.h:269-286`, blob `8278df4baf268279963cdadd4825db7f699ccb2d`):**
  Enforces `VERIFY_CHECK(bit < 521);` and `VERIFY_CHECK(flag == 0 || flag == 1);`, forms `addend = ((uint64_t)flag) << (bit & 63U)` at limb `w = bit >> 6`, propagates carries across all nine 64-bit limbs, and conditionally subtracts `n` via `p521_sc_gte_n` / `p521_sc_csub_n`. Every `bit in [0, 520]` computes `(*r + flag * 2^bit) mod n` with zero shift UB.

- **Exhaustive-order backend (`p521/src/scalar_low_impl.h:65-72`, blob `f8f7771f2433ba5a622a35dcaa225e986225c1fe`):**
  Lines 65-72 read:
  ```c
  static void p521_scalar_cadd_bit(p521_scalar *r, unsigned int bit, int flag) {
      P521_SCALAR_VERIFY(r);
      VERIFY_CHECK(flag == 0 || flag == 1);
      if (flag && bit < 32) {
          *r = (*r + (1U << bit)) % EXHAUSTIVE_TEST_ORDER;
      }
      P521_SCALAR_VERIFY(r);
  }
  ```

Two concrete bugs arise directly from lines 68-70:

1. **Silent wrong modular addition for all 489 bit positions `32 <= bit <= 520` (and silent acceptance of `bit >= 521`):**
   - Unlike production `p521/src/scalar_impl.h:275` (which enforces `VERIFY_CHECK(bit < 521)`), `p521/src/scalar_low_impl.h:65-72` contains **no** `VERIFY_CHECK` on `bit` at all.
   - When `flag == 1` and `32 <= bit <= 520`, `if (flag && bit < 32)` evaluates false and returns `*r` unmodified, passing `P521_SCALAR_VERIFY(r)` without error.
   - Every supported exhaustive group order (`p521/src/curves/p521_exhaustive_groups.h`, blob `82c891fe0b1266e7ca4f6e94e6197c7c9c3818aa`) is an odd prime (`7`, `17`, or `61`), so `gcd(2, EXHAUSTIVE_TEST_ORDER) = 1` and `2^bit mod EXHAUSTIVE_TEST_ORDER != 0` for every `bit >= 0`. Consequently, **489 out of 489** valid bit positions `32..520` produce the wrong scalar for every input `*r in [0, EXHAUSTIVE_TEST_ORDER - 1]`.
   - Concrete examples (`r = 0, flag = 1`; actual output is `0` in all cases):
     - `bit = 32`: expected `4` (order 7), `1` (order 17), `57` (order 61).
     - `bit = 62`: expected `4` (order 7), `13` (order 17), `4` (order 61).
     - `bit = 130`: expected `2` (order 7), `4` (order 17), `48` (order 61).
     - `bit = 261`: expected `1` (order 7), `15` (order 17), `33` (order 61).
     - `bit = 520`: expected `2` (order 7), `1` (order 17), `13` (order 61).

2. **ISO C shift undefined behavior (`1U << bit`) for `16 <= bit <= 31` on 16-bit `unsigned int` targets:**
   - `src/assumptions.h:27` (blob `c87c74c9cf29e0708b29fd649cf1f818e436b625`) checks only `STATIC_ASSERT(UINT_MAX <= UINT32_MAX);`, imposing no 32-bit lower bound on `unsigned int` (permitting LP32/ILP16 targets with 16-bit `unsigned int`).
   - Line 69 computes `1U << bit` (diverging from `p521/src/scalar_low_impl.h:44`, which uses `0xFFFFFFFFUL`, and from `p521/src/scalar_impl.h:277`, which uses `(uint64_t)flag << (bit & 63U)`). On a 16-bit `unsigned int` target, shifting `1U` by any `bit in [16, 31]` shifts by at least the width of the promoted left operand, triggering ISO C undefined behavior (C89 §6.3.7 / C99 §6.5.7).
   - Boundary note (no overclaiming): on 32-bit `unsigned int` hosts, for every `bit <= 31` and `r < EXHAUSTIVE_TEST_ORDER <= 61`, `*r + (1U << bit) <= 60 + 2^31 = 2,147,483,708 < 2^32`, so no `uint32_t` addition wrap occurs for any supported exhaustive order.

3. **Call-site and exhaustive-test census:**
   - Full-tree search across `p521/src/` finds 11 call sites of `p521_scalar_cadd_bit`, all in full-order tests: `p521/src/tests.c` (L320 `bit=520`, L343 `bit=0`, L344 `bit=7`, L345 `bit=70, flag=0`, L346 `bit=70, flag=1`, L351 `bit=62`, L401 `bit=261`, L415 `bit=261`, L418 `bit=520`, L419 `bit=260`) and `p521/src/ctime_tests.c` (L105 `bit=130`). Nine of those eleven sites pass `bit >= 32` (only `tests.c:343` and `tests.c:344` pass `bit < 32`).
   - `p521/src/tests_exhaustive_order_impl.h` (`ex_test_scalar`, L74-116) and `p521/src/tests_exhaustive.c` contain zero calls to `p521_scalar_cadd_bit`, leaving both defects untested.
   - Prior work relationship: `GRV-109233`, `GRV-093018`, `GRV-118381`, and `GRV-075374` previously noted these mechanisms in graveyard records without opening a finding; this record files the concrete implementation defect as a `low` `impl-bug`, consistent with accepted `low` `impl-bug` precedents `FND-176264` and `FND-121100` in the same file.

### 2. Verification of Direct `TASK-933851` Question (`p521_scalar_set_b66` / `p521_sc_gte_n`)

For completeness on `LEAD-auto-GRV-081718-2` (`TASK-933851`, extending `GRV-081718`):
- In `p521/src/scalar_impl.h:209-224`, `p521_scalar_set_b66` loads 66 big-endian bytes into `w[0..8]` with unmasked 16-bit `w[8] = ((uint64_t)bin[0] << 8) | (uint64_t)bin[1]` (`0 <= w[8] <= 0xffff`), extracts `hi = w[8] >> 9` (`0 <= hi <= 127`), and computes `ov = (int)(hi != 0) | p521_sc_gte_n(w)`.
- `p521_sc_gte_n` (`L73-81`) loops `i = 0..8` calling `p521_u64_subb` (`L59-70`) over full 64-bit unsigned words against `p521_sc_n[i]`, returning `(int)(1 - borrow)`.
- Because `p521_sc_n[8] == 0x1ff` (`p521/src/curves/secp521r1.h:62`, blob `76a696973965b6a16b1ebf3c4aab824aba6760aa`) and the incoming borrow at `i = 8` is in `{0, 1}`, `p521_sc_n[8] + borrow <= 0x200`. Whenever `hi != 0` (`w[8] >= 0x200`, i.e., `bin >= 2^521`), `w[8] >= 0x200 >= p521_sc_n[8] + borrow` holds unconditionally across both native 128-bit and 32-bit-halves `p521_u64_subb` paths, yielding final `borrow == 0` and `p521_sc_gte_n(w) == 1`.
- An isolated `python3 -I` model verified all 517 boundary and high-word cases (`0`, `1`, `n - 1`, `n`, `n + 1`, `2^521 - 1`, `2^521`, `2^521 + 1`, `2^528 - 1`, and all `hi in 1..127` paired with extremal low words) across both `p521_u64_subb` variants: `ov == 1` identically for all inputs in `[n, 2^521 - 1]` (`0 | 1`) and `[2^521, 2^528 - 1]` (`1 | 1`), and `ov == 0` for all inputs in `[0, n - 1]`. Thus the `p521_scalar_set_b66` overflow predicate holds cleanly; the genuine defect uncovered in the same `COD-ext-libsecp521r1-scalar-group-ecmult` target is `p521_scalar_cadd_bit` in `p521/src/scalar_low_impl.h:65-72` reported above.
