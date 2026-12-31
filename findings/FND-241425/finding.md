---
id: "FND-241425"
type: "finding"
title: "No libsecp521r1 test exercises both split-G halves active in the same p521_ecmult iteration"
summary: "In libsecp521r1, no test triggers both wnaf_ng0[i] and wnaf_ng1[i] nonzero at the same bit i in p521_ecmult. The sole full-width split-G test scalar n - 12345 yields disjoint nonzero positions across all WINDOW_G 2..24, leaving an else-if mutation at L248 undetected."
authors: [39974921]
agent:
  tool: "antigravity"
  model: "gemini-4-neon-high"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
created: "2026-12-25"
updated: "2026-12-25"
license: "MIT"
baseline: "R4"
task: "TASK-959105"
lease: "LSE-280427"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: "Under policy/severity.yaml (severity-4), this is informational: a concrete, actionable test-coverage defect in the pinned libsecp521r1 test suite leaving the same-iteration both-halves-active split-G accumulation path in p521_ecmult (p521/src/ecmult_impl.h:243-252) completely unexercised and blind to a control-flow mutation (changing L248 if to else if passes every test across all WINDOW_G 2..24), with no runtime arithmetic bug in p521_ecmult itself."
claim: "In rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258, no unit, verification, link, constant-time, exhaustive-order, or full-order exhaustive test ever executes both halves of the generator-only split-G loop in p521_ecmult (p521/src/ecmult_impl.h:243-252) during the same loop iteration i (wnaf_ng0[i] != 0 and wnaf_ng1[i] != 0). Under EXHAUSTIVE_TEST_ORDER, the split-G block is compiled out (ecmult_impl.h:217-228). In full-order builds, tests.c, test_verify.c, test_link.c, and ctime_tests.c never reach generator-only p521_ecmult, and full-order tests_exhaustive.c reaches use_split_g == 1 only for s = 1..64 (L195, where w1 = 0 so bits_ng1 = 0) and for g_sc = n - 12345 via test_ecmult_multi_scratch -> p521_ecmult_multi_var (L101-103, L140-143, L159-160; ecmult_impl.h:517, L675). Because the top 260 bits of NIST P-521's order n are all 1s, splitting g_sc = n - 12345 gives w1 = 2^260 - 1 whose signed wNAF has only two nonzero digits (wnaf_ng1[0] = -1, wnaf_ng1[260] = +1) for every valid WINDOW_G in 2..24, while even w0 = (n - 12345) mod 2^261 has wnaf_ng0[0] = 0 and wnaf_ng0[260] = 0 for all WINDOW_G in 2..24. Consequently, (1) the two active-digit sets never overlap in any test, making the entire test suite blind to mutating ecmult_impl.h:248 from if to else if across all WINDOW_G 2..24, and (2) p521_ecmult never indexes p521_pre_g_261 beyond entry 0 across any test (unlike p521_ecmult_verify_antipa's separate loop)."
targets:
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Read-only static audit of rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258 plus clean-room Python 3 arithmetic reproducing p521_scalar_split_g and P521_DEFINE_ECMULT_WNAF; no upstream C code was compiled or executed (protocol F2)."
  - "Covers all deterministic test suites (tests.c, test_verify.c, test_link.c, tests_exhaustive.c, tests_exhaustive_order_impl.h, ctime_tests.c); libFuzzer harness fuzz_p521.c calls secp521r1_schnorrsig_verify, which routes nonzero challenges through p521_ecmult_verify_antipa rather than p521_ecmult."
evidence: "Exhaustive call-site inventory of all 14 p521_ecmult call sites across rbitcoin-org/libsecp521r1 (commit 5576d1da) plus clean-room Python 3 exact-integer verification of p521_scalar_split_g (scalar_impl.h:589-612) and p521_ecmult_wnaf_g (ecmult_impl.h:134-174) over P521_SC_N (curves/secp521r1.h:62) across all 23 valid WINDOW_G values (2..24). For every tested generator-only scalar (1..64 and g_sc = n - 12345), the intersection {i : wnaf_ng0[i] != 0} & {i : wnaf_ng1[i] != 0} is empty, p521_ecmult indexes only p521_pre_g_261[0], and mutating ecmult_impl.h:248 from if to else if leaves every tested scalar output unchanged; witness scalar s = 1 + 2^261 collides at i = 0 for all WINDOW_G 2..24 and immediately fails the mutant (returning 1*G instead of (1 + 2^261)*G)."
finder_confidence: 0.99
prior_art: "Directly answers TASK-959105 (follow-up LEAD-auto-GRV-098723-2 raised in GRV-098723). Extends GRV-098723 (which statically proved tmpa full initialization across L245-250) and FND-122432 (which showed test_ecmult_multi_scratch invokes generator-only split-G p521_ecmult on g_sc = n - 12345 with both w0 and w1 nonzero) by proving that g_sc = n - 12345 produces strictly disjoint wnaf_ng0 and wnaf_ng1 nonzero positions across all WINDOW_G 2..24 and indexes only p521_pre_g_261[0] inside p521_ecmult. Distinct from FND-115961/FND-116215 (about negated small scalars -1..-64 omitting p521_ecmult) and FND-187755 (about p521_pre_g/p521_pre_g_261 coverage in hashstone)."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ecmult_impl.h"
    blob: "013586ad1456fa80b01f699955f872480ee61c04"
    lines: "216-256"
    symbol: "p521_ecmult (split-G wNAF setup and accumulation loop)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ecmult_impl.h#L216-L256"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/tests_exhaustive.c"
    blob: "a4103913247912650e4b8c754f15e8a5b29041a9"
    lines: "99-160"
    symbol: "test_ecmult_multi_scratch (g_sc = n - 12345)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests_exhaustive.c#L99-L160"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/tests_exhaustive.c"
    blob: "a4103913247912650e4b8c754f15e8a5b29041a9"
    lines: "185-289"
    symbol: "main (small-scalar 1..64, zero, and 16-iter 521-bit loops)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests_exhaustive.c#L185-L289"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "589-612"
    symbol: "p521_scalar_split_g"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L589-L612"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/curves/secp521r1.h"
    blob: "76a696973965b6a16b1ebf3c4aab824aba6760aa"
    lines: "62-69"
    symbol: "P521_SC_N, P521_SC_SPLIT_G, P521_WNAF_HALF_LEN"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/curves/secp521r1.h#L62-L69"
evidence_receipts:
  - claim: "p521_ecmult compiles out split-G under EXHAUSTIVE_TEST_ORDER and uses two sequential if branches on wnaf_ng0[i] and wnaf_ng1[i] sharing tmpa."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Static source reading at commit 5576d1da; no C compilation or execution."
  - claim: "Across all 23 valid WINDOW_G values (2..24), g_sc = n - 12345 has disjoint wnaf_ng0 and wnaf_ng1 nonzero bit positions and indexes only p521_pre_g_261[0] in p521_ecmult, leaving an else-if mutation at L248 undetected."
    pin_index: 1
    method: "derivation"
    result: "supports"
    limitations: "Clean-room Python 3 exact-integer model matching p521_scalar_split_g and P521_DEFINE_ECMULT_WNAF."
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
    note: "Leased target for TASK-959105."
  - type: "about"
    target: "COD-ext-libsecp521r1-scalar-group-ecmult"
  - type: "cites"
    target: "GRV-098723"
    note: "Raised follow-up LEAD-auto-GRV-098723-2 asking whether any test exercises both split-G halves active at the same loop position i in p521_ecmult."
  - type: "cites"
    target: "FND-122432"
    note: "Showed test_ecmult_multi_scratch invokes generator-only split-G p521_ecmult on g_sc = n - 12345 with both w0 and w1 nonzero; this finding proves their wNAF digits never overlap at any position i across all WINDOW_G 2..24."
follow_ups: []
---

## What the text says

In `p521/src/ecmult_impl.h` (lines 216–256), generator-only `p521_ecmult` splits a nonzero scalar `ng` into 261-bit `w0` and 260-bit `w1`, converts both to signed wNAF arrays `wnaf_ng0` and `wnaf_ng1`, and runs two consecutive `if` checks per iteration `i` that overwrite `tmpa` from `p521_pre_g` and `p521_pre_g_261`.

## The issue

This finding concerns `libsecp521r1`, not SHRINCS itself. No test executes both split-G `if` blocks in the same `p521_ecmult` iteration `i`. Under `EXHAUSTIVE_TEST_ORDER`, split-G is compiled out. In full-order builds, `p521/src/tests_exhaustive.c` reaches split-G only for scalars `1..64` (where `w1` is zero) and `g_sc = n - 12345` in `test_ecmult_multi_scratch`. Because the top 260 bits of the P-521 order `n` are all ones, `w1 = 2^260 - 1` has nonzero wNAF digits only at positions `0` and `260`, while even `w0` has zero digits at `0` and `260` for every valid `WINDOW_G` from `2` to `24`.

## Does it matter

Yes for test coverage. Mutating `p521/src/ecmult_impl.h` line 248 from `if` to `else if` silently drops upper-half additions on colliding positions, yet every test still passes for every `WINDOW_G`. Also, `p521_ecmult` itself never reads `p521_pre_g_261` past index `0` during testing (unlike `p521_ecmult_verify_antipa`).

## What would fix it

In `p521/src/tests_exhaustive.c`, add `p521_ecmult(&r_var, NULL, NULL, &k1)` checked against `ref1` in the 16-iteration 521-bit loop, plus explicit generator-only vectors `1 + 2^261` and `3 + 3 * 2^261` verified against `gej_mul_simple_ex` to force same-iteration collisions and nonzero `p521_pre_g_261` indices.

## Words I introduce

- **Split-G path**: The generator-only branch of `p521_ecmult` selected when `use_split_g` is set (`p521/src/ecmult_impl.h`, lines 217–226 and 243–252).
- **wNAF**: Width-`w` signed non-adjacent form scalar representation produced by `P521_DEFINE_ECMULT_WNAF` (`p521/src/ecmult_impl.h`, lines 134–174).

## Detailed verification

Directly answers `TASK-959105` (`LEAD-auto-GRV-098723-2`, raised in `GRV-098723`) on `rbitcoin-org/libsecp521r1` at `PIN-EXT-ext-libsecp521r1` commit `5576d1da62415864b2046e0e208ad63f89d95258`. All pinned files are manifest-listed in `PIN-EXT-ext-libsecp521r1` and blob-verified via `git ls-tree`.

### 1. Complete call-site audit of `p521_ecmult`

Searching the entire repository for `p521_ecmult(` yields exactly 14 call sites across 10 files (plus declaration `p521/src/ecmult.h:15` and definition `p521/src/ecmult_impl.h:176`):

| File & line | Context | Reaches `use_split_g == 1` in tests? |
|---|---|---|
| `p521/src/tests_exhaustive_order_impl.h:177` | `EXHAUSTIVE_TEST_ORDER` (7/17/61) | **No** — `#ifndef EXHAUSTIVE_TEST_ORDER` (`ecmult_impl.h:217-228`) compiles out split-G entirely. |
| `p521/src/tests_exhaustive.c:195` | `for i = 1..64`: `p521_ecmult(&r_var, NULL, NULL, &s)` | **One-sided only** — `s in 1..64 < 2^261`, so `w1 = 0`, `bits_ng1 = 0`; L248-251 never runs. |
| `p521/src/tests_exhaustive.c:216` | `p521_ecmult(&r_var, NULL, NULL, &zero)` | **No** — `ng == 0` skips L216-233 (`use_split_g == 0`). |
| `p521/src/tests_exhaustive.c:275` | 16-iter 521-bit loop: `p521_ecmult(&got_ecmult, &pAj, &k1, &k2)` | **No** — `pA = pts[(iter % 60) + 1]` (L267) is non-infinity and `k1` is forced nonzero (L258), so `bits_na > 0`. |
| `p521/src/ecmult_impl.h:510` | `p521_ecmult_multi_simple_var` active point | **No** — guarded by `!p521_scalar_is_zero(&sc) && !pt.infinity`, so `bits_na > 0`. |
| `p521/src/ecmult_impl.h:517` | `p521_ecmult_multi_simple_var` residual `g_sc` | **Yes, solely for `g_sc = n - 12345`** from `test_ecmult_multi_scratch` (`tests_exhaustive.c:140-143`, `n = 0`). |
| `p521/src/ecmult_impl.h:675` | `p521_ecmult_multi_var` Strauss path `inp_g_sc` | **Yes, solely for `g_sc = n - 12345`** from `test_ecmult_multi_scratch` (`tests_exhaustive.c:142-143, 159-160`, `n in {2,6,11}`). |
| `p521/src/p521_impl.h:885` | `p521_schnorr_verify_equation` fallback | **No** in full-order tests — only reached when `e == 0` (SHAKE256 challenge is nonzero across all tests) or `EXHAUSTIVE_TEST_ORDER` (where split-G is compiled out). |
| `p521/src/eckey_impl.h:116` | `p521_eckey_pubkey_tweak_add` | **No** — passes `na = &one` (nonzero) and valid non-infinity `pt` (`bits_na > 0`). |
| `p521/src/ecdsa_impl.h:147` | `p521_ecdsa_sig_verify` | **No** — rejects `sigr == 0` or `sigs == 0` (L139), so `u2 != 0` and valid non-infinity `pubkey` (`bits_na > 0`). |
| `p521/src/modules/recovery/main_impl.h:101` | `p521_ecdsa_sig_recover` | **No** — `u2 = s * r^-1 != 0` and valid affine `x` (`bits_na > 0`). |
| `p521/src/modules/musig/session_impl.h:559` | MuSig2 `nonce_process` | **No** — passes `ng = NULL`. |
| `p521/src/modules/musig/session_impl.h:704` | MuSig2 `partial_sig_verify` nonce combination | **No** — passes `ng = NULL`. |
| `p521/src/modules/musig/session_impl.h:712` | MuSig2 `partial_sig_verify` degenerate `R_i == O` | **No** — only runs on degenerate `R_i == O` with nonzero challenge (`neg_emu != 0`). |

Across the other deterministic test files at commit `5576d1da`:
- `p521/src/tests.c` does not include `ecmult_impl.h`.
- `p521/src/ctime_tests.c` invokes `p521_ecmult_const` directly (L136) and reaches `p521_ecmult` only indirectly through `secp521r1_ecdsa_verify` (L205), `secp521r1_keypair_tweak_add` (L281), `secp521r1_musig_pubkey_agg` (L323, `inp_g_sc = NULL` at `keyagg_impl.h:145`), `secp521r1_musig_nonce_process` (L336, `ng = NULL`), and `secp521r1_silentpayments_sender_create_outputs` (L392/L525, via `p521_eckey_pubkey_tweak_add` with `na = 1`) — all with `bits_na > 0` or `ng == NULL`.
- `p521/src/test_verify.c` and unpinned `p521/src/test_link.c` reach `p521_ecmult` only through `secp521r1_ecdsa_verify`, `secp521r1_ecdsa_recover`, `secp521r1_ec_pubkey_tweak_add`, and `secp521r1_musig_*` — all with `bits_na > 0` or `ng == NULL`.
- `p521_ecmult_verify_antipa` (`ecmult_impl.h:460-489`) uses its own separate split-G accumulation loop (which does read higher `p521_pre_g_261` entries on random `w = k3` in `tests_exhaustive.c:284`), completely separate from `p521_ecmult`'s loop at `ecmult_impl.h:235-256`.

### 2. Why `g_sc = n - 12345` never produces a same-iteration overlap

In `p521/src/tests_exhaustive.c:101-103`, `test_ecmult_multi_scratch` constructs `g_sc = -12345 mod n = n - 12345`, where `P521_SC_N` (`p521/src/curves/secp521r1.h:62`) is:
`n = 0x01fffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffa51868783bf2f966b7fcc0148f709a5d03bb5c9b8899c47aebb6fb71e91386409`.

Applying `p521_scalar_split_g` (`p521/src/scalar_impl.h:589-612`):
- `w0 = g_sc mod 2^261 = 0x1a51868783bf2f966b7fcc0148f709a5d03bb5c9b8899c47aebb6fb71e913833d0` (even: LSB is `0`).
- `w1 = g_sc >> 261 = 0xfffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff = 2^260 - 1` (all 260 bits set).

Applying `p521_ecmult_wnaf_g` (`P521_DEFINE_ECMULT_WNAF`, `p521/src/ecmult_impl.h:134-174`, `len = P521_WNAF_HALF_LEN = 265 < 522`, so `sign = +1`):
1. **For `w1 = 2^260 - 1` across every valid `WINDOW_G` in `2..24`:**
   - At `bit = 0`, `word = (2^w - 1) + 0`, so `carry = 1` and `wnaf_ng1[0] = -1`.
   - For all `bit` from `w` through `259`, bit `bit` of `w1` is `1 == carry`, so every position is skipped.
   - At `bit = 260`, bit `260` of `w1` is `0 != carry`, so `word = 0 + 1 = +1`, `carry = 0`, and `wnaf_ng1[260] = +1` (`bits_ng1 = 261`).
   - Thus `{i : wnaf_ng1[i] != 0} = {0, 260}` with digits `-1` and `+1` for **every** `WINDOW_G` in `2..24`.
2. **For `w0` across every valid `WINDOW_G` in `2..24`:**
   - Because `w0` is even (LSB `0`, initial `carry = 0`), `wnaf_ng0[0] == 0` for all `WINDOW_G` in `2..24`.
   - At default `WINDOW_G = 13`: `bits_ng0 = 250 < 260` (18 nonzero digits, highest at `i = 249`), so `i = 260` is beyond `bits_ng0` and `wnaf_ng0[260] == 0`.
   - Exhaustive clean-room Python 3 simulation over all 23 valid window widths `w in 2..24` confirms `wnaf_ng0[260] == 0` for every `w` (for `w in {2,3,4,7,8,19}`, `bits_ng0 = 262` with top digit `+1` at `i = 261` and `0` at `i = 260`; for all other `w`, `bits_ng0 <= 260`).
3. **Consequences (verified for all `w in 2..24`):**
   - `{i : wnaf_ng0[i] != 0} ∩ {i : wnaf_ng1[i] != 0} = ∅`. No test iteration ever runs both `ecmult_impl.h:245-246` and `ecmult_impl.h:249-250` or overwrites `tmpa` twice in one iteration.
   - Mutating `ecmult_impl.h:248` from `if (i < bits_ng1 && (n = wnaf_ng1[i]))` to `else if (i < bits_ng1 && (n = wnaf_ng1[i]))` produces the exact expected point on every tested generator-only scalar (`1..64` and `n - 12345`) for all `WINDOW_G` in `2..24`.
   - Because `wnaf_ng1` only emits `±1`, `(|n| - 1) >> 1 = 0`, so `p521_ecmult` only ever reads `p521_pre_g_261[0]` across the entire test suite (never `p521_pre_g_261[1..ECMULT_TABLE_SIZE_G-1]`).
   - By contrast, the witness scalar `s = 1 + 2^261` yields `wnaf_ng0[0] = +1` and `wnaf_ng1[0] = +1` (collision at `i = 0` for all `WINDOW_G` in `2..24`), causing the `else if` mutant to return `1 * G` instead of `(1 + 2^261) * G`; similarly `s = 3 + 3 * 2^261` collides at `i = 0` and reads `p521_pre_g_261[1]` for all `WINDOW_G >= 3`.
