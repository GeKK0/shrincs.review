---
id: "FND-282144"
type: "finding"
title: "No shipped test exercises p521_gej_add_zinv_var infinity, doubling, or cancellation branches"
summary: "In libsecp521r1, p521_gej_add_zinv_var has one repository call site (p521/src/tests.c:613), which passes only distinct finite points, leaving all four infinity, doubling, and cancellation branches in group_impl.h:693-723 unexecuted across every test suite."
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
created: "2026-12-27"
updated: "2026-12-27"
license: "MIT"
baseline: "R4"
task: "TASK-958903"
lease: "LSE-324911"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: "Fits the informational row of policy/severity.yaml ('test-coverage defect'): a concrete, actionable coverage defect in pinned upstream baseline implementation files (p521/src/group_impl.h, p521/src/tests.c, p521/src/tests_exhaustive.c, p521/src/tests_exhaustive_order_impl.h). Across the entire p521/ subtree, p521_gej_add_zinv_var has zero production callers and exactly one test call site (p521/src/tests.c:613), which supplies only distinct finite points (2^(iter+1) - 1)*G and (2^(iter+2) - 1)*G. Consequently, deleting or inverting any of its four special-case branches (a->infinity at L693-702, b->infinity at L703-706, P+P doubling at L716-718, or P+(-P) cancellation at L719-721) passes every shipped test suite in both release and -DVERIFY builds. Not low or above because p521_gej_add_zinv_var currently has no production callers and its implemented branch formulas are algebraically sound."
claim: "In rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258, p521_gej_impl_add_zinv_var (p521/src/group_impl.h:690-742, wrapped by p521_gej_add_zinv_var at L743-747 and declared at p521/src/group.h:67) implements four special-case branches: a->infinity rescaling (L693-702), b->infinity pass-through (L703-706), P+P doubling on h == 0 && i == 0 (L716-718), and P+(-P) cancellation on h == 0 && i != 0 (L719-721). Whole-tree search across p521/ finds zero production callers and exactly one test call site: p521/src/tests.c:613 inside run_group_tests(), with zero calls in p521/src/tests_exhaustive.c, p521/src/tests_exhaustive_order_impl.h, p521/src/test_verify.c, p521/src/ctime_tests.c, p521/fuzz/fuzz_p521.c, or unpinned p521/src/test_link.c. At p521/src/tests.c:577-615, acc starts at gj = 1*G (L474, L577) and updates via acc = 2*acc + G (L585-586), so across all 2*g_count = 128 default iterations (iter = 0..127; g_count = 64 at L18), aj = (2^(iter+1) - 1)*G and scaled represents a_aff = (2^(iter+2) - 1)*G. Both operands are always finite, and their scalar difference (2^(iter+1) in [2, 2^128]) and sum (3*2^(iter+1) - 2 in [4, 3*2^128 - 2]) are strictly between 0 and n (disjoint through iter = 518). The P+P (L617-630), P+(-P) (L632-637), and O+P (L639-642) checks immediately below omit p521_gej_add_zinv_var, as does ex_test_group() in tests_exhaustive_order_impl.h:118-149. Deleting L693-702 (O+P returns O), deleting L703-706 (P+O returns corrupted point != P), deleting L716-723 (P+P and P+(-P) return invalid non-infinity points with Z = 0), or swapping L718 and L720 (P+P returns O and P+(-P) returns 2*P) therefore passes every shipped test suite in release and -DVERIFY builds."
targets:
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Static read-only inspection of rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258; no upstream C code was compiled or executed."
  - "Whole-repository grep verified every reference to p521_gej_add_zinv_var and p521_gej_impl_add_zinv_var across p521/."
  - "Clean-room python3 -I exact arithmetic verified both the TASK-958903 proj_blind zero-to-one cmov distribution/TVD and all four mutation failure modes of p521_gej_impl_add_zinv_var over NIST P-521."
evidence: "Blob-verified static audit and clean-room python3 -I verification at rbitcoin-org/libsecp521r1@5576d1da62415864b2046e0e208ad63f89d95258: (1) Exhaustive search across p521/ finds only the declaration (p521/src/group.h:67), definition (p521/src/group_impl.h:690-747), and one call site at p521/src/tests.c:613; zero calls in tests_exhaustive.c (L224-236 covers only add_ge_var and add_ge), tests_exhaustive_order_impl.h (ex_test_group L118-149 covers only add_var, add_ge_var, and add_ge), test_verify.c, ctime_tests.c, fuzz_p521.c, or unpinned test_link.c. (2) At p521/src/tests.c:577-615, acc starts at 1*G and steps acc = 2*acc + G, yielding aj = (2^(iter+1) - 1)*G and a_aff = (2^(iter+2) - 1)*G with scaled = p521_ge_set_ge_zinv(a_aff, z) (infinity = 0). Across iter = 0..127 (default g_count = 64 at L18; and through iter = 518 since 3*2^519 - 2 < n), both points are finite with k_aff - k_aj = 2^(iter+1) != 0 mod n and k_aff + k_aj = 3*2^(iter+1) - 2 != 0 mod n, so none of L693-702, L703-706, L716-718, or L719-721 ever executes. (3) Clean-room Python 3 exact P-521 simulation confirms deleting L693-702 makes O+G return O, deleting L703-706 makes G+O return a corrupted finite point != G, deleting L716-723 makes G+G return (0,0,0,inf=0) and G+(-G) return (4*S1^2,8*S1^3,0,inf=0) with Z=0, and swapping L718/L720 flips G+G to O and G+(-G) to 2*G, while all 128 tests.c:613 iterations remain bit-for-bit identical."
finder_confidence: 0.96
prior_art: "Answers terminal follow-up TASK-958903 (LEAD-auto-GRV-091975-1 raised in GRV-091975) and reports a concrete non-duplicate test-coverage defect on the same leased target COD-ext-libsecp521r1-scalar-group-ecmult. For TASK-958903's direct question, confirms that after p521_fe_set_bytes_mod(&f, blind_out) and the zero-to-one cmov at p521/src/ecmult_gen_impl.h:150-151, proj_blind = 1 has exactly 258 of 2^528 preimages (probability 258/2^528 = 129/2^527 ~ 2^-519.99) vs 129 for residues 2..127 and 128 for 128..p-1, giving exact total variation distance 256*(p - 128)/(2^528*(p - 1)) < 2^-520 from uniform on F_p^* — completely negligible (~264 bits below P-521's 256-bit security level), so constant-time cmov is sound and rejection sampling is unnecessary. For p521_gej_add_zinv_var, extends GRV-173183 (which statically verified magnitude bounds and exact group law across infinity and finite branches), FND-177105 (sole caller magnitude-1 bzinv), and FND-178155 (r == a aliasing safety) by demonstrating that all four special-case branches in p521_gej_impl_add_zinv_var are 100% unexecuted across every shipped test; distinct from FND-249651 (rzr checks on add_ge_var/add_var), FND-263987 (p521_ge_set_all_gej_var infinity/empty coverage), and FND-265142 (p521_ecmult_const infinity coverage). Checked /work/repo/findings/, open PRs, and MCP duplicate_check (duplicate: false)."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/group_impl.h"
    blob: "e4879a33d4acb762f2fd5531d3a1b34d925a21b7"
    lines: "690-747"
    symbol: "p521_gej_impl_add_zinv_var and p521_gej_add_zinv_var (untested infinity, doubling, and cancellation branches at L693-723)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group_impl.h#L690-L747"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/group.h"
    blob: "ea63f532c92c0a352832d950a1f1f738dd79a781"
    lines: "67-67"
    symbol: "p521_gej_add_zinv_var declaration"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group.h#L67"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/tests.c"
    blob: "d6e5dcc2728174aebed50d5a26c335980b8f4d4a"
    lines: "574-644"
    symbol: "run_group_tests (sole call to p521_gej_add_zinv_var at L613 on finite distinct points; omitted from P+P, P+(-P), O+P blocks at L617-642)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests.c#L574-L644"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/tests_exhaustive_order_impl.h"
    blob: "f66c556771aa63c1215aeb5dbdfcb329b3af4a5f"
    lines: "118-149"
    symbol: "ex_test_group (exhaustive pairwise addition loop covers add_var, add_ge_var, add_ge; omits p521_gej_add_zinv_var)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests_exhaustive_order_impl.h#L118-L149"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/tests_exhaustive.c"
    blob: "a4103913247912650e4b8c754f15e8a5b29041a9"
    lines: "224-236"
    symbol: "Full-order pairwise addition test (covers add_ge_var and add_ge; omits p521_gej_add_zinv_var)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests_exhaustive.c#L224-L236"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ecmult_gen_impl.h"
    blob: "4aff7f1cfacda0895129a00726ce293943824a68"
    lines: "149-152"
    symbol: "p521_ecmult_gen_blind proj_blind set_bytes_mod and zero-to-one cmov (verified for TASK-958903)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ecmult_gen_impl.h#L149-L152"
evidence_receipts:
  - claim: "p521_gej_impl_add_zinv_var implements four special-case branches: a->infinity (L693-702), b->infinity (L703-706), P+P doubling (L716-718), and P+(-P) cancellation (L719-721)."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Static inspection of p521/src/group_impl.h; no C binary compiled."
  - claim: "Across all files under p521/, p521_gej_add_zinv_var has zero production callers and exactly one test call site at p521/src/tests.c:613, which passes only distinct finite points (2^(iter+1) - 1)*G and (2^(iter+2) - 1)*G."
    pin_index: 2
    method: "source"
    result: "supports"
    limitations: "Whole-repository grep across p521/ and static trace of run_group_tests()."
  - claim: "ex_test_group() in tests_exhaustive_order_impl.h:118-149 covers add_var, add_ge_var, and add_ge across all pairs but omits p521_gej_add_zinv_var."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Static inspection of p521/src/tests_exhaustive_order_impl.h."
  - claim: "The full-order pairwise addition loop in tests_exhaustive.c:224-236 covers add_ge_var and add_ge but omits p521_gej_add_zinv_var."
    pin_index: 4
    method: "source"
    result: "supports"
    limitations: "Static inspection of p521/src/tests_exhaustive.c."
  - claim: "Deleting L693-702, L703-706, or L716-723, or swapping L718 and L720, leaves every tests.c:613 iteration unchanged while breaking O+P, P+O, P+P, and P+(-P) (returning O, wrong finite point, invalid Z=0 points, or swapped outcomes)."
    pin_index: 0
    method: "derivation"
    result: "supports"
    limitations: "Clean-room python3 -I exact NIST P-521 field and group arithmetic model."
  - claim: "For TASK-958903, proj_blind = 1 has 258/2^528 ~ 2^-519.99 probability after ecmult_gen_impl.h:150-151, with exact TVD 256*(p - 128)/(2^528*(p - 1)) < 2^-520 from uniform on F_p^*, making constant-time cmov sound without rejection sampling."
    pin_index: 5
    method: "derivation"
    result: "supports"
    limitations: "Exact rational arithmetic in clean-room python3 -I under uniform 528-bit SHAKE256 output."
links:
  - type: "about"
    target: "COD-ext-libsecp521r1-scalar-group-ecmult"
  - type: "cites"
    target: "GRV-091975"
    note: "Parent record that spawned terminal follow-up LEAD-auto-GRV-091975-1 (TASK-958903) on the doubled weight of proj_blind = 1 after ecmult_gen_impl.h:151 cmov."
  - type: "cites"
    target: "GRV-173183"
    note: "Statically verified magnitude bounds and group law across all infinity and finite branches of p521_gej_add_zinv_var; this finding shows none of those four special-case branches are exercised by any shipped test."
  - type: "cites"
    target: "FND-177105"
    note: "Noted p521/src/tests.c:613 is the sole caller of p521_gej_add_zinv_var (passing magnitude-1 bzinv); this finding demonstrates that this sole call never executes the infinity, doubling, or cancellation branches."
  - type: "cites"
    target: "FND-178155"
    note: "Verified r == a aliasing safety in p521_gej_add_zinv_var; distinct from this four-branch test-coverage gap."
follow_ups: []
---

## What the text says

In `p521/src/group_impl.h`, lines 690 to 747, `p521_gej_add_zinv_var` handles four special cases: `a` at infinity (lines 693 to 702), `b` at infinity (lines 703 to 706), point doubling (lines 716 to 718), and inverse cancellation (lines 719 to 721).

## The issue

This concerns `libsecp521r1`, not SHRINCS itself. Across `p521/`, `p521_gej_add_zinv_var` has zero production callers and one test call (`p521/src/tests.c` line 613). That loop adds `(2^(iter+1) - 1) * G` and `(2^(iter+2) - 1) * G` for 128 iterations, always finite and distinct. The edge-case checks at lines 617 to 642 and both exhaustive test suites omit `p521_gej_add_zinv_var`. Deleting or swapping any of its four special-case branches passes all release and `VERIFY` tests while breaking `O + P`, `P + O`, `P + P`, or `P + (-P)`.

## Does it matter

Live API calls are unaffected because `p521_gej_add_zinv_var` has no production callers yet. However, regressions in its infinity, doubling, or cancellation paths — or any future caller adopting it — would go undetected by every shipped test.

## What would fix it

Call `p521_gej_add_zinv_var` for all `(i, j)` pairs inside `ex_test_group` in `p521/src/tests_exhaustive_order_impl.h`, and test `P + P`, `P + (-P)`, `O + P`, `P + O`, and `O + O` in `p521/src/tests.c`.

## Words I introduce

None.

## Detailed Verification

### 1. Direct Answer to `TASK-958903` (`LEAD-auto-GRV-091975-1`)

Static reading of `p521/src/ecmult_gen_impl.h:146-152` (blob `4aff7f1cfacda0895129a00726ce293943824a68`), `p521/src/field_9x58_impl.h:252-260` (blob `9add48b40288726187fb58d64249f0a3587b246b`), and `p521/src/field_21x25_impl.h:185-189` (blob `0ba766e7357c1d18aebd5e841677ca7de5f9924e`) plus exact rational arithmetic in clean-room `python3 -I` answers `LEAD-auto-GRV-091975-1` conclusively:

- **Preimage counts:** For `p = 2^521 - 1` and uniform 66-byte (528-bit) SHAKE256 output (`2^528 = 128 * p + 128`), `p521_fe_set_bytes_mod(&f, blind_out)` (`L150`) maps `129` preimages to each residue in `{0, 1, ..., 127}` and `128` preimages to each residue in `{128, ..., p - 1}` (extending `GRV-091975`).
- **Effect of the zero-to-one `cmov` (`L151`):** `p521_fe_cmov(&f, &p521_fe_one, p521_fe_normalizes_to_zero(&f))` redirects all `129` preimages of `0 mod p` to `1`, yielding `0` preimages for `0`, `258` for `1`, `129` for each of the `126` residues `2..127`, and `128` for each of the `p - 128` residues `128..p - 1` (`258 + 126 * 129 + (p - 128) * 128 = 2^528`).
- **Acceptability vs. rejection sampling:**
  - Exact probability of drawing the identity projective blind `proj_blind = 1`: `258 / 2^528 = 129 / 2^527 ≈ 2^-519.9888` (compared to `1 / (p - 1) ≈ 2^-521` for exact uniform on `F_p^*`).
  - Exact total variation distance (statistical distance) from the uniform distribution on `F_p^*`:
    `TVD = (258/2^528 - 1/(p - 1)) + 126 * (129/2^528 - 1/(p - 1)) = 256 * (p - 128) / (2^528 * (p - 1)) < 2^-520`.
  - Both the identity-blind hit rate (`≈ 2^-520`) and the full-distribution TVD (`< 2^-520`) sit roughly `264` bits below NIST P-521's `256`-bit security level. Replacing the branchless `cmov` with rejection sampling would gain no meaningful security while introducing retry state or variable-time control flow. Thus the doubled weight of `proj_blind = 1` is completely acceptable for comb blinding — no defect on the direct question.

### 2. Concrete Test-Coverage & Mutation-Blindness Defect on `p521_gej_add_zinv_var`

1. **All four special-case branches in `p521/src/group_impl.h:690-747`:**
   - `L693-702` (`if (a->infinity)`): sets `r->infinity = b->infinity`, rescales `b->x` by `bzinv^2` and `b->y` by `bzinv^3`, sets `r->z = 1`, and returns.
   - `L703-706` (`if (b->infinity)`): sets `*r = *a` and returns.
   - `L716-718` (`if (p521_fe_normalizes_to_zero_var(&h))` and `if (p521_fe_normalizes_to_zero_var(&i))`): handles `P + P` by calling `p521_gej_double_var(r, a, NULL)` and returning.
   - `L719-721` (`else`): handles `P + (-P)` by calling `p521_gej_set_infinity(r)` and returning.

2. **Whole-repository call census across `p521/`:**
   - **Declaration / definition:** `p521/src/group.h:67` and `p521/src/group_impl.h:690-747`.
   - **Production callers in `p521/`:** **0**.
   - **Test callers in `p521/`:** **1** (`p521/src/tests.c:613` inside `run_group_tests()`).
     - `p521/src/tests_exhaustive.c` (`L224-236` covers only `p521_gej_add_ge_var` and `p521_gej_add_ge`): **0** calls.
     - `p521/src/tests_exhaustive_order_impl.h` (`ex_test_group` `L118-149` covers `p521_gej_add_var`, `p521_gej_add_ge_var`, and `p521_gej_add_ge` across all `EXHAUSTIVE_TEST_ORDER^2` pairs): **0** calls (in contrast to upstream `src/tests_exhaustive.c:110-116`, which tests `secp256k1_gej_add_zinv_var` across all `(i, j)` pairs including infinity, doubling, and cancellation).
     - `p521/src/test_verify.c`, `p521/src/ctime_tests.c`, `p521/fuzz/fuzz_p521.c`, and unpinned `p521/src/test_link.c` (counted for whole-repo completeness only, omitted from `pins:`): **0** calls.

3. **Proof that `p521/src/tests.c:613` never reaches any of the four branches:**
   - `p521/src/tests.c:18` sets default `g_count = 64`.
   - `L474` initializes `gj = 1 * G`; `L577` sets `acc = gj`; `L578` runs `for (iter = 0; iter < 2 * g_count; iter++)` (`0 <= iter <= 127`).
   - On each iteration, `L584` sets `aj = acc`, `L585-586` computes `acc = 2 * acc + G`, `L587` converts `a_aff = acc`, and `L611` scales `a_aff` into `scaled` via `p521_ge_set_ge_zinv(&scaled, &a_aff, &z)` (which asserts `!a_aff.infinity` and sets `scaled.infinity = 0`).
   - By induction, on iteration `iter`: `aj = (2^(iter+1) - 1) * G` and `a_aff = (2^(iter+2) - 1) * G`.
   - Since `n > 2^520` is prime, for every `0 <= iter <= 127` (and indeed through `iter = 518`, where `3 * 2^519 - 2 < n`):
     - `aj` and `scaled` are strictly non-infinity (`L693` and `L703` never taken).
     - `k_aff - k_aj = 2^(iter+1) in [2, 2^128] != 0 (mod n)` and `k_aff + k_aj = 3 * 2^(iter+1) - 2 in [4, 3 * 2^128 - 2] != 0 (mod n)`, so `h = u2 - u1 != 0 (mod p)` (`L716`, `L717`, and `L719` never taken).
   - Immediately afterward, `L617-642` tests `P + P`, `P + (-P)`, and `O + P` only on `p521_gej_add_ge` and `p521_gej_add_ge_var` (and `O + P` only on `p521_gej_add_ge`), never calling `p521_gej_add_zinv_var`.

4. **Concrete mutation blindness verified in clean-room `python3 -I` exact P-521 arithmetic:**
   - **Delete `L693-702` (`if (a->infinity)`):** Calling `O + G` (with canonical `O = (0, 0, 0, inf=1)`) computes `az = 0, z12 = 0, u1 = u2 = s1 = s2 = h = i = 0`, enters `L718` `p521_gej_double_var(r, O, NULL)`, and returns `O` instead of `G`.
   - **Delete `L703-706` (`if (b->infinity)`):** Calling `G + O` (with canonical `O = (0, 0, inf=1)`) computes `u2 = 0, s2 = 0, h = -X1, i = Y1` and returns a corrupted finite point `!= G`.
   - **Delete `L716-723` (`if (h == 0)`):** Calling `G + G` yields `h = 0, i = 0` and returns `(0, 0, 0, inf=0)` (invalid non-infinity point with `Z = 0`); calling `G + (-G)` yields `h = 0, i = 2*S1 != 0` and returns `(4*S1^2, 8*S1^3, 0, inf=0)` (invalid non-infinity point with `Z = 0` instead of `O`).
   - **Swap `L718` and `L720`:** Calling `G + G` returns `O` and calling `G + (-G)` returns `2*G`.
   - Under all four mutations, every iteration of `p521/src/tests.c:613` and every other test binary in `p521/` remains bit-for-bit unaffected in both release and `-DVERIFY` builds.

### 3. Relation to Prior Work

- `GRV-091975` raised terminal follow-up `LEAD-auto-GRV-091975-1` (`TASK-958903`) asking whether the doubled weight (`258 / 2^528`) of `proj_blind = 1` is acceptable for comb blinding; Section 1 above answers that question directly with exact probability and TVD bounds (`< 2^-520`).
- `GRV-173183` statically verified magnitude bounds and exact group-law behavior of `p521_gej_add_zinv_var` across infinity and finite inputs; `FND-177105` noted `tests.c:613` is the sole caller (supplying magnitude-1 `bzinv`); `FND-178155` verified `r == a` aliasing safety. None of those records identified that all four special-case branches (`a->infinity`, `b->infinity`, `P + P`, `P + (-P)`) are completely unexecuted across every shipped test.

### 4. Untrusted Sources Consulted

- Task work packet `TASK-958903` / `LEAD-auto-GRV-091975-1` (data only).
- Pinned files in `rbitcoin-org/libsecp521r1` at `5576d1da62415864b2046e0e208ad63f89d95258` (data only): `p521/src/group.h`, `p521/src/group_impl.h`, `p521/src/tests.c`, `p521/src/tests_exhaustive.c`, `p521/src/tests_exhaustive_order_impl.h`, `p521/src/test_verify.c`, `p521/src/ctime_tests.c`, `p521/fuzz/fuzz_p521.c`, `p521/src/ecmult_gen_impl.h`, `p521/src/field_9x58_impl.h`, `p521/src/field_21x25_impl.h`, and unpinned `p521/src/test_link.c` / `src/tests_exhaustive.c`.
- Prior records from `/work/repo` (data only): `GRV-091975`, `GRV-173183`, `FND-177105`, `FND-178155`, `FND-249651`, `FND-263987`, `FND-265142`.
