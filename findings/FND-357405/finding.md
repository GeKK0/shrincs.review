---
id: "FND-357405"
type: "finding"
title: "clang-18 18.1.3 --target=sparc 9x58 p521_fe_impl_is_zero line-204 secret branch"
summary: "In libsecp521r1 at 5576d1da, Ubuntu clang 18.1.3 --target=sparc (SPARC V8) with -DUSE_FORCE_WIDEMUL_INT128_STRUCT lowers 9x58 p521_fe_impl_is_zero (field_9x58_impl.h:202-205) nine-limb OR == 0 at line 204 to a conditional be; -mcpu=v9 0; x86-64 branchless."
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
task: "TASK-109966"
lease: "LSE-408871"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time lowering
  deviation with no path to a wrong result. p521/README.md:65-71 lists
  constant-time field and scalar arithmetic among the constant-time secret
  paths and the pin carries constant_time_claim: true. p521_fe_impl_is_zero
  (field_9x58_impl.h:202-205) ORs the nine 64-bit limbs and compares the OR to
  zero at line 204 with no branch in C. On 32-bit SPARC V8 with clang 18.1.3
  the == 0 becomes cmp/be at line 204 whose direction is whether the field
  element is zero, so an observer of timing, instruction path, branch state or
  power learns that predicate. Returned values are unchanged and stay 0/1;
  kept low following the accepted Ubuntu clang 18.1.3 --target=sparc 9x58
  records FND-354813 (fe_equal, line 156), FND-354563 (normalize, line 64) and
  FND-356187 (set_bytes_limit, line 269), and the accepted SPARC V8 field
  precedent FND-157628. Callers at the pin include secp521r1_pubkey_load at
  p521_impl.h:266 and musig/silentpayments public-key checks, which pass
  public points; the deviation is in the compiled field helper itself.
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_fe_impl_is_zero (p521/src/field_9x58_impl.h:202-205) computes the OR of
  the nine 64-bit limbs t[0]..t[8] and returns (that OR) == 0 at line 204; the
  C source has no conditional branch. Compile-only (-S, -g1, VERIFY off) with
  Ubuntu clang 18.1.3 (1ubuntu1) --target=sparc, which selects the 32-bit
  SPARC V8 instruction set, and -DUSE_FORCE_WIDEMUL_INT128_STRUCT selecting
  the 9x58 backend, a wrapper int w1874_is_zero(const p521_fe *a) { return
  p521_fe_impl_is_zero(a); } has one conditional branch at -O1, -O2, -O3 and
  -Os, all at field_9x58_impl.h:204 (cmp %i0, 0 / be; at -Os a further
  unconditional ba follows the be). -mcpu=leon3 and -mcpu=v8 give the same
  counts, and -mcpu=v9 gives 0 conditional branches at every level. Dynamic
  check: the -O1, -O2, -O3 and -Os objects were emulated under unicorn 2.1.4
  SPARC32 big-endian on 51 fe values (all-zero limbs, 9 single-limb values,
  all-ones = p, 40 random vectors); the line 204 branch was taken both ways
  and the return matched the nine-limb OR == 0 in 51/51 cases at every level.
  Controls with the same probe: clang-18 x86-64 and gcc-13 x86-64 have 0
  conditional jumps in the wrapper body at -O1/-O2/-O3/-Os.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-field-safegcd"
assumptions:
  - "Target is a 32-bit SPARC V8/V9 processor compiled with Ubuntu clang 18.1.3 --target=sparc (default CPU, -mcpu=leon3, -mcpu=v8 or -mcpu=v9) at -O1, -O2, -O3 or -Os, VERIFY off, with -DUSE_FORCE_WIDEMUL_INT128_STRUCT selecting the 9x58 scalar/field backend; the default 21x25 backend (field_21x25_impl.h:150) is reported separately by FND-357292 and is not claimed here."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S) on unmodified headers with a declarative-only freestanding libc header shim, and the emitted objects were executed only inside the unicorn SPARC32 emulator; no upstream test, script or binary was linked or run."
  - "An observer able to measure timing, instruction count, branch predictor state or power during a call of p521_fe_impl_is_zero learns whether the field element is zero; the returned value is unchanged and stays 0 or 1."
evidence: >-
  Compile-only assembly audit and unicorn emulation of unmodified
  rbitcoin-org/libsecp521r1 at commit
  5576d1da62415864b2046e0e208ad63f89d95258. git hash-object matched the pinned
  manifest baseline/external/PIN-EXT-ext-libsecp521r1.md:
  p521/src/field_9x58_impl.h 9add48b40288726187fb58d64249f0a3587b246b,
  p521/src/field_impl.h 9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46,
  p521/src/field.h efe0d041af7df28dacd3845e060377612aa9033d,
  p521/README.md 7a31248104e815790ffd60f8a6753c8530e94a42. clang-18 18.1.3
  --target=sparc -S, 9x58: the w1874_is_zero body has one conditional branch
  at -O1/-O2/-O3/-Os, at field_9x58_impl.h:204:75; -mcpu=v9 has 0 at every
  level. Evidence file findings/FND-357405/evidence/clang-18-sparc-9x58-fe_impl_is_zero.txt
  records the compiler version, commands, the branch table, the verbatim -O2
  body, the emulation results and the x86-64 clang-18/gcc-13 controls.
evidence_receipts:
  - claim: "p521_fe_impl_is_zero (field_9x58_impl.h:202-205) ORs the nine 64-bit limbs and returns (OR) == 0 at line 204 with no branch in C."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned header at commit 5576d1da."
  - claim: "clang-18 18.1.3 --target=sparc with -DUSE_FORCE_WIDEMUL_INT128_STRUCT emits one conditional branch at field_9x58_impl.h:204 in the w1874_is_zero wrapper at -O1/-O2/-O3/-Os; -mcpu=v9 emits 0."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one wrapper probe; exact clang 18.1.3 was used, -Oz was not tested."
    evidence_path: "findings/FND-357405/evidence/clang-18-sparc-9x58-fe_impl_is_zero.txt"
  - claim: "unicorn 2.1.4 SPARC32 emulation of the -O1, -O2, -O3 and -Os objects on 51 fe limb vectors takes the line 204 branch both ways and returns the correct zero bit in 51/51 cases."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Emulation covers the four sparc -O levels only; -mcpu variants were inspected statically."
    evidence_path: "findings/FND-357405/evidence/clang-18-sparc-9x58-fe_impl_is_zero.txt"
  - claim: "gcc-13 x86-64 and clang-18 x86-64 emit 0 conditional jumps in the same wrapper body at -O1/-O2/-O3/-Os."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Control builds used the host toolchains with the same pinned headers."
    evidence_path: "findings/FND-357405/evidence/clang-18-sparc-9x58-fe_impl_is_zero.txt"
  - claim: "p521_fe_is_zero is reached from secp521r1_pubkey_load (p521_impl.h:266), p521_fe_impl_is_square_var (field_9x58_impl.h:431), musig session/keyagg pubkey checks and silentpayments pubkey checks."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only grep of the p521 tree; module files are cited by path and line and are not pins here."
  - claim: "p521/README.md:65-71 lists constant-time field and scalar arithmetic among the constant-time secret paths, and the pin carries constant_time_claim: true."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned README."
finder_confidence: 0.9
prior_art: "Checked merged records on main with MCP search on p521_fe_impl_is_zero sparc, field_9x58_impl.h:204 and field_21x25_impl.h:150; gh pr list --state all for 'fe_impl_is_zero' and 'sparc'; a grep of drafts/FND-*.md for sparc; and duplicate_check on the finding title and both follow-up titles (duplicate: false). FND-354813 (accepted) is Ubuntu clang 18.1.3 --target=sparc 9x58 p521_fe_equal lowering the normalizes_to_zero return at field_9x58_impl.h:156; FND-354563 (in-review) is 9x58 p521_fe_impl_normalize line 64; FND-356187 (accepted) is 9x58 set_bytes_limit line 269; FND-299049 (accepted) is clang-18 AVR 9x58 is_zero L204, a different target; FND-357292 (open PR) is the 21x25 line-150 sibling on the same compiler and target. None reports the Ubuntu clang 18.1.3 --target=sparc 9x58 p521_fe_impl_is_zero line-204 branch."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58_impl.h"
    blob: "9add48b40288726187fb58d64249f0a3587b246b"
    lines: "202-205"
    symbol: "p521_fe_impl_is_zero"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h#L202-L205"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/README.md"
    blob: "7a31248104e815790ffd60f8a6753c8530e94a42"
    lines: "65-71"
    symbol: "Constant-time secret paths"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/README.md#L65-L71"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_impl.h"
    blob: "9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46"
    lines: "144-149"
    symbol: "p521_fe_is_zero wrapper"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_impl.h#L144-L149"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-field-safegcd"
  - type: "cites"
    target: "FND-354813"
    note: "Ubuntu clang 18.1.3 --target=sparc 9x58 p521_fe_equal lowering the 9x58 normalizes_to_zero return at field_9x58_impl.h:156; same compiler, target and backend."
  - type: "cites"
    target: "FND-354563"
    note: "Ubuntu clang 18.1.3 --target=sparc 9x58 p521_fe_impl_normalize line-64 branch; same compiler, target and backend."
  - type: "cites"
    target: "FND-299049"
    note: "clang-18 AVR 9x58 p521_fe_impl_is_zero line-204 breq; same helper and line on a different target."
follow_ups:
  - title: "Does clang-18 18.1.3 --target=sparcel give the same 9x58 p521_fe_impl_is_zero line-204 branch as sparc?"
    question: "With Ubuntu clang 18.1.3 --target=sparcel (little-endian SPARC) at -O1, -O2, -O3 and -Os (VERIFY off, -mcpu=leon3, -mcpu=v8, -mcpu=v9) and -DUSE_FORCE_WIDEMUL_INT128_STRUCT, does the 9x58 backend emit the same cmp/be at p521/src/field_9x58_impl.h:204 as --target=sparc, and does -mcpu=v9 remove it?"
    why: "This record covers --target=sparc big-endian only; the little-endian sparcel twin was not compiled and needs its own counts and emulated both-directions check."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: low
  - title: "Does clang-18 18.1.3 --target=sparc 9x58 p521_fe_impl_is_zero branch at -Oz or -O0?"
    question: "At -Oz and -O0 with Ubuntu clang 18.1.3 --target=sparc and the 9x58 backend, does p521_fe_impl_is_zero (p521/src/field_9x58_impl.h:202-205) still emit a conditional branch at line 204, or does the compiler choose a different lowering at those levels?"
    why: "This record tests -O1 through -Os; the -Oz and -O0 levels were not compiled and a reviewer may ask whether the branch is present at every level."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: low
---

# clang-18 18.1.3 --target=sparc 9x58 p521_fe_impl_is_zero line-204 secret branch

## What the text says

p521_fe_impl_is_zero (field_9x58_impl.h:202-205) ORs the nine 64-bit limbs
t[0]..t[8] and returns (that OR) == 0 at line 204, with no conditional branch
in C. The task question asks about the VERIFY_CHECK on normalized fields
before storage; this record reports the lowering of the zero predicate on the
same compiler and target.

## The issue

On Ubuntu clang 18.1.3 --target=sparc with -DUSE_FORCE_WIDEMUL_INT128_STRUCT
the wrapper has one conditional branch at -O1/-O2/-O3/-Os, at
field_9x58_impl.h:204 (cmp %i0, 0 / be). Its direction is whether the OR of
the nine secret limbs is zero. -mcpu=v9 gives 0 at every level, and clang-18
and gcc-13 x86-64 are branchless.

## Does it matter

Return values are unchanged: the nine-limb OR == 0 in 51/51 emulated inputs
at every level, with the branch taking both directions. An observer of
timing, instruction path, branch state or power learns whether the field
element is zero. Callers at the pin (pubkey_load at p521_impl.h:266,
is_square_var at field_9x58_impl.h:431, musig and silentpayments public-key
checks) pass parsed public points.

## What would fix it

Building for SPARC V9 (-mcpu=v9) removes the line 204 branch at every level;
on SPARC V8 a volatile split of the zero test removes it without changing the
result.

## Words I introduce

None; all identifiers used are pinned names from the manifest. w1874_is_zero
is the wrapper function name in the evidence file.

## Method

Read-only inspection at commit 5576d1da62415864b2046e0e208ad63f89d95258; blobs
were checked with git hash-object against baseline/external/PIN-EXT-ext-libsecp521r1.md.
The pinned header was compiled compile-only with clang-18 18.1.3
--target=sparc at -O1/-O2/-O3/-Os with -g1 for default CPU, -mcpu=leon3,
-mcpu=v8 and -mcpu=v9, with -DUSE_FORCE_WIDEMUL_INT128_STRUCT for the 9x58
backend; conditional branches in the wrapper body were attributed to source
lines by the .loc table / llvm-addr2line. The -O1, -O2, -O3 and -Os objects
were then executed under unicorn 2.1.4 in SPARC32 big-endian mode on 51 fe
limb vectors, recording the branch direction and checking the returned zero
bit. Controls: clang-18 x86-64 and gcc-13 x86-64 with the same probe.

## Results

| build | -O1 | -O2 | -O3 | -Os |
|---|---|---|---|---|
| default, 9x58 | 1 (204) | 1 (204) | 1 (204) | 1 (204) + ba |
| leon3, 9x58 | 1 | 1 | 1 | 1 + ba |
| v8, 9x58 | 1 | 1 | 1 | 1 + ba |
| v9, 9x58 | 0 | 0 | 0 | 0 |

Emulation: the line 204 branch was taken on the all-zero fe and not taken on
the other 50 vectors at every level; the return matched the nine-limb OR == 0
in 51/51 cases. Static controls at -O2: clang-18 x86-64 0 conditional jumps
in the wrapper body; gcc-13 x86-64 0.
