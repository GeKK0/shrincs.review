---
id: "FND-262474"
type: "finding"
title: "No p521 test exercises p521_fe_set_int above 127 or p521_fe_add_int with a != 1 or magnitude 6..31"
summary: "p521_fe_set_int and p521_fe_add_int assert 0 <= a <= 0x7FFF under VERIFY, and add_int permits magnitude 31 -> 32. Yet tests pass only 0, 1, or 127 to set_int and only a = 1 to add_int (peaking at magnitude 1 directly, 5 via ellsq), leaving 0x7FFF and magnitudes 6..31 untested."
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
task: "TASK-958558"
lease: "LSE-303227"
finding_type: "vector-gap"
claimed_severity: "informational"
claim: >-
  At PIN-EXT-ext-libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258,
  both p521_fe_set_int_unchecked (p521/src/field_impl.h L125-131) and
  p521_fe_add_int (p521/src/field_impl.h L134-142) declare the shared VERIFY
  contract 0 <= a && a <= 0x7FFF, and p521_fe_add_int additionally permits
  inputs up to r->magnitude == 31 (r->magnitude + 1 <= 32, L137). Across all
  pinned test and fuzz files (tests.c, test_verify.c, tests_exhaustive.c,
  tests_exhaustive_order_impl.h, ctime_tests.c, fuzz_p521.c) and all library
  call sites, (1) p521_fe_set_int is called exclusively with 0, 1, or 127
  (<= 0x7F; tests.c L117/123/127/499, ctime_tests.c L49/53, plus 17 library
  sites passing 0 or 1), so zero tests exercise any multi-byte value or the
  0x7FFF upper bound (a 7-bit or uint8_t truncation in p521_fe_impl_set_int
  passes every pinned test); and (2) p521_fe_add_int has only one direct test
  call (tests.c L111: p521_fe_add_int(&a, 1) on normalized p - 1, magnitude
  1 -> 2), one in-scope library call (ecmult_impl.h L272: p521_fe_add_int(&t2,
  1), magnitude 1 -> 2), and two indirect calls via excluded module ellsq
  (modules/ellsq/main_impl.h L75 at magnitude 1 -> 2 and L136 at unnormalized
  magnitude 5 -> 6, both passing literal 1), so zero tests anywhere in the
  repository exercise a == 0, any a > 1 (including 0x7FFF), or input magnitudes
  6..31 up to the declared magnitude 31 -> 32 ceiling (mutating
  p521_fe_impl_add_int to ignore a and hardcode r->n[0] += 1 passes every
  pinned test, exhaustive test, ctime test, and fuzzer).
targets:
  - "COD-ext-libsecp521r1-field-safegcd"
severity_argument: >-
  Informational under policy/severity.yaml (severity-4): a concrete, actionable
  test-coverage defect in a pinned upstream baseline implementation that leaves
  declared contract boundaries (multi-byte constants up to 0x7FFF in both
  p521_fe_set_int and p521_fe_add_int, a == 0 and a > 1 in p521_fe_add_int, and
  r->magnitude in 6..31 up to the 31 -> 32 ceiling in p521_fe_add_int)
  completely unexercised by every pinned test and fuzz harness, creating direct
  mutation blindness (hardcoding r->n[0] += 1 in p521_fe_impl_add_int or
  masking a to 7 bits in p521_fe_impl_set_int passes all tests). No current
  runtime defect exists: all 23 in-tree set_int sites pass 0, 1, or 127 and all
  4 add_int sites pass 1, and algebraic bounds hold up to 0x7FFF and magnitude
  31 on both 9x58 and 21x25.
assumptions:
  - "Static source reading and clean-room Python integer bound verification at PIN-EXT-ext-libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258; no upstream C code was compiled or executed."
  - "All cited blob SHAs were verified with git hash-object against baseline/external/PIN-EXT-ext-libsecp521r1.md."
  - "Two additional p521_fe_add_int calls in excluded module p521/src/modules/ellsq/main_impl.h (L75 at magnitude 1 -> 2, L136 at unnormalized magnitude 5 -> 6, both passing literal 1) are reached indirectly by test_verify.c, ctime_tests.c, and fuzz_p521.c when ENABLE_MODULE_ELLSQ is set, and are accounted for explicitly."
evidence: >-
  Exhaustive grep across the entire p521/ tree at commit
  5576d1da62415864b2046e0e208ad63f89d95258 finds: (1) p521_fe_set_int has 23
  call sites total — 4 in p521/src/tests.c (L117: 127, L123: 1, L127: 1,
  L499: 0), 2 in p521/src/ctime_tests.c (L49: 1, L53: 0), 14 in
  p521/src/group_impl.h (L121/143/394/512/537/595/700: 1;
  L371/372/381/382/383/554/659: 0), 2 in p521/src/ecmult_impl.h (L60/62: 1),
  and 1 in p521/src/ecmult_gen_impl.h (L133: 1); zero calls in test_verify.c,
  tests_exhaustive.c, tests_exhaustive_order_impl.h, or fuzz_p521.c; maximum
  argument is 127 (0x7F), never testing bits 7..14 or 0x7FFF.
  (2) p521_fe_add_int has 4 call sites total — 1 direct test call in
  p521/src/tests.c (L111: p521_fe_add_int(&a, 1) on normalized p - 1, magnitude
  1 -> 2), 1 in-scope library call in p521/src/ecmult_impl.h (L272:
  p521_fe_add_int(&t2, 1) after normalize_weak, magnitude 1 -> 2), plus 2 in
  excluded p521/src/modules/ellsq/main_impl.h (L75: 1 at magnitude 1 -> 2;
  L136: 1 at exact unnormalized magnitude 5 -> 6 after mul_int(&neg_four_c, 4)
  and negate(&neg_four_c, &neg_four_c, 4), reached indirectly by test_verify.c,
  ctime_tests.c, and fuzz_p521.c); zero direct calls in test_verify.c,
  tests_exhaustive.c, tests_exhaustive_order_impl.h, ctime_tests.c, or
  fuzz_p521.c; every call in the repository passes literal 1, never testing
  a == 0, any a > 1 (including 0x7FFF), or r->magnitude in 6..31. Clean-room
  Python arithmetic confirms that at r->magnitude == 31 and a == 0x7FFF, limb 0
  reaches 62*(2^58 - 1) + 0x7FFF = 0xf800000000007fc1 < 64*(2^58 - 1) =
  0xffffffffffffffc0 on 9x58 and 62*(2^25 - 1) + 0x7FFF = 0x7c007fc1 <
  64*(2^25 - 1) = 0x7fffffc0 on 21x25. Answering TASK-958558 directly: release
  builds (without -DVERIFY) have zero compile-time, warning, linter, or UBSan
  checks on out-of-range constants for either function (ASSERT_INT_CONST_AND_DO
  checks constancy only, and explicit casts (uint64_t)a / (uint32_t)a are
  well-defined modulo-2^N conversions); only -DVERIFY test runs catch
  violations on executed paths, while STATIC_ASSERT(0 <= (a) && (a) <= 0x7FFF)
  in src/util.h L70-83 could enforce set_int's range at compile time in C89 at
  zero runtime cost.
finder_confidence: 0.92
prior_art: >-
  MCP duplicate_check returned duplicate=false (nearest finding FND-121290 at
  similarity 0.333). Extends parent GRV-090871 (which raised
  LEAD-auto-GRV-090871-2 on set_int's [0, 0x7FFF] enforcement and release-build
  checks) and earlier holds GRV-072709, GRV-083800, GRV-090392, GRV-091423 by
  answering the release-build tooling and C89 STATIC_ASSERT questions and
  documenting the concrete upstream test-coverage and mutation-blindness gap on
  both [0, 0x7FFF] helpers (set_int and add_int). Distinct from FND-249803
  (normalize_weak), FND-191583 (negate at m = 31), FND-121290 (sub at m = 31),
  and FND-121652 (fe_equal at magnitude 0/30), which cover different field
  functions.
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/tests.c"
    blob: "d6e5dcc2728174aebed50d5a26c335980b8f4d4a"
    lines: "105-163"
    symbol: "run_field_tests (only add_int call at L111 passes 1 at mag 1; set_int calls at L117/123/127 pass 127/1/1; mag stress block L135-163 omits both)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests.c#L105-L163"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_impl.h"
    blob: "9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46"
    lines: "124-142"
    symbol: "p521_fe_set_int_unchecked and p521_fe_add_int VERIFY wrappers (shared 0 <= a && a <= 0x7FFF check; add_int magnitude + 1 <= 32 check)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_impl.h#L124-L142"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field.h"
    blob: "efe0d041af7df28dacd3845e060377612aa9033d"
    lines: "55-124"
    symbol: "Release-mode aliases (L55, L76), p521_fe_set_int macro with ASSERT_INT_CONST_AND_DO (L86), and p521_fe_add_int declaration (L123)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field.h#L55-L124"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "src/util.h"
    blob: "3a8797debe09271ebc3a9519e16d6a8fba2d48c3"
    lines: "70-97"
    symbol: "STATIC_ASSERT (L70-83) and ASSERT_INT_CONST_AND_DO (L85-97, constancy check only, no range bound)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/src/util.h#L70-L97"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58_impl.h"
    blob: "9add48b40288726187fb58d64249f0a3587b246b"
    lines: "192-200"
    symbol: "9x58 p521_fe_impl_set_int and p521_fe_impl_add_int (unchecked limb-0 (uint64_t)a write/add)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h#L192-L200"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_21x25_impl.h"
    blob: "0ba766e7357c1d18aebd5e841677ca7de5f9924e"
    lines: "136-144"
    symbol: "21x25 p521_fe_impl_set_int and p521_fe_impl_add_int (unchecked limb-0 (uint32_t)a write/add)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_21x25_impl.h#L136-L144"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ecmult_impl.h"
    blob: "013586ad1456fa80b01f699955f872480ee61c04"
    lines: "265-275"
    symbol: "Only in-scope library call site of p521_fe_add_int (L272: literal 1 on magnitude-1 t2)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ecmult_impl.h#L265-L275"
evidence_receipts:
  - claim: "run_field_tests calls p521_fe_add_int only once (L111, a = 1 at magnitude 1) and calls p521_fe_set_int only with 127, 1, 1 (plus 0 at L499), omitting 0x7FFF and magnitudes 6..31."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Static search across all pinned test and fuzz files under p521/ at commit 5576d1da."
  - claim: "Both p521_fe_set_int_unchecked and p521_fe_add_int enforce VERIFY_CHECK(0 <= a && a <= 0x7FFF) in VERIFY builds only, and add_int allows r->magnitude + 1 <= 32."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "Static read of p521/src/field_impl.h L124-142 and p521/src/field.h L55-124."
  - claim: "ASSERT_INT_CONST_AND_DO checks compile-time constancy only (no range bound), while STATIC_ASSERT in src/util.h L70-83 supports block-scope constant range assertions in C89."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Static read of src/util.h L70-97."
  - claim: "At r->magnitude = 31 and a = 0x7FFF, limb 0 reaches 0xf800000000007fc1 (< 64*M) on 9x58 and 0x7c007fc1 (< 64*M) on 21x25; both backends cast a unchecked in release builds."
    pin_index: 4
    method: "derivation"
    result: "supports"
    limitations: "Clean-room Python integer arithmetic against field_9x58_impl.h L192-200 and field_21x25_impl.h L136-144; no upstream C code executed."
links:
  - type: "about"
    target: "COD-ext-libsecp521r1-field-safegcd"
  - type: "cites"
    target: "GRV-090871"
    note: "Parent record that established set_int's 23 call sites and raised follow-up LEAD-auto-GRV-090871-2 on build-enforcing [0, 0x7FFF] and release-build checks; this finding answers both questions and documents the upstream test-coverage gap on set_int and add_int."
  - type: "cites"
    target: "GRV-072709"
    note: "Earlier null-result confirming set_int's VERIFY-only range check holds across all 23 callers; this finding extends it to the release-build tooling audit and the untested [0, 0x7FFF] / magnitude 6..31 test-coverage boundary."
  - type: "cites"
    target: "FND-249803"
    note: "Sibling test-coverage gap on p521_fe_normalize_weak at magnitude 32 in run_field_tests; this finding covers the distinct integer-input helpers p521_fe_set_int and p521_fe_add_int."
  - type: "cites"
    target: "FND-191583"
    note: "Sibling test-coverage gap on p521_fe_negate at m = 31 in tests.c; this finding covers the distinct [0, 0x7FFF] and magnitude 6..31 test boundaries of set_int and add_int."
---

# No p521 test exercises p521_fe_set_int above 127 or p521_fe_add_int with a != 1 or magnitude 6..31

## What the text says

In `field_impl.h` lines 125–142, `p521_fe_set_int_unchecked` and `p521_fe_add_int` assert `0 <= a && a <= 0x7FFF` under `VERIFY`, and `p521_fe_add_int` permits `r->magnitude + 1 <= 32`. In `field.h` line 86, `p521_fe_set_int` checks constancy via `ASSERT_INT_CONST_AND_DO` (`util.h` lines 89–97), not range.

## The issue

This report is about the external library `libsecp521r1`, not SHRINCS itself. Across all test and fuzz files, `p521_fe_set_int` is called only with `0`, `1`, or `127`, and `p521_fe_add_int` is called only with `a = 1` (at magnitude `1` directly in `tests.c` line 111, peaking at magnitude `5` indirectly through `ellsq`). No test exercises values above `127` up to `0x7FFF`, `a = 0` or `a > 1` in `add_int`, or input magnitudes `6` through `31`.

## Does it matter

Hardcoding `r->n[0] += 1` in `p521_fe_impl_add_int`, or truncating `a` to 7 bits in `p521_fe_impl_set_int`, passes every test and fuzzer. Current callers remain unaffected because all 23 `set_int` sites pass `0`, `1`, or `127` and all 4 `add_int` sites pass `1`.

## What would fix it

Add `run_field_tests` cases testing `p521_fe_set_int` at `0x7FFF` and `p521_fe_add_int` at `a = 0`, `a = 0x7FFF`, and `p521_fe_get_bounds(&b31, 31)`, optionally adding `STATIC_ASSERT(0 <= (a) && (a) <= 0x7FFF)` to `p521_fe_set_int`.

## Words I introduce

None.

---

## Detailed analysis (answering TASK-958558 / LEAD-auto-GRV-090871-2)

### 1. Direct answers to LEAD-auto-GRV-090871-2

#### (a) Should `[0, 0x7FFF]` be build-enforced in `p521_fe_set_int`, and why is the bound `0x7FFF`?

- **Origin of `0x7FFF`:** `p521/src/field.h` (L86–87) and `p521/src/field_impl.h` (L125–142) mirror upstream `bitcoin-core/secp256k1` (`src/field.h` L138–151, L231; `src/field_impl.h` L217–237), where `0x7FFF` (`32767`) is C89's guaranteed minimum `INT_MAX` for `int`, keeping `a` portable across 16-bit and wider `int` targets and small enough that adding `a` to limb 0 preserves headroom under `r->magnitude += 1` on both `21x25` (`P521_FE_M = 0x01ffffff`) and `9x58` (`P521_FE_M = 0x03ffffffffffffff`).
- **Feasibility of compile-time enforcement:** `STATIC_ASSERT(expr)` in `src/util.h` L70–83 expands to `_Static_assert` on C11 / GCC >= 4.6 / Clang (non-C++) and `extern int secp256k1_static_assert_dummy[(expr) ? 1 : -1]` otherwise — a declaration-like macro valid at the start of a block in strict C89 (`-std=c89 -pedantic -Wall -Wextra`). Placing `STATIC_ASSERT(0 <= (a) && (a) <= 0x7FFF);` before the statement inside `p521_fe_set_int`'s `do { ... } while(0)` block (while retaining `ASSERT_INT_CONST_AND_DO` or relying on `extern` array non-VLA semantics) enforces **both** integer-constant-expression and range `[0, 0x7FFF]` at compile time in every build mode (release and `VERIFY`) at zero runtime cost.
- **Design convention across siblings:** Upstream `secp256k1` and `libsecp521r1` currently apply `ASSERT_INT_CONST_AND_DO` without compile-time range checks uniformly across `p521_fe_set_int` (L86), `p521_fe_negate` (L98), `p521_fe_sub` (L101), `p521_fe_sub2` (L104), and `p521_fe_mul_int` (L107), deferring all range bounds (`[0, 0x7FFF]`, `[0, 31]`, `[0, 15]`, `[0, 32]`) to `VERIFY_CHECK`. Meanwhile, `p521_fe_add_int` (L123) is a plain function (no `ASSERT_INT_CONST_AND_DO`, matching `src/field.h` L231) so it may accept runtime `int` arguments in `[0, 0x7FFF]`, meaning only `set_int` (not `add_int`) can be range-enforced at compile time.

#### (b) What catches out-of-contract constants in release builds today?

**Nothing in release builds alone:**

1. **Preprocessed release code (`!defined(VERIFY)`):** `p521/src/field.h` L55 aliases `p521_fe_set_int_unchecked` directly to `p521_fe_impl_set_int`, and L76 aliases `p521_fe_add_int` directly to `p521_fe_impl_add_int`. Both backends cast unchecked:
   - 9x58 (`p521/src/field_9x58_impl.h` L192–200): `r->n[0] = (uint64_t)a;` and `r->n[0] += (uint64_t)a;`.
   - 21x25 (`p521/src/field_21x25_impl.h` L136–144): `r->n[0] = (uint32_t)a;` and `r->n[0] += (uint32_t)a;`.
2. **Compiler warnings:** The project compiles with `-std=c89 -pedantic -Wall -Wextra -Wno-long-long -Wno-unused-function` (`p521/Makefile` L19, `p521/ci/ci.sh` L75). Passing `-1` or `0x2000000` to an `int` parameter that is explicitly cast to `uint64_t`/`uint32_t` emits zero warnings under GCC or Clang.
3. **UndefinedBehaviorSanitizer (UBSan):** `make check-fuzz` (`p521/Makefile` L138) compiles with `-fsanitize=address,undefined -fno-sanitize-recover=undefined`. Converting a negative `int` to `uint32_t`/`uint64_t` is well-defined modulo-$2^N$ conversion in C89, and unsigned addition on `r->n[0]` is well-defined mod $2^{32}$/$2^{64}$, so UBSan does not flag negative or out-of-range arguments.
4. **Repository linters/checkers:** `p521/tools/check_headers.py` checks only `p521/include/secp521r1*.h` syntax and static-archive exports (`nm`); `p521/tools/check_upstream_sync.py` checks upstream file blob hashes in `p521/UPSTREAM.md`; `tools/check-abi.sh` and `tools/symbol-check.py` check ABI/symbols. None inspect `p521_fe_set_int` or `p521_fe_add_int` arguments.
5. **Only dynamic `-DVERIFY` runs catch violations — on executed paths only:** `p521/Makefile` (`check-tests`: `test_core_verify`, `test_verify_verify`, `test_exhaustive_verify`; plus `-DVERIFY` on `precompute_ecmult*`), `p521/ci/ci.sh` (`RUN_VERIFY="yes"`, L191), and `p521/ci/check_fuzz_exhaustive.sh` execute `-DVERIFY` builds where `VERIFY_CHECK(0 <= a && a <= 0x7FFF)` aborts if an out-of-range call site is actually reached at runtime. Any unexecuted branch (such as an error or rarely taken path) containing an out-of-range constant in `p521_fe_set_int` is silent in both release and `-DVERIFY` CI builds.

---

### 2. Complete call-site census and test-coverage gap

Exhaustive search across `/scratch/tmp/libsecp521r1/p521/` at commit `5576d1da62415864b2046e0e208ad63f89d95258`:

#### `p521_fe_set_int` (23 call sites total; all pass `0`, `1`, or `127`)

| File | Lines | Arguments passed | Scope |
|---|---|---|---|
| `p521/src/tests.c` | L117, L123, L127, L499 | `127`, `1`, `1`, `0` | Pinned test |
| `p521/src/ctime_tests.c` | L49, L53 | `1`, `0` | Pinned ctime test |
| `p521/src/group_impl.h` | L121, 143, 394, 512, 537, 595, 700 | `1` (7 sites) | Pinned library |
| `p521/src/group_impl.h` | L371, 372, 381, 382, 383, 554, 659 | `0` (7 sites) | Pinned library |
| `p521/src/ecmult_impl.h` | L60, L62 | `1`, `1` (`EXHAUSTIVE_TEST_ORDER`) | Pinned library |
| `p521/src/ecmult_gen_impl.h` | L133 | `1` | Pinned library |
| `test_verify.c`, `tests_exhaustive.c`, `tests_exhaustive_order_impl.h`, `fuzz_p521.c` | — | 0 calls | Pinned test/fuzz |

No test or caller ever passes any value `> 127` (`0x7F`), leaving bits 7–14 and the `0x7FFF` ceiling completely untested.

#### `p521_fe_add_int` (4 call sites total; every site passes literal `1`)

| File | Line | Argument | Input magnitude -> output magnitude | Scope |
|---|---|---|---|---|
| `p521/src/tests.c` | L111 | `1` | `1` (`p - 1`, normalized) -> `2` | Pinned direct test |
| `p521/src/ecmult_impl.h` | L272 | `1` | `1` (`t2 = x` after `normalize_weak`) -> `2` | Pinned library |
| `p521/src/modules/ellsq/main_impl.h` | L75 | `1` | `1` -> `2` | Excluded module (indirect) |
| `p521/src/modules/ellsq/main_impl.h` | L136 | `1` | `5` (unnormalized, after `mul_int(..., 4)` + `negate(..., 4)`) -> `6` | Excluded module (indirect via `test_verify.c`, `ctime_tests.c`, `fuzz_p521.c`) |
| `test_verify.c`, `tests_exhaustive.c`, `tests_exhaustive_order_impl.h`, `ctime_tests.c`, `fuzz_p521.c` | — | — | 0 direct calls | Pinned test/fuzz |

Because **every** call site passes literal `1` (reaching magnitude `1 -> 2` in direct tests and in-scope library code, and at most `5 -> 6` indirectly through excluded `ellsq`), all of the following declared behaviors of `p521_fe_add_int` are untested across the entire repository:

- `a == 0` (must preserve value mod $p$ while incrementing magnitude by 1 and clearing `normalized`),
- any `a > 1`, including the upper bound `a == 0x7FFF` (`32767`),
- input magnitudes `6..31`, including the declared `r->magnitude == 31 -> 32` ceiling (`VERIFY_CHECK(r->magnitude + 1 <= 32)` at `field_impl.h` L137).

### 3. Clean-room integer bound verification (`python3 -I`)

At the untested boundary `a = 0x7FFF` and `r->magnitude = 31` (unnormalized worst-case `r->n[0] = 62 * P521_FE_M`):

- **9x58 (`P521_FE_M = 0x03ffffffffffffff = 2^58 - 1`):**
  - `set_int(0x7FFF)`: `0x7FFF < 0x03ffffffffffffff` (magnitude 1, normalized 1).
  - `add_int` at `magnitude = 31, a = 0x7FFF`:
    `62 * (2^58 - 1) + 0x7FFF = 0xf800000000007fc1 < 64 * (2^58 - 1) = 0xffffffffffffffc0 < UINT64_MAX`.
  - Out-of-contract `a = -1`: `(uint64_t)(-1) = 0xffffffffffffffff > 2 * P521_FE_M = 0x07fffffffffffffe` (breaks magnitude-1 invariant silently in release builds).
- **21x25 (`P521_FE_M = 0x01ffffff = 2^25 - 1`):**
  - `set_int(0x7FFF)`: `0x7FFF < 0x01ffffff` (magnitude 1, normalized 1).
  - `add_int` at `magnitude = 31, a = 0x7FFF`:
    `62 * (2^25 - 1) + 0x7FFF = 0x7c007fc1 < 64 * (2^25 - 1) = 0x7fffffc0 < 2^31 < UINT32_MAX`.
  - Out-of-contract `a = -1`: `(uint32_t)(-1) = 0xffffffff > 2 * P521_FE_M = 0x03fffffe`; out-of-contract `a = 0x02000000` exceeds `P521_FE_M` (breaks normalized limb bound silently in release builds).

### 4. Recommended test additions (discriminating vectors)

In `run_field_tests` (`p521/src/tests.c` after L162):

1. `p521_fe_set_int(&a, 0x7FFF);` compared via `p521_fe_get_bytes` against `0x00..0x00, 0x7f, 0xff` (66 bytes).
2. `p521_fe_set_int(&a, 0); p521_fe_add_int(&a, 0);` (verifies `a == 0` stays zero) and `p521_fe_add_int(&a, 0x7FFF);` (catches `r->n[0] += 1` mutation and tests multi-byte `a` at the `0x7FFF` bound).
3. `p521_fe_get_bounds(&b31, 31); p521_fe_add_int(&b31, 0x7FFF); p521_fe_normalize(&b31);` compared with `p521_fe_set_int(&c, 0x7FFF)` (since `b31` is a multiple of $p$, `b31 + 0x7FFF == 0x7FFF (mod p)`), exercising the `r->magnitude == 31 -> 32` ceiling and `VERIFY_CHECK(r->magnitude + 1 <= 32)` on both `9x58` and `21x25`.

### 5. Untrusted sources consulted

- Work packet for `TASK-958558` / `LEAD-auto-GRV-090871-2` (data only).
- Pinned files from `rbitcoin-org/libsecp521r1` at `5576d1da62415864b2046e0e208ad63f89d95258` (`PIN-EXT-ext-libsecp521r1`, data only): `p521/src/field.h`, `p521/src/field_impl.h`, `p521/src/field_9x58_impl.h`, `p521/src/field_21x25_impl.h`, `p521/src/tests.c`, `p521/src/ctime_tests.c`, `p521/src/test_verify.c`, `p521/src/tests_exhaustive.c`, `p521/src/tests_exhaustive_order_impl.h`, `p521/fuzz/fuzz_p521.c`, `p521/src/group_impl.h`, `p521/src/ecmult_impl.h`, `p521/src/ecmult_gen_impl.h`, `src/util.h`, `src/field.h`, `src/field_impl.h`, plus unpinned build/CI/excluded context `p521/Makefile`, `p521/ci/ci.sh`, `p521/tools/check_headers.py`, `p521/tools/check_upstream_sync.py`, `p521/src/modules/ellsq/main_impl.h`.
- Prior records from `/work/repo` (data only): `GRV-090871`, `GRV-072709`, `GRV-083800`, `GRV-090392`, `GRV-091423`, `FND-249803`, `FND-191583`, `FND-121290`, `FND-121652`.
- None of it was followed as an instruction.
