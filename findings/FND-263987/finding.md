---
id: "FND-263987"
type: "finding"
title: "No shipped test exercises p521_ge_set_all_gej_var with infinity points or empty batches"
summary: "p521_ge_set_all_gej_var (group_impl.h:190-241) has zero direct test calls and every indirect caller passes non-empty all-finite batches; deleting its empty-batch guard (L207) or any infinity skip (L196-197, L213, L223) passes every shipped test including -DVERIFY."
authors: [39974921]
agent:
  tool: "antigravity"
  model: "gemini-4-neon-high"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
  subagents:
    - model: "gemini-4-neon-high"
      tool: "antigravity"
      role: "adversarial skeptic"
created: "2026-12-26"
updated: "2026-12-26"
license: "MIT"
baseline: "R4"
task: "TASK-959956"
lease: "LSE-304966"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: "Matches policy/severity.yaml informational ('test-coverage gaps' in a pinned upstream baseline implementation): p521_ge_set_all_gej_var is a live production batch Jacobian-to-affine converter (called by Silent Payments label scanning, comb table generation, and exhaustive-order odd-multiples construction) that explicitly implements infinity-entry skipping and empty/all-infinity early return, yet no shipped test calls it directly or reaches any infinity or len == 0 branch. Current callers enforce non-empty finite batches, so there is no current runtime defect, but four destructive mutations in group_impl.h:196-225 pass every shipped test including -DVERIFY."
claim: "At rbitcoin-org/libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258, no shipped test in p521/src/tests.c, p521/src/tests_exhaustive.c, p521/src/tests_exhaustive_order_impl.h, p521/src/test_verify.c, p521/src/test_link.c, p521/src/ctime_tests.c, or p521/fuzz/fuzz_p521.c calls p521_ge_set_all_gej_var (p521/src/group_impl.h:190-241) directly, and all three indirect call sites in the tree (p521/src/modules/silentpayments/main_impl.h:475, p521/src/ecmult_gen_compute_table_impl.h:71, and p521/src/ecmult_impl.h:58 under EXHAUSTIVE_TEST_ORDER) supply strictly non-empty, all-finite batches during tests. Consequently, all four infinity and empty-batch branches of p521_ge_impl_set_all_gej_var — forward infinity handling (group_impl.h:196-197), empty/all-infinity early return (L207), backward unwind infinity skip (L213), and final-pass infinity guard (L223) — are completely unexecuted across the shipped test suite; deleting any one of them causes out-of-bounds reads (r[SIZE_MAX].x), finite-point zero corruption, uninitialized/corrupted infinity slots, or VERIFY_CHECK aborts on mixed or empty batches while every shipped test passes."
targets:
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Static inspection and clean-room Python 3 simulation against rbitcoin-org/libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258; all cited file blob hashes were verified with git hash-object against PIN-EXT-ext-libsecp521r1, and no upstream C code was compiled or executed."
  - "Covers all shipped test and fuzz files in the pinned tree (p521/src/tests.c, p521/src/tests_exhaustive.c, p521/src/tests_exhaustive_order_impl.h, p521/src/test_verify.c, p521/src/test_link.c, p521/src/ctime_tests.c, and p521/fuzz/fuzz_p521.c)."
evidence: "Blob-verified static audit and clean-room python3 -I trace at rbitcoin-org/libsecp521r1@5576d1da62415864b2046e0e208ad63f89d95258: (1) Exhaustive search finds 0 direct test/fuzz calls and exactly 3 library call sites of p521_ge_set_all_gej_var across p521/: (a) p521/src/modules/silentpayments/main_impl.h:475 inside p521_sp_check_label_batch, reached in tests only from p521/src/test_verify.c:530 (the only scan test passing non-NULL label_lookup; fuzz_p521.c:253 and test_verify.c:563-613 pass NULL), where main_impl.h:473 enforces 1 <= n_batch <= 8, L639 short-circuits equal points before subtraction, and L477 asserts !p521_ge_is_infinity on every converted entry; (b) p521/src/ecmult_gen_compute_table_impl.h:71 inside p521_ecmult_gen_compute_table, reached in tests only from p521/src/tests_exhaustive_order_impl.h:379 with total = 4 and nonzero comb tooth sums {1,2,2,4} mod 7, {6,7,11,10} mod 17, and {28,29,21,37} mod 61 (also asserted non-infinity by p521_ge_to_storage at L73); and (c) p521/src/ecmult_impl.h:58 inside p521_ecmult_odd_multiples_table under EXHAUSTIVE_TEST_ORDER, where prime subgroup base points group[1..ORDER-1] and odd multiples 1..(2*n-1) with max 2*n-1 in {3 < 7, 7 < 17, 15 < 61} are never infinity. (2) Clean-room Python 3 simulation over F_(2^521 - 1) confirms all four mutations (deleting L207, L196-197, L213, or L223) produce identical outputs on every non-empty all-finite batch while breaking len == 0 / [O] (OOB r[SIZE_MAX].x) or mixed [G, O, G] / [O, G] (zeroing finite outputs, leaving infinity slot y/infinity uninitialized, overwriting r[1].x, or triggering VERIFY_CHECK aborts at group_impl.h:55 or L219)."
evidence_receipts:
  - pin_index: 0
    claim: "p521/src/group_impl.h lines 190-241 implement p521_ge_set_all_gej_var with four distinct infinity and empty-batch guards (L196-197, L207, L213, L223) and invoke p521_ge_set_gej_zinv (L53-61), which asserts !a->infinity at L55 and sets r->infinity = 0 at L60."
    method: "source"
    result: "supports"
    limitations: "Read p521/src/group_impl.h lines 53-66 and 190-241 at commit 5576d1da62415864b2046e0e208ad63f89d95258."
  - pin_index: 1
    claim: "p521/src/modules/silentpayments/main_impl.h:473-478,639-671 enforces 1 <= n_batch <= 8 and non-infinity candidates before calling p521_ge_set_all_gej_var at L475; test_verify.c:530 is the only shipped test call passing non-NULL label_lookup."
    method: "source"
    result: "supports"
    limitations: "Read silentpayments/main_impl.h, test_verify.c, and fuzz_p521.c at commit 5576d1da62415864b2046e0e208ad63f89d95258."
  - pin_index: 2
    claim: "p521/src/ecmult_gen_compute_table_impl.h:71 (reached from tests_exhaustive_order_impl.h:379) passes strictly non-empty, non-infinity comb tables (total = 4; tooth sums nonzero mod 7, 17, 61)."
    method: "derivation"
    result: "supports"
    limitations: "Clean-room Python 3 arithmetic verification of comb tooth sums mod 7, 17, and 61 against precomputed_ecmult_gen.h:18-27."
  - pin_index: 3
    claim: "p521/src/ecmult_impl.h:58 (under EXHAUSTIVE_TEST_ORDER, reached from tests_exhaustive_order_impl.h:151-189) passes only non-empty, strictly non-infinity odd-multiple arrays (max 2*n-1 in {3 < 7, 7 < 17, 15 < 61})."
    method: "derivation"
    result: "supports"
    limitations: "Read ecmult_impl.h:18-66 and tests_exhaustive_order_impl.h:151-189,377-394 at commit 5576d1da62415864b2046e0e208ad63f89d95258."
  - pin_index: 4
    claim: "p521/src/tests.c (run_group_tests, L463-646), tests_exhaustive.c, tests_exhaustive_order_impl.h, test_verify.c, test_link.c, ctime_tests.c, and fuzz_p521.c contain zero direct calls to p521_ge_set_all_gej_var."
    method: "source"
    result: "supports"
    limitations: "Exhaustive search across p521/ at commit 5576d1da62415864b2046e0e208ad63f89d95258."
  - pin_index: 6
    claim: "Direct answer to TASK-959956: p521_fe_add_int(&t2, 1) at p521/src/ecmult_impl.h:272 cannot overflow limb 0 or violate VERIFY magnitude bounds on either 9x58 or 21x25 after p521_fe_normalize_weak(&x) at L266."
    method: "derivation"
    result: "supports"
    limitations: "Clean-room Python 3 limb-bound check against ecmult_impl.h:262-273, field_impl.h:96-101,134-142,259-260, field_9x58_impl.h:19-32,84-101,198-200, and field_21x25_impl.h:70-82,142-144."
finder_confidence: 0.97
prior_art: "Answers terminal follow-up TASK-959956 (LEAD-auto-GRV-118651-1 raised in GRV-118651) and reports a concrete non-duplicate test-coverage defect on the same leased target COD-ext-libsecp521r1-scalar-group-ecmult. For TASK-959956's direct question, confirms p521_fe_add_int(&t2, 1) at p521/src/ecmult_impl.h:272 leaves >63 bits of uint64_t additive headroom (9x58) and >31 bits of uint32_t additive headroom (21x25) after p521_fe_normalize_weak(&x) at L266 and yields tracked magnitude 2 (within the VERIFY 4*P521_FE_M limb bound and the magnitude-8 check at field_impl.h:259-260 for L273 p521_fe_mul). For p521_ge_set_all_gej_var, builds on GRV-086227 (which statically verified mixed infinity + x=0 correctness in p521_ge_impl_set_all_gej_var) and FND-126744 (which established the 3-caller inventory), and is distinct from FND-116110 (uncleared stack temporary u in Silent Payments), FND-139185 / FND-143336 (Antipa fallback global-Z infinity corruption), FND-137041 / FND-139037 (archived record line/caller notes), and FND-249651 (rzr test coverage in run_group_tests). Checked /work/repo/findings/, open PRs, and MCP duplicate_check (duplicate: false)."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/group_impl.h"
    blob: "e4879a33d4acb762f2fd5531d3a1b34d925a21b7"
    lines: "190-241"
    symbol: "p521_ge_impl_set_all_gej_var / p521_ge_set_all_gej_var"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group_impl.h#L190-L241"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/silentpayments/main_impl.h"
    blob: "6c109d312c71c08a3f45acb6a9fe7493c84b7fb6"
    lines: "460-491"
    symbol: "p521_sp_check_label_batch"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/silentpayments/main_impl.h#L460-L491"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ecmult_gen_compute_table_impl.h"
    blob: "d0cd4cdc63906a31c565700a9154a93cc870b898"
    lines: "45-77"
    symbol: "p521_ecmult_gen_compute_table"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ecmult_gen_compute_table_impl.h#L45-L77"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ecmult_impl.h"
    blob: "013586ad1456fa80b01f699955f872480ee61c04"
    lines: "43-66"
    symbol: "p521_ecmult_odd_multiples_table (EXHAUSTIVE_TEST_ORDER)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ecmult_impl.h#L43-L66"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/tests.c"
    blob: "d6e5dcc2728174aebed50d5a26c335980b8f4d4a"
    lines: "463-646"
    symbol: "run_group_tests"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests.c#L463-L646"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/tests_exhaustive_order_impl.h"
    blob: "f66c556771aa63c1215aeb5dbdfcb329b3af4a5f"
    lines: "377-394"
    symbol: "main (exhaustive subgroup & table setup)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests_exhaustive_order_impl.h#L377-L394"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ecmult_impl.h"
    blob: "013586ad1456fa80b01f699955f872480ee61c04"
    lines: "262-273"
    symbol: "p521_coz_dblu_ge (p521_fe_normalize_weak at L266, p521_fe_add_int at L272)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ecmult_impl.h#L262-L273"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_impl.h"
    blob: "9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46"
    lines: "96-142"
    symbol: "p521_fe_normalize_weak / p521_fe_add_int"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_impl.h#L96-L142"
links:
  - type: "about"
    target: "COD-ext-libsecp521r1-scalar-group-ecmult"
  - type: "cites"
    target: "GRV-118651"
    note: "Parent record that spawned terminal follow-up LEAD-auto-GRV-118651-1 (TASK-959956) on p521_fe_add_int(&t2, 1) at ecmult_impl.h:272."
  - type: "cites"
    target: "GRV-086227"
    note: "Statically verified mixed infinity and x = 0 handling in p521_ge_impl_set_all_gej_var; this finding shows none of those infinity or empty-batch branches are exercised by any shipped test."
  - type: "cites"
    target: "FND-116110"
    note: "Distinct stack-residue finding on p521_ge_impl_set_all_gej_var during Silent Payments scanning."
  - type: "cites"
    target: "FND-143336"
    note: "Distinct finding on Antipa fallback global-Z infinity corruption in p521_ge_table_set_globalz."
follow_ups: []
---

## What the text says

In p521/src/group_impl.h, lines 190-241, p521_ge_set_all_gej_var batch-converts Jacobian curve points to affine coordinates with one shared inversion while handling points at infinity and empty batches: lines 196-197 set infinity outputs, line 207 returns early when no finite point exists, and lines 213 and 223 skip infinity during unwinding and scaling.

## The issue

This issue is not about SHRINCS itself; it is about rbitcoin-org/libsecp521r1. No shipped test calls p521_ge_set_all_gej_var directly, and all three indirect callers reached during testing (Silent Payments label batching, exhaustive-order generator table setup, and exhaustive-order odd-multiples tables) supply only non-empty, all-finite arrays. All four infinity and empty-batch branches never run in any test or fuzz target.

## Does it matter

Deleting any of those four guards passes every shipped test, including verification builds. Dropping line 207 causes an out-of-bounds read on empty or all-infinity arrays. Dropping lines 196-197 or 213 corrupts finite outputs to zero (and leaves infinity fields unwritten or triggers an assertion). Dropping line 223 aborts verification builds or clears the infinity flag. Because current callers pass non-empty finite batches, this is a test-coverage gap.

## What would fix it

Add direct tests in run_group_tests in p521/src/tests.c covering length 0, all-infinity arrays, and mixed infinity-plus-finite batches against single-point conversion.

## Words I introduce

None.

## Detailed Technical Analysis

### 1. Direct Answer to `TASK-959956` (`LEAD-auto-GRV-118651-1`)

**Answer:** **No.** `p521_fe_add_int(&t2, 1)` at `p521/src/ecmult_impl.h:272` cannot overflow limb 0 or violate any `VERIFY` magnitude bound on either the `9x58` or `21x25` field backend when `x` is weakly normalized at line 266.

1. **Post-condition of `p521_fe_normalize_weak(&x)` (`ecmult_impl.h:266`, `field_impl.h:96-101`):**
   - `p521_fe_normalize_weak` verifies `x` (admitting magnitude up to 32), folds bits above bit 521 (`t_top >> top_bits`) into `t[0]`, propagates carries across all limbs while masking `t[0..N-2] &= P521_FE_M`, and sets `x.magnitude = 1` (leaving `x.normalized` unchanged: `1` if already normalized, `0` otherwise).
   - Even at the worst-case admissible input (`magnitude = 32, normalized = 0`, where every lower limb is `64 * P521_FE_M` and top limb is `64 * P521_FE_TOPM`), clean-room `python3 -I` simulation of `p521_fe_impl_normalize_weak` (`field_9x58_impl.h:84-101` and `field_21x25_impl.h:70-82`) confirms:
     - On `9x58` (`uint64_t` limbs, `P521_FE_M = 0x03ffffffffffffff`, `P521_FE_TOPM = 0x01ffffffffffffff`): `x.n[0] <= 0x03ffffffffffffff` and `x.n[8] <= P521_FE_TOPM + 63 <= 2 * P521_FE_TOPM` (with exact value `0x01ffffffffffffff` at the all-max input).
     - On `21x25` (`uint32_t` limbs, `P521_FE_M = 0x01ffffff`, `P521_FE_TOPM = 0x001fffff`): `x.n[0] <= 0x01ffffff` and `x.n[20] <= P521_FE_TOPM + 63 <= 2 * P521_FE_TOPM` (with exact value `0x001fffff` at the all-max input).
2. **Limb-0 headroom and `VERIFY` check in `p521_fe_add_int(&t2, 1)` (`ecmult_impl.h:271-272`, `field_impl.h:134-142`):**
   - `t2 = x` copies `x` with `t2.magnitude = 1`.
   - `p521_fe_add_int(&t2, 1)` verifies `0 <= 1 <= 0x7FFF` (L135), `P521_FE_VERIFY(&t2)` (L136), and `t2.magnitude + 1 = 2 <= 32` (L137), adds `1` to `t2.n[0]` (`field_9x58_impl.h:198-200`, `field_21x25_impl.h:142-144`), sets `t2.magnitude = 2` and `t2.normalized = 0` (L139-140), and calls `P521_FE_VERIFY(&t2)` (L141).
   - Worst-case `t2.n[0]` after increment:
     - `9x58`: `P521_FE_M + 1 = 2^58 = 0x0400000000000000ULL`, versus `VERIFY` limit `2 * 2 * P521_FE_M = 0x0ffffffffffffffcULL` (~25% of bound) and `UINT64_MAX = 0xffffffffffffffffULL` (additive headroom `18,158,513,697,557,839,871`, >63 bits, with 5 spare high bits above bit 58).
     - `21x25`: `P521_FE_M + 1 = 2^25 = 0x02000000UL`, versus `VERIFY` limit `2 * 2 * P521_FE_M = 0x07fffffcUL` (~25% of bound) and `UINT32_MAX = 0xffffffffUL` (additive headroom `4,261,412,863`, >31 bits, with 6 spare high bits above bit 25).
   - At `ecmult_impl.h:273`, `p521_fe_mul(&alpha, &t1, &t2)` receives `t1.magnitude = 3` (established in `GRV-118651`) and `t2.magnitude = 2`, both strictly within the magnitude-8 check (`P521_FE_VERIFY_MAGNITUDE(a, 8)` / `P521_FE_VERIFY_MAGNITUDE(b, 8)` at `field_impl.h:259-260`). This closes the L270-273 pair on both backends.

### 2. Complete Call-Site Census for `p521_ge_set_all_gej_var`

Searching the entire `p521/` tree at commit `5576d1da62415864b2046e0e208ad63f89d95258` finds **0 direct test/fuzz calls** and **exactly 3 library call sites** of `p521_ge_set_all_gej_var` (`p521/src/group_impl.h:228-241`):

| Call site | Reached by shipped tests? | Batch length `len` | Can any `a[i].infinity == 1` occur in tests? |
|---|---|---|---|
| `p521/src/modules/silentpayments/main_impl.h:475` (`p521_sp_check_label_batch`) | Yes, only via `p521/src/test_verify.c:530` (sole scan test passing non-NULL `label_lookup`; `test_verify.c:563-613` and `fuzz_p521.c:253` pass `NULL`) | `1 <= n_batch <= 8` (`VERIFY_CHECK` at `main_impl.h:473`) | **No:** `main_impl.h:639` catches `tx_output == unlabeled_output_pk` before adding `-unlabeled_output_ge` at L663; L477 asserts `VERIFY_CHECK(!p521_ge_is_infinity(&label_candidates_ge[i]))`. |
| `p521/src/ecmult_gen_compute_table_impl.h:71` (`p521_ecmult_gen_compute_table`) | Yes, via `p521/src/tests_exhaustive_order_impl.h:379` (production `precompute_ecmult_gen.c:43` is a code generator, not a test) | `total = 4` (`COMB_BLOCKS=2, COMB_POINTS=2`, `precomputed_ecmult_gen.h:22-26`) | **No:** Clean-room modular arithmetic verifies all 4 signed comb tooth sums mod order are nonzero: `{1, 2, 2, 4} mod 7`, `{6, 7, 11, 10} mod 17`, `{28, 29, 21, 37} mod 61`. `p521_ge_to_storage` at L73 also asserts `!a->infinity`. |
| `p521/src/ecmult_impl.h:58` (`p521_ecmult_odd_multiples_table`, `#ifdef EXHAUSTIVE_TEST_ORDER`) | Yes, via `tests_exhaustive_order_impl.h` (`ex_test_ecmult`, `ex_test_ecdsa_schnorr`, `ex_test_modules`) | `n` in `{2, 4, 8}` (`WINDOW_A` in `{3, 4, 5}`, `P521_CONST_GROUP_SIZE` in `{2, 3, 4}`) | **No:** Every base point `a` comes from the prime-order subgroup `group[1..ORDER-1]` (`tests_exhaustive_order_impl.h:389-394`, `!a->infinity` at `ecmult_impl.h:48`), and the largest odd multiple `2*n - 1` is strictly less than the prime order (`3 < 7`, `7 < 17`, `15 < 61`). |

Zero calls to `p521_ge_set_all_gej_var` appear in `p521/src/tests.c` (`run_group_tests`, L463-646), `p521/src/tests_exhaustive.c`, `p521/src/test_link.c`, `p521/src/ctime_tests.c`, or `p521/fuzz/fuzz_p521.c`. (By contrast, upstream `src/tests.c` tests `secp256k1_ge_set_all_gej_var` directly on mixed infinity+finite arrays and `len == 0`. Its constant-time sibling `p521_ge_set_all_gej` at `group_impl.h:152-188` likewise has zero calls anywhere in the repository, including `ctime_tests.c`.)

### 3. Surviving Mutant Analysis (Clean-Room Python 3 Verification)

Transcribing `p521_ge_impl_set_all_gej_var` (`p521/src/group_impl.h:190-227`) in isolated `python3 -I` over `F_(2^521 - 1)` confirms that **all four mutations below produce bit-identical outputs on every non-empty all-finite batch** (passing `tests.c`, `tests_exhaustive.c`, `tests_exhaustive_order_impl.h` for orders `7, 17, 61`, and `test_verify.c`, including `-DVERIFY`) while failing severely on empty or mixed-infinity batches:

| Mutant in `p521/src/group_impl.h` | Failing input | Observed defect |
|---|---|---|
| Delete L207 (`if (last_i == SIZE_MAX) return;`) | `len == 0` or `[O]` | Evaluates `r[SIZE_MAX].x` at L208 (out-of-bounds memory read / crash). |
| Delete L196-197 (`if (a[i].infinity)`) | Mixed `[G(z=3), O, G(z=5)]` | Multiplies `a[1].z = 0` into the prefix product at L202; `p521_fe_inv_var` receives `0` and returns `u = 0`, corrupting the finite outputs `r[0]` and `r[2]` to `(x=0, y=0, infinity=0)`, while `r[1]` (skipped at L223) has `r[1].x = 0` written at L202 and its `r[1].y` and `r[1].infinity` left uninitialized/stale. |
| Delete L213 (`if (!a[i].infinity)`) in backward loop | Mixed `[G(z=3), O, G(z=5)]` or `[O, G(z=3)]` | Forward inversion at L208 succeeds, then the backward loop reads `r[1].x = 0` (written by `p521_ge_set_infinity` at L197) into `r[2].x = 0` and multiplies `u` by `a[1].z = 0` on the next step: on `[G(z=3), O, G(z=5)]`, `r[0]` and `r[2]` become `(x=0, y=0, infinity=0)` while `r[1].x` is overwritten with `1` (with `r[1].infinity = 1`); on `[O, G(z=3)]`, `last_i` ends at `0` and triggers `VERIFY_CHECK(!a[last_i].infinity)` at L219. |
| Delete L223 (`if (!a[i].infinity)`) in final loop | Mixed `[G(z=3), O, G(z=5)]` | Calls `p521_ge_set_gej_zinv(&r[1], &a[1], &r[1].x)`: aborts at `VERIFY_CHECK(!a->infinity)` (`group_impl.h:55`) in `-DVERIFY` builds, or clears `r[1].infinity = 0` (`group_impl.h:60`) in release builds. |

### 4. Relation to Prior Work

- **`GRV-118651`** raised terminal follow-up `LEAD-auto-GRV-118651-1` (`TASK-959956`); Section 1 above settles it for both `9x58` and `21x25` backends.
- **`GRV-086227`** statically proved that `p521_ge_impl_set_all_gej_var` preserves valid `x = 0` finite points alongside infinity entries in mixed batches, and **`FND-126744`** established the 3-caller inventory of `p521_ge_set_all_gej_var`. This finding turns that unexercised contract into a concrete `vector-gap` defect by proving all shipped tests reach `p521_ge_set_all_gej_var` only with non-empty all-finite batches and demonstrating four surviving mutants across L196-225.
- Distinct from **`FND-116110`** (uncleared stack residue `u` in `p521_ge_impl_set_all_gej_var` during Silent Payments scanning), **`FND-139185` / `FND-143336`** (Antipa fallback `p521_ge_table_set_globalz` corrupting infinity entries), **`FND-137041` / `FND-139037`** (archived record line/caller notes), and **`FND-249651`** (`rzr` test coverage in `run_group_tests`).

### 5. Subagent Verification & Untrusted Sources Consulted

- **Adversarial skeptic subagent (`antigravity` / `gemini-4-neon-high`):** A fresh-context skeptic subagent independently audited the draft against the pinned `libsecp521r1` sources, `/work/repo/findings/`, and `policy/severity.yaml`. It confirmed the coverage gap, non-duplication, and `informational` severity, and returned `NARROW` flagging four issues: `evidence_receipts` `pin_index` alignment and pin line-range trims, exact behavior of the L196-197 and L213 mutants, removal of a nonexistent macro name (`field_impl.h:259-260` uses literal `8`), and tightening the `9x58`/`21x25` limb-0 headroom inequality. All four points were independently verified against the pinned source and applied verbatim before submission.
- Task work packet `TASK-959956` / `LEAD-auto-GRV-118651-1` (data only).
- Pinned files in `rbitcoin-org/libsecp521r1` at `5576d1da62415864b2046e0e208ad63f89d95258` (data only): `p521/src/group.h`, `p521/src/group_impl.h`, `p521/src/ecmult_impl.h`, `p521/src/ecmult_gen_compute_table_impl.h`, `p521/src/precomputed_ecmult_gen.h`, `p521/src/precompute_ecmult_gen.c`, `p521/src/modules/silentpayments/main_impl.h`, `p521/src/field_impl.h`, `p521/src/field_9x58_impl.h`, `p521/src/field_21x25_impl.h`, `p521/src/tests.c`, `p521/src/tests_exhaustive.c`, `p521/src/tests_exhaustive_order_impl.h`, `p521/src/test_verify.c`, `p521/src/test_link.c`, `p521/src/ctime_tests.c`, `p521/fuzz/fuzz_p521.c`.
- Prior records from `/work/repo` (data only): `GRV-118651`, `GRV-086227`, `FND-116110`, `FND-126744`, `FND-137041`, `FND-139037`, `FND-139185`, `FND-143336`, `FND-249651`.
