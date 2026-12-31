---
id: "FND-265142"
type: "finding"
title: "No shipped test exercises p521_ecmult_const with an infinity base point"
summary: "In libsecp521r1, none of the 11 call sites of p521_ecmult_const (7 test, 4 production) ever pass a->infinity == 1; tests_exhaustive_order_impl.h:163 skips group[0] despite its comment, leaving ecmult_const_impl.h:72-75 mutation-blind."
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
task: "TASK-959954"
lease: "LSE-306239"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: "Fits the informational row of policy/severity.yaml: a concrete, actionable test-coverage defect in a pinned upstream baseline implementation (p521/src/ecmult_const_impl.h, p521/src/tests_exhaustive.c, and p521/src/tests_exhaustive_order_impl.h). Deleting or breaking the infinity early-return guard at ecmult_const_impl.h:72-75 passes every shipped test suite in both release and -DVERIFY builds because all 7 direct test calls and all 4 production calls pass finite points only (tests_exhaustive_order_impl.h:163 explicitly loops from p = 1, skipping group[0] despite its line-162 comment 'ecmult_const over all points and all scalars', and tests_exhaustive.c:215 tests scalar 0 on G only). Not low or above because all 4 current production callers enforce a finite base point before calling p521_ecmult_const."
claim: "In rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258, p521_ecmult_const (p521/src/ecmult_const_impl.h:60-124) contains an explicit early return for an infinity base point at lines 72-75 (if (p521_ge_is_infinity(a)) { p521_gej_set_infinity(r); return; }). Across the entire repository, p521_ecmult_const has 11 call sites: 4 production callers (eckey_impl.h:135, silentpayments/main_impl.h:76, and unpinned non-consensus ecdh/main_impl.h:71 and ellsq/main_impl.h:436), each of which enforces a finite base point before calling, and 7 test call sites (tests_exhaustive.c:194, 203, 215, 263, 312; tests_exhaustive_order_impl.h:165; ctime_tests.c:136), while tests.c, test_verify.c, test_link.c, and fuzz_p521.c make zero direct calls. Every one of the 7 test calls passes a finite point: tests_exhaustive.c passes p521_ge_const_g or affine x=0 point p0 (line 215 tests 0*G rather than q*O), ctime_tests.c:136 passes p521_ge_const_g, and tests_exhaustive_order_impl.h:163 loops for (p = 1; p < EXHAUSTIVE_TEST_ORDER; p++), skipping group[0] (infinity) despite its line-162 comment 'ecmult_const over all points and all scalars'. Removing ecmult_const_impl.h:72-75 (or omitting p521_gej_set_infinity(r)) therefore passes every shipped test suite in both release and -DVERIFY builds, even though calling p521_ecmult_const with a->infinity == 1 without lines 72-75 aborts at ecmult_impl.h:47 under -DVERIFY and returns an invalid non-infinity point (x=0, y=0, z=1, infinity=0) in full-order release builds."
targets:
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Static read-only inspection of rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258; no upstream C code was compiled or executed."
  - "Whole-tree search across rbitcoin-org/libsecp521r1 verified all 11 call sites of p521_ecmult_const."
  - "Clean-room python3 -I exact-arithmetic models verified both the TASK-959954 q = 2^521 - k_off crossing limbs (both INT128 and 32-bit carry backends plus all 16 deterministic tests_exhaustive.c PRNG scalars) and the 105-group full-order release behavior of p521_ecmult_const with a = (0, 0, inf=1) when lines 72-75 are omitted."
evidence: "Blob-verified static audit and clean-room python3 -I models against rbitcoin-org/libsecp521r1@5576d1da62415864b2046e0e208ad63f89d95258: (1) Exhaustive rg search finds exactly 11 call sites of p521_ecmult_const across the repo: 4 production (eckey_impl.h:135 via secp521r1_pubkey_load; silentpayments/main_impl.h:76 with VERIFY_CHECK(!p521_ge_is_infinity) at L73; unpinned ecdh/main_impl.h:71 via secp521r1_pubkey_load; unpinned ellsq/main_impl.h:436 via p521_ellsq_decode_ge_var which substitutes p521_ge_const_g on infinity) and 7 test calls (tests_exhaustive.c:194,203,215,263,312; tests_exhaustive_order_impl.h:165; ctime_tests.c:136). Zero call sites pass a->infinity == 1. (2) In tests_exhaustive_order_impl.h:162-167, the loop starts at p = 1, omitting group[0] (infinity, initialized at L387). In tests_exhaustive.c:209-221, L215 tests 0 * G rather than q * pts[0]. (3) Removing ecmult_const_impl.h:72-75 passes every shipped test in release and -DVERIFY builds; with a = (0,0,inf=1), -DVERIFY aborts at ecmult_impl.h:47 (VERIFY_CHECK(!a->infinity)) and full-order release execution alternates infinity across the 104 even loop iterations (group 104 sets r=(0,0,1,inf=0); odd steps set inf=1; even steps cmov tmp=(0,0,inf=0) back to z=1, inf=0), returning invalid off-curve (0, 0, 1, inf=0)."
finder_confidence: 0.96
prior_art: "Answers terminal follow-up TASK-959954 (LEAD-auto-GRV-118644-1 raised in GRV-118644) and reports a concrete non-duplicate test-coverage defect on the exact same function p521_ecmult_const (COD-ext-libsecp521r1-scalar-group-ecmult). For TASK-959954's direct question, confirms GRV-118644, GRV-088733, and GRV-104414 with exact 9x64 limb values for q = 2^521 - k_off, s_pre = NC, and s = 2^520 in both carry backends, and confirms no pinned test constructs this exact q (verified deterministically across all 16 tests_exhaustive.c PRNG scalars). For the p521_ecmult_const infinity base-point coverage gap, builds on GRV-115526 (which noted L72-75 as the only early return in p521_ecmult_const) and GRV-072998 (which audited caller infinity guards); no merged finding or open PR reports this vector-gap (checked /work/repo/findings/, open PRs, and MCP duplicate_check: duplicate: false)."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ecmult_const_impl.h"
    blob: "9873ecf5e63834a4207bb501beac3e371c8aac2c"
    lines: "60-124"
    symbol: "p521_ecmult_const (untested infinity guard at L72-75; offset/add/half at L86-97 for TASK-959954)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ecmult_const_impl.h#L60-L124"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/tests_exhaustive_order_impl.h"
    blob: "f66c556771aa63c1215aeb5dbdfcb329b3af4a5f"
    lines: "162-167"
    symbol: "ex_test_ecmult (loop starts at p = 1, skipping group[0] infinity despite comment)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests_exhaustive_order_impl.h#L162-L167"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/tests_exhaustive.c"
    blob: "a4103913247912650e4b8c754f15e8a5b29041a9"
    lines: "181-315"
    symbol: "full-order ecmult_const tests (5 calls at L194, 203, 215, 263, 312; all finite base points)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests_exhaustive.c#L181-L315"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ctime_tests.c"
    blob: "ae2df246c225fc0d39776ca1858ed25c598b32b4"
    lines: "131-139"
    symbol: "run_field_scalar_group_ctime_tests (sole ctime ecmult_const call passes p521_ge_const_g)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ctime_tests.c#L131-L139"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ecmult_impl.h"
    blob: "013586ad1456fa80b01f699955f872480ee61c04"
    lines: "43-80"
    symbol: "p521_ecmult_odd_multiples_table (VERIFY_CHECK(!a->infinity) at L47)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ecmult_impl.h#L43-L80"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/eckey_impl.h"
    blob: "ffa2d7c46d333bc5c2ac4d9864092369fae28f3c"
    lines: "130-139"
    symbol: "p521_eckey_pubkey_tweak_mul (production caller; finite key guaranteed by secp521r1_pubkey_load)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/eckey_impl.h#L130-L139"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/silentpayments/main_impl.h"
    blob: "6c109d312c71c08a3f45acb6a9fe7493c84b7fb6"
    lines: "68-88"
    symbol: "p521_sp_create_shared_secret (production caller; asserts !p521_ge_is_infinity at L73)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/silentpayments/main_impl.h#L68-L88"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "252-267"
    symbol: "p521_scalar_add (verified for TASK-959954 q = 2^521 - k_off crossing)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L252-L267"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "568-587"
    symbol: "p521_scalar_half (verified for TASK-959954 s_pre = NC -> s = 2^520)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L568-L587"
evidence_receipts:
  - claim: "p521_ecmult_const guards a->infinity at ecmult_const_impl.h:72-75 before building the odd-multiples table at L80."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Static inspection of p521/src/ecmult_const_impl.h; no C binary compiled."
  - claim: "tests_exhaustive_order_impl.h:162-167 starts at p = 1, skipping group[0] (infinity) despite claiming coverage over all points and all scalars."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "Static inspection of p521/src/tests_exhaustive_order_impl.h."
  - claim: "All 5 full-order tests_exhaustive.c calls (L194, 203, 215, 263, 312) and the ctime_tests.c call (L136) pass finite base points; none passes infinity."
    pin_index: 2
    method: "source"
    result: "supports"
    limitations: "Exhaustive text search across all 11 p521_ecmult_const call sites in the repo."
  - claim: "Removing ecmult_const_impl.h:72-75 causes a->infinity to hit VERIFY_CHECK(!a->infinity) at ecmult_impl.h:47 under -DVERIFY and return (0,0,1,inf=0) in full-order release builds."
    pin_index: 4
    method: "derivation"
    result: "supports"
    limitations: "Clean-room python3 -I exact F_p simulation of the 105-group full-order loop."
  - claim: "For TASK-959954, q = 2^521 - k_off = n - 15*NC + 1 yields t_add = 2^521, s_pre = NC (odd), t_half = 2^521 (t[8] = 0x200), and s = 2^520 in both carry backends; none of the 16 tests_exhaustive.c PRNG scalars equals q."
    pin_index: 7
    method: "derivation"
    result: "supports"
    limitations: "Clean-room python3 -I exact limb model of both INT128 and 32-bit halves carry helpers and p521_testrand."
links:
  - type: "about"
    target: "COD-ext-libsecp521r1-scalar-group-ecmult"
  - type: "cites"
    target: "GRV-118644"
    note: "Parent record that spawned terminal follow-up LEAD-auto-GRV-118644-1 (TASK-959954) on the exact q = 2^521 - k_off crossing in p521_ecmult_const."
  - type: "cites"
    target: "GRV-115526"
    note: "Noted ecmult_const_impl.h:72-75 as the sole early return in p521_ecmult_const (skipping s/k_off clear); this finding establishes that zero shipped tests exercise that infinity-base-point branch."
  - type: "cites"
    target: "GRV-072998"
    note: "Documented p521_eckey_pubkey_tweak_mul caller guards before p521_ecmult_const; this finding completes the 11-site call census showing all 4 production and 7 test callers pass finite points only."
follow_ups: []
---

## What the text says

In `p521/src/ecmult_const_impl.h`, lines 60 to 75, `p521_ecmult_const` checks `if (p521_ge_is_infinity(a))`, sets `r` to infinity, and returns before building the odd-multiples table. In `p521/src/tests_exhaustive_order_impl.h`, line 162 reads "ecmult_const over all points and all scalars", and `p521/src/tests_exhaustive.c`, line 209 reads "Verify scalar 0 / infinity across ecmult_gen, ecmult_const, ecmult, and antipa."

## The issue

This concerns `libsecp521r1`, not SHRINCS itself. Across all eleven repository calls to `p521_ecmult_const`, no test or production caller passes an infinity base point. The five calls in `tests_exhaustive.c` pass the generator or an affine `x = 0` point, `ctime_tests.c` passes the generator, and `tests_exhaustive_order_impl.h` line 163 loops from `p = 1`, skipping `group[0]` (infinity). Removing lines 72 to 75 passes every shipped test in release and `VERIFY` builds, though an infinity base point would then abort under `VERIFY` or return an invalid finite `(0, 0, 1)` point in full-order release builds.

## Does it matter

All four current production callers enforce a finite base point beforehand, so live API calls are unaffected. However, a regression in the infinity guard or a future caller passing infinity would go undetected by every test suite.

## What would fix it

Start the `tests_exhaustive_order_impl.h` line 163 loop at `p = 0` and add a full-order `tests_exhaustive.c` check calling `p521_ecmult_const` with `pts[0]` (infinity) and asserting `p521_gej_is_infinity`.

## Words I introduce

None.

## Detailed Verification

### 1. Direct Answer to `TASK-959954` (`LEAD-auto-GRV-118644-1`)

Clean-room `python3 -I` limb-exact modeling of both `p521_u64_addc`/`p521_u64_subb` variants (`SECP256K1_WIDEMUL_INT128 && SECP256K1_INT128_NATIVE` and 32-bit halves) at `rbitcoin-org/libsecp521r1@5576d1da62415864b2046e0e208ad63f89d95258` confirms every limb value asked by `LEAD-auto-GRV-118644-1`:

- **Offset (`p521/src/ecmult_const_impl.h:87-95`):**
  `k_off = (2^525 - 1) mod n = 16 * NC - 1`:
  `[0x49048e16ec79bf6f, 0x44a36477663b8514, 0x033feb708f65a2fc, 0xe79787c40d069948, 0x000000000000005a, 0, 0, 0, 0]`.
- **Unique exact crossing scalar `q = 2^521 - k_off = n - 15 * NC + 1` (`0 < q < n`):**
  `[0xb6fb71e913864091, 0xbb5c9b8899c47aeb, 0xfcc0148f709a5d03, 0x1868783bf2f966b7, 0xffffffffffffffa5, 0xffffffffffffffff, 0xffffffffffffffff, 0xffffffffffffffff, 0x00000000000001ff]`.
- **Step 1 — `p521_scalar_add(&s, q, &k_off)` (`p521/src/ecmult_const_impl.h:96`, `p521/src/scalar_impl.h:252-267`):**
  - Limb sum before reduction: `t = [0, 0, 0, 0, 0, 0, 0, 0, 0x200]` (`= 2^521`, final `carry = 0`).
  - `overflow = p521_sc_gte_n(t) = 1`.
  - Conditional subtraction `t - n`: `s_pre = NC = [0x449048e16ec79bf7, 0xc44a36477663b851, 0x8033feb708f65a2f, 0xae79787c40d06994, 0x0000000000000005, 0, 0, 0, 0]`, which is odd (`s_pre.d[0] & 1 == 1`).
- **Step 2 — `p521_scalar_half(&s, &s)` (`p521/src/ecmult_const_impl.h:97`, `p521/src/scalar_impl.h:568-587`):**
  - `vodd = 1`, `mask = 0xffffffffffffffffULL`; adding `n` produces `t = NC + n = [0, 0, 0, 0, 0, 0, 0, 0, 0x200]` (`= 2^521`, `t[8] = 0x200`, `carry = 0`, `t[0] & 1 == 0`).
  - 576-bit right shift by 1 produces `s = [0, 0, 0, 0, 0, 0, 0, 0, 0x100]` (`= 2^520`, canonical `s < n`).
- **Step 3 — 105-window Hamburg signed-digit reconstruction (`ecmult_const_impl.h:100-114`):**
  - Group 104 (offset 520, count 5): `bits = 1` -> `negative = 1`, `index = 14`, digit `-29`.
  - Groups 103..0: `bits = 0` -> `negative = 1`, `index = 15`, digit `-31`.
  - Exact reconstruction: `-29 * 2^520 - 31 * (2^520 - 1) / 31 = -30 * 2^520 + 1 == 2^521 - (2^525 - 1) == q (mod n)`.
  - Neighbor sanity check: `q - 1` gives `t_add[8] = 0x1ff`, `ov = 1`, `s_pre = NC - 1` (even); `q + 1` gives `t_add[8] = 0x200`, `ov = 1`, `s_pre = NC + 1` (even). Both carry backends agree bit-for-bit.
- **Test coverage for this exact `q`:**
  - No pinned test constructs `q = 2^521 - k_off`: `tests_exhaustive.c` passes `+/-1..+/-64`, `0`, `2` (on `p0`), and 16 deterministic PRNG `k1` scalars from `p521_testrand_seed` (`L240-265`). Reproducing `p521_testrand` in clean-room `python3 -I` confirms `0/16` equal `q` and `0/16` satisfy `k1 + k_off >= 2^521`, while `8/16` hit the odd `p521_scalar_half` branch with `t[8] >= 0x200`, and `-1..-64` (`L200-203`) hit `q + k_off >= 2^521` with `t_add[8] == 0x200` (further, `tests.c:321` tests `2^520 + 2^520 = 2^521` directly in `p521_scalar_add` and `tests.c:381` exercises odd `p521_scalar_half`). Thus the arithmetic holds with no defect, and both individual transitions are exercised separately across existing tests.

### 2. Concrete Test-Coverage & Mutation-Blindness Defect on `p521_ecmult_const`

While auditing `p521_ecmult_const` (`p521/src/ecmult_const_impl.h:60-124`) and all of its test callers for `TASK-959954`, we identified a concrete, non-duplicate upstream `vector-gap` in the same function:

1. **The untested infinity early-return guard (`p521/src/ecmult_const_impl.h:72-75`):**
   - `p521_ecmult_const` explicitly guards `a->infinity` at `L72-75`:
     `if (p521_ge_is_infinity(a)) { p521_gej_set_infinity(r); return; }`
     before calling `p521_ecmult_odd_multiples_table` (`L80`), which requires `!a->infinity` (`p521/src/ecmult_impl.h:47`).

2. **Exhaustive 11-site call census across `rbitcoin-org/libsecp521r1@5576d1da62415864b2046e0e208ad63f89d95258`:**
   - **4 production call sites (0 can pass `a->infinity == 1`):**
     - *2 calls in pinned consensus files:*
       - `p521/src/eckey_impl.h:135` (`p521_eckey_pubkey_tweak_mul`): sole caller `secp521r1_ec_pubkey_tweak_mul` (`p521_impl.h:728-749`, calling `p521_eckey_pubkey_tweak_mul` at `L741`) loads `p` at `L738` via `secp521r1_pubkey_load` (`p521_impl.h:262-272`), which sets `infinity = 0` and validates `p521_ge_is_valid_var`.
       - `p521/src/modules/silentpayments/main_impl.h:76` (`p521_sp_create_shared_secret`): asserts `VERIFY_CHECK(!p521_ge_is_infinity(public_component))` at `L73`; its callers invoke it at `L268` (after `secp521r1_pubkey_load` at `L261`) and `L604` (after `p521_sp_ge_from_bytes_checked` at `L578` and `p521_ge_is_valid_var` at `L581`), both guaranteeing finite points.
     - *2 calls in unpinned non-consensus modules (counted for whole-repo completeness only, excluded from `pins:`):*
       - `p521/src/modules/ecdh/main_impl.h:71`: loads via `secp521r1_pubkey_load` (finite).
       - `p521/src/modules/ellsq/main_impl.h:436`: loads via `p521_ellsq_decode_ge_var` (`L231-248`, called at `L429`), which substitutes `p521_ge_const_g` whenever the SSWU sum is infinity.
   - **7 test call sites (0 pass `a->infinity == 1`):**
     - `p521/src/tests_exhaustive.c:194, 203, 215, 263` (pass `&p521_ge_const_g`, finite; `L215` tests `0 * G` under the `L209` comment `"Verify scalar 0 / infinity across ecmult_gen, ecmult_const, ecmult, and antipa."`, never passing `pts[0]`).
     - `p521/src/tests_exhaustive.c:312` (passes affine `x = 0` point `&p0`, finite).
     - `p521/src/tests_exhaustive_order_impl.h:165`: under the `L162` comment `"/* ecmult_const over all points and all scalars */"`, line 163 loops `for (p = 1; p < EXHAUSTIVE_TEST_ORDER; p++)`, skipping `group[0]` (the infinity point initialized at `L387`).
     - `p521/src/ctime_tests.c:136` (passes `&g`, i.e., `p521_ge_const_g`, finite).
     - `p521/src/tests.c`, `p521/src/test_verify.c`, `p521/src/test_link.c`, `p521/fuzz/fuzz_p521.c`: **0** direct calls.

3. **Concrete mutation blindness and failure mode:**
   - Removing `p521/src/ecmult_const_impl.h:72-75` (or removing `p521_gej_set_infinity(r);` inside the branch) passes every shipped test suite (`tests.c`, `tests_exhaustive.c`, `tests_exhaustive_order_impl.h` for orders 7/17/61, `test_verify.c`, `test_link.c`, `ctime_tests.c`, `fuzz_p521.c`) in both release and `-DVERIFY` builds.
   - With `L72-75` removed and `a = (0, 0, inf=1)`:
     - Under `-DVERIFY`, `p521_ecmult_odd_multiples_table` immediately aborts at `VERIFY_CHECK(!a->infinity)` (`p521/src/ecmult_impl.h:47`).
     - In full-order release builds (`P521_CONST_GROUPS = 105`), `p521_ecmult_odd_multiples_table` sets `d.z = 0`, `pre[0] = (0, 0, inf=0)`, `globalz = 0`, `zinv = 0`, and `p521_ecmult_table_apply_zinv` zeroes every `pre[i]` to `(0, 0, inf=0)`. Group 104 initializes `r = (0, 0, 1, inf=0)`. Each odd-numbered subsequent iteration doubles `(0, 0, 1, inf=0)` to `z = 0` and `p521_gej_add_ge` flips `r->infinity` to `1`, while each even-numbered iteration triggers `a->infinity` cmov back to `r = (0, 0, 1, inf=0)`. Because `104` is even, `p521_ecmult_const` returns the invalid non-infinity off-curve point `(0, 0, 1, infinity=0)` instead of `O` (verified in clean-room `python3 -I` exact `F_p` arithmetic). Note that under `EXHAUSTIVE_TEST_ORDER` (`P521_CONST_GROUPS = 2`), the single odd loop step accidentally yields `inf=1` in non-`VERIFY` builds, so both the small-order `p = 0` fix (under `-DVERIFY`) and a full-order `tests_exhaustive.c` infinity check are needed.

### 3. Relation to Prior Work

- `GRV-118644` spawned terminal follow-up `LEAD-auto-GRV-118644-1` (`TASK-959954`); `GRV-088733` and `GRV-104414` established the general `add -> half` canonicality and `t[8]` bit-9 bounds (extended above with exact crossing limbs and deterministic 16-scalar PRNG verification).
- `GRV-115526` noted `ecmult_const_impl.h:72-75` as the only early return in `p521_ecmult_const`, and `GRV-072998` audited `p521_eckey_pubkey_tweak_mul`'s caller guards; neither recorded that zero shipped tests exercise `a->infinity == 1` in `p521_ecmult_const`.

### 4. Untrusted Sources Consulted

- Task work packet `TASK-959954` / `LEAD-auto-GRV-118644-1` (data only).
- Pinned files in `rbitcoin-org/libsecp521r1` at `5576d1da62415864b2046e0e208ad63f89d95258` (data only): `p521/src/ecmult_const_impl.h`, `p521/src/ecmult_impl.h`, `p521/src/scalar_impl.h`, `p521/src/curves/secp521r1.h`, `p521/src/group_impl.h`, `p521/src/eckey_impl.h`, `p521/src/modules/silentpayments/main_impl.h`, `p521/src/modules/ecdh/main_impl.h`, `p521/src/modules/ellsq/main_impl.h`, `p521/src/tests_exhaustive.c`, `p521/src/tests_exhaustive_order_impl.h`, `p521/src/ctime_tests.c`, `p521/src/tests.c`, `p521/src/test_verify.c`, `p521/src/test_link.c`, `p521/src/p521_testrand.h`, `p521/fuzz/fuzz_p521.c`.
- Prior records from `/work/repo` (data only): `GRV-118644`, `GRV-115526`, `GRV-072998`, `GRV-088647`, `GRV-088733`, `GRV-104414`.
