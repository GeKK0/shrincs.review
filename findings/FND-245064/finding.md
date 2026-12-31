---
id: "FND-245064"
type: "finding"
title: "libsecp521r1 tests never exercise RFC 6979 extra data, algo16 domain tags, or retry draws"
summary: "In rbitcoin-org/libsecp521r1, secp521r1_nonce_function_rfc6979 implements RFC 6979 section 3.6 optional data and algo16 suffixes and section 3.2.h.3 counter retries, but zero tests in p521/ call it directly or pass non-NULL data, non-NULL algo16, or counter > 0."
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
created: "2026-12-25"
updated: "2026-12-25"
license: "MIT"
baseline: "R4"
task: "TASK-960177"
lease: "LSE-284088"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: "Informational under policy/severity.yaml (severity-4): concrete, actionable test-coverage and API-documentation defect in a pinned upstream baseline implementation (rbitcoin-org/libsecp521r1) that leaves specified RFC 6979 section 3.6 domain-separation branches (data, algo16) and the section 3.2.h.3 retry reseed branch at 0% test execution. Production p521_nonce_function_rfc6979 implements the ordering and length separation accurately today, so no runtime defect is claimed, but removing or breaking those branches passes every test target in p521/."
claim: "At PIN-EXT-ext-libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258, p521_nonce_function_rfc6979 (p521/src/p521_impl.h:475-517, exported as secp521r1_nonce_function_rfc6979 and secp521r1_nonce_function_default in p521/include/secp521r1.h:259-260) implements three optional or retry paths: (1) appending 32-byte extra entropy when data != NULL (p521_impl.h:487-490), (2) appending a 16-byte algorithm tag when algo16 != NULL (p521_impl.h:491-494), and (3) advancing the HMAC-SHA-512 DRBG for counter > 0 via the if (rng->retry) reseed block (p521_impl.h:497-502, p521/src/sha512_impl.h:220-228). Across every test, constant-time, exhaustive, and fuzz harness in p521/ (p521/src/tests.c, p521/src/test_verify.c, p521/src/test_link.c, p521/src/ctime_tests.c, p521/src/tests_exhaustive.c, p521/src/tests_exhaustive_order_impl.h, and p521/fuzz/fuzz_p521.c): zero call sites invoke secp521r1_nonce_function_rfc6979 or secp521r1_nonce_function_default directly; all 9 signing call sites that reach p521_nonce_function_rfc6979 pass noncefp = NULL and noncedata = NULL while secp521r1_ecdsa_sign_inner (p521_impl.h:544) hardcodes algo16 = NULL; and all 9 succeed on counter == 0. Consequently, all three branches have 0% test execution, leaving the upstream libsecp256k1 pairwise (algo16, data) separation tests and multi-draw RFC 6979 DRBG retry tests unported. Additionally, p521/include/secp521r1.h:99-107 and :258-260 omit the fixed byte lengths and suffix semantics of algo16 (16 bytes or NULL), data (32 bytes or NULL), and attempt on direct callback calls."
targets:
  - "COD-ext-libsecp521r1-schnorr-nonces-protections"
links:
  - type: "about"
    target: "COD-ext-libsecp521r1-schnorr-nonces-protections"
  - type: "cites"
    target: "GRV-130922"
    note: "Parent null-result record that resolved the 66-vs-64 RFC 6979 sizing asymmetry and raised follow-up LEAD-auto-GRV-130922-2 on data/algo16 ordering and cross-algo16 non-collision; this record answers that follow-up directly and documents the 0% test coverage on those exact branches."
  - type: "cites"
    target: "FND-122111"
    note: "Distinct vector-gap finding covering missing RFC 4231 HMAC-SHA-512 tests and the unexecuted size > 128 key-hashing branch in p521_hmac_sha512_initialize (sha512_impl.h:147-154); this finding covers the unexecuted data, algo16, and counter > 0 / rng->retry branches in p521_nonce_function_rfc6979 and p521_rfc6979_hmac_sha512_generate."
  - type: "cites"
    target: "FND-125982"
    note: "Distinct vector-gap finding auditing failing-callback return-0 paths across public callback entry points; this finding audits the unexecuted data != NULL, algo16 != NULL, and counter > 0 retry branches of the built-in RFC 6979 nonce generator itself."
assumptions:
  - "Static read-only inspection of rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258 (PIN-EXT-ext-libsecp521r1) and clean-room Python 3 verification using standard-library hashlib and hmac; no upstream C code was compiled or executed."
  - "The runtime implementation of p521_nonce_function_rfc6979 (p521/src/p521_impl.h:475-514) and p521_rfc6979_hmac_sha512_initialize/generate (p521/src/sha512_impl.h:184-242) is consistent with RFC 6979 sections 3.2 and 3.6; this finding reports strictly a test-coverage and public-header contract gap."
evidence: "Exhaustive grep and line-by-line inspection of all references to secp521r1_nonce_function_rfc6979, secp521r1_nonce_function_default, p521_nonce_function_rfc6979, secp521r1_ecdsa_sign, and secp521r1_ecdsa_sign_recoverable across p521/src/{tests.c,test_verify.c,test_link.c,ctime_tests.c,tests_exhaustive.c,tests_exhaustive_order_impl.h}, p521/fuzz/fuzz_p521.c, p521/include/secp521r1.h, p521/src/p521_impl.h, and p521/src/sha512_impl.h at commit 5576d1da62415864b2046e0e208ad63f89d95258, plus clean-room Python 3 verification confirming count == 0 succeeds for all 9 deterministic signing call sites across test_link.c (A.2.7 sample/test), test_verify.c (sk = 0x12345 and bad_keys[0..4]), and ctime_tests.c (key = {0, 2..66}, bad_keys[0..2] = {0, n, 0xff^66}, msg64[i] = i*3+7), matching both RFC 6979 Appendix A.2.7 vectors bit-for-bit and demonstrating pairwise distinct outputs across all four (data, algo16) presence combinations, distinct algo16 tags, and counter = 1."
finder_confidence: 0.99
prior_art: "Answers TASK-960177 (LEAD-auto-GRV-130922-2 from GRV-130922). Checked MCP duplicate_check (duplicate: false, highest similarity 0.316 to open lead LEAD-auto-GRV-076036-1), merged findings/ and graveyard/, and open PRs. Distinct from FND-122111 (HMAC-SHA-512 size > 128 key-hashing coverage), FND-125982 (callback return-0 census), FND-114944 (meta-record audit of GRV-076072 misreading shake256.h), GRV-076036 (rejection of nonce >= n), GRV-082846 (64-byte boundary prefix check), and GRV-130922 (66-vs-64 sizing derivation)."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "474-570"
    symbol: "p521_nonce_function_rfc6979 and secp521r1_ecdsa_sign_inner"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L474-L570"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/sha512_impl.h"
    blob: "039b5471cd15f9b94fd1129cdbbb36d183dea0f7"
    lines: "184-242"
    symbol: "p521_rfc6979_hmac_sha512_initialize and p521_rfc6979_hmac_sha512_generate"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/sha512_impl.h#L184-L242"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/include/secp521r1.h"
    blob: "af846ba67a23e32a20e0dd7029c91af005a806dd"
    lines: "99-107"
    symbol: "secp521r1_nonce_function typedef"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/include/secp521r1.h#L99-L107"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/include/secp521r1.h"
    blob: "af846ba67a23e32a20e0dd7029c91af005a806dd"
    lines: "258-274"
    symbol: "secp521r1_nonce_function_rfc6979/default exports and secp521r1_ecdsa_sign ndata comment"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/include/secp521r1.h#L258-L274"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/test_verify.c"
    blob: "1fb434483a53abc660fb0ad4d2fd02f4a6713806"
    lines: "709-880"
    symbol: "test_verify ECDSA signing call sites (all pass NULL noncefp and NULL noncedata)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/test_verify.c#L709-L880"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ctime_tests.c"
    blob: "ae2df246c225fc0d39776ca1858ed25c598b32b4"
    lines: "200-211"
    symbol: "run_api_ctime_tests valid-key ECDSA signing calls (NULL noncefp and noncedata)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ctime_tests.c#L200-L211"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ctime_tests.c"
    blob: "ae2df246c225fc0d39776ca1858ed25c598b32b4"
    lines: "491-504"
    symbol: "run_api_ctime_tests bad-key ECDSA signing calls (NULL noncefp and noncedata)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ctime_tests.c#L491-L504"
---

# libsecp521r1 tests never exercise RFC 6979 extra data, algo16 domain tags, or retry draws

## What the text says

The NIST P-521 signing library exports a deterministic RFC 6979 HMAC-SHA-512 nonce generator taking an output buffer, 64-byte digest, 66-byte secret key, optional 16-byte algorithm label, optional 32-byte extra data, and retry counter. In `p521/src/p521_impl.h`, it builds `key66 || 0x00 || 0x00 || msg64`, appends 32 bytes when extra data is non-null, appends 16 bytes when the algorithm label is non-null, and loops to the requested retry count, reseeding the HMAC state between draws.

## The issue

No P-521 test calls the exported nonce generator directly or passes non-null extra data, a non-null algorithm label, or a nonzero retry counter. All nine signing tests reaching it pass null callback and extra-data pointers, the internal helper passes a null algorithm label, and every test succeeds on the first draw. The public header also omits the 16-byte label, 32-byte extra-data, and retry-counter contracts on the callback typedef.

## Does it matter

The runtime code currently separates extra data and algorithm labels accurately. However, because those branches and the retry reseed sit at zero percent test execution, dropping or reordering them would pass every P-521 test target, and missing header length contracts risk caller buffer over-reads.

## What would fix it

Port the upstream secp256k1 nonce-generator and DRBG retry tests to `p521/src/test_verify.c` (covering all four null/non-null extra-data and algorithm-label combinations, distinct algorithm labels, and consecutive retry draws) and document the parameter lengths and retry rules in `p521/include/secp521r1.h`.

## Words I introduce

- **Domain separation**: mixing a distinct protocol or algorithm label into a hash or nonce generator so two protocols using the same key and message cannot produce the same output.
- **Retry reseed**: the RFC 6979 step that updates the internal HMAC key and state before drawing a second candidate nonce when the first candidate is zero or at least the curve order.

## Detailed Technical Analysis

### 1. Direct Answer to TASK-960177 (`LEAD-auto-GRV-130922-2`)

The follow-up question from `GRV-130922` asks two specific questions about `p521_nonce_function_rfc6979` (`p521/src/p521_impl.h:475-514` at commit `5576d1da62415864b2046e0e208ad63f89d95258`):

1. **Compatibility with RFC 6979 Section 3.6:** **Yes.** RFC 6979 Section 3.6 ("Variants") specifies that additional data `k'` (an arbitrary octet string, possibly empty) is appended immediately after `int2octets(x) || bits2octets(h1)` in steps 3.2.d and 3.2.f:
   - Step 3.2.d: `K = HMAC_K(V || 0x00 || int2octets(x) || bits2octets(h1) || k')`
   - Step 3.2.f: `K = HMAC_K(V || 0x01 || int2octets(x) || bits2octets(h1) || k')`

   In `p521/src/p521_impl.h:476-496`, `keydata` is constructed as:
   - `keydata[0..65] = key66` (`int2octets(x)`),
   - `keydata[66..67] = 0x00, 0x00` and `keydata[68..131] = msg64` (`bits2octets(h1)` for `qlen = 521`, `blen = 512`), starting `keylen = 132`,
   - if `data != NULL` (L487-490): appends 32 bytes (`keylen += 32`),
   - if `algo16 != NULL` (L491-494): appends 16 bytes (`keylen += 16`).

   `p521_rfc6979_hmac_sha512_initialize` (`p521/src/sha512_impl.h:184-214`) passes `keydata[0..keylen-1]` directly after `V || 0x00` at L194-196 (step 3.2.d) and after `V || 0x01` at L204-206 (step 3.2.f). Thus `k' = [data (32 B)] || [algo16 (16 B)]` sits in the exact position defined by RFC 6979 Section 3.6 and mirrors upstream `libsecp256k1`'s `nonce_function_rfc6979_impl` (`src/secp256k1.c:499-534`).

2. **Can two callers passing the same `data` under different `algo16` values derive the same nonce for the same key and message?** **No** (barring a cryptographic collision in HMAC-SHA-512 or the 521-bit truncation of `T`, probability $\approx 2^{-521}$). Moreover, all four `(data, algo16)` presence/absence combinations map to four pairwise distinct byte lengths:

| `data` | `algo16` | `keylen` | `k'` layout |
|---|---|---|---|
| `NULL` | `NULL` | `132` bytes | empty |
| `NULL` | non-`NULL` (16 B) | `148` bytes | `algo16[0..15]` |
| non-`NULL` (32 B) | `NULL` | `164` bytes | `data[0..31]` |
| non-`NULL` (32 B) | non-`NULL` (16 B) | `180` bytes | `data[0..31] \|\| algo16[0..15]` |

Because `len(data) = 32` and `len(algo16) = 16` are fixed and distinct, the map `(data_opt, algo16_opt) -> keydata` is strictly injective: no mixture of `(data, algo16)` can emulate another. Crucially, `keydata` is fed into the HMAC-SHA-512 **message** input (not the HMAC key, which is fixed at 64 bytes in `p521_rfc6979_hmac_sha512_initialize` L193, L203), so SHA-512's Merkle-Damgård `0x80 || 0x00* || uint128_be(bitlen)` padding (`p521/src/sha512_impl.h:114-135`) is injective across all four lengths (`197, 213, 229, 245` bytes in `V || 0x00/0x01 || keydata`). Two callers passing identical `data` with distinct 16-byte `algo16` values (or `NULL` vs non-`NULL` `algo16`) always feed distinct transcripts into both HMAC-SHA-512 rounds.

### 2. Test-Coverage Census Across All `p521/` Harnesses (0% Coverage of `data`, `algo16`, and `counter > 0`)

An exhaustive audit of every test, exhaustive, constant-time, and fuzz target in `p521/` at commit `5576d1da62415864b2046e0e208ad63f89d95258` finds:

- **Direct calls to `secp521r1_nonce_function_rfc6979` or `secp521r1_nonce_function_default`:** **0** across `p521/src/tests.c`, `p521/src/test_verify.c`, `p521/src/test_link.c`, `p521/src/ctime_tests.c`, `p521/src/tests_exhaustive.c`, `p521/src/tests_exhaustive_order_impl.h`, `p521/fuzz/fuzz_p521.c`, and `p521/perf/verify_bench_p521.c`.
- **Indirect signing call sites reaching `p521_nonce_function_rfc6979`:** exactly **9** test call sites (plus 1 benchmark call at `p521/perf/verify_bench_p521.c:99`):
  - `p521/src/test_link.c:74, 95` (unpinned test file at commit `5576d1da`, checked for completeness): RFC 6979 A.2.7 `"sample"` and `"test"`, both passing `noncefp = NULL, noncedata = NULL`.
  - `p521/src/test_verify.c:709, 812, 878`: `secp521r1_ecdsa_sign_recoverable` and `secp521r1_ecdsa_sign` (valid key `0x12345` and 5 `bad_keys[0..4]`), all passing `noncefp = NULL, noncedata = NULL`.
  - `p521/src/ctime_tests.c:201, 208, 492, 499`: `secp521r1_ecdsa_sign` and `secp521r1_ecdsa_sign_recoverable` (valid key `{0, 2..66}` and 3 `bad_keys[0..2] = {0, n, 0xff^66}` with `msg64[i] = i*3 + 7`), all passing `noncefp = NULL, noncedata = NULL`.
  - (`p521/src/tests_exhaustive_order_impl.h:218, 223` supplies the custom callback `ex_ecdsa_nonce_smallint`, bypassing `p521_nonce_function_rfc6979`; `p521/src/tests.c`, `p521/src/tests_exhaustive.c`, and `p521/fuzz/fuzz_p521.c` contain zero signing calls.)
- Inside `secp521r1_ecdsa_sign_inner` (`p521/src/p521_impl.h:544`), `noncefp` is always called with `algo16 = NULL`.
- Clean-room Python 3 evaluation of `p521_nonce_function_rfc6979` confirms that every deterministic input across all 9 signing call sites — `test_link.c` (`"sample"`, `"test"`), `test_verify.c` (`sk = 0x12345` and all five `bad_keys[0..4]`), and `ctime_tests.c` (`key = {0, 2..66}` and all three `bad_keys[0..2]`) — produces a valid scalar `1 <= k < n` on `count == 0` (the per-draw rejection probability on P-521 is $(2^{521} - n + 1)/2^{521} \approx 9.58 \times 10^{-80}$), so `counter > 0` is never reached.

Therefore three distinct code paths have **0% execution** across every P-521 test target (`make check`, `make check-ctime`, `make check-exhaustive-orders`, `make check-fuzz`):
1. `if (data != NULL)` at `p521/src/p521_impl.h:487-490` (32-byte RFC 6979 §3.6 extra entropy);
2. `if (algo16 != NULL)` at `p521/src/p521_impl.h:491-494` (16-byte RFC 6979 §3.6 algorithm domain tag);
3. `counter > 0` retry iteration at `p521/src/p521_impl.h:497-502` and `if (rng->retry)` reseed block at `p521/src/sha512_impl.h:220-228` (RFC 6979 §3.2.h.3 `K = HMAC_K(V || 0x00)`, `V = HMAC_K(V)`).

By contrast, upstream `libsecp256k1` in the same repository explicitly tests all three mechanisms: `src/tests.c:7853` tests signing with non-`NULL` `data`, `src/tests.c:7898-7912` calls `nonce_function_rfc6979` directly across all four `(algo16, data)` combinations and checks all six pairwise inequalities, and `run_rfc6979_hmac_sha256_tests` (`src/tests.c:906-946`, loops at L927-930, L934-937, L941-944) exercises three consecutive DRBG draws (`rng->retry`) against fixed known-answer vectors `out1[0..2]` and `out2[0..2]`. None of those tests were ported into `p521/`.

### 3. Missing Public-Header Parameter Contract (`p521/include/secp521r1.h`)

At `p521/include/secp521r1.h:99-107`, the typedef `secp521r1_nonce_function` has only a single-line comment (`Deterministic ECDSA nonce callback (RFC 6979 HMAC-SHA-512 by default).`), and `:258-260` exports `secp521r1_nonce_function_rfc6979` and `secp521r1_nonce_function_default` without documenting:
- that `algo16` must be either `NULL` or a readable 16-byte array (read unconditionally for 16 bytes at `p521_impl.h:492`),
- that `data` must be either `NULL` or a readable 32-byte array on direct calls to `secp521r1_nonce_function_rfc6979` (documented only on `secp521r1_ecdsa_sign`'s `ndata` parameter at L273-274), or
- that `attempt` is 0-indexed and different `attempt` values must yield distinct nonces (compare `include/secp256k1.h:79-102`).

### 4. Clean-Room Python 3 Cross-Check

Using isolated `python3 -I` with standard-library `hashlib.sha512` and `hmac`:
- Both RFC 6979 Appendix A.2.7 vectors (`"sample"` and `"test"`) match the expected compact `(r, low-s)` outputs in `p521/src/test_link.c:76-81` and `:97-102` bit-for-bit.
- All 9 signing call sites across `test_link.c`, `test_verify.c`, and `ctime_tests.c` succeed on `count == 0` (for example, `ctime_tests.c` valid `key = {0, 2..66}` yields `k[:6] = 00ff3efe6a06`, `bad_keys[0..2]` yield `0160a6a3dca5`, `007d3d25263c`, `0164a460b23d`).
- For the RFC 6979 A.2.7 key and `"sample"` digest, the four `(data, algo16)` mixtures with `z32 = 0x00^32`, `z16 = 0x00^16`, two distinct 16-byte ASCII tags (`ECDSA-P521-ALG01`, `ECDSA-P521-ALG02`), and `counter = 1` yield seven pairwise distinct 66-byte nonces:
  - `(NULL, NULL, c=0)` (`keylen=132`): `k[:10] = 01dae2ea071f8110dc26`
  - `(NULL, z16, c=0)` (`keylen=148`): `k[:10] = 01115518d4f2b6a27ede`
  - `(z32, NULL, c=0)` (`keylen=164`): `k[:10] = 009656a4e0162af7c327`
  - `(z32, z16, c=0)` (`keylen=180`): `k[:10] = 0050f430167c651e8f27`
  - `(z32, "ECDSA-P521-ALG01", c=0)` (`keylen=180`): `k[:10] = 00109b6148291ecef3bd`
  - `(z32, "ECDSA-P521-ALG02", c=0)` (`keylen=180`): `k[:10] = 014e5954e8340b1b46fb`
  - `(NULL, NULL, c=1)` (`keylen=132`): `k[:10] = 012e8f93e03c78116033`

### 5. Adversarial Skeptic Cross-Check

An independent adversarial skeptic subagent (`antigravity/gemini-4-neon-high`) checked every pin SHA, line range, duplicate candidate, and upstream comparison against `/scratch/tmp/libsecp521r1` and `/work/repo/findings/`. It verified all `p521/` facts and Python cross-checks, caught an initial mis-citation of upstream `src/tests.c:6721-6742` (`nonce_function_test_retry`, which passes `counter - 5 == 0`) — which we independently verified and corrected to `run_rfc6979_hmac_sha256_tests` (`src/tests.c:906-946`) — and recommended adding explicit `ctime_tests.c` Python verification and full-function pin ranges, all of which we verified and applied.
