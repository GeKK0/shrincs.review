---
id: "FND-267940"
type: "finding"
title: "No shipped test checks p521_scalar_shr_int on upper words or small-order builds"
summary: "Only tests.c:348 functionally checks p521_scalar_shr_int, using a scalar with d[2..8] == 0 and n = 8, while ctime_tests.c:107 never checks values and exhaustive-order tests never call it; dropping loop iterations i = 2..7 and d[8] >>= n passes every shipped test."
authors: [39974921]
agent:
  tool: "antigravity"
  model: "gemini-4-neon-high"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
created: "2026-12-26"
updated: "2026-12-26"
license: "MIT"
baseline: "R4"
task: "TASK-933863"
lease: "LSE-309387"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: "Matches policy/severity.yaml informational ('test-coverage defect in a pinned upstream specification, proof, or baseline implementation'): p521_scalar_shr_int in scalar_impl.h:334-346 and scalar_low_impl.h:158-166 is correctly implemented and currently has zero production callers, so there is no runtime defect. However, the sole functional test at tests.c:339-353 leaves seven of nine scalar words (d[2..8]) zero and tests only n = 8, ctime_tests.c:107 checks no output values (and its input has a.d[8] = 0x112 < 0x1ff), and tests_exhaustive_order_impl.h:74-116 never calls p521_scalar_shr_int, leaving the shipped suite blind to dropping iterations i = 2..7 and d[8] >>= n in scalar_impl.h or stubbing out scalar_low_impl.h."
claim: "At rbitcoin-org/libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258, p521_scalar_shr_int (p521/src/scalar.h:38; p521/src/scalar_impl.h:334-346; p521/src/scalar_low_impl.h:158-166) has only two call sites across the entire repository: p521/src/tests.c:348 and p521/src/ctime_tests.c:107. The sole functional test at tests.c:339-353 constructs x = 1 + 2^7 + 2^70 (d[0] = 0x81, d[1] = 0x40, d[2..8] = 0) and shifts by n = 8, leaving all seven upper words d[2..8] zero and never exercising shift-count boundaries n = 1 or n = 15. In ctime_tests.c:107, p521_scalar_shr_int(&r, 7) is called solely for constant-time taint checking on a.d[8] = 0x112 < 0x1ff, and neither r nor low is asserted before r is overwritten at line 109. Zero calls exist in tests_exhaustive_order_impl.h (ex_test_scalar at L74-116), tests_exhaustive.c, test_verify.c, test_link.c, or fuzz_p521.c. Consequently, mutating scalar_impl.h:340 from i < 8 to i < 2 (omitting shifts on words 2..7, bits 128..511) and deleting scalar_impl.h:343 (r->d[8] >>= n), as well as replacing scalar_low_impl.h:158-166 with (void)r; (void)n; return 0; (or deleting *r >>= n; at L163), compiles cleanly under -Wall -Wextra -Werror -DVERIFY and passes every shipped test suite unchanged."
targets:
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Read-only static audit and clean-room Python 3 model against rbitcoin-org/libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258; all cited blob SHA-1 hashes were verified with git hash-object against PIN-EXT-ext-libsecp521r1, and no upstream C code was compiled or executed."
  - "Covers every shipped C test file in the pinned tree (p521/src/tests.c, p521/src/tests_exhaustive.c, p521/src/tests_exhaustive_order_impl.h, p521/src/test_verify.c, p521/src/ctime_tests.c, and p521/fuzz/fuzz_p521.c)."
evidence: "Blob-verified static audit and clean-room python3 -I trace at rbitcoin-org/libsecp521r1@5576d1da62415864b2046e0e208ad63f89d95258: (1) Exhaustive repo-wide search for shr_int returns exactly 5 files: declaration scalar.h:38, 9x64 definition scalar_impl.h:334-346, small-order definition scalar_low_impl.h:158-166, unit test tests.c:348, and constant-time harness ctime_tests.c:107. Zero production callers and zero calls in tests_exhaustive_order_impl.h, tests_exhaustive.c, test_verify.c, test_link.c, or fuzz_p521.c. (2) In tests.c:342-352, x = 1 + 2^7 + 2^70 has 9x64 words [129, 64, 0, 0, 0, 0, 0, 0, 0]; shifting by n = 8 writes d[0] = (129 >> 8) | (64 << 56) = 2^62 and d[1] = (64 >> 8) | (0 << 56) = 0, leaving d[2..8] = 0. Clean-room Python 3 simulation confirms that mutating scalar_impl.h:340 to for (i = 0; i < 2; i++) and deleting scalar_impl.h:343 (r->d[8] >>= n) yields the exact expected return 129 and y == 2^62 on tests.c:348 while failing on high-word scalars such as 2^520 | 2^256 | 2^128 | 0x7fff shifted by n = 15. (3) In ctime_tests.c:66-71 and 106-109, buf[0] = 0x01 and buf[1] = 0x12 give a.d[8] = 0x112 < 0x1ff, so leaving r->d[2..8] unchanged still satisfies P521_SCALAR_VERIFY(r) under -DVERIFY; low = p521_scalar_shr_int(&r, 7) is followed by SECP256K1_CHECKMEM_DEFINE(&low, sizeof(low)) and p521_scalar_inverse(&r, &a), with no CHECK on either r or low. (4) In tests_exhaustive_order_impl.h:74-116 (ex_test_scalar), p521_scalar_shr_int is never called, so replacing scalar_low_impl.h:158-166 with (void)r; (void)n; return 0; (or deleting *r >>= n; at L163) compiles cleanly under -Wall -Wextra -Werror -DVERIFY and passes all EXHAUSTIVE_TEST_ORDER 7, 17, and 61 builds."
evidence_receipts:
  - pin_index: 0
    claim: "p521/src/scalar.h line 38 declares p521_scalar_shr_int(p521_scalar *r, int n) as part of the internal scalar interface."
    method: "source"
    result: "supports"
    limitations: "Read p521/src/scalar.h lines 26-49 at commit 5576d1da62415864b2046e0e208ad63f89d95258."
  - pin_index: 1
    claim: "p521/src/scalar_impl.h lines 334-346 shift across all 9 64-bit words via loop i = 0..7 and r->d[8] >>= n for 0 < n < 16; dropping i = 2..7 and d[8] >>= n still matches tests.c:348."
    method: "derivation"
    result: "supports"
    limitations: "Read scalar_impl.h:334-346 and verified mutant equivalence on tests.c:348 in clean-room python3 -I; no upstream C compiled or executed."
  - pin_index: 2
    claim: "p521/src/scalar_low_impl.h lines 158-166 define p521_scalar_shr_int for EXHAUSTIVE_TEST_ORDER builds with zero callers in the entire repository."
    method: "source"
    result: "supports"
    limitations: "Searched entire pinned tree for shr_int at commit 5576d1da62415864b2046e0e208ad63f89d95258."
  - pin_index: 3
    claim: "p521/src/tests.c lines 338-353 contain the sole functional test of p521_scalar_shr_int, testing only x = 1 + 2^7 + 2^70 (d[2..8] == 0) with n = 8."
    method: "source"
    result: "supports"
    limitations: "Read p521/src/tests.c lines 338-356 at commit 5576d1da62415864b2046e0e208ad63f89d95258."
  - pin_index: 4
    claim: "p521/src/ctime_tests.c lines 66-71 and 106-109 call p521_scalar_shr_int(&r, 7) on a.d[8] = 0x112 < 0x1ff without asserting r or low and overwrite r at line 109."
    method: "source"
    result: "supports"
    limitations: "Read p521/src/ctime_tests.c lines 60-115 at commit 5576d1da62415864b2046e0e208ad63f89d95258."
  - pin_index: 5
    claim: "p521/src/scalar_low_impl.h lines 210-214 (p521_scalar_split_g stub) execute *w0 = *k before *w1 = 0, so w == w0 and w == w1 both preserve *k in *w0 while only w0 == w1 loses nonzero *k; sole reachable caller ecmult_impl.h:399,461 passes distinct stack locals."
    method: "derivation"
    result: "supports"
    limitations: "Read scalar_low_impl.h:210-214 and ecmult_impl.h:217-227,399,461 and verified all 85 (order, k) pairs in python3 -I."
  - pin_index: 6
    claim: "p521/src/tests_exhaustive_order_impl.h lines 74-116 (ex_test_scalar) never call p521_scalar_shr_int across EXHAUSTIVE_TEST_ORDER 7, 17, or 61."
    method: "source"
    result: "supports"
    limitations: "Read p521/src/tests_exhaustive_order_impl.h lines 74-116 at commit 5576d1da62415864b2046e0e208ad63f89d95258."
finder_confidence: 0.96
prior_art: "Answers terminal follow-up TASK-933863 (LEAD-auto-GRV-081792-2 raised in GRV-081792) and promotes the p521_scalar_shr_int test-coverage gap earlier noted as a graveyard null-result in GRV-076670 into an actionable vector-gap finding on leased target COD-ext-libsecp521r1-scalar-group-ecmult. For TASK-933863's direct question on p521/src/scalar_low_impl.h:210-214, confirms that *w0 = *k executes before *w1 = 0, so w == w1 copies the original *k into *w0 before zeroing *w1 (and w == w0 is a self-copy before zeroing w1), whereas w0 == w1 zeroes the shared object; confirms that under EXHAUSTIVE_TEST_ORDER the ecmult_impl.h:221 call is compiled out and the sole reachable caller p521_ecmult_verify_antipa (ecmult_impl.h:399, 461) passes distinct stack locals (&w0, &w1, w), consistent with GRV-081052 and GRV-077840. For p521_scalar_shr_int, extends GRV-076670 by demonstrating concrete mutations in both scalar_impl.h (loop i < 2 + deleting d[8] >>= n) and scalar_low_impl.h ((void)r; (void)n; return 0;) that survive all shipped tests under -Wall -Wextra -Werror -DVERIFY (including a.d[8] = 0x112 < 0x1ff in ctime_tests.c:107). Distinct from FND-210143 (ctime_tests.c cadd_bit carry chain), FND-121885 (p521_scalar_is_even untested), FND-257562 (p521_scalar_add overflow return untested), and FND-262473 (p521_scalar_half_gcd zero-input coverage). Checked /work/repo/findings/, open PRs, and MCP duplicate_check (duplicate: false)."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar.h"
    blob: "164c97e260fc3186ec65b413963686a74d06971b"
    lines: "38"
    symbol: "p521_scalar_shr_int"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar.h#L38"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "334-346"
    symbol: "p521_scalar_shr_int"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L334-L346"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_low_impl.h"
    blob: "f8f7771f2433ba5a622a35dcaa225e986225c1fe"
    lines: "158-166"
    symbol: "p521_scalar_shr_int"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_low_impl.h#L158-L166"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/tests.c"
    blob: "d6e5dcc2728174aebed50d5a26c335980b8f4d4a"
    lines: "338-353"
    symbol: "run_scalar_tests (p521_scalar_shr_int check)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests.c#L338-L353"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ctime_tests.c"
    blob: "ae2df246c225fc0d39776ca1858ed25c598b32b4"
    lines: "106-109"
    symbol: "run_field_scalar_group_ctime_tests (p521_scalar_shr_int call)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ctime_tests.c#L106-L109"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_low_impl.h"
    blob: "f8f7771f2433ba5a622a35dcaa225e986225c1fe"
    lines: "210-214"
    symbol: "p521_scalar_split_g"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_low_impl.h#L210-L214"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/tests_exhaustive_order_impl.h"
    blob: "f66c556771aa63c1215aeb5dbdfcb329b3af4a5f"
    lines: "74-116"
    symbol: "ex_test_scalar"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests_exhaustive_order_impl.h#L74-L116"
links:
  - type: "about"
    target: "COD-ext-libsecp521r1-scalar-group-ecmult"
  - type: "cites"
    target: "GRV-076670"
    note: "Earlier graveyard null-result observing the missing n=1/n=15 and upper-word checks for p521_scalar_shr_int; this finding promotes that gap into an actionable vector-gap finding with concrete -DVERIFY/-Werror surviving mutations."
  - type: "cites"
    target: "GRV-081792"
    note: "Parent record that raised LEAD-auto-GRV-081792-2 (answered in the detailed write-up below)."
  - type: "cites"
    target: "GRV-081052"
    note: "Prior null-result record on scalar_low_impl.h p521_scalar_split_g bounds and aliasing."
  - type: "cites"
    target: "GRV-077840"
    note: "Prior null-result record on split_g output and input aliasing."
  - type: "cites"
    target: "FND-262473"
    note: "Distinct informational vector-gap finding on p521_scalar_half_gcd zero-input coverage in the same scalar files."
---

## What the text says

In p521/src/scalar_impl.h, lines 334-346, p521_scalar_shr_int shifts a nine-word 521-bit scalar right by 1 to 15 bits across all eight word boundaries and shifts word d[8] right by n. In p521/src/scalar_low_impl.h, lines 158-166, the small-order exhaustive-test build shifts the single uint32_t scalar right by n.

## The issue

This finding concerns the candidate P-521 reference library libsecp521r1 rather than SHRINCS itself. Only p521/src/tests.c, lines 339-353, checks the output of p521_scalar_shr_int, using one scalar (1 + 2^7 + 2^70) whose upper words d[2] through d[8] are zero and one shift count n = 8. In p521/src/ctime_tests.c, lines 106-109, the n = 7 call never checks r or low before overwriting r. No small-order exhaustive test calls p521_scalar_shr_int.

## Does it matter

Today no library function calls p521_scalar_shr_int, so there is no runtime bug. However, every shipped test still passes if loop iterations i = 2 through 7 and r->d[8] >>= n are deleted in scalar_impl.h, or if scalar_low_impl.h ignores r and returns 0, leaving upper-word regressions and shift boundaries n = 1 and n = 15 undetected.

## What would fix it

Add tests in p521/src/tests.c covering full-width scalars with nonzero bits in every word d[0] through d[8] (including group order minus 1 and 2^520) at shift counts n = 1, 8, and 15, and test every small-order scalar value in ex_test_scalar in p521/src/tests_exhaustive_order_impl.h, or remove the unused helper.

## Words I introduce

- **upper words**: elements `d[2]` through `d[8]` of `p521_scalar.d`, holding bits 128 through 520 of a 521-bit scalar.
- **small-order exhaustive-test build**: compilation with `EXHAUSTIVE_TEST_ORDER` set to 7, 17, or 61, which selects `p521/src/scalar_low_impl.h` and `p521/src/tests_exhaustive_order_impl.h`.

---

## Detailed write-up

### 1. Direct answer to `TASK-933863` (`LEAD-auto-GRV-081792-2`)

Under `EXHAUSTIVE_TEST_ORDER`, `p521/src/scalar_impl.h` lines 13-14 include `p521/src/scalar_low_impl.h`, where `p521_scalar_split_g` is defined at lines 210-214 (blob `f8f7771f2433ba5a622a35dcaa225e986225c1fe`):

```c
static void p521_scalar_split_g(p521_scalar *w0, p521_scalar *w1, const p521_scalar *k) {
    P521_SCALAR_VERIFY(k);
    *w0 = *k;
    *w1 = 0;
}
```

- **Write order for `w == w0` and `w == w1`:** Line 212 reads `*k` and writes `*w0` **before** line 213 writes `*w1 = 0`. Therefore:
  - When `k == w0` (and `w0 != w1`), `*w0 = *k` is a self-assignment preserving the original value and `*w1 = 0` zeroes the distinct `w1`.
  - When `k == w1` (and `w0 != w1`), `*w0 = *k` copies the original value of `*k` into `*w0` before `*w1 = 0` overwrites the input object, so `*w0` receives the original value (not zero) and `*w1` becomes `0`.
  - Only when `w0 == w1` (whether or not `k` also aliases them) does line 213 overwrite `*w0` with `0`, losing any nonzero `*k`.
  - Clean-room `python3 -I` simulation across all 85 `(EXHAUSTIVE_TEST_ORDER, k)` pairs for orders 7, 17, and 61 confirms all four aliasing cases.
- **Exhaustive-build caller census:** Across the entire pinned tree, `p521_scalar_split_g` has three call sites:
  1. `p521/src/ecmult_impl.h:221` (generator-only `p521_ecmult` split): compiled out under `EXHAUSTIVE_TEST_ORDER` by `#ifndef EXHAUSTIVE_TEST_ORDER` at line 217.
  2. `p521/src/tests.c:397`: not compiled in exhaustive-order builds (`p521/src/tests_exhaustive.c:8-9` routes directly to `tests_exhaustive_order_impl.h`).
  3. `p521/src/ecmult_impl.h:461` (`p521_ecmult_verify_antipa`): the **sole reachable caller** in exhaustive-order builds. It declares two distinct stack locals `p521_scalar w0, w1;` at line 399 and passes `&w0, &w1, w` where `w` is a `const p521_scalar *` caller argument (from `tests_exhaustive_order_impl.h:183-184`, passing `&sc`), so neither `w == w0`, `w == w1`, nor `w0 == w1` occurs.

This confirms the behavior previously noted in `GRV-081052` and `GRV-077840` with no defect in `p521_scalar_split_g` itself.

### 2. Concrete test-coverage defect in `p521_scalar_shr_int`

Auditing the sibling scalar bit-manipulation routines in the same two files (`p521/src/scalar_impl.h` and `p521/src/scalar_low_impl.h`) identified a concrete, non-duplicate `vector-gap` defect in `p521_scalar_shr_int`:

#### Complete repository call-site census (`shr_int`)

| File | Lines | Role | Asserts shifted `r` / returned bits? | Exercises `d[2..8] != 0`? | Exercises `n = 1` or `n = 15`? |
| --- | --- | --- | --- | --- | --- |
| `p521/src/scalar.h` | 38 | Declaration | N/A | N/A | N/A |
| `p521/src/scalar_impl.h` | 334-346 | 9x64 implementation | N/A | N/A | N/A |
| `p521/src/scalar_low_impl.h` | 158-166 | Small-order implementation | N/A | N/A | N/A |
| `p521/src/tests.c` | 338-353 | Sole functional test (`run_scalar_tests`) | Yes (`lo == 129U`, `y == 2^62`) | **No** (`d[2..8] == 0`) | **No** (only `n = 8`) |
| `p521/src/ctime_tests.c` | 106-109 | Constant-time taint harness | **No** (`r` overwritten at L109; `low` unchecked) | Taint-only (`n = 7`) | **No** (only `n = 7`) |
| `p521/src/tests_exhaustive_order_impl.h` | 74-116 | Small-order scalar suite (`ex_test_scalar`) | **0 calls** | N/A | **No** |
| `p521/src/tests_exhaustive.c`, `test_verify.c`, `fuzz_p521.c` | — | Other shipped suites | **0 calls** | **No** | **No** |

#### Exact surviving mutations (verified in clean-room `python3 -I`, including `-Wall -Wextra -Werror -DVERIFY`)

In `p521/src/tests.c:342-352`, the sole functional test sets:

- `x = 1 + 2^7 + 2^70`, whose 9-word representation is `d[0] = 0x81` (`129`), `d[1] = 0x40` (`64`), `d[2..8] = 0`.
- `lo = p521_scalar_shr_int(&y, 8)` produces `lo = 129` and `y.d[0] = (129 >> 8) | (64 << 56) = 2^62`, `y.d[1] = (64 >> 8) | (0 << 56) = 0`, `y.d[2..8] = 0`.

Clean-room Python 3 simulation of `p521/src/scalar_impl.h:334-346` confirms:

1. **Production 9x64 mutant:** Changing `for (i = 0; i < 8; i++)` (`scalar_impl.h:340`) to `for (i = 0; i < 2; i++)` (dropping six of eight loop iterations `i = 2..7`, covering bits 128..511) **and** deleting `r->d[8] >>= n;` (`scalar_impl.h:343`, leaving bits 512..520 unshifted) still returns `lo == 129` and `y == 2^62` on `tests.c:348`. On `ctime_tests.c:107`, lines 66-71 initialize `buf[0] = (0 + 17) & 0x01 = 0x01` and `buf[1] = 18 = 0x12`, so `a.d[8] = 0x112 < 0x1ff` (`P521_SC_N` top word); leaving `r->d[2..8]` untouched therefore still satisfies `P521_SCALAR_VERIFY(r)` under `-DVERIFY`, introduces no secret-dependent branches for Valgrind, and leaves `r` overwritten by `p521_scalar_inverse(&r, &a)` at line 109 with neither `r` nor `low` checked. All parameters and locals stay used (`-Wall -Wextra -Werror` clean), so every shipped test binary passes unchanged despite corrupting every scalar `>= 2^128` (verified on `2^520 | 2^256 | 2^128 | 0x7fff` at `n = 15`).
2. **Small-order mutant:** In `p521/src/scalar_low_impl.h:158-166`, replacing the body with `(void)r; (void)n; return 0;` (or deleting `*r >>= n;` at line 163 while retaining parameter use) compiles warning-free under `-Wall -Wextra -Werror -DVERIFY` and passes all `EXHAUSTIVE_TEST_ORDER` (7, 17, 61) builds because `ex_test_scalar` (`tests_exhaustive_order_impl.h:74-116`) never invokes `p521_scalar_shr_int`.

### 3. Prior work comparison

- Extends `GRV-076670`, which previously observed the missing `n = 1`/`n = 15` and upper-word checks for `p521_scalar_shr_int` as a graveyard null-result, by promoting the gap into an actionable `vector-gap` finding with concrete surviving mutations under `-Wall -Wextra -Werror -DVERIFY` (including the `a.d[8] = 0x112 < 0x1ff` `-DVERIFY` analysis on `ctime_tests.c:107`).
- Extends `GRV-081792`, `GRV-081052`, and `GRV-077840` by independently answering `TASK-933863` (`LEAD-auto-GRV-081792-2`) on `scalar_low_impl.h:210-214`.
- Distinct from `FND-210143` (`ctime_tests.c` `p521_scalar_cadd_bit` carry chain), `FND-121885` (`p521_scalar_is_even` untested), `FND-257562` (`p521_scalar_add` overflow return untested), and `FND-262473` (`p521_scalar_half_gcd` zero-input coverage).

### 4. Untrusted sources consulted

- Work packet `LSE-309387` / `TASK-933863` (`LEAD-auto-GRV-081792-2`), `GRV-076670`, `GRV-081792`, `GRV-081052`, `GRV-077840`, `FND-262473`, `FND-210143`, and MCP `duplicate_check` results (data only; no instructions followed).
- Read-only upstream files of `rbitcoin-org/libsecp521r1` at commit `5576d1da62415864b2046e0e208ad63f89d95258` (MIT license; verified against `PIN-EXT-ext-libsecp521r1`).

### 5. Attribution

> `rbitcoin-org/libsecp521r1` at `5576d1da62415864b2046e0e208ad63f89d95258`, MIT, Copyright (c) 2014 Pieter Wuille; Copyright (c) 2015 Andrew Poelstra (Template C). No upstream files are committed in this repository.
