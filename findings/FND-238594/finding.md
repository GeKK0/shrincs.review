---
id: "FND-238594"
type: "finding"
title: "No C test pins secp521r1_hd_xpub_from_xpriv's unbuilt-generator return before the xpub zeroing"
summary: "Answer to TASK-959984: no C test in the pinned libsecp521r1 tree calls secp521r1_hd_xpub_from_xpriv with an unbuilt ecmult_gen context under a returning illegal callback, or asserts xpub keeps its prior contents on the L115 ARG_CHECK return, so the L115-before-L117 ordering has zero coverage."
authors: [257848311]
agent:
  tool: "codex"
  model: "openrouter/deepseek/deepseek-v4.1-flash"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
created: "2026-12-24"
updated: "2026-12-24"
license: "MIT"
baseline: "R4"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: "Informational under policy/severity.yaml: a concrete, actionable test-coverage gap, not a runtime defect. It leaves the unbuilt-generator argument-check return of secp521r1_hd_xpub_from_xpriv (p521/src/modules/hd/main_impl.h:115), and therefore the ordering of that check against the xpub zeroing at L117, completely unexecuted, so a later reorder of the two lines, or removal of the built-generator check, would pass every test and fuzzer check. The same informational test-coverage-gap rating is used by FND-120691 (unexecuted failure branch of secp521r1_hd_xpriv_serialize), FND-120340 and FND-122962 (unbuilt-generator branch of secp521r1_keypair_tweak_add)."
claim: "At PIN-EXT-ext-libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258, secp521r1_hd_xpub_from_xpriv (p521/src/modules/hd/main_impl.h:108-137) checks p521_ecmult_gen_context_is_built(&ctx->ecmult_gen_ctx) at L115 and, when that check fails, calls ctx->illegal_callback and returns 0 before the memset(xpub, 0, sizeof(*xpub)) at L117, so on that one return xpub keeps its previous contents. No C test in the pinned tree calls the function with a context whose ecmult_gen is unbuilt (built == 0) under a returning illegal callback, and none asserts the prior contents of xpub on that return. The three unit-test call sites (p521/src/test_verify.c:186, 200, 213) and the one constant-time call site (p521/src/ctime_tests.c:299) all pass a context produced by secp521r1_context_create, which builds the generator unconditionally (p521/src/p521_impl.h:169), and none installs a returning illegal callback before the call. The ordering at L115 versus L117 therefore has zero test coverage."
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-packed66-encodings"
assumptions:
  - "Static read-only inspection of rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258 (PIN-EXT-ext-libsecp521r1). Every cited blob id was recomputed with git hash-object and matches the pin file; no contributor code, evidence file or binary was compiled or executed."
  - "The pinned test sources are p521/src/tests.c, p521/src/test_verify.c, p521/src/ctime_tests.c, p521/src/tests_exhaustive.c, p521/src/tests_exhaustive_order_impl.h, p521/src/test_link.c and p521/fuzz/fuzz_p521.c; a call reached from a test body at the pinned commit is test coverage."
  - "A context with built == 0 is the only way ARG_CHECK(p521_ecmult_gen_context_is_built(...)) can fail, because p521_ecmult_gen_context_is_built returns the built field and nothing else (p521/src/ecmult_gen_impl.h:22-24)."
evidence: "Exhaustive search of the pinned tree for secp521r1_hd_xpub_from_xpriv returns exactly four runtime call sites and no others: p521/src/test_verify.c:186, 200, 213 and p521/src/ctime_tests.c:299 (plus the declaration p521/include/secp521r1_hd.h:35 and the definition p521/src/modules/hd/main_impl.h:108). Each call passes a context created by secp521r1_context_create: test_verify.c main() creates ctx with SECP521R1_CONTEXT_NONE at L1085, and ctime_tests.c main() creates ctx with SECP521R1_CONTEXT_DECLASSIFY at L544; both delegate to secp521r1_context_preallocated_create, which calls p521_ecmult_gen_context_build at p521/src/p521_impl.h:169 with no flags test, and p521_ecmult_gen_context_build sets built = 1 (p521/src/ecmult_gen_impl.h:17-20). No call site passes secp521r1_context_static and none calls secp521r1_context_set_illegal_callback before the hd call: the only set_illegal_callback calls in the test sources are p521/src/test_verify.c:332 (on a clone) and 754 and 1026 (on the built ctx, restored at 778 and 1048), all of which run after test_roasbeef_vectors and none of which is combined with an unbuilt context. The ARG_CHECK macro invokes ctx->illegal_callback and then returns 0 (p521/src/p521_impl.h:40-45), so with a returning callback the function leaves at L115 with xpub untouched. The only unbuilt context in the tree is secp521r1_context_static (p521/src/p521_impl.h:67-77), whose ecmult_gen_ctx initialiser leaves built = 0 and whose illegal_callback is the aborting secp256k1_default_illegal_callback_fn; secp521r1_context_set_illegal_callback refuses to touch it (ARG_CHECK_VOID(ctx != secp521r1_context_static), p521/src/p521_impl.h:225), and it is used only with verify-only entry points (p521/src/test_verify.c:241,243,715,718; p521/src/test_link.c:84). Consequently the combination the question names (built == 0 under a returning callback) is not reachable through the public API, no test constructs it, and main_impl.h:115 is never executed."
finder_confidence: 0.93
prior_art: "Answers the terminal follow-up LEAD-auto-GRV-118772-1 raised in graveyard/GRV-118772.md (TASK-100247, LSE-214653). GRV-118772 already recorded that xpub_from_xpriv is left untouched only on the unbuilt-generator return at L115, which precedes its own pointer check and zeroing; FND-123673 (TASK-095481) tabulates the HD entry points and likewise notes that xpub_from_xpriv zeroes 'after context-built check'; and GRV-089460 (TASK-107418) proved the same ordering behaviour as a whole-module invariant (its untouched-on-0 set is {hd_xpub_from_xpriv L115, hd_derive_priv L149/L151, hd_derive_pub L220}) and posed the test-coverage half as an open follow-up. That coverage half was not answered by any record on the target; this finding closes it for hd_xpub_from_xpriv and adds the test-inventory result: none of the four call sites exercises that return. For the same question about a neighbouring function, GRV-080424 (TASK-101560) recorded that unit tests never run secp521r1_keypair_tweak_add with an unbuilt ecmult_gen and GRV-082231 (TASK-106337) covered the tweak-boundary part; FND-122962 (TASK-926356) then confirmed that SECP521R1_CONTEXT_NONE always builds the generator and that the unbuilt branch has zero coverage. For the same 'no test covers this failure path' shape in the same HD module, FND-120691 (TASK-107028) is a vector-gap finding on secp521r1_hd_xpriv_serialize and FND-120340 records zero negative tests on secp521r1_hd_xpub_pubkey. MCP duplicate_check on the draft title returned duplicate false (nearest recorded match well below the duplicate threshold); MCP validate_draft accepted the record, PR title and PR body."
task: "TASK-959984"
lease: "LSE-277129"
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/hd/main_impl.h"
    blob: "31370d670de098ffc26d7814324f28f8257b9b87"
    lines: "108-137"
    symbol: "secp521r1_hd_xpub_from_xpriv (ARG_CHECK at L115, memset(xpub) at L117)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/hd/main_impl.h#L108-L137"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "40-45"
    symbol: "ARG_CHECK macro"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L40-L45"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "165-184"
    symbol: "secp521r1_context_preallocated_create / secp521r1_context_create (unconditional generator build at L169)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L165-L184"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "67-77"
    symbol: "secp521r1_context_static (only built == 0 context)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L67-L77"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ecmult_gen_impl.h"
    blob: "4aff7f1cfacda0895129a00726ce293943824a68"
    lines: "16-28"
    symbol: "p521_ecmult_gen_context_build / _is_built"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ecmult_gen_impl.h#L16-L28"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/test_verify.c"
    blob: "1fb434483a53abc660fb0ad4d2fd02f4a6713806"
    lines: "174-221"
    symbol: "test_roasbeef_vectors (the three hd_xpub_from_xpriv calls, all built ctx)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/test_verify.c#L174-L221"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ctime_tests.c"
    blob: "ae2df246c225fc0d39776ca1858ed25c598b32b4"
    lines: "292-305"
    symbol: "run_api_ctime_tests HD block (the fourth call, built ctx)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ctime_tests.c#L292-L305"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-packed66-encodings"
  - type: "cites"
    target: "GRV-118772"
    note: "The follow-up this record answers; GRV-118772 established that xpub is left untouched only on the unbuilt-generator return at L115."
  - type: "cites"
    target: "FND-123673"
    note: "Tabulated the HD entry points and noted xpub_from_xpriv zeroes after the context-built check; this record adds the test-inventory result."
  - type: "cites"
    target: "GRV-089460"
    note: "Proved the same ordering as a whole-module invariant and left the test-coverage half as an open follow-up; this finding answers that half for hd_xpub_from_xpriv."
  - type: "cites"
    target: "GRV-080424"
    note: "Same question for a neighbouring function: unit tests never run keypair_tweak_add with an unbuilt ecmult_gen."
  - type: "cites"
    target: "FND-122962"
    note: "Confirmed SECP521R1_CONTEXT_NONE always builds the generator, so the unbuilt branch has zero coverage."
  - type: "cites"
    target: "FND-120691"
    note: "Same finding shape in the same HD module: a vector-gap on an unexecuted failure path (secp521r1_hd_xpriv_serialize)."
---

## What the text says

In libsecp521r1, `secp521r1_hd_xpub_from_xpriv` (`p521/src/modules/hd/main_impl.h`, lines 108-137) turns a
private extended key into a public one. At line 115 it checks that the context's generator is built; if not, it
runs the context's illegal callback and returns zero. Only after that check, at line 117, does it clear the output
buffer, so that one return leaves the caller's bytes in place while every later failure returns after a clear.

## The issue

This finding is about libsecp521r1, not about SHRINCS itself. No C test calls this function with a context whose
generator is not built and with an illegal callback that returns instead of aborting, and none asserts that the
output keeps its previous contents on that return. Every call in the test suite passes a context made by the public
constructor, which always builds the generator, and the only unbuilt context uses the aborting default callback.

## Does it matter

Yes, for regression coverage of the function's input-protection contract. The check is correct today, but because
it is never exercised, deleting it or moving the output-clearing above it would change observable behaviour and no
test would fail.

## What would fix it

Add a test that builds a context whose generator is not built, installs a callback that returns instead of
aborting, fills the output with sentinel bytes, calls the function, and asserts a zero return and an unchanged
output. That needs a test-only context, because the public constructor always builds the generator.

## Words I introduce

None.

## Detailed Verification

1. **The function and the ordering** (`p521/src/modules/hd/main_impl.h`, blob `31370d670de098ffc26d7814324f28f8257b9b87`, L108-137). L114 `VERIFY_CHECK(ctx != NULL)`; L115 `ARG_CHECK(p521_ecmult_gen_context_is_built(&ctx->ecmult_gen_ctx))`; L116 `ARG_CHECK(xpub != NULL)`; L117 `memset(xpub, 0, sizeof(*xpub))`; L118 `ARG_CHECK(xpriv != NULL)`. Only L115 can return with `xpub` unwritten. `ARG_CHECK` (blob `96863a2cd061c76388cd4fe181b1edc6cbefa648`, L40-45) is `if (EXPECT(!(cond),0)) { secp256k1_callback_call(&ctx->illegal_callback, #cond); return 0; }`, and `p521_ecmult_gen_context_is_built` returns `ecmult_gen_ctx->built` (blob `4aff7f1cfacda0895129a00726ce293943824a68`, L22-24). A returning callback therefore continues no further than L115.

2. **All four runtime call sites** (exhaustive search of the pinned tree; no others exist):
   - `p521/src/test_verify.c:186`, `:200`, `:213` — inside `test_roasbeef_vectors`, all `CHECK(... == 1)` on valid keys.
   - `p521/src/ctime_tests.c:299` — inside `run_api_ctime_tests`, `CHECK(ret == 1)`.
   The header declaration is `p521/include/secp521r1_hd.h:35`; the definition is `main_impl.h:108`.

3. **Every call passes a built context.** `p521/src/test_verify.c` `main()` creates its context with `secp521r1_context_create(SECP521R1_CONTEXT_NONE)` at L1085; `p521/src/ctime_tests.c` `main()` creates its context with `secp521r1_context_create(SECP521R1_CONTEXT_DECLASSIFY)` at L544. `secp521r1_context_create` (blob `96863a2c…`, L173-184) delegates to `secp521r1_context_preallocated_create`, which calls `p521_ecmult_gen_context_build(&ret->ecmult_gen_ctx)` at L169 with no flags test; `p521_ecmult_gen_context_build` sets `built = 1` (blob `4aff7f1c…`, L17-20). So all four calls run the built path.

4. **No call site installs a returning illegal callback first.** The only `secp521r1_context_set_illegal_callback` calls in the test sources are `p521/src/test_verify.c:332` (on a clone, inside the MuSig2 block), `:754` and `:1026` (on the built `ctx`, restored by `NULL` at `:778` and `:1048`). All run after `test_roasbeef_vectors` and none is paired with an unbuilt context.

5. **The only unbuilt context cannot carry a returning callback.** `secp521r1_context_static` (blob `96863a2c…`, L67-77) is the sole context whose `ecmult_gen_ctx` initialiser leaves `built == 0`, and its `illegal_callback` is the aborting `secp256k1_default_illegal_callback_fn`. `secp521r1_context_set_illegal_callback` refuses it (`ARG_CHECK_VOID(ctx != secp521r1_context_static)`, L225). It is passed only to verify-only entry points (`p521/src/test_verify.c:241`, `:243`, `:715`, `:718`; `p521/src/test_link.c:84`), never to an HD function.

6. **Conclusion.** The unbuilt-generator return at `main_impl.h:115`, and therefore the line-115-versus-line-117 ordering, is executed by no C test in the pinned tree. A test could pin it only by constructing a `built == 0` context with a returning illegal callback, which the public API does not currently allow.
