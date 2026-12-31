---
id: "FND-357292"
type: "finding"
title: "clang-18 18.1.3 --target=sparc 21x25 p521_fe_impl_is_zero line-150 secret branch"
summary: "In libsecp521r1 at 5576d1da, Ubuntu clang 18.1.3 --target=sparc (SPARC V8) lowers 21x25 p521_fe_impl_is_zero (field_21x25_impl.h:146-150) return acc == 0 at line 150 to a conditional be on the OR of all 21 secret limbs; -mcpu=v9 0 at -O2/-O3; x86-64 branchless."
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
task: "TASK-109341"
lease: "LSE-408736"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time lowering
  deviation with no path to a wrong result. p521/README.md:65-71 lists
  constant-time field and scalar arithmetic among the constant-time secret
  paths and the pin carries constant_time_claim: true. p521_fe_impl_is_zero
  (field_21x25_impl.h:146-150) folds all 21 limbs with |= in a fixed loop at
  line 149 and returns acc == 0 at line 150 with no branch in C. On 32-bit
  SPARC V8 with clang 18.1.3 the return acc == 0 becomes cmp/be at line 150
  whose direction is whether the encoded field element is zero, so an observer
  of timing, instruction path, branch state or power learns that predicate.
  Returned values are unchanged and stay 0/1; kept low following the accepted
  Ubuntu clang 18.1.3 --target=sparc records FND-356044 (21x25 normalize
  line 56), FND-354372 (scalar_is_one) and the accepted SPARC V8 field
  precedent FND-157628 (21x25 normalizes_to_zero). Callers at the pin include
  secp521r1_pubkey_load at p521_impl.h:266 and musig/silentpayments public-key
  checks, which pass public points; the deviation is in the compiled field
  helper itself.
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_fe_impl_is_zero (p521/src/field_21x25_impl.h:146-150) initializes
  acc = 0 at line 147, ORs a->n[i] over all 21 limbs in the fixed loop at line
  149 and returns acc == 0 at line 150; the C source has no conditional
  branch. Compile-only (-S, -g1, VERIFY off) with Ubuntu clang 18.1.3
  (1ubuntu1) --target=sparc, which selects the 32-bit SPARC V8 instruction
  set, and the default 21x25 backend, a wrapper int w1874_is_zero(const
  p521_fe *a) { return p521_fe_impl_is_zero(a); } has 2 conditional branches
  at -O1 (the line 149 loop latch and the line 150 compare), 1 at -O2 and -O3
  (the line 150 compare only, loop unrolled) and 2 at -Os (149 and 150);
  -mcpu=leon3 and -mcpu=v8 give the same counts and -mcpu=v9 removes the line
  150 branch (1 conditional branch at -O1 and -Os, the 149 latch; 0 at -O2
  and -O3). Dynamic check: the -O1, -O2, -O3 and -Os objects were emulated
  under unicorn 2.1.4 SPARC32 big-endian on 63 fe values (all-zero limbs, 21
  single-limb values, all-ones = p, 40 random vectors); the line 150 branch
  was taken both ways and the return matched acc == 0 in 63/63 cases at every
  level. Controls with the same probe: clang-18 x86-64 and gcc-13 x86-64 have
  0 conditional jumps in the wrapper body at -O1/-O2/-O3/-Os.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-field-safegcd"
assumptions:
  - "Target is a 32-bit SPARC V8/V9 processor compiled with Ubuntu clang 18.1.3 --target=sparc (default CPU, -mcpu=leon3, -mcpu=v8 or -mcpu=v9) at -O1, -O2, -O3 or -Os, VERIFY off, with the default 21x25 backend; the 9x58 backend (which has the same shape at field_9x58_impl.h:204) is reported by a separate record and is not claimed here."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S) on unmodified headers with a declarative-only freestanding libc header shim, and the emitted objects were executed only inside the unicorn SPARC32 emulator; no upstream test, script or binary was linked or run."
  - "An observer able to measure timing, instruction count, branch predictor state or power during a call of p521_fe_impl_is_zero learns whether the field element is zero; the returned value is unchanged and stays 0 or 1."
evidence: >-
  Compile-only assembly audit and unicorn emulation of unmodified
  rbitcoin-org/libsecp521r1 at commit
  5576d1da62415864b2046e0e208ad63f89d95258. git hash-object matched the pinned
  manifest baseline/external/PIN-EXT-ext-libsecp521r1.md:
  p521/src/field_21x25_impl.h 0ba766e7357c1d18aebd5e841677ca7de5f9924e,
  p521/src/field_impl.h 9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46,
  p521/src/field.h efe0d041af7df28dacd3845e060377612aa9033d,
  p521/README.md 7a31248104e815790ffd60f8a6753c8530e94a42. clang-18 18.1.3
  --target=sparc -S, 21x25: the w1874_is_zero body has 2/1/1/2 conditional
  branches at -O1/-O2/-O3/-Os with the line 150 branch at every level
  (field_21x25_impl.h:150:16); -mcpu=v9 has 1/0/0/1 and no line 150 branch.
  Evidence file findings/FND-357292/evidence/clang-18-sparc-21x25-fe_impl_is_zero.txt
  records the compiler version, commands, the branch table, the verbatim -O2
  tails for both backends, the emulation results and the x86-64 clang-18/gcc-13
  controls.
evidence_receipts:
  - claim: "p521_fe_impl_is_zero (field_21x25_impl.h:146-150) ORs a->n[i] over all 21 limbs at line 149 and returns acc == 0 at line 150 with no branch in C."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned header at commit 5576d1da."
  - claim: "clang-18 18.1.3 --target=sparc on the 21x25 backend emits 2/1/1/2 conditional branches in the w1874_is_zero wrapper at -O1/-O2/-O3/-Os with a branch at field_21x25_impl.h:150 at every level; -mcpu=v9 emits 1/0/0/1 with no line 150 branch."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one wrapper probe; exact clang 18.1.3 was used, -Oz was not tested."
    evidence_path: "findings/FND-357292/evidence/clang-18-sparc-21x25-fe_impl_is_zero.txt"
  - claim: "unicorn 2.1.4 SPARC32 emulation of the -O1, -O2, -O3 and -Os objects on 63 fe limb vectors takes the line 150 branch both ways and returns acc == 0 in 63/63 cases."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Emulation covers the four sparc -O levels only; -mcpu variants were inspected statically."
    evidence_path: "findings/FND-357292/evidence/clang-18-sparc-21x25-fe_impl_is_zero.txt"
  - claim: "gcc-13 x86-64 and clang-18 x86-64 emit 0 conditional jumps in the same wrapper body at -O1/-O2/-O3/-Os."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Control builds used the host toolchains with the same pinned headers."
    evidence_path: "findings/FND-357292/evidence/clang-18-sparc-21x25-fe_impl_is_zero.txt"
  - claim: "p521_fe_is_zero is reached from secp521r1_pubkey_load (p521_impl.h:266), p521_fe_impl_is_square_var (field_21x25_impl.h:394), musig session/keyagg pubkey checks and silentpayments pubkey checks."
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
prior_art: "Checked merged records on main with MCP search on p521_fe_impl_is_zero sparc, field_21x25_impl.h:150 and field_9x58_impl.h:204; gh pr list --state all for 'fe_impl_is_zero' and 'sparc'; a grep of drafts/FND-*.md for sparc; and duplicate_check on the finding title and both follow-up titles (duplicate: false). FND-147807 (Debian clang 19.1.7) is 21x25 p521_fe_impl_normalize line 56 on SPARC V8 and itself asks in follow-up LEAD-auto-FND-147807-1 whether clang lowers 21x25 p521_fe_impl_is_zero to a secret branch at -Oz; FND-157628 is clang 14.0.6 21x25 normalizes_to_zero; FND-157629 is clang 14.0.6 21x25 set_bytes_limit; FND-299049 and FND-297663 are clang-18 AVR records for 9x58 is_zero L204 and 21x25 is_zero. None reports the Ubuntu clang 18.1.3 --target=sparc 21x25 p521_fe_impl_is_zero line-150 branch."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_21x25_impl.h"
    blob: "0ba766e7357c1d18aebd5e841677ca7de5f9924e"
    lines: "146-150"
    symbol: "p521_fe_impl_is_zero"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_21x25_impl.h#L146-L150"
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
    target: "FND-147807"
    note: "Debian clang 19.1.7 21x25 p521_fe_impl_normalize line 56 on SPARC V8; its follow-up asks about 21x25 p521_fe_impl_is_zero."
  - type: "cites"
    target: "FND-157628"
    note: "clang 14.0.6 21x25 p521_fe_impl_normalizes_to_zero three secret branches on SPARC V8; sibling field predicate."
  - type: "cites"
    target: "FND-356044"
    note: "Ubuntu clang 18.1.3 --target=sparc 21x25 p521_fe_impl_normalize line-56 secret branches; same compiler, target and backend."
follow_ups:
  - title: "Does clang-18 18.1.3 --target=sparcel lower the 21x25 p521_fe_impl_is_zero return to a line-150 branch?"
    question: "With Ubuntu clang 18.1.3 --target=sparcel (little-endian SPARC) at -O1, -O2, -O3 and -Os (VERIFY off, default CPU, -mcpu=leon3, -mcpu=v8, -mcpu=v9) does the default 21x25 backend emit the same cmp/be at p521/src/field_21x25_impl.h:150 as --target=sparc, and does -mcpu=v9 remove it?"
    why: "This record covers --target=sparc big-endian only; the sparcel big-endian twin was not compiled, and a reviewer comparing the two targets would need its counts and an emulated both-directions check."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: low
  - title: "Does clang-18 18.1.3 --target=sparc inline the 21x25 p521_fe_impl_is_zero line-150 branch into its callers?"
    question: "At -O1, -O2, -O3 and -Os with Ubuntu clang 18.1.3 --target=sparc and the 21x25 backend, does the p521_fe_impl_is_zero line-150 branch remain in the callers that pass non-public values (for example p521_fe_impl_is_square_var at field_21x25_impl.h:394) or only in p521_fe_is_zero's public-key callers?"
    why: "The severity depends on whether any caller reaches the zero test with secret coordinates; this record only lists the call sites at the pin and does not compile each caller."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: low
---

# clang-18 18.1.3 --target=sparc 21x25 p521_fe_impl_is_zero line-150 secret branch

## What the text says

p521_fe_impl_is_zero (field_21x25_impl.h:146-150) ORs all 21 limbs into acc
in a fixed loop at line 149 and returns acc == 0 at line 150, with no
conditional branch in C. The task question asks about p521_fe_is_odd; this
record reports the sibling predicate p521_fe_impl_is_zero on the same
compiler and target.

## The issue

With Ubuntu clang 18.1.3 --target=sparc and the default 21x25 backend the
wrapper has 2/1/1/2 conditional branches at -O1/-O2/-O3/-Os, with a branch at
field_21x25_impl.h:150 at every level (at -O2 and -O3 the only branch, cmp
%o0, 0 / be). Its direction is whether the OR of all 21 secret limbs is zero.
-mcpu=v9 removes it; x86-64 is branchless.

## Does it matter

Return values are unchanged: acc == 0 in 63/63 emulated inputs at every level,
with the branch taking both directions. An observer of timing, instruction
path, branch state or power learns whether the field element is zero. Callers
at the pin (pubkey_load at p521_impl.h:266, is_square_var, musig and
silentpayments public-key checks) pass parsed public points.

## What would fix it

Building for SPARC V9 (-mcpu=v9) removes the line 150 branch at -O2 and -O3;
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
-mcpu=v8 and -mcpu=v9, default 21x25 backend; conditional branches in the
wrapper body were attributed to source lines by the .loc table / llvm-addr2line.
The -O1, -O2, -O3 and -Os objects were then executed under unicorn 2.1.4 in
SPARC32 big-endian mode on 63 fe limb vectors, recording the branch direction
and checking the returned zero bit. Controls: clang-18 x86-64 and gcc-13
x86-64 with the same probe.

## Results

| build | -O1 | -O2 | -O3 | -Os |
|---|---|---|---|---|
| default, 21x25 | 2 (149,150) | 1 (150) | 1 (150) | 2 (149,150) |
| leon3, 21x25 | 2 | 1 | 1 | 2 |
| v8, 21x25 | 2 | 1 | 1 | 2 |
| v9, 21x25 | 1 (149) | 0 | 0 | 1 (149) |

Emulation: the line 150 branch was taken on the all-zero fe and not taken on
the other 62 vectors at every level; the return matched acc == 0 in 63/63
cases. Static controls at -O2: clang-18 x86-64 0 conditional jumps in the
wrapper body; gcc-13 x86-64 0.
