---
id: "FND-249651"
type: "finding"
title: "Group tests ignore rzr on P + (-P) and never pass non-NULL rzr to p521_gej_add_var"
summary: "In libsecp521r1, tests.c:635 passes a stale nonzero rzr into p521_gej_add_ge_var for P + (-P) without asserting rzr == 0, leaving group_impl.h:659 mutation-blind, and all 10 p521_gej_add_var calls pass NULL, leaving all four add_var rzr branches untested."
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
created: "2026-12-25"
updated: "2026-12-25"
license: "MIT"
baseline: "R4"
task: "TASK-958557"
lease: "LSE-288904"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: "Fits the informational row of policy/severity.yaml: a concrete, actionable test-coverage and documentation defect in a pinned upstream baseline implementation (p521/src/tests.c, p521/src/group_impl.h, p521/src/group.h). Deleting or corrupting the rzr = 0 write at group_impl.h:659 or any rzr write in p521_gej_impl_add_var (lines 537, 552, 554, 562) passes every shipped test including -DVERIFY, and group.h omits the rzr ratio contract. Not low or above because no current production caller passes non-NULL rzr to p521_gej_add_var or can reach a == -b inside prime-order P-521 odd-multiples tables."
claim: "In rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258, run_group_tests (p521/src/tests.c:632-637) calls p521_gej_add_ge_var(&res_var, &aj, &neg_a, &rzr) on P + (-P) while rzr still holds the nonzero aj.y written by the P + P call at line 622, then checks only p521_gej_is_infinity on the results and never checks rzr == 0; deleting or mutating p521_fe_set_int(rzr, 0) at p521/src/group_impl.h:659 still passes P521_FE_VERIFY(rzr) and the full test suite. Furthermore, all 10 in-tree p521_gej_add_var calls (including tests.c:598) pass NULL for rzr, leaving all four rzr-writing branches of p521_gej_impl_add_var (group_impl.h:537, 552, 554, 562) and the b->infinity rzr = 1 branch of p521_gej_impl_add_ge_var (line 595) untested, while p521/src/group.h:63-66 omits the r->z == a->z * (*rzr) contract."
targets:
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Static read-only inspection of rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258; no upstream C code was compiled or executed."
  - "Whole-tree search across p521/ (including tests.c, test_verify.c, test_link.c, tests_exhaustive.c, tests_exhaustive_order_impl.h, ctime_tests.c, and fuzz_p521.c) was performed for all calls to p521_gej_add_var, p521_gej_add_ge_var, and p521_gej_double_var."
evidence: "Blob-verified static audit of rbitcoin-org/libsecp521r1@5576d1da62415864b2046e0e208ad63f89d95258: (1) p521/src/tests.c (d6e5dcc2) L622 writes valid nonzero aj.y into local rzr; L635 calls p521_gej_add_ge_var(&res_var, &aj, &neg_a, &rzr) and L636-637 check only p521_gej_is_infinity(&res_ct) and p521_gej_is_infinity(&res_var), never inspecting rzr. Deleting p521/src/group_impl.h (e4879a33) L659 leaves the valid L622 value in rzr, satisfying P521_FE_VERIFY(rzr) at L687 and every test check. (2) Exhaustive repo search across p521/ finds 10 p521_gej_add_var call sites (all passing NULL, including tests.c:598), 14 direct p521_gej_double_var call sites (all passing NULL; only group_impl.h:552 and L657 forward a caller rzr), and only two non-NULL rzr call groups for p521_gej_add_ge_var: ecmult_impl.h:76 (&zr[i], finite odd multiples on prime-order P-521, n <= 16) and tests.c:597, 622, 635 (&rzr). (3) p521/src/group.h (ea63f532) uses bare prototypes across L40-78, omitting upstream src/group.h's r->z == a->z * (*rzr) (implicit z = 0 for infinity) and a->infinity => rzr == NULL contract comments on L63-66."
finder_confidence: 0.96
prior_art: "Answers terminal follow-up TASK-958557 (LEAD-auto-GRV-090871-1 raised in GRV-090871). Extends GRV-086225 and GRV-074402 (which showed *rzr = 0 is unreachable in prime-order P-521 odd-multiples tables), GRV-086092 (rzr == NULL safety), GRV-129508 (all 10 p521_gej_add_var call sites pass NULL; proposed follow-up LEAD-auto-GRV-129508-2), and FND-124183 (non-NULL rzr call inventory and tests.c:618-626 doubling check). None of those records reports the concrete mutation blindness at tests.c:632-637 (reusing nonzero L622 rzr without asserting rzr == 0 on P + (-P)), the zero test coverage of p521_gej_add_var's four rzr branches and add_ge_var's b->infinity rzr = 1 branch, or the missing rzr contract comments in p521/src/group.h:63-66. Checked /work/repo/findings/, open PRs, and MCP duplicate_check (duplicate: false)."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/tests.c"
    blob: "d6e5dcc2728174aebed50d5a26c335980b8f4d4a"
    lines: "574-643"
    symbol: "run_group_tests (L597-604 P+Q rzr check, L598 add_var NULL, L622-627 P+P rzr write/check, L632-637 P+(-P) passes &rzr without asserting rzr == 0)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests.c#L574-L643"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/group_impl.h"
    blob: "e4879a33d4acb762f2fd5531d3a1b34d925a21b7"
    lines: "506-688"
    symbol: "p521_gej_double_var, p521_gej_add_var (L537, L552, L554, L562), p521_gej_add_ge_var (L595, L657, L659, L666, L687)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group_impl.h#L506-L688"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/group.h"
    blob: "ea63f532c92c0a352832d950a1f1f738dd79a781"
    lines: "63-66"
    symbol: "p521_gej_double_var, p521_gej_add_var, p521_gej_add_ge_var bare declarations omitting rzr contract"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group.h#L63-L66"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ecmult_impl.h"
    blob: "013586ad1456fa80b01f699955f872480ee61c04"
    lines: "43-80"
    symbol: "p521_ecmult_odd_multiples_table (L76 sole production non-NULL rzr consumer, no ai.infinity check, safe by prime order)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ecmult_impl.h#L43-L80"
evidence_receipts:
  - claim: "tests.c:635 calls p521_gej_add_ge_var(&res_var, &aj, &neg_a, &rzr) while rzr still holds aj.y from L622 and never checks rzr afterwards."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Static inspection of p521/src/tests.c; no C test binary compiled or executed."
  - claim: "Deleting group_impl.h:659 leaves the valid L622 rzr intact, passing P521_FE_VERIFY(rzr) at L687 and all shipped tests."
    pin_index: 1
    method: "derivation"
    result: "supports"
    limitations: "Static control-flow and VERIFY-check trace; no mutant binary compiled."
  - claim: "All 10 p521_gej_add_var call sites in p521/ pass NULL for rzr, leaving group_impl.h:537, 552, 554, and 562 untested."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "Exhaustive text search across p521/ at the pinned commit."
  - claim: "p521/src/group.h:63-66 declares double_var, add_var, and add_ge_var without documenting the rzr ratio or infinity contract."
    pin_index: 2
    method: "source"
    result: "supports"
    limitations: "Static inspection of p521/src/group.h."
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-scalar-group-ecmult"
  - type: "cites"
    target: "GRV-090871"
    note: "Parent record that raised follow-up LEAD-auto-GRV-090871-1 on rzr = 0 sentinel documentation and consumer guarding."
  - type: "cites"
    target: "GRV-086225"
    note: "Showed *rzr = 0 in p521_gej_add_ge_var is unreachable from p521_ecmult_odd_multiples_table on prime-order P-521; this finding documents the test mutation blindness at tests.c:635 and untested add_var rzr branches."
  - type: "cites"
    target: "GRV-129508"
    note: "Recorded all 10 p521_gej_add_var call sites pass NULL; this finding documents the concrete test-coverage gap across both add_ge_var and add_var."
  - type: "cites"
    target: "FND-124183"
    note: "Catalogued non-NULL rzr callers including tests.c:597, 622, 635; this finding identifies that tests.c:635 ignores rzr on P + (-P) and leaves group_impl.h:659 mutation-blind."
---

## What the text says

In `p521/src/group_impl.h`, lines 506 to 688, `p521_gej_double_var`, `p521_gej_add_var`, and `p521_gej_add_ge_var` write an optional Z-coordinate ratio `rzr` satisfying `r->z == a->z * (*rzr)`, setting `0` on `a == -b` (lines 554, 659) and `1` when `b` is infinity (lines 537, 595). In `p521/src/tests.c`, lines 574 to 637, `run_group_tests` covers `P+(-P)` and `rzr` Z-ratio checks.

## The issue

This concerns `libsecp521r1`, not SHRINCS itself. At `p521/src/tests.c`, lines 632 to 637, the `P + (-P)` test passes `&rzr` to `p521_gej_add_ge_var` while `rzr` still holds the nonzero value from `P + P` (line 622), then checks only infinity and ignores `rzr`. Deleting or changing `group_impl.h` line 659 still passes every debug check and test. Moreover, every `p521_gej_add_var` call in the tree passes `NULL`, leaving all four `add_var` `rzr` paths and `add_ge_var`'s `b->infinity` `rzr` path untested, while `p521/src/group.h` omits the `rzr` contract.

## Does it matter

Current production code is unaffected because the sole production `rzr` caller builds small odd-multiple tables on prime-order P-521 where `a == -b` cannot occur. However, regressions in these `rzr` paths would silently corrupt future callers without failing any test.

## What would fix it

Assert `p521_fe_normalizes_to_zero(&rzr)` after `tests.c` line 635, test `p521_gej_add_var` with non-`NULL` `rzr` across all valid branches (plus `b->infinity` on `add_ge_var`), and document the `rzr` contract in `p521/src/group.h`.

## Words I introduce

None.

## Detailed Verification

### 1. Direct Answer to `TASK-958557` (`LEAD-auto-GRV-090871-1`)

1. **Is `rzr = 0` on `a == -b` a documented sentinel?**
   - **Undocumented in `p521/src/group.h`:** `p521/src/group.h` (`ea63f532c92c0a352832d950a1f1f738dd79a781`) uses bare prototypes across lines 40–78, omitting upstream `src/group.h`'s doc comments (including the `rzr` contract on lines 63–66).
   - **Exact algebraic ratio (not an arbitrary sentinel):** `p521_gej_impl_set_infinity` (`p521/src/group_impl.h:379-384`) sets `r->infinity = 1` and `r->x = r->y = r->z = 0`. Therefore, writing `*rzr = 0` via `p521_fe_set_int(rzr, 0)` on `a == -b` (`group_impl.h:554` in `p521_gej_impl_add_var` and `L659` in `p521_gej_impl_add_ge_var`) preserves the exact invariant `r->z == a->z * (*rzr)` (`0 == a->z * 0`) under the implicit `z = 0` convention for infinity inherited from upstream `libsecp256k1` (`src/group.h:148-160`, outside the P-521 pin manifest). Every other branch obeys the same rule: `b->infinity` copies `a` and writes `*rzr = 1` (`L537`, `L595`: `r->z == a->z * 1`); `a->infinity` in `p521_gej_impl_double_var` writes `*rzr = 1` (`L512`: `0 == 0 * 1`); `a->infinity` in `add_var` / `add_ge_var` enforces `VERIFY_CHECK(rzr == NULL)` (`L532`, `L590`) because no field element scales `a->z = 0` to nonzero `b->z`; doubling writes weak-normalized `a->y` (`L517-518`: `r->z = Y1 * Z1 = a->z * a->y`); and general addition writes `h * b->z` (`L561-563`) or `h` (`L666-667`).

2. **Do all `rzr` consumers guard it with `r->infinity`?**
   - **Exhaustive `p521/` call-site inventory (`5576d1da62415864b2046e0e208ad63f89d95258`):**
     - `p521_gej_add_var`: **0 of 10** call sites pass non-`NULL` `rzr` (`ecmult_gen_compute_table_impl.h:65`; `ecmult_impl.h:56, 512, 687`; `tests.c:598`; `tests_exhaustive.c:137, 271, 289, 290`; `tests_exhaustive_order_impl.h:138`).
     - `p521_gej_double_var`: **0 of 14** direct call sites pass non-`NULL` `rzr`; only `group_impl.h:552` and `L657` forward a caller's `rzr`.
     - `p521_gej_add_ge_var`: only **two** non-`NULL` `rzr` call groups exist in `p521/`:
       1. **Production consumer — `p521_ecmult_odd_multiples_table` (`p521/src/ecmult_impl.h:75-78`) + `p521_ge_table_set_globalz` (`p521/src/group_impl.h:243-276`):** Calls `p521_gej_add_ge_var(&ai, &ai, &d_ge, &zr[i])` at `ecmult_impl.h:76` and immediately executes `p521_ge_set_xy(&pre_a[i], &ai.x, &ai.y)` without checking `ai.infinity`, after which `p521_ge_impl_table_set_globalz` multiplies `zs *= zr[i]` (`group_impl.h:255`) without checking infinity. This is **unguarded at the consumer**, but **mathematically unreachable in production**: `ecmult_impl.h:48` checks `VERIFY_CHECK(!a->infinity)`, all five callers guard against infinity (`ecmult_impl.h:207`; `ecmult_impl.h:400` checked at `L432`; `ecmult_impl.h:401` checked at `L445`; `ecmult_impl.h:599`; `ecmult_const_impl.h:72`), and `n <= 16` (`ECMULT_TABLE_SIZE(w) = 1L << (w - 2)` at `precomputed_ecmult.h:24` with `P521_WINDOW_A <= 6` at `ecmult_impl.h:30`, and `P521_CONST_TABLE_SIZE = 16` at `ecmult_const_impl.h:34, 39`), so `(2i + 1) * a` for `1 <= 2i + 1 <= 31` can never hit the point at infinity on prime-order NIST P-521 (`n > 2^520`). Under `EXHAUSTIVE_TEST_ORDER`, `ecmult_impl.h:50-65` takes a separate branch calling `p521_gej_add_var(..., NULL)` and `p521_ge_set_all_gej_var`, setting `zr[i] = 1` directly.
       2. **Test consumer — `run_group_tests` (`p521/src/tests.c:597, 622, 635`):**
          - `L597` (`P + Q`): guards with `if (!res_var.infinity)` (`L601`) before checking `aj.z * rzr == res_var.z` (`L602-603`).
          - `L622` (`P + P`): no `res_var.infinity` guard (safe because `2*P != O` for finite `P` of odd prime order `n`).
          - `L635` (`P + (-P)`): passes `&rzr`, checks `CHECK(p521_gej_is_infinity(&res_var))` (`L637`), and **never reads or checks `rzr`**.

### 2. Concrete Test-Coverage & Mutation-Blindness Defect

1. **Mutation blindness on `p521/src/group_impl.h:659` (`tests.c:622-637`):**
   - Inside `run_group_tests` (`p521/src/tests.c:579`), a single local `p521_fe rzr` is shared across `P + Q` (`L597`), `P + P` (`L622`), and `P + (-P)` (`L635`).
   - At `L622`, `p521_gej_add_ge_var(&res_var, &aj, &p1, &rzr)` takes the doubling branch (`group_impl.h:657`) and writes weak-normalized `aj.y` (a valid nonzero `p521_fe` with `magnitude = 1`) into `rzr`.
   - At `L635`, `p521_gej_add_ge_var(&res_var, &aj, &neg_a, &rzr)` enters `group_impl.h:659` (`if (rzr != NULL) p521_fe_set_int(rzr, 0);`). Immediately after, `L636-637` assert only `p521_gej_is_infinity(&res_ct)` and `p521_gej_is_infinity(&res_var)`, never inspecting `rzr`.
   - **Concrete mutant survival:** If `group_impl.h:659` is deleted (leaving `rzr` stale with `aj.y` from `L622`) or mutated to `p521_fe_set_int(rzr, 1)`:
     - `P521_FE_VERIFY(rzr)` in `p521_gej_add_ge_var` (`group_impl.h:687`) still passes in `-DVERIFY` builds because both stale `aj.y` and `1` are valid `p521_fe` objects.
     - `tests.c:636-637` still pass.
     - No other test in `tests.c`, `test_verify.c`, `test_link.c`, `tests_exhaustive.c`, `tests_exhaustive_order_impl.h`, `ctime_tests.c`, or `fuzz_p521.c` calls `p521_gej_add_ge_var` with non-`NULL` `rzr` on `P + (-P)`.

2. **Zero test coverage of `p521_gej_add_var`'s `rzr` paths and `add_ge_var`'s `b->infinity` `rzr` path:**
   - Every call to `p521_gej_add_var` in `p521/` passes `NULL` for `rzr`, including `tests.c:598` right inside the `"rzr Z-ratio verification"` block. Consequently, mutating or removing any of `group_impl.h:537` (`b->infinity` `rzr = 1`), `L552` (doubling `rzr` forwarding), `L554` (`a == -b` `rzr = 0`), or `L562` (general `*rzr = t`) escapes every test in the repository.
   - Similarly, no test passes `b->infinity == 1` with non-`NULL` `rzr` to `p521_gej_add_ge_var` (`group_impl.h:595`), and no test calls `p521_gej_double_var` directly with non-`NULL` `rzr` (`group_impl.h:512, 517`).

3. **Relation to prior records:**
   - Builds on `GRV-090871` (parent follow-up), `GRV-086225` and `GRV-074402` (prime-order unreachability in odd-multiples tables), `GRV-086092` (`rzr == NULL` safety), `GRV-129508` (10-site `add_var` `NULL` census), and `FND-124183` (non-`NULL` `rzr` caller audit). Unlike those records, this finding identifies the concrete mutation blindness at `tests.c:635`/`group_impl.h:659`, the untested `rzr` branches in `p521_gej_add_var` and `p521_gej_add_ge_var`, and the missing `rzr` contract documentation in `p521/src/group.h:63-66`.

### 3. Untrusted Sources Consulted

- Task work packet `TASK-958557` / `LEAD-auto-GRV-090871-1` (data only).
- Pinned files in `rbitcoin-org/libsecp521r1` at `5576d1da62415864b2046e0e208ad63f89d95258` (data only): `p521/src/group.h`, `p521/src/group_impl.h`, `p521/src/ecmult_impl.h`, `p521/src/ecmult_const_impl.h`, `p521/src/precomputed_ecmult.h`, `p521/src/tests.c`, `p521/src/tests_exhaustive.c`, `p521/src/tests_exhaustive_order_impl.h`, `p521/src/test_verify.c`, `p521/fuzz/fuzz_p521.c`, `p521/src/ctime_tests.c`.
- Prior records from `/work/repo` (data only): `GRV-090871`, `GRV-080591`, `GRV-086225`, `GRV-074402`, `GRV-086092`, `GRV-129508`, `FND-124183`.
