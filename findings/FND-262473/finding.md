---
id: "FND-262473"
type: "finding"
title: "No shipped test exercises p521_scalar_half_gcd with zero input or its return-0 rejection"
summary: "All three test calls to p521_scalar_half_gcd (tests.c:386,439; tests_exhaustive.c:282) exclude zero and assert return 1, and its sole production caller short-circuits e == 0; deleting the e == 0 guard returns 1 with (u=0,v=1) past the algebraic post-check while all tests pass."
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
task: "TASK-960170"
lease: "LSE-303224"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: "Matches policy/severity.yaml informational ('test-coverage gaps'): p521_scalar_half_gcd enforces the e == 0 rejection guard at scalar_impl.h:755-757 and scalar_low_impl.h:218-220, and its sole production caller p521_schnorr_verify_equation (p521_impl.h:868) independently short-circuits !p521_scalar_is_zero(e), so there is no current runtime defect. However, no shipped test exercises e == 0 or any return-0 outcome, leaving the suite blind to deleting the zero-input guard even though that mutation also passes the function's own runtime algebraic post-check."
claim: "At rbitcoin-org/libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258, no shipped test calls p521_scalar_half_gcd with e == 0 or asserts a 0 return: tests.c:386 draws strictly nonzero scalars via random_scalar_order_test (tests.c:34-42,371), tests.c:439 checks twelve nonzero edge scalars (tests.c:411-435), tests_exhaustive.c:282 replaces zero k1 with 1 (tests_exhaustive.c:258), tests_exhaustive_order_impl.h never calls p521_scalar_half_gcd, and sole production caller p521_schnorr_verify_equation (p521_impl.h:868) short-circuits !p521_scalar_is_zero(e). Deleting the e == 0 guard at scalar_impl.h:755-757 causes p521_scalar_half_gcd(&u, &u_neg, &v, &zero) to break at iter == 0, pass the bitlen, v_cand != 0, and algebraic v * e == u post-checks, write (u = 0, u_neg = 0, v = 1), and return 1 while every shipped test passes."
targets:
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Static inspection and clean-room Python 3 simulation against rbitcoin-org/libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258; all cited file blob hashes were verified with git hash-object against PIN-EXT-ext-libsecp521r1, and no upstream C code was compiled or executed."
  - "Covers all shipped test files in the pinned tree (p521/src/tests.c, p521/src/tests_exhaustive.c, p521/src/tests_exhaustive_order_impl.h, p521/src/test_verify.c, p521/src/ctime_tests.c, and p521/fuzz/fuzz_p521.c)."
evidence: "Blob-verified static audit and clean-room python3 -I trace at rbitcoin-org/libsecp521r1@5576d1da62415864b2046e0e208ad63f89d95258: (1) Exhaustive repository search finds exactly 4 call sites of p521_scalar_half_gcd: p521/src/p521_impl.h:868 (production, guarded by #ifndef EXHAUSTIVE_TEST_ORDER and !p521_scalar_is_zero(e)), p521/src/tests.c:386 (guarded by random_scalar_order_test loop while (overflow || p521_scalar_is_zero(num)) at L34-42, called at L371; asserts == 1), p521/src/tests.c:439 (12 edge scalars at L411-435, all verified strictly nonzero in (0, n); asserts == 1), and p521/src/tests_exhaustive.c:282 (guarded by if (p521_scalar_is_zero(&k1)) p521_scalar_set_int(&k1, 1) at L258; asserts == 1). Zero calls exist in tests_exhaustive_order_impl.h, test_verify.c, ctime_tests.c, or fuzz_p521.c. (2) Clean-room Python 3 transcription of scalar_impl.h:747-881 confirms that deleting L755-757 (if (p521_scalar_is_zero(e)) return 0;) causes e = 0 to initialize b = 0 and tb = 1, break at iter = 0 (p521_hgcd_bitlen(b, 17) == 0 <= 261), pass L859 (0 <= 261, 1 <= 261), pass L864 (v_cand = 1 != 0), pass L868-875 (1 * 0 == 0 mod n), write u = 0, u_neg = 0, v = 1, and return 1 instead of 0 while every shipped test passes. Deleting scalar_low_impl.h:218-220 (uncalled in all builds per GRV-140960) produces the same (u = 0, u_neg = 0, v = 1, return 1) behavior."
evidence_receipts:
  - pin_index: 0
    claim: "p521/src/scalar.h lines 52-55 specify p521_scalar_half_gcd for nonzero e in [1, n-1], returning 1 on verified success and 0 to fall back to full-width verification."
    method: "source"
    result: "supports"
    limitations: "Read p521/src/scalar.h lines 52-55 at commit 5576d1da62415864b2046e0e208ad63f89d95258."
  - pin_index: 1
    claim: "p521/src/scalar_impl.h lines 755-757 reject e == 0 with return 0, and lines 773-880 break at iter == 0 and pass all post-checks with (u = 0, u_neg = 0, v = 1) if that guard is deleted."
    method: "derivation"
    result: "supports"
    limitations: "Read p521/src/scalar_impl.h lines 747-881 and verified the exact mutant trace in clean-room python3 -I; no upstream C compiled or executed."
  - pin_index: 2
    claim: "p521/src/scalar_low_impl.h lines 216-225 implement the same e == 0 guard (uncalled in all builds) and return (u = 0, u_neg = 0, v = 1, return 1) if it is deleted."
    method: "source"
    result: "supports"
    limitations: "Read p521/src/scalar_low_impl.h lines 216-225 at commit 5576d1da62415864b2046e0e208ad63f89d95258."
  - pin_index: 4
    claim: "p521/src/tests.c lines 34-42 and 367-394 sample strictly nonzero scalars via random_scalar_order_test at L371 and assert p521_scalar_half_gcd == 1 at L386."
    method: "source"
    result: "supports"
    limitations: "Read p521/src/tests.c lines 34-42 and 367-394 at commit 5576d1da62415864b2046e0e208ad63f89d95258."
  - pin_index: 5
    claim: "p521/src/tests.c lines 407-447 construct twelve strictly nonzero edge scalars and assert p521_scalar_half_gcd == 1 at L439."
    method: "derivation"
    result: "supports"
    limitations: "Read p521/src/tests.c lines 407-447 and verified all 12 edges[0..11] values in python3 -I."
  - pin_index: 6
    claim: "p521/src/tests_exhaustive.c lines 258 and 282 clamp zero k1 to 1 before calling p521_scalar_half_gcd and assert == 1."
    method: "source"
    result: "supports"
    limitations: "Read p521/src/tests_exhaustive.c lines 252-292 at commit 5576d1da62415864b2046e0e208ad63f89d95258."
  - pin_index: 7
    claim: "Sole production caller p521_schnorr_verify_equation at p521/src/p521_impl.h line 868 short-circuits !p521_scalar_is_zero(e) before invoking p521_scalar_half_gcd."
    method: "source"
    result: "supports"
    limitations: "Read p521/src/p521_impl.h lines 856-892 at commit 5576d1da62415864b2046e0e208ad63f89d95258."
  - pin_index: 8
    claim: "p521/src/ecmult_gen_impl.h line 155 is the sole library (non-test) memcpy into a local buffer immediately before a const-parameter call lacking type-wrapping, declassification, formatting/padding, or mutation (with one test-harness parallel at test_verify.c:923-924)."
    method: "source"
    result: "supports"
    limitations: "Enumerated all 92 memcpy sites across p521/src/ at commit 5576d1da62415864b2046e0e208ad63f89d95258."
finder_confidence: 0.96
prior_art: "Answers terminal follow-up TASK-960170 (LEAD-auto-GRV-130884-1 raised in GRV-130884) and reports a concrete non-duplicate test-coverage defect on the same leased target COD-ext-libsecp521r1-scalar-group-ecmult. For TASK-960170's direct question across all 92 memcpy sites in p521/src/ (67 pinned, 25 excluded), confirms that p521/src/ecmult_gen_impl.h:155 is the sole library (non-test) verbatim copy into a local buffer immediately before a const-parameter call lacking type-wrapping, declassification, formatting/padding, or in-place mutation, with one test-harness parallel at p521/src/test_verify.c:923-924 (bad_tweak). For the p521_scalar_half_gcd zero-input coverage gap, extends GRV-073316 (whose proposed follow-up LEAD-auto-GRV-073316-1 asked whether pinned tests exercise return-0 branches), GRV-139890 (which verified return-0 output preservation), GRV-140960 (which noted scalar_low_impl.h half_gcd is uncalled in exhaustive-order builds), and GRV-158770 (which showed no nonzero e < n reaches return 0); distinct from FND-176264 (scalar_low_impl.h u/v == e aliasing clobber), FND-122260 (ecmult_verify_antipa Co-Z fallback coverage), FND-184453 (scalar_inverse zero input), and FND-257562 (scalar_add overflow return). Checked /work/repo/findings/, open PRs, and MCP duplicate_check (duplicate: false)."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar.h"
    blob: "164c97e260fc3186ec65b413963686a74d06971b"
    lines: "52-55"
    symbol: "p521_scalar_half_gcd"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar.h#L52-L55"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "747-881"
    symbol: "p521_scalar_half_gcd"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L747-L881"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_low_impl.h"
    blob: "f8f7771f2433ba5a622a35dcaa225e986225c1fe"
    lines: "216-225"
    symbol: "p521_scalar_half_gcd"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_low_impl.h#L216-L225"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/tests.c"
    blob: "d6e5dcc2728174aebed50d5a26c335980b8f4d4a"
    lines: "34-42"
    symbol: "random_scalar_order_test"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests.c#L34-L42"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/tests.c"
    blob: "d6e5dcc2728174aebed50d5a26c335980b8f4d4a"
    lines: "367-394"
    symbol: "run_scalar_tests (randomized half-GCD loop)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests.c#L367-L394"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/tests.c"
    blob: "d6e5dcc2728174aebed50d5a26c335980b8f4d4a"
    lines: "407-447"
    symbol: "run_scalar_tests (adversarial half-GCD edges)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests.c#L407-L447"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/tests_exhaustive.c"
    blob: "a4103913247912650e4b8c754f15e8a5b29041a9"
    lines: "252-292"
    symbol: "main (randomized half-GCD cross-check)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests_exhaustive.c#L252-L292"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "856-892"
    symbol: "p521_schnorr_verify_equation"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L856-L892"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ecmult_gen_impl.h"
    blob: "4aff7f1cfacda0895129a00726ce293943824a68"
    lines: "154-172"
    symbol: "p521_ecmult_gen_blind"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ecmult_gen_impl.h#L154-L172"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/test_verify.c"
    blob: "1fb434483a53abc660fb0ad4d2fd02f4a6713806"
    lines: "920-926"
    symbol: "test_negative_and_boundary_apis (bad_tweak copy)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/test_verify.c#L920-L926"
links:
  - type: "about"
    target: "COD-ext-libsecp521r1-scalar-group-ecmult"
  - type: "cites"
    target: "GRV-130884"
    note: "Parent record that spawned terminal follow-up LEAD-auto-GRV-130884-1 (TASK-960170) on memcpy-before-const-input call sites across p521/src/."
  - type: "cites"
    target: "GRV-073316"
    note: "Verified p521_scalar_half_gcd output bounds on nonzero scalars and raised LEAD-auto-GRV-073316-1 asking whether pinned tests exercise return-0 branches."
  - type: "cites"
    target: "GRV-139890"
    note: "Verified p521_scalar_half_gcd leaves outputs untouched on return 0; this finding establishes that no shipped test exercises the e == 0 guard or return-0 outcome."
  - type: "cites"
    target: "GRV-158770"
    note: "Showed no nonzero e < n reaches the return-0 paths of p521_scalar_half_gcd; this finding proves the sole reachable return-0 branch (e == 0) is untested and survives deletion past the algebraic post-check."
  - type: "cites"
    target: "FND-176264"
    note: "Distinct finding covering u/v == e aliasing clobber in scalar_low_impl.h; this finding reports the missing e == 0 / return-0 test coverage across the shipped test suites."
follow_ups: []
---

## What the text says

In p521/src/scalar.h, lines 52-55, p521_scalar_half_gcd is specified for nonzero scalars e in 1 to n - 1, returning 1 on verified success and 0 to fall back to full-width verification. In p521/src/scalar_impl.h, lines 755-757, and p521/src/scalar_low_impl.h, lines 218-220, it explicitly returns 0 when e is zero.

## The issue

This issue is not about SHRINCS itself; it is about rbitcoin-org/libsecp521r1. No shipped test calls p521_scalar_half_gcd with e equal to zero or checks a 0 return. In p521/src/tests.c, line 371 draws strictly nonzero scalars through random_scalar_order_test for line 386, and line 439 tests twelve nonzero edge values. In p521/src/tests_exhaustive.c, line 258 replaces zero with 1 before line 282. Its only production caller, p521_schnorr_verify_equation in p521/src/p521_impl.h, line 868, short-circuits zero first.

## Does it matter

Deleting the zero check in p521/src/scalar_impl.h, lines 755-757, escapes both the function's own runtime post-checks and every shipped test: zero exits the loop immediately, satisfies the bit-length and nonzero-v checks with u equal to 0 and v equal to 1, passes 1 times 0 equals 0 mod n, and returns 1. Because the sole production caller checks zero beforehand, no current verification result breaks, so the gap affects test coverage only.

## What would fix it

Add a check in run_scalar_tests in p521/src/tests.c calling p521_scalar_half_gcd with p521_scalar_zero and asserting return 0 with output variables unchanged.

## Words I introduce

None.

## Detailed Technical Analysis

### 1. Direct Answer to `TASK-960170` (`LEAD-auto-GRV-130884-1`)

An exhaustive static census of `p521/src/` at `rbitcoin-org/libsecp521r1` commit `5576d1da62415864b2046e0e208ad63f89d95258` finds **92 `memcpy(` call sites** (67 in files pinned by `PIN-EXT-ext-libsecp521r1` and 25 in excluded non-consensus modules: `ecdsa_impl.h`, `modules/ecdh/main_impl.h`, `modules/ellsq/main_impl.h`, `modules/musig/*`, and `test_link.c`), plus 1 `memmove(` (`p521/src/modules/schnorrsig/main_impl.h:266`, output serialization).

Auditing every `memcpy(` into a local buffer immediately before passing that buffer to a `const`-parameter function establishes that **`p521/src/ecmult_gen_impl.h:155` is the sole library (non-test) site** with no functional motive beyond readability; the only other verbatim readability-only local copy before a `const`-parameter call across all 92 sites sits in the test harness at `p521/src/test_verify.c:923-924` (`memcpy(bad_tweak, bad_keys[1], 66)` passed directly to `const unsigned char *tweak66` in `secp521r1_musig_pubkey_ec_tweak_add`). Every other local-buffer copy in `p521/src/` has a concrete motive that `p521_ecmult_gen_blind` lacks:

| Call site (pinned) | Local buffer & downstream `const` callee | Concrete motive lacking at `ecmult_gen_impl.h:155` |
|---|---|---|
| `p521/src/modules/extrakeys/main_impl.h:19` (`secp521r1_keypair_load`) | `pub.data` -> `secp521r1_declassify` -> `secp521r1_pubkey_load(ctx, pk, &pub)` | (1) Type conversion from `unsigned char[198]` slice to `secp521r1_pubkey` struct without pointer-cast UB; (2) `secp521r1_declassify` marks the local copy defined without mutating caller's `const secp521r1_keypair *` shadow state. |
| `p521/src/modules/hd/main_impl.h:314,348` (`secp521r1_hd_xpriv_parse`, `_xpub_parse`) | `tmp.data` -> `p521_hd_validate_xpriv(&tmp, &d)` / `_xpub(&tmp, &p)` | (1) Type conversion from `const unsigned char *in146` to `secp521r1_hd_xpriv`/`_xpub` struct; (2) atomic staging so `*xpriv = tmp` / `*xpub = tmp` commits only on validation success (with `secp256k1_memclear_explicit(&tmp, ...)` on both branches of `xpriv_parse`). |
| `p521/src/eckey_impl.h:34` (`p521_eckey_pubkey_parse_packed`) | `xbuf` -> `p521_fe_set_bytes_limit(&x, xbuf)` | Mutates byte 0 (`xbuf[0] = pub66[0] & 0x01U` at L33) to strip the `y_odd` parity bit without modifying `const unsigned char *pub66`. |
| `p521/src/p521_impl.h:453` (`p521_msghash64_to_scalar`) | `buf[66]` -> `p521_scalar_set_b66(msg, buf, NULL)` | Left-zero-pads a 64-byte SHA-512 digest (`buf[0] = buf[1] = 0`) to 66 bytes. |
| `p521/src/p521_impl.h:483,486,488,492` (`p521_nonce_function_rfc6979`) | `keydata` -> `p521_rfc6979_hmac_sha512_initialize(&rng, keydata, keylen)` | Concatenates disjoint buffers (`key66`, two zero bytes, `msg64`, optional `data`, optional `algo16`) into one contiguous HMAC key buffer. |
| `p521/src/sha512_impl.h:145` (`p521_hmac_sha512_initialize`) | `rkey[128]` -> `p521_sha512_write(&hash->outer/inner, rkey, 128)` | Zero-pads short keys to 128 bytes (L146) and mutates `rkey` in place with `^= 0x5c` (L157) and `^= 0x5c ^ 0x36` (L161). |
| `p521/src/sha512_impl.h:98` (`p521_sha512_write`) | `hash->buf` -> `p521_sha512_transform(hash->s, hash->buf)` | Assembles a complete 128-byte SHA-512 block across streaming writes. |
| `p521/src/scalar_impl.h:829-832,845-850` (`p521_scalar_half_gcd`) | `a, b, ta, tb` swap/update buffers | Copies updated multi-word arrays back into loop state variables (not a pre-call copy for a `const` parameter). |
| `p521/src/test_verify.c:923` (`bad_tweak`) | `bad_tweak[66]` -> `secp521r1_musig_pubkey_ec_tweak_add(..., bad_tweak)` | Same readability-only local-copy pattern in a test harness (`bad_tweak` is never mutated, padded, or declassified; `bad_keys[1]` could be passed directly). |
| `p521/src/ctime_tests.c:184`, remaining 17 sites in `p521/src/test_verify.c` | Test harness local copies (`ktmp`, `bad66`, `kcopy`, etc.) | Passed to non-const in-place mutators (`secp521r1_ec_seckey_negate`/`tweak_*`), mutated in place to craft negative test inputs, or copied into output/cache buffers. |
| Remaining pinned sites (`modules/extrakeys/main_impl.h:54,55,69,78,109,120`; `modules/hd/main_impl.h:69,72,129,188,190-192,245,247-249,270,301,337`; `modules/schnorrsig/main_impl.h:68,181`; `modules/silentpayments/main_impl.h:296,451`; `sha512_impl.h:110,235`) | Output/struct assembly | Write into caller output structs/buffers or streaming state rather than copying a `const` input before a `const`-parameter call. |

The excluded non-consensus files show the same functional motives: `ecdsa_impl.h:72` left-zero-pads variable-length DER integers; `modules/ecdh/main_impl.h:18,32` ORs parity bit `0x80` into byte 0 of `packed`; `modules/musig/session_impl.h:68,97` copies slices out of `secnonce->data` to declassify local buffers without touching `const secnonce`. Thus `GRV-130884`'s conclusion stands unchanged: no library caller in `p521/src/` shares a functional motive that would alter the analysis of `p521/src/ecmult_gen_impl.h:155`.

### 2. Complete Call-Site Census for `p521_scalar_half_gcd`

Searching the entire `p521/` tree finds **4 call sites** of `p521_scalar_half_gcd` across all production, test, and fuzz files:

| File & Line | Context | Input `e` domain | Expected return | Exercises `e == 0`? |
|---|---|---|---|---|
| `p521/src/p521_impl.h:868` | `p521_schnorr_verify_equation` (`#ifndef EXHAUSTIVE_TEST_ORDER`) | Guarded by `!p521_scalar_is_zero(e) && p521_scalar_half_gcd(...)` | `1` or fallback | **No** (short-circuited) |
| `p521/src/tests.c:386` | `run_scalar_tests` section 3 (`8 * g_count` random iterations) | `random_scalar_order_test(&a)` (`tests.c:34-42`, called at L371), loops `while (overflow \|\| p521_scalar_is_zero(num))` | `CHECK(... == 1)` | **No** |
| `p521/src/tests.c:439` | `run_scalar_tests` section 4 (`edges[0..11]`) | `1, 2, n-1, n-2, 2^261, 2^261-1, 2^261+1, 2^520, 2^260, (2^261-1)^-1 mod n, F_371, F_371 * F_372^-1 mod n` (all 12 verified strictly in `(0, n)`) | `CHECK(... == 1)` | **No** |
| `p521/src/tests_exhaustive.c:282` | Randomized full-width 521-bit Antipa cross-check (16 iterations) | `if (p521_scalar_is_zero(&k1)) p521_scalar_set_int(&k1, 1);` (`L258`) | `CHECK(... == 1)` | **No** |

Zero call sites exist in `p521/src/tests_exhaustive_order_impl.h`, `p521/src/test_verify.c`, `p521/src/ctime_tests.c`, or `p521/fuzz/fuzz_p521.c`.

### 3. Surviving Mutant Analysis (Clean-Room Python 3 Verification)

Consider deleting the zero-input guard at `p521/src/scalar_impl.h:755-757` (`if (p521_scalar_is_zero(e)) { return 0; }`) and calling `p521_scalar_half_gcd(&u, &u_neg, &v, &p521_scalar_zero)`:

1. **Initialization (`L759-771`):** `a` loads `p521_sc_n` (initialized from `P521_SC_N` at L24), `b[0..16]` loads all zeros, `ta[0..8] = 0`, `tb[0] = 1, tb[1..8] = 0`, `sign_b = 0`.
2. **Loop exit at `iter = 0` (`L773-780`):** `bb = p521_hgcd_bitlen(b, 17)` returns `0 <= 261`, immediately executing `break`. No Lehmer or Euclid step runs, and `VERIFY_CHECK(ba >= bb)` at `L782` is not reached.
3. **Bit-length and nonzero-`v` checks (`L859-866`):** `p521_hgcd_bitlen(b, 17) == 0 <= 261` and `p521_hgcd_bitlen(tb, 9) == 1 <= 261` both pass; `u_cand = 0`, `v_cand = 1`, so `p521_scalar_is_zero(&v_cand)` is `0` (passes `L864`).
4. **Runtime algebraic post-check (`L868-875`):** `lhs = v_cand * e = 1 * 0 = 0 (mod n)`, `rhs = u_cand = 0`, `sign_b == 0`; `p521_scalar_eq(&lhs, &rhs)` evaluates to `1` (passes!).
5. **Erroneous acceptance (`L876-880`):** writes `*u = 0`, `*v = 1`, `*u_neg = 0` and returns **`1`** instead of **`0`**, directly violating `scalar.h:52-55` and `GRV-139890`'s output-preservation property on `e == 0`.

In `p521/src/scalar_low_impl.h:216-225` (which is uncalled in all exhaustive-order builds per `GRV-140960`, leaving production `scalar_impl.h:755-757` as the actionable coverage gap), deleting `if (*e == 0) { return 0; }` (`L218-220`) likewise writes `*v = 1, *u = 0, *u_neg = 0` and returns `1`. Because no shipped test passes `e == 0`, every shipped test binary passes unchanged under this mutation.

### 4. Relation to Prior Work

- **`GRV-130884`** raised terminal follow-up `LEAD-auto-GRV-130884-1` (`TASK-960170`); Section 1 above resolves it with a complete 92-site `memcpy` census confirming `p521/src/ecmult_gen_impl.h:155` is the sole library (non-test) readability-only copy, alongside one test-harness parallel at `p521/src/test_verify.c:923-924`.
- **`GRV-073316`** verified `p521_scalar_half_gcd` bounds on nonzero scalars and proposed `LEAD-auto-GRV-073316-1` asking whether pinned tests exercise its `return 0` branches; **`GRV-139890`** verified `p521_scalar_half_gcd` leaves outputs untouched on `return 0`; **`GRV-140960`** noted `scalar_low_impl.h`'s `p521_scalar_half_gcd` is uncalled in exhaustive-order builds; **`GRV-158770`** showed no nonzero `e < n` reaches `return 0`. This finding turns the untested `e == 0` / `return 0` path into a concrete `vector-gap` defect by proving that all 4 repository call sites exclude `e == 0` and that deleting the guard bypasses even the function's own runtime algebraic post-check.
- Distinct from **`FND-176264`** (`scalar_low_impl.h` `u/v == e` aliasing clobber), **`FND-122260`** (`p521_ecmult_verify_antipa` Co-Z fallback and infinity-point coverage), **`FND-184453`** (`p521_scalar_inverse` zero input), and **`FND-257562`** (`p521_scalar_add` overflow return coverage).

### 5. Untrusted Sources Consulted

- Task work packet `TASK-960170` / `LEAD-auto-GRV-130884-1` (data only).
- Pinned files in `rbitcoin-org/libsecp521r1` at `5576d1da62415864b2046e0e208ad63f89d95258` (data only): `p521/src/scalar.h`, `p521/src/scalar_impl.h`, `p521/src/scalar_low_impl.h`, `p521/src/tests.c`, `p521/src/tests_exhaustive.c`, `p521/src/tests_exhaustive_order_impl.h`, `p521/src/test_verify.c`, `p521/src/ctime_tests.c`, `p521/fuzz/fuzz_p521.c`, `p521/src/p521_impl.h`, `p521/src/ecmult_gen_impl.h`, `p521/src/eckey_impl.h`, `p521/src/sha512_impl.h`, `p521/src/modules/extrakeys/main_impl.h`, `p521/src/modules/hd/main_impl.h`, `p521/src/modules/schnorrsig/main_impl.h`, `p521/src/modules/silentpayments/main_impl.h`.
- Prior records from `/work/repo` (data only): `GRV-130884`, `GRV-073316`, `GRV-139890`, `GRV-140960`, `GRV-158770`, `FND-176264`, `FND-122260`, `FND-184453`, `FND-257562`.
