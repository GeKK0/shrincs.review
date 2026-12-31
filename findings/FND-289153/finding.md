---
id: FND-289153
type: finding
title: Antipa w == 0 with nonzero v and u is untested; only zero-scalar test sets v = u = w = 0
summary: At the pin, no full-order test sends z == 0 with e != 0 into p521_schnorr_verify_equation, and the only direct w == 0 Antipa call (tests_exhaustive.c:217) also zeroes v and u. Exhaustive-order z == 0 cases compile out Antipa, leaving the mixed w == 0 path untested.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.11
  guardrail_encountered: false
created: '2026-12-27'
updated: '2026-12-27'
license: MIT
baseline: R4
task: TASK-933273
lease: LSE-332743
finding_type: vector-gap
claim: At rbitcoin-org/libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258 (PIN-EXT-ext-libsecp521r1), no full-order test calls p521_schnorr_verify_equation with e != 0 and z == 0, and the only test that reaches p521_ecmult_verify_antipa with w == 0 (p521/src/tests_exhaustive.c:217) also sets v = u = 0. The path where w == 0 skips only the generator tables while nonzero v and u contribute to the result is therefore untested; a wrong version that returns infinity for w == 0, or drops the v and u contributions when w is zero, passes every shipped test.
targets:
- IMP-ext-libsecp521r1
- COD-ext-libsecp521r1-schnorr-nonces-protections
claimed_severity: informational
assumptions:
- Pinned source is rbitcoin-org/libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258; the cited blob hashes match sources.txt and git hash-object.
- Instrumentation only writes stderr diagnostics and does not change control flow; the instrumented binaries are the pinned code plus those logs.
- A full-order valid signature or pre-signature with z == 0 or e == 0 through the public wrapper is not constructible in polynomial time because the SHAKE256 challenge binds R and P; a direct internal call to p521_schnorr_verify_equation with chosen e and R = -e*P is constructible.
evidence: 'Static path: p521/src/modules/schnorrsig/main_impl.h L224-248 accepts any canonical z (L227-230 parse with set_b66, overflow zero for z == 0) and calls p521_schnorr_verify_equation at L248. p521/src/p521_impl.h L864-873 routes e != 0 through p521_scalar_half_gcd and p521_ecmult_verify_antipa with w = -v*s (L870-872); p521/src/ecmult_impl.h L398-401 sets have_R/have_P from R/P finiteness and v/u nonzero, and L460-466 skips only the w generator block when w == 0, leaving L468-489 to accumulate v*R_eff and u*P. Existing tests: p521/src/test_verify.c all full-order calls (L241,243,253,256,268,271,342,343,347,369,390,418,450,451,454,456,936,938-940,944) and p521/src/ctime_tests.c L229,234,239 (plus presign self-check) were built with instrumentation on p521_dbg_dump (p521_impl.h, main_impl.h, session_impl.h) and p521_dbg_wzero (ecmult_impl.h at entry, firing when w == 0 and v or u nonzero); both full-order binaries passed with zero DBGZERO and zero DBG_WZERO_ACTIVE lines. p521/src/tests_exhaustive.c
  full-order build also passed with zero DBG_WZERO_ACTIVE; its L217 calls p521_ecmult_verify_antipa with v = u = w = zero, and L282-291''s 16 randomized calls never supply w == 0. Under EXHAUSTIVE_TEST_ORDER=7,17,61 (tests_exhaustive_order_impl.h L191-208,325-336,341-365), instrumentation recorded deterministic z == 0 at preverify for order 17 a=5,8,14 and order 61 a=25, and deterministic e == 0 at order 7 (schnorr sk_i=6, musig a=2,b=6), order 17 (many musig pairs, e.g. 1/12,2/11,4/10,10/16,11/15,12/16,15/16), and order 61 (musig 31/33,43/44); all exhaustive builds compile out p521_ecmult_verify_antipa and produced zero DBG_WZERO_ACTIVE. p521/fuzz/fuzz_p521.c L123-133 was also built with FUZZ_STANDALONE and run over 4000 deterministic inputs: zero hits; exact z == 0 requires a valid pubkey parse plus 66 zero bytes (~2^-528) and e == 0 requires SHAKE256 mod n == 0 (~2^-521), with no feedback. Command-line work and instrumentation are preserved in work/p521, instrumentation.diff, and summarize_hits.py.
  Blobs verified: ecmult_impl.h 013586ad1456fa80b01f699955f872480ee61c04; p521_impl.h 96863a2cd061c76388cd4fe181b1edc6cbefa648; modules/schnorrsig/main_impl.h 1388b9f9aba2f0ae14d5b561a090cee6b1fba50e; modules/musig/session_impl.h b934797f42f12104fb9f2debfbb7d13e633dc9bc; tests_exhaustive.c a4103913247912650e4b8c754f15e8a5b29041a9; tests_exhaustive_order_impl.h f66c556771aa63c1215aeb5dbdfcb329b3af4a5f; test_verify.c 1fb434483a53abc660fb0ad4d2fd02f4a6713806; ctime_tests.c ae2df246c225fc0d39776ca1858ed25c598b32b4; fuzz_p521.c 6c75db8d26b8f794849b686633cebd1f22950f40.'
finder_confidence: 0.93
prior_art: GRV-159210 already counts the exhaustive-order z == 0 hits (a=5,8,14 at order 17; a=25 at order 61) and notes that the small-order builds compile out the Antipa branch; this check extends it by showing that the only direct w == 0 Antipa test also zeroes v and u, leaving the mixed w == 0 with nonzero v/u path through the full-order verify core untested. FND-262717 covers the separate fallback branch (p521_impl.h L878-891) having no full-order execution and no rejection-path coverage; our finding concerns the Antipa branch at L864-876, not the fallback. GRV-113077 reports that non-exhaustive tests and fuzz do not reach e == 0 and that exhaustive builds execute the fallback on every verify call; GRV-076177 reports that tests_exhaustive.c:217 covers the all-zero bits == 0 case in the Antipa multiply; neither reports the mixed w == 0 with active v/u gap. GRV-078051 proved the z == 0 algebra and flagged the follow-up; instrumentation confirms deterministic z == 0 in exhaustive preverify
  and deterministic e == 0 in exhaustive verify core (through the fallback), while the full-order Antipa mixed path remains uncovered. FND-120912 reports missing boundary R and s tests at the public schnorrsig_verify wrapper; FND-174445 reports missing negative preverify assertions; FND-122260 reports unexecuted Co-Z fallback and infinity-point paths inside the same multiply; GRV-111808 reports the two infinity returns in p521_schnorr_verify_equation; all are distinct from the w == 0 mixed accumulation gap.
pins:
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/ecmult_impl.h
  blob: 013586ad1456fa80b01f699955f872480ee61c04
  lines: 398-401
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ecmult_impl.h#L398-L401
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/ecmult_impl.h
  blob: 013586ad1456fa80b01f699955f872480ee61c04
  lines: 460-489
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ecmult_impl.h#L460-L489
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/p521_impl.h
  blob: 96863a2cd061c76388cd4fe181b1edc6cbefa648
  lines: 857-892
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L857-L892
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/modules/schnorrsig/main_impl.h
  blob: 1388b9f9aba2f0ae14d5b561a090cee6b1fba50e
  lines: 224-248
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/schnorrsig/main_impl.h#L224-L248
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/tests_exhaustive.c
  blob: a4103913247912650e4b8c754f15e8a5b29041a9
  lines: 209-222
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests_exhaustive.c#L209-L222
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/tests_exhaustive.c
  blob: a4103913247912650e4b8c754f15e8a5b29041a9
  lines: 279-292
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests_exhaustive.c#L279-L292
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/tests_exhaustive_order_impl.h
  blob: f66c556771aa63c1215aeb5dbdfcb329b3af4a5f
  lines: 191-208
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests_exhaustive_order_impl.h#L191-L208
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/tests_exhaustive_order_impl.h
  blob: f66c556771aa63c1215aeb5dbdfcb329b3af4a5f
  lines: 325-336
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests_exhaustive_order_impl.h#L325-L336
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/tests_exhaustive_order_impl.h
  blob: f66c556771aa63c1215aeb5dbdfcb329b3af4a5f
  lines: 341-365
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests_exhaustive_order_impl.h#L341-L365
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/test_verify.c
  blob: 1fb434483a53abc660fb0ad4d2fd02f4a6713806
  lines: 238-274
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/test_verify.c#L238-L274
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/test_verify.c
  blob: 1fb434483a53abc660fb0ad4d2fd02f4a6713806
  lines: 448-458
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/test_verify.c#L448-L458
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/ctime_tests.c
  blob: ae2df246c225fc0d39776ca1858ed25c598b32b4
  lines: 228-250
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ctime_tests.c#L228-L250
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/fuzz/fuzz_p521.c
  blob: 6c75db8d26b8f794849b686633cebd1f22950f40
  lines: 123-133
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/fuzz/fuzz_p521.c#L123-L133
links:
- type: about
  target: IMP-ext-libsecp521r1
- type: cites
  target: GRV-159210
- type: cites
  target: FND-262717
- type: cites
  target: FND-120912
- type: cites
  target: GRV-113077
- type: cites
  target: GRV-076177
- type: cites
  target: GRV-078051
- type: cites
  target: FND-174445
- type: cites
  target: FND-122260
- type: cites
  target: GRV-111808
---

# Antipa w == 0 with nonzero v and u is untested; only zero-scalar test sets v = u = w = 0

## What the text says

The P-521 verification core sends a nonzero challenge through the Antipa multiply, computing v*R_eff plus or minus u*P plus w*G with w = -v*s. It builds generator tables only when w is nonzero (ecmult_impl.h lines 460-466), while finite R and P with nonzero v and u contribute separately (lines 400-401). The adaptor verifier accepts canonical z in [0, n), including zero, and passes it as the signature scalar (main_impl.h lines 227-248).

## The issue

No shipped test drives the full-order Antipa branch with e != 0 and z == 0. Exhaustive-order z == 0 cases (tests_exhaustive_order_impl.h lines 341-365) compile Antipa out and take the fallback. The only direct w == 0 Antipa call, tests_exhaustive.c line 217, also sets v = u = 0; it never checks that v and u accumulate when only the generator term is zero.

## Does it matter

A regression treating w == 0 as an all-zero multiply, or dropping the v and u contributions when w is zero, would return infinity and reject valid zero-z pre-signatures while passing every shipped test. The arithmetic today is correct, so this is an informational coverage gap with no current runtime effect.

## What would fix it

Add a direct verification-equation test with nonzero challenge e, finite P, R = -e*P, and s = 0, so w == 0 while v and u are nonzero; assert acceptance, plus a mismatched-R rejection. A case with s != 0 and e == 0 would pin the fallback.

## Words I introduce

None.

# Working notes — TASK-933273 / LEAD-auto-GRV-078051-2 (LSE-332743)

**Question:** Which pinned tests exercise `secp521r1_adaptor_preverify` or `p521_schnorr_verify_equation` with `z == 0` or `e == 0`?

**Pin:** `PIN-EXT-ext-libsecp521r1`, `rbitcoin-org/libsecp521r1` commit
`5576d1da62415864b2046e0e208ad63f89d95258`. All reads from
`PIN-EXT-ext-libsecp521r1 `;
experiments in `work/p521/` only.

**Outcome written to answer.json:** `finding` (`vector-gap`, informational) for the
remaining untested mixed `w == 0` Antipa path. The lead's premise that *no*
deterministic test reaches `z == 0` or `e == 0` is false for exhaustive-order
builds, but true for the full-order Antipa path with active `v` and `u`.

## 1. Instrumentation and builds

Added stderr-only instrumentation (no control-flow changes) to a work copy:
- `p521/src/p521_impl.h`: dump when `p521_schnorr_verify_equation` receives `e == 0` or `s == 0`.
- `p521/src/modules/schnorrsig/main_impl.h`: dump at `secp521r1_schnorrsig_verify` and `secp521r1_adaptor_preverify`; `CTX` markers for signing and presign self-checks.
- `p521/src/modules/musig/session_impl.h`: dump at `secp521r1_musig_partial_sig_verify`.
- `p521/src/ecmult_impl.h`: `DBG_WZERO_ACTIVE` when `p521_ecmult_verify_antipa` is entered with `w == 0` and (`v != 0` or `u != 0`).
- `p521/src/tests_exhaustive_order_impl.h`: `CTX` markers at the Schnorr, MuSig and adaptor exhaustive calls.

Saved diff: `instrumentation.diff`;
summary helper: `summarize_hits.py`.

Builds run (all passed):
- `EXHAUSTIVE_TEST_ORDER = 7, 17, 61` with `-DVERIFY` (`tests_exhaustive.c` + precomputed tables): all passed; `DBG_WZERO_ACTIVE = 0` in all three because the Antipa branch is compiled out.
- Full-order `test_exhaustive` with `-DVERIFY`: passed; `DBG_WZERO_ACTIVE = 0`.
- Full-order `test_verify` with `-DVERIFY -DSECP521R1_STATIC`: passed; zero `DBGZERO`, zero `DBG_WZERO_ACTIVE`.
- `ctime_tests` with `-DVALGRIND` under `valgrind --error-exitcode=42 -q`: passed; zero `DBGZERO`, zero `DBG_WZERO_ACTIVE`.
- `fuzz_p521.c` standalone (`-DFUZZ_STANDALONE`, 4000 deterministic inputs): passed; zero `DBGZERO`, zero `DBG_WZERO_ACTIVE`.

## 2. Complete map of tests reaching preverify / verify core with `z == 0` or `e == 0`

Raw event counts from the instrumented build (`dbg_*.txt`; wrappers + core logged separately;
`ctx_*.txt` attributes each event to its test site).

### Full-order builds (`test_verify.c`, `ctime_tests.c`, full-order `tests_exhaustive.c`)
- `test_verify.c` calls `schnorrsig_verify` at L241,243,256,271,347,369,390,418,456; `adaptor_preverify` at L253,268,454; `musig_partial_sig_verify` at L342,343,450,451,936,938-940,944. Instrumented run produced **0** `DBGZERO` and **0** `DBG_WZERO_ACTIVE`. All full-order challenges are nonzero SHAKE256 outputs (FND-262717 verified this for the Roasbeef vectors); none of the `s`/`z` inputs is zero.
- `ctime_tests.c` L229/234/239 (plus presign's internal self-check at `main_impl.h:188`): **0** hits.
- `tests_exhaustive.c` full-order: no wrapper verify calls. Direct `p521_ecmult_verify_antipa` at L217 passes `v = u = w = 0` and asserts infinity (covers `bits == 0`, not the mixed case); randomized 16-iteration block L282-291 never gives `w == 0`.

### Exhaustive-order builds (`tests_exhaustive_order_impl.h`)
Every verification call reaches `p521_schnorr_verify_equation`; because `#ifndef EXHAUSTIVE_TEST_ORDER` at `p521_impl.h:864`, all take the fallback L878-891, not Antipa. All assert `== 1` on valid signatures.

| Order | Test site | Zero scalar observed |
|---|---|---|
| 7 | `ex_schnorr_verify sk_i=3` | `s == 0` (`e=6`) |
| 7 | `ex_schnorr_verify sk_i=6` | `e == 0` (`s=4`) |
| 7 | `ex_musig_pver a=2 b=6` side A and B | `e == 0` |
| 7 | `ex_musig_verify a=2 b=6` | `e == 0` |
| 7 | `ex_adaptor_verify a=4 t_i=5` | `s == 0` (`e=1, z=2`), matches FND-116410/GRV-159210 |
| 7 | internal sign self-check for `sk_i=3` / `sk_i=6` | `s == 0` / `e == 0` |
| 17 | `ex_adaptor_preverify a=5,8,14` (`t_i=6,9,15`) and internal presign self-checks at `a=3,7,13` | `z == 0` (preverify; 6 calls total, `e=2` or `15`) |
| 17 | `ex_schnorr_verify sk_i=7` | `s == 0` (`e=12`) |
| 17 | `ex_musig_pver` and `ex_musig_verify` | `e == 0` at pairs `1/12, 2/11, 4/10, 4/12, 5/13, 6/9, 10/16, 11/15, 12/16, 15/16` (some side-specific); `s == 0` at `a=1,b=4 B; 1,7 A; 3,14 B; 4,7 B; 5,8 B; 9,13 A` |
| 61 | `ex_adaptor_preverify a=25` (`t_i=26`) and internal presign self-check at `a=24` | `z == 0` (preverify; 2 calls, `e=1`) |
| 61 | `ex_musig_pver` (31/33, 43/44 sides A and B) and `ex_musig_verify` (31/33, 43/44) | `e == 0` |
| 61 | `ex_musig_pver` and `ex_musig_verify` | `s == 0` at `pver` 4/5 B, 14/16 B, 22/23 A, 42/43 A, 44/46 A, 50/52 A; `verify` 3/4, 58/59 |

Key result: **`adaptor_preverify` never sees `e == 0` in any build** (its challenge is
still expected nonzero), but it does see **`z == 0` deterministically** under
exhaustive orders 17 and 61. The verify core sees both `e == 0` and `s == 0`
deterministically under exhaustive orders, always through the fallback branch.
Under full order, no test supplies either zero.

### Fuzz target (`fuzz_p521.c` L123-133)
Arbitrary bytes reach both functions; exact `e == 0` requires a SHAKE256 output
`0 mod n` (~2^-521), and exact canonical `z == 0` requires 66 zero bytes after a
valid 66-byte public-key parse (~2^-528 joint or worse). The standalone deterministic
4000-input run produced 0 hits; the fuzzer has no feedback to seek either condition
and asserts only return values in {0,1}. Realistic exact zero draw: no.

## 3. The remaining coverage gap (what the finding records)

- The zero-scalar Antipa path with only `w == 0` and **nonzero** `v, u` is untested.
  - `p521_impl.h` L864-873 routes `e != 0` to Antipa and sets `w = -v*s` (L870-872). `z == 0, e != 0` means `w == 0` while `v, u` remain nonzero.
  - `ecmult_impl.h` L398-401 makes `v, u` active, and L460-466 skips only the `w` generator block; L468-489 must still accumulate `v*R_eff` and `u*P`.
  - The only direct `w == 0` Antipa test, `tests_exhaustive.c:217`, also sets `v = u = 0`; it cannot catch a regression that returns infinity or zeroes `bits` whenever `w == 0`.
  - Exhaustive `z == 0` preverify hits bypass Antipa (compiled out), and no full-order test supplies `z == 0`.

Supporting detail moved from the answer's four plain sections: the adaptor verifier
accepts canonical `z` in `[0, n)`, including zero, and passes it as the signature scalar
(`p521/src/modules/schnorrsig/main_impl.h` L227-248); `ecmult_impl.h` L460-466 builds
generator tables only when `w` is nonzero, and L468-489 must still accumulate `v*R_eff`
and `u*P`; the recommended direct test uses nonzero `e`, finite `P`, `R = -e*P`, `s = 0`
(so `w == 0` while `v, u` are nonzero), asserts acceptance and mismatched-`R` rejection,
and separately covers `s != 0, e == 0` for the fallback.
- Full-order `e == 0` fallback untested: already reported by FND-262717 and GRV-113077 (distinct branch, not re-filed here).
- Negative/rejection paths: FND-262717 (fallback infinity/inequality), FND-174445 (preverify rejection), FND-120912 (wrapper boundary); distinct.

## 4. Prior-record relationship
- **GRV-159210** (required prior): already counts `z == 0` at exhaustive order 17 `a=5,8,14` and order 61 `a=25`, and notes exhaustive builds compile out Antipa. Our check extends it by adding the internal presign self-check occurrences, the deterministic `e == 0`/`s == 0` occurrences, and the fact that the only direct `w == 0` Antipa test also zeroes `v` and `u`, leaving the mixed full-order path untested.
- **FND-262717**: no full-order fallback execution and no fallback rejection coverage (L878-891); distinct from the Antipa L864-876 mixed `w == 0` path.
- **GRV-113077**: no non-exhaustive/fuzz `e == 0`; exhaustive builds run the fallback on every verify call (distinct).
- **GRV-076177**: `tests_exhaustive.c:217` covers `bits == 0` all-zero Antipa (distinct; misses mixed nonzero `v/u`).
- **GRV-078051**: source lead proving `z == 0` math; its follow-up premise about no deterministic coverage is corrected above.
- **FND-120912 / FND-174445 / FND-122260 / GRV-111808**: boundary wrapper tests, preverify negatives, Co-Z/infinity Antipa paths, and infinity returns; all distinct.

## 5. Answer rationale
The lead asks both (a) which tests reach these zero states and (b) where none does, state the gap. There is real deterministic coverage of `z == 0` at preverify and `e == 0` at the fallback core in exhaustive builds, so the blanket premise is wrong. However, the zero-scalar Antipa path specifically lacks a full-order `w == 0` with active `v, u` test, and a plausible wrong version (return infinity when `w == 0`) passes every shipped test. That is a concrete `vector-gap` finding at informational severity; no current arithmetic or runtime defect exists.


## Script summarize_hits.py

```python
#!/usr/bin/env python3
"""Summarize DBGZERO lines captured from the instrumented exhaustive-order builds."""
import re, collections, pathlib
base = pathlib.Path(__file__).resolve().parent / 'work' / 'p521'
for order in (7, 17, 61):
    f = base / f'dbg_{order}.txt'
    if not f.exists():
        continue
    hits = collections.Counter()
    for line in f.read_text().splitlines():
        m = re.search(r'DBGZERO (\S+) e_zero=(\d) s_zero=(\d)', line)
        if m:
            where, ez, sz = m.groups()
            kind = 'e==0' if ez == '1' else ('s==0' if sz == '1' else '?')
            hits[(where, kind)] += 1
    print(f'ORDER {order}: total DBGZERO lines = {sum(hits.values())}')
    for (where, kind), n in sorted(hits.items()):
        print(f'  {where:22s} {kind:4s} x{n}')
```
