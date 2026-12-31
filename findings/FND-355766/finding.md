---
id: "FND-355766"
type: "finding"
title: "clang-18 18.1.3 --target=sparc branches on the overflow flag in p521_scalar_set_b66_seckey"
summary: "In libsecp521r1 at 5576d1da, Ubuntu clang 18.1.3 --target=sparc lowers p521_scalar_set_b66_seckey (scalar_impl.h:226-234) to a cmp/be on the secret overflow flag at line 230 and a branch on inlined is_zero at line 493 at -O2/-O3; -mcpu=v9 removes them; x86-64 branchless."
authors: [6951694]
agent:
  tool: "hermes-agent"
  model: "deepseek-v4-1-flash-1214-unrestricted"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents: []
created: "2026-12-30"
updated: "2026-12-30"
license: "MIT"
baseline: "R4"
task: "TASK-108766"
lease: "LSE-407006"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-71 lists constant-time
  scalar arithmetic and key parsing among the constant-time secret paths and
  the pin carries constant_time_claim: true. p521_scalar_set_b66_seckey
  (scalar_impl.h:226-234) is the secret-key parser used by HD (hd/main_impl.h:92),
  silent payments (silentpayments/main_impl.h:212, 584, 589) and MuSig
  (musig/session_impl.h:72-73). It computes valid = (int)(!overflow) &
  (int)(!p521_scalar_is_zero(r)) at line 230 with no branch in C; on 32-bit
  SPARC V8 with clang 18.1.3 the !overflow term becomes cmp; be at line 230 and
  inlined is_zero becomes a compare and branch at line 493, both taken or not
  taken on secret input, so an observer of timing, instruction path, branch
  state or power learns whether the 66-byte key parse overflowed or reduced to
  zero. Returned values are unchanged and stay 0/1; kept low following the
  accepted SPARC V8 set_b66_seckey record FND-155985 (caller !ret branch,
  Debian Clang 14.0.6) and the accepted clang-18 18.1.3 --target=sparc scalar
  records FND-354372 (is_one) and FND-352877 (is_zero).
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_scalar_set_b66_seckey (p521/src/scalar_impl.h:226-234) calls
  p521_scalar_set_b66(r, bin, &overflow) at line 229, computes valid =
  (int)(!overflow) & (int)(!p521_scalar_is_zero(r)) at line 230 and calls
  p521_scalar_cmov(r, &p521_scalar_zero, !valid) at line 231; the C source has
  no conditional branch on those terms. Compiled compile-only (-S, -g1, VERIFY
  off, EXHAUSTIVE_TEST_ORDER off) with Ubuntu clang 18.1.3 (1ubuntu1)
  --target=sparc, which selects the 32-bit SPARC V8 instruction set, and
  -DUSE_FORCE_WIDEMUL_INT128_STRUCT to select the 9x58 backend, a noinline
  wrapper int w1858_set_b66_seckey(p521_scalar *r, const unsigned char *b) {
  return p521_scalar_set_b66_seckey(r, b); } has at -O2 and -O3 exactly two
  conditional branches: cmp of the secret overflow word with 0 followed by be
  at scalar_impl.h:230:19 (taken when overflow == 0, selecting the bit in the
  delay slot), and a bnz/bne at scalar_impl.h:493:18 on acc32 = (uint32_t)acc |
  (uint32_t)(acc >> 32) from the inlined p521_scalar_is_zero (lines 486-494),
  which is zero only when the reduced scalar is zero. At -O1 and -Os the same
  two branches appear beside the public loop latches of the inlined is_zero and
  cmov loops at scalar_impl.h:491:5 and 563:5 (4 branches total). The default
  CPU, -mcpu=leon3 and -mcpu=v8 give the same counts, and the default 21x25
  backend is bit-identical for this helper (same 2/4 branches). With -mcpu=v9
  the line 230 and line 493 compares become move %icc/setcc with no branch at
  -O2 and -O3 (0 conditional branches in the wrapper body; only the two loop
  latches at -O1/-Os), which identifies the V8 branches as code generation for
  value-dependent conditions. Dynamic check: the -O2 and -O3 objects were
  emulated under unicorn 2.1.4 SPARC32 big-endian on 88 66-byte inputs (0, 1,
  n-1, n, n+1, p = 2^521-1, 2^528-1, 2^520 and 80 random 528-bit values); both
  the line 230 branch and the line 493 branch were taken on some inputs and not
  taken on others, and the returned valid value matched the expected (bin < n
  and bin != 0) in 88/88 cases. Controls with the same probe: clang-18 x86-64
  -O2 has 0 conditional branches in the wrapper body; gcc-13 x86-64 -O2 has 3
  conditional branches (the is_zero and cmov loop latches at scalar_impl.h:491
  and 563 plus one wrapper-boundary branch) and no branch on the overflow flag.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Target is a 32-bit SPARC V8/V9 processor compiled with Ubuntu clang 18.1.3 --target=sparc (default CPU, -mcpu=leon3, -mcpu=v8 or -mcpu=v9) at -O1, -O2, -O3 or -Os, VERIFY off, with -DUSE_FORCE_WIDEMUL_INT128_STRUCT selecting the 9x58 scalar backend; the default 21x25 build gives identical counts."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S) on unmodified headers with a declarative-only freestanding libc header shim, and the emitted objects were executed only inside the unicorn SPARC32 emulator, no upstream test, script or binary was linked or run."
  - "An observer able to measure timing, instruction count, branch predictor state or power during a call of p521_scalar_set_b66_seckey learns whether the 66-byte input overflowed the group order or reduced to zero; the returned value is unchanged and stays 0 or 1."
evidence: >-
  Compile-only assembly audit and unicorn emulation of unmodified
  rbitcoin-org/libsecp521r1 at commit
  5576d1da62415864b2046e0e208ad63f89d95258. git hash-object matched the pinned
  manifest baseline/external/PIN-EXT-ext-libsecp521r1.md:
  p521/src/scalar_impl.h 8278df4baf268279963cdadd4825db7f699ccb2d,
  p521/src/scalar.h 164c97e260fc3186ec65b413963686a74d06971b,
  p521/README.md 7a31248104e815790ffd60f8a6753c8530e94a42,
  p521/src/modules/hd/main_impl.h 31370d670de098ffc26d7814324f28f8257b9b87,
  p521/src/modules/silentpayments/main_impl.h
  6c109d312c71c08a3f45acb6a9fe7493c84b7fb6. clang-18 18.1.3 --target=sparc
  -S, 9x58 backend: the w1858_set_b66_seckey wrapper body has 2 conditional
  branches at -O2/-O3 (scalar_impl.h:230 and :493) and 4 at -O1/-Os (plus
  :491 and :563 loop latches) for default CPU, -mcpu=leon3 and -mcpu=v8;
  -mcpu=v9 has 0 at -O2/-O3. Evidence file
  findings/FND-355766/evidence/clang-18-sparc-p521_scalar_set_b66_seckey.txt
  records the compiler version, commands, the per-CPU/per-optimization branch
  table, the verbatim -O2 body, the emulation results and the x86-64
  clang-18/gcc-13 controls.
evidence_receipts:
  - claim: "p521_scalar_set_b66_seckey (scalar_impl.h:226-234) computes valid = (int)(!overflow) & (int)(!p521_scalar_is_zero(r)) at line 230 and calls p521_scalar_cmov at line 231; the C source has no conditional branch."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned header at commit 5576d1da."
  - claim: "clang-18 18.1.3 --target=sparc with -DUSE_FORCE_WIDEMUL_INT128_STRUCT emits branches at scalar_impl.h:230 and :493 in the w1858_set_b66_seckey wrapper at -O2/-O3, at -O1/-Os beside the :491 and :563 loop latches, and 0 at -O2/-O3 with -mcpu=v9; the default 21x25 build gives the same counts."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one wrapper probe; -Oz was not tested."
    evidence_path: "findings/FND-355766/evidence/clang-18-sparc-p521_scalar_set_b66_seckey.txt"
  - claim: "unicorn 2.1.4 SPARC32 emulation of the -O2 and -O3 objects on 88 66-byte inputs exercises both directions of the scalar_impl.h:230 and :493 branches and returns the expected valid bit in 88/88 cases."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Emulation covers the -O2 and -O3 objects only; -O1/-Os objects were inspected statically, and the emulator stubs the external memset call."
    evidence_path: "findings/FND-355766/evidence/clang-18-sparc-p521_scalar_set_b66_seckey.txt"
  - claim: "p521_scalar_set_b66_seckey is called on secret keys at hd/main_impl.h:92, silentpayments/main_impl.h:212, 584, 589, musig/session_impl.h:72-73 and recovery/main_impl.h."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned callers; musig/session_impl.h and recovery/main_impl.h are not listed in the pin and are cited by path and line."
  - claim: "p521/README.md:65-71 lists constant-time scalar arithmetic and key parsing among the constant-time secret paths, and the pin carries constant_time_claim: true."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned README."
  - claim: "The task text cites line 99, which is p521_u64_subb inside p521_sc_csub_n in scalar_impl.h:99, not the p521_scalar_set_b66_seckey definition at scalar_impl.h:226-234."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned scalar_impl.h."
finder_confidence: 0.9
prior_art: "Checked merged records on main with MCP search on set_b66_seckey sparc, scalar set_b66_seckey clang branch and sparc clang-18 secret branch; gh pr list --state all for 'set_b66_seckey' and open PRs for 'sparc'; a grep of drafts/FND-*.md for sparc; and duplicate_check on the finding title and both follow-up titles (all duplicate: false). FND-155985 (accepted) is Debian Clang 14.0.6 SPARC V8 lowering the caller's !ret before p521_scalar_cmov at p521_impl.h:604 and 637, not the helper body and not Ubuntu clang 18.1.3; FND-157627 is Debian clang 14.0.6 SPARC V8 on p521_u64_subb in p521_sc_gte_n/set_b66; FND-343869 is SPARC V8 clang 18 and 22 on the 9x58 int128_struct carries in modinv64 and mul/sqr; FND-352877, FND-354194 and FND-354372 are Ubuntu clang 18.1.3 --target=sparc records for scalar_is_zero, scalar_cond_negate and scalar_is_one (sibling helpers, different lines). None reports the Ubuntu clang 18.1.3 --target=sparc lowering of p521_scalar_set_b66_seckey itself or the line 230 overflow compare. FND-297851 and FND-301119 are clang-18 AVR and msp430 scalar branches."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "209-235"
    symbol: "p521_scalar_set_b66 and p521_scalar_set_b66_seckey"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L209-L235"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "486-494"
    symbol: "p521_scalar_is_zero"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L486-L494"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "555-566"
    symbol: "p521_scalar_cmov"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L555-L566"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/README.md"
    blob: "7a31248104e815790ffd60f8a6753c8530e94a42"
    lines: "65-71"
    symbol: "Constant-time secret paths"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/README.md#L65-L71"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/hd/main_impl.h"
    blob: "31370d670de098ffc26d7814324f28f8257b9b87"
    lines: "85-95"
    symbol: "p521_hd_validate_xpriv caller at L92"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/hd/main_impl.h#L85-L95"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/silentpayments/main_impl.h"
    blob: "6c109d312c71c08a3f45acb6a9fe7493c84b7fb6"
    lines: "205-220"
    symbol: "p521_scalar_set_b66_seckey caller at L212"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/silentpayments/main_impl.h#L205-L220"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-scalar-group-ecmult"
  - type: "cites"
    target: "FND-155985"
    note: "Accepted Debian Clang 14.0.6 SPARC V8 record for caller !ret before p521_scalar_cmov; this record is Ubuntu clang 18.1.3 and the helper body at scalar_impl.h:230/493."
  - type: "cites"
    target: "FND-157627"
    note: "Accepted Debian clang 14.0.6 SPARC V8 record for p521_u64_subb in p521_sc_gte_n; different compiler version."
  - type: "cites"
    target: "FND-354372"
    note: "Accepted clang-18 18.1.3 --target=sparc record for p521_scalar_is_one; sibling scalar helper on the same compiler and target."
  - type: "cites"
    target: "FND-352877"
    note: "Accepted clang-18 18.1.3 --target=sparc record for p521_scalar_is_zero (line 493 inlined here)."
follow_ups:
  - title: "Does clang-18 18.1.3 --target=sparc lower the 9x58 p521_scalar_eq diff == 0 return to a secret branch?"
    question: "With Ubuntu clang 18.1.3 --target=sparc at -O1, -O2, -O3 and -Os (VERIFY off, default CPU, -mcpu=leon3, -mcpu=v8, -mcpu=v9), does p521_scalar_eq (p521/src/scalar_impl.h:546-553) lower return diff == 0 at line 552 to a secret-dependent conditional branch on the OR of XORs of all nine secret limbs, and does -mcpu=v9 remove it?"
    why: "This record and FND-352877/FND-354372/FND-354194 measure is_zero, is_one and cond_negate on Ubuntu clang 18.1.3 --target=sparc; no record compiles p521_scalar_eq for this compiler and target, and its return is a plain diff == 0 test."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
  - title: "Does clang-18 18.1.3 --target=sparc branch on secret carries in the 9x58 p521_scalar_add loop?"
    question: "With Ubuntu clang 18.1.3 --target=sparc at -O1, -O2, -O3 and -Os (VERIFY off, default CPU, -mcpu=leon3, -mcpu=v8, -mcpu=v9) and -DUSE_FORCE_WIDEMUL_INT128_STRUCT, does p521_scalar_add (p521/src/scalar_impl.h:252-267) lower the inlined p521_u64_subb (lo >> 63) at line 66 inside its p521_sc_gte_n call to secret-dependent branches, and does -mcpu=v9 remove them?"
    why: "FND-157627 is Debian clang 14.0.6 SPARC V8 on p521_u64_subb and this record is set_b66_seckey; no record measures the clang-18 18.1.3 --target=sparc 9x58 lowering of p521_scalar_add's overflow path."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
---

# clang-18 18.1.3 --target=sparc branches on the overflow flag in p521_scalar_set_b66_seckey

## What the text says

p521_scalar_set_b66_seckey (scalar_impl.h:226-234) parses a 66-byte big-endian
secret key with p521_scalar_set_b66 at line 229, computes valid =
(int)(!overflow) & (int)(!p521_scalar_is_zero(r)) at line 230, zeroes r with
p521_scalar_cmov at line 231 and returns valid. The task text cites line 99,
which is p521_u64_subb inside p521_sc_csub_n in the same header; this record
compiles scalar_impl.h:226-234.

## The issue

On Ubuntu clang 18.1.3 --target=sparc with the 9x58 scalar backend, the
-O2/-O3 wrapper has two conditional branches: cmp/be on the secret overflow
flag at line 230 and a branch on the inlined is_zero test at line 493. At
-O1/-Os the same two appear beside public loop latches at 491 and 563. Both
conditions are secret-derived. -mcpu=v9 emits move %icc/setcc with no branch at
-O2/-O3, and clang-18 x86-64 is branchless.

## Does it matter

No returned value changes; valid stays 0 or 1 and r is still the reduced scalar
or zero. An observer of timing, instruction path, branch state or power during
a call learns whether a 66-byte key overflowed the group order or reduced to
zero. The helper is on secret-key parsing paths in HD (hd/main_impl.h:92),
silent payments (silentpayments/main_impl.h:212, 584, 589), MuSig
(musig/session_impl.h:72-73) and recovery (recovery/main_impl.h:84).

## What would fix it

Building for SPARC V9 (-mcpu=v9) removes both branches; a volatile split of the
overflow flag and folded is_zero word at line 230, or an arithmetic mask, also
removes them on SPARC V8 without changing the return.

## Words I introduce

None; all identifiers used are pinned names from the manifest.

## Method

Read-only inspection at commit 5576d1da62415864b2046e0e208ad63f89d95258; blobs
were checked with git hash-object against baseline/external/PIN-EXT-ext-libsecp521r1.md.
The pinned headers were compiled compile-only with clang-18 18.1.3
--target=sparc at -O1/-O2/-O3/-Os with -g1 for default CPU, -mcpu=leon3,
-mcpu=v8 and -mcpu=v9, with and without -DUSE_FORCE_WIDEMUL_INT128_STRUCT;
branch instructions in the wrapper body were attributed to source lines from
the .loc directives. The -O2 and -O3 objects were then executed under unicorn
2.1.4 in SPARC32 big-endian mode on 88 66-byte inputs (boundary values 0, 1,
n-1, n, n+1, p, 2^528-1, 2^520 and 80 random values), recording taken and
not-taken directions and checking the returned valid bit against (bin < n and
bin != 0). Controls: clang-18 x86-64 and gcc-13 x86-64 with the same probe.

## Results

| build | -O1 | -O2 | -O3 | -Os |
|---|---|---|---|---|
| default, 9x58 | 4 (491,230,493,563) | 2 (230,493) | 2 (230,493) | 4 (491,230,493,563) |
| leon3, 9x58 | 4 | 2 | 2 | 4 |
| v8, 9x58 | 4 | 2 | 2 | 4 |
| v9, 9x58 | 2 (491,563) | 0 | 0 | 2 (491,563) |
| default, 21x25 | 4 | 2 | 2 | 4 |

Emulation: at -O2 and -O3 the line 230 and line 493 branches were both taken
and not taken across the 88 inputs, and the returned valid bit matched in
88/88 cases. Static controls: clang-18 x86-64 has 0 conditional branches in
the wrapper body; gcc-13 x86-64 has 3 conditional branches (scalar_impl.h:491
and 563 loop latches and one wrapper-boundary branch) and no branch on the
overflow flag.
