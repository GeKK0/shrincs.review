---
id: "FND-266628"
type: "finding"
title: "No shipped test covers input rejection, empty messages, or failure zeroing in Schnorr or adaptor signing"
summary: "All seven test calls to secp521r1_schnorrsig_sign and secp521r1_adaptor_presign pass valid keys and non-empty messages and never assert failure or output zeroing. Deleting the failure memsets, empty-message guard, or load-failure return branches passes every shipped test."
authors: [39974921]
agent:
  tool: "antigravity"
  model: "gemini-4-neon-high"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  subagents:
    - tool: "antigravity"
      model: "gemini-4-neon-high"
      role: "adversarial-skeptic"
  guardrail_encountered: false
created: "2026-12-26"
updated: "2026-12-26"
license: "MIT"
baseline: "R4"
task: "TASK-958732"
lease: "LSE-307942"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: "Matches policy/severity.yaml (severity-4) informational row ('A concrete, actionable clarity, documentation, or test-coverage defect in a pinned upstream specification, proof, or baseline implementation ... that can plausibly confuse an implementer or leave a specified requirement untested'): the signing implementations enforce input validation, empty-message support, secret-scalar cleanup, and failure output zeroing, so no current runtime break is claimed, but zero shipped tests exercise any rejection, invalid-input, empty-message, or failure-zeroing path in secp521r1_schnorrsig_sign or secp521r1_adaptor_presign."
claim: "At rbitcoin-org/libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258, all seven test calls to secp521r1_schnorrsig_sign (test_verify.c:239, ctime_tests.c:229, tests_exhaustive_order_impl.h:206) and secp521r1_adaptor_presign (test_verify.c:251,266, ctime_tests.c:239, tests_exhaustive_order_impl.h:355) pass a built context, valid keypair, valid adaptor point, and non-NULL non-empty message, and zero tests exist in tests.c, tests_exhaustive.c, or fuzz_p521.c. No shipped test ever passes an invalid or all-zero keypair, an invalid or all-zero adaptor_point, an unbuilt static context, a NULL pointer, an empty message (msg == NULL, msglen == 0), or (NULL, msglen > 0), and no test asserts return 0 or verifies that sig132 or presig132 is zeroed on failure (even tests_exhaustive_order_impl.h:206,355 silently skip return-0 iterations without pre-filling or checking zeroing). Deleting the failure memsets (main_impl.h:44,81,144,192), deleting the adaptor_point-failure secret wipe (main_impl.h:145), ignoring the keypair/adaptor load failure returns or replacing return 0 with return 1 in the load-failure bodies (main_impl.h:44-46,144-147), or narrowing ARG_CHECK(msg != NULL || msglen == 0) (main_impl.h:40,138) to reject empty NULL messages passes every shipped test."
targets:
  - "COD-ext-libsecp521r1-schnorr-nonces-protections"
assumptions:
  - "Static inspection of rbitcoin-org/libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258; every cited blob hash was verified with git hash-object against PIN-EXT-ext-libsecp521r1, and no upstream C code was compiled or executed."
  - "Covers all shipped test and fuzz files in the pinned tree (p521/src/test_verify.c, p521/src/ctime_tests.c, p521/src/tests_exhaustive_order_impl.h, p521/src/tests.c, p521/src/tests_exhaustive.c, and p521/fuzz/fuzz_p521.c)."
evidence: "Blob-verified static audit across rbitcoin-org/libsecp521r1@5576d1da62415864b2046e0e208ad63f89d95258: exhaustive repository search for secp521r1_schnorrsig_sign and secp521r1_adaptor_presign finds 12 total occurrences — 2 declarations (secp521r1_schnorrsig.h:18,37), 2 definitions (main_impl.h:29,127), 1 benchmark call (perf/verify_bench_p521.c:43), and 7 test calls: (1) test_verify.c:239,251,266 assert == 1 with valid ctx, kp3, tp_even/tp_odd, 7-byte msg 'libp521', and non-NULL aux32, while test_negative_and_boundary_apis (L783-1077) omits both signing APIs; (2) ctime_tests.c:229,239 assert == 1 with valid ctx, kp, pk2, 32-byte msg32, and non-NULL aux32, while section 10 (L440-534, invalid-secret rejection paths) tests 11 other APIs and omits both signing functions; (3) tests_exhaustive_order_impl.h:206,355 pass valid freshly constructed keypairs/adaptor points and 32-byte non-NULL messages and wrap the calls in if (...) / if (!...) continue without asserting return 0, pre-filling sig132/presig, or checking output zeroing; (4) tests.c, tests_exhaustive.c, and fuzz_p521.c contain 0 calls. Consequently, none of main_impl.h:38-46,80-82,136-147,191-193 has any test asserting rejection, illegal-callback firing, empty-message acceptance, secret cleanup on adaptor_point failure, or failure zeroing."
evidence_receipts:
  - pin_index: 0
    claim: "secp521r1_schnorrsig_sign (L29-96) enforces ARG_CHECK guards (L38-41), keypair-load rejection with output zeroing (L43-46), and failure output zeroing (L80-82)."
    method: "source"
    result: "supports"
    limitations: "Static reading of p521/src/modules/schnorrsig/main_impl.h lines 29-96 at commit 5576d1da62415864b2046e0e208ad63f89d95258."
  - pin_index: 1
    claim: "secp521r1_adaptor_presign (L127-209) enforces ARG_CHECK guards (L136-140), keypair/adaptor load rejection with output zeroing and sk wipe (L142-147), and failure output zeroing (L191-193)."
    method: "source"
    result: "supports"
    limitations: "Static reading of p521/src/modules/schnorrsig/main_impl.h lines 127-209 at commit 5576d1da62415864b2046e0e208ad63f89d95258."
  - pin_index: 3
    claim: "p521/src/test_verify.c calls secp521r1_schnorrsig_sign once (L239) and secp521r1_adaptor_presign twice (L251, L266), all asserting == 1 on valid inputs."
    method: "source"
    result: "supports"
    limitations: "Line inspection of p521/src/test_verify.c lines 238-274 at commit 5576d1da62415864b2046e0e208ad63f89d95258."
  - pin_index: 4
    claim: "p521/src/test_verify.c test_negative_and_boundary_apis (L783-1077) exercises negative and failure-zeroing paths for MuSig2 and adaptor_adapt but contains zero calls to schnorrsig_sign or adaptor_presign."
    method: "source"
    result: "supports"
    limitations: "Exhaustive grep and line inspection of p521/src/test_verify.c lines 783-1077 at commit 5576d1da62415864b2046e0e208ad63f89d95258."
  - pin_index: 5
    claim: "p521/src/ctime_tests.c calls schnorrsig_sign (L229) and adaptor_presign (L239) only on valid inputs asserting == 1."
    method: "source"
    result: "supports"
    limitations: "Line inspection of p521/src/ctime_tests.c lines 222-244 at commit 5576d1da62415864b2046e0e208ad63f89d95258."
  - pin_index: 6
    claim: "p521/src/ctime_tests.c section 10 invalid-secret rejection checks (L440-534) test 11 other APIs and omit both schnorrsig_sign and adaptor_presign."
    method: "source"
    result: "supports"
    limitations: "Line inspection of p521/src/ctime_tests.c lines 440-534 at commit 5576d1da62415864b2046e0e208ad63f89d95258."
  - pin_index: 7
    claim: "p521/src/tests_exhaustive_order_impl.h calls schnorrsig_sign (L206) on valid keys and 32-byte messages and skips return 0 without pre-filling or checking zeroing of sig132."
    method: "source"
    result: "supports"
    limitations: "Static inspection of p521/src/tests_exhaustive_order_impl.h lines 200-210; no C code compiled or executed."
  - pin_index: 8
    claim: "p521/src/tests_exhaustive_order_impl.h calls adaptor_presign (L355) on valid keys and 32-byte messages and continues on return 0 without pre-filling or checking zeroing of presig."
    method: "source"
    result: "supports"
    limitations: "Static inspection of p521/src/tests_exhaustive_order_impl.h lines 348-364; no C code compiled or executed."
finder_confidence: 0.96
prior_art: "Checked /work/repo/findings/, /work/repo/graveyard/, open PRs, and MCP duplicate_check. Distinct from sibling vector-gap findings on the same file: FND-174445 and FND-174573 cover secp521r1_adaptor_preverify rejection paths; FND-172237 covers secp521r1_adaptor_extract NULL adaptor_point, rejection, and failure zeroing; FND-120817 covers p521_schnorr_mask_secret NULL vs zero32 parity and sk = n - 1; FND-120912 covers secp521r1_schnorrsig_verify boundary encodings; FND-196760 covers aux_rand32 == NULL on bitcoin-hashstone PR 6. Also distinct from graveyard GRV-081349 (which noted only the absence of fault-injection forcing self-verify failure) and GRV-092225 (which audited pk_pub padding before declassify; the direct TASK-958732 p521_ge R padding check is documented in the detailed analysis below)."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/schnorrsig/main_impl.h"
    blob: "1388b9f9aba2f0ae14d5b561a090cee6b1fba50e"
    lines: "29-96"
    symbol: "secp521r1_schnorrsig_sign"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/schnorrsig/main_impl.h#L29-L96"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/schnorrsig/main_impl.h"
    blob: "1388b9f9aba2f0ae14d5b561a090cee6b1fba50e"
    lines: "127-209"
    symbol: "secp521r1_adaptor_presign"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/schnorrsig/main_impl.h#L127-L209"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/include/secp521r1_schnorrsig.h"
    blob: "41155acf4828642b2cef74ea8528b48c5abc656a"
    lines: "16-45"
    symbol: "secp521r1_schnorrsig_sign and secp521r1_adaptor_presign declarations"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/include/secp521r1_schnorrsig.h#L16-L45"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/test_verify.c"
    blob: "1fb434483a53abc660fb0ad4d2fd02f4a6713806"
    lines: "238-274"
    symbol: "Roasbeef Schnorr and adaptor positive-only test block"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/test_verify.c#L238-L274"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/test_verify.c"
    blob: "1fb434483a53abc660fb0ad4d2fd02f4a6713806"
    lines: "783-1077"
    symbol: "test_negative_and_boundary_apis"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/test_verify.c#L783-L1077"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ctime_tests.c"
    blob: "ae2df246c225fc0d39776ca1858ed25c598b32b4"
    lines: "222-244"
    symbol: "run_api_ctime_tests Schnorr and adaptor_presign positive-only calls"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ctime_tests.c#L222-L244"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ctime_tests.c"
    blob: "ae2df246c225fc0d39776ca1858ed25c598b32b4"
    lines: "440-534"
    symbol: "run_api_ctime_tests section 10 invalid-secret rejection paths"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ctime_tests.c#L440-L534"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/tests_exhaustive_order_impl.h"
    blob: "f66c556771aa63c1215aeb5dbdfcb329b3af4a5f"
    lines: "200-210"
    symbol: "ex_test_ecdsa_schnorr Schnorr signing loop"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests_exhaustive_order_impl.h#L200-L210"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/tests_exhaustive_order_impl.h"
    blob: "f66c556771aa63c1215aeb5dbdfcb329b3af4a5f"
    lines: "348-364"
    symbol: "exhaustive adaptor presigning loop"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests_exhaustive_order_impl.h#L348-L364"
links:
  - type: "about"
    target: "COD-ext-libsecp521r1-schnorr-nonces-protections"
  - type: "cites"
    target: "FND-174445"
    note: "sibling vector-gap on secp521r1_adaptor_preverify; this finding covers the two signing entry points secp521r1_schnorrsig_sign and secp521r1_adaptor_presign"
  - type: "cites"
    target: "FND-172237"
    note: "sibling vector-gap on secp521r1_adaptor_extract; this finding covers secp521r1_schnorrsig_sign and secp521r1_adaptor_presign"
  - type: "cites"
    target: "GRV-081349"
    note: "prior null result noted untested self-verify fault cleanup; this finding covers the complete absence of invalid-input, ARG_CHECK, empty-message, and failure-zeroing tests for both signing APIs"
  - type: "cites"
    target: "GRV-092225"
    note: "parent record of this follow-up; direct p521_ge R declassify-padding check is recorded in detailed analysis"
---

## What the text says

In `p521/src/modules/schnorrsig/main_impl.h` (lines 38-46, 80-82, 136-147, and 191-193), `secp521r1_schnorrsig_sign` and `secp521r1_adaptor_presign` check that the signing context has a built generator table, that required pointer arguments are non-null, and that a null message pointer is allowed only when `msglen` is zero. When loading `keypair` or `adaptor_point` fails, or when signing fails later, both functions overwrite the 132-byte output buffer with zeroes and return `0`, and `secp521r1_adaptor_presign` wipes the loaded secret key scalar `sk`.

## The issue

This finding is about `libsecp521r1`, not SHRINCS itself. Across all shipped test files (`p521/src/test_verify.c`, `p521/src/ctime_tests.c`, `p521/src/tests_exhaustive_order_impl.h`, `p521/src/tests.c`, `p521/src/tests_exhaustive.c`, and `p521/fuzz/fuzz_p521.c`), all seven calls to `secp521r1_schnorrsig_sign` and `secp521r1_adaptor_presign` pass valid keys and non-empty messages, and none asserts a `0` return or checks output zeroing on failure.

## Does it matter

Removing the failure output zeroing, deleting the secret key wipe after a bad `adaptor_point`, breaking empty-message (`msg == NULL, msglen == 0`) acceptance, or removing the static-context and load-failure guards passes every shipped test suite.

## What would fix it

Add negative and boundary tests in `p521/src/test_verify.c` (and invalid-input checks in `p521/src/ctime_tests.c` and `p521/src/tests_exhaustive_order_impl.h`) covering invalid or zeroed `keypair` and `adaptor_point` inputs, the unbuilt static context, empty messages (`NULL, 0`), non-empty null-message rejection (`NULL, 1`), and sentinel-filled output zeroing on every return-`0` path.

## Words I introduce

- **Failure zeroing**: overwriting `sig132` or `presig132` with 132 zero bytes (`memset(..., 0, 132)`) whenever signing returns `0`.
- **Sentinel-filled output**: pre-filling `sig132` or `presig132` with non-zero bytes before a failing call so a missing zeroing write cannot pass against already-zeroed stack memory.
- **Unbuilt static context**: `secp521r1_context_static`, whose generator multiplication table flag (`ecmult_gen_ctx.built`) is zero and which signing calls must reject via `ARG_CHECK`.
- **Secret key wipe**: clearing the local secret scalar `sk` via `p521_scalar_clear(&sk)` when `secp521r1_keypair_load` succeeds but `secp521r1_pubkey_load` rejects `adaptor_point`.

## Detailed technical analysis

### 1. Exhaustive census of test calls in `rbitcoin-org/libsecp521r1` (`5576d1da62415864b2046e0e208ad63f89d95258`)

A repository-wide search for `secp521r1_schnorrsig_sign` and `secp521r1_adaptor_presign` finds 12 occurrences in total (2 header declarations at `p521/include/secp521r1_schnorrsig.h:18,37`, 2 definitions at `p521/src/modules/schnorrsig/main_impl.h:29,127`, 1 benchmark call at `p521/perf/verify_bench_p521.c:43`, and 7 test calls):

| File | Line | API | Inputs | Checks failure / zeroing? |
|---|---:|---|---|---|
| `p521/src/test_verify.c` | 239 | `secp521r1_schnorrsig_sign` | Valid `ctx`, `kp3`, `"libp521"` (7 B), non-NULL `aux32` | No (`CHECK(... == 1)`) |
| `p521/src/test_verify.c` | 251 | `secp521r1_adaptor_presign` | Valid `ctx`, `kp3`, `tp_even`, `"libp521"` (7 B), non-NULL `aux32` | No (`CHECK(... == 1)`) |
| `p521/src/test_verify.c` | 266 | `secp521r1_adaptor_presign` | Valid `ctx`, `kp3`, `tp_odd`, `"libp521"` (7 B), non-NULL `aux32` | No (`CHECK(... == 1)`) |
| `p521/src/ctime_tests.c` | 229 | `secp521r1_schnorrsig_sign` | Valid `ctx`, `kp`, `msg32` (32 B), non-NULL `aux32` | No (`CHECK(ret == 1)`) |
| `p521/src/ctime_tests.c` | 239 | `secp521r1_adaptor_presign` | Valid `ctx`, `kp`, `pk2`, `msg32` (32 B), non-NULL `aux32` | No (`CHECK(ret == 1)`) |
| `p521/src/tests_exhaustive_order_impl.h` | 206 | `secp521r1_schnorrsig_sign` | Valid `ctx`, valid `kp`, `msg64` (32 B), non-NULL `aux32` | No (`if (...)` skips 0; `sig132` uninitialized and unchecked) |
| `p521/src/tests_exhaustive_order_impl.h` | 355 | `secp521r1_adaptor_presign` | Valid `ctx`, valid `kpa`, valid `pkt`, `msg` (32 B), non-NULL `aux32` | No (`if (!...) continue;` skips 0; `presig` uninitialized and unchecked) |
| `p521/src/tests.c` | — | Neither called | — | — |
| `p521/src/tests_exhaustive.c` | — | Neither called (`#else` branch) | — | — |
| `p521/fuzz/fuzz_p521.c` | — | Neither called | — | — |

By contrast, `p521/src/test_verify.c` `test_negative_and_boundary_apis` (`L783-1077`) explicitly exercises negative paths and sentinel-filled failure zeroing for `secp521r1_adaptor_adapt` (`L1051-1073`) and `counting_illegal_cb` + empty-message `(NULL, 0)` / `(NULL, 1)` handling for MuSig2 (`L966-1049`), and `p521/src/ctime_tests.c` section 10 (`L440-534`, loop `L453-533`) checks invalid-secret rejection across 11 other APIs (`ec_seckey_verify`, `ec_pubkey_create`, `ecdsa_sign`, `ecdsa_sign_recoverable`, `ecdh`, `keypair_create`, `ellsq_create`, `ellsq_xdh`, and three Silent Payments APIs) while omitting `secp521r1_schnorrsig_sign` and `secp521r1_adaptor_presign`.

### 2. Concrete untested branches and mutation blindness in `p521/src/modules/schnorrsig/main_impl.h`

1. **Invalid/zeroed `keypair` and `adaptor_point` rejection (`L43-46`, `L142-147`):** The failure bodies (`L44-46` and `L144-147`) are never executed by any test. Deleting `memset(sig132, 0, 132)` (`L44`), `memset(presig132, 0, 132)` (`L144`), or `p521_scalar_clear(&sk)` (`L145`, needed when `secp521r1_keypair_load` succeeds and `secp521r1_pubkey_load` fails), or returning `1` instead of `0` inside those failure bodies, passes every shipped test.
2. **Failure-path output zeroing (`L80-82`, `L191-193`):** Even when small-order exhaustive runs (`tests_exhaustive_order_impl.h:206,355`) encounter `k == 0` or `Rj == O`, the caller leaves `sig132`/`presig` uninitialized and skips without checking that all 132 bytes were zeroed. Deleting `L80-82` and `L191-193` passes every shipped test.
3. **Empty-message and `ARG_CHECK` boundary guards (`L38-41`, `L136-140`):** Narrowing `ARG_CHECK(msg != NULL || msglen == 0)` (`L40`, `L138`) to `ARG_CHECK(msg != NULL)` (breaking legal empty-message signing with `msg == NULL, msglen == 0`), or removing `ARG_CHECK(p521_ecmult_gen_context_is_built(&ctx->ecmult_gen_ctx))` (`L38`, `L136`) and the NULL-pointer `ARG_CHECK`s (`L39,L41,L137,L139,L140`), passes every shipped test.

### 3. Direct check of the `TASK-958732` (`LEAD-auto-GRV-092225-1`) `p521_ge R` declassify-padding question

While auditing `secp521r1_schnorrsig_sign` for `TASK-958732`, we also verified the specific question regarding `secp521r1_declassify(ctx, &R, sizeof(R))` at `p521/src/modules/schnorrsig/main_impl.h:63` (and identically at `L171` in `secp521r1_adaptor_presign`):
- `p521_ge` (`p521/src/group.h:13-17`) has members `p521_fe x`, `p521_fe y`, `int infinity`.
- Under the 64-bit `9x58` backend (`p521/src/field_9x58.h:16-19`, `P521_FE_N = 9` at `p521/src/curves/secp521r1.h:34`), `p521_fe` is 72 bytes (non-`VERIFY`) or 80 bytes (`VERIFY`, with `int magnitude; int normalized;` at `p521/src/field.h:20-23`), 8-byte aligned with no interior padding on standard LP64/LLP64 ABIs (`sizeof(int) == 4`). Adding `int infinity` yields 148 bytes (non-`VERIFY`) or 164 bytes (`VERIFY`), rounded up to `sizeof(p521_ge) == 152` or `168` bytes — leaving **4 trailing padding bytes** (offsets `148..151` or `164..167`). Under the 32-bit `21x25` backend (`p521/src/field_21x25.h:16-19`, `P521_FE_N = 21` at `p521/src/curves/secp521r1.h:10`), `sizeof(p521_ge)` is 172 (non-`VERIFY`) or 188 (`VERIFY`) with 0 padding bytes on 32-bit-`int` ABIs.
- `p521_ge_set_gej(&R, &Rj)` (`p521/src/group_impl.h:113-129`) initializes every named member (`R.infinity`, `R.x`, `R.y`, including all `P521_FE_N` limbs via `p521_fe_mul_inner` and `magnitude`/`normalized` under `VERIFY`), but member-wise assignment leaves the 4 trailing padding bytes of the uninitialized stack struct `R` unwritten on 64-bit `9x58` ABIs.
- Thus `secp521r1_declassify(ctx, &R, sizeof(R))` (`p521/src/p521_impl.h:253-257`, forwarding to `__msan_unpoison` at `src/checkmem.h:62`, `VALGRIND_MAKE_MEM_DEFINED` at `src/checkmem.h:93`, or `SECP256K1_CHECKMEM_NOOP` at `src/checkmem.h:106`) does include those 4 unwritten trailing padding bytes in its `sizeof(R)` range. However, this causes no defect: `SECP256K1_CHECKMEM_DEFINE` modifies only shadow metadata without reading memory, `p521_eckey_pubkey_serialize_packed(&R, r_enc)` (`p521/src/eckey_impl.h:41-53`, called at `main_impl.h:64,177`) and `p521_ge_eq_var(&R, &T)` (`p521/src/group_impl.h:355-367`, called at `main_impl.h:172`) read only named fields (`infinity`, `x`, `y`), and `p521_ge_clear(&R)` (`p521/src/group_impl.h:831-833`, called at `main_impl.h:89,200`) wipes all `sizeof(R)` bytes before return.
